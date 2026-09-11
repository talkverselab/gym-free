import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/models/models.dart';

UserProfile profile({int age = 30, DateTime? birthDate}) => UserProfile(
      heightCm: 181,
      weightKg: 75,
      age: age,
      birthDate: birthDate,
      sex: 'm',
      goal: Goal.strength,
      daysPerWeek: 3,
      minutesPerSession: 45,
      equipment: const {},
      maxPushups: 20,
      maxSquats: 30,
    );

void main() {
  test('a typed age is used as given', () {
    expect(profile(age: 41).age, 41);
  });

  test('a birth date gives the completed-years age, not the Korean count', () {
    final now = DateTime.now();
    // birthday already passed this year
    final passed = DateTime(now.year - 41, 1, 1);
    expect(profile(age: 99, birthDate: passed).age, now.month >= 1 ? 41 : 41);

    // birthday still to come: one year less
    final later = DateTime(now.year - 41, 12, 31);
    final expected = (now.month == 12 && now.day == 31) ? 41 : 40;
    expect(profile(age: 99, birthDate: later).age, expected);
  });

  test('ageOn counts the day of the birthday as a full year', () {
    final birth = DateTime(1985, 6, 15);
    expect(UserProfile.ageOn(birth, DateTime(2026, 6, 14)), 40);
    expect(UserProfile.ageOn(birth, DateTime(2026, 6, 15)), 41);
    expect(UserProfile.ageOn(birth, DateTime(2026, 6, 16)), 41);
  });

  test('the birth date survives a save/load round trip', () {
    final birth = DateTime(1985, 6, 15);
    final back = UserProfile.fromJson(profile(birthDate: birth).toJson());
    expect(back.birthDate, birth);
    expect(back.age, UserProfile.ageOn(birth, DateTime.now()));

    final typed = UserProfile.fromJson(profile(age: 41).toJson());
    expect(typed.birthDate, isNull);
    expect(typed.age, 41);
  });
}
