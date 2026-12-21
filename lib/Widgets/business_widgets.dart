import "package:material_ui/material_ui.dart";

import "../models/business.dart";
import "../theme.dart";
import "../Utils/links.dart";
import "common.dart";
import "figma.dart";

String shortDate(DateTime d) {
  const m = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];
  return "${d.day} ${m[d.month - 1]} ${d.year}";
}

String timeOf(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return "$h:${d.minute.toString().padLeft(2, "0")} ${d.hour < 12 ? "AM" : "PM"}";
}

/// Business photo, or an icon when there is none.
class BusinessPhoto extends StatelessWidget {
  final Business b;
  final double? width, height;
  final double radius;
  const BusinessPhoto(
    this.b, {
    super.key,
    this.width,
    this.height,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SizedBox(
      width: width,
      height: height,
      child: b.imageUrl == null
          ? ColoredBox(
              color: AppColors.mint,
              child: Icon(
                b.isHotel ? Icons.hotel : Icons.restaurant,
                color: AppColors.ink,
                size: 32,
              ),
            )
          : NetPhoto(b.imageUrl!),
    ),
  );
}

class Stars extends StatelessWidget {
  final double value;
  final double size;
  const Stars(this.value, {super.key, this.size = 16});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 1; i <= 5; i++)
        Icon(
          value >= i
              ? Icons.star
              : value >= i - 0.5
              ? Icons.star_half
              : Icons.star_border,
          size: size,
          color: AppColors.gold,
        ),
    ],
  );
}

class BookingStatusPill extends StatelessWidget {
  final BookingStatus status;

  /// Custom wording (e.g. "Preparing" for a food order).
  final String? text;
  const BookingStatusPill(this.status, {super.key, this.text});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      BookingStatus.pending => (
        const Color(0xFFFFF1D6),
        const Color(0xFF8A5A00),
      ),
      BookingStatus.confirmed => (
        const Color(0xFFDDF3E4),
        const Color(0xFF1E6B3A),
      ),
      BookingStatus.ready => (const Color(0xFFDCEF7A), AppColors.ink),
      BookingStatus.checkedIn => (
        const Color(0xFFDCEBFA),
        const Color(0xFF1B4F8A),
      ),
      BookingStatus.completed => (AppColors.mintLight, AppColors.ink),
      _ => (AppColors.redSoft, AppColors.red),
    };
    return Pill(text ?? status.label, color: bg, textColor: fg);
  }
}

/// One booking with its details; [actions] are the buttons for whoever looks.
/// How a booking is paid: in the app (test) or at the place.
class PayLine extends StatelessWidget {
  final Booking b;
  const PayLine(this.b, {super.key});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (b.payStatus) {
      PayStatus.paid => (Icons.check_circle, const Color(0xFF1E6B3A)),
      PayStatus.deposit => (Icons.timelapse, const Color(0xFF8A5A14)),
      PayStatus.refunded => (Icons.undo, AppColors.muted),
      PayStatus.unpaid => (Icons.payments_outlined, AppColors.ink),
    };
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              b.paymentText(egp) +
                  (b.cardLast4 == null
                      ? ""
                      : " · ${b.cardBrand} ···· ${b.cardLast4}") +
                  (b.payRef == null ? "" : " (test)"),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BookingCard extends StatelessWidget {
  final Booking b;
  final bool showBusiness;
  final bool showGuest;
  final bool showCommission;
  final List<Widget> actions;
  const BookingCard(
    this.b, {
    super.key,
    this.showBusiness = false,
    this.showGuest = false,
    this.showCommission = false,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final when = b.kind == BusinessKind.hotel
        ? "${shortDate(b.start)} → ${shortDate(b.end!)} · ${b.nights} night${b.nights == 1 ? "" : "s"}"
        : b.isOrder
        ? "${b.type.label} order · ${shortDate(b.createdAt)} at ${timeOf(b.createdAt)}"
              "${b.readyBy != null && (b.status == BookingStatus.confirmed) ? " · ready by ${timeOf(b.readyBy!)}" : ""}"
        : "Table · ${shortDate(b.start)} at ${timeOf(b.start)}";
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  b.kind == BusinessKind.hotel ? Icons.hotel : Icons.restaurant,
                  color: AppColors.ink,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    showBusiness
                        ? b.businessName
                        : (showGuest ? b.userName : b.businessName),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                BookingStatusPill(b.status, text: b.statusText),
              ],
            ),
            if (showBusiness && showGuest)
              Text(
                "Guest: ${b.userName}",
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            const SizedBox(height: 6),
            if (b.roomName != null)
              Text(
                b.roomNumber == null
                    ? b.roomName!
                    : "${b.roomName!} · Room ${b.roomNumber}",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            Text(when),
            if (!b.isOrder)
              Text(
                "${b.guests} ${b.kind == BusinessKind.hotel ? "guest" : "person"}${b.guests == 1 ? "" : "s"}",
              ),
            if (b.address.isNotEmpty) Text("Deliver to: ${b.address}"),
            for (final l in b.items)
              Text("• ${l.qty} × ${l.name}  (${egp(l.total)})"),
            if (b.note.isNotEmpty)
              Text(
                "Note: ${b.note}",
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
            const SizedBox(height: 6),
            if (b.deliveryFee > 0)
              Text("Delivery fee ${egp(b.deliveryFee)} (included)"),
            if (b.total > 0)
              Text(
                b.discount > 0
                    ? "Total ${egp(b.total)} (saved ${egp(b.discount)})"
                    : "Total ${egp(b.total)}",
                style: const TextStyle(fontWeight: FontWeight.w700),
              )
            else
              const Text(
                "Table only – order when you arrive",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            if (b.total > 0) PayLine(b),
            if (showCommission && b.total > 0)
              Text(
                "Rihla ${egp(b.commission)} · partner receives ${egp(b.partnerGets)}",
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            Text(
              "Booking ${b.id}",
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
            if (showGuest &&
                (b.guestPhone.isNotEmpty || b.guestEmail.isNotEmpty))
              Wrap(
                spacing: 4,
                children: [
                  if (b.guestPhone.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => callNumber(context, b.guestPhone),
                      icon: const Icon(Icons.call_outlined, size: 18),
                      label: Text(b.guestPhone),
                    ),
                  if (b.guestEmail.isNotEmpty)
                    TextButton.icon(
                      onPressed: () =>
                          openLink(context, "mailto:${b.guestEmail}"),
                      icon: const Icon(Icons.mail_outline, size: 18),
                      label: const Text("Email guest"),
                    ),
                ],
              ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A big number with a label, for dashboards.
class StatBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const StatBox(this.icon, this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.mint,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(icon, color: AppColors.ink),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: serif(size: 24)),
        ),
        Text(
          label,
          maxLines: 2,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
      ],
    ),
  );
}

Widget statGrid(List<Widget> boxes) => GridView.count(
  crossAxisCount: 2,
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  mainAxisSpacing: 12,
  crossAxisSpacing: 12,
  childAspectRatio: 1.25,
  children: boxes,
);

/// Shows a short message; a new one replaces the old one at once.
void showSnack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
