import 'package:flutter/material.dart';

import '../services/config.dart';

/// Returns a [NetworkImage] with normalized URL and ngrok headers when needed.
NetworkImage appNetworkImageProvider(String url) {
  final resolvedUrl = ApiConfig.resolveImageUrl(url);
  return NetworkImage(
    resolvedUrl,
    headers: ApiConfig.imageHeadersFor(resolvedUrl),
  );
}

/// Reusable network image widget that normalizes ngrok/API URLs and attaches
/// required headers while rendering a fallback on error.
class AppNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? errorWidget;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = ApiConfig.resolveImageUrl(imageUrl);
    return Image.network(
      resolvedUrl,
      width: width,
      height: height,
      fit: fit,
      headers: ApiConfig.imageHeadersFor(resolvedUrl),
      errorBuilder: (context, error, stackTrace) {
        return errorWidget ??
            const Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                color: Colors.grey,
              ),
            );
      },
    );
  }
}
