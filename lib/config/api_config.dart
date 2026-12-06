import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Application API configuration.
///
/// Supports runtime overrides via compile-time `--dart-define` or
/// `--dart-define-from-file=.env`. Default endpoints are obfuscated
/// so plain-text domains are not exposed in decompiled binaries.
abstract class ApiConfig {
  static const String _envResolverHost =
      String.fromEnvironment('CLOUDIO_RESOLVER_HOST');
  static const String _envMediaResolverHost =
      String.fromEnvironment('CLOUDIO_MEDIA_RESOLVER_HOST');
  static const String _envStreamSecret =
      String.fromEnvironment('CLOUDIO_STREAM_SECRET');
  static const int _envStreamTokenTtl =
      int.fromEnvironment('CLOUDIO_STREAM_TOKEN_TTL', defaultValue: 600);

  // Obfuscated default fallback endpoint
  static const String _obfuscatedResolver =
      'cmVzb2x2ZXIuY2xvdWRpb2xhYnMubXkuaWQ=';

  static String get resolverHost {
    if (_envResolverHost.isNotEmpty) {
      return _envResolverHost;
    }
    return _defaultResolverHost;
  }

  static String get mediaResolverHost {
    if (_envMediaResolverHost.isNotEmpty) {
      return _envMediaResolverHost;
    }
    return resolverHost;
  }

  static bool get hasStreamSecret => _envStreamSecret.trim().isNotEmpty;

  static int get streamTokenTtlSeconds => _envStreamTokenTtl.clamp(60, 600);

  static final String _defaultResolverHost =
      utf8.decode(base64.decode(_obfuscatedResolver));

  static bool isResolverHost(String host) => host == resolverHost;
  static bool isMediaResolverHost(String host) =>
      host == mediaResolverHost || host == resolverHost;

  /// Generates an unpadded base64url HMAC-SHA256 token matching the resolver's
  /// `generate_stream_token(payload, expires)` format (`<payload>:<expires>`).
  static String signToken(
    String payload,
    int expires, {
    String? secret,
  }) {
    final key = (secret ?? _envStreamSecret).trim();
    final hmac = Hmac(sha256, utf8.encode(key));
    final digest = hmac.convert(utf8.encode('$payload:$expires'));
    return base64Url.encode(digest.bytes).replaceAll('=', '');
  }

  static Uri resolverStreamUri(
    String videoId, {
    bool refresh = false,
    DateTime? now,
    String? secret,
  }) {
    final key = (secret ?? _envStreamSecret).trim();
    final params = <String, String>{
      'id': videoId,
      if (refresh) 'refresh': '1',
    };
    if (key.isNotEmpty) {
      final nowSeconds =
          (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
      final expires = nowSeconds + streamTokenTtlSeconds;
      params['exp'] = '$expires';
      params['sig'] = signToken(videoId, expires, secret: key);
    }
    return Uri.https(resolverHost, '/stream', params);
  }

  static Uri mediaResolveUri(
    String url, {
    DateTime? now,
    String? secret,
  }) {
    if (_envMediaResolverHost.isNotEmpty) {
      return Uri.https(_envMediaResolverHost, '/resolve', {
        'url': url,
      });
    }
    final key = (secret ?? _envStreamSecret).trim();
    final params = <String, String>{
      'url': url,
    };
    if (key.isNotEmpty) {
      final nowSeconds =
          (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
      final expires = nowSeconds + streamTokenTtlSeconds;
      params['exp'] = '$expires';
      params['sig'] = signToken('media:$url', expires, secret: key);
    }
    return Uri.https(resolverHost, '/mobile/media', params);
  }
}
