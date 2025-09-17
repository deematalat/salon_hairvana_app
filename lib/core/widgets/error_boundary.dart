import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget Function(BuildContext context, Object error, StackTrace? stackTrace)? errorBuilder;
  final VoidCallback? onError;

  const ErrorBoundary({
    super.key,
    required this.child,
    this.errorBuilder,
    this.onError,
  });

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  Object? _error;
  StackTrace? _stackTrace;

  @override
  void initState() {
    super.initState();
    // Set up error handling for Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      // Skip setState during build errors to prevent circular issues
      if (details.exception.toString().contains('setState() or markNeedsBuild() called during build')) {
        print('ErrorBoundary: Skipping setState during build error');
        return;
      }
      
      // Skip errors that are already being handled by the global error handler
      if (details.exception.toString().contains('Platform Error') ||
          details.exception.toString().contains('Flutter Error')) {
        return;
      }
      
      // Only handle non-build related errors
      _handleError(details.exception, details.stack);
    };
  }

  void _handleError(Object error, StackTrace? stackTrace) {
    // Log the error
    print('Error caught by ErrorBoundary: $error');
    
    // Filter out certain types of errors that shouldn't trigger the error boundary
    if (_shouldIgnoreError(error)) {
      print('ErrorBoundary: Ignoring error of type: ${error.runtimeType}');
      return;
    }
    
    // Always defer state updates to avoid build phase issues
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _error == null) {
        setState(() {
          _error = error;
          _stackTrace = stackTrace;
        });
      }
    });
    
    widget.onError?.call();
  }

  bool _shouldIgnoreError(Object error) {
    final errorString = error.toString();
    
    // Ignore HTTP 404 errors for images and other non-critical errors
    if ((errorString.contains('HTTP request failed') && 
        errorString.contains('statusCode: 404')) ||
        (errorString.contains('HttpException') && 
        errorString.contains('Invalid statusCode: 404'))) {
      print('ErrorBoundary: Ignoring HTTP 404 error: $errorString');
      return true;
    }
    
    // Ignore network timeout errors
    if (errorString.contains('TimeoutException') ||
        errorString.contains('SocketException') ||
        errorString.contains('Connection failed')) {
      print('ErrorBoundary: Ignoring network error: $errorString');
      return true;
    }
    
    // Ignore layout-related errors that might be temporary
    if (errorString.contains('RenderBox was not laid out') ||
        errorString.contains('hasSize') ||
        errorString.contains('textDirection != null') ||
        errorString.contains('RenderObject was not laid out')) {
      return true;
    }
    
    // Ignore RenderFlex overflow errors
    if (errorString.contains('RenderFlex overflowed') ||
        errorString.contains('overflowed by') ||
        errorString.contains('pixels on the')) {
      print('ErrorBoundary: Ignoring RenderFlex overflow error: $errorString');
      return true;
    }
    
    // Ignore Directionality errors that are caused by the error boundary itself
    if (errorString.contains('Directionality widget found') ||
        errorString.contains('Directionality widget ancestor')) {
      print('ErrorBoundary: Ignoring Directionality error: $errorString');
      return true;
    }
    
    // Ignore MaterialLocalizations errors
    if (errorString.contains('MaterialLocalizations found') ||
        errorString.contains('No MaterialLocalizations found')) {
      return true;
    }
    
    // Ignore Hero widget conflicts
    if (errorString.contains('multiple heroes that share the same tag')) {
      return true;
    }
    
    // Ignore type conversion errors that we've already handled
    if (errorString.contains("type 'String' is not a subtype of type 'int'") ||
        errorString.contains("type 'String' is not a subtype of type 'double'") ||
        errorString.contains("type 'int' is not a subtype of type 'String'") ||
        errorString.contains("type 'double' is not a subtype of type 'String'")) {
      print('ErrorBoundary: Ignoring type conversion error: $errorString');
      return true;
    }
    
    // Ignore provider-related errors that are handled by Riverpod
    if (errorString.contains('ProviderException') ||
        errorString.contains('Provider not found') ||
        errorString.contains('StateNotifierProvider')) {
      print('ErrorBoundary: Ignoring provider error: $errorString');
      return true;
    }
    
    // Ignore async operation errors that are handled elsewhere
    if (errorString.contains('FutureBuilder') ||
        errorString.contains('StreamBuilder') ||
        errorString.contains('AsyncSnapshot')) {
      return true;
    }
    
    // Ignore image loading errors
    if (errorString.contains('ImageProvider') ||
        errorString.contains('Failed to load image') ||
        errorString.contains('NetworkImage')) {
      print('ErrorBoundary: Ignoring image loading error: $errorString');
      return true;
    }
    
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return _buildErrorWidget();
    }

    return widget.child;
  }

  Widget _buildErrorWidget() {
    // If custom error builder is provided, use it
    if (widget.errorBuilder != null) {
      return widget.errorBuilder!(context, _error!, _stackTrace);
    }

    // Default error widget - using only basic widgets to avoid MaterialLocalizations dependency
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Error Icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(
                        color: Colors.red.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Error Title
                  const Text(
                    'Something went wrong',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Error Message
                  const Text(
                    'We encountered an unexpected error. Please try again or contact support if the problem persists.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _error = null;
                              _stackTrace = null;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFB16CEA),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.refresh, color: Colors.white, size: 20),
                                const SizedBox(width: 8),
                                const Text(
                                  'Try Again',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            // Show error details in a dialog
                            _showErrorDetails();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFB16CEA)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.info_outline, color: const Color(0xFFB16CEA), size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Details',
                                  style: TextStyle(
                                    color: const Color(0xFFB16CEA),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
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
    );
  }

  void _showErrorDetails() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Error: ${_error.toString()}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (_stackTrace != null) ...[
                const Text(
                  'Stack Trace:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _stackTrace.toString(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Copy error details to clipboard
              Clipboard.setData(ClipboardData(
                text: 'Error: ${_error.toString()}\n\nStack Trace:\n${_stackTrace.toString()}',
              ));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Error details copied to clipboard')),
              );
            },
            child: const Text('Copy'),
          ),
        ],
      ),
    );
  }
}

class ErrorBoundaryBuilder extends StatelessWidget {
  final Widget child;
  final Widget Function(BuildContext context, Object error, StackTrace? stackTrace)? errorBuilder;

  const ErrorBoundaryBuilder({
    super.key,
    required this.child,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return ErrorBoundary(
      errorBuilder: errorBuilder,
      child: child,
    );
  }
} 