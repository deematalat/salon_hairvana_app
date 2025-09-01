import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_handler.dart';

class AuthCheckWidget extends ConsumerStatefulWidget {
  final Widget child;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  const AuthCheckWidget({
    Key? key,
    required this.child,
    this.loadingWidget,
    this.errorWidget,
  }) : super(key: key);

  @override
  ConsumerState<AuthCheckWidget> createState() => _AuthCheckWidgetState();
}

class _AuthCheckWidgetState extends ConsumerState<AuthCheckWidget> {
  bool _isChecking = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    try {
      final authHandler = AuthHandler();
      final isAuth = await authHandler.isAuthenticated();
      
      if (mounted) {
        setState(() {
          _isAuthenticated = isAuth;
          _isChecking = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAuthenticated = false;
          _isChecking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return widget.loadingWidget ?? 
        const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
    }

    if (!_isAuthenticated) {
      return widget.errorWidget ?? 
        const Scaffold(
          body: Center(
            child: Text('Authentication required'),
          ),
        );
    }

    return widget.child;
  }
} 