// lib/screens/splash/splash_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../appcore/providers.dart/app_provider.dart';
import 'splash_viewmodel.dart';

class SplashView extends StatefulWidget {
  const SplashView({Key? key}) : super(key: key);

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  final SplashViewModel _viewModel = SplashViewModel();

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final appProvider = context.read<AppProvider>();
    
    // Load user from storage
    await appProvider.loadUser();
    
    // Wait minimum 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    
    // Navigate based on app state
    if (mounted) {
      await _viewModel.navigate(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/splash.png'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}