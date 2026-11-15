import "package:flutter/material.dart";
import "package:url_launcher/url_launcher.dart";

Future<void> openLink(BuildContext context, String url) async {
  final ok = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Could not open $url")));
  }
}

Future<void> callNumber(BuildContext context, String number) async {
  final ok = await launchUrl(Uri(scheme: "tel", path: number));
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Call $number from your phone")));
  }
}
