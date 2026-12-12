/// Korean line breaking.
///
/// Flutter's line breaker treats every Hangul syllable as a break
/// opportunity, so a label wraps as "앞쪽 어/깨" or "보/세요". Korean is read
/// word by word (어절), so lines should only break at spaces. [keepWords]
/// puts a WORD JOINER (U+2060, zero width, nothing is drawn) between two
/// adjacent Hangul syllables: the breaker may then only break at spaces, and
/// a single word wider than the line still breaks inside itself.
///
/// Display only: search, storage and comparisons keep the original string.
/// Text that goes into an input field or leaves the app passes through
/// [stripJoiners] first.
library;

const _joiner = '⁠';

bool _isHangul(int c) =>
    (c >= 0xAC00 && c <= 0xD7A3) || // syllables
    (c >= 0x1100 && c <= 0x11FF) || // jamo
    (c >= 0x3130 && c <= 0x318F); // compatibility jamo

/// "앞쪽 어깨" → "앞⁠쪽 어⁠깨": breaks only at the space.
String keepWords(String s) {
  if (s.length < 2) return s;
  final units = s.codeUnits;
  var any = false;
  for (var i = 1; i < units.length; i++) {
    if (_isHangul(units[i - 1]) && _isHangul(units[i])) {
      any = true;
      break;
    }
  }
  if (!any) return s;
  final b = StringBuffer();
  for (var i = 0; i < units.length; i++) {
    if (i > 0 && _isHangul(units[i - 1]) && _isHangul(units[i])) {
      b.write(_joiner);
    }
    b.writeCharCode(units[i]);
  }
  return b.toString();
}

/// Undo [keepWords] — for input fields, sharing and anything stored.
String stripJoiners(String s) =>
    s.contains(_joiner) ? s.replaceAll(_joiner, '') : s;
