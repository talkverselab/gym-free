import 'package:flutter/material.dart';

/// Lightweight ko/en localization. `S.lang` drives the whole app; toggling it
/// rebuilds via the ValueListenableBuilder wrapping MaterialApp.
class S {
  static final ValueNotifier<String> lang = ValueNotifier('ko');

  static bool get isKo => lang.value == 'ko';

  static String t(String key) {
    final m = _table[key];
    if (m == null) return key;
    return m[lang.value] ?? m['en'] ?? key;
  }

  static const Map<String, Map<String, String>> _table = {
    'appName': {'ko': 'Gym Free', 'en': 'Gym Free'},
    'tabHome': {'ko': '홈', 'en': 'Home'},
    'tabPlan': {'ko': '계획', 'en': 'Plan'},
    'tabGuide': {'ko': '가이드', 'en': 'Guide'},
    'tabHistory': {'ko': '기록', 'en': 'History'},
    // onboarding
    'obWelcomeTitle': {'ko': '몸 하나로 시작하는 운동', 'en': 'Training with just your body'},
    'obWelcomeBody': {
      'ko': '카메라로 자세를 추적해 횟수와 휴식을 자동 기록합니다.\n영상은 저장하지 않고 관절 움직임만 남깁니다.',
      'en': 'Your camera tracks your form and auto-counts reps and rest.\nNo video is stored — only joint motion data.'
    },
    'obStart': {'ko': '시작하기', 'en': 'Get started'},
    'obBodyTitle': {'ko': '기본 신체 정보', 'en': 'Body basics'},
    'obHeight': {'ko': '키 (cm)', 'en': 'Height (cm)'},
    'obWeight': {'ko': '몸무게 (kg)', 'en': 'Weight (kg)'},
    'obAge': {'ko': '나이', 'en': 'Age'},
    'obSex': {'ko': '성별', 'en': 'Sex'},
    'obMale': {'ko': '남성', 'en': 'Male'},
    'obFemale': {'ko': '여성', 'en': 'Female'},
    'obGoalTitle': {'ko': '목표가 무엇인가요?', 'en': 'What is your goal?'},
    'goalStrength': {'ko': '근력 향상', 'en': 'Build strength'},
    'goalWeightLoss': {'ko': '체중 감량', 'en': 'Lose weight'},
    'goalEndurance': {'ko': '체력 증진', 'en': 'Boost endurance'},
    'goalHabit': {'ko': '운동 습관 만들기', 'en': 'Build the habit'},
    'obScheduleTitle': {'ko': '일주일에 얼마나 운동할 수 있나요?', 'en': 'How often can you train?'},
    'obDaysPerWeek': {'ko': '주당 운동 일수', 'en': 'Days per week'},
    'obMinutes': {'ko': '회당 시간 (분)', 'en': 'Minutes per session'},
    'obEquipTitle': {'ko': '가지고 있는 도구를 골라주세요', 'en': 'Which equipment do you own?'},
    'obEquipNone': {'ko': '없어도 괜찮아요 — 맨몸운동만으로 계획을 짭니다.', 'en': 'None is fine — we plan with bodyweight only.'},
    'equipBand': {'ko': '탄력밴드', 'en': 'Resistance band'},
    'equipDumbbell': {'ko': '덤벨', 'en': 'Dumbbells'},
    'equipMat': {'ko': '요가매트', 'en': 'Yoga mat'},
    'equipBar': {'ko': '철봉', 'en': 'Pull-up bar'},
    'obTestTitle': {'ko': '체력 테스트', 'en': 'Fitness test'},
    'obTestBody': {
      'ko': '쉬지 않고 할 수 있는 최대 횟수를 입력하세요.\n잘 모르면 대략적인 값도 좋습니다.',
      'en': 'Enter the max reps you can do without resting.\nA rough estimate is fine.'
    },
    'obMaxPushups': {'ko': '최대 푸시업 횟수', 'en': 'Max push-ups'},
    'obMaxSquats': {'ko': '최대 스쿼트 횟수', 'en': 'Max squats'},
    'obFinish': {'ko': '내 운동계획 만들기', 'en': 'Create my plan'},
    'next': {'ko': '다음', 'en': 'Next'},
    'back': {'ko': '이전', 'en': 'Back'},
    // home
    'todayWorkout': {'ko': '오늘의 운동', 'en': "Today's workout"},
    'restDay': {'ko': '오늘은 휴식일입니다', 'en': 'Today is a rest day'},
    'restDayBody': {'ko': '가벼운 스트레칭으로 몸을 풀어주세요.', 'en': 'Loosen up with light stretching.'},
    'startWorkout': {'ko': '운동 시작', 'en': 'Start workout'},
    'level': {'ko': '레벨', 'en': 'Level'},
    'weeklyGoal': {'ko': '이번 주', 'en': 'This week'},
    'sessions': {'ko': '세션', 'en': 'sessions'},
    'sets': {'ko': '세트', 'en': 'sets'},
    'reps': {'ko': '회', 'en': 'reps'},
    'seconds': {'ko': '초', 'en': 'sec'},
    'minutes': {'ko': '분', 'en': 'min'},
    // plan
    'myPlan': {'ko': '내 운동계획', 'en': 'My plan'},
    'regeneratePlan': {'ko': '계획 다시 만들기', 'en': 'Regenerate plan'},
    'regenerateBody': {
      'ko': '최근 운동 기록을 반영해 계획을 새로 만듭니다.',
      'en': 'Rebuilds the plan using your recent workout records.'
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
    'getInFrame': {'ko': '전신이 화면에 나오도록 서주세요', 'en': 'Step back until your whole body is visible'},
    'resting': {'ko': '휴식 중', 'en': 'Resting'},
    'working': {'ko': '운동 중', 'en': 'Working'},
    'setDone': {'ko': '세트 완료', 'en': 'Set done'},
    'nextExercise': {'ko': '다음 운동', 'en': 'Next exercise'},
    'finishWorkout': {'ko': '운동 종료', 'en': 'Finish workout'},
    'workoutComplete': {'ko': '운동 완료!', 'en': 'Workout complete!'},
    'totalTime': {'ko': '총 시간', 'en': 'Total time'},
    'totalReps': {'ko': '총 횟수', 'en': 'Total reps'},
    'avgRest': {'ko': '평균 휴식', 'en': 'Avg rest'},
    'motionDataSize': {'ko': '움직임 기록 용량', 'en': 'Motion data size'},
    'backToHome': {'ko': '홈으로', 'en': 'Back to home'},
    'cameraDenied': {
      'ko': '카메라 권한이 필요합니다. 설정에서 허용해주세요.',
      'en': 'Camera permission is required. Please allow it in settings.'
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
    'equipment': {'ko': '도구', 'en': 'Equipment'},
    'bodyweight': {'ko': '맨몸', 'en': 'Bodyweight'},
    'difficulty': {'ko': '난이도', 'en': 'Difficulty'},
    'muscles': {'ko': '자극 부위', 'en': 'Muscles'},
    'howTo': {'ko': '동작 방법', 'en': 'How to'},
    'trackable': {'ko': '자동 카운팅 지원', 'en': 'Auto rep-count'},
    'language': {'ko': '언어', 'en': 'Language'},
    // record review / edit
    'reviewTitle': {'ko': '기록 확인 · 수정', 'en': 'Review & edit records'},
    'reviewBody': {
      'ko': '앱이 자동으로 기록한 값입니다. 실제와 다르면 직접 고쳐주세요.',
      'en': 'These were recorded automatically. Fix anything that looks off.'
    },
    'reviewRecords': {'ko': '기록 확인/수정', 'en': 'Review records'},
    'set': {'ko': '세트', 'en': 'Set'},
    'restLabel': {'ko': '휴식', 'en': 'Rest'},
    'save': {'ko': '저장', 'en': 'Save'},
    'saved': {'ko': '저장되었습니다', 'en': 'Saved'},
    'edit': {'ko': '수정', 'en': 'Edit'},
  };
}
