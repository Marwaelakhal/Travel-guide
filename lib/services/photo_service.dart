// BACKEND 2 – photos people upload from their phone or computer.
// Firebase's free plan has no file storage, so each photo is made small
// (at most 1280 px, JPEG) and saved in Firestore: images/{id}. A listing keeps
// the link "rafiq-img:{id}" in its imageUrl, next to normal https:// links.
import "dart:typed_data";

import "package:image/image.dart" as img;

/// Start of the link to a photo uploaded to Rihla.
const photoPrefix = "rafiq-img:";

bool isUploadedPhoto(String? url) => url != null && url.startsWith(photoPrefix);

/// Thrown with a message that is safe to show on screen.
class PhotoException implements Exception {
  final String message;
  const PhotoException(this.message);
  @override
  String toString() => message;
}

/// Saved photos must stay under Firestore's 1 MB per document.
const maxPhotoBytes = 650 * 1024;

/// Makes a photo small enough to save: shrinks it step by step until it fits.
Uint8List shrinkPhoto(Uint8List bytes) {
  final photo = img.decodeImage(bytes);
  if (photo == null) {
    throw const PhotoException("This file is not a photo. Pick a JPG or PNG.");
  }
  for (final (size, quality) in const [
    (1280, 80),
    (1024, 72),
    (800, 65),
    (640, 60),
  ]) {
    final big = photo.width > size || photo.height > size;
    final resized = !big
        ? photo
        : photo.width >= photo.height
        ? img.copyResize(photo, width: size)
        : img.copyResize(photo, height: size);
    final out = img.encodeJpg(resized, quality: quality);
    if (out.length <= maxPhotoBytes) return out;
  }
  throw const PhotoException("This photo is too big. Try another one.");
}
