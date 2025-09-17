import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/screens/sign_in_screen.dart';
import '../../../mainnav/mainnav_screen.dart';
import '../../../salon_owner/presentation/screens/salon_selection_screen.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';
import '../../../onboarding/onboarding_screen.dart';
import '../../../../core/services/secure_storage_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _loadingController;
  
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoOpacityAnimation;
  late Animation<Offset> _textSlideAnimation;
  late Animation<double> _textOpacityAnimation;
  late Animation<double> _loadingOpacityAnimation;

  int _currentSpinnerIndex = 0;
  final List<Widget> _spinners = [
    SpinKitWave(color: Colors.purple, size: 50.0, itemCount: 5),
    SpinKitFadingCircle(color: Colors.purple, size: 50.0),
    SpinKitDoubleBounce(color: Colors.purple, size: 50.0),
    SpinKitPulse(color: Colors.purple, size: 50.0),
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimationSequence();
  }

  void _initializeAnimations() {
    // Logo animations
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _logoScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
    ));
    
    _logoOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeInOut),
    ));

    // Text animations
    _textController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _textSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
    ));
    
    _textOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeInOut),
    ));

    // Loading animation
    _loadingController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _loadingOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _loadingController,
      curve: Curves.easeInOut,
    ));
  }

  void _startAnimationSequence() async {
    // Start logo animation
    await _logoController.forward();
    
    // Wait a bit then start text animation
    await Future.delayed(const Duration(milliseconds: 300));
    await _textController.forward();
    
    // Wait a bit then start loading animation
    await Future.delayed(const Duration(milliseconds: 200));
    await _loadingController.forward();
    
    // Precache commonly used images to avoid jank later
    try {
      final logo = const AssetImage('assets/logo.png');
      await precacheImage(logo, context);
    } catch (_) {}
    
    // Wait for total animation time then check auth
    await Future.delayed(const Duration(milliseconds: 1000));
    if (mounted) {
      _checkAuthAndNavigate();
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthAndNavigate() async {
    if (!mounted) return;
    
    try {
      // First, check if onboarding has been completed
      final isOnboardingCompleted = await SecureStorageService.isOnboardingCompleted();
      
      if (!isOnboardingCompleted) {
        // Show onboarding for new users
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          );
        }
        return;
      }
      
      // Check and restore authentication from stored tokens
      final isAuthenticated = await ref.read(authProvider.notifier).checkAndRestoreAuth();
      
      if (isAuthenticated) {
        // User is authenticated, try to restore their last selected salon
        final lastSelectedSalonId = await SecureStorageService.instance.getLastSelectedSalonId();
        
        if (lastSelectedSalonId != null) {
          // User has a previously selected salon, try to restore it
          try {
            await ref.read(salonOwnerProvider.notifier).loadOwnerSalons();
            
            // Wait a moment for the salon data to load
            await Future.delayed(const Duration(milliseconds: 500));
            
            if (!mounted) return;
            
            final salonOwnerState = ref.read(salonOwnerProvider);
            
            // Try to find and select the last selected salon
            if (salonOwnerState.salonOwner?.salons.isNotEmpty == true) {
              final lastSalon = salonOwnerState.salonOwner!.salons.firstWhere(
                (salon) => salon.id == lastSelectedSalonId,
                orElse: () => salonOwnerState.salonOwner!.salons.first,
              );
              
              // Select the salon and go directly to main app
              await ref.read(salonOwnerProvider.notifier).selectSalon(lastSalon);
              
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const MainNavScreen()),
                );
              }
              return;
            }
          } catch (e) {
            print('Error loading salon data: $e');
            // Continue to fallback logic
          }
        }
        
        // If no last selected salon or it doesn't exist, load salons and check
        try {
          await ref.read(salonOwnerProvider.notifier).loadOwnerSalons();
          
          // Wait a moment for the salon data to load
          await Future.delayed(const Duration(milliseconds: 500));
          
          if (!mounted) return;
          
          final salonOwnerState = ref.read(salonOwnerProvider);
          
          if (salonOwnerState.salonOwner?.salons.isNotEmpty == true) {
            // User has salons, select the first one and go to main app
            final firstSalon = salonOwnerState.salonOwner!.salons.first;
            await ref.read(salonOwnerProvider.notifier).selectSalon(firstSalon);
            
            if (mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const MainNavScreen()),
              );
            }
          } else {
            // User has no salons, show salon selection screen to create first salon
            if (mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const SalonSelectionScreen()),
              );
            }
          }
        } catch (e) {
          print('Error loading salon data: $e');
          // Fallback to salon selection screen
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const SalonSelectionScreen()),
            );
          }
        }
      } else {
        // User is not authenticated, navigate to sign in
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const SignInScreen()),
          );
        }
      }
    } catch (e) {
      print('Error in splash screen navigation: $e');
      // If there's any error, navigate to sign in screen
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const SignInScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo with animations
              AnimatedBuilder(
                animation: _logoController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _logoScaleAnimation.value,
                    child: Opacity(
                      opacity: _logoOpacityAnimation.value,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: theme.primaryColor,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.auto_awesome,
                          size: 60,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              
              // App Name and Tagline with animations
              AnimatedBuilder(
                animation: _textController,
                builder: (context, child) {
                  return SlideTransition(
                    position: _textSlideAnimation,
                    child: Opacity(
                      opacity: _textOpacityAnimation.value,
                      child: Column(
                        children: [
                          // App Name
                          Text(
                            'Hairvana',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // Tagline
                          Text(
                            'Salon Management Made Simple',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.textTheme.titleMedium?.color?.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 48),
              
              // Loading indicator with animation
              AnimatedBuilder(
                animation: _loadingController,
                builder: (context, child) {
                  return Opacity(
                    opacity: _loadingOpacityAnimation.value,
                    child: _spinners[_currentSpinnerIndex],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
} 