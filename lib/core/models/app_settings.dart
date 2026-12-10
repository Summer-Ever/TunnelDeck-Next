import 'package:flutter/foundation.dart';

import '../../design/tokens/base_tokens.dart';
import 'tunnel_route.dart';

/// Persisted application settings (`settings.json`).
@immutable
class AppSettings {
  const AppSettings({
    this.cloudflaredPath,
    this.closeToTray = true,
    this.startTunnelsOnLaunch = false,
    this.themeMode = AppThemeMode.light,
    this.tunnelAutoStart = const {},
    this.uiScale = 1.0,
    this.fontScale = 1.0,
    this.density = ContentDensity.standard,
  });

  final String? cloudflaredPath;
  final bool closeToTray;
  final bool startTunnelsOnLaunch;
  final AppThemeMode themeMode;
  final Map<String, bool> tunnelAutoStart;
  final double uiScale;
  final double fontScale;
  final ContentDensity density;

  AppSettings copyWith({
    String? Function()? cloudflaredPath,
    bool? closeToTray,
    bool? startTunnelsOnLaunch,
    AppThemeMode? themeMode,
    Map<String, bool>? tunnelAutoStart,
    double? uiScale,
    double? fontScale,
    ContentDensity? density,
  }) => AppSettings(
    cloudflaredPath: cloudflaredPath != null ? cloudflaredPath() : this.cloudflaredPath,
    closeToTray: closeToTray ?? this.closeToTray,
    startTunnelsOnLaunch: startTunnelsOnLaunch ?? this.startTunnelsOnLaunch,
    themeMode: themeMode ?? this.themeMode,
    tunnelAutoStart: tunnelAutoStart ?? this.tunnelAutoStart,
    uiScale: uiScale ?? this.uiScale,
    fontScale: fontScale ?? this.fontScale,
    density: density ?? this.density,
  );

  factory AppSettings.fromJson(Map<String, Object?> json) {
    final autoStart = <String, bool>{};
    if (json['tunnelAutoStart'] is Map) {
      (json['tunnelAutoStart'] as Map).forEach((key, value) {
        if (key is String && value is bool) autoStart[key] = value;
      });
    }
    return AppSettings(
      cloudflaredPath: json['cloudflaredPath'] is String && (json['cloudflaredPath'] as String).isNotEmpty
          ? json['cloudflaredPath'] as String
          : null,
      closeToTray: json['closeToTray'] is bool ? json['closeToTray'] as bool : true,
      startTunnelsOnLaunch: json['startTunnelsOnLaunch'] is bool ? json['startTunnelsOnLaunch'] as bool : false,
      themeMode: AppThemeMode.parse(json['themeMode'] as String?),
      tunnelAutoStart: autoStart,
      uiScale: _clampDouble(json['uiScale'], 0.8, 1.5, 1.0),
      fontScale: _clampDouble(json['fontScale'], 0.8, 2.0, 1.0),
      density: ContentDensity.values.firstWhere(
        (d) => d.name == json['density'],
        orElse: () => ContentDensity.standard,
      ),
    );
  }

  Map<String, Object?> toJson() => {
    'cloudflaredPath': cloudflaredPath,
    'closeToTray': closeToTray,
    'startTunnelsOnLaunch': startTunnelsOnLaunch,
    'themeMode': themeMode.name,
    'tunnelAutoStart': tunnelAutoStart,
    'uiScale': uiScale,
    'fontScale': fontScale,
    'density': density.name,
  };

  static double _clampDouble(Object? raw, double min, double max, double fallback) {
    final value = raw is num ? raw.toDouble() : fallback;
    if (value.isNaN) return fallback;
    return value.clamp(min, max);
  }
}

/// Theme preference; system follows the platform brightness.
enum AppThemeMode {
  system,
  light,
  dark;

  static AppThemeMode parse(String? raw) => switch (raw) {
    'dark' => AppThemeMode.dark,
    'system' => AppThemeMode.system,
    _ => AppThemeMode.light,
  };
}

/// Persisted metadata for a tunnel managed by TunnelDeck (`tunnels.json`).
@immutable
class ManagedMeta {
  const ManagedMeta({
    required this.id,
    required this.name,
    required this.uuid,
    required this.configFile,
    required this.createdAt,
    this.autoStart = false,
  });

  final String id;
  final String name;
  final String uuid;
  final String configFile;
  final DateTime createdAt;
  final bool autoStart;

  ManagedMeta copyWith({String? uuid, String? configFile, bool? autoStart}) => ManagedMeta(
    id: id,
    name: name,
    uuid: uuid ?? this.uuid,
    configFile: configFile ?? this.configFile,
    createdAt: createdAt,
    autoStart: autoStart ?? this.autoStart,
  );

  factory ManagedMeta.fromJson(Map<String, Object?> json) => ManagedMeta(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? json['id'] as String? ?? '',
    uuid: json['uuid'] as String? ?? '',
    configFile: json['configFile'] as String? ?? '',
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    autoStart: json['autoStart'] is bool ? json['autoStart'] as bool : false,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'uuid': uuid,
    'configFile': configFile,
    'autoStart': autoStart,
    'createdAt': createdAt.toIso8601String(),
  };
}

/// Immutable runtime view of a tunnel (never persisted).
@immutable
class TunnelInfo {
  const TunnelInfo({
    required this.id,
    required this.name,
    required this.uuid,
    required this.configPath,
    required this.credentialsFile,
    required this.managed,
    required this.routes,
    required this.autoStart,
    this.startedAt,
    this.lastError,
    this.remoteConnections = 0,
    this.running = false,
    this.pid,
  });

  final String id;
  final String name;
  final String uuid;
  final String configPath;
  final String credentialsFile;
  final bool managed;
  final List<TunnelRoute> routes;
  final bool autoStart;
  final DateTime? startedAt;
  final String? lastError;
  final int remoteConnections;
  final bool running;
  final int? pid;

  bool get isLegacy => !managed;

  TunnelInfo copyWith({
    String? name,
    String? uuid,
    String? configPath,
    String? credentialsFile,
    List<TunnelRoute>? routes,
    bool? autoStart,
    DateTime? Function()? startedAt,
    String? Function()? lastError,
    int? remoteConnections,
    bool? running,
    int? Function()? pid,
  }) => TunnelInfo(
    id: id,
    name: name ?? this.name,
    uuid: uuid ?? this.uuid,
    configPath: configPath ?? this.configPath,
    credentialsFile: credentialsFile ?? this.credentialsFile,
    managed: managed,
    routes: routes ?? this.routes,
    autoStart: autoStart ?? this.autoStart,
    startedAt: startedAt != null ? startedAt() : this.startedAt,
    lastError: lastError != null ? lastError() : this.lastError,
    remoteConnections: remoteConnections ?? this.remoteConnections,
    running: running ?? this.running,
    pid: pid != null ? pid() : this.pid,
  );
}
