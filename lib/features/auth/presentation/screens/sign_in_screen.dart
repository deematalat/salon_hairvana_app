import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/error_display.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/utils/enhanced_error_handler.dart';
import '../../../../core/exceptions/auth_exceptions.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';
import 'verify_screen.dart';
import 'forgot_password_screen.dart';
import '../../../mainnav/mainnav_screen.dart';
import '../../../salon_owner/presentation/screens/salon_selection_screen.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';
import '../../../../core/services/secure_storage_service.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool obscurePassword = true;
  bool isLoading = false;
  AuthException? currentError;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final responsivePadding = ResponsiveUtils.getResponsivePadding(context);
    final responsiveCardWidth = ResponsiveUtils.getResponsiveCardWidth(context);
    final responsiveFontSize = ResponsiveUtils.getResponsiveFontSize(
      context,
      mobile: 16,
      tablet: 18,
      desktop: 20,
    );
    
    // Show loading indicator
    if (authState.isLoading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
              ),
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
              Text(
                'Signing in...',
                style: TextStyle(
                  fontSize: responsiveFontSize,
                  color: theme.textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: responsivePadding,
            child: Container(
              width: responsiveCardWidth,
              padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, mobile: 24, tablet: 32, desktop: 40)),
              margin: EdgeInsets.symmetric(
                vertical: ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24),
                horizontal: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 12, desktop: 16),
              ),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: ResponsiveUtils.getResponsiveBorderRadius(context),
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withOpacity(0.1),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // App Logo and Title
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: ResponsiveUtils.getResponsiveBorderRadius(context),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.spa,
                            size: ResponsiveUtils.getResponsiveIconSize(context) * 1.5,
                            color: theme.colorScheme.primary,
                          ),
                          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 12, desktop: 16)),
                          Text(
                            'Hairvana',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: ResponsiveUtils.getResponsiveFontSize(context, mobile: 24, tablet: 28, desktop: 32),
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 24, tablet: 32, desktop: 40)),
                    
                    // Welcome Text
                    Text(
                      'Welcome Back',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getResponsiveFontSize(context, mobile: 20, tablet: 24, desktop: 28),
                        color: theme.textTheme.titleLarge?.color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 4, tablet: 6, desktop: 8)),
                    Text(
                      'Sign in to your account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: responsiveFontSize,
                        color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 24, tablet: 32, desktop: 40)),
                    
                    // Email Field
                    CustomTextField(
                      label: 'Email / Phone',
                      hint: 'salon@example.com or +1234567890',
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      isRequired: true,
                      textInputAction: TextInputAction.next,
                      errorText: _getFieldError('email'),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
                    
                    // Password Field
                    CustomTextField(
                      label: 'Password',
                      hint: '********',
                      controller: passwordController,
                      obscureText: obscurePassword,
                      isRequired: true,
                      textInputAction: TextInputAction.done,
                      errorText: _getFieldError('password'),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword ? Icons.visibility_off : Icons.visibility,
                          color: theme.iconTheme.color,
                          size: ResponsiveUtils.getResponsiveIconSize(context) * 0.8,
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 12, desktop: 16)),
                    
                    // Forgot Password Link
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                          );
                        },
                        child: Text(
                          'Forgot Password?',
                          style: TextStyle(
                            fontSize: ResponsiveUtils.getResponsiveFontSize(context, mobile: 14, tablet: 16, desktop: 18),
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
                    
                    // Error Display
                    if (currentError != null)
                      ErrorDisplay(
                        error: currentError!,
                        onRetry: () {
                          setState(() {
                            currentError = null;
                          });
                          _handleSignIn();
                        },
                        onDismiss: () {
                          setState(() {
                            currentError = null;
                          });
                        },
                      ),
                    
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
                    
                    // Sign In Button
                    GradientButton(
                      text: 'Sign In',
                      isLoading: isLoading,
                      onPressed: _handleSignIn,
                      icon: Icons.login,
                    ),
                    
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
                    
                    // Register Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Don\'t have an account? ',
                          style: TextStyle(
                            fontSize: responsiveFontSize,
                            color: theme.textTheme.bodyMedium?.color,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const RegisterScreen()),
                            );
                          },
                          child: Text(
                            'Register',
                            style: TextStyle(
                              fontSize: responsiveFontSize,
                              color: theme.colorScheme.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _getFieldError(String field) {
    if (currentError is ValidationException) {
      final validationError = currentError as ValidationException;
      final errors = validationError.errors[field];
      if (errors != null && errors.isNotEmpty) {
        return errors.first;
      }
    }
    return null;
  }

  Future<void> _handleSignIn() async {
    // Clear any previous errors
    setState(() {
      currentError = null;
      isLoading = true;
    });
    
    // Validate inputs
    if (!_formKey.currentState!.validate()) {
      setState(() {
        isLoading = false;
      });
      return;
    }
    
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      setState(() {
        currentError = MissingFieldsException(['email', 'password'], 'Please fill in all required fields');
        isLoading = false;
      });
      return;
    }
    
    try {
      // Sign in
      final success = await ref.read(authProvider.notifier).login(
        emailController.text.trim(),
        passwordController.text,
      );
      
      if (success) {
        // Try to restore the user's last selected salon
        final lastSelectedSalonId = await SecureStorageService.instance.getLastSelectedSalonId();
        
        if (lastSelectedSalonId != null) {
          // User has a previously selected salon, try to restore it
          await ref.read(salonOwnerProvider.notifier).loadOwnerSalons();
          
          // Wait a moment for the salon data to load
          await Future.delayed(const Duration(milliseconds: 500));
          
          final salonOwnerState = ref.read(salonOwnerProvider);
          
          // Try to find and select the last selected salon
          if (salonOwnerState.salonOwner?.salons.isNotEmpty == true) {
            final lastSalon = salonOwnerState.salonOwner!.salons.firstWhere(
              (salon) => salon.id == lastSelectedSalonId,
              orElse: () => salonOwnerState.salonOwner!.salons.first,
            );
            
            // Select the salon and go directly to main app
            await ref.read(salonOwnerProvider.notifier).selectSalon(lastSalon);
            
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const MainNavScreen()),
            );
            return;
          }
        }
        
        // If no last selected salon or it doesn't exist, load salons and check
        await ref.read(salonOwnerProvider.notifier).loadOwnerSalons();
        
        // Wait a moment for the salon data to load
        await Future.delayed(const Duration(milliseconds: 500));
        
        final salonOwnerState = ref.read(salonOwnerProvider);
        
        if (salonOwnerState.salonOwner?.salons.isNotEmpty == true) {
          // User has salons, select the first one and go to main app
          final firstSalon = salonOwnerState.salonOwner!.salons.first;
          await ref.read(salonOwnerProvider.notifier).selectSalon(firstSalon);
          
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainNavScreen()),
          );
        } else {
          // User has no salons, show salon selection screen to create first salon
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const SalonSelectionScreen()),
          );
        }
      } else {
        // Handle error from auth provider
        final authState = ref.read(authProvider);
        if (authState.error != null) {
          setState(() {
            currentError = EnhancedErrorHandler.parseAuthError(
              authState.error!,
              null,
              context: 'SignInScreen',
            );
            isLoading = false;
          });
          
          // Check if it's a pending approval error
          if (currentError is AccountPendingApprovalException) {
            // Navigate to verification screen with pending approval flag
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const VerifyScreen(isPendingApproval: true)),
            );
          }
        }
      }
    } catch (e) {
      setState(() {
        currentError = EnhancedErrorHandler.parseAuthError(
          e,
          null,
          context: 'SignInScreen',
        );
        isLoading = false;
      });
    }
  }
} 