import '../models/coach_card.dart';

/// Decides what the voice coach says and when, from the move's coach card,
/// how the person rated themselves last time and what the camera notices.
///
/// Pure logic: no speech engine, no clock of its own — the caller passes the
/// time, which keeps it testable.
class CoachScript {
  CoachScript({
    required this.card,
    required this.ko,
    Map<String, int>? lastSelf,
  }) : focus = _pickFocus(lastSelf);

  final CoachCard card;
  final bool ko;

  /// The check item to stress this time: the one rated "missed" last time,
  /// failing that one rated "not sure".
  final CheckKey? focus;

  static const gap = Duration(seconds: 7);
  static const sameFaultGap = Duration(seconds: 15);
  static const maxPerFault = 2;
  static const holdCueEvery = Duration(seconds: 10);

  DateTime? _lastSpoke;
  final Map<FormCheck, int> _toldInSet = {};
  final Map<FormCheck, DateTime> _toldAt = {};
  int _cueIdx = 0;
  bool _focusSaid = false;
  bool _praised = false;

  static CheckKey? _pickFocus(Map<String, int>? last) {
    if (last == null) return null;
    for (final want in [SelfRating.missed.index, SelfRating.unsure.index]) {
      for (final k in CheckKey.values) {
        if (last[k.name] == want) return k;
      }
    }
    return null;
  }

  static String label(CheckKey k, bool ko) => switch (k) {
    CheckKey.posture => ko ? '자세' : 'Posture',
    CheckKey.force => ko ? '힘주는 곳' : 'Where to push',
    CheckKey.breath => ko ? '호흡' : 'Breathing',
    CheckKey.muscle => ko ? '자극 근육' : 'Target muscle',
  };

  /// Said once when the move comes up, before the first set.
  String intro(String name) {
    final b = StringBuffer(name);
    b.write('. ');
    b.write(card.summary.of(ko));
    final f = focus;
    final line = f == null ? null : card.check[f]?.of(ko);
    if (f != null && line != null && line.isNotEmpty) {
      b.write(
        ko
            ? ' 지난번에 ${label(f, true)}을 놓쳤어요. 이번엔 여기에 집중해요. $line'
            : ' Last time ${label(f, false).toLowerCase()} slipped. Focus on it now. $line',
      );
    }
    return b.toString();
  }

  void startSet() {
    _toldInSet.clear();
    _focusSaid = false;
    _praised = false;
  }

  bool _free(DateTime now) =>
      _lastSpoke == null || now.difference(_lastSpoke!) >= gap;

  /// A fault the camera just saw: the correction to say, or null when it is
  /// too soon or this fault has been said enough.
  String? onFaults(List<FormCheck> faults, DateTime now) {
    if (faults.isEmpty || !_free(now)) return null;
    for (final c in faults.reversed) {
      final text = card.faults[c]?.of(ko);
      if (text == null || text.isEmpty) continue;
      if ((_toldInSet[c] ?? 0) >= maxPerFault) continue;
      final at = _toldAt[c];
      if (at != null && now.difference(at) < sameFaultGap) continue;
      _toldInSet[c] = (_toldInSet[c] ?? 0) + 1;
      _toldAt[c] = now;
      _lastSpoke = now;
      return text;
    }
    return null;
  }

  /// After rep [n]: a reminder cue every few reps, praise for a clean run.
  String? onRep(int n, int cleanStreak, DateTime now) {
    if (!_free(now)) return null;
    final f = focus;
    if (!_focusSaid && f != null && n >= 2) {
      final line = card.check[f]?.of(ko);
      if (line != null && line.isNotEmpty) {
        _focusSaid = true;
        _lastSpoke = now;
        return line;
      }
    }
    if (!_praised && cleanStreak >= 5) {
      _praised = true;
      _lastSpoke = now;
      return ko ? '좋아요, 그대로 가요.' : 'Good. Keep it just like that.';
    }
    if (n % 4 == 2) return _nextCue(now);
    return null;
  }

  /// During a hold: a cue every [holdCueEvery].
  String? onHold(DateTime now) {
    if (_lastSpoke != null && now.difference(_lastSpoke!) < holdCueEvery) {
      return null;
    }
    return _nextCue(now);
  }

  String? _nextCue(DateTime now) {
    if (card.cues.isEmpty) return null;
    final c = card.cues[_cueIdx % card.cues.length].of(ko);
    _cueIdx++;
    _lastSpoke = now;
    return c.isEmpty ? null : c;
  }

  /// Said when a set ends: the fault seen most in it, or a word of praise.
  String setEnd(Map<FormCheck, int> seenInSet, {required bool lastSet}) {
    FormCheck? worst;
    var most = 0;
    seenInSet.forEach((c, n) {
      if (n > most && card.faults[c] != null) {
        worst = c;
        most = n;
      }
    });
    final head = lastSet
        ? (ko ? '끝났어요.' : 'Done.')
        : (ko ? '세트 끝.' : 'Set done.');
    if (worst == null) {
      return ko ? '$head 자세 좋았어요.' : '$head Your form held up.';
    }
    final fix = card.faults[worst]!.of(ko);
    return ko
        ? '$head 다음엔 이것만 기억해요. $fix'
        : '$head One thing for next time. $fix';
  }
}
