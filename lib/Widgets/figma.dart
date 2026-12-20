// FRONTEND – shared pieces of the Figma look: real photos, curved photo
// headers, the mint card and labeled fields.
import "package:material_ui/material_ui.dart";

import "../theme.dart";
import "photo.dart";

/// Real photos of Egypt from Wikimedia Commons (free licenses).
/// Each entry: the photo link and who took it (the license needs the credit).
class Photos {
  static const _w = "https://upload.wikimedia.org/wikipedia/commons/thumb/";

  static const nileFelucca = (
    url:
        "${_w}f/f8/Felucca%2C_sunset_%286201733590%29.jpg/960px-Felucca%2C_sunset_%286201733590%29.jpg",
    credit: "Arian Zwegers, CC BY 2.0",
  );
  static const sphinx = (
    url:
        "${_w}a/ad/Great_Sphinx_of_Giza%2C_Giza%2C_Egypt6.jpg/960px-Great_Sphinx_of_Giza%2C_Giza%2C_Egypt6.jpg",
    credit: "Diego Delso, CC BY-SA 3.0",
  );
  static const balloons = (
    url:
        "${_w}1/13/Two_hot_air_balloons_at_sunrise_over_fields_in_Luxor%2C_Egypt.jpg/960px-Two_hot_air_balloons_at_sunrise_over_fields_in_Luxor%2C_Egypt.jpg",
    credit: "Ahmed22008, CC BY-SA 4.0",
  );
  static const camelPyramids = (
    url:
        "${_w}f/f0/Camel_and_the_pyramids.jpg/960px-Camel_and_the_pyramids.jpg",
    credit: "kallerna, CC BY-SA 3.0",
  );
  static const muizzNight = (
    url:
        "${_w}7/7c/Mohamed_Abdelzaher-Cairo_street.jpg/960px-Mohamed_Abdelzaher-Cairo_street.jpg",
    credit: "Mohamed abdelzaher, CC BY-SA 4.0",
  );
  static const muizzPeople = (
    url:
        "${_w}7/7d/Al_Moez_Street-_Old_Cairo-_November_2014-_Photo_13.JPG/960px-Al_Moez_Street-_Old_Cairo-_November_2014-_Photo_13.JPG",
    credit: "Mohammad Gamal Salama, CC BY-SA 4.0",
  );
  static const tanoura = (
    url:
        "${_w}f/f5/THE_EGYPTIAN_TANOURA_FOLKLORIC_DANCE.jpg/960px-THE_EGYPTIAN_TANOURA_FOLKLORIC_DANCE.jpg",
    credit: "Ahmed Emad Hamdy, CC BY-SA 4.0",
  );
  static const feluccas = (
    url:
        "${_w}b/be/Feluccas_and_The_Nile_at_sunset_%2814284288808%29.jpg/960px-Feluccas_and_The_Nile_at_sunset_%2814284288808%29.jpg",
    credit: "Jorge Láscar, CC BY 2.0",
  );
  static const spices = (
    url:
        "${_w}6/61/%2BDer_Gew%C3%BCrzmarkt_in_Assuan._01.jpg/960px-%2BDer_Gew%C3%BCrzmarkt_in_Assuan._01.jpg",
    credit: "Holger Uwe Schmitt, CC BY-SA 4.0",
  );
  static const nubian = (
    url:
        "${_w}9/96/Nubian_House%2C_Nagaa_Suhayl_Gharb%2C_AG%2C_EGY_%2848026709012%29.jpg/960px-Nubian_House%2C_Nagaa_Suhayl_Gharb%2C_AG%2C_EGY_%2848026709012%29.jpg",
    credit: "Warren LeMay, CC0",
  );
  static const luxorNight = (
    url:
        "${_w}6/68/Luxor_Temple_at_night%2C_Luxor%2C_Egypt.jpg/960px-Luxor_Temple_at_night%2C_Luxor%2C_Egypt.jpg",
    credit: "Vyacheslav Argenberg, CC BY 4.0",
  );
  static const pyramidsDusk = (
    url:
        "${_w}9/96/Pyramids_of_the_Giza_Necropolis.jpg/960px-Pyramids_of_the_Giza_Necropolis.jpg",
    credit: "KennyOMG, CC BY-SA 4.0",
  );
}

/// A photo from the internet. Shows a soft color while it loads or when
/// there is no internet, so the layout never breaks.
class NetPhoto extends StatelessWidget {
  final String url;
  final Color fallback;
  const NetPhoto(
    this.url, {
    super.key,
    this.fallback = const Color(0xFFD9B48A),
  });

  @override
  Widget build(BuildContext context) {
    final box = ColoredBox(color: fallback, child: const SizedBox.expand());
    return AnyPhoto(
      url,
      fallback: box,
      width: double.infinity,
      height: double.infinity,
    );
  }
}

/// Bottom edge of the Figma headers: white sweeps up from the left.
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..lineTo(s.width, 0)
    ..lineTo(s.width, s.height)
    ..quadraticBezierTo(s.width * 0.30, s.height * 0.96, 0, s.height * 0.70)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Big photo at the top of a screen with a darker fade, a curved bottom
/// edge and (optionally) a title and subtitle on it.
class CurvedPhotoHeader extends StatelessWidget {
  final String url;
  final double height;
  final String? title;
  final String? subtitle;
  final String? credit;
  final bool curved;
  final Widget? child;

  /// Shows the Rihla logo above the title.
  final bool logo;
  const CurvedPhotoHeader({
    super.key,
    required this.url,
    this.height = 340,
    this.title,
    this.subtitle,
    this.credit,
    this.curved = true,
    this.child,
    this.logo = false,
  });

  @override
  Widget build(BuildContext context) {
    final stack = Stack(
      fit: StackFit.expand,
      children: [
        NetPhoto(url),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x66000000), Color(0x22000000), Color(0x00000000)],
            ),
          ),
        ),
        if (title != null)
          Positioned(
            left: 20,
            right: 20,
            top: MediaQuery.paddingOf(context).top + (logo ? 18 : 56),
            child: Column(
              children: [
                if (logo) ...[
                  Image.asset(
                    "assets/brand/medallion.png",
                    width: 64,
                    height: 64,
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: serif(
                    size: 34,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    style: serif(
                      size: 15,
                      weight: FontWeight.w500,
                      color: Colors.white,
                      style: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
        ?child,
        if (credit != null)
          Positioned(
            right: 10,
            top: MediaQuery.paddingOf(context).top + 8,
            child: Text(
              "Photo: $credit",
              style: const TextStyle(color: Colors.white70, fontSize: 9),
            ),
          ),
      ],
    );
    return SizedBox(
      height: height,
      child: curved ? ClipPath(clipper: _WaveClipper(), child: stack) : stack,
    );
  }
}

/// The mint card that holds the forms in the Figma.
class MintCard extends StatelessWidget {
  final Widget child;
  const MintCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
    decoration: BoxDecoration(
      color: AppColors.mint,
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Color(0x22000000),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: child,
  );
}

/// A label above a text field, like "Email Address" in the Figma.
class LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final Iterable<String>? autofill;
  final void Function(String)? onSubmitted;
  const LabeledField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.keyboard,
    this.validator,
    this.suffix,
    this.autofill,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboard,
          autofillHints: autofill,
          validator: validator,
          onFieldSubmitted: onSubmitted,
          decoration: InputDecoration(hintText: hint, suffixIcon: suffix),
        ),
      ],
    ),
  );
}

/// Small text + underlined link, like "Don't have an account? Create one".
class TextLink extends StatelessWidget {
  final String text;
  final String link;
  final VoidCallback onTap;
  const TextLink({
    super.key,
    required this.text,
    required this.link,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          minimumSize: const Size(44, 44),
          foregroundColor: AppColors.ink,
        ),
        child: Text(
          link,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}

/// Login, sign-up and password screens on a computer: the Nile photo fills
/// the window and the form floats in the middle. Phones are unchanged.
class AuthBackdrop extends StatelessWidget {
  final Widget child;
  const AuthBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < 700) return child;
      return Stack(
        fit: StackFit.expand,
        children: [
          NetPhoto(Photos.nileFelucca.url, fallback: AppColors.ink),
          const ColoredBox(color: Color(0x55000000)),
          Center(
            child: Container(
              width: 480,
              height: box.maxHeight - 64,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(color: Color(0x44000000), blurRadius: 30),
                ],
              ),
              child: child,
            ),
          ),
        ],
      );
    },
  );
}
