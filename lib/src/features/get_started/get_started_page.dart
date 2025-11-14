// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:prepaid/gen/assets.gen.dart';
import 'package:prepaid/src/common/routing/routes.dart';

class CarouselStep {
  final String imageUrl;
  final String title;
  final String description;
  final bool isLast;

  CarouselStep({
    required this.imageUrl,
    required this.title,
    required this.description,
    this.isLast = false,
  });
}

class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final PageController pageController = PageController();
    final carouselSteps = [
      CarouselStep(
        imageUrl: Assets.images.started1.path,
        title: 'Increase your sales',
        description:
            'Start selling prepaid products from your store right now!',
      ),
      CarouselStep(
        imageUrl: Assets.images.started2.path,
        title: 'Worldwide top-ups',
        description:
            'Help your customers connect with their loved ones around the world.',
      ),
      CarouselStep(
        imageUrl: Assets.images.started4.path,
        title: 'Bill payments',
        description:
            'Be the one-stop shop for your customers to pay their bills.',
      ),
      CarouselStep(
        imageUrl: Assets.images.started5.path,
        title: 'Best support',
        description: 'We are here to help you with any questions you may have.',
      ),
      CarouselStep(
        imageUrl: Assets.images.started3.path,
        title: 'Join us now',
        description:
            'And be part of the blackstone family.\nWe are here to help you grow.',
        isLast: true,
      ),
    ];
    return Scaffold(
      body: Center(
        child: SafeArea(
          child: PageView(
            controller: pageController,
            children: [
              for (final step in carouselSteps)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Image.asset(
                        step.imageUrl,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                    Positioned.fill(
                      child: ColoredBox(
                        color: Colors.black.withOpacity(0.6),
                      ),
                    ),
                    Positioned(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            height: 64,
                          ),
                          Text(
                            step.title,
                            style: theme.textTheme.displayMedium
                                ?.copyWith(color: Colors.white),
                          )
                              .animate()
                              .then(delay: 100.milliseconds)
                              .slideY(begin: 0.1, end: 0)
                              .fadeIn(),
                          const SizedBox(
                            height: 8,
                          ),
                          Text(
                            step.description,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge
                                ?.copyWith(color: Colors.white),
                          )
                              .animate()
                              .then(delay: 400.milliseconds)
                              .slideY(begin: 0.1, end: 0)
                              .fadeIn(),
                          const SizedBox(
                            height: 32,
                          ),
                          if (!step.isLast)
                            IconButton(
                              color: Colors.white,
                              style: IconButton.styleFrom(
                                padding: const EdgeInsets.all(16),
                                shape: const CircleBorder(
                                  side: BorderSide(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                              ),
                              iconSize: 60,
                              onPressed: () {
                                pageController.jumpToPage(
                                  pageController.page!.toInt() + 1,
                                );
                              },
                              icon: const Icon(Icons.navigate_next),
                            ).animate().then(delay: 1.seconds).fadeIn()
                          else
                            OutlinedButton(
                              onPressed: () {
                                const HomeRoute().go(context);
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  'Get Started',
                                  style:
                                      theme.textTheme.headlineMedium?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ).animate().then(delay: 1.seconds).fadeIn(),
                        ],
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
