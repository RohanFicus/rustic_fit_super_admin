import 'package:flutter_test/flutter_test.dart';
import 'package:ruscfit_super_admin/services/config.dart';
import 'package:ruscfit_super_admin/widgets/app_network_image.dart';

void main() {
  group('ApiConfig image URL resolution', () {
    test('upgrades http to https for ngrok-free.dev hosts', () {
      const input =
          'http://gwen-postmycotic-overtrustfully.ngrok-free.dev/uploads/product/be41194e-1352-4b57-8c30-2540bfbf6790.png';
      const expected =
          'https://gwen-postmycotic-overtrustfully.ngrok-free.dev/uploads/product/be41194e-1352-4b57-8c30-2540bfbf6790.png';

      expect(ApiConfig.resolveImageUrl(input), expected);
    });

    test('preserves already-https ngrok URLs', () {
      const input =
          'https://gwen-postmycotic-overtrustfully.ngrok-free.dev/uploads/product/test.png';

      expect(ApiConfig.resolveImageUrl(input), input);
    });

    test('preserves http for unrelated third-party hosts', () {
      const input = 'http://example.com/uploads/test.png';

      expect(ApiConfig.resolveImageUrl(input), input);
    });

    test('handles empty and malformed strings safely', () {
      expect(ApiConfig.resolveImageUrl(''), '');
      expect(ApiConfig.resolveImageUrl('not a valid :: url'), 'not a valid :: url');
    });
  });

  group('ApiConfig image headers', () {
    test('returns ngrok bypass header for ngrok/API hosts', () {
      const url =
          'https://gwen-postmycotic-overtrustfully.ngrok-free.dev/uploads/product/test.png';

      expect(
        ApiConfig.imageHeadersFor(url),
        const {'ngrok-skip-browser-warning': 'true'},
      );
    });

    test('returns null for non-ngrok third-party hosts', () {
      const url = 'https://xyz.supabase.co/storage/v1/object/public/banners/1.png';

      expect(ApiConfig.imageHeadersFor(url), isNull);
    });

    test('appNetworkImageProvider resolves URL and attaches headers', () {
      const rawUrl =
          'http://gwen-postmycotic-overtrustfully.ngrok-free.dev/uploads/product/test.png';
      final provider = appNetworkImageProvider(rawUrl);

      expect(
        provider.url,
        'https://gwen-postmycotic-overtrustfully.ngrok-free.dev/uploads/product/test.png',
      );
      expect(provider.headers, const {'ngrok-skip-browser-warning': 'true'});
    });
  });
}
