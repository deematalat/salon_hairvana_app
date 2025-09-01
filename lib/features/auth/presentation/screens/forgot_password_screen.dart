import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/error_display.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/utils/enhanced_error_handler.dart';
import '../../../../core/exceptions/auth_exceptions.dart';
import '../providers/auth_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool isSuccess = false;
  AuthException? currentError;

  @override
  void dispose() {
    emailController.dispose();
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
                'Sending reset link...',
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
      appBar: AppBar(
        title: Text(
          'Forgot Password',
          style: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, mobile: 18, tablet: 20, desktop: 22),
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: theme.colorScheme.primary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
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
                            Icons.lock_reset,
                            size: ResponsiveUtils.getResponsiveIconSize(context) * 1.5,
                            color: theme.colorScheme.primary,
                          ),
                          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 12, desktop: 16)),
                          Text(
                            'Reset Password',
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
                    
                    // Success Message
                    if (isSuccess)
                      Container(
                        padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: ResponsiveUtils.getResponsiveBorderRadius(context),
                          border: Border.all(color: Colors.green.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: ResponsiveUtils.getResponsiveIconSize(context),
                            ),
                            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 12, desktop: 16)),
                            Text(
                              'Reset Link Sent!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: ResponsiveUtils.getResponsiveFontSize(context, mobile: 18, tablet: 20, desktop: 22),
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 8, tablet: 12, desktop: 16)),
                            Text(
                              'Password reset link has been sent to your email address.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: responsiveFontSize,
                                color: theme.textTheme.bodyMedium?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    // Instructions Text
                    if (!isSuccess) ...[
                      Text(
                        'Forgot your password?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getResponsiveFontSize(context, mobile: 20, tablet: 24, desktop: 28),
                          color: theme.textTheme.titleLarge?.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 4, tablet: 6, desktop: 8)),
                      Text(
                        'Enter your email address and we\'ll send you a link to reset your password.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: responsiveFontSize,
                          color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                        ),
                      ),
                      
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 24, tablet: 32, desktop: 40)),
                      
                      // Email Field
                      CustomTextField(
                        label: 'Email Address',
                        hint: 'salon@example.com',
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        isRequired: true,
                        textInputAction: TextInputAction.done,
                        errorText: _getFieldError('email'),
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
                            _handleForgotPassword();
                          },
                          onDismiss: () {
                            setState(() {
                              currentError = null;
                            });
                          },
                        ),
                      
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
                      
                      // Send Reset Link Button
                      GradientButton(
                        text: 'Send Reset Link',
                        isLoading: isLoading,
                        onPressed: _handleForgotPassword,
                        icon: Icons.send,
                      ),
                    ],
                    
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context, mobile: 16, tablet: 20, desktop: 24)),
                    
                    // Back to Login Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Remember your password? ',
                          style: TextStyle(
                            fontSize: responsiveFontSize,
                            color: theme.textTheme.bodyMedium?.color,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            'Sign In',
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

  Future<void> _handleForgotPassword() async {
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
    
    if (emailController.text.isEmpty) {
      setState(() {
        currentError = MissingFieldsException(['email'], 'Please enter your email address');
        isLoading = false;
      });
      return;
    }
    
    try {
      // Send forgot password request
      final success = await ref.read(authProvider.notifier).forgotPassword(
        emailController.text.trim(),
      );
      
      if (success) {
        setState(() {
          isSuccess = true;
          isLoading = false;
        });
      } else {
        // Handle error from auth provider
        final authState = ref.read(authProvider);
        if (authState.error != null) {
          setState(() {
            currentError = EnhancedErrorHandler.parseAuthError(
              authState.error!,
              null,
              context: 'ForgotPasswordScreen',
            );
            isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        currentError = EnhancedErrorHandler.parseAuthError(
          e,
          null,
          context: 'ForgotPasswordScreen',
        );
        isLoading = false;
      });
    }
  }
} 