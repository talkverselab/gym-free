import 'package:flutter/material.dart';

import 'text.dart';

/// Lightweight ko/en localization. `S.lang` drives the whole app; toggling it
/// rebuilds via the ValueListenableBuilder wrapping MaterialApp.
class S {
  static final ValueNotifier<String> lang = ValueNotifier('ko');

  static bool get isKo => lang.value == 'ko';

  static String t(String key) {
    final m = _table[key];
    if (m == null) return key;
    // Hangul breaks only at spaces (lib/core/text.dart); placeholders like
    // {t} are ASCII and stay untouched.
    return keepWords(m[lang.value] ?? m['en'] ?? key);
  }

  static const Map<String, Map<String, String>> _table = {
    'appName': {'ko': 'Gym Free', 'en': 'Gym Free'},
    // ---- 2026-12-24 body check: guide, three poses, point editor
    'bodyTitle': {'ko': '몸 확인', 'en': 'Body check'},
    'bodyTile': {'ko': '몸 확인', 'en': 'Body check'},
    'bodyTileSub': {
      'ko': '세 가지 자세로 내 몸의 치수와 좌표를 잡아 둡니다.',
      'en': 'Three poses to record your own proportions and body points.',
    },
    'bodyTileDone': {'ko': '확인함 · 좌표 {n}개', 'en': 'Done · {n} body points'},
    'bodyLead': {
      'ko':
          '세 가지 자세를 차례로 서면 카메라가 관절을 찾고, 그 위에 척추·허리·근육 좌표를 얹습니다. 틀린 점은 직접 끌어서 고칠 수 있습니다. 뼈 길이는 옷이 바뀌어도 그대로라서, 한 번 잡아 두면 다른 옷을 입은 날에도 분석이 흔들리지 않습니다.',
      'en':
          'Stand in three poses. The camera finds your joints and lays spine, waist and muscle points over them. Drag any point that is off. Bone lengths do not change with clothes, so once recorded, the analysis stays steady whatever you wear.',
    },
    'bodyPrep': {'ko': '준비', 'en': 'Get ready'},
    'bodyPrep1': {
      'ko': '몸의 선이 보이는 옷이 가장 정확합니다. 헐렁한 옷이면 찍은 뒤 점을 고쳐 주세요.',
      'en':
          'Fitted clothes are the most accurate. In loose clothes, correct the points afterwards.',
    },
    'bodyPrep2': {
      'ko': '폰을 허리 높이에 세우고 2.5~3미터 물러나 머리부터 발끝까지 화면에 들어오게 합니다.',
      'en':
          'Stand the phone at waist height and step back 2.5 to 3 metres so you fit from head to toe.',
    },
    'bodyPrep3': {
      'ko': '밝은 곳에서, 뒤에 다른 사람이 보이지 않게 합니다.',
      'en': 'Use a bright place with nobody else in view.',
    },
    'bodyPrep4': {
      'ko': '자세를 잡고 2초 가만히 있으면 자동으로 찍힙니다.',
      'en': 'Hold each pose still for 2 seconds and it is taken automatically.',
    },
    'bodySteps': {'ko': '세 가지 자세', 'en': 'The three poses'},
    'bodyStepfront': {'ko': '정면', 'en': 'Front'},
    'bodySteparms': {'ko': '팔 벌려', 'en': 'Arms out'},
    'bodyStepside': {'ko': '옆', 'en': 'Side'},
    'bodyDofront': {
      'ko': '카메라를 보고 서서 팔을 몸에서 조금 떼고 내립니다.',
      'en': 'Face the camera, arms down and a little away from your body.',
    },
    'bodyDoarms': {
      'ko': '두 팔을 어깨 높이로 옆으로 곧게 폅니다.',
      'en': 'Hold both arms straight out to the sides at shoulder height.',
    },
    'bodyDoside': {
      'ko': '몸을 옆으로 돌려 서서 팔을 내리고 정면을 봅니다.',
      'en': 'Turn sideways to the camera, arms down, looking straight ahead.',
    },
    'bodySayfront': {
      'ko': '첫 번째, 정면입니다. 카메라를 보고 서서 팔을 몸에서 조금 떼고 가만히 있어요.',
      'en':
          'First, the front. Face the camera, arms a little away from your body, and hold still.',
    },
    'bodySayarms': {
      'ko': '두 번째, 두 팔을 어깨 높이로 옆으로 펴고 가만히 있어요.',
      'en':
          'Second, hold both arms out to the sides at shoulder height and stay still.',
    },
    'bodySayside': {
      'ko': '세 번째, 몸을 옆으로 돌려 서서 가만히 있어요.',
      'en': 'Third, turn sideways to the camera and hold still.',
    },
    'bodySayReview': {
      'ko': '다 찍었어요. 점이 몸에 맞는지 보고, 틀린 점은 끌어서 고쳐 주세요.',
      'en':
          'All taken. Check that the points sit on your body and drag any that are off.',
    },
    'bodySex': {'ko': '성별', 'en': 'Sex'},
    'bodySexSub': {
      'ko': '허리·골반·가슴 좌표의 기본 위치와 평균 비율이 남녀가 다릅니다.',
      'en':
          'The starting place of waist, pelvis and chest points and the average proportions differ between men and women.',
    },
    'bodyMale': {'ko': '남성', 'en': 'Male'},
    'bodyFemale': {'ko': '여성', 'en': 'Female'},
    'bodyPrivacy': {
      'ko': '찍은 사진은 점을 고치는 동안만 기기에 두고 저장할 때 지웁니다. 남는 것은 치수와 좌표 숫자뿐입니다.',
      'en':
          'The stills stay on the device only while you correct the points and are deleted on save. Only the numbers are kept.',
    },
    'bodyLast': {'ko': '지난 확인', 'en': 'Last check'},
    'bodyListen': {'ko': '설명 듣기', 'en': 'Listen'},
    'bodyStart': {'ko': '몸 확인 시작', 'en': 'Start body check'},
    'bodyFlip': {'ko': '카메라 전환', 'en': 'Switch camera'},
    'bodyCamError': {
      'ko': '카메라를 열 수 없습니다.',
      'en': 'The camera could not be opened.',
    },
    'bodyHintWhole': {
      'ko': '머리부터 발끝까지 화면에 들어오게 물러나세요.',
      'en': 'Step back until you fit from head to toe.',
    },
    'bodyHintFront': {
      'ko': '카메라를 정면으로 보고 서세요.',
      'en': 'Face the camera squarely.',
    },
    'bodyHintArms': {
      'ko': '두 팔을 어깨 높이로 옆으로 펴세요.',
      'en': 'Raise both arms out to shoulder height.',
    },
    'bodyHintSide': {
      'ko': '몸을 옆으로 돌려 서세요.',
      'en': 'Turn sideways to the camera.',
    },
    'bodyHintHold': {'ko': '좋아요, 그대로 가만히.', 'en': 'Good, hold still.'},
    'bodyShootNow': {'ko': '지금 찍기', 'en': 'Take now'},
    'bodyRetake': {'ko': '다시 찍기', 'en': 'Retake'},
    'bodyLayerjoint': {'ko': '관절', 'en': 'Joints'},
    'bodyLayertrunk': {'ko': '척추·몸통', 'en': 'Spine & trunk'},
    'bodyLayermuscle': {'ko': '근육', 'en': 'Muscles'},
    'bodyEditHint': {
      'ko': '점을 눌러 이름을 보고, 끌어서 제자리에 놓으세요.',
      'en': 'Tap a point to see its name; drag it into place.',
    },
    'bodyResetPoints': {
      'ko': '몸통·근육 점 되돌리기',
      'en': 'Reset trunk & muscle points',
    },
    'bodySave': {'ko': '이대로 저장', 'en': 'Save'},
    'bodySaved': {
      'ko': '몸 확인을 저장했습니다. 다음 운동부터 반영됩니다.',
      'en': 'Body check saved. It applies from your next workout.',
    },
    'bodySegshoulderW': {'ko': '어깨 너비', 'en': 'Shoulders'},
    'bodySeghipW': {'ko': '고관절 너비', 'en': 'Hips'},
    'bodySegtorso': {'ko': '몸통', 'en': 'Torso'},
    'bodySegupperArm': {'ko': '위팔', 'en': 'Upper arm'},
    'bodySegforearm': {'ko': '아래팔', 'en': 'Forearm'},
    'bodySegthigh': {'ko': '허벅지', 'en': 'Thigh'},
    'bodySegshin': {'ko': '종아리', 'en': 'Shin'},
    'bodyPointCount': {
      'ko': '좌표 {n}개 · 직접 고친 점 {e}개',
      'en': '{n} body points · {e} corrected by you',
    },
    'bodyDoubt': {
      'ko': '주황색 치수는 평균과 많이 다릅니다. 그 부위 관절 점이 제자리인지 확인해 주세요.',
      'en':
          'The orange lengths are far from average. Check that those joints sit in the right place.',
    },
    // ---- 2026-12-23 coach: checklist before, self-check after, voice coach
    'chkPre': {'ko': '시작 전 체크', 'en': 'Before you start'},
    'chkTitle': {'ko': '{t}, 어땠나요?', 'en': 'How was {t}?'},
    'chkSub': {
      'ko': '네 가지를 돌아보면 다음에 코치가 놓친 것부터 짚어 줍니다.',
      'en':
          'Rate the four points. Next time the coach starts with what slipped.',
    },
    'chkMinded': {'ko': '신경 썼다', 'en': 'Minded it'},
    'chkMissed': {'ko': '많이 못 썼다', 'en': 'Missed it'},
    'chkUnsure': {'ko': '모르겠다', 'en': 'Not sure'},
    'chkSave': {'ko': '저장하고 계속', 'en': 'Save and go on'},
    'chkSkip': {'ko': '건너뛰기', 'en': 'Skip'},
    'chkSeen': {'ko': '카메라가 본 것', 'en': 'What the camera saw'},
    'chkSeenNone': {
      'ko': '눈에 띄게 흐트러진 곳은 없었어요.',
      'en': 'Nothing slipped that the camera could see.',
    },
    'chkTimes': {'ko': '회', 'en': '×'},
    'coachVoice': {'ko': '음성 코치', 'en': 'Voice coach'},
    'coachVoiceSub': {
      'ko': '운동 요약, 집중할 점, 흐트러진 자세를 말로 알려 줍니다.',
      'en': 'Says the summary, what to focus on and where your form slips.',
    },
    'coachMuscles': {'ko': '자극 부위', 'en': 'Muscles worked'},
    'coachPrimary': {'ko': '주동근', 'en': 'Prime movers'},
    'coachSecondary': {'ko': '협력근', 'en': 'Helpers'},
    'coachStabil': {'ko': '안정근', 'en': 'Stabilizers'},
    'coachCheck': {'ko': '체크리스트', 'en': 'Checklist'},
    'coachWatch': {'ko': '카메라가 살피는 것', 'en': 'What the camera watches'},
    'coachSources': {'ko': '근거 자료', 'en': 'Sources'},
    'tabHome': {'ko': '오늘', 'en': 'Today'},
    // ---- 2026-11-22 UX rebuild: three tabs (today · moves · me)
    'tabMoves': {'ko': '운동', 'en': 'Moves'},
    'tabMe': {'ko': '나', 'en': 'Me'},
    'tdHeadTrain': {'ko': '오늘은\n{t}', 'en': 'Today:\n{t}'},
    'tdHeadRest': {'ko': '오늘은\n쉬어 가는 날', 'en': 'Today:\na lighter day'},
    'tdHeadDone': {'ko': '오늘 운동\n끝냈어요', 'en': "Today's workout\nis done"},
    'tdHeadNone': {'ko': '첫 계획부터\n만들어요', 'en': "Let's build\nyour plan"},
    'tdMeta': {
      'ko': '운동 {n}개 · {s}세트 · 약 {m}분',
      'en': '{n} exercises · {s} sets · about {m} min',
    },
    'tdWeek': {'ko': '이번 주', 'en': 'This week'},
    'tdPlan': {'ko': '계획 보기', 'en': 'Plan'},
    'tdEdit': {'ko': '운동 편집', 'en': 'Edit'},
    'tdByHand': {'ko': '직접 기록', 'en': 'Log by hand'},
    'tdMakeup': {'ko': '보충', 'en': 'Make-up'},
    'tdAuto': {'ko': '자동 카운트', 'en': 'Auto count'},
    'tdManual': {'ko': '세트 끝에 탭', 'en': 'Tap when done'},
    'tdTimer': {'ko': '시간 재기', 'en': 'Timed'},
    'tdDoneLine': {'ko': '{t} · 달성 {p}%', 'en': '{t} · {p}% done'},
    'tdRestBody': {
      'ko': '{n}일 연속으로 했어요. 오늘은 가볍게 몸을 움직이는 날입니다.',
      'en': '{n} days in a row. Today is for moving lightly.',
    },
    'brTitle': {'ko': '시작하기 전에', 'en': 'Before you start'},
    'brHow': {'ko': '어떻게 셀까요?', 'en': 'How should reps be counted?'},
    'brCamera': {'ko': '카메라', 'en': 'Camera'},
    'brCameraSub': {
      'ko': '폰을 세워 두고 전신이 보이게. 영상은 저장하지 않습니다.',
      'en': 'Prop the phone up, whole body in view. No video is stored.',
    },
    'brPocket': {'ko': '주머니', 'en': 'Pocket'},
    'brPocketSub': {
      'ko': '카메라 없이 움직임으로 세고 진동으로 알려 줍니다.',
      'en': 'No camera — counts from motion and tells you by vibration.',
    },
    'brOrder': {'ko': '오늘 순서', 'en': "Today's order"},
    'brGo': {'ko': '시작', 'en': 'Start'},
    'brAutoNote': {
      'ko': '운동 {a}개는 자동으로 세고, {m}개는 세트가 끝나면 화면을 눌러 주세요.',
      'en':
          '{a} exercises are counted for you; for {m}, tap the screen when a set ends.',
    },
    'meStreak': {'ko': '연속', 'en': 'Streak'},
    'meDays': {'ko': '일', 'en': 'd'},
    'meThisWeek': {'ko': '이번 주', 'en': 'This week'},
    'meAllSessions': {'ko': '누적 운동', 'en': 'Workouts'},
    'meAllReps': {'ko': '누적 횟수', 'en': 'Reps counted'},
    'meWeeks': {'ko': '최근 8주', 'en': 'Last 8 weeks'},
    'meWeeksSub': {'ko': '주마다 운동한 날 수', 'en': 'Days trained each week'},
    'meRecent': {'ko': '최근 기록', 'en': 'Recent'},
    'meAllHistory': {'ko': '전체 기록 보기', 'en': 'All history'},
    'meNoRecent': {
      'ko': '아직 기록이 없어요. 오늘 탭에서 첫 운동을 시작해 보세요.',
      'en': 'Nothing yet. Start your first workout on the Today tab.',
    },
    'meSettings': {'ko': '프로필 · 설정', 'en': 'Profile & settings'},
    'meTimes': {'ko': '회', 'en': ''},
    // ---- 2026-12-13 redesign: four tabs (today · plan · moves · records)
    'tabRecords': {'ko': '기록', 'en': 'Records'},
    'profileOpen': {'ko': '프로필 · 설정', 'en': 'Profile & settings'},
    'planNext': {'ko': '다음 운동', 'en': 'Up next'},
    'planNext1': {'ko': '다음', 'en': 'Next'},
    'planNext2': {'ko': '그다음', 'en': 'Then'},
    'planNext3': {'ko': '그 뒤', 'en': 'After that'},
    'planNextHint': {
      'ko': '운동한 날마다 한 칸씩 넘어가요. 정해진 요일은 없어요.',
      'en': 'Moves on one step each day you train. No fixed weekdays.',
    },
    'planCardMeta': {
      'ko': '운동 {n}개 · 약 {m}분',
      'en': '{n} moves · about {m} min',
    },
    'planWeek': {'ko': '이번 주', 'en': 'This week'},
    'planWeekCount': {
      'ko': '{n}번 운동했어요 · 목표 {g}번',
      'en': '{n} workouts · goal {g}',
    },
    'planAdjust': {'ko': '자동 조정', 'en': 'Auto-adjust'},
    'planAdjustSee': {'ko': '보기', 'en': 'See'},
    'planAdjustNone': {
      'ko': '최근 기록으로는 바꿀 것이 없어요.',
      'en': 'Nothing to change from your recent workouts.',
    },
    'planAdjustMore': {'ko': '외 {n}개', 'en': '+{n} more'},
    'planChange': {'ko': '계획 바꾸기', 'en': 'Change plan'},
    'planEmpty': {
      'ko': '아직 계획이 없어요. 몇 가지만 고르면 바로 만들어 드려요.',
      'en': 'No plan yet. Pick a few things and it is ready.',
    },
    'planMake': {'ko': '계획 만들기', 'en': 'Make my plan'},
    'recSummary': {'ko': '요약', 'en': 'Summary'},
    'recCalendar': {'ko': '최근 5주', 'en': 'Last 5 weeks'},
    'recWeekThis': {'ko': '이번 주', 'en': 'This week'},
    'recWeekLast': {'ko': '지난주', 'en': 'Last week'},
    'recWeekOf': {'ko': '{d} 주', 'en': 'Week of {d}'},
    'recEmpty': {
      'ko': '아직 기록이 없어요. 첫 운동을 하면 여기에 쌓여요.',
      'en': 'Nothing yet. Your first workout will show up here.',
    },
    'recStart': {'ko': '오늘 운동 보기', 'en': "See today's workout"},
    'recWeekCount': {'ko': '운동 {n}번', 'en': '{n} workouts'},
    'logScreenTitle': {'ko': '운동 기록', 'en': 'Workout log'},
    'logColSet': {'ko': '세트', 'en': 'Set'},
    'logColWeight': {'ko': '무게', 'en': 'Load'},
    'logColReps': {'ko': '횟수', 'en': 'Reps'},
    'logColTime': {'ko': '시간', 'en': 'Time'},
    'logAsPlanned': {'ko': '계획대로', 'en': 'As planned'},
    'logHintCounted': {
      'ko': '센 값이 채워져 있어요. 다른 것만 고치면 돼요.',
      'en': 'What was counted is filled in. Fix only what is off.',
    },
    'logHintHand': {
      'ko': '한 만큼 적어 주세요. 빈칸은 하지 않은 세트예요.',
      'en': 'Enter what you did. An empty cell is a set not done.',
    },
    'logRested': {'ko': '이 날 쉬었어요', 'en': 'I rested this day'},
    'logRestedOn': {
      'ko': '쉰 날로 저장해요. 빠진 운동은 다음 운동으로 넘어가요.',
      'en': 'Saved as a rest day. Missed moves carry over.',
    },
    'logRestedUndo': {'ko': '운동한 날로 되돌리기', 'en': 'Back to a workout day'},
    'logSetCleared': {'ko': '{n}세트를 비웠어요', 'en': 'Set {n} cleared'},
    'logUndo': {'ko': '되돌리기', 'en': 'Undo'},
    'logDeleteBody': {
      'ko': '이 날의 기록이 지워져요. 되돌릴 수 없어요.',
      'en': "This day's log is removed. This can't be undone.",
    },
    'recDone': {'ko': '운동함', 'en': 'Trained'},
    'mvSearch': {'ko': '운동 이름으로 찾기', 'en': 'Search exercises'},
    'mvNone': {'ko': '맞는 운동이 없어요', 'en': 'No exercises match'},
    'sxNext': {'ko': '다음', 'en': 'Next'},
    'sxLast': {'ko': '마지막 세트입니다', 'en': 'This is the last set'},
    'sxGoAgain': {'ko': '다음 세트 시작', 'en': 'Start the next set'},
    'obP1': {
      'ko': '폰을 세워 두면 횟수를 세어 줍니다',
      'en': 'Prop the phone up and it counts for you',
    },
    'obP2': {
      'ko': '영상은 저장하지 않고 관절 움직임만 남깁니다',
      'en': 'No video is kept — only joint motion',
    },
    'obP3': {
      'ko': '기록을 보고 다음 계획을 알아서 고칩니다',
      'en': 'Your plan adjusts itself from what you did',
    },
    'obQGoal': {'ko': '무엇을 위해\n운동하나요?', 'en': 'What are you\ntraining for?'},
    'obQDays': {'ko': '일주일에\n며칠 할까요?', 'en': 'How many days\na week?'},
    'obQMin': {'ko': '한 번에 몇 분?', 'en': 'How long each time?'},
    'obQGear': {'ko': '가진 도구가\n있나요?', 'en': 'Any gear\nat hand?'},
    'obQGearSub': {
      'ko': '없으면 그냥 넘어가세요. 맨몸만으로 짭니다.',
      'en': 'None? Just go on — bodyweight only.',
    },
    'obQBody': {'ko': '몸에 대해\n알려 주세요', 'en': 'Tell us about\nyour body'},
    'obQExp': {'ko': '운동은\n얼마나 해 봤나요?', 'en': 'How long have\nyou trained?'},
    'obQTest': {
      'ko': '지금 한 번에\n몇 개 하나요?',
      'en': 'How many can you\ndo in one go?',
    },
    'obQTestSub': {
      'ko': '대략이면 됩니다. 모르면 그대로 두세요.',
      'en': 'A rough guess is fine. Leave it if unsure.',
    },
    'obReadyTitle': {'ko': '계획이\n준비됐어요', 'en': 'Your plan\nis ready'},
    'obReadyFirst': {'ko': '첫 운동', 'en': 'First workout'},
    'obReadyLine': {
      'ko': '주 {d}일 목표 · 한 번에 약 {m}분',
      'en': '{d} days a week · about {m} min each',
    },
    'obReadyGo': {'ko': '완료', 'en': 'Done'},
    'obCm': {'ko': 'cm', 'en': 'cm'},
    'obKg': {'ko': 'kg', 'en': 'kg'},
    'obYears': {'ko': '세', 'en': 'yrs'},
    'obTimes': {'ko': '개', 'en': ''},
    'sumByMove': {'ko': '운동별', 'en': 'By exercise'},
    'sumDone': {'ko': '완료', 'en': 'Done'},
    'tabPlan': {'ko': '계획', 'en': 'Plan'},
    'tabGuide': {'ko': '가이드', 'en': 'Guide'},
    'tabHistory': {'ko': '기록', 'en': 'History'},
    // onboarding
    'obWelcomeTitle': {
      'ko': '몸 하나로\n시작하는 운동',
      'en': 'Training with just your body',
    },
    'obWelcomeBody': {
      'ko': '카메라로 자세를 추적해 횟수와 휴식을 자동 기록합니다.\n영상은 저장하지 않고 관절 움직임만 남깁니다.',
      'en':
          'Your camera tracks your form and auto-counts reps and rest.\nNo video is stored — only joint motion data.',
    },
    'obStart': {'ko': '시작하기', 'en': 'Get started'},
    'obHaveAccount': {
      'ko': '계정이 있어요 · 로그인해서 기록 불러오기',
      'en': 'I have an account · sign in to restore my records',
    },
    'obNoRemoteProfile': {
      'ko': '로그인했습니다. 아직 저장된 프로필이 없어 이어서 설정합니다.',
      'en': 'Signed in. No saved profile yet, so let\'s set one up.',
    },
    // ---- first run, asked once (review 4.4) ----
    'obPromise': {
      'ko': '폰만 놓고 하는 홈트,\n횟수는 짐프리가 셉니다',
      'en': 'Set the phone down and train.\nGym Free counts the reps.',
    },
    'obQWhere': {'ko': '어디서\n운동하나요?', 'en': 'Where do\nyou train?'},
    'whereBody': {'ko': '집에서 맨몸', 'en': 'Home, bodyweight'},
    'whereBodySub': {'ko': '도구 없이 몸만으로', 'en': 'No gear, just your body'},
    'whereGear': {'ko': '집에서 기구', 'en': 'Home, with gear'},
    'whereGearSub': {
      'ko': '덤벨, 밴드 같은 도구로',
      'en': 'Dumbbells, bands and the like',
    },
    'whereGym': {'ko': '헬스장', 'en': 'Gym'},
    'whereGymSub': {'ko': '헬스장 기구로', 'en': 'Gym machines and weights'},
    'obQGym': {
      'ko': '헬스장에 있는\n기구를 골라 주세요',
      'en': 'Which machines\ndoes your gym have?',
    },
    'obQGymSub': {
      'ko': '흔한 기구는 미리 골라 뒀어요. 없는 것만 빼 주세요.',
      'en': 'The usual ones are already picked. Untick what is missing.',
    },
    'machinesPicked': {'ko': '{n}개 골랐어요', 'en': '{n} picked'},
    'machinesCommon': {'ko': '흔한 기구 모두', 'en': 'All the usual ones'},
    'machinesCommonOff': {'ko': '흔한 기구 빼기', 'en': 'Untick the usual ones'},
    'obQGoalDays': {'ko': '목표와\n일주일 횟수', 'en': 'Your goal and\ndays a week'},
    'obGoalLabel': {'ko': '무엇을 위해 하나요?', 'en': 'What is it for?'},
    'obDaysLabel': {'ko': '일주일에 며칠?', 'en': 'How many days a week?'},
    'obDaysN': {'ko': '{n}일', 'en': '{n}'},
    'obExp1': {'ko': '처음이에요', 'en': 'New to it'},
    'obExp1Sub': {'ko': '운동을 거의 해 본 적 없어요', 'en': 'Hardly trained before'},
    'obExp2': {'ko': '조금 해 봤어요', 'en': 'Done some'},
    'obExp2Sub': {'ko': '몇 달 정도, 띄엄띄엄', 'en': 'A few months, on and off'},
    'obExp3': {'ko': '꾸준히 해 왔어요', 'en': 'Train regularly'},
    'obExp3Sub': {'ko': '1년 넘게 규칙적으로', 'en': 'Steadily for over a year'},
    'obBodyWhy': {
      'ko': '운동량 계산에만 써요. 건너뛰어도 됩니다.',
      'en': 'Only used to size your workouts. You can skip this.',
    },
    'obSex': {'ko': '성별', 'en': 'Sex'},
    'obSexNone': {'ko': '답하지 않음', 'en': 'Rather not say'},
    'obHeightLabel': {'ko': '키', 'en': 'Height'},
    'obWeightLabel': {'ko': '몸무게', 'en': 'Weight'},
    'obSkip': {'ko': '건너뛰기', 'en': 'Skip'},
    'obReadySub': {
      'ko': '다음 운동 3개예요. 운동한 날마다 한 칸씩 넘어가요.',
      'en':
          'Your next three workouts. It moves on one step each day you train.',
    },
    'obReadyStart': {'ko': '첫 운동 시작', 'en': 'Start the first workout'},
    // ---- plan settings, one screen ----
    'setupTitle': {'ko': '계획 설정', 'en': 'Plan settings'},
    'setupWhere': {'ko': '어디서 운동하나요', 'en': 'Where you train'},
    'setupGear': {'ko': '가진 도구', 'en': 'Your gear'},
    'setupMachines': {'ko': '헬스장 기구', 'en': 'Gym machines'},
    'setupNoGear': {'ko': '아직 고르지 않았어요', 'en': 'None picked yet'},
    'setupChange': {'ko': '바꾸기', 'en': 'Change'},
    'setupGoal': {'ko': '목표', 'en': 'Goal'},
    'setupMinutes': {'ko': '한 번에 운동 시간', 'en': 'Time per workout'},
    'setupSplit': {'ko': '부위 나누기', 'en': 'Split'},
    'setupSplitPick': {'ko': '{n}분할', 'en': '{n}-way'},
    'setupSplitFreq': {'ko': '부위마다 일주일에 {n}번', 'en': 'Each part {n}× a week'},
    'splitWhy3': {
      'ko': '추천: 부위마다 일주일에 2번씩 고르게 돌아요',
      'en': 'Suggested: every part twice a week, evenly',
    },
    'splitWhy4': {
      'ko': '추천: 부위마다 일주일에 3번, 회복할 시간도 충분해요',
      'en': 'Suggested: every part 3× a week with time to recover',
    },
    'setupSide': {'ko': '다른 운동 (선택)', 'en': 'Other activities (optional)'},
    'setupSideSub': {
      'ko': '등산처럼 요일이 정해진 운동은 그날 계획을 가볍게 해요.',
      'en': 'Fixed-day activities like hiking make that day lighter.',
    },
    'setupSave': {'ko': '이대로 계획 짜기', 'en': 'Build the plan'},
    // ---- counting defaults ----
    'countSettings': {'ko': '세기 설정', 'en': 'Counting'},
    'countSettingsSub': {'ko': '숫자 읽어 주기', 'en': 'Say the count'},
    'brChange': {'ko': '설정 바꾸기', 'en': 'Change settings'},
    'obBodyTitle': {'ko': '기본 신체 정보', 'en': 'Body basics'},
    'obHeight': {'ko': '키 (cm)', 'en': 'Height (cm)'},
    'obWeight': {'ko': '몸무게 (kg)', 'en': 'Weight (kg)'},
    'obAge': {'ko': '만 나이', 'en': 'Age'},
    'obAgeHint': {
      'ko': '만 나이로 입력해주세요. 올해 생일이 아직이면 한 살 빼세요.',
      'en': 'Your age in completed years.',
    },
    'obAgeByNumber': {'ko': '나이 입력', 'en': 'Enter age'},
    'obAgeByBirth': {'ko': '생일 입력', 'en': 'Birth date'},
    'obBirthDate': {'ko': '생년월일', 'en': 'Date of birth'},
    'obAgeFromBirth': {
      'ko': '만 {n}세 — 생일이 지나면 자동으로 올라갑니다',
      'en': '{n} years old — updates itself on your birthday',
    },
    'obMale': {'ko': '남성', 'en': 'Male'},
    'obFemale': {'ko': '여성', 'en': 'Female'},
    'obGoalTitle': {'ko': '목표가 무엇인가요?', 'en': 'What is your goal?'},
    'goalStrength': {'ko': '근력 향상', 'en': 'Build strength'},
    'goalWeightLoss': {'ko': '체중 감량', 'en': 'Lose weight'},
    'goalEndurance': {'ko': '체력 증진', 'en': 'Boost endurance'},
    'goalHabit': {'ko': '운동 습관 만들기', 'en': 'Build the habit'},
    'obScheduleTitle': {
      'ko': '일주일에 얼마나 운동할 수 있나요?',
      'en': 'How often can you train?',
    },
    'obDaysPerWeek': {'ko': '주당 운동 일수', 'en': 'Days per week'},
    'obMinutes': {'ko': '회당 시간 (분)', 'en': 'Minutes per workout'},
    'obEquipTitle': {
      'ko': '가지고 있는 도구를 골라주세요',
      'en': 'Which equipment do you own?',
    },
    'obEquipNone': {
      'ko': '없어도 괜찮아요 — 맨몸운동만으로 계획을 짭니다.',
      'en': 'None is fine — we plan with bodyweight only.',
    },
    'equipBand': {'ko': '탄력밴드', 'en': 'Resistance band'},
    'equipDumbbell': {'ko': '덤벨', 'en': 'Dumbbells'},
    'equipMat': {'ko': '요가매트', 'en': 'Yoga mat'},
    'equipBar': {'ko': '철봉', 'en': 'Pull-up bar'},
    'equipKettlebell': {'ko': '케틀벨', 'en': 'Kettlebell'},
    'histTitle': {'ko': '운동 경력', 'en': 'Training history'},
    'histBody': {
      'ko':
          '레벨은 지금 체력과 운동 경력을 함께 봅니다. 오래 쉬었다면 경력이 일부만 반영되지만, 근육기억이 있어 처음부터 다시 시작하지는 않습니다.',
      'en':
          'Your level weighs current fitness and training history. A long break counts some of the history less, but muscle memory means you never start from zero again.',
    },
    'histQuestion': {
      'ko': '지금까지 운동한 기간은 모두 합쳐 얼마나 되나요?',
      'en': 'How long have you trained, all told?',
    },
    'histNone': {'ko': '처음', 'en': 'Never'},
    'histMonths': {'ko': '{n}개월', 'en': '{n} mo'},
    'histYears': {'ko': '{n}년 이상', 'en': '{n}+ yr'},
    'layoffQuestion': {
      'ko': '마지막으로 꾸준히 운동한 지 얼마나 됐나요?',
      'en': 'When did you last train regularly?',
    },
    'layoffNone': {'ko': '지금도 하는 중', 'en': 'Still training'},
    'layoffWeeks': {'ko': '{n}주 쉼', 'en': '{n} wk off'},
    'layoffMonths': {'ko': '{n}개월 쉼', 'en': '{n} mo off'},
    'histPreview': {
      'ko': '경력의 {p}%가 반영되어 경력 레벨 {l}입니다.',
      'en': '{p}% of your history counts: experience level {l}.',
    },
    'histReturning': {
      'ko': '복귀 모드: 처음 3주간은 운동은 그대로, 세트만 하나씩 줄여 시작합니다.',
      'en':
          'Return mode: for the first 3 weeks the exercises stay, with one set fewer each.',
    },
    'obTestTitle': {'ko': '체력 테스트', 'en': 'Fitness test'},
    'obTestBody': {
      'ko': '쉬지 않고 할 수 있는 최대 횟수를 입력하세요.\n잘 모르면 대략적인 값도 좋습니다.',
      'en':
          'Enter the max reps you can do without resting.\nA rough estimate is fine.',
    },
    'obMaxPushups': {'ko': '최대 푸시업 횟수', 'en': 'Max push-ups'},
    'obMaxSquats': {'ko': '최대 스쿼트 횟수', 'en': 'Max squats'},
    'obFinish': {'ko': '내 운동계획 만들기', 'en': 'Create my plan'},
    'next': {'ko': '다음', 'en': 'Next'},
    'back': {'ko': '이전', 'en': 'Back'},
    // home
    'todayWorkout': {'ko': '오늘의 운동', 'en': "Today's workout"},
    'restDay': {'ko': '오늘은 휴식일입니다', 'en': 'Today is a rest day'},
    'restDayBody': {
      'ko': '가벼운 스트레칭으로 몸을 풀어주세요.',
      'en': 'Loosen up with light stretching.',
    },
    'startWorkout': {'ko': '운동 시작', 'en': 'Start workout'},
    'trainAgain': {'ko': '한 번 더', 'en': 'Train again'},
    'seeRecord': {'ko': '기록 보기', 'en': 'See the record'},
    'level': {'ko': '레벨', 'en': 'Level'},
    'weeklyGoal': {'ko': '이번 주', 'en': 'This week'},
    'sessions': {'ko': '회', 'en': ' times'},
    'sets': {'ko': '세트', 'en': 'sets'},
    'reps': {'ko': '회', 'en': 'reps'},
    'seconds': {'ko': '초', 'en': 'sec'},
    'minutes': {'ko': '분', 'en': 'min'},
    // plan
    'myPlan': {'ko': '내 운동계획', 'en': 'My plan'},
    'regeneratePlan': {'ko': '계획 다시 만들기', 'en': 'Regenerate plan'},
    'regenerateBody': {
      'ko': '최근 운동 기록을 반영해 계획을 새로 만듭니다.',
      'en': 'Rebuilds the plan using your recent workout records.',
    },
    'focusFullBody': {'ko': '전신', 'en': 'Full body'},
    'focusUpper': {'ko': '상체', 'en': 'Upper body'},
    'focusLower': {'ko': '하체', 'en': 'Lower body'},
    'focusCore': {'ko': '코어', 'en': 'Core'},
    'mon': {'ko': '월', 'en': 'Mon'},
    'tue': {'ko': '화', 'en': 'Tue'},
    'wed': {'ko': '수', 'en': 'Wed'},
    'thu': {'ko': '목', 'en': 'Thu'},
    'fri': {'ko': '금', 'en': 'Fri'},
    'sat': {'ko': '토', 'en': 'Sat'},
    'sun': {'ko': '일', 'en': 'Sun'},
    // session
    'getReady': {'ko': '준비하세요', 'en': 'Get ready'},
    'privacyMode': {'ko': '프라이버시 모드', 'en': 'Privacy mode'},
    'privacyOn': {
      'ko': '프라이버시 모드 — 카메라 영상 대신 몸 형체만 보입니다. 저장은 원래부터 관절 좌표뿐입니다.',
      'en':
          'Privacy mode — a body silhouette instead of the camera image. Only joint positions were ever stored anyway.',
    },
    'privacyOff': {'ko': '카메라 화면으로 돌아왔습니다', 'en': 'Back to the camera view'},
    'manualCountHint': {
      'ko': '이 동작은 자동 카운팅이 없습니다. 목표 횟수를 채우면 세트 완료를 눌러주세요.',
      'en':
          'No auto-count for this move — tap Set done when you reach the target.',
    },
    'silhouetteOn': {'ko': '실루엣', 'en': 'Silhouette'},
    'noBodyTitle': {'ko': '몸이 아직 안 잡혔어요', 'en': 'No body found yet'},
    'noBodySub': {
      'ko': '머리부터 발끝까지 보이게 폰을 세우고 2~3걸음 물러서세요. 실루엣 모드는 카메라 화면을 뿌옇게 보여 줍니다.',
      'en':
          'Prop the phone up and step back until you fit head to toe. Silhouette mode shows the camera picture frosted.',
    },
    'noBodyShowCamera': {'ko': '카메라 화면으로 보기', 'en': 'Show the camera view'},
    'poseErr': {
      'ko': '자세 인식이 동작하지 않습니다',
      'en': 'Pose detection is not working',
    },
    'cameraOn': {'ko': '카메라', 'en': 'Camera'},
    'flipShort': {'ko': '전환', 'en': 'Flip'},
    'zoomLimitFront': {
      'ko': '전면 카메라는 여기까지입니다. 전신을 담으려면 후면 카메라(0.5배 광각)로 전환하세요.',
      'en':
          'The front camera stops here. Flip to the rear camera (0.5x wide) to fit your whole body.',
    },
    'zoomLimit': {
      'ko': '이 렌즈는 여기까지입니다. 폰을 더 멀리 두세요.',
      'en': 'This lens stops here. Move the phone further away.',
    },
    'flipCamera': {
      'ko': '카메라 전환 (후면은 0.5배 광각으로 전신이 잘 들어옵니다)',
      'en': 'Flip camera (the rear 0.5x fits a whole body)',
    },
    'getInFrame': {
      'ko': '전신이 화면에 나오도록 서주세요',
      'en': 'Step back until your whole body is visible',
    },
    'resting': {'ko': '휴식 중', 'en': 'Resting'},
    'working': {'ko': '운동 중', 'en': 'Working'},
    'setDone': {'ko': '세트 완료', 'en': 'Set done'},
    // per-exercise choice: camera or phone-in-pocket
    'countWithTitle': {
      'ko': '이 운동은 어떻게 셀까요?',
      'en': 'How should this one be counted?',
    },
    'countWithCamera': {'ko': '카메라로', 'en': 'With the camera'},
    'countWithCameraSub': {
      'ko': '자세까지 보고 실루엣을 기록합니다',
      'en': 'Watches your form and records the silhouette',
    },
    'countWithPocket': {'ko': '주머니에 넣고', 'en': 'Phone in pocket'},
    'countWithPocketSub': {
      'ko': '카메라는 꺼지고 움직임으로만 셉니다. 세트가 끝나면 진동',
      'en': 'Camera off; counts from motion and vibrates when the set is done',
    },
    'pocketPutAway': {
      'ko': '폰을 주머니에 넣으세요',
      'en': 'Put the phone in your pocket',
    },
    'pocketStartsIn': {'ko': '{n}초 후 시작', 'en': 'Starting in {n}s'},
    'pocketCounting': {
      'ko': '주머니 모드 · 움직임으로 세는 중',
      'en': 'Pocket mode · counting from motion',
    },
    'pocketStill': {
      'ko': '팔만 움직이는 운동 · 주머니로는 셀 수 없어요',
      'en': 'Arms-only move · the pocket cannot count this one',
    },
    'pocketStillHint': {
      'ko': '세트가 끝나면 「세트 완료」를 눌러 주세요',
      'en': 'Tap "Set done" when the set ends',
    },
    'brPocketNote': {
      'ko': '운동 {a}개는 주머니에서 세고, 팔만 움직이는 {m}개는 세트가 끝나면 눌러 주세요.',
      'en':
          '{a} moves are counted from the pocket; for {m} arms-only moves, tap when a set ends.',
    },
    'brVoice': {'ko': '숫자 읽어 주기', 'en': 'Say the count'},
    'brVoiceSub': {
      'ko': '듣고 있는 음악은 끊지 않고 그 위에 숫자만 말합니다.',
      'en': 'Your music keeps playing; the numbers are spoken over it.',
    },
    'voiceOff': {'ko': '끔', 'en': 'Off'},
    'voiceAll': {'ko': '전부', 'en': 'All'},
    'voiceLast3': {'ko': '마지막 3개', 'en': 'Last 3'},
    'voiceLast': {'ko': '마지막만', 'en': 'Last only'},
    'mtTitle': {'ko': '주머니 세기 시험', 'en': 'Pocket count test'},
    'mtSub': {
      'ko': '운동을 골라 실제로 해 보고, 센 횟수와 실제 횟수를 비교합니다.',
      'en':
          'Pick a move, do it, and compare the count with what you really did.',
    },
    'mtPick': {'ko': '운동 고르기', 'en': 'Pick a move'},
    'mtStart': {'ko': '시작 (5초 뒤)', 'en': 'Start (in 5 s)'},
    'mtStop': {'ko': '길게 눌러 끝내기', 'en': 'Hold to finish'},
    'mtActual': {'ko': '실제로 몇 회 했나요?', 'en': 'How many did you really do?'},
    'mtSave': {'ko': '저장', 'en': 'Save'},
    'mtCounted': {'ko': '센 횟수 {c} · 실제 {a}', 'en': 'Counted {c} · real {a}'},
    'mtNone': {'ko': '아직 시험한 기록이 없습니다.', 'en': 'No tests yet.'},
    'mtSendHint': {
      'ko': '센서 기록은 프로필의 「관절 기록 보내기」로 함께 보내집니다.',
      'en': 'Sensor traces go out with "Send joint recordings" in Profile.',
    },
    'mtFitBody': {'ko': '몸이 위아래로 움직임', 'en': 'Body moves up and down'},
    'mtFitLimb': {'ko': '다리만 움직임', 'en': 'Leg only'},
    'mtFitStill': {
      'ko': '팔만 움직임(주머니로 못 셈)',
      'en': 'Arms only (pocket cannot count)',
    },
    'pocketTiming': {
      'ko': '주머니 모드 · 시간을 재는 중',
      'en': 'Pocket mode · timing the hold',
    },
    'pocketRestHint': {
      'ko': '다시 움직이기 시작하면 다음 세트가 자동으로 이어집니다',
      'en': 'The next set starts on its own once you move again',
    },
    'pocketDoneHint': {
      'ko': '진동 1번 = 1회 · 길게 2번 = 세트 완료 · 길게 3번 = 운동 완료',
      'en': 'Buzz = 1 rep · 2 long = set done · 3 long = exercise done',
    },
    'holdToUnlock': {'ko': '길게 눌러 잠금 해제', 'en': 'Hold to unlock'},
    'lockScreen': {'ko': '화면 잠금', 'en': 'Lock screen'},
    'pocketMissedHint': {
      'ko': '덜 세어졌으면 세트 완료 후 기록에서 고칠 수 있어요',
      'en': 'Miscounted? You can fix it in the record afterwards',
    },
    'nextExercise': {'ko': '다음 운동', 'en': 'Next exercise'},
    'finishWorkout': {'ko': '운동 종료', 'en': 'Finish workout'},
    'exitTitle': {'ko': '운동을 끝낼까요?', 'en': 'End the workout?'},
    'exitSub': {
      'ko': '지금까지 한 세트는 기록에 남아요.',
      'en': 'The sets you finished stay in your records.',
    },
    'exitSubNone': {
      'ko': '아직 끝낸 세트가 없어서 저장할 기록이 없어요.',
      'en': 'No set is finished yet, so there is nothing to save.',
    },
    'exitSave': {'ko': '지금까지 한 것 저장하고 끝내기', 'en': 'Save what I did and end'},
    'exitNoSave': {'ko': '끝내기', 'en': 'End'},
    'keepGoing': {'ko': '계속하기', 'en': 'Keep going'},
    'pocketCountdownUnit': {'ko': '초 뒤 시작', 'en': 'seconds to start'},
    'workoutComplete': {'ko': '운동 완료!', 'en': 'Workout complete!'},
    'totalTime': {'ko': '총 시간', 'en': 'Total time'},
    'totalReps': {'ko': '총 횟수', 'en': 'Total reps'},
    'avgRest': {'ko': '평균 휴식', 'en': 'Avg rest'},
    'motionDataSize': {'ko': '움직임 기록 용량', 'en': 'Motion data size'},
    'backToHome': {'ko': '홈으로', 'en': 'Back to home'},
    'cameraDenied': {
      'ko': '카메라 권한이 필요합니다. 설정에서 허용해주세요.',
      'en': 'Camera permission is required. Please allow it in settings.',
    },
    'holdSeconds': {'ko': '버티기', 'en': 'Hold'},
    'target': {'ko': '목표', 'en': 'Target'},
    // history / replay
    'noHistory': {'ko': '아직 운동 기록이 없습니다', 'en': 'No workouts recorded yet'},
    'replay': {'ko': '리플레이', 'en': 'Replay'},
    'motionReplay': {'ko': '움직임 리플레이', 'en': 'Motion replay'},
    'play': {'ko': '재생', 'en': 'Play'},
    'pause': {'ko': '일시정지', 'en': 'Pause'},
    // guide
    'guideTitle': {'ko': '운동 가이드', 'en': 'Exercise guide'},
    'animPackTitle': {'ko': '동작 애니메이션 내려받기', 'en': 'Download the animations'},
    'animPackBody': {
      'ko':
          '큰 그림을 처음 열 때 운동마다 자동으로 받습니다(약 0.4MB). 전부 미리 받아두면 오프라인에서도 움직입니다(운동 {n}개, 약 {mb}MB).',
      'en':
          'Each exercise fetches its loop the first time you open it (~0.4 MB). Download all {n} now (~{mb} MB) to have them offline.',
    },
    'animPackAll': {'ko': '전부 받기', 'en': 'Get all'},
    'animPackProgress': {'ko': '내려받는 중 {d}/{t}', 'en': 'Downloading {d}/{t}'},
    'animPackDone': {'ko': '애니메이션 {n}개 준비됨', 'en': '{n} animations ready'},
    'animPackFailed': {
      'ko': '{n}개를 못 받았습니다. 연결을 확인하고 다시 시도하세요.',
      'en': '{n} failed. Check the connection and try again.',
    },
    'equipment': {'ko': '도구', 'en': 'Equipment'},
    'bodyweight': {'ko': '맨몸', 'en': 'Bodyweight'},
    'difficulty': {'ko': '난이도', 'en': 'Difficulty'},
    'diffEasy': {'ko': '쉬움', 'en': 'Easy'},
    'diffMid': {'ko': '보통', 'en': 'Medium'},
    'diffHard': {'ko': '어려움', 'en': 'Hard'},
    'cameraCountable': {'ko': '카메라로 셀 수 있음', 'en': 'Camera can count'},
    'muscles': {'ko': '자극 부위', 'en': 'Muscles'},
    'howTo': {'ko': '동작 방법', 'en': 'How to'},
    'guideEasier': {'ko': '쉽게', 'en': 'Easier'},
    'guideHarder': {'ko': '어렵게', 'en': 'Harder'},
    'trackable': {'ko': '자동 카운팅 지원', 'en': 'Auto rep-count'},
    'language': {'ko': '언어', 'en': 'Language'},
    // record review / edit
    'reviewTitle': {'ko': '기록 확인 · 수정', 'en': 'Review & edit records'},
    'reviewBody': {
      'ko': '앱이 자동으로 기록한 값입니다. 실제와 다르면 직접 고쳐주세요.',
      'en': 'These were recorded automatically. Fix anything that looks off.',
    },
    'reviewRecords': {'ko': '기록 확인/수정', 'en': 'Review records'},
    'set': {'ko': '세트', 'en': 'Set'},
    'restLabel': {'ko': '휴식', 'en': 'Rest'},
    'save': {'ko': '저장', 'en': 'Save'},
    'saved': {'ko': '저장되었습니다', 'en': 'Saved'},
    'edit': {'ko': '수정', 'en': 'Edit'},
    // ---------- ACSM schedule ----------
    'tabSchedule': {'ko': '계획', 'en': 'Plan'},
    'scheduleTitle': {'ko': '계획', 'en': 'Plan'},
    // base UX (2026-11-10): one job per tab — today runs, plan adjusts, history shows
    'noPhoneDid': {
      'ko': '폰 없이 했어요 · 직접 기록',
      'en': 'Did it without the phone · log by hand',
    },
    'noPhoneTitle': {'ko': '직접 기록', 'en': 'Log by hand'},
    'noPhoneBody': {
      'ko': '카메라·주머니로 세지 않고 운동한 날, 한 세트만 체크하고 횟수를 적으세요.',
      'en':
          'For a day you trained without the camera or pocket counter: tick the sets and enter the reps.',
    },
    'planTodayHint': {
      'ko': '운동과 기록은 「오늘」 탭에서 합니다.',
      'en': 'Train and log from the Today tab.',
    },
    'histAuto': {'ko': '자동', 'en': 'Auto'},
    'histManual': {'ko': '직접 기록', 'en': 'By hand'},
    'histSide': {'ko': '다른 활동', 'en': 'Side'},
    'obTestSkip': {'ko': '잘 모르겠어요 · 건너뛰기', 'en': "Not sure · skip"},
    'countWithChange': {'ko': '세는 방법 바꾸기', 'en': 'Change how to count'},
    'acsmBadge': {'ko': 'ACSM 2026 권고 기반', 'en': 'Based on ACSM 2026'},
    'noScheduleTitle': {'ko': '아직 계획이 없어요', 'en': 'No plan yet'},
    'noScheduleBody': {
      'ko': '운동 방식과 분할을 고르면 ACSM 2026 권고에 맞춰 계획을 자동으로 짜드립니다.',
      'en':
          'Pick a training track and a split — we build a weekly plan that follows the ACSM 2026 guidance.',
    },
    'makeSchedule': {'ko': '계획 만들기', 'en': 'Build my plan'},
    'remakeSchedule': {'ko': '계획 다시 짜기', 'en': 'Rebuild plan'},
    'remakeScheduleSub': {
      'ko': '운동 방식(맨몸·소도구·기구 여러 개)·분할·기구·사이드 활동 바꾸기',
      'en':
          'Change tracks (bodyweight · gear · machines, any mix), split, machines, side activities',
    },
    'scheduleCreated': {'ko': '계획이 만들어졌습니다', 'en': 'Plan created'},
    // setup: mode
    'modeTitle': {'ko': '어떤 방식으로 운동하시나요?', 'en': 'How do you train?'},
    'modeBody': {
      'ko':
          '여러 개 골라도 됩니다. 고른 방식들을 섞어서 운동하는 날마다 번갈아 넣습니다 — 헬스장 날에도 맨몸·밴드 운동이 섞이고, 집에서는 가진 도구를 씁니다.',
      'en':
          'Pick as many as apply. The plan mixes them inside every workout — a gym day still has bodyweight and band work, a home day uses what you own.',
    },
    'modeBodyweight': {'ko': '맨몸운동', 'en': 'Bodyweight'},
    'modeBodyweightDesc': {
      'ko': '도구 없이 몸만으로. 집·야외 어디서나.',
      'en': 'Nothing but your body — anywhere.',
    },
    'modeGear': {'ko': '집에서 기구', 'en': 'Home gear'},
    'modeGearDesc': {
      'ko': '밴드·덤벨·매트·철봉 등 가진 도구를 고르면 그에 맞는 운동을 추천합니다.',
      'en':
          'Tell us what you own — band, dumbbells, mat, bar — and we pick to match.',
    },
    'modeMachine': {'ko': '헬스장', 'en': 'Gym'},
    'modeMachineDesc': {
      'ko': '헬스장 머신·프리웨이트로 분할 운동을 구성합니다.',
      'en': 'Build the split around gym machines and free weights.',
    },
    // setup: gear
    'gearTitle': {'ko': '가지고 있는 도구를 골라주세요', 'en': 'Which gear do you own?'},
    'gearBody': {
      'ko': '고른 도구로 할 수 있는 운동만 계획에 들어갑니다.',
      'en':
          'Only exercises you can do with the selected gear go into the plan.',
    },
    // setup: machines
    'machineTitle': {
      'ko': '헬스장에 있는 기구를 확인해주세요',
      'en': 'Confirm the machines at your gym',
    },
    'machineBody': {
      'ko':
          '일반적인 헬스장 기구는 미리 선택해 두었습니다. 없는 기구는 선택을 해제하고, 추가로 있는 기구는 아래에서 골라주세요.',
      'en':
          'The machines most gyms have are pre-selected. Deselect anything your gym lacks, and add extras below.',
    },
    'machineCommon': {
      'ko': '일반 헬스장 기구 (기본 선택)',
      'en': 'Standard gym machines (pre-selected)',
    },
    'machineExtra': {'ko': '추가 기구', 'en': 'Extra machines'},
    'selectAll': {'ko': '전체 선택', 'en': 'Select all'},
    'clearAll': {'ko': '전체 해제', 'en': 'Clear all'},
    'selectedCount': {'ko': '개 선택됨', 'en': 'selected'},
    'noMachineSelected': {
      'ko': '기구를 하나 이상 선택해주세요.',
      'en': 'Select at least one machine.',
    },
    'noGearSelected': {
      'ko': '도구를 하나 이상 선택해주세요.',
      'en': 'Select at least one piece of gear.',
    },
    // setup: split
    'splitTitle': {'ko': '몇 분할로 하시겠어요?', 'en': 'Which split?'},
    'splitBody': {
      'ko':
          '요일은 정하지 않습니다. 운동한 날을 기준으로 A→B→C 순서가 이어지고, 6일 운동하면 하루는 다른 운동을 추천합니다. ACSM 2026은 주요 근육군을 주 2회 이상 권장하므로 3분할이 가장 잘 맞습니다.',
      'en':
          'No fixed weekdays. The workouts follow on from whichever day you trained, and after six days one day is suggested for something else. ACSM 2026 asks for every major muscle group 2+ times a week, which a 3-way split fits best.',
    },
    'split3': {'ko': '3분할', 'en': '3-way split'},
    'split3Desc': {'ko': '밀기 · 당기기 · 하체+코어', 'en': 'Push · Pull · Legs+Core'},
    'split4': {'ko': '4분할', 'en': '4-way split'},
    'split4Desc': {
      'ko': '가슴+삼두 · 등+이두 · 어깨+코어 · 하체',
      'en': 'Chest+Tri · Back+Bi · Shoulders+Core · Legs',
    },
    'split5': {'ko': '5분할', 'en': '5-way split'},
    'split5Desc': {
      'ko': '가슴 · 등 · 어깨 · 하체 · 팔+코어',
      'en': 'Chest · Back · Shoulders · Legs · Arms+Core',
    },
    'rotationLine': {
      'ko': '6일 순환 · 부위별 주 {n}회',
      'en': '6-day rotation · each muscle {n}x a week',
    },
    'sideTitle': {'ko': '사이드 운동을 추가할까요?', 'en': 'Add side activities?'},
    'sideBody': {
      'ko':
          '등산·클라이밍·러닝·댄스 같은 활동입니다. 정해진 요일에 표시되고, 그날 분할 운동은 다음 운동하는 날로 넘어갑니다. 시간은 주간 유산소에 반영됩니다. 없으면 건너뛰세요.',
      'en':
          'Hiking, climbing, running, dance... They show up on the day you pick, the split simply waits for your next training day, and the minutes count toward weekly cardio. Skip if none.',
    },
    'sideWhichDay': {'ko': '하는 요일', 'en': 'Day'},
    'sideMinutes': {'ko': '시간', 'en': 'Time'},
    'weekdayTitle': {'ko': '무슨 요일에 하시겠어요?', 'en': 'Which days?'},
    'weekdayBody': {
      'ko': '기본값은 같은 부위가 48시간 이상 쉬도록 배치한 요일입니다. 원하시는 요일로 바꾸셔도 됩니다.',
      'en':
          'The default spread gives each muscle group 48 h of rest. Change it to whatever fits your week.',
    },
    'weekdayCount': {'ko': '{n}일 중 {s}일 선택', 'en': '{s} of {n} days picked'},
    'weekdayNeedMore': {
      'ko': '{n}분할이므로 요일을 정확히 {n}개 골라주세요.',
      'en': 'A {n}-day split needs exactly {n} days.',
    },
    'weekdayReset': {'ko': '기본 요일로', 'en': 'Reset'},
    'weekdayBackToBack': {
      'ko': '연달아 붙은 날이 있습니다. 분할이라 부위는 겹치지 않지만, 피로가 쌓이면 하루 띄우는 편이 낫습니다.',
      'en':
          'Some days are back to back. A split trains different muscles each day, so it works — but a rest day between helps recovery.',
    },
    // setup: options
    'optionTitle': {'ko': '마지막으로 확인해주세요', 'en': 'One last check'},
    'sessionMinutes': {'ko': '회당 운동 시간', 'en': 'Minutes per workout'},
    // day titles
    'dayPush': {
      'ko': '밀기 (가슴·어깨·삼두)',
      'en': 'Push (chest · shoulders · triceps)',
    },
    'dayPull': {'ko': '당기기 (등·이두)', 'en': 'Pull (back · biceps)'},
    'dayLegsCore': {'ko': '하체 · 코어', 'en': 'Legs · Core'},
    'dayChestTri': {'ko': '가슴 · 삼두', 'en': 'Chest · Triceps'},
    'dayBackBi': {'ko': '등 · 이두', 'en': 'Back · Biceps'},
    'dayShoulderCore': {'ko': '어깨 · 코어', 'en': 'Shoulders · Core'},
    'dayLegs': {'ko': '하체', 'en': 'Legs'},
    'dayChest': {'ko': '가슴', 'en': 'Chest'},
    'dayBack': {'ko': '등', 'en': 'Back'},
    'dayShoulder': {'ko': '어깨', 'en': 'Shoulders'},
    'dayArmsCore': {'ko': '팔 · 코어', 'en': 'Arms · Core'},
    // body parts
    'partChest': {'ko': '가슴', 'en': 'Chest'},
    'partBack': {'ko': '등', 'en': 'Back'},
    'partShoulders': {'ko': '어깨', 'en': 'Shoulders'},
    'partBiceps': {'ko': '이두', 'en': 'Biceps'},
    'partTriceps': {'ko': '삼두', 'en': 'Triceps'},
    'partLegs': {'ko': '하체', 'en': 'Legs'},
    'partGlutes': {'ko': '엉덩이', 'en': 'Glutes'},
    'partCore': {'ko': '코어', 'en': 'Core'},
    'partCardio': {'ko': '유산소', 'en': 'Cardio'},
    // schedule / day detail
    'warmup': {'ko': '워밍업', 'en': 'Warm-up'},
    'cardioBlock': {'ko': '유산소', 'en': 'Cardio'},
    'weeklyCardio': {'ko': '주간 유산소 목표', 'en': 'Weekly cardio target'},
    'restBetweenSets': {'ko': '세트 간 휴식', 'en': 'Rest between sets'},
    'todayLabel': {'ko': '오늘', 'en': 'Today'},
    'acsmTipTitle': {'ko': 'ACSM 2026 요약', 'en': 'ACSM 2026 in short'},
    'acsmTipBody': {
      'ko':
          '핵심 한 줄: 모든 주요 근육군을 주 2회 이상, 높은 노력으로.\n\n'
          '• 근력: 고부하(한 번에 들 수 있는 최대 무게의 80% 이상), 완전 가동범위, 운동당 2~3세트, 핵심 운동을 앞에\n'
          '• 근비대: 근육군별 주 10세트 이상. 부하는 최대 무게의 30~100% 어디서든 (노력이 충분하면)\n'
          '• 노력: 실패지점까지 가지 말고 2~3회 여유 횟수(더 할 수 있었던 횟수)를 남기고 멈추기\n'
          '• 최소 용량: 운동당 2세트만 해도 분명한 효과\n'
          '• 부위 프레임: 상/하체 × 밀기/당기기 4부위면 주요 근육군 커버에 충분\n'
          '• 중강도 유산소 주 150분 이상 (체중감량은 더 많이)\n\n'
          '2009년판과 달리, 다음은 효과 차이가 없다고 정리됐습니다:\n'
          '실패지점 훈련 · 머신 vs 프리웨이트 · 세트 구조 · 근긴장 시간 · '
          '주기화 · 운동 시간대 · 세트 간 휴식 길이.\n'
          '그래서 이 앱의 휴식 시간은 권고가 아니라 편의를 위한 기본값입니다.',
      'en':
          'In one line: train every major muscle group 2+ times a week, with high effort.\n\n'
          '• Strength: heavy load (80%+ of the most you can lift once), full range, 2-3 sets per exercise, key lifts first\n'
          '• Hypertrophy: 10+ sets per muscle group per week. Load anywhere from 30-100% of that max if effort is high\n'
          '• Effort: stop with 2-3 reps in reserve (reps you could still do) instead of going to failure\n'
          '• Minimal dose: 2 sets per exercise is already clearly worth doing\n'
          '• Coverage: upper/lower x push/pull is enough to hit the major groups\n'
          '• 150+ min of moderate cardio a week (more for weight loss)\n\n'
          'Unlike the 2009 stand, these were found to make no difference:\n'
          'training to failure · machines vs free weights · set structure · time under tension · '
          'periodisation · time of day · how long you rest between sets.\n'
          'So the rest times here are a convenience default, not a recommendation.',
    },
    'rirLabel': {'ko': '여유 횟수', 'en': 'Reps in reserve'},
    'rirHint': {
      'ko': '여유 {n}회 남기고 멈추기',
      'en': 'stop {n} reps short of failure',
    },
    'restOptional': {'ko': '휴식(권고 아님)', 'en': 'rest (not prescribed)'},
    'restNoteTitle': {
      'ko': '세트 사이 휴식은 3분',
      'en': 'Rest 3 minutes between sets',
    },
    'restNoteBody': {
      'ko':
          '휴식 길이를 직접 비교한 연구들은 긴 휴식 쪽 손을 들어줍니다. 숙련자에게 1분 vs 3분을 8주 비교한 연구(Schoenfeld 2016)에서 3분 쪽이 근력과 근두께 모두 더 늘었고, 1분 vs 5분 비교(McKendry 2016)에서는 짧은 휴식이 운동 후 근단백질 합성을 둔화시켰습니다. 9개 시험을 모은 메타분석(Singer 2024)은 60초 미만 휴식이 근비대에 불리하다고 봤습니다. 그래서 기본 휴식을 3분으로 둡니다 — 다음 세트를 온 힘으로 할 수 있을 만큼 쉬는 게 핵심입니다.',
      'en':
          'Trials that isolate rest length favour longer rests. In trained lifters, 3 min beat 1 min for both strength and muscle thickness over 8 weeks (Schoenfeld 2016); 1 min vs 5 min showed short rest blunting post-exercise muscle protein synthesis (McKendry 2016); and a meta-analysis of 9 trials (Singer 2024) found resting under 60 s costs hypertrophy. So the default is 3 minutes — long enough that the next set is a full-effort set.',
    },
    'restTarget': {'ko': '권장 3:00', 'en': 'aim for 3:00'},
    'restReady': {
      'ko': '3분 쉬었어요 — 준비되면 다음 세트',
      'en': '3 minutes rested — next set when ready',
    },
    'restKeepGoing': {
      'ko': '다음 세트를 온 힘으로 할 수 있을 때까지 쉬세요',
      'en': 'Rest until the next set can be a full-effort set',
    },
    'freqNote': {
      'ko':
          '분할 운동은 각 부위를 주 1회 자극합니다. ACSM은 부위별 주 2회 이상을 권장하므로, 여력이 되면 같은 사이클을 주 2회 돌리거나 부위별 세트 수를 늘리세요.',
      'en':
          'A split hits each muscle group once a week. ACSM asks for 2+ times, so run the cycle twice a week or add sets per muscle group when you can.',
    },
    'cardioSum': {'ko': '계획 합계', 'en': 'In this plan'},
    'cardioGapNote': {
      'ko': '남는 유산소 시간은 휴식일에 가볍게 채우세요.',
      'en': 'Make up the remaining cardio on your rest days.',
    },
    'addLoadHint': {
      'ko': '2회 연속 목표를 넘겼습니다 — 중량이나 난이도를 올릴 때입니다.',
      'en': 'You beat the target twice in a row — time to add load.',
    },
    // performance log
    'logToday': {'ko': '수행 기록하기', 'en': 'Log what I did'},
    'editLog': {'ko': '수행 기록 수정', 'en': 'Edit my log'},
    'logTitle': {'ko': '실제 수행 내역', 'en': 'What I actually did'},
    'logBody': {
      'ko': '실제로 한 세트에 체크하고 횟수와 중량을 적어주세요. 다음 계획에 반영됩니다.',
      'en':
          'Tick the sets you actually did and enter the real reps and load. It feeds the next plan.',
    },
    'markSkipped': {'ko': '이 날은 건너뜀', 'en': 'Skipped this day'},
    'setNo': {'ko': '세트', 'en': 'Set'},
    'weightLast': {'ko': '지난번 {w}', 'en': 'Last time {w}'},
    'weightStep': {'ko': '증가 단위', 'en': 'Increment'},
    'weightStepThis': {'ko': '(이 운동만)', 'en': '(this exercise)'},
    'weightStepAllNote': {'ko': '(기본값)', 'en': '(default)'},
    'weightStepAll': {'ko': '모든 운동 기본으로', 'en': 'Use for all'},
    'weightClear': {'ko': '지우기', 'en': 'Clear'},
    'confirmBtn': {'ko': '확인', 'en': 'OK'},
    'weightEmpty': {'ko': '무게', 'en': 'load'},
    'weightKg': {'ko': '중량(kg)', 'en': 'Weight (kg)'},
    'planned': {'ko': '계획', 'en': 'Planned'},
    'actual': {'ko': '실제', 'en': 'Actual'},
    'noteHint': {
      'ko': '메모 (컨디션, 통증, 변경 사항 등)',
      'en': 'Notes (condition, pain, changes)',
    },
    'cardioDone': {'ko': '유산소 실제 시간 (분)', 'en': 'Cardio actually done (min)'},
    'saveLog': {'ko': '기록 저장', 'en': 'Save log'},
    'logSaved': {'ko': '수행 기록이 저장되었습니다', 'en': 'Log saved'},
    'deleteLog': {'ko': '기록 삭제', 'en': 'Delete log'},
    'adherence': {'ko': '계획 중 한 비율', 'en': 'Done of plan'},
    'weekAdherence': {'ko': '이번 주 계획 중 한 비율', 'en': 'Done of plan this week'},
    'statusDone': {'ko': '완료', 'en': 'Done'},
    'statusPartial': {'ko': '일부 수행', 'en': 'Partial'},
    'statusSkipped': {'ko': '건너뜀', 'en': 'Skipped'},
    'statusNotLogged': {'ko': '미기록', 'en': 'Not logged'},
    'logHistory': {'ko': '수행 기록', 'en': 'Log history'},
    'noLogs': {'ko': '아직 수행 기록이 없습니다', 'en': 'Nothing logged yet'},
    'totalVolume': {'ko': '들어 올린 무게 합계', 'en': 'Total weight lifted'},
    'doneLabel': {'ko': '완료', 'en': 'Done'},
    'cancel': {'ko': '취소', 'en': 'Cancel'},
    'delete': {'ko': '삭제', 'en': 'Delete'},
    // ---------- profile / settings ----------
    'profileTitle': {'ko': '프로필 · 설정', 'en': 'Profile & settings'},
    'sectionSettings': {'ko': '설정', 'en': 'Settings'},
    'sectionInfo': {'ko': '정보', 'en': 'About'},
    'profileEdit': {'ko': '프로필 다시 설정', 'en': 'Redo my profile'},
    'profileEditSub': {
      'ko': '키·몸무게·목표·도구를 다시 입력하고 계획을 새로 만듭니다',
      'en': 'Re-enter your body, goal and gear, and rebuild the plan',
    },
    'profileEditWarn': {
      'ko': '프로필과 운동계획이 새로 만들어집니다. 지금까지의 운동 기록은 그대로 남습니다.',
      'en':
          'Your profile and plan will be rebuilt. Past workout records are kept.',
    },
    'settingLanguage': {'ko': '언어', 'en': 'Language'},
    'updateSub': {
      'ko': 'GitHub 최신 빌드 확인 · 내려받아 설치',
      'en': 'Check the latest GitHub build and install it',
    },
    'infoVersion': {'ko': '앱 버전', 'en': 'App version'},
    'infoStack': {'ko': '기술 스택', 'en': 'Stack'},
    'infoStackSub': {
      'ko': 'Flutter · ML Kit BlazePose · 로컬 저장',
      'en': 'Flutter · ML Kit BlazePose · local storage',
    },
    'infoPrivacy': {'ko': '개인정보', 'en': 'Privacy'},
    'infoPrivacySub': {'ko': '영상은 저장하지 않습니다', 'en': 'No video is ever stored'},
    'infoPrivacyBody': {
      'ko':
          '카메라 화면은 기기 안에서만 처리되고 영상은 어디에도 저장되지 않습니다. '
          '남는 것은 33개 관절의 좌표뿐이며(코·눈·귀·입의 위치 점 포함), 얼굴 모습도 색도 남지 않습니다. '
          '로그인하지 않으면 기록은 이 기기 안에만 있습니다. '
          '로그인하면 프로필과 운동 기록이 서버에 저장되고, 관절 기록은 직접 「보내기」를 눌렀을 때만 올라갑니다.',
      'en':
          'The camera feed is processed on-device and no video is stored anywhere. '
          'Only 33 joint coordinates remain (including the points for nose, eyes, ears and mouth) — no picture of your face, no colour. '
          'Without signing in, every record stays on this device. '
          'When you sign in, your profile and workout records are stored on the server; joint recordings are uploaded only when you tap Send.',
    },
    'infoData': {'ko': '저장된 기록', 'en': 'Stored records'},
    'infoDataSub': {
      'ko': '운동 {s}번 · {l}일치 기록',
      'en': '{s} workouts · {l} logged days',
    },
    'close': {'ko': '닫기', 'en': 'Close'},
    // ---------- rotation / today ----------
    'skipCarriesOver': {
      'ko': '순서는 다음으로 넘어가고, 부위별로 1개씩 다음 같은 부위 날에 추가됩니다',
      'en':
          'The rotation moves on, and one exercise per body part is added to the next day for that part',
    },
    'makeupBadge': {'ko': '보충', 'en': 'Makeup'},
    'swapExercise': {'ko': '다른 운동으로', 'en': 'Swap exercise'},
    'swapExerciseTitle': {'ko': '{name} 대신 할 운동', 'en': 'Instead of {name}'},
    'swapExerciseBody': {
      'ko':
          '같은 부위를 쓰는 운동입니다. 세트·횟수는 그대로 두고 운동만 바꿉니다. 빼는 운동은 다음 추천에서 뒤로 밀리고, 고른 운동은 앞으로 옵니다.',
      'en':
          'Same body part, same sets and reps — only the movement changes. What you swap out drops down the next recommendations; what you pick moves up.',
    },
    'swapRejectedHeader': {'ko': '전에 빼셨던 운동', 'en': 'Swapped out before'},
    'swapShort': {'ko': '바꾸기', 'en': 'Swap'},
    'editSession': {'ko': '순서·운동 편집', 'en': 'Edit'},
    'sessionEditBody': {
      'ko':
          '오른쪽 손잡이(≡)를 끌어 순서를 바꾸고, 마음에 안 드는 운동은 바꾸기로 같은 부위의 다른 운동을 고르세요. 뺀 운동은 다음 추천에서 뒤로 갑니다.',
      'en':
          'Drag the handle (≡) to reorder. Tap Swap to pick another exercise for the same body part; what you swap out drops down the next recommendations.',
    },
    'swapChosenBefore': {'ko': '전에 고르셨던 운동', 'en': 'chosen before'},
    'logSavedCarried': {
      'ko': '저장했습니다 · 못한 부위 {n}개를 다음 같은 부위 날에 추가했어요',
      'en':
          'Saved · {n} unfinished part(s) added to the next day for that part',
    },
    'swapToday': {'ko': '바꾸기', 'en': 'Swap'},
    'swapTitle': {'ko': '오늘 할 운동 바꾸기', 'en': 'Swap today\'s workout'},
    'swapBody': {
      'ko': '고른 운동이 오늘 운동이 되고, 이후 일정은 거기서부터 이어집니다.',
      'en':
          'The one you pick becomes today\'s workout, and the rest of the plan follows on from it.',
    },
    'freqBadge': {'ko': '부위별 주 {n}회', 'en': '{n}x / muscle / week'},
    'returningBadge': {'ko': '복귀 모드', 'en': 'Returning'},
    'last7Adherence': {'ko': '최근 7일 수행', 'en': 'Last 7 days'},
    'last7Cardio': {'ko': '최근 7일 유산소', 'en': 'Cardio, last 7 days'},
    'freqLowNote': {
      'ko':
          '이 분할은 부위별 주 2회에 못 미칩니다. ACSM 2026은 주요 근육군을 주 2회 이상 권장하니, 가능하면 3분할을 고르세요.',
      'en':
          'This split trains each muscle group less than twice a week. ACSM 2026 asks for 2+, so a 3-way split is the better fit.',
    },
    'makeupPending': {
      'ko': '보충 대기 {n}개 — 해당 부위 날에 자동으로 붙습니다',
      'en': '{n} makeup(s) waiting — they join the next day for their part',
    },
    'offDayTitle': {
      'ko': '오늘은 다른 운동 하는 날',
      'en': 'Today is for something else',
    },
    'offDayBody': {
      'ko': '{n}일 연속 운동했습니다. 6일 운동, 1일은 다른 활동으로 회복하는 게 좋습니다.',
      'en':
          'You have trained {n} days in a row. Six days on, one day doing something else helps you recover.',
    },
    'offDayPinned': {
      'ko': '오늘은 정해두신 사이드 운동 날입니다. 분할 운동은 다음 운동하는 날로 그대로 넘어갑니다.',
      'en':
          'Today is your side-activity day. The split simply waits for your next training day.',
    },
    'didIt': {'ko': '했어요', 'en': 'Did it'},
    'trainAnyway': {'ko': '그래도 오늘 운동하기', 'en': 'Train anyway'},
    'weeklySchedule': {'ko': '이번 주', 'en': 'This week'},
    'restOrSide': {'ko': '휴식 · 대체운동', 'en': 'Rest · other activity'},
    'restOrSideBody': {
      'ko': '오늘은 근력 대신 쉬거나 다른 활동을 합니다. 근력 순환은 내일부터 이어집니다.',
      'en':
          'Rest or do something else today instead of strength; the rotation resumes tomorrow.',
    },
    'restOnly': {'ko': '휴식 (오늘은 운동 없음)', 'en': 'Rest (no training today)'},
    'aiUpdate': {'ko': '자동 조정', 'en': 'Auto adjust'},
    'aiUpdateSub': {
      'ko': '최근 수행 기록으로 횟수·운동을 다시 맞춥니다 (방식·분할은 그대로)',
      'en':
          'Re-fits reps and exercises to your recent logs (tracks and split unchanged)',
    },
    'aiUpdated': {
      'ko': '최근 기록을 반영해 계획을 갱신했습니다 (목표 횟수 ×{f})',
      'en': 'Plan refreshed from your recent logs (target reps ×{f})',
    },
    'logPastDay': {'ko': '{date} 기록', 'en': 'Log {date}'},
    'advTitle': {'ko': '자동 조정', 'en': 'Auto adjustment'},
    'advIntro': {
      'ko': '최근 4주 기록을 보고 아래 규칙이 적용됐습니다. 전구 표시는 제안이라 직접 바꿔야 합니다.',
      'en':
          'From the last four weeks of logs these rules fired. Bulb items are suggestions for you to act on.',
    },
    'advApply': {'ko': '이대로 적용', 'en': 'Apply'},
    'advNoChange': {
      'ko': '바꿀 이유가 없습니다. 지금 계획을 그대로 이어갑니다.',
      'en': 'Nothing to change — keep going as planned.',
    },
    'advGap': {
      'ko': '{d}일 쉬었습니다 → 복귀 모드: 운동은 그대로, 세트 1개씩 줄여 시작',
      'en':
          '{d} days off → returning mode: same exercises, one set fewer to start',
    },
    'advBackOnTrack': {
      'ko': '3주째 꾸준히 했습니다 → 복귀 모드 해제, 원래 세트 수로',
      'en': 'Three steady weeks → returning mode off, full sets again',
    },
    'advPain': {
      'ko': '이번 주 메모에 통증이 있습니다 → 횟수 10% 줄이고 여유 횟수 1회 더 남기기',
      'en':
          'Pain in this week\'s notes → reps down 10%, one more rep in reserve',
    },
    'advDeload': {
      'ko': '3주 연속 잘 했습니다 → 디로드 주: 세트 1개 줄이고 횟수 15% 낮춤 (회복 뒤 더 올라갑니다)',
      'en':
          'Three hard weeks → deload week: one set fewer, reps down 15% (you come back stronger)',
    },
    'advProgress': {
      'ko': '목표를 계속 넘겼습니다 → 목표 횟수 ×{f}',
      'en': 'Beating the targets → target reps ×{f}',
    },
    'advAddLoad': {
      'ko': '2회 연속 2회 이상 초과: {list} → 무게를 올릴 때입니다',
      'en': 'Cleared by 2+ reps twice: {list} → time to add load',
    },
    'advStruggle': {
      'ko': '최근 2주 동안 계획의 {a}%를 했어요 → 세트 1개 줄여 다시 습관부터',
      'en':
          '{a}% of the plan done in two weeks → one set fewer, rebuild the habit',
    },
    'advTimePressure': {
      'ko': '4번 연속 뒤쪽 세트를 못 채웠습니다(횟수는 정상) → 운동 1개 줄임',
      'en': 'Four workouts cut short (reps fine) → one exercise fewer',
    },
    'advCardioLow': {
      'ko': '최근 7일 유산소 {m}분 / 목표 {t}분 → 운동일마다 유산소 10분 추가',
      'en': 'Cardio {m} of {t} min this week → +10 min on training days',
    },
    'advCardioCovered': {
      'ko': '다른 활동으로 유산소 {m}분을 이미 채웠습니다 → 운동일 유산소 제외',
      'en':
          'Other activities already cover {m} min of cardio → none on training days',
    },
    'advNeglected': {
      'ko': '{part}을(를) {d}일째 안 했습니다 → 다음 운동을 {part} 날로',
      'en': '{part} untrained for {d} days → next workout is a {part} day',
    },
    'advSwapped': {
      'ko': '2번 이상 건너뛴 운동: {list} → 다른 운동으로 교체',
      'en': 'Skipped twice or more: {list} → swapped out',
    },
    'advPlateau': {
      'ko': '4번 연속 딱 목표만큼만: {list} → 목표 횟수 +1',
      'en': 'Exactly on target four times: {list} → target reps +1',
    },
    'advSplitDown': {
      'ko': '실제로는 주 {n}회 훈련 → 3분할로 바꿔 부위별 주 2회를 지킵니다',
      'en':
          'Really training {n}×/week → 3-day split so each part still gets twice a week',
    },
    'advSplitUp': {
      'ko': '주 {n}회나 하고 있습니다 → 4·5분할로 늘려도 됩니다(설정에서)',
      'en': 'Training {n}×/week → a 4- or 5-day split would fit (in setup)',
    },
    'pickSessionForDay': {
      'ko': '그날 무엇을 했나요?',
      'en': 'What did you do that day?',
    },
    'freqSecondaryNote': {
      'ko':
          '4·5분할은 운동하는 날마다 보조 부위 운동을 1개씩 넣어 모든 부위가 주 2회 이상 자극되게 짭니다 (ACSM 2026).',
      'en':
          '4- and 5-day splits add one secondary-part exercise per workout so every muscle group is hit 2+ times a week (ACSM 2026).',
    },
    'weekGlance': {'ko': '이번 주 한눈에', 'en': 'This week at a glance'},
    'weekGlanceSub': {
      'ko': '지난 3일 · 오늘 · 앞으로 3일',
      'en': 'Last 3 days · today · next 3',
    },
    'todayShort': {'ko': '오늘', 'en': 'Today'},
    'restShort': {'ko': '휴식', 'en': 'Rest'},
    'skippedShort': {'ko': '건너뜀', 'en': 'Skipped'},
    'noneShort': {'ko': '기록 없음', 'en': 'No log'},
    'swapStrengthHeader': {'ko': '근력 운동', 'en': 'Strength workouts'},
    'swapSideHeader': {'ko': '유산소 · 다른 활동으로', 'en': 'Cardio · something else'},
    'logSessionsHeader': {'ko': '분할 운동', 'en': 'Split workouts'},
    'dayCustom': {'ko': '직접 고른 운동', 'en': 'My own set'},
    'pickCustomSet': {'ko': '직접 고르기', 'en': 'Pick my own'},
    'pickCustomSub': {
      'ko': '그날 실제로 한 운동을 목록에서 고릅니다',
      'en': 'Choose the exercises you actually did',
    },
    'pickerTitle': {'ko': '운동 고르기', 'en': 'Pick exercises'},
    'pickerSearch': {'ko': '운동 이름 검색', 'en': 'Search exercises'},
    'pickerDone': {'ko': '{n}개 선택 완료', 'en': 'Done ({n} picked)'},
    'swapSideBody': {
      'ko': '오늘은 근력 대신 이 활동을 합니다. 내일부터 근력 순환이 이어집니다.',
      'en':
          'Today becomes this activity instead of strength; the rotation resumes tomorrow.',
    },
    'sideTodaySet': {
      'ko': '오늘은 {name} — 아래에서 기록하세요',
      'en': 'Today: {name} — log it below',
    },
    'sideTodayUndo': {'ko': '근력으로 되돌리기', 'en': 'Back to strength'},
    'next7': {'ko': '앞으로 7일', 'en': 'Next 7 days'},
    'next7Body': {
      'ko': '오늘부터 매일 운동한다고 했을 때의 순서입니다. 쉬는 날이 생기면 그만큼 뒤로 밀립니다.',
      'en':
          'The order if you train every day from today. A day off simply pushes it back.',
    },
    'offDayShort': {'ko': '다른 운동 / 휴식', 'en': 'Something else / rest'},
    'offDayHint': {
      'ko': '걷기·요가·댄스 같은 가벼운 활동',
      'en': 'Walking, yoga, dance — something light',
    },
    'last7': {'ko': '지난 7일', 'en': 'Last 7 days'},
    'sideActivity': {'ko': '사이드 운동', 'en': 'Side activity'},
    // ---------- account ----------
    'accountTitle': {'ko': '계정', 'en': 'Account'},
    'accountSignedOut': {
      'ko': '로그인하지 않음 · 기록은 이 기기에만 저장',
      'en': 'Not signed in · records stay on this device',
    },
    'accountSignedIn': {'ko': '{id} 로 로그인됨', 'en': 'Signed in as {id}'},
    'loginTitle': {'ko': '로그인', 'en': 'Sign in'},
    'loginBody': {
      'ko':
          '로그인은 선택입니다. 로그인하지 않아도 모든 기능을 쓸 수 있고, 기록은 이 기기에 저장됩니다. 로그인하면 프로필과 운동 기록이 서버에도 저장됩니다.',
      'en':
          'Signing in is optional. Every feature works without it, and records are kept on this device. When you sign in, your profile and workout records are also stored on the server.',
    },
    'loginApple': {'ko': 'Apple로 계속하기', 'en': 'Continue with Apple'},
    'loginGoogle': {'ko': 'Google로 계속하기', 'en': 'Continue with Google'},
    'loginOrId': {'ko': '아이디로 로그인', 'en': 'Sign in with an ID'},
    'accountDelete': {'ko': '계정 삭제', 'en': 'Delete account'},
    'accountDeleteSub': {
      'ko': '서버에 저장된 프로필·계획·운동 기록을 모두 지웁니다',
      'en': 'Removes your profile, plan and workout records from the server',
    },
    'accountDeleteBody': {
      'ko':
          '계정과 서버에 저장된 프로필·계획·운동 기록이 모두 삭제되고, 되돌릴 수 없습니다. 이 기기에 있는 기록은 그대로 남습니다.',
      'en':
          'Your account and everything stored for it on the server — profile, plan and workout records — will be deleted. This cannot be undone. Records on this device stay.',
    },
    'accountDeleteDo': {'ko': '삭제', 'en': 'Delete'},
    'accountDeleteFailed': {
      'ko': '삭제하지 못했습니다. 인터넷 연결을 확인하고 다시 시도해 주세요.',
      'en': 'Could not delete. Check your connection and try again.',
    },
    'accountSynced': {
      'ko': '기록이 서버에도 저장됩니다',
      'en': 'Records are also stored on the server',
    },
    'loginId': {'ko': '아이디', 'en': 'ID'},
    'loginPassword': {'ko': '비밀번호', 'en': 'Password'},
    'loginButton': {'ko': '로그인', 'en': 'Sign in'},
    'loginEmpty': {
      'ko': '아이디와 비밀번호를 입력해주세요.',
      'en': 'Enter your ID and password.',
    },
    'loginWrong': {
      'ko': '아이디 또는 비밀번호가 맞지 않습니다.',
      'en': 'Wrong ID or password.',
    },
    'loginFailed': {'ko': '로그인하지 못했습니다', 'en': 'Could not sign in'},
    'logout': {'ko': '로그아웃', 'en': 'Sign out'},
    // ---------- in-app update ----------
    'updateTitle': {'ko': '앱 업데이트', 'en': 'App update'},
    'updateIosSub': {
      'ko': 'iOS는 TestFlight 앱에서 새 빌드를 받습니다',
      'en': 'On iOS new builds arrive through the TestFlight app',
    },
    'updateInstalled': {'ko': '지금 이 앱', 'en': 'Installed now'},
    'updateLatest': {'ko': '최신 빌드', 'en': 'Latest build'},
    'updateCheck': {'ko': '업데이트 확인', 'en': 'Check for updates'},
    'updateChecking': {'ko': '확인 중…', 'en': 'Checking…'},
    'updateUpToDate': {'ko': '최신 버전입니다', 'en': 'You are up to date'},
    'updateAvailable': {'ko': '새 빌드가 있습니다', 'en': 'A new build is available'},
    'updateDownload': {'ko': '내려받기', 'en': 'Download'},
    'updateDownloading': {'ko': '내려받는 중', 'en': 'Downloading'},
    'updateInstall': {'ko': '설치', 'en': 'Install'},
    'updateRetry': {'ko': '다시 시도', 'en': 'Try again'},
    'updateBuild': {'ko': '빌드', 'en': 'Build'},
    'updateCommit': {'ko': '커밋', 'en': 'Commit'},
    'updateBuiltAt': {'ko': '빌드 시각', 'en': 'Built'},
    'updateSize': {'ko': '용량', 'en': 'Size'},
    'updateNotes': {'ko': '변경 내용', 'en': 'Changes'},
    'updateNeedPermission': {
      'ko': '「출처를 알 수 없는 앱 설치」를 허용해 주세요. 방금 연 설정에서 이 앱을 켠 뒤 「설치」를 다시 누르면 됩니다.',
      'en':
          'Allow "install unknown apps" for this app in the settings screen that just opened, then tap Install again.',
    },
    'updateNoNetwork': {
      'ko': '네트워크에 연결하지 못했습니다.',
      'en': 'Could not reach the network.',
    },
    'updateFetchFailed': {
      'ko': '릴리스를 읽지 못했습니다',
      'en': 'Could not read the release',
    },
    'updateMissingFile': {
      'ko': '내려받은 파일을 찾지 못했습니다.',
      'en': 'The downloaded file is missing.',
    },
    'updateBgHint': {
      'ko': '다른 화면으로 가거나 앱을 닫아도 계속 내려받습니다. 알림에서 진행 상황을 볼 수 있어요.',
      'en':
          'Keeps downloading if you leave this screen or the app. Progress shows in the notification shade.',
    },
    'updateDownloadFailed': {
      'ko': '내려받기에 실패했습니다. 다시 시도해 주세요.',
      'en': 'The download failed. Please try again.',
    },
    'updateReadyToInstall': {
      'ko': '새 빌드 다운로드 완료',
      'en': 'New build downloaded',
    },
    'updateInstallNow': {'ko': '설치', 'en': 'Install'},
    'updateCancel': {'ko': '취소', 'en': 'Cancel'},
    'updateHint': {
      'ko':
          'GitHub 릴리스에서 최신 빌드를 받아 설치합니다. 로컬에서 만든 빌드를 쓰고 있다면 항상 새 빌드가 있다고 표시될 수 있습니다.',
      'en':
          'Installs the latest build from the GitHub release. A locally built APK will usually look out of date here.',
    },
    // ---------------- paid tier: trainer marketplace (phase 1) ----------------
    'tabTrainers': {'ko': '트레이너', 'en': 'Trainers'},
    'poseSend': {'ko': '관절 기록 보내기', 'en': 'Send joint recordings'},
    'devMenu': {'ko': '개발자 메뉴', 'en': 'Developer menu'},
    'devMenuSub': {
      'ko': '테스트 빌드, 주머니 세기 시험, 관절 기록 보내기',
      'en': 'Test builds, pocket count test, joint recordings',
    },
    'devMenuOn': {
      'ko': '개발자 메뉴를 켰어요. 앱 정보 아래에 있어요.',
      'en': 'Developer menu on. It is under app info.',
    },
    'devPoseEngine': {
      'ko': '관절 인식 엔진 시험 (MediaPipe · GPU)',
      'en': 'Pose engine trial (MediaPipe · GPU)',
    },
    'devPoseEngineSub': {
      'ko': '켜면 카메라 운동에서 새 엔진으로 인식해요. 화면 왼쪽 아래에 속도가 나와요',
      'en':
          'Camera workouts use the new engine. The rate shows at the bottom left',
    },
    'devMenuOff': {'ko': '개발자 메뉴 숨기기', 'en': 'Hide the developer menu'},
    'devMenuOffSub': {
      'ko': '앱 버전을 7번 누르면 다시 나와요',
      'en': 'Tap the app version 7 times to bring it back',
    },
    'poseSendSub': {
      'ko': '이 폰의 운동 관절 기록을 내 계정 서버로 보냅니다. 영상은 없고 관절 좌표뿐입니다. 횟수 세기 개선에 씁니다.',
      'en':
          'Sends this phone\'s joint recordings to your account. Joints only, no video. Used to improve counting.',
    },
    'poseSending': {'ko': '보내는 중 {d} / {t}', 'en': 'Sending {d} / {t}'},
    'poseSent': {
      'ko': '새로 보낸 것 {n}개 · 폰에 있는 기록 {t}개',
      'en': '{n} newly sent · {t} on this phone',
    },
    'poseSendFailed': {
      'ko': '보내지 못했습니다. 로그인과 인터넷 연결을 확인해 주세요.',
      'en': 'Could not send. Check sign-in and connection.',
    },
    'trFindTitle': {'ko': '트레이너 찾기', 'en': 'Find a trainer'},
    'trBecomeTitle': {'ko': '트레이너로 활동하기', 'en': 'Become a trainer'},
    'trBecomeSub': {
      'ko': '프로필·사진·가격표를 올리면 고객이 찾아옵니다',
      'en': 'Put up a profile, photos and prices so clients can find you',
    },
    // states every trainer screen can land in
    'trSignInNeeded': {'ko': '로그인이 필요합니다', 'en': 'Sign in required'},
    'trSignInSub': {
      'ko': '트레이너 기능은 로그인한 계정에 연결됩니다. 프로필 · 설정에서 로그인해 주세요.',
      'en':
          'Trainer features are tied to a signed-in account. Sign in from Profile & settings.',
    },
    'trFindSub': {
      'ko': '온라인으로 봐 줄 트레이너 둘러보기',
      'en': 'Browse trainers who coach online',
    },
    'trNotReady': {'ko': '불러오지 못했습니다', 'en': 'Could not load'},
    'trNotReadySub': {
      'ko': '트레이너 서버에 연결하지 못했습니다. 인터넷 연결을 확인하고 다시 시도해 주세요.',
      'en':
          'Could not reach the trainer server. Check your connection and try again.',
    },
    'trRetry': {'ko': '다시 시도', 'en': 'Try again'},
    'trEmpty': {'ko': '아직 등록된 트레이너가 없습니다', 'en': 'No trainers yet'},
    'trEmptySub': {
      'ko': '승인된 트레이너가 생기면 여기에 나타납니다.',
      'en': 'Approved trainers will show up here.',
    },
    // tier badges and registration status
    'trTierBasic': {'ko': '기본', 'en': 'Basic'},
    'trTierReputable': {'ko': '좋은 평판', 'en': 'Good reputation'},
    'trTierMaster': {'ko': '마스터', 'en': 'Master'},
    'trStatusPending': {'ko': '검토 중', 'en': 'Under review'},
    'trStatusPendingSub': {
      'ko': '관리자 승인 후 「트레이너 찾기」 목록에 나타납니다.',
      'en': 'You appear in the list once an admin approves you.',
    },
    'trStatusActive': {'ko': '활동 중', 'en': 'Active'},
    'trStatusActiveSub': {
      'ko': '목록에 노출되고 있습니다.',
      'en': 'You are visible in the list.',
    },
    'trStatusHidden': {'ko': '숨김', 'en': 'Hidden'},
    'trStatusHiddenSub': {
      'ko': '목록에서 내려가 있습니다.',
      'en': 'You are currently off the list.',
    },
    // numbers on a card
    'trScore': {'ko': '점수', 'en': 'Score'},
    'trReviews': {'ko': '리뷰', 'en': 'Reviews'},
    'trReviewCount': {'ko': '리뷰 {n}개', 'en': '{n} reviews'},
    'trFrom': {'ko': '최저', 'en': 'from'},
    'trPrice': {'ko': '{n}원', 'en': '₩{n}'},
    'trNoPrice': {'ko': '가격표 준비 중', 'en': 'No plans yet'},
    'trFilterAll': {'ko': '전체', 'en': 'All'},
    // specialty tags — ids live in models/trainer.dart
    'trSpec_bodyweight': {'ko': '맨몸', 'en': 'Bodyweight'},
    'trSpec_machine': {'ko': '기구', 'en': 'Machines'},
    'trSpec_strength': {'ko': '근력', 'en': 'Strength'},
    'trSpec_diet': {'ko': '다이어트', 'en': 'Fat loss'},
    'trSpec_rehab': {'ko': '재활', 'en': 'Rehab'},
    'trSpec_posture': {'ko': '자세교정', 'en': 'Posture'},
    'trSpec_senior': {'ko': '시니어', 'en': 'Senior'},
    'trSpec_cardio': {'ko': '유산소', 'en': 'Cardio'},
    // my trainer profile
    'trProfileTitle': {'ko': '트레이너 프로필', 'en': 'Trainer profile'},
    'trDisplayName': {'ko': '활동명', 'en': 'Display name'},
    'trDisplayNameHint': {'ko': '고객에게 보이는 이름', 'en': 'The name clients see'},
    'trBio': {'ko': '소개', 'en': 'About you'},
    'trBioHint': {
      'ko': '어떤 운동을 누구에게 어떻게 가르치는지 적어 주세요.',
      'en': 'Say what you coach, for whom, and how.',
    },
    'trSpecialties': {'ko': '전문 분야', 'en': 'Specialties'},
    'trCerts': {'ko': '자격증', 'en': 'Certifications'},
    'trCertAdd': {'ko': '자격증 추가', 'en': 'Add certification'},
    'trCertName': {'ko': '자격증 이름', 'en': 'Certification'},
    'trCertIssuer': {'ko': '발급 기관', 'en': 'Issuer'},
    'trCertVerified': {'ko': '확인됨', 'en': 'Verified'},
    'trCertNone': {'ko': '등록된 자격증이 없습니다', 'en': 'No certifications yet'},
    'trPhotos': {'ko': '사진', 'en': 'Photos'},
    'trPhotoAdd': {'ko': '사진 추가', 'en': 'Add photo'},
    'trPhotoNone': {
      'ko': '사진이 없습니다. 첫 장이 목록의 대표 사진이 됩니다.',
      'en': 'No photos yet. The first one becomes your cover.',
    },
    'trPhotoDelete': {'ko': '이 사진을 지울까요?', 'en': 'Delete this photo?'},
    'trPhotoFailed': {
      'ko': '사진을 올리지 못했습니다. 연결을 확인해 주세요.',
      'en': 'Could not upload the photo. Check your connection.',
    },
    'trPlans': {'ko': '가격표', 'en': 'Price list'},
    'trPlansSub': {
      'ko': '가격은 트레이너가 직접 정합니다.',
      'en': 'You set your own prices.',
    },
    'trPlanAdd': {'ko': '플랜 추가', 'en': 'Add plan'},
    'trPlanNone': {'ko': '등록된 플랜이 없습니다', 'en': 'No plans yet'},
    'trPlanTitle': {'ko': '플랜 이름', 'en': 'Plan name'},
    'trPlanTitleHint': {'ko': '예) 4주 코칭', 'en': 'e.g. 4-week coaching'},
    'trPlanDesc': {'ko': '설명', 'en': 'Description'},
    'trPlanPrice': {'ko': '가격 (원)', 'en': 'Price (KRW)'},
    'trPlanWeeks': {'ko': '기간 (주)', 'en': 'Weeks'},
    'trPlanSessions': {
      'ko': '횟수 (비우면 무제한)',
      'en': 'Sessions (blank = unlimited)',
    },
    'trPlanActive': {'ko': '판매 중', 'en': 'On sale'},
    'trPlanDelete': {'ko': '이 플랜을 지울까요?', 'en': 'Delete this plan?'},
    'trWeeks': {'ko': '{n}주', 'en': '{n} weeks'},
    'trSessions': {'ko': '{n}회', 'en': '{n} sessions'},
    'trUnlimited': {'ko': '횟수 무제한', 'en': 'Unlimited'},
    'trSaved': {'ko': '저장했습니다', 'en': 'Saved'},
    'trSaveFailed': {
      'ko': '저장하지 못했습니다. 연결을 확인해 주세요.',
      'en': 'Could not save. Check your connection.',
    },
    'trNameRequired': {
      'ko': '활동명을 입력해 주세요.',
      'en': 'Please enter a display name.',
    },
    'trRegister': {'ko': '트레이너 등록', 'en': 'Register as a trainer'},
    'trRegisterNote': {
      'ko': '등록하면 「검토 중」으로 시작합니다. 관리자 승인 후 목록에 나타납니다.',
      'en': 'You start under review. An admin approval puts you in the list.',
    },
    'trReviewBodyHidden': {
      'ko': '후기 본문은 고객에게만 보입니다. 트레이너 본인에게는 점수 · 등급 · 후기 수만 표시됩니다.',
      'en':
          'Review text is for clients only — you see the score, tier and count.',
    },
    // trainer detail
    'trDetailTitle': {'ko': '트레이너', 'en': 'Trainer'},
    'trAbout': {'ko': '소개', 'en': 'About'},
    'trStart': {'ko': '이 트레이너와 시작하기', 'en': 'Start with this trainer'},
    'trStartPending': {
      'ko': '아직 결제는 없습니다 — 트레이너가 수락하면 연결됩니다',
      'en': 'No payment yet — you are connected once the trainer accepts',
    },
    'trStartMade': {
      'ko': '신청했습니다. 트레이너가 수락하면 연결됩니다.',
      'en': 'Request sent. You are connected once the trainer accepts.',
    },
    'trRequested': {'ko': '신청함 · 수락 대기 중', 'en': 'Requested · waiting'},
    'trRequestedSub': {
      'ko': '트레이너가 수락하면 연결되고, 후기를 쓸 수 있습니다',
      'en': 'Once accepted you are connected and can write a review',
    },
    'trConnected': {
      'ko': '이 트레이너와 연결되어 있습니다',
      'en': 'You are connected with this trainer',
    },
    // reviews
    'trReviewsTitle': {'ko': '후기', 'en': 'Reviews'},
    'trReviewNone': {'ko': '아직 후기가 없습니다.', 'en': 'No reviews yet.'},
    'trReviewNeedContract': {
      'ko': '후기는 이 트레이너와 연결된(신청이 수락된) 고객만 쓸 수 있습니다.',
      'en': 'Only clients this trainer has accepted can write a review.',
    },
    'trReviewWrite': {'ko': '후기 쓰기', 'en': 'Write a review'},
    'trReviewEdit': {'ko': '내 후기 고치기', 'en': 'Edit my review'},
    'trReviewDelete': {'ko': '후기 지우기', 'en': 'Delete review'},
    'trReviewHint': {
      'ko': '어떤 점이 좋았고 아쉬웠는지 적어 주세요 (선택)',
      'en': 'What went well, what did not (optional)',
    },
    'trReviewPrivacy': {
      'ko': '후기는 다른 고객에게 아이디 앞 두 글자만 보이고, 트레이너에게는 본문이 보이지 않습니다.',
      'en':
          'Other clients see only the first two letters of your ID; the trainer never sees the text.',
    },
    'trThumbUp2': {'ko': '강력 추천', 'en': 'Highly recommend'},
    'trThumbUp1': {'ko': '만족', 'en': 'Satisfied'},
    'trThumbDown1': {'ko': '불만', 'en': 'Unsatisfied'},
    'trThumbDown2': {'ko': '매우 불만', 'en': 'Very unsatisfied'},
    // trainer side: requests from customers
    'trCustomers': {'ko': '고객 · 연결 요청', 'en': 'Clients · requests'},
    'trCustomersNone': {'ko': '아직 들어온 신청이 없습니다.', 'en': 'No requests yet.'},
    'trAccept': {'ko': '수락', 'en': 'Accept'},
    'trDecline': {'ko': '거절', 'en': 'Decline'},
    'trEndContract': {'ko': '종료', 'en': 'End'},
    'trCsRequested': {'ko': '신청 들어옴', 'en': 'Requested'},
    'trCsActive': {'ko': '연결 중', 'en': 'Active'},
    'trCsEnded': {'ko': '종료', 'en': 'Ended'},
    'trCsDeclined': {'ko': '거절함', 'en': 'Declined'},
    'trCsCancelled': {'ko': '취소됨', 'en': 'Cancelled'},
    'trStartFailed': {
      'ko': '신청하지 못했습니다. 잠시 후 다시 시도해 주세요.',
      'en': 'Could not send the request. Please try again later.',
    },
    'trPickPlan': {'ko': '플랜을 선택해 주세요.', 'en': 'Pick a plan first.'},
  };
}

/// A length of time for people: "45초", past a minute "2분 47초" (review 5.3:
/// "평균 휴식 167초" becomes "평균 휴식 2분 47초").
String durationText(num seconds) {
  final total = seconds.round();
  if (total < 60) return '$total${S.t('seconds')}';
  final m = total ~/ 60;
  final sec = total % 60;
  final sp = S.isKo ? '' : ' ';
  return sec == 0
      ? '$m$sp${S.t('minutes')}'
      : '$m$sp${S.t('minutes')} $sec$sp${S.t('seconds')}';
}
