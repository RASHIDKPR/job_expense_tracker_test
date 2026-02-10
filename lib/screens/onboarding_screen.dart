import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/expense_provider.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  final TextEditingController incomeController = TextEditingController(
    text: '550',
  );

  int index = 0;

  Future<void> _finishOnboarding() async {
    final income = double.tryParse(incomeController.text) ?? 550;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);

    await Provider.of<ExpenseProvider>(
      context,
      listen: false,
    ).setDailyIncome(income);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    incomeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => index = i),
              children: [
                _page(
                  icon: Icons.work_outline,
                  title: 'Track Daily Job Income',
                  text:
                      'Add your daily job income and track expenses day by day.',
                ),
                _page(
                  icon: Icons.bar_chart,
                  title: 'Understand Profit & Loss',
                  text: 'Know how much you save or lose every single day.',
                ),
                _incomePage(),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: index == 2
                    ? _finishOnboarding
                    : () => _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      ),
                child: Text(index == 2 ? 'Get Started' : 'Next'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _page({
    required IconData icon,
    required String title,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 100),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: const TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _incomePage() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.currency_rupee, size: 100),
          const SizedBox(height: 24),
          const Text(
            'Your Daily Income',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            'You can change this anytime later.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: incomeController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Daily Income (₹)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
