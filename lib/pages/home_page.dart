import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../widgets/salon_image.dart';
import 'login_page.dart';
import 'signup_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _heroImage =
      'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=1200';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Background photo
          const SalonImage(url: _heroImage),

          // 2. Plum gradient over the photo so white text is readable
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.45, 1.0],
                colors: [
                  AppColors.plumDark.withValues(alpha: 0.35),
                  AppColors.plum.withValues(alpha: 0.75),
                  AppColors.plumDark.withValues(alpha: 0.97),
                ],
              ),
            ),
          ),

          // 3. Content on top
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _BrandLogo(),
                          const Spacer(),

                          // Small label
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.peach.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: AppColors.peach.withValues(alpha: 0.6),
                              ),
                            ),
                            child: const Text(
                              'BEAUTY  •  WELLNESS  •  CARE',
                              style: TextStyle(
                                color: AppColors.peach,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Headline
                          const Text(
                            'Glow up,\nyour way.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Manage your salon services, from facials and '
                            'makeup to nails, all in one elegant place.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Photo tiles
                          const Row(
                            children: [
                              Expanded(
                                child: _PhotoTile(
                                  imageUrl:
                                      'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=400',
                                  icon: Icons.face_retouching_natural,
                                  label: 'Facial',
                                  caption: 'Glow & hydrate',
                                ),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: _PhotoTile(
                                  imageUrl:
                                      'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?w=400',
                                  icon: Icons.brush,
                                  label: 'Makeup',
                                  caption: 'Event-ready looks',
                                ),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: _PhotoTile(
                                  imageUrl:
                                      'https://images.unsplash.com/photo-1604654894610-df63bc536371?w=400',
                                  icon: Icons.back_hand,
                                  label: 'Nails',
                                  caption: 'Gel & nail art',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),

                          // Login button (peach = stands out on dark)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.peach,
                              foregroundColor: AppColors.plumDark,
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const LoginPage()),
                            ),
                            icon: const Icon(Icons.login),
                            label: const Text('Login'),
                          ),
                          const SizedBox(height: 12),

                          // New account button (white outline)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 52),
                              foregroundColor: Colors.white,
                              side: const BorderSide(
                                  color: Colors.white70, width: 1.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const SignUpPage()),
                            ),
                            icon: const Icon(Icons.person_add_alt_1),
                            label: const Text('New User Account'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Logo badge (top left) ----------
class _BrandLogo extends StatelessWidget {
  const _BrandLogo();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.peach,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.spa, color: AppColors.plumDark),
        ),
        const SizedBox(width: 10),
        const Text(
          'GlowUp Studio',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// ---------- Photo tile ----------
class _PhotoTile extends StatelessWidget {
  final String imageUrl;
  final IconData icon;
  final String label;
  final String caption;

  const _PhotoTile({
    required this.imageUrl,
    required this.icon,
    required this.label,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Photo
            SalonImage(url: imageUrl),

            // 2. Dark fade at the bottom so the text is readable
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.plumDark.withValues(alpha: 0.9),
                  ],
                ),
              ),
            ),

            // 3. Thin white border
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                ),
              ),
            ),

            // 4. Icon badge (top left)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.peach,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: AppColors.plumDark),
              ),
            ),

            // 5. Name + caption (bottom)
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}