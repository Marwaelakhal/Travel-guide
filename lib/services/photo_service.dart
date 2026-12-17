// BACKEND 2 – photos people upload from their phone or computer.
// Firebase's free plan has no file storage, so each photo is made small
// (at most 1280 px, JPEG) and saved in Firestore: images/{id}. A listing keeps
// the link "rafiq-img:{id}" in its imageUrl, next to normal https:// links.

/// Start of the link to a photo uploaded to Rihla.
const photoPrefix = "rafiq-img:";

bool isUploadedPhoto(String? url) => url != null && url.startsWith(photoPrefix);
