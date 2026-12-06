import 'package:cloudio_mobile/config/api_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resolverStreamUri signs exp and sig matching server HMAC-SHA256', () {
    final now = DateTime.fromMillisecondsSinceEpoch(1800000000 * 1000, isUtc: true);
    final uri = ApiConfig.resolverStreamUri(
      'kJQP7kiw5Fk',
      now: now,
      secret: 'test-secret',
    );

    expect(uri.host, ApiConfig.resolverHost);
    expect(uri.path, '/stream');
    expect(uri.queryParameters['id'], 'kJQP7kiw5Fk');
    expect(uri.queryParameters['exp'], '1800000600');
    expect(
      uri.queryParameters['sig'],
      'pEBWgTVVnYR1hwg887dDbu2sAD9NoJg0kUY7NL5S4D0',
    );
    expect(uri.queryParameters.containsKey('refresh'), isFalse);
  });

  test('resolverStreamUri preserves refresh=1 alongside signature', () {
    final now = DateTime.fromMillisecondsSinceEpoch(1800000000 * 1000, isUtc: true);
    final uri = ApiConfig.resolverStreamUri(
      'kJQP7kiw5Fk',
      refresh: true,
      now: now,
      secret: 'test-secret',
    );

    expect(uri.queryParameters['refresh'], '1');
    expect(
      uri.queryParameters['sig'],
      'pEBWgTVVnYR1hwg887dDbu2sAD9NoJg0kUY7NL5S4D0',
    );
  });

  test('mediaResolveUri targets /mobile/media on resolver host with signature', () {
    final now = DateTime.fromMillisecondsSinceEpoch(1800000000 * 1000, isUtc: true);
    const socialUrl = 'https://www.instagram.com/reel/ABC123/';
    final uri = ApiConfig.mediaResolveUri(
      socialUrl,
      now: now,
      secret: 'test-secret',
    );

    expect(uri.host, ApiConfig.resolverHost);
    expect(uri.path, '/mobile/media');
    expect(uri.queryParameters['url'], socialUrl);
    expect(uri.queryParameters['exp'], '1800000600');
    expect(
      uri.queryParameters['sig'],
      'BEDcw1m_Ej1FuYeVJWvIZbcb6E0klSyzk026unW73FA',
    );
  });
}
