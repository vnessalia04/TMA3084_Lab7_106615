import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class SalonImage extends StatelessWidget {
  final String url;
  final double? height;
  final double? width;
  final BorderRadius borderRadius;

  const SalonImage({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.borderRadius = BorderRadius.zero,
  });

  Widget _placeholder({bool loading = false}) {
    return Container(
      height: height,
      width: width,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.plum, AppColors.plumDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: loading
            ? const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  color: Colors.white70,
                  strokeWidth: 2.5,
                ),
              )
            : const Icon(Icons.spa, size: 48, color: Colors.white70),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.network(
        url,
        height: height,
        width: width,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _placeholder(loading: true);
        },
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      ),
    );
  }
}