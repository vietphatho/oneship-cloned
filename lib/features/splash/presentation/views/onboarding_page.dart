// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_indicator.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_bloc.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_event.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_state.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int currentIndex = 0;
  late final PageController _pageController;
  double _page = 0.0;

  List<Onboarding> onboardings = [
    Onboarding(
      title: "slogan_main".tr(),
      description: "slogan_sub".tr(),
      imagePath: ImagePath.onboarding_1,
    ),
    Onboarding(
      title: "feature_smart_order".tr(),
      description: "feature_smart_order_desc".tr(),
      imagePath: ImagePath.onboarding_2,
    ),
    Onboarding(
      title: "feature_navigation".tr(),
      description: "feature_routing".tr(),
      imagePath: ImagePath.onboarding_3,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: currentIndex,
    )..addListener(() {
      // keep small rebuilds to animate image scale/opacity
      final p =
          _pageController.hasClients ? (_pageController.page ?? _page) : _page;
      if (p != _page) {
        setState(() {
          _page = p;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.removeListener(() {});
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = AppDimensions.getSize(context);
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.largeSpacing,
                  ),
                  child: _Logo(),
                ),
                SizedBox(
                  width: size.width,
                  height: size.height / 2,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: onboardings.length,
                    onPageChanged: (index) {
                      setState(() {
                        currentIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final delta = (index - _page).abs().clamp(0.0, 1.0);
                      final scale = 1.0 - (delta * 0.12); // small scale effect
                      final opacity = (1.0 - delta).clamp(0.0, 1.0);

                      return Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: opacity,
                          child: Image.asset(onboardings[index].imagePath),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            Positioned(
              bottom: 0,
              child: Container(
                padding: AppDimensions.largePaddingAll,
                decoration: const BoxDecoration(
                  color: AppColors.blue950,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                width: size.width,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: List.generate(onboardings.length, (index) {
                        final pos = index - _page;
                        final opacity = (1.0 - pos.abs()).clamp(0.0, 1.0);
                        // slide distance (positive -> move down, negative -> move up)
                        final dy = pos * 24.0;
                        return IgnorePointer(
                          ignoring: true,
                          child: Opacity(
                            opacity: opacity,
                            child: Transform.translate(
                              offset: Offset(0, dy),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CustomText(
                                    textAlign: TextAlign.center,
                                    text: onboardings[index].title,
                                    bold: true,
                                    color: Colors.white,
                                    size: TextSize.h3,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppDimensions.xSmallSpacing,
                                    ),
                                    child: CustomText(
                                      textAlign: TextAlign.center,
                                      text: onboardings[index].description,
                                      color: AppColors.neutral3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    CustomIndicator(
                      currentIndex: currentIndex,
                      length: onboardings.length - 1,
                    ),
                    AppSpacing.vertical(size.height * 0.08),
                    GestureDetector(
                      onTap: () {
                        if (currentIndex >= onboardings.length - 1) {
                          getIt<SplashBloc>().add(const SetOnboardingEvent());
                          Navigator.pushReplacementNamed(
                            context,
                            PathRoutes.loginPage,
                          );
                        } else {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: AppColors.appColor,
                        ),
                        width: size.width,
                        child: const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({super.key});

  @override
  Widget build(BuildContext context) {
    final size = AppDimensions.getSize(context);
    final SplashBloc _splashBloc = getIt.get();

    return BlocBuilder<SplashBloc, SplashState>(
      bloc: _splashBloc,
      builder: (context, state) {
        return state.logoFilePath.isEmpty
            ? Image.asset(ImagePath.logo, width: size.width / 1.5)
            : Image.file(File(state.logoFilePath), width: size.width / 1.5);
      },
    );
  }
}

class Onboarding {
  final String title;
  final String description;
  final String imagePath;
  const Onboarding({
    required this.title,
    required this.description,
    required this.imagePath,
  });
}
