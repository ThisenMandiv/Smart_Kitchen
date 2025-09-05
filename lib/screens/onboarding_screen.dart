import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    if (mounted) Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildPage('Welcome', 'Manage your kitchen like a pro', 'assets/bar-loader.json'),
      _buildPage('Track Stock', 'Real-time stock in/out and adjustments', 'assets/empty.json'),
      _buildPage('Reports', 'Daily issuance and weekly summaries', 'assets/success.json'),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: pages,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () { _finish(); },
                    child: const Text('Skip'),
                  ),
                  Row(
                    children: List.generate(pages.length, (i) => _dot(i == _index)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_index == pages.length - 1) { _finish(); return; }
                      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                    },
                    child: Text(_index == pages.length - 1 ? 'Start' : 'Next'),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _dot(bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: active ? 20 : 8,
      decoration: BoxDecoration(
        color: active ? Colors.redAccent : Colors.white24,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildPage(String title, String subtitle, String asset) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          Expanded(child: Lottie.asset(asset, repeat: true)),
          Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}


