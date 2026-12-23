# Coach card — data contract (2026-12-23)

One card per exercise id in the catalog. Files: `assets/coach/cards.json` (app + web), sources in `assets/coach/sources.json`.
The card feeds four things: the web manual, the pre/post checklist, the voice coach, and the live form analyzer.

```json
{
  "id": "squat",
  "muscles": {
    "primary":     [{"ko": "허벅지 앞(대퇴사두근)", "en": "Quadriceps"}],
    "secondary":   [{"ko": "엉덩이(대둔근)", "en": "Gluteus maximus"}],
    "stabilizers": [{"ko": "척추기립근", "en": "Erector spinae"}]
  },
  "summary": {"ko": "…", "en": "…"},
  "check": {
    "posture": {"ko": "…", "en": "…"},
    "force":   {"ko": "…", "en": "…"},
    "breath":  {"ko": "…", "en": "…"},
    "muscle":  {"ko": "…", "en": "…"}
  },
  "cues":   [{"ko": "무릎은 발끝 방향", "en": "Knees over toes line"}],
  "faults": [{"check": "knee_valgus", "ko": "무릎이 안으로 모였어요. 발끝 방향으로 벌리세요.", "en": "Your knees caved in. Push them out over your toes."}],
  "view": "front",
  "tempo": {"down": 2, "up": 1},
  "sources": ["acsm2026", "escamilla2001"]
}
```

## Field rules
- `muscles.primary` 1–3 prime movers; `secondary` 0–4 synergists; `stabilizers` 0–3. Korean = plain word first, anatomical name in brackets, e.g. `엉덩이(대둔근)`. Must agree with evidence (EMG / textbook), not with the old catalog list if that is wrong — note any disagreement in the report.
- `summary`: how to do it in 2 short sentences, written to be **spoken aloud** (ko ≤ 70 characters, en ≤ 30 words). No brackets, no numerals with units that read badly.
- `check`: the four things the person checks before and rates after. One sentence each, ko ≤ 40 characters, concrete and observable from the inside:
  - `posture` — the one alignment that matters most; `force` — where to push/pull from; `breath` — when to breathe in and out (holds: "숨을 멈추지 않고…"); `muscle` — which muscle should feel the work.
- `cues`: 3–4 voice cues, each ko ≤ 12 characters / en ≤ 5 words, imperative, each a different point. Spoken between reps.
- `faults`: 2–4 entries. `check` MUST be one of the analyzer checks below and must make sense for this exercise and the tracked joint. Text = what went wrong + the fix, ko ≤ 34 characters, polite 해요체, spoken aloud.
- `view`: `front`, `side` or `any` — where the phone should stand for this exercise's checks to be visible.
- `tempo`: seconds for the lowering (`down`) and lifting (`up`) phase; omit for holds and cardio.
- `sources`: 1–4 keys from sources.json. Only sources you actually opened and that support this card.

## Analyzer checks (fixed list)
| check | what the camera measures | fits |
|---|---|---|
| `depth` | tracked joint never reaches the bottom angle (shallow reps) | any exercise with a tracked joint |
| `lockout` | tracked joint does not return to the top angle | presses, squats, rows with a tracked joint |
| `tempo_fast` | a rep takes under ~1.2 s (bouncing, momentum) | strength reps |
| `range_fade` | range of motion shrinks ≥25 % from the first reps | any reps |
| `asymmetry` | left and right joint angles differ ≥20° | bilateral moves seen from the front |
| `knee_valgus` | knees closer together than ankles at the bottom | squats, lunges, jumps, front view |
| `torso_lean` | trunk leans far from upright (>~55° from vertical) | squats, lunges, standing presses, side view |
| `torso_swing` | trunk rocks back and forth during reps | curls, raises, rows, pulldowns, standing presses |
| `hip_sag` | hips drop below the shoulder–ankle line | planks, push-ups |
| `hip_pike` | hips rise above the shoulder–ankle line | planks, push-ups, mountain climbers |
| `shrug` | shoulders rise toward the ears | presses, raises, rows, hangs |
| `elbow_drift` | upper arm swings instead of staying put | curls, pushdowns, extensions |
| `head_drop` | head hangs forward of the trunk line | planks, push-ups, rows, deadlifts |
| `hold_drift` | body position drifts during a hold | time-mode holds |

The camera cannot see: a rounded lower back, grip, foot pressure, breathing. Do not write faults for those — put them in `check` instead.

## sources.json
`{"key": {"title": "…", "authors": "…", "year": 2001, "where": "journal / publisher", "url": "https://…"}}` — real, opened by you, URL resolving. Prefer: ACSM 2026 position stand (`acsm2026`, in `Source/`), NSCA Essentials of Strength Training (`nsca_essentials4`), ACE exercise library pages, peer-reviewed EMG / biomechanics papers (PubMed, PMC), systematic reviews. No blogs, no supplement shops, no AI-written sites.
