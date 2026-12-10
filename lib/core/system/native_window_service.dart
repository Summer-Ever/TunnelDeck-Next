import 'dart:async';

import 'package:nativeapi/nativeapi.dart' as na;

import '../storage/app_logger.dart';
import 'system_services.dart';

/// [WindowService] backed by `window_manager`'s native API.
///
/// The window uses a hidden native title bar; the app draws its own caption.
/// Close requests are intercepted so the app can decide between tray and quit.
class NativeWindowService implements WindowService {
  NativeWindowService(this.logger);

  final AppLogger logger;
  na.Window? _window;
  FutureOr<void> Function()? _closeHandler;
  na.ListenerId? _listenerId;

  na.Window? _resolve() {
    if (_window != null) return _window;
    try {
      _window = na.WindowManager.instance.getCurrent();
    } on ArgumentError {
      return null;
    }
    return _window;
  }

  @override
  Future<void> initialize({required bool startHidden}) async {
    final window = _resolve();
    if (window == null) {
      logger.warn('window', '无法解析原生窗口');
      return;
    }
    window.title = 'TunnelDeck';
    window.titleBarStyle = na.TitleBarStyle.hidden;
    window.isWindowControlButtonsVisible = false;
    window.minimumSize = na.Size(width: 940, height: 600);
    window.setSize(na.Size(width: 1180, height: 760), false);
    window.center();
    _listenerId = window.addListener((event) async {
      if (event is na.WindowCloseRequestedEvent) {
        final handler = _closeHandler;
        if (handler != null) {
          event.request.cancel();
          await handler();
        }
      }
    });
    if (startHidden) {
      window.hide();
    } else {
      window.show();
      window.focus();
    }
  }

  @override
  void setCloseHandler(FutureOr<void> Function() handler) {
    _closeHandler = handler;
  }

  @override
  Future<void> showAndFocus() async {
    final window = _resolve();
    if (window == null) return;
    if (window.isMinimized) window.restore();
    window.show();
    window.focus();
  }

  @override
  Future<void> hide() async => _resolve()?.hide();

  @override
  Future<void> minimize() async => _resolve()?.minimize();

  @override
  Future<void> toggleMaximize() async {
    final window = _resolve();
    if (window == null) return;
    if (window.isMaximized) {
      window.unmaximize();
    } else {
      window.maximize();
    }
  }

  @override
  Future<bool> isMaximized() async => _resolve()?.isMaximized ?? false;

  @override
  Future<void> setMinimumSize(double width, double height) async {
    _resolve()?.minimumSize = na.Size(width: width, height: height);
  }

  @override
  Future<void> close() async {
    _resolve()?.close();
  }

  @override
  Future<void> destroy() async {
    final window = _resolve();
    final id = _listenerId;
    if (window != null && id != null) {
      window.removeListener(id);
    }
    _listenerId = null;
    try {
      na.Application.instance.quit(0);
    } catch (e) {
      logger.warn('window', '退出应用失败：$e');
    }
  }
}
