import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/custom_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      'title': 'Drive with Pride',
      'subtitle': 'Join the Trego fleet and become a premium driver partner today.',
      'image': 'assets/images/onboarding/on1.png',
    },
    {
      'title': 'Smart Navigation',
      'subtitle': 'Integrated map intelligence to get you to your destination faster.',
      'image': 'assets/images/onboarding/on2.png',
    },
    {
      'title': 'Earn & Grow',
      'subtitle': 'Deliver smiles and watch your daily earnings grow seamlessly.',
      'image': 'assets/images/onboarding/on3.png',
    },
    {
      'title': 'Stay Supported',
      'subtitle': '24/7 driver support and comprehensive trip security.',
      'image': 'assets/images/onboarding/on4.png',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _onboardingData.length,
            itemBuilder: (context, index) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      _onboardingData[index]['image']!,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: MediaQuery.of(context).size.height * 0.5,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.8),
                            Colors.black,
                          ],
                          stops: const [0.0, 0.6, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm, right: AppSpacing.md),
                child: CustomButton.text(
                  text: 'Skip',
                  isFullWidth: false,
                  onPressed: () => context.go('/login'),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _onboardingData[_currentPage]['title']!,
                      style: AppTypography.displaySmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    ).animate(key: ValueKey(_currentPage)).fade().slideX(begin: 0.2, end: 0),
                    AppSpacing.gapMD,
                    Text(
                      _onboardingData[_currentPage]['subtitle']!,
                      style: AppTypography.bodyLarge.copyWith(color: Colors.white70),
                    ).animate(key: ValueKey('sub_$_currentPage')).fade(delay: 200.ms).slideX(begin: 0.2, end: 0),
                    AppSpacing.gapXXL,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: List.generate(
                            _onboardingData.length,
                            (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.only(right: AppSpacing.xs),
                              height: 6,
                              width: _currentPage == index ? 24 : 8,
                              decoration: BoxDecoration(
                                color: _currentPage == index ? AppColors.primary : Colors.white24,
                                borderRadius: BorderRadius.circular(AppSpacing.radiusXS),
                              ),
                            ),
                          ),
                        ),
                        CustomButton.primary(
                          text: _currentPage == _onboardingData.length - 1 ? 'Get Started' : 'Next',
                          isFullWidth: false,
                          onPressed: () {
                            if (_currentPage == _onboardingData.length - 1) {
                              context.go('/login');
                            } else {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.ease,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
