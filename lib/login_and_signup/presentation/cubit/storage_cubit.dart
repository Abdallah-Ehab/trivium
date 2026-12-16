import 'package:scratch_clone/core/app_config.dart';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:scratch_clone/core/world.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'storage_state.dart';

class StorageCubit extends Cubit<StorageState> {
  /// [documentsDirectory] is where projects are stored; tests pass a
  /// temporary folder.
  StorageCubit({Future<Directory> Function()? documentsDirectory})
      : _documentsDirectory =
            documentsDirectory ?? getApplicationDocumentsDirectory,
        super(StorageInitial());

  final Future<Directory> Function() _documentsDirectory;

  SupabaseClient get supabase => Supabase.instance.client;

  /// The open project as it was when last opened or saved, as JSON text.
  /// Null while no project is open.
  String? _lastSavedJson;

  /// The open project (scene + UI elements), as a save would write it.
  static Map<String, dynamic> _projectJson(World world) =>
      world.entities.toJson()..addAll(world.ui.toJson());

  /// Records the open project ([world]) as saved: call it right after
  /// opening one.
  void markSaved(World world) =>
      _lastSavedJson = jsonEncode(_projectJson(world));

  /// Whether the open project ([world]) changed since it was opened or last
  /// saved.
  bool hasUnsavedChanges(World world) =>
      _lastSavedJson != null &&
      jsonEncode(_projectJson(world)) != _lastSavedJson;

  /// Saves the open project ([world]). Returns whether it worked; the result
  /// is also emitted as [StorageSuccess] or [StorageError].
  Future<bool> uploadCurrentJson(World world) async {
    emit(StorageLoading());
    try {
      final filename = await readCurrentProject();
      if (filename == null) throw StateError('No project is open');
      final uid = AppConfig.userId;
      if (uid == null) throw StateError('Not signed in');

      // Taken now: edits made while the file is being written still count
      // as unsaved.
      final project = _projectJson(world);
      final projectText = jsonEncode(project);

      final userDir = Directory('${(await _documentsDirectory()).path}/$uid');
      final localFile = File('${userDir.path}/$filename.json');
      // Keep the date the project was created, not the date of this save.
      final createdAt = await _readCreatedAt(localFile) ??
          DateTime.now().toIso8601String();
      final fileText = jsonEncode({'createdAt': createdAt, ...project});

      if (AppConfig.isOffline) {
        if (!await userDir.exists()) await userDir.create(recursive: true);
        await localFile.writeAsString(fileText);
      } else {
        await supabase.storage.from('userstorage').uploadBinary(
              '$uid/$filename.json',
              utf8.encode(fileText),
              fileOptions: const FileOptions(
                  contentType: 'application/json', upsert: true),
            );
      }

      _lastSavedJson = projectText;
      emit(StorageSuccess('Project saved'));
      return true;
    } catch (e, st) {
      log('Save failed: $e\n$st');
      emit(StorageError('Could not save the project: $e'));
      return false;
    }
  }

  /// The "createdAt" of an existing project file, if it has one.
  Future<String?> _readCreatedAt(File file) async {
    try {
      if (!await file.exists()) return null;
      final json = jsonDecode(await file.readAsString());
      return json is Map<String, dynamic> ? json['createdAt'] as String? : null;
    } catch (_) {
      return null; // unreadable file: treat it as having no date
    }
  }

  Future<String?> readCurrentProject() async {
    try {
      final dir = await _documentsDirectory();
      final file = File('${dir.path}/current.json');
      log(file.toString());
      log(file.exists().toString());
      if (!await file.exists()) return null;

      final jsonStr = await file.readAsString();
      final Map<String, dynamic> data = jsonDecode(jsonStr);
      return data['project'] as String?;
    } catch (e) {

      log('Error reading current project: $e');
      return null;
    }
  }

  Future<bool> downloadJson(String filename) async {
    final uid = AppConfig.userId;
    final dir = await _documentsDirectory();
    final localFile = File('${dir.path}/$uid/$filename.json');
    if (AppConfig.isOffline) {
      // Nothing to download: a project is "ready" once it has been saved,
      // i.e. its file holds a game (entities at the top level) rather than
      // the empty placeholder written when the project was created.
      return _isSavedGame(localFile);
    }
    try {
      if (uid == null) throw Exception('Not authenticated');
      log('Attempting to download $uid/$filename.json from Supabase');
      final bytes = await Supabase.instance.client
          .storage
          .from('userstorage')
          .download('$uid/$filename.json');
      final jsonString = utf8.decode(bytes);
      if (jsonString.isEmpty) {
        log('Downloaded file is empty');
        return false;
      }
      await localFile.writeAsString(jsonString);
      log('✅ File downloaded to ${localFile.path}');
      return true;
    } on StorageException catch (e) {
      log('❌ Storage error (${e.statusCode}): ${e.message}');
      if (await localFile.exists()) {
        await localFile.delete();
        log('🗑️ Deleted stale file ${localFile.path}');
      }
      return false;
    } catch (e, st) {
      log('❌ Unexpected error: $e\n$st');
      return false;
    }
  }


  Future<void> deleteProject(String filename) async {
    try {
      final uid = AppConfig.userId;
      if (uid == null) {
        emit(StorageError('User not authenticated'));
        return;
      }

      final filePath = '$uid/$filename.json';

      // Delete from Supabase
      if (!AppConfig.isOffline) {
        await supabase.storage.from('userstorage').remove([filePath]);
      }

      // Delete locally
      final dir = await _documentsDirectory();
      final localFile = File('${dir.path}/$uid/$filename.json');
      if (await localFile.exists()) {
        await localFile.delete();
      }

      emit(StorageSuccess('Project deleted successfully'));
    } catch (e, st) {
      log('❌ Failed to delete project: $e\n$st');
      emit(StorageError('Failed to delete project'));
    }
  }





  Future<bool> _isSavedGame(File file) async {
    if (!await file.exists()) return false;
    try {
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map<String, dynamic> && decoded.containsKey('entities');
    } catch (_) {
      return false;
    }
  }
}
