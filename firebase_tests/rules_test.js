// Tests firestore.rules on the LOCAL Firebase emulator (no real data touched).
// Needs Java 21 (Android Studio has one). From the project folder run:
//   firebase emulators:exec --only firestore "node firebase_tests/rules_test.js"
const P = "rafiq-egypt";
const FS = `http://127.0.0.1:8080/v1/projects/${P}/databases/(default)/documents`;
const AUTH = `http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1`;
const now = new Date().toISOString();

const val = (v) =>
  v === null ? { nullValue: null }
  : typeof v === "boolean" ? { booleanValue: v }
  : typeof v === "number" ? (Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v })
  : Array.isArray(v) ? { arrayValue: { values: v.map(val) } }
  : typeof v === "object" ? { mapValue: { fields: fields(v) } }
  : { stringValue: String(v) };
const fields = (o) => Object.fromEntries(Object.entries(o).map(([k, v]) => [k, val(v)]));

// The emulator accepts unsigned test logins (never the real project).
const b64 = (o) => Buffer.from(JSON.stringify(o)).toString("base64url");
async function signUp(tag, verified = true) {
  const uid = "uid-" + tag, iat = Math.floor(Date.now() / 1000);
  const token = b64({ alg: "none", typ: "JWT" }) + "." + b64({ iss: "https://securetoken.google.com/" + P, aud: P,
    sub: uid, user_id: uid, iat, exp: iat + 3600, auth_time: iat, email: tag + "@test.rafiq", email_verified: verified,
    firebase: { sign_in_provider: "password", identities: {} } }) + ".";
  return { uid, token };
}
async function req(method, path, token, body) {
  const r = await fetch(FS + path, {
    method, headers: { "Content-Type": "application/json", ...(token ? { Authorization: "Bearer " + token } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  return r.status;
}
// Full write (like the app's set()).
const set = (path, token, data) => req("PATCH", path, token, { fields: fields(data) });
// Change some fields only.
const patch = (path, token, data) =>
  req("PATCH", path + "?" + Object.keys(data).map((k) => "updateMask.fieldPaths=" + k).join("&"), token, { fields: fields(data) });
const OWNER = "owner"; // emulator super-user, used only to set up test data
const query = (col, field, value, token) => fetch(FS + ":runQuery", {
  method: "POST", headers: { "Content-Type": "application/json", ...(token ? { Authorization: "Bearer " + token } : {}) },
  body: JSON.stringify({ structuredQuery: { from: [{ collectionId: col }],
    where: { fieldFilter: { field: { fieldPath: field }, op: "EQUAL", value: { stringValue: value } } } } }),
}).then((r) => r.status);

let pass = 0, fail = 0;
const groups = [];
function section(name) { console.log("\n== " + name); }
function check(name, status, wantOk) {
  const ok = wantOk ? status === 200 : status === 403;
  ok ? pass++ : fail++;
  console.log(`${ok ? "PASS" : "FAIL"}  ${wantOk ? "allowed" : "BLOCKED"}  ${name}${ok ? "" : "  (got " + status + ")"}`);
}

(async () => {
  const t = await signUp("tourist"), t2 = await signUp("tourist2");
  const h = await signUp("hotel"), r = await signUp("rest"), a = await signUp("admin");
  const u = await signUp("unverified", false), hu = await signUp("hotel-unverified", false);
  const profile = (name, role) => ({ name, email: name + "@test.rafiq", role, createdAt: now });

  section("Accounts");
  check("tourist makes own profile", await set(`/users/${t.uid}`, t.token, profile("t", "tourist")), true);
  check("someone signs up directly as admin", await set(`/users/${a.uid}`, a.token, profile("a", "admin")), false);
  await set(`/users/${a.uid}`, OWNER, profile("a", "admin")); // the team sets admin in the console
  check("hotel owner makes own profile", await set(`/users/${h.uid}`, h.token, profile("h", "hotelOwner")), true);
  check("restaurant owner makes own profile", await set(`/users/${r.uid}`, r.token, profile("r", "restaurantOwner")), true);
  await set(`/users/${t2.uid}`, OWNER, profile("t2", "tourist"));
  check("unconfirmed email can still make a profile", await set(`/users/${u.uid}`, u.token, profile("u", "tourist")), true);
  await set(`/users/${hu.uid}`, OWNER, profile("hu", "hotelOwner"));
  check("tourist changes own name", await patch(`/users/${t.uid}`, t.token, { name: "New name" }), true);
  check("tourist makes self admin", await patch(`/users/${t.uid}`, t.token, { role: "admin" }), false);
  check("tourist makes self hotel owner later", await patch(`/users/${t.uid}`, t.token, { role: "hotelOwner" }), false);
  check("profile with a 500-letter name", await patch(`/users/${t.uid}`, t.token, { name: "x".repeat(500) }), false);
  check("tourist reads someone else's profile", await req("GET", `/users/${h.uid}`, t.token), false);
  check("admin reads any profile", await req("GET", `/users/${h.uid}`, a.token), true);
  check("admin changes a role", await patch(`/users/${t2.uid}`, a.token, { role: "tourist" }), true);
  check("tourist saves own favourites", await set(`/userData/${t.uid}`, t.token, { favorites: ["p1"], recent: [] }), true);
  check("tourist reads another's favourites", await req("GET", `/userData/${t2.uid}`, t.token), false);

  section("Hotel signs up = request to the admin");
  const bid = "hotel-1";
  const biz = { id: bid, ownerId: h.uid, kind: "hotel", name: "Nile Hotel", city: "cairo", area: "Zamalek", about: "x", phone: "0100",
    imageUrl: null, imageCredit: null, mapUrl: null, openingHours: null, tags: [], policies: null, discountPercent: 0,
    status: "pending", deal: "commission", commissionPercent: 10, monthlyFee: 0, tableCount: 0,
    acceptingOrders: true, offersPickup: true, offersDelivery: false, deliveryFee: 0, minOrder: 0 };
  check("hotel signs up as already approved", await set(`/businesses/${bid}`, h.token, { ...biz, status: "approved" }), false);
  check("hotel signs up with 1% commission", await set(`/businesses/${bid}`, h.token, { ...biz, commissionPercent: 1 }), false);
  check("hotel owner lists a restaurant", await set(`/businesses/${bid}`, h.token, { ...biz, kind: "restaurant" }), false);
  check("hotel signs up for someone else", await set(`/businesses/${bid}`, h.token, { ...biz, ownerId: t.uid }), false);
  check("tourist lists a business", await set(`/businesses/x`, t.token, { ...biz, id: "x", ownerId: t.uid }), false);
  check("hotel with unconfirmed email sends its form", await set(`/businesses/hu-1`, hu.token, { ...biz, id: "hu-1", ownerId: hu.uid }), false);
  check("hotel sends its form (pending request)", await set(`/businesses/${bid}`, h.token, biz), true);
  check("hotel approves itself", await patch(`/businesses/${bid}`, h.token, { status: "approved" }), false);
  check("hotel lowers its commission", await patch(`/businesses/${bid}`, h.token, { commissionPercent: 1 }), false);
  check("hotel gives itself to another owner", await patch(`/businesses/${bid}`, h.token, { ownerId: t.uid }), false);
  check("hotel sets a 95% discount", await patch(`/businesses/${bid}`, h.token, { discountPercent: 95 }), false);
  check("hotel edits its description", await patch(`/businesses/${bid}`, h.token, { about: "Lovely view" }), true);
  check("another tourist edits the hotel", await patch(`/businesses/${bid}`, t.token, { about: "hacked" }), false);

  const rid = "room-1";
  const room = { id: rid, businessId: bid, name: "Double", about: "", pricePerNight: 1000, weekendPrice: null, maxGuests: 2, count: 2,
    amenities: [], active: true, numbers: ["101", "102"] };
  check("hotel adds a room", await set(`/rooms/${rid}`, h.token, room), true);
  check("hotel sets a negative price", await set(`/rooms/${rid}`, h.token, { ...room, pricePerNight: -5 }), false);
  check("hotel moves its room to another hotel", await patch(`/rooms/${rid}`, h.token, { businessId: "hotel-2" }), false);
  check("tourist adds a room to the hotel", await set(`/rooms/r2`, t.token, { ...room, id: "r2" }), false);
  check("hotel closes a room for repairs", await set(`/blocks/b1`, h.token, { id: "b1", roomId: rid, roomNumber: "101", start: now, end: now, reason: "Paint" }), true);
  check("tourist closes the hotel's room", await set(`/blocks/b2`, t.token, { id: "b2", roomId: rid, roomNumber: "102", start: now, end: now, reason: "x" }), false);

  section("Bookings");
  const k = "BK-1";
  const booking = { id: k, businessId: bid, businessName: "Nile Hotel", kind: "hotel", userId: t.uid, userName: "t", roomId: rid,
    roomName: "Double", start: now, end: now, guests: 2, items: [], subtotal: 1000, discount: 0, total: 1000, commission: 100,
    note: "", status: "pending", createdAt: now, roomNumber: null, guestPhone: "", guestEmail: "", type: "table",
    address: "", deliveryFee: 0, readyBy: null, ownerId: h.uid };
  check("tourist books a hotel that isn't approved yet", await set(`/bookings/${k}`, t.token, booking), false);
  check("admin approves the hotel", await patch(`/businesses/${bid}`, a.token, { status: "approved" }), true);
  check("admin sets the deal", await patch(`/businesses/${bid}`, a.token, { deal: "monthly", monthlyFee: 500 }), true);
  check("tourist books as already confirmed", await set(`/bookings/${k}`, t.token, { ...booking, status: "confirmed" }), false);
  check("tourist books in someone else's name", await set(`/bookings/${k}`, t.token, { ...booking, userId: t2.uid }), false);
  check("tourist hides the booking from the hotel", await set(`/bookings/${k}`, t.token, { ...booking, ownerId: t.uid }), false);
  check("tourist with unconfirmed email books", await set(`/bookings/BK-u`, u.token, { ...booking, id: "BK-u", userId: u.uid }), false);
  check("tourist sends a booking request", await set(`/bookings/${k}`, t.token, booking), true);
  const busy = { id: k, businessId: bid, kind: "hotel", roomId: rid, roomNumber: null, start: now, end: now, status: "pending", type: "table" };
  check("tourist writes the taken-dates copy", await set(`/busy/${k}`, t.token, busy), true);
  check("someone fakes a taken date with no booking", await set(`/busy/fake`, t2.token, { ...busy, id: "fake" }), false);
  check("tourist fakes the taken copy as another hotel", await set(`/busy/${k}`, t.token, { ...busy, businessId: "hotel-2" }), false);
  check("hotel sees its bookings", await query("bookings", "ownerId", h.uid, h.token), true);
  check("tourist sees own bookings", await query("bookings", "userId", t.uid, t.token), true);
  check("tourist lists the hotel's bookings", await query("bookings", "ownerId", h.uid, t.token), false);
  check("another tourist reads the booking", await req("GET", `/bookings/${k}`, t2.token), false);
  check("guest (not logged in) reads a booking", await req("GET", `/bookings/${k}`, null), false);
  check("tourist confirms own booking", await patch(`/bookings/${k}`, t.token, { status: "confirmed" }), false);
  check("tourist lowers the price", await patch(`/bookings/${k}`, t.token, { total: 1 }), false);
  check("hotel changes the price after", await patch(`/bookings/${k}`, h.token, { total: 5000 }), false);
  check("hotel jumps straight to completed", await patch(`/bookings/${k}`, h.token, { status: "completed" }), false);
  check("hotel accepts + gives room 101", await patch(`/bookings/${k}`, h.token, { status: "confirmed", roomNumber: "101" }), true);
  check("hotel updates the taken copy", await set(`/busy/${k}`, h.token, { ...busy, status: "confirmed", roomNumber: "101" }), true);
  check("hotel moves guest to room 102", await patch(`/bookings/${k}`, h.token, { roomNumber: "102" }), true);
  check("tourist cancels accepted booking", await patch(`/bookings/${k}`, t.token, { status: "cancelled" }), true);
  check("tourist deletes a booking", await req("DELETE", `/bookings/${k}`, t.token), false);

  section("Test payments");
  const paid = { ...booking, payStatus: "paid", amountPaid: 1000, payRef: "TEST-ABCD2345", cardLast4: "4242", cardBrand: "Visa" };
  check("tourist books paid with a test receipt", await set(`/bookings/PB-1`, t.token, { ...paid, id: "PB-1" }), true);
  check("tourist books with a 20% test deposit", await set(`/bookings/PB-2`, t.token, { ...paid, id: "PB-2", payStatus: "deposit", amountPaid: 200 }), true);
  check("'paid' with no test receipt", await set(`/bookings/PB-3`, t.token, { ...paid, id: "PB-3", payRef: null }), false);
  check("'paid' but paid less than the total", await set(`/bookings/PB-4`, t.token, { ...paid, id: "PB-4", amountPaid: 10 }), false);
  check("paid more than the total", await set(`/bookings/PB-5`, t.token, { ...paid, id: "PB-5", payStatus: "deposit", amountPaid: 5000 }), false);
  check("books as already refunded", await set(`/bookings/PB-6`, t.token, { ...paid, id: "PB-6", payStatus: "refunded" }), false);
  check("'pay at hotel' that claims money paid", await set(`/bookings/PB-7`, t.token, { ...booking, id: "PB-7", payStatus: "unpaid", amountPaid: 300 }), false);
  check("tourist marks a pay-at-hotel booking as paid", await patch(`/bookings/PB-2`, t.token, { payStatus: "paid" }), false);
  check("hotel changes the amount paid", await patch(`/bookings/PB-2`, h.token, { amountPaid: 1 }), false);
  check("hotel 'refunds' but keeps the booking", await patch(`/bookings/PB-1`, h.token, { status: "confirmed", payStatus: "refunded" }), false);
  check("hotel declines + refunds", await patch(`/bookings/PB-1`, h.token, { status: "declined", payStatus: "refunded" }), true);
  check("tourist cancels + gets the deposit back", await patch(`/bookings/PB-2`, t.token, { status: "cancelled", payStatus: "refunded" }), true);

  section("Restaurant orders");
  const rb = "rest-1";
  check("restaurant sends its form", await set(`/businesses/${rb}`, r.token, { ...biz, id: rb, ownerId: r.uid, kind: "restaurant" }), true);
  await patch(`/businesses/${rb}`, a.token, { status: "approved", acceptingOrders: false });
  const order = { ...booking, id: "OR-1", businessId: rb, kind: "restaurant", type: "pickup", roomId: null, end: null, ownerId: r.uid,
    items: [{ name: "Koshary", price: 50, qty: 2 }], total: 100 };
  check("order while kitchen is closed", await set(`/bookings/OR-1`, t.token, order), false);
  await patch(`/businesses/${rb}`, a.token, { acceptingOrders: true });
  check("tourist orders food", await set(`/bookings/OR-1`, t.token, order), true);
  check("restaurant accepts with ready time", await patch(`/bookings/OR-1`, r.token, { status: "confirmed", readyBy: now }), true);
  check("tourist cancels food being cooked", await patch(`/bookings/OR-1`, t.token, { status: "cancelled" }), false);
  check("restaurant marks ready", await patch(`/bookings/OR-1`, r.token, { status: "ready" }), true);
  check("hotel touches the restaurant's order", await patch(`/bookings/OR-1`, h.token, { status: "completed" }), false);
  check("hotel edits the restaurant's menu", await set(`/menu/m1`, h.token, { id: "m1", businessId: rb, name: "x", price: 1 }), false);
  check("restaurant adds a dish", await set(`/menu/m1`, r.token, { id: "m1", businessId: rb, name: "Koshary", about: "", section: "Main dishes", price: 50, active: true, tags: [] }), true);

  section("Reviews");
  const review = { businessId: bid, userId: t.uid, userName: "t", stars: 5, text: "Great", date: now, reply: null };
  check("tourist gives 10 stars", await set(`/reviews/${bid}_${t.uid}`, t.token, { ...review, stars: 10 }), false);
  check("tourist reviews in someone else's name", await set(`/reviews/${bid}_${t2.uid}`, t.token, { ...review, userId: t2.uid }), false);
  check("tourist writes the hotel's reply", await set(`/reviews/${bid}_${t.uid}`, t.token, { ...review, reply: "fake" }), false);
  check("unconfirmed email writes a review", await set(`/reviews/${bid}_${u.uid}`, u.token, { ...review, userId: u.uid }), false);
  check("tourist writes a review", await set(`/reviews/${bid}_${t.uid}`, t.token, review), true);
  check("hotel replies", await patch(`/reviews/${bid}_${t.uid}`, h.token, { reply: "Thanks!" }), true);
  check("hotel changes the stars", await patch(`/reviews/${bid}_${t.uid}`, h.token, { stars: 1 }), false);
  check("hotel deletes a bad review", await req("DELETE", `/reviews/${bid}_${t.uid}`, h.token), false);

  section("Safety reports");
  const rep = { id: "TP-1", userId: t.uid, type: "Scam", description: "Taxi overcharged", createdAt: now, status: "received" };
  check("tourist sends a report", await set(`/reports/TP-1`, t.token, rep), true);
  check("guest (no account) sends a report", await set(`/reports/TP-2`, null, { ...rep, id: "TP-2", userId: "guest" }), true);
  check("report sent in someone else's name", await set(`/reports/TP-3`, t.token, { ...rep, id: "TP-3", userId: t2.uid }), false);
  check("empty report", await set(`/reports/TP-4`, t.token, { ...rep, id: "TP-4", description: "" }), false);
  check("tourist closes own report", await patch(`/reports/TP-1`, t.token, { status: "closed" }), false);
  check("another tourist reads the report", await req("GET", `/reports/TP-1`, t2.token), false);
  check("admin moves report to in review", await patch(`/reports/TP-1`, a.token, { status: "in_review" }), true);

  section("Photos");
  const pic = { id: "img-1", ownerId: h.uid, data: "aGVsbG8=", createdAt: now };
  check("hotel uploads a photo", await set("/images/img-1", h.token, pic), true);
  check("everyone sees the photo", await req("GET", "/images/img-1", null), true);
  check("tourist uploads a photo", await set("/images/img-2", t.token, { ...pic, id: "img-2", ownerId: t.uid }), false);
  check("unconfirmed hotel uploads a photo", await set("/images/img-3", hu.token, { ...pic, id: "img-3", ownerId: hu.uid }), false);
  check("photo over 1 MB", await set("/images/img-4", h.token, { ...pic, id: "img-4", data: "x".repeat(960000) }), false);
  check("hotel replaces someone's photo", await set("/images/img-1", r.token, { ...pic, ownerId: r.uid }), false);
  check("another partner deletes the photo", await req("DELETE", "/images/img-1", r.token), false);
  check("admin uploads a place photo", await set("/images/img-5", a.token, { ...pic, id: "img-5", ownerId: a.uid }), true);

  section("Notifications");
  const note = (id, to, from, kind, refId) => ({ id, to, from, kind, title: "Hi", body: "x", refId, createdAt: now, read: false });
  check("tourist tells the hotel about the booking", await set("/notifications/n1", t.token, note("n1", h.uid, t.uid, "booking", k)), true);
  check("hotel tells the tourist it accepted", await set("/notifications/n2", h.token, note("n2", t.uid, h.uid, "booking", k)), true);
  check("stranger sends a booking notice", await set("/notifications/n3", t2.token, note("n3", h.uid, t2.uid, "booking", k)), false);
  check("notice pretending to be from someone else", await set("/notifications/n4", t.token, note("n4", h.uid, h.uid, "booking", k)), false);
  check("tourist spams another tourist", await set("/notifications/n5", t.token, note("n5", t2.uid, t.uid, "booking", k)), false);
  check("restaurant asks the team to approve it", await set("/notifications/n6", r.token, note("n6", "admin", r.uid, "partner", rb)), true);
  check("someone asks approval for another's business", await set("/notifications/n7", t.token, note("n7", "admin", t.uid, "partner", rb)), false);
  check("tourist sends an approval notice", await set("/notifications/n8", t.token, note("n8", h.uid, t.uid, "approval", bid)), false);
  check("admin tells the hotel it's approved", await set("/notifications/n9", a.token, note("n9", h.uid, a.uid, "approval", bid)), true);
  check("tourist tells the team about a report", await set("/notifications/n10", t.token, note("n10", "admin", t.uid, "report", "TP-1")), true);
  check("hotel tells the tourist about the reply", await set("/notifications/n11", h.token, note("n11", t.uid, h.uid, "review", bid + "_" + t.uid)), true);
  check("hotel reads its notification", await req("GET", "/notifications/n1", h.token), true);
  check("tourist reads the hotel's notification", await req("GET", "/notifications/n1", t2.token), false);
  check("admin reads the team inbox", await query("notifications", "to", "admin", a.token), true);
  check("hotel reads the team inbox", await query("notifications", "to", "admin", h.token), false);
  check("hotel lists its own notifications", await query("notifications", "to", h.uid, h.token), true);
  check("hotel marks it read", await patch("/notifications/n1", h.token, { read: true }), true);
  check("hotel rewrites the text", await patch("/notifications/n1", h.token, { title: "changed" }), false);

  section("Places");
  check("everyone reads places", (await req("GET", `/places/p1`, null)) === 403 ? 403 : 200, true);
  check("tourist adds a place", await set(`/places/p1`, t.token, { name: "x" }), false);
  check("admin adds a place", await set(`/places/p1`, a.token, { name: "New museum" }), true);

  console.log(`\n${pass} passed, ${fail} failed.`);
  process.exit(fail ? 1 : 0);
})().catch((e) => { console.log("STOPPED: " + e.message); process.exit(1); });
