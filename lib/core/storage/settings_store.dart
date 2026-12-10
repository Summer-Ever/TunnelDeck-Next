import 'dart:convert';
import 'dart:io';

import '../models/app_settings.dart';
import 'app_logger.dart';

/// Loads/saves `settings.json` and `tunnels.json`.
class SettingsStore {
  SettingsStore(this.settingsFile, this.metaFile, this.logger);

  final String settingsFile;
  final String metaFile;
  final AppLogger logger;

  static const _encoder = JsonEncoder.withIndent('  ');

  AppSettings loadSettings() {
    try {
      final file = File(settingsFile);
      if (!file.existsSync()) return const AppSettings();
      final raw = jsonDecode(file.readAsStringSync());
      if (raw is! Map<String, Object?>) throw const FormatException('settings root is not an object');
      return AppSettings.fromJson(raw);
    } catch (e) {
      logger.warn('settings', '读取设置失败，使用默认值：$e');
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    try {
      await _writeJson(settingsFile, settings.toJson());
    } catch (e) {
      logger.error('settings', '保存设置失败：$e');
    }
  }

  List<ManagedMeta> loadMeta() {
    try {
      final file = File(metaFile);
      if (!file.existsSync()) return [];
      final raw = jsonDecode(file.readAsStringSync());
      if (raw is! List) throw const FormatException('tunnels root is not a list');
      return raw
          .whereType<Map>()
          .map((e) => ManagedMeta.fromJson(e.cast<String, Object?>()))
          .where((m) => m.id.isNotEmpty && m.configFile.isNotEmpty)
          .toList();
    } catch (e) {
      logger.warn('meta', '读取隧道元数据失败，使用空列表：$e');
      return [];
    }
  }

  Future<void> saveMeta(List<ManagedMeta> meta) async {
    try {
      await _writeJson(metaFile, meta.map((m) => m.toJson()).toList());
    } catch (e) {
      logger.error('meta', '保存隧道元数据失败：$e');
    }
  }

  Future<void> _writeJson(String path, Object? data) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    final tmp = File('$path.tmp');
    await tmp.writeAsString(_encoder.convert(data), flush: true);
    if (await file.exists()) await file.delete();
    await tmp.rename(path);
  }
}
