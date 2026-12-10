import 'package:yaml/yaml.dart';

import 'tunnel_route.dart';

class ConfigException implements Exception {
  ConfigException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Parsed cloudflared ingress configuration.
class TunnelConfig {
  const TunnelConfig({
    this.tunnel,
    this.credentialsFile,
    this.routes = const [],
    this.catchAllService = 'http_status:404',
    this.extraTopLevel = const {},
  });

  final String? tunnel;
  final String? credentialsFile;

  /// Routes with a hostname, in file order.
  final List<TunnelRoute> routes;

  /// Service of the final catch-all rule.
  final String catchAllService;

  /// Other top-level scalar keys preserved from the original file.
  final Map<String, String> extraTopLevel;

  String get uuidHint => tunnel?.trim() ?? '';

  /// Parses a cloudflared config file, preserving scalar fields we do not edit.
  factory TunnelConfig.parse(String content) {
    final Object? doc;
    try {
      doc = loadYaml(content);
    } catch (e) {
      throw ConfigException('YAML 解析失败：$e');
    }
    if (doc is! Map) {
      throw ConfigException('配置文件不是有效的 YAML 映射');
    }

    final extra = <String, String>{};
    for (final entry in doc.entries) {
      final key = entry.key;
      if (key is! String) continue;
      if (key == 'tunnel' || key == 'credentials-file' || key == 'ingress') continue;
      final value = entry.value;
      if (value == null || value is Map || value is List) continue;
      extra[key] = value.toString();
    }

    final routes = <TunnelRoute>[];
    var catchAll = 'http_status:404';
    final ingress = doc['ingress'];
    if (ingress is YamlList) {
      for (final raw in ingress) {
        if (raw is! Map) continue;
        final hostname = (raw['hostname'] as Object?)?.toString().trim() ?? '';
        final service = (raw['service'] as Object?)?.toString().trim() ?? '';
        if (hostname.isNotEmpty) {
          final routeExtra = <String, String>{};
          for (final entry in raw.entries) {
            final key = entry.key;
            if (key is! String) continue;
            if (key == 'hostname' || key == 'service' || key == 'path') continue;
            final value = entry.value;
            if (value == null || value is Map || value is List) continue;
            routeExtra[key] = value.toString();
          }
          routes.add(
            TunnelRoute(
              hostname: hostname,
              service: service,
              path: raw['path']?.toString(),
              extra: routeExtra,
            ),
          );
        } else if (service.isNotEmpty) {
          catchAll = service;
        }
      }
    }

    return TunnelConfig(
      tunnel: doc['tunnel']?.toString(),
      credentialsFile: doc['credentials-file']?.toString(),
      routes: routes,
      catchAllService: catchAll,
      extraTopLevel: extra,
    );
  }

  /// Renders a TunnelDeck-style config file compatible with cloudflared.
  static String render({
    required String tunnel,
    String? credentialsFile,
    required List<TunnelRoute> routes,
    Map<String, String> extraTopLevel = const {},
    String catchAllService = 'http_status:404',
  }) {
    final out = StringBuffer()
      ..writeln('# 由 TunnelDeck 生成 · https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/');
    out.writeln('tunnel: ${_scalar(tunnel)}');
    if (credentialsFile != null && credentialsFile.isNotEmpty) {
      out.writeln('credentials-file: ${_scalar(credentialsFile)}');
    }
    for (final entry in extraTopLevel.entries) {
      out.writeln('${_scalarKey(entry.key)}: ${_scalar(entry.value)}');
    }
    out.writeln('ingress:');
    for (final route in routes) {
      if (route.hostname.isEmpty) continue;
      out.writeln('  - hostname: ${_scalar(route.hostname)}');
      if (route.path != null && route.path!.isNotEmpty) {
        out.writeln('    path: ${_scalar(route.path!)}');
      }
      out.writeln('    service: ${_scalar(route.service)}');
      for (final extra in route.extra.entries) {
        out.writeln('    ${_scalarKey(extra.key)}: ${_scalar(extra.value)}');
      }
    }
    out.writeln('  - service: ${_scalar(catchAllService)}');
    return out.toString();
  }

  static bool _needsQuote(String value) {
    if (value.isEmpty) return true;
    if (value == 'true' || value == 'false' || value == 'null' || value == '~') return true;
    if (num.tryParse(value) != null) return true;
    if (value.contains(': ') || value.contains('\n') || value.contains('\r')) return true;
    const specialStart = '[]{},&*#?|-<>=!%@`"\'';
    if (specialStart.contains(value[0])) return true;
    return false;
  }

  static String _scalar(String value) {
    if (!_needsQuote(value)) return value;
    final escaped = value.replaceAll('\\', r'\\').replaceAll('"', r'\"').replaceAll('\n', r'\n');
    return '"$escaped"';
  }

  static String _scalarKey(String key) => _needsQuote(key) ? _scalar(key) : key;
}
