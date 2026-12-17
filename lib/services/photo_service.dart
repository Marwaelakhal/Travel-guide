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

/// Turns a picked photo into a JPEG.
Uint8List shrinkPhoto(Uint8List bytes) {
  final photo = img.decodeImage(bytes);
  if (photo == null) {
    throw const PhotoException("This file is not a photo. Pick a JPG or PNG.");
  }
  return img.encodeJpg(photo, quality: 80);
}
