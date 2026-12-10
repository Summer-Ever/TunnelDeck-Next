import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:tunnel_deck_app/core/errors.dart';
import 'package:tunnel_deck_app/core/system/windows_installer_service.dart';

import 'support/fakes.dart';

void main() {
  late TestEnv env;
  late FakeProcessGateway gateway;

  setUp(() async {
    gateway = FakeProcessGateway();
    env = await TestEnv.create(gateway: gateway);
  });
  tearDown(() async => env.dispose());

  WindowsInstallerService build({String? executablePath}) => WindowsInstallerService(
    gateway: gateway,
    logger: env.logger,
    installDir: env.paths.installDir,
    startMenuShortcut: env.paths.startMenuShortcut,
    uninstallKey: r'HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\TunnelDeck',
    executablePath: executablePath,
  );

  test('isInstalled reflects whether the exe lives inside the install dir', () async {
    expect(await build(executablePath: p.join(env.root.path, 'build', 'app.exe')).isInstalled(), isFalse);
    expect(await build(executablePath: p.join(env.paths.installDir, 'app.exe')).isInstalled(), isTrue);
  });

  test('install copies files, skipping debug symbols and tunnels dir', () async {
    final source = Directory(p.join(env.root.path, 'build'))..createSync(recursive: true);
    File(p.join(source.path, 'app.exe')).writeAsStringSync('exe');
    File(p.join(source.path, 'app.pdb')).writeAsStringSync('pdb');
    File(p.join(source.path, 'app.ilk')).writeAsStringSync('ilk');
    Directory(p.join(source.path, 'data')).createSync(recursive: true);
    File(p.join(source.path, 'data', 'flutter_assets')).writeAsStringSync('assets');
    Directory(p.join(source.path, 'tunnels')).createSync(recursive: true);
    File(p.join(source.path, 'tunnels', 'leak.yml')).writeAsStringSync('leak');

    final service = build(executablePath: p.join(source.path, 'app.exe'));
    await service.install(runningExe: p.join(source.path, 'app.exe'), autostartExe: p.join(source.path, 'app.exe'));

    expect(File(p.join(env.paths.installDir, 'app.exe')).existsSync(), isTrue);
    expect(File(p.join(env.paths.installDir, 'app.pdb')).existsSync(), isFalse);
    expect(File(p.join(env.paths.installDir, 'app.ilk')).existsSync(), isFalse);
    expect(File(p.join(env.paths.installDir, 'data', 'flutter_assets')).existsSync(), isTrue);
    expect(File(p.join(env.paths.installDir, 'tunnels', 'leak.yml')).existsSync(), isFalse);
    expect(gateway.commands.any((c) => c.first == 'powershell.exe'), isTrue);
    final regAdds = gateway.commands.where((c) => c.first == 'reg.exe' && c.contains('add'));
    expect(regAdds, hasLength(8));
    expect(regAdds.any((c) => c.any((a) => a.contains('--uninstall'))), isTrue);
  });

  test('install refuses when already running from the install dir', () async {
    final service = build(executablePath: p.join(env.paths.installDir, 'app.exe'));
    await expectLater(
      service.install(runningExe: p.join(env.paths.installDir, 'app.exe'), autostartExe: 'x'),
      throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.installerAlreadyInstalled)),
    );
  });

  test('uninstall stops tunnels, deletes shortcuts, registry and schedules cleanup', () async {
    var stopped = false;
    File(env.paths.startMenuShortcut).writeAsStringSync('shortcut');
    File(p.join(env.paths.dataDir, 'keep.txt')).writeAsStringSync('data');

    final script = env.paths.uninstallScript(123);
    final service = build(executablePath: p.join(env.paths.installDir, 'app.exe'));
    await service.uninstall(
      runningExe: p.join(env.paths.installDir, 'app.exe'),
      stopTunnels: () async => stopped = true,
      purgeData: true,
      dataDir: env.paths.dataDir,
      installDir: env.paths.installDir,
      startMenuShortcut: env.paths.startMenuShortcut,
      uninstallScript: script,
    );

    expect(stopped, isTrue);
    expect(File(env.paths.startMenuShortcut).existsSync(), isFalse);
    expect(Directory(env.paths.dataDir).existsSync(), isFalse);
    expect(gateway.commands.where((c) => c.contains('delete')), isNotEmpty);
    expect(File(script).existsSync(), isTrue);
    final content = File(script).readAsStringSync();
    expect(content, contains('rmdir /s /q'));
    expect(gateway.commands.any((c) => c.first == 'cmd.exe'), isTrue);
  });

  test('uninstall keeps data when purge is false', () async {
    File(p.join(env.paths.dataDir, 'keep.txt')).writeAsStringSync('data');
    final service = build(executablePath: p.join(env.paths.installDir, 'app.exe'));
    await service.uninstall(
      runningExe: 'x',
      stopTunnels: () async {},
      purgeData: false,
      dataDir: env.paths.dataDir,
      installDir: env.paths.installDir,
      startMenuShortcut: env.paths.startMenuShortcut,
      uninstallScript: env.paths.uninstallScript(1),
    );
    expect(File(p.join(env.paths.dataDir, 'keep.txt')).existsSync(), isTrue);
  });

  test('uninstall refuses when not installed', () async {
    final service = build(executablePath: p.join(env.root.path, 'build', 'app.exe'));
    await expectLater(
      service.uninstall(
        runningExe: 'x',
        stopTunnels: () async {},
        purgeData: false,
        dataDir: env.paths.dataDir,
        installDir: env.paths.installDir,
        startMenuShortcut: env.paths.startMenuShortcut,
        uninstallScript: env.paths.uninstallScript(1),
      ),
      throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.installerNotInstalled)),
    );
  });
}
