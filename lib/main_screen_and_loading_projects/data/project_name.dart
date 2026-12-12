/// Characters that can't be in a file name on Windows, macOS, Linux or
/// Android. A project's name becomes its file name.
final _forbiddenCharacters = RegExp(r'[\\/:*?"<>|]');

/// Returns why [name] can't be used for a new project, or null if it can.
///
/// [existingNames] are the projects that already exist. Names are compared
/// ignoring upper/lower case, because on Windows and macOS "Game" and "game"
/// are the same file.
String? projectNameError(String name, Iterable<String> existingNames) {
  if (name.isEmpty) return 'Enter a project name.';
  if (_forbiddenCharacters.hasMatch(name)) {
    return r'A name cannot contain \ / : * ? " < > |';
  }
  if (name.startsWith('.')) return 'A name cannot start with a dot.';
  // The project list hides "current": it's the name of the file that
  // remembers which project is open.
  if (name.toLowerCase() == 'current') return '"current" is a reserved name.';

  final lower = name.toLowerCase();
  if (existingNames.any((existing) => existing.toLowerCase() == lower)) {
    return 'A project called "$name" already exists.';
  }
  return null;
}
