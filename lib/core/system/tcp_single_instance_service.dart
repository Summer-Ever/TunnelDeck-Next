import 'dart:async';
import 'dart:io';

import '../storage/app_logger.dart';
import 'system_services.dart';

/// [SingleInstanceService] using a loopback TCP socket on port 47821.
/// The primary instance listens for the literal `show` command; secondary
/// instances send it and exit.
class TcpSingleInstanceService implements SingleInstanceService {
  TcpSingleInstanceService(this.logger, {this.port = 47821, this.address = '127.0.0.1'});

  final AppLogger logger;
  final int port;
  final String address;
  ServerSocket? _server;

  @override
  Future<bool> acquire({required void Function() onShow}) async {
    try {
      final server = await ServerSocket.bind(address, port, shared: false);
      _server = server;
      server.listen((socket) {
        final buffer = StringBuffer();
        socket.listen(
          (data) {
            buffer.write(String.fromCharCodes(data));
            if (buffer.toString().trim() == 'show') {
              onShow();
            }
          },
          onDone: () => socket.destroy(),
          onError: (_) => socket.destroy(),
        );
      });
      return true;
    } on SocketException {
      await _signalShow();
      return false;
    } catch (e) {
      logger.warn('single-instance', '绑定单实例端口失败，继续作为主实例：$e');
      return true;
    }
  }

  Future<void> _signalShow() async {
    try {
      final socket = await Socket.connect(address, port, timeout: const Duration(seconds: 2));
      socket.write('show');
      await socket.flush();
      await socket.close();
    } catch (e) {
      logger.warn('single-instance', '唤醒已有实例失败：$e');
    }
  }

  @override
  Future<void> release() async {
    final server = _server;
    _server = null;
    try {
      await server?.close();
    } catch (_) {}
  }
}
