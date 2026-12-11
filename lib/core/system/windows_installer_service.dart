import 'dart:io';

import 'package:path/path.dart' as p;

import '../errors.dart';
import '../process/process_gateway.dart';
import '../storage/app_logger.dart';
import 'system_services.dart';

/// [InstallerService] that copies files, writes shortcuts and registry keys.
/// All side effects go through [ProcessGateway]/file APIs so tests can inject
/// fakes and avoid touching the real system.
class WindowsInstallerService implements InstallerService {
  WindowsInstallerService({
    required this.gateway,
    required this.logger,
    required this.installDir,
    required this.startMenuShortcut,
    required this.uninstallKey,
    String? executablePath,
  }) : _executable = executablePath;

  final ProcessGateway gateway;
  final AppLogger logger;
  final String installDir;
  final String startMenuShortcut;
  final String uninstallKey;

  /// Overrides the running executable (tests); defaults to the real one.
  final String? _executable;

  static const _skippedExtensions = {'.pdb', '.exp', '.lib', '.ilk'};

  @override
  Future<bool> isInstalled() async {
    final exe = _executable ?? Platform.resolvedExecutable;
    return p.isWithin(p.normalize(installDir).toLowerCase(), p.normalize(exe).toLowerCase());
  }

  @override
  Future<void> install({required String runningExe, required String autostartExe}) async {
    if (await isInstalled()) {
      throw const TunnelException(ErrorCode.installerAlreadyInstalled);
    }
    final source = p.dirname(runningExe);
    if (p.equals(p.normalize(source), p.normalize(installDir))) {
      throw const TunnelException(ErrorCode.installerAlreadyInstalled);
    }
    try {
      await _copyTree(Directory(source), Directory(installDir));
      final targetExe = p.join(installDir, p.basename(runningExe));
      if (!File(targetExe).existsSync()) {
        throw TunnelException(ErrorCode.installFailed, detail: '目标可执行文件缺失');
      }
      await _createShortcut(targetExe);
      await _writeUninstallKey(targetExe);
      logger.info('installer', '安装完成 → $installDir');
    } on TunnelException {
      rethrow;
    } catch (e) {
      logger.error('installer', '安装失败：$e');
      throw TunnelException(ErrorCode.installFailed, detail: '$e');
    }
  }

  @override
  Future<void> uninstall({
    required String runningExe,
    required Future<void> Function() stopTunnels,
    required bool purgeData,
    required String dataDir,
    required String installDir,
    required String startMenuShortcut,
    required String uninstallScript,
  }) async {
    if (!await isInstalled()) {
      throw const TunnelException(ErrorCode.installerNotInstalled);
    }
    try {
      await stopTunnels();
      await _deleteIfExists(startMenuShortcut);
      await gateway.run(['reg.exe', 'delete', uninstallKey, '/f'], timeout: const Duration(seconds: 10));
      await gateway.run(
        [
          'reg.exe',
          'delete',
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run',
          '/v',
          'TunnelDeck',
          '/f',
        ],
        timeout: const Duration(seconds: 10),
      );
      final script = File(uninstallScript);
      await script.writeAsString(
        '@echo off\r\n'
        'timeout /t 2 /nobreak > nul\r\n'
        'rmdir /s /q "$installDir"\r\n'
        'del "%~f0"\r\n',
        flush: true,
      );
      await gateway.startDetached(['cmd.exe', '/c', script.path]);
      logger.info('installer', '卸载流程已启动');
      // Purge last: any later log write would recreate dataDir.
      if (purgeData) {
        try {
          final dir = Directory(dataDir);
          if (dir.existsSync()) dir.deleteSync(recursive: true);
        } catch (e) {
          logger.warn('installer', '清除数据目录失败：$e');
        }
      }
    } on TunnelException {
      rethrow;
    } catch (e) {
      logger.error('installer', '卸载失败：$e');
      throw TunnelException(ErrorCode.uninstallFailed, detail: '$e');
    }
  }

  Future<void> _copyTree(Directory source, Directory target) async {
    await target.create(recursive: true);
    await for (final entity in source.list(recursive: true, followLinks: false)) {
      final relative = p.relative(entity.path, from: source.path);
      if (relative == 'tunnels' || relative.startsWith('tunnels${p.separator}')) continue;
      if (entity is File) {
        if (_skippedExtensions.contains(p.extension(entity.path).toLowerCase())) continue;
        final destination = File(p.join(target.path, relative));
        await destination.parent.create(recursive: true);
        await entity.copy(destination.path);
      } else if (entity is Directory) {
        await Directory(p.join(target.path, relative)).create(recursive: true);
      }
    }
  }

  Future<void> _createShortcut(String targetExe) async {
    final script =
        r'$s=(New-Object -ComObject WScript.Shell).CreateShortcut('
        "'$startMenuShortcut');"
        "\$s.TargetPath='$targetExe';"
        "\$s.WorkingDirectory='${p.dirname(targetExe)}';"
        "\$s.IconLocation='$targetExe';"
        "\$s.Description='TunnelDeck - 本地 Cloudflare Tunnel 管理面板';"
        r'$s.Save()';
    final result = await gateway.run(
      ['powershell.exe', '-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-Command', script],
      timeout: const Duration(seconds: 30),
    );
    if (!result.ok) {
      throw TunnelException(ErrorCode.installFailed, detail: '创建快捷方式失败：${result.output.trim()}');
    }
  }

  Future<void> _writeUninstallKey(String targetExe) async {
    final values = {
      'DisplayName': 'TunnelDeck',
      'DisplayVersion': '1.0.1',
      'Publisher': 'TunnelDeck',
      'DisplayIcon': targetExe,
      'InstallLocation': installDir,
      'UninstallString': '"$targetExe" --uninstall',
      'NoModify': '1',
      'NoRepair': '1',
    };
    for (final entry in values.entries) {
      final result = await gateway.run(
        ['reg.exe', 'add', uninstallKey, '/v', entry.key, '/t', 'REG_SZ', '/d', entry.value, '/f'],
        timeout: const Duration(seconds: 10),
      );
      if (!result.ok) {
        throw TunnelException(ErrorCode.installFailed, detail: '写入卸载注册表失败：${entry.key}');
      }
    }
  }

  Future<void> _deleteIfExists(String path) async {
    try {
      final file = File(path);
      if (file.existsSync()) await file.delete();
    } catch (e) {
      logger.warn('installer', '删除文件失败 $path: $e');
    }
  }
}
