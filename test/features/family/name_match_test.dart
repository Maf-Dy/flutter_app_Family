import 'package:family_game/features/family/domain/name_match.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const bowl = ['Mohamed Salah', 'أم كلثوم', 'Omar Sharif', 'عمرو دياب', 'Amina', 'Adele'];

  String? match(String typed, [List<String> names = bowl]) {
    final i = closestName(typed, names);
    return i == null ? null : names[i];
  }

  test('a misspelling still finds the name', () {
    expect(match('mohammed salah'), 'Mohamed Salah');
    expect(match('Omar Sherif'), 'Omar Sharif');
    expect(match('adel'), 'Adele');
    expect(match('Mona', ['Mina', 'Adele']), isNull);
    expect(match('عمر دياب'), 'عمرو دياب');
  });

  test('the other alphabet finds the name', () {
    expect(match('محمد صلاح'), 'Mohamed Salah');
    expect(match('Umm Kulthum'), 'أم كلثوم');
    expect(match('Amr Diab'), 'عمرو دياب');
    expect(match('عمر الشريف', ['Omar El Sherif', 'Adele']), 'Omar El Sherif');
    expect(match('أديل'), 'Adele');
  });

  test('part of the name is enough when only one name has it', () {
    expect(match('Salah'), 'Mohamed Salah');
    expect(match('صلاح'), 'Mohamed Salah');
    expect(match('Salah', ['Mohamed Salah', 'Salah Zulfikar']), isNull);
    expect(match('Mo'), isNull);
  });

  test('a different name is not bent into one from the bowl', () {
    expect(match('Mona'), isNull);
    expect(match('Messi'), isNull);
    expect(match('Fairuz'), isNull);
    expect(match(''), isNull);
    expect(match('😀'), isNull);
  });

  test('an exact name wins over a close one, and two equally close names match neither', () {
    expect(match('Samira', ['Samir', 'Samira']), 'Samira');
    expect(match('Samirx', ['Samira', 'Samiry']), isNull);
  });

  test('the same name written twice still counts as one', () {
    expect(match('salah', ['Mohamed Salah', 'mohamed salah']), 'Mohamed Salah');
  });
}
