import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// A line in both languages.
class Bi {
  final String ko;
  final String en;
  const Bi(this.ko, this.en);
  String of(bool isKo) => isKo ? ko : en;
  factory Bi.fromJson(Map<String, dynamic> j) =>
      Bi((j['ko'] ?? '') as String, (j['en'] ?? '') as String);
}

/// The four things a person checks before a move and rates after it.
enum CheckKey { posture, force, breath, muscle }

/// How the person rated one check item after the exercise.
enum SelfRating { minded, missed, unsure }

/// What the camera can notice about form. Names match `docs/coach/SCHEMA.md`.
enum FormCheck {
  depth('depth'),
  lockout('lockout'),
  tempoFast('tempo_fast'),
  rangeFade('range_fade'),
  asymmetry('asymmetry'),
  kneeValgus('knee_valgus'),
  torsoLean('torso_lean'),
  torsoSwing('torso_swing'),
  hipSag('hip_sag'),
  hipPike('hip_pike'),
  shrug('shrug'),
  elbowDrift('elbow_drift'),
  headDrop('head_drop'),
  holdDrift('hold_drift');

  final String key;
  const FormCheck(this.key);

  static FormCheck? byKey(String k) {
    for (final c in values) {
      if (c.key == k) return c;
    }
    return null;
  }
}

/// Evidence-based notes for one exercise: muscles, the four check items,
/// short voice cues and the form faults the camera should watch for.
class CoachCard {
  final String id;
  final List<Bi> primary;
  final List<Bi> secondary;
  final List<Bi> stabilizers;
  final Bi summary;
  final Map<CheckKey, Bi> check;
  final List<Bi> cues;
  final Map<FormCheck, Bi> faults;

  /// 'front', 'side' or 'any': where the phone should stand.
  final String view;
  final double? tempoDown;
  final double? tempoUp;
  final List<String> sources;

  const CoachCard({
    required this.id,
    required this.primary,
    required this.secondary,
    required this.stabilizers,
    required this.summary,
    required this.check,
    required this.cues,
    required this.faults,
    required this.view,
    this.tempoDown,
    this.tempoUp,
    this.sources = const [],
  });

  factory CoachCard.fromJson(Map<String, dynamic> j) {
    List<Bi> list(dynamic v) => [
      for (final e in (v as List? ?? const []))
        Bi.fromJson(e as Map<String, dynamic>),
    ];
    final m = (j['muscles'] as Map<String, dynamic>? ?? const {});
    final ch = (j['check'] as Map<String, dynamic>? ?? const {});
    final faults = <FormCheck, Bi>{};
    for (final f in (j['faults'] as List? ?? const [])) {
      final c = FormCheck.byKey((f as Map)['check'] as String? ?? '');
      if (c != null) faults[c] = Bi.fromJson(f.cast<String, dynamic>());
    }
    final tempo = j['tempo'] as Map<String, dynamic>?;
    return CoachCard(
      id: j['id'] as String,
      primary: list(m['primary']),
      secondary: list(m['secondary']),
      stabilizers: list(m['stabilizers']),
      summary: Bi.fromJson(j['summary'] as Map<String, dynamic>? ?? const {}),
      check: {
        for (final k in CheckKey.values)
          if (ch[k.name] != null)
            k: Bi.fromJson(ch[k.name] as Map<String, dynamic>),
      },
      cues: list(j['cues']),
      faults: faults,
      view: (j['view'] ?? 'any') as String,
      tempoDown: (tempo?['down'] as num?)?.toDouble(),
      tempoUp: (tempo?['up'] as num?)?.toDouble(),
      sources: [for (final s in (j['sources'] as List? ?? const [])) '$s'],
    );
  }
}

/// A source a card cites.
class CoachSource {
  final String title;
  final String authors;
  final int? year;
  final String where;
  final String url;
  const CoachSource(this.title, this.authors, this.year, this.where, this.url);
  factory CoachSource.fromJson(Map<String, dynamic> j) => CoachSource(
    (j['title'] ?? '') as String,
    (j['authors'] ?? '') as String,
    (j['year'] as num?)?.toInt(),
    (j['where'] ?? '') as String,
    (j['url'] ?? '') as String,
  );
}

/// The cards shipped with the app (`assets/coach/`), loaded once.
class CoachCards {
  CoachCards._();
  static Map<String, CoachCard> _cards = const {};
  static Map<String, CoachSource> _sources = const {};
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    try {
      parse(
        await rootBundle.loadString('assets/coach/cards.json'),
        await rootBundle.loadString('assets/coach/sources.json'),
      );
    } catch (_) {
      // no cards: the app works as before, without checklist and coach
    }
    _loaded = true;
  }

  static void parse(String cardsJson, [String sourcesJson = '{}']) {
    _cards = {
      for (final e in jsonDecode(cardsJson) as List)
        (e as Map<String, dynamic>)['id'] as String: CoachCard.fromJson(e),
    };
    _sources = {
      for (final e in (jsonDecode(sourcesJson) as Map<String, dynamic>).entries)
        e.key: CoachSource.fromJson(e.value as Map<String, dynamic>),
    };
    _loaded = true;
  }

  static CoachCard? of(String id) => _cards[id];
  static CoachSource? source(String key) => _sources[key];
  static int get count => _cards.length;
}
