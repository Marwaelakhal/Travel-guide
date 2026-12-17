// BACKEND 2 – photos people upload from their phone or computer.
// Firebase's free plan has no file storage, so each photo is made small
// (at most 1280 px, JPEG) and saved in Firestore: images/{id}. A listing keeps
// the link "rafiq-img:{id}" in its imageUrl, next to normal https:// links.
import "dart:convert";

import "package:flutter/foundation.dart";
import "package:image/image.dart" as img;

import "data_store.dart";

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

/// Any photo backend implements this.
abstract class PhotoService {
  /// Shrinks and saves a photo; returns its link ("rafiq-img:…").
  Future<String> upload(String ownerId, Uint8List bytes);

  /// The photo behind a "rafiq-img:" link (null if it can't be found).
  Future<Uint8List?> load(String url);
}

class LocalPhotoService implements PhotoService {
  /// [store] saves (Firebase in the app); [fetch] reads one saved photo.
  /// Both null = memory only (tests).
  LocalPhotoService({this.store, this.fetch});

  final DataStore? store;
  final Future<Map<String, dynamic>?> Function(String id)? fetch;
  final _cache = <String, Future<Uint8List?>>{};
  int _seq = 0;

  @override
  Future<String> upload(String ownerId, Uint8List bytes) async {
    if (ownerId.isEmpty || ownerId == "guest") {
      throw const PhotoException("Log in to upload photos.");
    }
    final small = await compute(shrinkPhoto, bytes);
    final id = "img-${DateTime.now().microsecondsSinceEpoch}-${_seq++}";
    try {
      await store?.put("images", id, {
        "id": id,
        "ownerId": ownerId,
        "data": base64Encode(small),
        "createdAt": DateTime.now().toIso8601String(),
      });
    } on SaveException catch (e) {
      throw PhotoException(e.message);
    }
    _cache[id] = Future.value(small);
    return "$photoPrefix$id";
  }

  @override
  Future<Uint8List?> load(String url) {
    if (!isUploadedPhoto(url)) return Future.value(null);
    final id = url.substring(photoPrefix.length);
    return _cache.putIfAbsent(id, () async {
      try {
        final data = (await fetch?.call(id))?["data"];
        return data is String ? base64Decode(data) : null;
      } catch (e) {
        _cache.remove(id); // try again next time
        debugPrint("Rihla: can't load photo $id: $e");
        return null;
      }
    });
  }
}

/// The app's photo service (Firebase is plugged in by main()).
PhotoService photos = LocalPhotoService();
