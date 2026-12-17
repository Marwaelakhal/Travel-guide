// BACKEND 2 – Photo upload
import "package:flutter_test/flutter_test.dart";
import "package:travel_guide/services/photo_service.dart";

void main() {
  test("an uploaded photo is told apart from a web link", () {
    expect(isUploadedPhoto("${photoPrefix}1"), isTrue);
    expect(isUploadedPhoto("https://example.com/a.jpg"), isFalse);
    expect(isUploadedPhoto(null), isFalse);
  });
}
