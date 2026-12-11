import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'process_gateway.dart';

/// Real [ProcessGateway] backed by dart:io and Windows system commands.
class SystemProcessGateway implements ProcessGateway {
  final Set<int> _helperPids = {};

  @override
  Set<int> get helperPids => Set.unmodifiable(_helperPids);

  @override
  Future<CliResult> run(List<String> command, {Duration timeout = const Duration(seconds: 15)}) async {
    if (command.isEmpty) return const CliResult(-3, '空命令');
    Process process;
    try {
      process = await Process.start(command.first, command.sublist(1), runInShell: false);
    } on ProcessException catch (e) {
      return CliResult(-2, '${e.message} ${e.errorCode}');
    } catch (e) {
      return CliResult(-3, '$e');
    }
    _helperPids.add(process.pid);

    final out = StringBuffer();
    final done = Completer<int>();
    process.stdout.transform(utf8.decoder).listen(out.write);
    process.stderr.transform(utf8.decoder).listen(out.write);
    unawaited(process.exitCode.then((code) {
      if (!done.isCompleted) done.complete(code);
    }));

    try {
      final code = await done.future.timeout(timeout);
      return CliResult(code, out.toString());
    } on TimeoutException {
      try {
        process.kill();
      } catch (_) {}
      return CliResult(-1, '${out.toString()}\n(超时)');
    } finally {
      _helperPids.remove(process.pid);
    }
  }

  @override
  Future<TunnelProcessHandle> startTunnel({
    required String executable,
    required List<String> arguments,
    required String logPath,
    required void Function(String line) onLine,
    required void Function(int exitCode) onExit,
  }) async {
    final logFile = File(logPath);
    await logFile.parent.create(recursive: true);
    final sink = logFile.openWrite(mode: FileMode.append);

    final process = await Process.start(executable, arguments, runInShell: false);

    void pipe(Stream<List<int>> stream) {
      stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
            (line) {
              try {
                sink.writeln(line);
              } catch (_) {}
              onLine(line);
            },
            onError: (_) {},
            cancelOnError: false,
          );
    }

    pipe(process.stdout);
    pipe(process.stderr);

    unawaited(process.exitCode.then((code) {
      try {
        sink.flush().whenComplete(sink.close);
      } catch (_) {
        try {
          sink.close();
        } catch (_) {}
      }
      onExit(code);
    }));

    return _IoHandle(process);
  }

  @override
  Future<void> killTree(int pid) async {
    await run(['taskkill.exe', '/PID', '$pid', '/T', '/F'], timeout: const Duration(seconds: 15));
  }

  @override
  Future<List<int>> listCloudflaredPids() async {
    final result = await run(
      ['tasklist.exe', '/FI', 'IMAGENAME eq cloudflared.exe', '/FO', 'CSV', '/NH'],
      timeout: const Duration(seconds: 15),
    );
    if (result.exitCode != 0) return [];
    final pids = <int>[];
    for (final line in const LineSplitter().convert(result.output)) {
      final fields = line.split('","');
      if (fields.length < 2) continue;
      final pid = int.tryParse(fields[1].replaceAll('"', '').trim());
      if (pid != null) pids.add(pid);
    }
    return pids;
  }

  @override
  Future<void> startDetached(List<String> command) async {
    if (command.isEmpty) return;
    await Process.start(
      command.first,
      command.sublist(1),
      runInShell: false,
      mode: ProcessStartMode.detached,
    );
  }
}

class _IoHandle implements TunnelProcessHandle {
  _IoHandle(this._process);
  final Process _process;

  @override
  int get pid => _process.pid;

  @override
  Future<void> kill() async {
    try {
      _process.kill();
    } catch (_) {}
  }
}
