import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../errors.dart';
import 'cloudflared_runtime.dart';

/// Downloads the latest Windows cloudflared build from GitHub Releases.
class CloudflaredDownloader {
  CloudflaredDownloader({
    required this.targetPath,
    required this.runtime,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String targetPath;
  final CloudflaredRuntime runtime;
  final http.Client _client;

  static const _releaseApi = 'https://api.github.com/repos/cloudflare/cloudflared/releases/latest';
  static const _userAgent = 'TunnelDeck';

  /// Downloads to [targetPath]; [onProgress] receives 0..1.
  Future<String?> download({void Function(double progress)? onProgress}) async {
    final metaResponse = await _client.get(
      Uri.parse(_releaseApi),
      headers: const {'Accept': 'application/vnd.github+json', 'User-Agent': _userAgent},
    );
    if (metaResponse.statusCode != 200) {
      throw TunnelException(ErrorCode.downloadHttp, detail: '${metaResponse.statusCode}');
    }
    final meta = jsonDecode(metaResponse.body);
    if (meta is! Map<String, Object?>) {
      throw const TunnelException(ErrorCode.downloadHttp, detail: 'parse');
    }
    final assets = (meta['assets'] as List?)?.whereType<Map>().cast<Map<String, Object?>>() ?? const [];
    final asset = assets.cast<Map<String, Object?>?>().firstWhere(
      (a) => (a?['name'] as String?)?.endsWith('windows-amd64.exe') ?? false,
      orElse: () => null,
    );
    if (asset == null) throw const TunnelException(ErrorCode.downloadAssetMissing);

    final url = Uri.parse(asset['browser_download_url'] as String);
    final expected = asset['size'] is num ? (asset['size'] as num).toInt() : null;
    final response = await _client.send(http.Request('GET', url)..headers['User-Agent'] = _userAgent);
    if (response.statusCode != 200) {
      throw TunnelException(ErrorCode.downloadHttp, detail: '${response.statusCode}');
    }

    final target = File(targetPath);
    await target.parent.create(recursive: true);
    final temp = File('$targetPath.download');
    final sink = temp.openWrite();
    var received = 0;
    try {
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (expected != null && expected > 0) {
          onProgress?.call((received / expected).clamp(0.0, 1.0));
        }
      }
      await sink.flush();
      await sink.close();
    } catch (e) {
      await sink.close();
      if (await temp.exists()) await temp.delete();
      rethrow;
    }

    if (expected != null && received < expected) {
      if (await temp.exists()) await temp.delete();
      throw TunnelException(ErrorCode.downloadIncomplete, detail: '$received / $expected');
    }
    if (await target.exists()) await target.delete();
    await temp.rename(targetPath);
    runtime.invalidate(targetPath);
    onProgress?.call(1);
    return meta['tag_name'] as String?;
  }

  void close() => _client.close();
}
