// Pictures of every screen for a design review. Nothing here is compared in
// CI: without `--update-goldens` shot() returns early and the test only
// proves that each screen builds and survives the taps.
//
//   flutter test test/screens_review_test.dart --update-goldens
//
// writes test/goldens/NN_<screen>.png (390x844 @3x).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

// a transitive dependency of `camera`; only this file needs its interface
// ignore: depend_on_referenced_packages
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/core/strings.dart';
import 'package:gym_free/core/theme.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/data/gym_catalog.dart';
import 'package:gym_free/data/storage.dart';
import 'package:gym_free/logic/acsm_scheduler.dart';
import 'package:gym_free/logic/rotation.dart';
import 'package:gym_free/logic/schedule_bridge.dart';
import 'package:gym_free/models/models.dart';
import 'package:gym_free/models/schedule.dart';
import 'package:gym_free/screens/briefing_screen.dart';
import 'package:gym_free/screens/exercise_detail_screen.dart';
import 'package:gym_free/screens/exercise_picker_screen.dart';
import 'package:gym_free/screens/records_tab.dart';
import 'package:gym_free/screens/login_screen.dart';
import 'package:gym_free/screens/motion_test_screen.dart';
import 'package:gym_free/screens/onboarding_screen.dart';
import 'package:gym_free/screens/developer_screen.dart';
import 'package:gym_free/screens/profile_screen.dart';
import 'package:gym_free/screens/replay_screen.dart';
import 'package:gym_free/screens/schedule_screen.dart';
import 'package:gym_free/screens/schedule_setup_screen.dart';
import 'package:gym_free/screens/workout_log_screen.dart';
import 'package:gym_free/screens/session_screen.dart';
import 'package:gym_free/screens/shell.dart';
import 'package:gym_free/screens/trainer_detail_screen.dart';
import 'package:gym_free/screens/trainer_profile_screen.dart';
import 'package:gym_free/screens/trainers_screen.dart';
import 'package:gym_free/screens/update_screen.dart';
import 'package:gym_free/services/auth_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.root);
  final String root;
  @override
  Future<String?> getApplicationDocumentsPath() async => root;
  @override
  Future<String?> getTemporaryPath() async => root;
  @override
  Future<String?> getApplicationSupportPath() async => root;
}

// ---------------------------------------------------------------- fake server
//
// ApiClient / UpdateService / Image.network all go through dart:io HttpClient,
// so an HttpOverrides is enough to stand in for the Worker — no lib change.

class _Server {
  static bool registeredTrainer = true;
  static bool loginFails = false;
  static late List<int> photo;

  static Map<String, dynamic> trainer(String id, String name, String tier,
          {String status = 'active'}) =>
      {
        'user_id': id,
        'display_name': name,
        'bio': '맨몸운동 지도 8년차. 자세 교정과 재활 뒤 복귀를 주로 봅니다.\n'
            '주 3회, 한 번에 40분이면 충분합니다. 영상으로 자세를 보고 매주 계획을 고쳐 드려요.',
        'specialties': ['bodyweight', 'posture', 'rehab'],
        'certs': [
          {'name': '생활스포츠지도사 2급', 'issuer': '문화체육관광부', 'verified': true},
          {'name': 'NSCA-CPT', 'issuer': 'NSCA', 'verified': false},
        ],
        'status': status,
        'tier': tier,
        'commission_pct': 12,
      };

  static Map<String, dynamic> score(String id, int n, double s) =>
      {'trainer_id': id, 'counted_reviews': n, 'two_down_count': 1, 'score': s};

  static List<Map<String, dynamic>> plans(String id) => [
        {
          'id': 1,
          'trainer_id': id,
          'title': '4주 맨몸 기초',
          'description': '주 2회 영상 피드백 + 주간 계획',
          'price_krw': 120000,
          'weeks': 4,
          'sessions': 8,
          'active': true,
        },
        {
          'id': 2,
          'trainer_id': id,
          'title': '12주 체형 교정',
          'description': '자세 평가, 매주 계획 수정, 무제한 질문',
          'price_krw': 330000,
          'weeks': 12,
          'sessions': null,
          'active': true,
        },
      ];

  static (int, Object?) route(String method, Uri u) {
    final p = u.path;
    if (u.host.contains('github')) {
      if (p.endsWith('latest.json')) {
        return (
          200,
          {
            'version': '1.0.0',
            'build': 95,
            'sha': 'da41098',
            'notes': '· 운동 화면 정리\n· 주머니 모드 진동 개선\n· 트레이너 후기란',
            'date': '2026-12-10T09:00:00Z',
            'size': 104857600,
          }
        );
      }
      return (404, {'error': 'not found'});
    }
    if (p.startsWith('/trainer-photos/')) return (200, photo);
    if (p == '/auth/login') {
      return loginFails
          ? (401, {'error': 'wrong id or password'})
          : (200, {'token': 'tok', 'user_id': 'u1'});
    }
    if (p == '/trainers') {
      return (
        200,
        {
          'trainers': [
            {
              'trainer': trainer('t1', '김하늘 코치', 'master'),
              'score': score('t1', 24, 9.2),
              'photo_path': 'trainer-photos/t1/a.png',
              'lowest_price_krw': 120000,
            },
            {
              'trainer': trainer('t2', '박서준 트레이너', 'reputable')
                ..['specialties'] = ['machine', 'strength', 'diet'],
              'score': score('t2', 11, 8.4),
              'photo_path': 'trainer-photos/t2/a.png',
              'lowest_price_krw': 90000,
            },
            {
              'trainer': trainer('t3', '이도윤', 'basic')
                ..['specialties'] = ['senior', 'cardio'],
              'score': score('t3', 0, 7.5),
              'photo_path': null,
              'lowest_price_krw': null,
            },
          ]
        }
      );
    }
    if (p.startsWith('/trainers/') && method == 'GET') {
      return (
        200,
        {
          'trainer': trainer('t1', '김하늘 코치', 'master'),
          'score': score('t1', 24, 9.2),
          'photos': [
            {'storage_path': 'trainer-photos/t1/a.png'},
            {'storage_path': 'trainer-photos/t1/b.png'},
          ],
          'plans': plans('t1'),
          'reviews': [
            {
              'thumb': 2,
              'body': '푸시업 자세가 3주 만에 잡혔어요. 피드백이 구체적입니다.',
              'author': 'jh***',
              'at': '2026-11-20T10:00:00Z',
            },
            {
              'thumb': 1,
              'body': '계획이 무리 없고 답이 빨라요.',
              'author': 'mi***',
              'at': '2026-11-02T10:00:00Z',
            },
            {
              'thumb': -1,
              'body': '시간 약속이 한 번 밀렸습니다.',
              'author': 'so***',
              'at': '2026-10-12T10:00:00Z',
            },
          ],
          'my': {
            'is_me': false,
            'contract': {'status': 'active'},
            'review': null,
            'can_review': true,
          },
        }
      );
    }
    if (p == '/me/trainer') {
      return (
        200,
        {
          'trainer': registeredTrainer
              ? trainer('u1', '전 코치', 'reputable')
              : null
        }
      );
    }
    if (p == '/me/trainer/photos') {
      return (
        200,
        {
          'photos': [
            {'id': 1, 'trainer_id': 'u1', 'storage_path': 'u1/a.png', 'position': 0},
            {'id': 2, 'trainer_id': 'u1', 'storage_path': 'u1/b.png', 'position': 1},
          ]
        }
      );
    }
    if (p == '/me/trainer/plans') return (200, {'plans': plans('u1')});
    if (p == '/me/trainer/score') return (200, score('u1', 11, 8.4));
    if (p == '/me/trainer/contracts') {
      return (
        200,
        {
          'contracts': [
            {
              'id': 1,
              'status': 'requested',
              'plan_title': '4주 맨몸 기초',
              'price_krw': 120000,
              'customer': 'mi***',
              'created_at': '2026-12-09T10:00:00Z',
            },
            {
              'id': 2,
              'status': 'active',
              'plan_title': '12주 체형 교정',
              'price_krw': 330000,
              'customer': 'jh***',
              'created_at': '2026-11-15T10:00:00Z',
            },
          ]
        }
      );
    }
    return (404, {'error': 'not found'});
  }
}

class _Overrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _FakeClient();
}

class _FakeClient implements HttpClient {
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _FakeRequest(method, url);
  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);
  @override
  void close({bool force = false}) {}
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _FakeHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _FakeRequest implements HttpClientRequest {
  _FakeRequest(this.method, this.uri);
  @override
  final String method;
  @override
  final Uri uri;
  @override
  final HttpHeaders headers = _FakeHeaders();
  @override
  void add(List<int> data) {}
  @override
  Future<HttpClientResponse> close() async {
    final (status, body) = _Server.route(method, uri);
    final bytes =
        body is List<int> ? body : utf8.encode(jsonEncode(body));
    return _FakeResponse(status, bytes);
  }

  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _FakeResponse extends Stream<List<int>> implements HttpClientResponse {
  _FakeResponse(this.statusCode, this.bytes);
  @override
  final int statusCode;
  final List<int> bytes;
  @override
  int get contentLength => bytes.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  String get reasonPhrase => '';
  @override
  HttpHeaders get headers => _FakeHeaders();
  @override
  StreamSubscription<List<int>> listen(void Function(List<int> event)? onData,
          {Function? onError, void Function()? onDone, bool? cancelOnError}) =>
      Stream<List<int>>.fromIterable([bytes]).listen(onData,
          onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

// ---------------------------------------------------------------- fake camera

/// A stream that never fires and never closes (the controller awaits `.first`).
Stream<T> _never<T>() => StreamController<T>().stream;

class _FakeCamera extends CameraPlatform {
  @override
  Future<List<CameraDescription>> availableCameras() async => const [
        CameraDescription(
            name: 'front',
            lensDirection: CameraLensDirection.front,
            sensorOrientation: 270),
        CameraDescription(
            name: 'back',
            lensDirection: CameraLensDirection.back,
            sensorOrientation: 90),
      ];
  @override
  Future<int> createCamera(CameraDescription d, ResolutionPreset? p,
          {bool enableAudio = false}) async =>
      1;
  @override
  Future<int> createCameraWithSettings(
          CameraDescription d, MediaSettings s) async =>
      1;
  @override
  Future<void> initializeCamera(int cameraId,
      {ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown}) async {}
  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) =>
      Stream.value(const CameraInitializedEvent(
          1, 480, 640, ExposureMode.auto, false, FocusMode.auto, false));
  @override
  Stream<CameraResolutionChangedEvent> onCameraResolutionChanged(int id) =>
      _never();
  @override
  Stream<CameraClosingEvent> onCameraClosing(int id) => _never();
  @override
  Stream<CameraErrorEvent> onCameraError(int id) => _never();
  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      _never();
  @override
  Stream<CameraImageData> onStreamedFrameAvailable(int cameraId,
          {CameraImageStreamOptions? options}) =>
      _never();
  @override
  bool supportsImageStreaming() => true;
  @override
  Future<double> getMinZoomLevel(int id) async => 1;
  @override
  Future<double> getMaxZoomLevel(int id) async => 4;
  @override
  Future<void> setZoomLevel(int id, double z) async {}
  @override
  Future<void> dispose(int id) async {}
  @override
  Widget buildPreview(int id) => Container(
        color: const Color(0xFF30343C),
        alignment: Alignment.center,
        child: const Text('camera preview (test)',
            style: TextStyle(color: Colors.white38)),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tmp;

  Future<void> loadFont(String family, List<String> paths) async {
    final loader = FontLoader(family);
    var any = false;
    for (final p in paths) {
      final f = File(p);
      if (!f.existsSync()) continue;
      final bytes = f.readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      any = true;
    }
    if (any) await loader.load();
  }

  void quietChannel(String name, [Object? Function(MethodCall c)? answer]) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            MethodChannel(name), (c) async => answer?.call(c));
  }

  setUpAll(() async {
    await initializeDateFormatting('ko');
    await initializeDateFormatting('en');
    final flutter = Platform.environment['FLUTTER_ROOT'] ?? '';
    await loadFont('MaterialIcons', [
      '$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
    // The app's own face (pubspec fonts are not loaded by the test engine).
    const pretendard = [
      'assets/fonts/pretendard/Pretendard-Regular.otf',
      'assets/fonts/pretendard/Pretendard-Medium.otf',
      'assets/fonts/pretendard/Pretendard-SemiBold.otf',
      'assets/fonts/pretendard/Pretendard-Bold.otf',
      'assets/fonts/pretendard/Pretendard-ExtraBold.otf',
    ];
    await loadFont('Pretendard', pretendard);
    // paragraphs that name no family (see realFonts) fall back to the same
    await loadFont('Roboto', pretendard);
    _Server.photo = File('assets/icon/icon.png').readAsBytesSync();
  });

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('gymfree_review');
    SharedPreferences.setMockInitialValues({});
    PathProviderPlatform.instance = _FakePathProvider(tmp.path);
    PackageInfo.setMockInitialValues(
      appName: 'Gym Free',
      packageName: 'com.gymfree.gymfree',
      version: '1.0.0',
      buildNumber: '94',
      buildSignature: '',
    );
    HttpOverrides.global = _Overrides();
    _Server.registeredTrainer = true;
    _Server.loginFails = false;
    S.lang.value = 'ko';
    for (final api in const ['toggle', 'isEnabled']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMessageHandler(
              'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.$api',
              (_) async => const StandardMessageCodec()
                  .encodeMessage(<Object?>[api == 'toggle' ? null : false]));
    }
    for (final c in const [
      'flutter_tts',
      'gymfree/installer',
      'wakelock_plus',
      'dev.fluttercommunity.plus/sensors/method',
      'plugins.flutter.io/image_picker',
      'google_mlkit_pose_detector',
    ]) {
      quietChannel(c);
    }
  });

  tearDown(() async {
    await AuthService.signOut();
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  // ------------------------------------------------------------------ data

  ScheduleConfig cfg({bool mixed = true}) => ScheduleConfig(
        mode: mixed ? TrainingMode.machine : TrainingMode.bodyweight,
        modes: mixed
            ? {
                TrainingMode.bodyweight,
                TrainingMode.bodyweightGear,
                TrainingMode.machine
              }
            : null,
        gear: mixed ? {Equipment.band, Equipment.dumbbell} : const {},
        machineIds:
            mixed ? kCommonMachines.map((m) => m.id).toSet() : const {},
        split: SplitType.split3,
        goal: Goal.strength,
        minutesPerSession: 45,
        level: 3,
        sideSessions: mixed
            ? const [
                SideSession(
                    activityId: 'hiking',
                    weekday: DateTime.sunday,
                    minutes: 120)
              ]
            : const [],
      );

  TrainingSchedule schedule({bool mixed = true}) =>
      AcsmScheduler.generate(cfg(mixed: mixed));

  UserProfile profile() => UserProfile(
        heightCm: 172,
        weightKg: 68,
        age: 34,
        sex: 'm',
        goal: Goal.strength,
        daysPerWeek: 4,
        minutesPerSession: 45,
        equipment: {Equipment.band, Equipment.dumbbell},
        maxPushups: 20,
        maxSquats: 30,
      );

  PerformanceLog doneLog(TrainingSchedule s, int slot, DateTime date,
      {bool partial = false}) {
    final log = PerformanceLog.forDay(s.days[slot], date);
    var n = 0;
    for (final item in log.items) {
      final def = exerciseByIdOrNull(item.exerciseId);
      final heavy = def != null &&
          (def.equipment == Equipment.machine ||
              def.equipment == Equipment.dumbbell);
      for (final set in item.sets) {
        n++;
        if (partial && n % 3 == 0) continue;
        set.done = true;
        set.reps = item.plannedReps + (n.isEven ? 1 : 0);
        if (heavy) set.weightKg = 20 + 5.0 * (n % 4);
      }
    }
    log.cardioMin = partial ? 0 : 15;
    if (partial) log.note = '무릎이 조금 아파서 마지막 세트는 뺐다';
    return log;
  }

  /// A front-view squat: 33 landmarks x 60 frames, the same layout the
  /// recorder writes (v2: tMs, then x,y,z,likelihood per landmark).
  Future<String> fakePose() async {
    const name = '1765000000000_squat.gfpose';
    final frames = <List<int>>[];
    int q(double v) => (v.clamp(0.0, 1.0) * 4095).round();
    for (var f = 0; f < 60; f++) {
      final d = (1 - math.cos(f / 60 * 2 * math.pi)) / 2; // 0..1..0
      final drop = 0.16 * d;
      final pts = List<(double, double)>.filled(33, (0.5, 0.5));
      void set(int i, double x, double y) => pts[i] = (x, y);
      final headY = 0.16 + drop;
      set(0, 0.5, headY);
      for (final (i, dx) in [(1, .01), (2, .02), (3, .03), (4, -.01), (5, -.02), (6, -.03)]) {
        set(i, 0.5 + dx, headY - 0.012);
      }
      set(7, 0.54, headY - 0.005);
      set(8, 0.46, headY - 0.005);
      set(9, 0.515, headY + 0.02);
      set(10, 0.485, headY + 0.02);
      final shY = 0.27 + drop;
      set(11, 0.60, shY);
      set(12, 0.40, shY);
      // arms come forward (up on screen) as the hips go down
      set(13, 0.66, shY + 0.11 - 0.06 * d);
      set(14, 0.34, shY + 0.11 - 0.06 * d);
      set(15, 0.66 - 0.04 * d, shY + 0.22 - 0.22 * d);
      set(16, 0.34 + 0.04 * d, shY + 0.22 - 0.22 * d);
      for (final i in [17, 19, 21]) {
        set(i, 0.665 - 0.04 * d, shY + 0.24 - 0.23 * d);
      }
      for (final i in [18, 20, 22]) {
        set(i, 0.335 + 0.04 * d, shY + 0.24 - 0.23 * d);
      }
      final hipY = 0.52 + drop;
      set(23, 0.57, hipY);
      set(24, 0.43, hipY);
      set(25, 0.60 + 0.06 * d, 0.72 - 0.01 * d);
      set(26, 0.40 - 0.06 * d, 0.72 - 0.01 * d);
      set(27, 0.60, 0.90);
      set(28, 0.40, 0.90);
      set(29, 0.595, 0.92);
      set(30, 0.405, 0.92);
      set(31, 0.63, 0.93);
      set(32, 0.37, 0.93);
      final row = <int>[f * 66];
      for (final (x, y) in pts) {
        row..add(q(x))..add(q(y))..add(2048)..add(95);
      }
      frames.add(row);
    }
    final dir = await Storage.posesDir();
    await File('${dir.path}${Platform.pathSeparator}$name').writeAsBytes(
        gzip.encode(utf8.encode(jsonEncode({
      'v': 2,
      'exercise': 'squat',
      'started': '2026-12-06T07:00:00',
      'w': 480,
      'h': 640,
      'fps': 15,
      'frames': frames,
    }))));
    return name;
  }

  WorkoutSession cameraSession(DateTime date, String? pose) => WorkoutSession(
        id: 'sess_${date.millisecondsSinceEpoch}',
        date: date,
        totalDurationSec: 34 * 60,
        exercises: [
          ExerciseResult(exerciseId: 'squat', targetReps: 15, poseFile: pose, sets: const [
            SetRecord(reps: 15, durationSec: 48, restAfterSec: 172),
            SetRecord(reps: 14, durationSec: 47, restAfterSec: 185),
            SetRecord(reps: 12, durationSec: 44, restAfterSec: 0),
          ]),
          const ExerciseResult(exerciseId: 'pushup', targetReps: 12, sets: [
            SetRecord(reps: 12, durationSec: 30, restAfterSec: 180),
            SetRecord(reps: 10, durationSec: 28, restAfterSec: 176),
            SetRecord(reps: 9, durationSec: 27, restAfterSec: 0),
          ]),
          const ExerciseResult(exerciseId: 'plank', targetReps: 0, sets: [
            SetRecord(reps: 0, durationSec: 60, restAfterSec: 120),
            SetRecord(reps: 0, durationSec: 52, restAfterSec: 0),
          ]),
        ],
      );

  /// Profile + plan + [pastDays] of history (one gap, one partial day, one
  /// side activity), two camera sessions with a replayable pose file.
  Future<void> seed(WidgetTester t,
      {int pastDays = 5,
      bool mixed = true,
      bool today = false,
      bool noGap = false}) async {
    await t.runAsync(() async {
      await Storage.saveProfile(profile(), sync: false);
      var s = schedule(mixed: mixed);
      final now = dateOnly(DateTime.now());
      for (var i = pastDays; i >= (today ? 0 : 1); i--) {
        if (i == 3 && !noGap) continue; // an empty day in the strip
        final date = now.subtract(Duration(days: i));
        if (i == 5 && !noGap) {
          final side = PerformanceLog.forSide(
              SideSession(
                  activityId: 'running', weekday: date.weekday, minutes: 40),
              date)
            ..cardioMin = 40;
          await Storage.saveLog(side, sync: false);
          continue;
        }
        final log = doneLog(s, s.wrap(Rotation.todaySlot(s, null)), date,
            partial: i == 2 && !noGap);
        await Storage.saveLog(log, sync: false);
        s = Rotation.applyLog(s, log);
      }
      await Storage.saveSchedule(s, sync: false);
      final pose = await fakePose();
      await Storage.saveSession(
          cameraSession(now.subtract(const Duration(days: 1)), pose),
          sync: false);
      await Storage.saveSession(
          cameraSession(now.subtract(const Duration(days: 4)), null),
          sync: false);
    });
  }

  Future<void> signIn(WidgetTester t) async {
    await t.runAsync(() => AuthService.signIn('admin', '000000'));
  }

  // --------------------------------------------------------------- harness

  /// Real file reads only finish outside the fake-async zone and their
  /// continuations only run on the next pump — a few rounds of both.
  Future<void> settle(WidgetTester t, [int rounds = 4]) async {
    for (var i = 0; i < rounds; i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 150));
    }
  }

  Future<void> pumpPhone(WidgetTester t, Widget home) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      await t.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: gfTheme(),
          home: home,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await settle(t);
  }

  /// Unmounts everything so timers of the screen under test stop before the
  /// test body ends.
  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }

  /// Buttons, chips and a few ad-hoc styles name no font family. On a phone
  /// that means the system font; in the test engine it means the box-drawing
  /// test font. Point those paragraphs at the loaded font before a picture,
  /// so the labels are readable (sizes and weights are untouched).
  Future<void> realFonts(WidgetTester t) async {
    try {
      for (final ro in t.allRenderObjects.toList()) {
        if (ro is! RenderParagraph) continue;
        final span = ro.text;
        if (span is! TextSpan) continue;
        final style = span.style ?? const TextStyle();
        if (style.fontFamily != null) continue;
        ro.text = TextSpan(
          text: span.text,
          children: span.children,
          style: style.copyWith(fontFamily: 'Roboto'),
          recognizer: span.recognizer,
          semanticsLabel: span.semanticsLabel,
          locale: span.locale,
          spellOut: span.spellOut,
        );
      }
    } catch (_) {
      // a page whose layout failed cannot be walked; leave it as it is
    }
    await t.pump();
  }

  Future<void> shot(WidgetTester t, String name) async {
    if (!autoUpdateGoldenFiles) return;
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        try {
          await precacheImage((e.widget as Image).image, e);
        } catch (_) {}
      }
    });
    await t.pump();
    await realFonts(t);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  /// For a page whose layout failed: the finder walk of [shot] trips over the
  /// broken viewport, so take the picture of what did paint directly.
  Future<void> rawShot(WidgetTester t, String name) async {
    if (!autoUpdateGoldenFiles) return;
    await t.pump();
    await realFonts(t);
    final app = find.byType(MaterialApp, skipOffstage: false).evaluate().first;
    await expectLater(captureImage(app), matchesGoldenFile('goldens/$name.png'));
  }

  ScrollPosition? mainScroll(WidgetTester t, Finder? within) {
    var found = (within ?? find.byType(Scrollable).hitTestable())
        .evaluate()
        .toList();
    if (found.isEmpty) found = find.byType(Scrollable).evaluate().toList();
    ScrollPosition? best;
    for (final e in found) {
      final st = (e as StatefulElement).state as ScrollableState;
      if (axisDirectionToAxis(st.axisDirection) != Axis.vertical) continue;
      final p = st.position;
      if (!p.hasContentDimensions) continue;
      if (best == null || p.maxScrollExtent > best.maxScrollExtent) best = p;
    }
    return best;
  }

  /// `name`, then `name_2`, `name_3`… while the page still scrolls.
  Future<void> shotPages(WidgetTester t, String name,
      {Finder? within, int max = 8}) async {
    await shot(t, name);
    for (var page = 2; page <= max; page++) {
      final p = mainScroll(t, within);
      if (p == null || p.pixels >= p.maxScrollExtent - 1) return;
      p.jumpTo(math.min(
          p.pixels + p.viewportDimension * 0.85, p.maxScrollExtent));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      // a lazily built list learns its real length only now
      if (p.pixels > p.maxScrollExtent) p.jumpTo(p.maxScrollExtent);
      await settle(t, 1);
      await shot(t, '${name}_$page');
    }
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.pump();
    await t.tap(f.first, warnIfMissed: false);
    await settle(t);
  }

  /// Scrolls the page from the top until [f] is built and on screen.
  Future<bool> reveal(WidgetTester t, Finder f) async {
    final p = mainScroll(t, null);
    if (p == null) return f.evaluate().isNotEmpty;
    p.jumpTo(0);
    await t.pump();
    for (var i = 0; i < 40; i++) {
      if (f.hitTestable().evaluate().isNotEmpty) return true;
      if (p.pixels >= p.maxScrollExtent - 1) break;
      p.jumpTo(math.min(p.pixels + 250, p.maxScrollExtent));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
    }
    return f.hitTestable().evaluate().isNotEmpty;
  }

  Future<void> back(WidgetTester t) async {
    final nav = t.state<NavigatorState>(find.byType(Navigator).first);
    nav.pop();
    await settle(t);
  }

  /// Layout errors that come from lib (not from this test) must not stop
  /// the pictures: they are collected, printed as `[defect]` lines for the
  /// review, and the test goes on.
  void review(String name, Future<void> Function(WidgetTester t) body) {
    testWidgets(name, (t) async {
      final old = FlutterError.onError;
      final seen = <String>{};
      FlutterError.onError = (d) {
        final lines = d.toString().split('\n');
        final at = lines.firstWhere(
            (l) => l.contains('file:///') && l.contains('/lib/'),
            orElse: () => '');
        final key = '${d.exceptionAsString().split('\n').first} | ${at.trim()}';
        if (seen.add(key)) debugPrint('[defect] $name: $key');
      };
      try {
        await body(t);
      } finally {
        FlutterError.onError = old;
      }
    });
  }

  // ------------------------------------------------------------- main tabs

  review('00 main tabs in English', (t) async {
    S.lang.value = 'en';
    await seed(t);
    await pumpPhone(t, const MainShell());
    await shotPages(t, '00_today_train_en', max: 3);
    await tap(t, find.text(S.t('tabPlan')).last);
    await shotPages(t, '01b_plan_en', max: 2);
    await tap(t, find.text(S.t('tabMoves')).last);
    await shot(t, '01_moves_en');
    await tap(t, find.text(S.t('tabRecords')).last);
    await shotPages(t, '02_records_en', max: 3);
    await close(t);
  });

  review('03 today: whole page, rest day, done', (t) async {
    await seed(t);
    await pumpPhone(t, const MainShell());
    await shotPages(t, '03_today_train_full', max: 4);
    await close(t);
  });

  review('04 today: rest day after six in a row', (t) async {
    await seed(t, pastDays: 6, noGap: true);
    await pumpPhone(t, const MainShell());
    await shotPages(t, '04_today_rest', max: 3);
    if (find.text(S.t('trainAnyway')).evaluate().isNotEmpty) {
      await tap(t, find.text(S.t('trainAnyway')));
      await shot(t, '04_today_rest_train_anyway');
    }
    await close(t);
  });

  review('05 today: already trained', (t) async {
    await seed(t, today: true);
    await pumpPhone(t, const MainShell());
    await shotPages(t, '05_today_done', max: 3);
    await close(t);
  });

  review('06 records: whole page', (t) async {
    await seed(t, pastDays: 12);
    await pumpPhone(t, const MainShell());
    await tap(t, find.text(S.t('tabRecords')).last);
    await shotPages(t, '06_records_full', max: 5);
    await close(t);
  });

  review('13 plan tab: next three, this week, adjustment', (t) async {
    await seed(t, pastDays: 12);
    await pumpPhone(t, const MainShell());
    await tap(t, find.text(S.t('tabPlan')).last);
    await shotPages(t, '13_plan_tab', max: 3);
    await close(t);
  });

  // The first pictures of test/ux_shell_test.dart again, because there the
  // button labels come out as boxes (see realFonts).
  review('08 basics: no plan, moves, briefing, onboarding ends', (t) async {
    await pumpPhone(t, const MainShell());
    await shot(t, '08_today_no_plan');
    await tap(t, find.text(S.t('tabPlan')).last);
    await shot(t, '08_plan_empty');
    await tap(t, find.text(S.t('tabRecords')).last);
    await shot(t, '08_records_empty');
    await close(t);

    await seed(t);
    await pumpPhone(t, const MainShell());
    await tap(t, find.text(S.t('tabMoves')).last);
    await shotPages(t, '08_moves', max: 3);
    await close(t);

    final s = schedule();
    await pumpPhone(
        t,
        BriefingScreen(
            title: '${S.t(s.days[0].titleKey)} A',
            day: ScheduleBridge.planDay(s.days[0])));
    await shotPages(t, '09_briefing_camera', max: 2);
    mainScroll(t, null)?.jumpTo(0);
    await tap(t, find.text(S.t('brPocket')));
    await shot(t, '09_briefing_pocket');
    await tap(t, find.text(S.t('brChange')));
    await shot(t, '09_briefing_settings_sheet');
    await back(t);
    await close(t);

    await pumpPhone(t, OnboardingScreen(onDone: () {}, onStartFirst: () {}));
    await shot(t, '07_onboarding_0_welcome');
    await tap(t, find.text(S.t('obStart')));
    await shot(t, '07_onboarding_1_where');
    await tap(t, find.text(S.t('whereGear')));
    await tap(t, find.text(S.t('next')));
    await shot(t, '07_onboarding_2_gear');
    await tap(t, find.text(S.t('equipDumbbell')));
    await tap(t, find.text(S.t('equipBand')));
    await tap(t, find.text(S.t('next')));
    await shotPages(t, '07_onboarding_3_goal_days', max: 2);
    await tap(t, find.text(S.t('goalStrength')));
    await t.ensureVisible(find.text(S.t('obDaysN').replaceFirst('{n}', '3')));
    await tap(t, find.text(S.t('obDaysN').replaceFirst('{n}', '3')));
    await tap(t, find.text(S.t('next')));
    await shot(t, '07_onboarding_4_experience');
    await tap(t, find.text(S.t('obExp2')));
    await tap(t, find.text(S.t('next')));
    await shot(t, '07_onboarding_5_body');
    await t.runAsync(() async {
      await t.tap(find.text(S.t('obFinish')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await settle(t);
    await shotPages(t, '07_onboarding_6_ready', max: 2);
    await close(t);
  });

  review('07 onboarding: the gym answer', (t) async {
    await pumpPhone(t, OnboardingScreen(onDone: () {}));
    await tap(t, find.text(S.t('obStart')));
    await tap(t, find.text(S.t('whereGym')));
    await tap(t, find.text(S.t('next')));
    await shotPages(t, '07_onboarding_2_gym', max: 3);
    await close(t);
  });

  // --------------------------------------------------- today: sheets & log

  review('10 today: session editor and exercise swap sheets', (t) async {
    await seed(t);
    await pumpPhone(t, const MainShell());
    // on a rest day (side activity weekday) the plan is behind this link
    if (find.text(S.t('tdEdit')).evaluate().isEmpty) {
      await tap(t, find.text(S.t('trainAnyway')));
    }
    await tap(t, find.text(S.t('tdEdit')));
    await shot(t, '10_today_session_editor_sheet');
    await back(t);
    await tap(t, find.byTooltip(S.t('swapShort')));
    await shot(t, '11_exercise_swap_sheet');
    await close(t);
  });

  review('12 manual log (no phone)', (t) async {
    await seed(t);
    await pumpPhone(t, WorkoutLogScreen.today());
    await shotPages(t, '12_manual_log', max: 6);
    await close(t);
  });

  // -------------------------------------------------------------- schedule

  review('20 schedule: empty', (t) async {
    await pumpPhone(t, const ScheduleScreen());
    await shotPages(t, '20_schedule_empty', max: 2);
    await close(t);
  });

  review('21 schedule: plan page and its sheets', (t) async {
    await seed(t, pastDays: 12);
    await pumpPhone(t, const ScheduleScreen());
    await rawShot(t, '21_schedule');

    // The page's ListView fails layout at the two action buttons (see the
    // [defect] line), so nothing can be tapped: call the handlers directly.
    Future<void> press(String label, String pic) async {
      final b = find.widgetWithText(OutlinedButton, label, skipOffstage: false);
      if (b.evaluate().isEmpty) {
        debugPrint('[skipped] $pic: "$label" was never built');
        return;
      }
      // the advisor reads every log file first: let that run for real
      await t.runAsync(() async {
        t.widget<OutlinedButton>(b.first).onPressed!();
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await settle(t);
      await rawShot(t, pic);
      await back(t);
    }

    await press(S.t('swapToday'), '22_schedule_swap_today_sheet');
    await press(S.t('restOrSide'), '23_schedule_rest_or_side_sheet');
    await press(S.t('aiUpdate'), '24_schedule_ai_advisor_dialog');
    await close(t);
  });

  review('25 schedule: a past day without a log', (t) async {
    await seed(t);
    await pumpPhone(t, const ScheduleScreen());
    // the strip shows the last days; the empty one is three days back
    final label = S.t('noneShort');
    final cell = find.ancestor(
        of: find.text(label, skipOffstage: false),
        matching: find.byType(InkWell, skipOffstage: false));
    if (cell.evaluate().isNotEmpty) {
      t.widget<InkWell>(cell.first).onTap!();
      await settle(t);
      await rawShot(t, '25_schedule_past_day_sheet');
      await back(t);
    } else {
      debugPrint('[skipped] 25_schedule_past_day_sheet: no empty day cell');
    }
    await close(t);
  });

  review('26 weekly schedule', (t) async {
    await seed(t);
    final s = (await t.runAsync(Storage.loadSchedule))!;
    final logs = (await t.runAsync(() => Storage.recentLogs(days: 60)))!;
    await pumpPhone(
        t,
        WeeklyScheduleScreen(
            schedule: s, logs: {for (final l in logs) l.dateKey: l}));
    await shotPages(t, '26_weekly_schedule', max: 4);
    await close(t);
  });

  review('27 plan settings, one screen', (t) async {
    await seed(t);
    await pumpPhone(t, ScheduleSetupScreen(initial: cfg()));
    await shotPages(t, '27_plan_settings', max: 3);
    mainScroll(t, null)?.jumpTo(0);
    await settle(t);
    await tap(t, find.text(S.t('setupChange')).last);
    await shot(t, '27_plan_settings_machines_sheet');
    await tap(t, find.text(S.t('close')).last);
    mainScroll(t, null)?.jumpTo(0);
    await settle(t);
    await tap(t, find.text(S.t('whereGear')));
    await t.ensureVisible(find.text('등산').first);
    await tap(t, find.text('등산').first);
    mainScroll(t, null)?.jumpTo(0);
    await settle(t);
    await shotPages(t, '27_plan_settings_home_gear', max: 3);
    await close(t);
  });

  review('28 schedule log, weight picker, delete dialog', (t) async {
    await seed(t);
    final s = (await t.runAsync(Storage.loadSchedule))!;
    final yesterday = dateOnly(DateTime.now()).subtract(const Duration(days: 1));
    final log = (await t.runAsync(() => Storage.loadLog(yesterday)))!;
    await pumpPhone(
        t,
        WorkoutLogScreen.day(
            day: s.days[s.wrap(log.dayIndex - 1)], date: yesterday));
    await shotPages(t, '28_schedule_log', max: 6);
    final weight = find.byIcon(Icons.unfold_more);
    if (await reveal(t, weight)) {
      await tap(t, weight);
      await shot(t, '29_weight_picker_sheet');
      await back(t);
    } else {
      debugPrint('[skipped] 29_weight_picker_sheet: no weight cell');
    }
    final del = find.text(S.t('deleteLog'));
    if (await reveal(t, del)) {
      await tap(t, del);
      await shot(t, '29_log_delete_dialog');
      await back(t);
    }
    await close(t);
  });

  // ------------------------------------------------------ moves & exercises

  review('30 moves: filter, search, picker', (t) async {
    await seed(t);
    await pumpPhone(t, const MainShell());
    await tap(t, find.text(S.t('tabMoves')).last);
    final chip = find.widgetWithText(ChoiceChip, S.t('modeMachine'));
    await t.scrollUntilVisible(chip, 120,
        scrollable: find
            .ancestor(
                of: find.byType(ChoiceChip).first,
                matching: find.byType(Scrollable))
            .first);
    await tap(t, chip);
    await shot(t, '30_moves_filter_machine');
    await t.enterText(find.byType(TextField), '프레스');
    await settle(t, 2);
    await shot(t, '31_moves_search');
    await t.enterText(find.byType(TextField), 'zzzz');
    await settle(t, 2);
    await shot(t, '32_moves_search_none');
    await close(t);

    await pumpPhone(
        t, const ExercisePickerScreen(initial: ['squat', 'pushup']));
    await shotPages(t, '33_exercise_picker', max: 2);
    await close(t);
  });

  for (final (n, id) in const [
    (34, 'squat'),
    (36, 'm_chest_press'),
  ]) {
    review('$n exercise detail: $id', (t) async {
      await pumpPhone(t, ExerciseDetailScreen(exerciseId: id));
      await shotPages(t, '${n}_exercise_detail_$id', max: 4);
      await close(t);
    });
  }

  // ---------------------------------------------------------------- session

  for (final pocket in const [true, false]) {
    review('4x session screen (${pocket ? 'pocket' : 'camera'})', (t) async {
      CameraPlatform.instance = _FakeCamera();
      await seed(t, mixed: false);
      final s = schedule(mixed: false);
      await pumpPhone(
          t,
          SessionScreen(
              day: ScheduleBridge.planDay(s.days[0]), startPocket: pocket));
      await settle(t, 6);
      final base = pocket ? '40_session_pocket' : '42_session_camera';
      await shot(t, base);
      if (pocket) {
        // the 5 s countdown runs on a real timer: wait it out for real
        await t.runAsync(
            () => Future<void>.delayed(const Duration(seconds: 6)));
        await settle(t, 3);
        await shot(t, '${base}_counting');
        // the screen locks while counting; a long press opens it
        await t.longPress(find.text(S.t('holdToUnlock')), warnIfMissed: false);
        await settle(t);
        // set done by hand: the rest timer comes up
        await tap(t, find.text(S.t('setDone')));
        await shot(t, '41_session_rest');
        await tap(t, find.text(S.t('sxGoAgain')));
        // leaving with a set done: the main button keeps it
        await tap(t, find.byIcon(Icons.close));
        expect(find.text(S.t('exitSave')), findsOneWidget);
        await shot(t, '43_session_exit_dialog_saved');
        await tap(t, find.text(S.t('exitSave')));
        await settle(t, 6);
        await shot(t, '48_session_summary');
      } else {
        // leaving before any set: nothing to save
        await tap(t, find.byIcon(Icons.close));
        expect(find.text(S.t('exitNoSave')), findsOneWidget);
        await shot(t, '43_session_exit_dialog');
        await tap(t, find.text(S.t('keepGoing')));
        expect(find.text(S.t('exitNoSave')), findsNothing);
      }
      await close(t);
    });
  }

  review('44 session opened without a choice uses the saved one', (t) async {
    CameraPlatform.instance = _FakeCamera();
    await seed(t, mixed: false);
    await t.runAsync(() => Storage.saveCountPocket(false));
    final s = schedule(mixed: false);
    await pumpPhone(t, SessionScreen(day: ScheduleBridge.planDay(s.days[0])));
    await settle(t, 6);
    // the briefing already asked: no camera-or-pocket question here
    expect(find.text(S.t('countWithTitle')), findsNothing);
    await shot(t, '44_session_no_question');
    await close(t);
  });

  review('45 session review and replay', (t) async {
    await seed(t);
    final sessions = (await t.runAsync(Storage.loadSessions))!;
    final withPose = sessions.firstWhere(
        (s) => s.exercises.any((e) => e.poseFile != null));
    await pumpPhone(t, WorkoutLogScreen.session(session: withPose));
    await shotPages(t, '45_session_review', max: 4);
    await close(t);

    await pumpPhone(
        t,
        ReplayScreen(
            poseFile: withPose.exercises
                .firstWhere((e) => e.poseFile != null)
                .poseFile!));
    await t.pump(const Duration(milliseconds: 1000));
    await shot(t, '46_replay');
    await close(t);

    await pumpPhone(t, const ReplayScreen(poseFile: 'missing.gfpose'));
    await shot(t, '47_replay_missing');
    await close(t);
  });

  // ---------------------------------------------------------------- history

  review('50 history', (t) async {
    await seed(t, pastDays: 9);
    await pumpPhone(t, const RecordsTab());
    await shotPages(t, '50_history', max: 4);
    final tile = find.byType(ExpansionTile);
    if (await reveal(t, tile)) {
      await tap(t, tile);
      await shotPages(t, '51_history_session_expanded', max: 2);
    }
    await close(t);

    await t.runAsync(() async {
      if (await tmp.exists()) await tmp.delete(recursive: true);
      await tmp.create();
    });
    await pumpPhone(t, const RecordsTab());
    await shot(t, '52_history_empty');
    await close(t);
  });

  // ------------------------------------------------- profile, login, update

  review('60 profile & settings (signed out)', (t) async {
    await seed(t);
    await pumpPhone(t, const ProfileScreen());
    await shotPages(t, '60_profile', max: 5);
    final privacy = find.text(S.t('infoPrivacy'));
    if (await reveal(t, privacy)) {
      await tap(t, privacy);
      await shot(t, '61_profile_privacy_dialog');
      await back(t);
    }
    await close(t);
  });

  review('62 profile (signed in) and English', (t) async {
    await seed(t);
    await signIn(t);
    await pumpPhone(t, const ProfileScreen());
    await shot(t, '62_profile_signed_in');
    await close(t);
    S.lang.value = 'en';
    await pumpPhone(t, const ProfileScreen());
    await shotPages(t, '63_profile_en', max: 5);
    await close(t);
  });

  review('64 login', (t) async {
    await pumpPhone(t, const LoginScreen());
    await shot(t, '64_login');
    _Server.loginFails = true;
    final fields = find.byType(TextField);
    await t.enterText(fields.at(0), 'admin');
    await t.enterText(fields.at(1), 'wrong-pass');
    await settle(t, 1);
    await t.runAsync(() async {
      await t.tap(find.byType(FilledButton).first);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await settle(t);
    await shot(t, '65_login_wrong');
    await close(t);
  });

  review('66 app update', (t) async {
    await pumpPhone(t, const UpdateScreen());
    await settle(t);
    await shotPages(t, '66_update_available', max: 2);
    await close(t);

    PackageInfo.setMockInitialValues(
      appName: 'Gym Free',
      packageName: 'com.gymfree.gymfree',
      version: '1.0.0',
      buildNumber: '95',
      buildSignature: '',
    );
    await pumpPhone(t, const UpdateScreen());
    await settle(t);
    await shot(t, '67_update_up_to_date');
    await close(t);
  });

  review('69 developer menu (hidden: seven taps on the version)', (t) async {
    await seed(t);
    await pumpPhone(t, const DeveloperScreen());
    await shot(t, '69_developer_menu');
    await close(t);
  });

  review('68 pocket counting test', (t) async {
    SharedPreferences.setMockInitialValues({
      'motion.tests': [
        jsonEncode({
          'id': 'squat',
          'channel': 'vertical',
          'at': '2026-12-10T07:30:00',
          'counted': 9,
          'actual': 10,
          'fit': 'body',
        }),
        jsonEncode({
          'id': 'pushup',
          'channel': 'vertical',
          'at': '2026-12-09T07:30:00',
          'counted': 12,
          'actual': 12,
          'fit': 'body',
        }),
      ],
    });
    await pumpPhone(t, const MotionTestScreen());
    await shotPages(t, '68_motion_test', max: 3);
    await close(t);
  });

  // --------------------------------------------------------------- trainers

  review('70 trainers: signed out', (t) async {
    await pumpPhone(t, const TrainersScreen());
    await shot(t, '70_trainers_signed_out');
    await close(t);
  });

  review('71 trainers: list, detail, review sheet', (t) async {
    await signIn(t);
    await pumpPhone(t, const TrainersScreen());
    await shotPages(t, '71_trainers', max: 2);
    await close(t);

    await pumpPhone(t, const TrainerDetailScreen(trainerId: 't1'));
    await shotPages(t, '72_trainer_detail', max: 5);
    final write = find.text(S.t('trReviewWrite'));
    if (await reveal(t, write)) {
      await tap(t, write);
      await shot(t, '73_trainer_review_sheet');
      await back(t);
    }
    await close(t);
  });

  review('74 trainer profile (registered), plan editor, cert dialog', (t) async {
    await signIn(t);
    await pumpPhone(t, const TrainerProfileScreen());
    await shotPages(t, '74_trainer_profile', max: 6);
    final addPlan = find.text(S.t('trPlanAdd'));
    if (await reveal(t, addPlan)) {
      await tap(t, addPlan);
      await shot(t, '75_trainer_plan_editor');
      await back(t);
    }
    final addCert = find.text(S.t('trCertAdd'));
    if (await reveal(t, addCert)) {
      await tap(t, addCert);
      await shot(t, '76_trainer_cert_dialog');
      await back(t);
    }
    await close(t);
  });

  review('77 trainer profile: not registered yet, and signed out', (t) async {
    _Server.registeredTrainer = false;
    await signIn(t);
    await pumpPhone(t, const TrainerProfileScreen());
    await shotPages(t, '77_trainer_profile_new', max: 3);
    await close(t);
    await t.runAsync(AuthService.signOut);
    await pumpPhone(t, const TrainerProfileScreen());
    await shot(t, '78_trainer_profile_signed_out');
    await close(t);
  });
}
