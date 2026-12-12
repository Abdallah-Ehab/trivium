import 'package:flutter_test/flutter_test.dart';
import 'package:scratch_clone/main_screen_and_loading_projects/data/project_name.dart';

void main() {
  const existing = ['platformer', 'Space Game'];

  test('a new, normal name is accepted', () {
    expect(projectNameError('my game', existing), isNull);
    expect(projectNameError('لعبتي', existing), isNull); // Arabic is fine
  });

  test('an existing name is refused, even in other upper/lower case', () {
    // Before: creating "platformer" again wiped the saved project.
    expect(projectNameError('platformer', existing), contains('already exists'));
    expect(projectNameError('space game', existing), contains('already exists'));
  });

  test('an empty name is refused', () {
    expect(projectNameError('', existing), isNotNull);
  });

  test('names that would break the file path are refused', () {
    for (final name in ['a/b', r'a\b', 'what?', 'a:b', '.hidden']) {
      expect(projectNameError(name, existing), isNotNull, reason: name);
    }
  });

  test('"current" is refused because the project list hides it', () {
    expect(projectNameError('current', existing), isNotNull);
    expect(projectNameError('Current', existing), isNotNull);
  });
}
