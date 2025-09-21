import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/client.dart';
import '../providers/client_provider.dart';
import '../../../../core/widgets/refresh_indicator_widget.dart';
import '../../../../core/widgets/modern_card.dart';
import '../../../../core/widgets/cached_image_widget.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/initialization_service.dart';

class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends ConsumerState<ClientsScreen> with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  List<Client> _filteredClients = [];
  String? _lastKnownSalonId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Load clients when screen is initialized with better timing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeScreen();
    });
  }

  Future<void> _initializeScreen() async {
    print('Initializing clients screen...');
    
    // Use the initialization service to properly manage initialization
    final initService = ref.read(initializationServiceProvider);
    
    await initService.initializeComponent('clients_screen', () async {
      // Get the current salon ID
      final currentSalonId = await SecureStorageService.instance.getLastSelectedSalonId();
      _lastKnownSalonId = currentSalonId;
      print('Current salon ID: $currentSalonId');
      
      // Load clients if needed
      await _loadClientsIfNeeded();
    });
  }

  Future<void> _loadClientsIfNeeded() async {
    try {
      final clientsState = ref.read(clientsProvider);
      
      // Load clients if we don't have any and we're not currently loading
      if (clientsState.clients.isEmpty && !clientsState.isLoading) {
        print('Loading clients - current state: clients=${clientsState.clients.length}, loading=${clientsState.isLoading}, error=${clientsState.error}');
        
        // Wait for salon selection to be properly initialized
        final initService = ref.read(initializationServiceProvider);
        await initService.waitForInitialization('salon_selection');
        
        // Check salon selection before loading
        final currentSalonId = await SecureStorageService.instance.getLastSelectedSalonId();
        if (currentSalonId != null && currentSalonId.isNotEmpty) {
          print('Salon ID found: $currentSalonId, loading clients...');
          await ref.read(clientsProvider.notifier).loadClients();
        } else {
          print('No salon ID found, cannot load clients');
        }
      } else {
        print('Skipping client load - clients=${clientsState.clients.length}, loading=${clientsState.isLoading}');
      }
    } catch (e) {
      // Handle any initialization errors gracefully
      print('Error in _loadClientsIfNeeded: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    // When app becomes active again, ensure clients are loaded
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadClientsIfNeeded();
      });
    }
  }

  @override
  void didUpdateWidget(ClientsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The salon change provider will handle salon change notifications automatically
    // We just need to ensure we load clients if needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadClientsIfNeeded();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Also try to load clients when dependencies change (like when salon selection changes)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadClientsIfNeeded();
    });
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        // Show error message if phone app cannot be launched
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not launch phone dialer'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error making phone call: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientsState = ref.watch(clientsProvider);
    final clients = clientsState.clients;
    final isLoading = clientsState.isLoading;
    final error = clientsState.error;

    // Debug logging
    print('ClientsScreen build - clients: ${clients.length}, loading: $isLoading, error: $error');

    // Clients are loaded in initState to prevent infinite loops
    
    _filteredClients = clients.where((client) => 
      client.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
      client.email.toLowerCase().contains(_searchController.text.toLowerCase())
    ).toList();
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Refresh clients data
            await ref.read(clientsProvider.notifier).refreshClients();
          },
          child: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Header
              GradientCard(
                gradientColors: AppColors.primaryGradient,
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: const Icon(
                        Icons.people,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Clients',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Manage your clients',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
                            ),
                            child: Text(
                              '${_filteredClients.length} client${_filteredClients.length == 1 ? '' : 's'}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Search Bar
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: 'Search clients by name or email...',
                    hintStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.6),
                      fontSize: 16,
                    ),
                    prefixIcon: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Icon(
                        Icons.search,
                        color: Theme.of(context).colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.clear,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),

              // Loading State
              if (isLoading)
                ModernCard(
                  margin: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Loading clients...',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

              // Error State
              if (error != null)
                ModernCard(
                  margin: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  backgroundColor: AppColors.error.withOpacity(0.1),
                  border: Border.all(
                    color: AppColors.error.withOpacity(0.3),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        child: Icon(
                          Icons.error_outline,
                          color: AppColors.error,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Error loading clients',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.error,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              error,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // Empty State
              if (!isLoading && error == null && _filteredClients.isEmpty)
                ModernCard(
                  margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.people_outline,
                          size: 48,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        _searchController.text.isEmpty 
                          ? 'No clients found'
                          : 'No clients match your search',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _searchController.text.isEmpty
                          ? 'Clients will appear here when they book appointments'
                          : 'Try adjusting your search terms',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

              // Clients List
              if (!isLoading && error == null && _filteredClients.isNotEmpty)
                ..._filteredClients.map((client) => _buildClientCard(client)).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClientCard(Client client) {
    return ModernCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      onTap: () => _makePhoneCall(client.phone),
      child: Row(
        children: [
          // Avatar
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: AppShadows.getCardShadow(Theme.of(context).brightness == Brightness.dark),
            ),
            child: client.avatar != null 
              ? CachedAvatarWidget(
                  imageUrl: 'https://hairvana.uplancerps.com/backend/uploads/avatars/${client.avatar}',
                  radius: 28,
                  fallbackInitials: client.name.isNotEmpty ? client.name[0].toUpperCase() : 'C',
                )
              : CircleAvatar(
                  radius: 28,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    client.initials,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
            ),
          const SizedBox(width: AppSpacing.lg),
          
          // Client Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  client.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      Icons.email_outlined,
                      size: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        client.email,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      size: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        client.phone,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.info.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
                        border: Border.all(
                          color: AppColors.info.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        '${client.totalVisits} visit${client.totalVisits == 1 ? '' : 's'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.info,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
                        border: Border.all(
                          color: AppColors.success.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        client.lastVisit,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Call Button
          Container(
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              border: Border.all(
                color: AppColors.success.withOpacity(0.3),
              ),
            ),
            child: IconButton(
              icon: Icon(
                Icons.phone,
                color: AppColors.success,
              ),
              onPressed: () => _makePhoneCall(client.phone),
              tooltip: 'Call ${client.name}',
            ),
          ),
        ],
      ),
    );
  }
}