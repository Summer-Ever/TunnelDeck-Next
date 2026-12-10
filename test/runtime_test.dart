import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tunnel_deck_app/core/models/app_settings.dart';
import 'package:tunnel_deck_app/core/process/process_gateway.dart';
import 'package:tunnel_deck_app/core/runtime/cloudflared_runtime.dart';

import 'support/fakes.dart';

void main() {
  late TestEnv env;
  late CloudflaredRuntime runtime;

  setUp(() async {
    env = await TestEnv.create();
    runtime = CloudflaredRuntime(env.paths, env.gateway);
  });
  tearDown(() async => env.dispose());

  CliResult version(String v) => CliResult(0, 'cloudflared version $v (built 2026-01-01)');

  test('missing cloudflared yields missing status', () async {
    final status = await runtime.inspect(const AppSettings());
    expect(status.ready, isFalse);
    expect(status.source, CloudflaredSource.missing);
  });

  test('custom path wins over bundled', () async {
    env.writeCloudflared();
    final custom = p.join(env.root.path, 'custom-cloudflared.exe');
    File(custom).writeAsStringSync('fake');
    final fake = FakeProcessGateway(responder: (command) {
      if (command.last == '--version') return version('2026.2.0');
      return const CliResult(0, '');
    });
    final rt = CloudflaredRuntime(env.paths, fake);
    final status = await rt.inspect(AppSettings(cloudflaredPath: custom));
    expect(status.source, CloudflaredSource.custom);
    expect(status.path, custom);
    expect(status.version, '2026.2.0');
  });

  test('bundled binary used when no custom path', () async {
    env.writeCloudflared();
    final fake = FakeProcessGateway(responder: (command) => command.last == '--version' ? version('1.0.0') : const CliResult(0, ''));
    final status = await CloudflaredRuntime(env.paths, fake).inspect(const AppSettings());
    expect(status.source, CloudflaredSource.bundled);
    expect(status.path, env.paths.bundledCloudflared);
  });

  test('user cloudflaredHome binary before PATH', () async {
    final userExe = p.join(env.paths.cloudflaredHome, 'cloudflared.exe');
    File(userExe).writeAsStringSync('fake');
    final fake = FakeProcessGateway(responder: (command) {
      if (command.last == '--version') return version('3.0.0');
      return const CliResult(0, '');
    });
    final status = await CloudflaredRuntime(env.paths, fake).inspect(const AppSettings());
    expect(status.source, CloudflaredSource.userDir);
    expect(status.path, userExe);
  });

  test('falls back to PATH when nothing else exists', () async {
    final onPath = p.join(env.root.path, 'path-cloudflared.exe');
    File(onPath).writeAsStringSync('fake');
    final fake = FakeProcessGateway(responder: (command) {
      if (command.first == 'where.exe') return CliResult(0, '$onPath\r\n');
      if (command.last == '--version') return version('4.0.0');
      return const CliResult(0, '');
    });
    final status = await CloudflaredRuntime(env.paths, fake).inspect(const AppSettings());
    expect(status.source, CloudflaredSource.path);
    expect(status.path, onPath);
    expect(fake.commands.any((c) => c.first == 'where.exe'), isTrue);
  });

  test('version is cached until invalidated', () async {
    env.writeCloudflared();
    var calls = 0;
    final fake = FakeProcessGateway(responder: (command) {
      if (command.last == '--version') {
        calls++;
        return version('7.0.0');
      }
      return const CliResult(0, '');
    });
    final rt = CloudflaredRuntime(env.paths, fake);
    await rt.versionOf(env.paths.bundledCloudflared);
    await rt.versionOf(env.paths.bundledCloudflared);
    expect(calls, 1);
    rt.invalidate(env.paths.bundledCloudflared);
    await rt.versionOf(env.paths.bundledCloudflared);
    expect(calls, 2);
  });

  test('unparseable version output yields null', () async {
    env.writeCloudflared();
    final fake = FakeProcessGateway(responder: (command) => command.last == '--version' ? const CliResult(1, 'boom') : const CliResult(0, ''));
    final status = await CloudflaredRuntime(env.paths, fake).inspect(const AppSettings());
    expect(status.ready, isTrue);
    expect(status.version, isNull);
  });
}
