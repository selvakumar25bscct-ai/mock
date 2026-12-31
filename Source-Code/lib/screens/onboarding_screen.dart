import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../widgets/app_buttons.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

/// Simple 3-step onboarding built with reusable StraySpark UI components.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _slides = [
    _OnboardingSlide(
      icon: Icons.pets,
      title: 'Care for Every Feeding Point',
      description:
          'Keep feeding locations, schedules, and stock levels organized in one friendly place.',
    ),
    _OnboardingSlide(
      icon: Icons.volunteer_activism_outlined,
      title: 'Coordinate Volunteers & Duties',
      description:
          'Claim daily feeding duties, log completed visits, and avoid missed rounds.',
    ),
    _OnboardingSlide(
      icon: Icons.offline_pin_outlined,
      title: 'Local-First & Always Ready',
      description:
          'Everything stays saved offline on your device with quick JSON backup and restore.',
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      widget.onComplete();
    }
  }

  void _goBack() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spaceXl),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: widget.onComplete,
                  child: const Text('Skip'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            slide.icon,
                            size: 54,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: AppTokens.spaceXl),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppTokens.spaceMd),
                        Text(
                          slide.description,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: AppTokens.spaceXs),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? colors.primary : colors.outlineVariant,
                      borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppTokens.spaceXl),
              Row(
                children: [
                  if (_currentPage > 0) ...[
                    Expanded(
                      child: AppSecondaryButton(
                        label: 'Back',
                        icon: Icons.arrow_back,
                        onPressed: _goBack,
                      ),
                    ),
                    const SizedBox(width: AppTokens.spaceMd),
                  ],
                  Expanded(
                    child: AppPrimaryButton(
                      label: isLastPage ? 'Get started' : 'Next',
                      icon: isLastPage ? Icons.check : Icons.arrow_forward,
                      onPressed: _goNext,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
