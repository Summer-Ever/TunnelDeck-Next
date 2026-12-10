import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tunnel_deck_app/core/storage/app_logger.dart';
import 'package:tunnel_deck_app/core/system/tcp_single_instance_service.dart';

void main() {
  late Directory temp;
  late AppLogger logger;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('td_single_');
    logger = AppLogger('${temp.path}\\app.log');
  });
  tearDown(() => temp.deleteSync(recursive: true));

  test('first instance becomes primary and signals secondary', () async {
    const port = 47890;
    var shown = 0;
    final primary = TcpSingleInstanceService(logger, port: port);
    expect(await primary.acquire(onShow: () => shown++), isTrue);

    final secondary = TcpSingleInstanceService(logger, port: port);
    expect(await secondary.acquire(onShow: () {}), isFalse);

    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(shown, 1);

    await primary.release();
  });

  test('an occupied port yields a secondary instance that does not hang', () async {
    const port = 47891;
    final squatter = await ServerSocket.bind(InternetAddress.loopbackIPv4, port);
    addTearDown(squatter.close);

    final service = TcpSingleInstanceService(logger, port: port);
    expect(await service.acquire(onShow: () {}), isFalse);
    await service.release();
  });
}
