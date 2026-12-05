class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue:
        'https://gwen-postmycotic-overtrustfully.ngrok-free.dev/api/v1', //  //'http://localhost:3000', 'https://gwen-postmycotic-overtrustfully.ngrok-free.dev/', //'http://localhost:3000', //
  );

  static const Map<String, String> imageHeaders = {
    'ngrok-skip-browser-warning': 'true',
  };

  static bool _isApiOrNgrokHost(Uri uri) {
    final apiHost = Uri.tryParse(baseUrl)?.host;
    return (apiHost != null && apiHost.isNotEmpty && uri.host == apiHost) ||
        uri.host.endsWith('.ngrok-free.dev') ||
        uri.host.endsWith('.ngrok.io');
  }

  /// Normalizes backend-returned image URLs (e.g., upgrades `http://` to
  /// `https://` for ngrok/API hosts to avoid mixed-content and cleartext blocks).
  static String resolveImageUrl(String url) {
    if (url.isEmpty) return url;
    final uri = Uri.tryParse(url);
    if (uri == null) return url;

    if (uri.scheme == 'http' && _isApiOrNgrokHost(uri)) {
      return uri.replace(scheme: 'https').toString();
    }
    return url;
  }

  /// Returns ngrok bypass headers only when loading images from the API/ngrok host.
  static Map<String, String>? imageHeadersFor(String url) {
    if (url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    return _isApiOrNgrokHost(uri) ? imageHeaders : null;
  }
}

// class ApiConfig {
//   static const String directBaseUrl =
//       'https://gwen-postmycotic-overtrustfully.ngrok-free.dev/api/v1';
//
//   static String get baseUrl {
//     if (kIsWeb) {
//       final host = Uri.base.host;
//       // If hosted on Netlify, route requests through Netlify reverse-proxy to bypass CORS/ngrok limits
//       if (host.contains('netlify.app') || (!host.contains('localhost') && host.isNotEmpty)) {
//         return '/api';
//       }
//     }
//     return directBaseUrl;
//   }
// }
