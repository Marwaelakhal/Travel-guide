// Photos from a link (https://…) or uploaded to Rihla (rafiq-img:…), and the
// form field that lets partners and the admin upload one.
import "dart:typed_data";

import "package:image_picker/image_picker.dart";
import "package:material_ui/material_ui.dart";

import "../services/auth_service.dart";
import "../services/photo_service.dart";
import "../theme.dart";

/// Shows any photo link; [fallback] while loading or if it can't be shown.
class AnyPhoto extends StatelessWidget {
  final String url;
  final Widget fallback;
  final double? width;
  final double? height;
  final BoxFit fit;

  const AnyPhoto(
    this.url, {
    super.key,
    required this.fallback,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (isUploadedPhoto(url)) {
      return FutureBuilder<Uint8List?>(
        future: photos.load(url),
        builder: (_, snap) {
          final bytes = snap.data;
          if (bytes == null) return fallback;
          return Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => fallback,
          );
        },
      );
    }
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      // On web, still show photos from sites that block canvas use.
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : fallback,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

/// Accepts an https:// link or an uploaded photo.
String? photoLinkProblem(String? v) {
  final s = (v ?? "").trim();
  if (s.isEmpty || isUploadedPhoto(s) || s.startsWith("https://")) return null;
  return "Must start with https://";
}

/// "Upload photo" from the phone or computer, or paste a link.
/// The result (a link) goes into [controller].
class PhotoField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  const PhotoField({super.key, required this.controller, this.label = "Photo"});

  @override
  State<PhotoField> createState() => _PhotoFieldState();
}

class _PhotoFieldState extends State<PhotoField> {
  bool _busy = false;

  String get _value => widget.controller.text.trim();

  Future<void> _upload() async {
    final me = auth.currentUser.value;
    if (me == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return; // closed the picker
      setState(() => _busy = true);
      final link = await photos.upload(me.id, await file.readAsBytes());
      widget.controller.text = link;
      messenger.showSnackBar(const SnackBar(content: Text("Photo uploaded.")));
    } on PhotoException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Couldn't open the photo. Try another one."),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = Container(
      color: AppColors.mintLight,
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, color: AppColors.muted),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final uploaded = isUploadedPhoto(_value);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 96,
                      height: 72,
                      child: _value.isEmpty
                          ? preview
                          : AnyPhoto(_value, fallback: preview),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          key: const Key("upload-photo"),
                          onPressed: _busy ? null : _upload,
                          icon: _busy
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.upload),
                          label: Text(_busy ? "Uploading…" : "Upload photo"),
                        ),
                        if (_value.isNotEmpty)
                          TextButton.icon(
                            onPressed: _busy ? null : widget.controller.clear,
                            icon: const Icon(Icons.close),
                            label: const Text("Remove"),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (uploaded)
                const Text(
                  "Uploaded from your device.",
                  style: TextStyle(color: AppColors.muted),
                )
              else
                TextFormField(
                  controller: widget.controller,
                  validator: photoLinkProblem,
                  decoration: const InputDecoration(
                    hintText: "…or paste a photo link (https://…)",
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
