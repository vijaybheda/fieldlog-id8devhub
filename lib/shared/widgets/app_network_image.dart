import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/core/constants/app_icons.dart';
import 'package:field_log/shared/widgets/app_icon.dart';

/// Cached network image wrapper (for future shop-photo stretch).
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return FastCachedImage(
      url: url,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) =>
          const AppIcon(icon: AppIcons.alert, size: 32),
    );
  }
}
