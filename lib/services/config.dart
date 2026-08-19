class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue:
        'https://gwen-postmycotic-overtrustfully.ngrok-free.dev/api/v1', //  //'http://localhost:3000', 'https://gwen-postmycotic-overtrustfully.ngrok-free.dev/', //'http://localhost:3000', //
  );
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
