import '../errors.dart';
import '../process/process_gateway.dart';
import '../storage/app_logger.dart';
import 'system_services.dart';

/// [AutostartService] backed by `reg.exe` on HKCU\...\Run.
class WindowsAutostartService implements AutostartService {
  WindowsAutostartService(this.gateway, this.logger, {this.valueName = 'TunnelDeck'});

  final ProcessGateway gateway;
  final AppLogger logger;
  final String valueName;

  static const _key = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';

  @override
  Future<bool> isEnabled() async {
    final result = await gateway.run(
      ['reg.exe', 'query', _key, '/v', valueName],
      timeout: const Duration(seconds: 10),
    );
    return result.ok && result.output.contains(valueName);
  }

  @override
  Future<void> enable(String executable) async {
    final result = await gateway.run(
      ['reg.exe', 'add', _key, '/v', valueName, '/t', 'REG_SZ', '/d', '"$executable" --minimized', '/f'],
      timeout: const Duration(seconds: 10),
    );
    if (!result.ok) {
      throw TunnelException(ErrorCode.autostartFailed, detail: result.output.trim());
    }
    logger.info('autostart', '已开启开机自启 → $executable');
  }

  @override
  Future<void> disable() async {
    final result = await gateway.run(
      ['reg.exe', 'delete', _key, '/v', valueName, '/f'],
      timeout: const Duration(seconds: 10),
    );
    final output = result.output.toLowerCase();
    if (!result.ok && !output.contains('unable to find')) {
      throw TunnelException(ErrorCode.autostartFailed, detail: result.output.trim());
    }
    logger.info('autostart', '已关闭开机自启');
  }

  @override
  Future<void> rewriteIfEnabled(String executable) async {
    if (!await isEnabled()) return;
    await enable(executable);
  }
}
