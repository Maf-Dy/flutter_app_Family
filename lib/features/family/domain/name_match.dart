import 'dart:math';

import '../../room/domain/room.dart';

/// Finds the name someone means when they type it from memory: they only heard
/// it read out, so the spelling, the alphabet (Salah / صلاح) or half of the
/// name may differ. Returns the index in [names], or null when nothing is
/// close or two different names are equally close.
int? closestName(String typed, List<String> names) {
  final key = Room.matchKey(typed);
  if (key.isEmpty) return null;
  final keys = [for (final n in names) Room.matchKey(n)];

  int? only(bool Function(int i) test) {
    int? found;
    for (var i = 0; i < names.length; i++) {
      if (!test(i)) continue;
      if (found != null && keys[found] != keys[i]) return null;
      found ??= i;
    }
    return found;
  }

  final exact = only((i) => keys[i] == key);
  if (exact != null) return exact;

  final distances = [for (final k in keys) _distance(key, k)];
  // Short names are too easy to confuse: Adel can be Adele, but Mona is not Mina.
  final allowed = key.length >= 8 ? 2 : (key.length >= 4 ? 1 : 0);
  bool near(int i) => distances[i] <= allowed && (key.length > 4 || keys[i].length != key.length);
  final close = [
    for (var i = 0; i < names.length; i++)
      if (near(i)) distances[i],
  ];
  if (close.isNotEmpty) return only((i) => near(i) && distances[i] == close.reduce(min));

  final sound = _sound(typed);
  final sounds = [for (final n in names) _sound(n)];
  bool sounded(int i) => sounds[i] == sound && sound.length >= (_sameScript(typed, names[i]) ? 3 : 2);
  if (Iterable<int>.generate(names.length).any(sounded)) return only(sounded);

  // "Salah" for "Mohamed Salah": every word typed is a word of the name.
  final words = _words(typed);
  if (words.isEmpty || words.every((w) => w.length < 3)) return null;
  return only((i) {
    final parts = _words(names[i]);
    return words.every(
      (w) => parts.any((p) => p == w || (_sound(p) == _sound(w) && _sound(w).length >= (_sameScript(p, w) ? 3 : 2))),
    );
  });
}

List<String> _words(String name) => [
  for (final w in Room.tidy(name).split(RegExp(r'[\s\-_.]+')))
    if (w.isNotEmpty) Room.matchKey(w),
];

final _arabic = RegExp('[\u0600-\u06FF]');

bool _sameScript(String a, String b) => _arabic.hasMatch(a) == _arabic.hasMatch(b);

const _letters = {
  'ب': 'b', 'پ': 'b', 'p': 'b', 'b': 'b', //
  'ت': 't', 'ط': 't', 'ث': 't', 't': 't',
  'ج': 'g', 'غ': 'g', 'g': 'g', 'j': 'g',
  'د': 'd', 'ض': 'd', 'ذ': 'd', 'd': 'd',
  'ر': 'r', 'r': 'r',
  'ز': 'z', 'ظ': 'z', 'z': 'z',
  'س': 's', 'ص': 's', 's': 's',
  'ش': 'x',
  'ف': 'f', 'ڤ': 'f', 'f': 'f', 'v': 'f',
  'ق': 'k', 'ك': 'k', 'خ': 'k', 'k': 'k', 'q': 'k', 'c': 'k',
  'ل': 'l', 'l': 'l',
  'م': 'm', 'm': 'm',
  'ن': 'n', 'n': 'n',
};

/// The consonants of a name, the same for its Arabic and Latin spellings.
/// Vowels and letters people drop or double are left out.
String _sound(String name) {
  final latin = name
      .toLowerCase()
      .replaceAll(RegExp('sh|ch'), 'ش')
      .replaceAll('kh', 'خ')
      .replaceAll('gh', 'غ')
      .replaceAll('ph', 'f')
      .replaceAll('x', 'ks')
      .replaceAll(RegExp('c(?=[eiy])'), 's');
  final out = StringBuffer();
  String? last;
  for (final char in latin.split('')) {
    final sound = _letters[char];
    if (sound == null || sound == last) continue;
    out.write(last = sound);
  }
  return out.toString();
}

/// Letters to add, drop or change to turn [a] into [b].
int _distance(String a, String b) {
  var row = [for (var j = 0; j <= b.length; j++) j];
  for (var i = 1; i <= a.length; i++) {
    final next = [i];
    for (var j = 1; j <= b.length; j++) {
      next.add(min(min(next[j - 1], row[j]) + 1, row[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1)));
    }
    row = next;
  }
  return row.last;
}
