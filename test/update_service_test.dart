import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/services/update_service.dart';

void main() {
  test('parses latest.json from the release', () {
    final info = UpdateInfo.parse('{"version":"1.0.0","build":26,'
        '"sha":"aa48320","date":"2026-09-10T10:44:08Z",'
        '"notes":"ACSM 스케줄 추가","size":52428800}');
    expect(info.version, '1.0.0');
    expect(info.build, 26);
    expect(info.sha, 'aa48320');
    expect(info.notes, 'ACSM 스케줄 추가');
    expect(info.sizeText, '50.0 MB');
    expect(info.builtAt, isNotNull);
  });

  test('tolerates missing fields', () {
    final info = UpdateInfo.parse('{"version":"1.0.0"}');
    expect(info.build, 0);
    expect(info.builtAt, isNull);
    expect(info.sizeText, '');
    expect(info.notes, '');
  });

  test('only a higher build number counts as an update', () {
    expect(UpdateService.isNewer(current: 1, latest: 26), isTrue);
    expect(UpdateService.isNewer(current: 26, latest: 26), isFalse);
    expect(UpdateService.isNewer(current: 27, latest: 26), isFalse);
  });
}
