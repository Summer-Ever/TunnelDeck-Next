import 'package:flutter/foundation.dart';

/// A single ingress route: hostname (optional for catch-all) to a local service.
@immutable
class TunnelRoute {
  const TunnelRoute({
    required this.hostname,
    required this.service,
    this.path,
    this.extra = const {},
  });

  final String hostname;
  final String service;
  final String? path;

  /// Extra scalar keys preserved from the original YAML (e.g. httpHostHeader).
  final Map<String, String> extra;

  bool get isCatchAll => hostname.isEmpty;

  TunnelRoute copyWith({
    String? hostname,
    String? service,
    String? path,
    Map<String, String>? extra,
  }) => TunnelRoute(
    hostname: hostname ?? this.hostname,
    service: service ?? this.service,
    path: path ?? this.path,
    extra: extra ?? this.extra,
  );

  @override
  bool operator ==(Object other) =>
      other is TunnelRoute &&
      other.hostname == hostname &&
      other.service == service &&
      other.path == path &&
      _mapEquals(other.extra, extra);

  @override
  int get hashCode => Object.hash(hostname, service, path, Object.hashAllUnordered(extra.entries.map((e) => '${e.key}=${e.value}')));

  @override
  String toString() => 'TunnelRoute($hostname -> $service)';

  static bool _mapEquals(Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }
}
