import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class PageIndicator extends StatelessWidget {
  final PageController controller;
  final int countPages;

  const PageIndicator({
    super.key,
    required this.controller,
    required this.countPages,
  });

  @override
  Widget build(BuildContext context) {
    return SmoothPageIndicator(
      controller: controller,
      count: countPages,
      effect: const ExpandingDotsEffect(
        activeDotColor: Color(0xFF58ED62),
        dotColor: Colors.grey,
        dotHeight: 10,
        dotWidth: 10,
        expansionFactor: 3,
      ),
    );  
  }
}