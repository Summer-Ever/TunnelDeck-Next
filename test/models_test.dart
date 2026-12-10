import 'package:flutter_test/flutter_test.dart';
import 'package:tunnel_deck_app/core/models/tunnel_config.dart';
import 'package:tunnel_deck_app/core/models/tunnel_route.dart';

void main() {
  group('TunnelConfig.parse', () {
    test('parses tunnel, credentials, routes and catch-all', () {
      final config = TunnelConfig.parse('''
tunnel: 3f1c0c5e-1a2b-4c3d-8e9f-001122334455
credentials-file: C:\\Users\\me\\.cloudflared\\abc.json
ingress:
  - hostname: app.example.com
    service: http://localhost:8080
  - hostname: api.example.com
    path: /v1
    service: https://127.0.0.1:9000
    originRequest:
      noTLSVerify: true
  - service: http_status:404
''');
      expect(config.tunnel, '3f1c0c5e-1a2b-4c3d-8e9f-001122334455');
      expect(config.uuidHint, isNotEmpty);
      expect(config.credentialsFile, endsWith('abc.json'));
      expect(config.routes, hasLength(2));
      expect(config.routes.first.hostname, 'app.example.com');
      expect(config.routes.first.service, 'http://localhost:8080');
      expect(config.routes[1].path, '/v1');
      expect(config.catchAllService, 'http_status:404');
    });

    test('keeps unknown scalar top-level keys', () {
      final config = TunnelConfig.parse('''
tunnel: t
metrics: 127.0.0.1:20241
no-autoupdate: true
ingress:
  - service: http_status:404
''');
      expect(config.extraTopLevel['metrics'], '127.0.0.1:20241');
      expect(config.extraTopLevel['no-autoupdate'], 'true');
    });

    test('throws ConfigException on invalid YAML', () {
      expect(() => TunnelConfig.parse('{{{'), throwsA(isA<ConfigException>()));
      expect(() => TunnelConfig.parse('- just a list'), throwsA(isA<ConfigException>()));
    });
  });

  group('TunnelConfig.render', () {
    test('round-trips routes and quotes special scalars', () {
      const routes = [
        TunnelRoute(hostname: 'app.example.com', service: 'http://localhost:8080'),
        TunnelRoute(hostname: 'wiki.example.com', service: 'https://127.0.0.1:4443', path: '/docs'),
      ];
      final yaml = TunnelConfig.render(
        tunnel: 'uuid-1',
        credentialsFile: r'C:\temp\a.json',
        routes: routes,
        extraTopLevel: {'metrics': '127.0.0.1:20241'},
      );
      final parsed = TunnelConfig.parse(yaml);
      expect(parsed.tunnel, 'uuid-1');
      expect(parsed.credentialsFile, r'C:\temp\a.json');
      expect(parsed.routes, hasLength(2));
      expect(parsed.routes[1].path, '/docs');
      expect(parsed.extraTopLevel['metrics'], '127.0.0.1:20241');
      expect(parsed.catchAllService, 'http_status:404');
    });

    test('quotes values that would otherwise parse as numbers/bools', () {
      final yaml = TunnelConfig.render(
        tunnel: '12345',
        routes: const [TunnelRoute(hostname: 'a.example.com', service: 'http://localhost:1')],
      );
      final parsed = TunnelConfig.parse(yaml);
      expect(parsed.tunnel, '12345');
    });
  });

  group('TunnelRoute', () {
    test('equality includes extras', () {
      const a = TunnelRoute(hostname: 'a', service: 'http://x', extra: {'k': 'v'});
      const b = TunnelRoute(hostname: 'a', service: 'http://x', extra: {'k': 'v'});
      const c = TunnelRoute(hostname: 'a', service: 'http://x', extra: {'k': 'z'});
      expect(a, b);
      expect(a == c, isFalse);
      expect(a.hashCode, b.hashCode);
      expect(a.isCatchAll, isFalse);
      expect(const TunnelRoute(hostname: '', service: 'http_status:404').isCatchAll, isTrue);
    });
  });
}
