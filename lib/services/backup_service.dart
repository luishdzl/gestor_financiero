import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';

class BackupService {
  static final BackupService instance = BackupService._();
  BackupService._();

  Future<String> get _dbPath async {
    final db = await DatabaseHelper.instance.database;
    return db.path;
  }

  Future<Directory> get _backupDir async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDir.path}/backups');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Daily backup: runs on app start if no backup was made today
  Future<void> tryDailyBackup() async {
    try {
      final backupDir = await _backupDir;
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final backupFile = File('${backupDir.path}/backup_$today.db');

      if (await backupFile.exists()) return;

      final source = File(await _dbPath);
      if (!await source.exists()) return;

      await source.copy(backupFile.path);

      // Keep only last 30 backups
      final entries = await backupDir.list().toList();
      entries.sort((a, b) => a.path.compareTo(b.path));
      while (entries.length > 30) {
        await entries.first.delete();
        entries.removeAt(0);
      }
    } catch (_) {}
  }

  /// Export database: copies DB to a shareable temp file and opens share sheet
  Future<void> exportDatabase() async {
    final source = File(await _dbPath);
    if (!await source.exists()) throw Exception('Base de datos no encontrada');

    final tempDir = await getTemporaryDirectory();
    final exportFile = File(
      '${tempDir.path}/gestor_financiero_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.db',
    );
    await source.copy(exportFile.path);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(exportFile.path)],
        subject: 'Respaldo Gestor Financiero',
        text: 'Respaldo de base de datos - Gestor Financiero',
      ),
    );
  }

  /// Import database: replaces current DB with a user-selected file
  Future<void> importDatabase() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );

    if (result == null || result.files.single.path == null) return;

    final pickedFile = File(result.files.single.path!);

    // Validate it's a valid SQLite file (check header)
    final bytes = await pickedFile.readAsBytes();
    if (bytes.length < 16) throw Exception('Archivo de base de datos inválido');
    final header = bytes.sublist(0, 16);
    final expected = [83, 81, 76, 105, 116, 101, 32, 102, 111, 114, 109, 97, 116, 32, 51, 0];
    for (int i = 0; i < 16; i++) {
      if (header[i] != expected[i]) {
        throw Exception('El archivo no es una base de datos SQLite válida');
      }
    }

    final db = await DatabaseHelper.instance.database;
    await db.close();

    final dest = File(await _dbPath);
    await pickedFile.copy(dest.path);

    // Reopen will happen on next access to database
  }

  /// Get list of available backup files
  Future<List<File>> getBackups() async {
    final backupDir = await _backupDir;
    final entries = await backupDir.list().toList();
    return entries.whereType<File>().where((f) => f.path.endsWith('.db')).toList()
      ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
  }
}
