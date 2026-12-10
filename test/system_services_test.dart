import 'package:flutter_test/flutter_test.dart';
import 'package:tunnel_deck_app/core/errors.dart';
import 'package:tunnel_deck_app/core/process/process_gateway.dart';
import 'package:tunnel_deck_app/core/storage/app_logger.dart';
import 'package:tunnel_deck_app/core/system/windows_autostart_service.dart';

import 'support/fakes.dart';

void main() {
  group('WindowsAutostartService', () {
    late TestEnv env;
    late AppLogger logger;
    late FakeProcessGateway gateway;

    setUp(() async {
      gateway = FakeProcessGateway();
      env = await TestEnv.create(gateway: gateway);
      logger = env.logger;
    });
    tearDown(() async => env.dispose());

    test('isEnabled reads reg query output', () async {
      final service = WindowsAutostartService(
        FakeProcessGatewayWith(const CliResult(0, 'HKEY_CURRENT_USER\n    TunnelDeck    REG_SZ    "x" --minimized')),
        logger,
      );
      expect(await service.isEnabled(), isTrue);
      final absent = WindowsAutostartService(FakeProcessGatewayWith(const CliResult(1, 'not found')), logger);
      expect(await absent.isEnabled(), isFalse);
    });

    test('enable writes --minimized and disable tolerates unable-to-find', () async {
      gateway = FakeProcessGateway(
        responder: (command) => command.contains('delete') ? const CliResult(1, 'ERROR: Unable to find') : const CliResult(0, ''),
      );
      env.dispose();
      env = await TestEnv.create(gateway: gateway);
      final service = WindowsAutostartService(gateway, env.logger);

      await service.enable(r'C:\Apps\TunnelDeck\tunnel_deck_app.exe');
      final add = gateway.commands.firstWhere((c) => c.contains('add'));
      expect(add.join(' '), contains('--minimized'));
      expect(add.join(' '), contains('TunnelDeck'));

      await service.disable();
      expect(gateway.commands.any((c) => c.contains('delete')), isTrue);
    });

    test('enable failure throws autostartFailed', () async {
      gateway = FakeProcessGateway(responder: (command) => command.contains('add') ? const CliResult(1, 'denied') : const CliResult(0, ''));
      env.dispose();
      env = await TestEnv.create(gateway: gateway);
      final service = WindowsAutostartService(gateway, env.logger);
      await expectLater(
        service.enable('x.exe'),
        throwsA(isA<TunnelException>().having((e) => e.code, 'code', ErrorCode.autostartFailed)),
      );
    });

    test('rewriteIfEnabled only writes when enabled', () async {
      gateway = FakeProcessGateway(responder: (command) => command.contains('query') ? const CliResult(1, 'not found') : const CliResult(0, ''));
      env.dispose();
      env = await TestEnv.create(gateway: gateway);
      final service = WindowsAutostartService(gateway, env.logger);
      await service.rewriteIfEnabled('x.exe');
      expect(gateway.commands.where((c) => c.contains('add')), isEmpty);
    });
  });
}

/// Gateway that always returns the same result.
class FakeProcessGatewayWith extends FakeProcessGateway {
  FakeProcessGatewayWith(this.result);
  final CliResult result;

  @override
  Future<CliResult> run(List<String> command, {Duration timeout = const Duration(seconds: 15)}) async {
    commands.add(command);
    return result;
  }
}
