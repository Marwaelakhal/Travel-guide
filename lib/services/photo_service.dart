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

/// The longest side of a saved photo.
const maxPhotoSide = 1280;

/// Makes a photo small enough to save.
Uint8List shrinkPhoto(Uint8List bytes) {
  final photo = img.decodeImage(bytes);
  if (photo == null) {
    throw const PhotoException("This file is not a photo. Pick a JPG or PNG.");
  }
  final big = photo.width > maxPhotoSide || photo.height > maxPhotoSide;
  final resized = !big
      ? photo
      : photo.width >= photo.height
      ? img.copyResize(photo, width: maxPhotoSide)
      : img.copyResize(photo, height: maxPhotoSide);
  return img.encodeJpg(resized, quality: 80);
}
