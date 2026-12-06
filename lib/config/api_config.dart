import 'dart:convert';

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

  // Obfuscated default fallback endpoints
  static const String _obfuscatedResolver =
      'cmVzb2x2ZXIuY2xvdWRpb2xhYnMubXkuaWQ=';
  static const String _obfuscatedMediaResolver =
      'dGlrdG9rLmNsb3VkaW9sYWJzLm15Lmlk';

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
    return _defaultMediaResolverHost;
  }

  static final String _defaultResolverHost =
      utf8.decode(base64.decode(_obfuscatedResolver));
  static final String _defaultMediaResolverHost =
      utf8.decode(base64.decode(_obfuscatedMediaResolver));

  static bool isResolverHost(String host) => host == resolverHost;
  static bool isMediaResolverHost(String host) => host == mediaResolverHost;

  static Uri resolverStreamUri(String videoId, {bool refresh = false}) {
    return Uri.https(resolverHost, '/stream', {
      'id': videoId,
      if (refresh) 'refresh': '1',
    });
  }

  static Uri mediaResolveUri(String url) {
    return Uri.https(mediaResolverHost, '/resolve', {
      'url': url,
    });
  }
}
