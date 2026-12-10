import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/app_settings.dart';
import '../process/process_gateway.dart';
import '../storage/paths.dart';

enum CloudflaredSource { custom, bundled, userDir, path, missing }

class CloudflaredStatus {
  const CloudflaredStatus({this.path, this.version, this.source = CloudflaredSource.missing});

  final String? path;
  final String? version;
  final CloudflaredSource source;

  bool get ready => path != null;

  static const missing = CloudflaredStatus();

  CloudflaredStatus copyWith({String? path, String? version, CloudflaredSource? source}) => CloudflaredStatus(
    path: path ?? this.path,
    version: version ?? this.version,
    source: source ?? this.source,
  );
}

/// Resolves the cloudflared executable and its version.
class CloudflaredRuntime {
  CloudflaredRuntime(this.paths, this.gateway);

  final AppPaths paths;
  final ProcessGateway gateway;
  final Map<String, String?> _versionCache = {};

  Future<CloudflaredStatus> inspect(AppSettings settings) async {
    final resolved = await _resolve(settings);
    if (resolved == null) return CloudflaredStatus.missing;
    final version = await versionOf(resolved.$1);
    return CloudflaredStatus(path: resolved.$1, source: resolved.$2, version: version);
  }

  Future<(String, CloudflaredSource)?> _resolve(AppSettings settings) async {
    final custom = settings.cloudflaredPath;
    if (custom != null && custom.trim().isNotEmpty && File(custom).existsSync()) {
      return (custom, CloudflaredSource.custom);
    }
    if (File(paths.bundledCloudflared).existsSync()) {
      return (paths.bundledCloudflared, CloudflaredSource.bundled);
    }
    final userDirExe = p.join(paths.cloudflaredHome, 'cloudflared.exe');
    if (File(userDirExe).existsSync()) {
      return (userDirExe, CloudflaredSource.userDir);
    }
    final onPath = await _findOnPath();
    if (onPath != null) return (onPath, CloudflaredSource.path);
    return null;
  }

  Future<String?> _findOnPath() async {
    final result = await gateway.run(['where.exe', 'cloudflared'], timeout: const Duration(seconds: 10));
    if (!result.ok) return null;
    for (final line in result.output.split('\n')) {
      final candidate = line.trim();
      if (candidate.isEmpty) continue;
      if (File(candidate).existsSync()) return candidate;
    }
    return null;
  }

  Future<String?> versionOf(String executable) async {
    if (_versionCache.containsKey(executable)) return _versionCache[executable];
    final result = await gateway.run([executable, '--version'], timeout: const Duration(seconds: 10));
    String? version;
    if (result.ok) {
      final match = RegExp(r'cloudflared version (\S+)').firstMatch(result.output);
      if (match != null) {
        version = match.group(1);
      } else {
        final parts = result.output.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
        if (parts.isNotEmpty) version = parts.last;
      }
      if (version != null && version.isEmpty) version = null;
    }
    _versionCache[executable] = version;
    return version;
  }

  void invalidate(String? executable) {
    if (executable == null) {
      _versionCache.clear();
    } else {
      _versionCache.remove(executable);
    }
  }
}
