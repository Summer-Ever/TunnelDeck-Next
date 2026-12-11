import 'dart:async';

/// Result of a one-shot CLI invocation.
class CliResult {
  const CliResult(this.exitCode, this.output);

  final int exitCode;
  final String output;

  bool get ok => exitCode == 0;

  @override
  String toString() => 'CliResult($exitCode, ${output.length} chars)';
}

/// A long-running tunnel child process.
abstract class TunnelProcessHandle {
  int get pid;
  Future<void> kill();
}

/// Abstraction over OS process interaction so business logic is testable
/// without spawning real processes.
abstract class ProcessGateway {
  /// Runs a command to completion with a timeout. Never throws for
  /// non-zero exits; timeouts yield exit code -1.
  Future<CliResult> run(List<String> command, {Duration timeout = const Duration(seconds: 15)});

  /// PIDs of short-lived helper processes (probes like `tunnel list` /
  /// `--version`) currently spawned through [run]. They are app-owned and must
  /// not be reported as external cloudflared processes.
  Set<int> get helperPids;

  /// Starts the tunnel process and streams output lines to [onLine].
  /// [onExit] fires exactly once when the process finishes.
  Future<TunnelProcessHandle> startTunnel({
    required String executable,
    required List<String> arguments,
    required String logPath,
    required void Function(String line) onLine,
    required void Function(int exitCode) onExit,
  });

  /// Terminates the process tree rooted at [pid].
  Future<void> killTree(int pid);

  /// Lists PIDs of every `cloudflared.exe` on the machine.
  Future<List<int>> listCloudflaredPids();

  /// Starts a detached, fire-and-forget process (explorer, uninstall script).
  Future<void> startDetached(List<String> command);
}
