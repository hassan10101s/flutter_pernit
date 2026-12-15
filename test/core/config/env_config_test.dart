import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/config/env_config.dart';

void main() {
  group('EnvConfig.resolveMediaUrl', () {
    const config = EnvConfig.instance;

    test('resolves a server media path against the API origin', () {
      expect(
        config.resolveMediaUrl(
          '/media/weights/receipt.webp',
          baseUrl: 'https://pernit.test',
        ),
        'https://pernit.test/media/weights/receipt.webp',
      );
      expect(
        config.resolveMediaUrl(
          '/media/weights/receipt.webp',
          baseUrl: 'https://pernit.test/api',
        ),
        'https://pernit.test/media/weights/receipt.webp',
      );
    });

    test('passes absolute URLs and empty values through', () {
      expect(
        config.resolveMediaUrl(
          'https://cdn.test/x.webp',
          baseUrl: 'https://pernit.test',
        ),
        'https://cdn.test/x.webp',
      );
      expect(config.resolveMediaUrl(''), '');
      expect(config.resolveMediaUrl(null), '');
    });

    test('falls back to the raw path without a base URL', () {
      expect(
        config.resolveMediaUrl('/media/x.webp', baseUrl: ''),
        '/media/x.webp',
      );
    });
  });
}
