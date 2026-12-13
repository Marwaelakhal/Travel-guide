// Checks if what the tourist said is close enough to the Arabic phrase.
// Beginners won't be perfect, so small differences are accepted.

/// Removes vowel marks and punctuation and unifies letters that speech
/// engines write in different ways (أ إ آ -> ا, ة -> ه, ى -> ي).
String normalizeArabic(String s) => s
    .replaceAll(RegExp(r"[ً-ْـ]"), "") // tashkeel + tatweel
    .replaceAll(RegExp(r"[أإآ]"), "ا")
    .replaceAll("ة", "ه")
    .replaceAll("ى", "ي")
    .replaceAll(RegExp(r"[^ء-ي\s]"), "") // keep Arabic letters only
    .replaceAll(RegExp(r"\s+"), " ")
    .trim();

int _distance(String a, String b) {
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = [i, ...List.filled(b.length, 0)];
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = [
        prev[j] + 1,
        cur[j - 1] + 1,
        prev[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    prev = cur;
  }
  return prev[b.length];
}

/// 0.0 (nothing alike) to 1.0 (exactly the same).
double arabicSimilarity(String said, String expected) {
  final a = normalizeArabic(said).replaceAll(" ", "");
  final b = normalizeArabic(expected).replaceAll(" ", "");
  if (a.isEmpty || b.isEmpty) return 0;
  if (a.contains(b)) return 1;
  final longest = a.length > b.length ? a.length : b.length;
  return 1 - _distance(a, b) / longest;
}

/// true when the tourist said the phrase well enough.
bool saidCorrectly(String said, String expected) =>
    arabicSimilarity(said, expected) >= 0.7;
