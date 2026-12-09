import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/translations.dart';
import '../../domain/providers/onboarding_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const _pageCount = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pageCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    await completeOnboarding();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);

    final pages = [
      _PageData(
        title: s.onboardingTitle1,
        description: s.onboardingDesc1,
        illustration: const _OnboardingIllustration(
          mainIcon: Icons.storefront_rounded,
          primaryColor: Color(0xFFB8941F),
          secondaryColor: Color(0xFFC8A951),
          topRightIcon: Icons.local_fire_department_rounded,
          topRightColor: Color(0xFFEF6C00),
          bottomLeftIcon: Icons.restaurant_rounded,
          bottomLeftColor: Color(0xFF2E7D32),
          extraIcon: Icons.cake_rounded,
          extraColor: Color(0xFFAD1457),
        ),
      ),
      _PageData(
        title: s.onboardingTitle2,
        description: s.onboardingDesc2,
        illustration: const _OnboardingIllustration(
          mainIcon: Icons.calculate_rounded,
          primaryColor: Color(0xFF00897B),
          secondaryColor: Color(0xFF26A69A),
          topRightIcon: Icons.trending_up_rounded,
          topRightColor: Color(0xFFF57C00),
          bottomLeftIcon: Icons.attach_money_rounded,
          bottomLeftColor: Color(0xFF1565C0),
          extraIcon: Icons.receipt_long_rounded,
          extraColor: Color(0xFF6A1B9A),
        ),
      ),
      _PageData(
        title: s.onboardingTitle3,
        description: s.onboardingDesc3,
        illustration: const _OnboardingIllustration(
          mainIcon: Icons.bar_chart_rounded,
          primaryColor: Color(0xFF1565C0),
          secondaryColor: Color(0xFF42A5F5),
          topRightIcon: Icons.point_of_sale_rounded,
          topRightColor: Color(0xFFEF6C00),
          bottomLeftIcon: Icons.inventory_2_rounded,
          bottomLeftColor: Color(0xFF2E7D32),
          extraIcon: Icons.notifications_active_rounded,
          extraColor: Color(0xFFAD1457),
        ),
      ),
    ];

    final isDark = theme.brightness == Brightness.dark;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;
    final isLast = _currentPage == _pageCount - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress + "O'tkazib yuborish" — doim ko'rinib turadi.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
              child: Row(
                children: [
                  Expanded(child: _buildProgress()),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primary.withValues(
                        alpha: 0.08,
                      ),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: Text(
                      s.skip,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pageCount,
                itemBuilder: (context, index) {
                  final page = pages[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(28, 24, 28, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: SizedBox(
                            width: 220,
                            height: 220,
                            child: FittedBox(child: page.illustration),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          page.title,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          page.description,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: secondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        for (final point in ['a', 'b', 'c'])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    s.onboardingPoint(index + 1, point),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Row(
                      key: ValueKey(isLast),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isLast ? s.getStarted : s.next,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          isLast
                              ? Icons.rocket_launch_rounded
                              : Icons.arrow_forward_rounded,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Hikoyalar (stories) uslubidagi 3 bo'lakli progress.
  Widget _buildProgress() {
    return Row(
      children: List.generate(_pageCount, (index) {
        final done = index <= _currentPage;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            margin: EdgeInsets.only(right: index < _pageCount - 1 ? 6 : 0),
            height: 5,
            decoration: BoxDecoration(
              color: done
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );
      }),
    );
  }
}

class _PageData {
  final String title;
  final String description;
  final Widget illustration;

  const _PageData({
    required this.title,
    required this.description,
    required this.illustration,
  });
}

class _OnboardingIllustration extends StatelessWidget {
  final IconData mainIcon;
  final Color primaryColor;
  final Color secondaryColor;
  final IconData topRightIcon;
  final Color topRightColor;
  final IconData bottomLeftIcon;
  final Color bottomLeftColor;
  final IconData? extraIcon;
  final Color? extraColor;

  const _OnboardingIllustration({
    required this.mainIcon,
    required this.primaryColor,
    required this.secondaryColor,
    required this.topRightIcon,
    required this.topRightColor,
    required this.bottomLeftIcon,
    required this.bottomLeftColor,
    this.extraIcon,
    this.extraColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primaryColor.withValues(alpha: 0.08),
            ),
          ),
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryColor, secondaryColor],
              ),
              borderRadius: BorderRadius.circular(48),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withValues(alpha: 0.3),
                  blurRadius: 32,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Icon(mainIcon, size: 72, color: Colors.white),
          ),
          Positioned(
            top: 18,
            right: 22,
            child: _FloatingBubble(icon: topRightIcon, color: topRightColor),
          ),
          Positioned(
            bottom: 22,
            left: 18,
            child: _FloatingBubble(
              icon: bottomLeftIcon,
              color: bottomLeftColor,
            ),
          ),
          if (extraIcon != null && extraColor != null)
            Positioned(
              bottom: 28,
              right: 16,
              child: _FloatingBubble(
                icon: extraIcon!,
                color: extraColor!,
                size: 40,
                iconSize: 18,
              ),
            ),
          Positioned(
            top: 55,
            left: 15,
            child: _AccentDot(color: primaryColor, size: 14),
          ),
          Positioned(
            bottom: 72,
            right: 12,
            child: _AccentDot(color: secondaryColor, size: 10),
          ),
          Positioned(
            top: 30,
            left: 55,
            child: _AccentDot(color: secondaryColor, size: 8),
          ),
        ],
      ),
    );
  }
}

class _FloatingBubble extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;

  const _FloatingBubble({
    required this.icon,
    required this.color,
    this.size = 48,
    this.iconSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: iconSize),
    );
  }
}

class _AccentDot extends StatelessWidget {
  final Color color;
  final double size;

  const _AccentDot({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.4),
        shape: BoxShape.circle,
      ),
    );
  }
}
