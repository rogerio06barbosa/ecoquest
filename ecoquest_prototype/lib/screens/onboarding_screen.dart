import 'package:flutter/material.dart';
import '../widgets/page_indicator.dart';
import '../screens/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key}); 

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  final int _numPages = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: _numPages,
            onPageChanged: (index) async {
              if (index == _numPages - 1) {
                await Future.delayed(const Duration(milliseconds: 200));
                
                if (mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              }
            },
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildStep(context, "Welcome to EcoQuest", "Your sustainable journey starts here");
              } else if (index == 1) {
                return _buildStep(context, "Preserve Nature", "Complete challenges and earn points");
              }
              return const SizedBox.shrink();
            },
          ),

          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: Center(
              child: PageIndicator(
                controller: _pageController, 
                countPages: _numPages, 
              ),
            ),
          ),  
        ],
      ),
    );  
  }

  Widget _buildStep(BuildContext context, String title, String sub) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 20),
        Text(sub),
      ],
    );
  }
}