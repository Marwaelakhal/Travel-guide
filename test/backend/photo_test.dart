// BACKEND 2 – Photo upload
import "dart:math";
import "dart:typed_data";

import "package:flutter_test/flutter_test.dart";
import "package:image/image.dart" as img;
import "package:travel_guide/services/data_store.dart";
import "package:travel_guide/services/photo_service.dart";

/// Keeps what would be saved in Firestore.
class MemoryStore implements DataStore {
  final docs = <String, Map<String, dynamic>>{};
  @override
  Future<void> put(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) async => docs["$collection/$id"] = data;
  @override
  Future<void> remove(String collection, String id) async =>
      docs.remove("$collection/$id");
}

Uint8List _photo(int width, int height) =>
    Uint8List.fromList(img.encodePng(img.Image(width: width, height: height)));

void main() {
  test("an uploaded photo is told apart from a web link", () {
    expect(isUploadedPhoto("${photoPrefix}1"), isTrue);
    expect(isUploadedPhoto("https://example.com/a.jpg"), isFalse);
    expect(isUploadedPhoto(null), isFalse);
  });

  test("a photo is turned into a JPEG", () {
    final out = shrinkPhoto(_photo(40, 30));
    expect(img.decodeJpg(out)!.width, 40);
  });

  test("a file that isn't a photo is refused", () {
    expect(
      () => shrinkPhoto(Uint8List.fromList([1, 2, 3, 4])),
      throwsA(isA<PhotoException>()),
    );
  });

  test("a big photo is made smaller, wide or tall", () {
    expect(img.decodeImage(shrinkPhoto(_photo(3000, 2000)))!.width, 1280);
    expect(img.decodeImage(shrinkPhoto(_photo(2000, 3000)))!.height, 1280);
  });

  test("a photo full of detail still fits in the database", () {
    final random = Random(1);
    final busy = img.Image(width: 1400, height: 1400);
    for (final p in busy) {
      p.setRgb(random.nextInt(256), random.nextInt(256), random.nextInt(256));
    }
    final out = shrinkPhoto(Uint8List.fromList(img.encodePng(busy)));
    expect(out.length, lessThanOrEqualTo(maxPhotoBytes));
    expect(img.decodeImage(out)!.width, lessThan(1280));
  });

  test("upload gives a link that loads the photo", () async {
    final s = LocalPhotoService();
    final link = await s.upload("hotel", _photo(40, 30));
    expect(isUploadedPhoto(link), isTrue);
    expect(img.decodeImage((await s.load(link))!)!.width, 40);
    expect(await s.load("https://example.com/a.jpg"), isNull);
  });

  test("guests can't upload", () {
    expect(
      () => LocalPhotoService().upload("guest", _photo(40, 30)),
      throwsA(isA<PhotoException>()),
    );
  });

  test("an uploaded photo is saved with its owner", () async {
    final store = MemoryStore();
    await LocalPhotoService(store: store).upload("hotel", _photo(40, 30));
    expect(store.docs.keys.single, startsWith("images/"));
    expect(store.docs.values.single["ownerId"], "hotel");
  });

  test("a photo is loaded back from the database", () async {
    final store = MemoryStore();
    final link = await LocalPhotoService(store: store)
        .upload("hotel", _photo(40, 30));
    // A fresh app (empty cache) reads it from the saved document.
    final fresh = LocalPhotoService(
      fetch: (id) async => store.docs["images/$id"],
    );
    expect(img.decodeImage((await fresh.load(link))!)!.width, 40);
  });

  test("after a connection error the photo is tried again", () async {
    final store = MemoryStore();
    final link = await LocalPhotoService(store: store)
        .upload("hotel", _photo(40, 30));
    var online = false;
    final s = LocalPhotoService(
      fetch: (id) async =>
          online ? store.docs["images/$id"] : throw Exception("offline"),
    );
    expect(await s.load(link), isNull);
    online = true;
    expect(await s.load(link), isNotNull);
  });
}
