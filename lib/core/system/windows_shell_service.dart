import '../process/process_gateway.dart';
import '../storage/app_logger.dart';
import 'system_services.dart';

/// Opens directories with the Windows Explorer shell.
class WindowsShellService implements ShellService {
  WindowsShellService(this.gateway, this.logger);

  final ProcessGateway gateway;
  final AppLogger logger;

  @override
  Future<void> openDirectory(String path) async {
    try {
      await gateway.startDetached(['explorer.exe', path]);
    } catch (e) {
      logger.warn('shell', '打开目录失败 $path: $e');
      rethrow;
    }
  }
}
