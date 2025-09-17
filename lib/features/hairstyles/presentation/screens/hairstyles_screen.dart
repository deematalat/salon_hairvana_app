import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/hairstyle_provider.dart';
import '../widgets/hairstyle_card.dart';
import 'add_hairstyle_screen.dart';
import '../../domain/entities/hairstyle.dart';
import '../../../salon_owner/presentation/providers/salon_owner_provider.dart';

class HairstylesScreen extends ConsumerStatefulWidget {
  const HairstylesScreen({super.key});

  @override
  ConsumerState<HairstylesScreen> createState() => _HairstylesScreenState();
}

class _HairstylesScreenState extends ConsumerState<HairstylesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    // Load hairstyles when screen is initialized (lazy loading)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final hairstyleState = ref.read(hairstyleProvider);
      if (hairstyleState.hairstyles.isEmpty && !hairstyleState.isLoading) {
        try {
          ref.read(hairstyleProvider.notifier).loadHairStyles();
        } catch (e) {
          // Handle error silently
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<dynamic> _getFilteredHairstyles(List<dynamic> allHairstyles) {
    List<dynamic> filtered = allHairstyles;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((hairstyle) {
        try {
          final name = (hairstyle.name ?? '').toString().toLowerCase();
          final description = (hairstyle.description ?? '').toString().toLowerCase();
          
          // Improved tag processing
          String tags = '';
          if (hairstyle.tags != null) {
            try {
              List<String> processedTags = _processTags(hairstyle.tags!);
              tags = processedTags.join(' ').toLowerCase();
            } catch (e) {
              // If tags processing fails, use empty string
              tags = '';
            }
          }
          
          final query = _searchQuery.toLowerCase().trim();
          
          return name.contains(query) || 
                 description.contains(query) || 
                 tags.contains(query);
        } catch (e) {
          // If there's an error processing a hairstyle, exclude it from search results
          return false;
        }
      }).toList();
    }

    // Apply category filter
    if (_selectedFilter != 'all') {
      filtered = filtered.where((hairstyle) {
        try {
          switch (_selectedFilter) {
            case 'male':
              return (hairstyle.gender ?? '').toString().toLowerCase() == 'male';
            case 'female':
              return (hairstyle.gender ?? '').toString().toLowerCase() == 'female';
            case 'short':
              return (hairstyle.length ?? '').toString().toLowerCase() == 'short';
            case 'medium':
              return (hairstyle.length ?? '').toString().toLowerCase() == 'medium';
            case 'long':
              return (hairstyle.length ?? '').toString().toLowerCase() == 'long';
            default:
              return true;
          }
        } catch (e) {
          // If there's an error processing a hairstyle, exclude it from filter results
          return false;
        }
      }).toList();
    }

    return filtered;
  }

  List<String> _processTags(List<dynamic> rawTags) {
    List<String> processedTags = [];
    
    for (var tag in rawTags) {
      try {
        if (tag == null) continue;
        
        String tagString = tag.toString().trim();
        
        // Handle case where tags might be stored as a single string with separators
        if (tagString.contains(',') || tagString.contains(';') || tagString.contains('|')) {
          // Split by common separators
          List<String> splitTags = tagString
              .split(RegExp(r'[,;|]'))
              .map((t) => t.trim().replaceAll('"', '').replaceAll("'", '').replaceAll('[', '').replaceAll(']', ''))
              .where((t) => t.isNotEmpty)
              .toList();
          processedTags.addAll(splitTags);
        } else if (tagString.startsWith('[') && tagString.endsWith(']')) {
          // Handle case where tags might be stored as a JSON array string
          try {
            // Remove brackets and split by comma
            String content = tagString.substring(1, tagString.length - 1);
            List<String> splitTags = content
                .split(',')
                .map((t) => t.trim().replaceAll('"', '').replaceAll("'", '').replaceAll('[', '').replaceAll(']', ''))
                .where((t) => t.isNotEmpty)
                .toList();
            processedTags.addAll(splitTags);
          } catch (e) {
            // If parsing fails, treat as single tag
            if (tagString.isNotEmpty) {
              processedTags.add(tagString.replaceAll('"', '').replaceAll("'", '').replaceAll('[', '').replaceAll(']', ''));
            }
          }
        } else if (tagString.isNotEmpty) {
          // Single tag - remove quotes and brackets if present
          String cleanTag = tagString.replaceAll('"', '').replaceAll("'", '').replaceAll('[', '').replaceAll(']', '');
          if (cleanTag.isNotEmpty) {
            processedTags.add(cleanTag);
          }
        }
      } catch (e) {
        // Skip invalid tags
        continue;
      }
    }
    
    // Remove duplicates and return
    return processedTags.toSet().toList();
  }

  @override
  Widget build(BuildContext context) {
    try {
      final hairstyleState = ref.watch(hairstyleProvider);
      final filteredHairstyles = ref.watch(filteredHairstylesProvider);
      final selectedSalon = ref.watch(selectedSalonProvider);
      final isLoading = hairstyleState.isLoading;
      final isCreating = hairstyleState.isCreating;
      final isUpdating = hairstyleState.isUpdating;
      final isDeleting = hairstyleState.isDeleting;
      final error = hairstyleState.error;
      final hairstyles = filteredHairstyles ?? []; // Use filtered hairstyles with null safety

      // Hairstyles are loaded in initState to prevent infinite loops

    // Debug logging for salon selection
    print('=== HAIRSTYLES SCREEN DEBUG ===');
    print('Selected salon: ${selectedSalon?.name} (ID: ${selectedSalon?.id})');
    print('Filtered hairstyles count: ${filteredHairstyles.length}');
    print('All hairstyles count: ${hairstyleState.hairstyles.length}');
    print('=== END HAIRSTYLES SCREEN DEBUG ===');
    
    // Get screen dimensions for responsive design
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isLandscape = screenWidth > screenHeight;

    // Get theme data for dark/light mode support
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Filter hairstyles based on search and filter
    final searchFilteredHairstyles = _getFilteredHairstyles(hairstyles);
    
    // Additional debug logging
    print('=== UI DISPLAY DEBUG ===');
    print('Hairstyles input to _getFilteredHairstyles: ${hairstyles.length}');
    print('Search query: "$_searchQuery"');
    print('Selected filter: $_selectedFilter');
    print('Final searchFilteredHairstyles count: ${searchFilteredHairstyles.length}');
    print('=== END UI DISPLAY DEBUG ===');

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Refresh hairstyles data
            await ref.read(hairstyleProvider.notifier).loadHairStyles();
          },
          child: Column(
            children: [
              // App Bar
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth > 600 ? 32 : 24,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Icon(
                      Icons.style,
                      color: Colors.white,
                      size: screenWidth > 600 ? 32 : 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'My Hairstyles',
                            style: TextStyle(
                              fontSize: screenWidth > 600 ? 28 : 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Manage your salon hairstyles',
                            style: TextStyle(
                              fontSize: screenWidth > 600 ? 16 : 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          if (selectedSalon != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Salon: ${selectedSalon.name}',
                              style: TextStyle(
                                fontSize: screenWidth > 600 ? 14 : 12,
                                color: Colors.white.withOpacity(0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${searchFilteredHairstyles.length} Hairstyles',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content Area - Wrapped in Expanded for flexible space
              Expanded(
                child: _buildContent(
                  isLoading,
                  isCreating,
                  isUpdating,
                  isDeleting,
                  error,
                  searchFilteredHairstyles,
                  screenWidth > 600,
                  isLandscape,
                  isDarkMode,
                  screenWidth > 1200 ? 4 : screenWidth > 800 ? 3 : 2,
                  screenHeight,
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFB16CEA), Color(0xFFFF6FB5)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFB16CEA).withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          heroTag: 'hairstyles_add_button',
          onPressed: () => _showAddHairstyleScreen(context),
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(Icons.add, color: Colors.white, size: 24),
          label: const Text(
            'Add Hairstyle',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
      // Add bottom padding to prevent FAB overlap
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
    } catch (e) {
      // If there's an error in the build method, show error screen
      print('Error in hairstyles screen build: $e');
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red[400],
                ),
                const SizedBox(height: 24),
                Text(
                  'Error loading hairstyles',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[400],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'Something went wrong while loading the hairstyles screen. Please try again.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      );
    }
  }

  Widget _buildContent(bool isLoading, bool isCreating, bool isUpdating, bool isDeleting, String? error, List searchFilteredHairstyles, bool isTablet, bool isLandscape, bool isDarkMode, int crossAxisCount, double maxHeight) {
    if (isLoading) {
      return Container(
        height: 400,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB16CEA), Color(0xFFFF6FB5)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Loading your hairstyles...',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please wait while we fetch your salon hairstyles',
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.grey[500] : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (error != null) {
      return Container(
        height: 400,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red[400],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Error loading hairstyles',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[400],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  error,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  ref.read(hairstyleProvider.notifier).clearError();
                  ref.read(hairstyleProvider.notifier).loadHairStyles();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB16CEA),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Search and Filter Section
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 32 : 24,
            vertical: 16,
          ),
          child: Column(
            children: [
              // Search Bar
              Container(
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search hairstyles by name, description, or tags...',
                    prefixIcon: const Icon(Icons.search, color: Color(0xFFB16CEA)),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('all', 'All', isDarkMode),
                    const SizedBox(width: 8),
                    _buildFilterChip('male', 'Male', isDarkMode),
                    const SizedBox(width: 8),
                    _buildFilterChip('female', 'Female', isDarkMode),
                    const SizedBox(width: 8),
                    _buildFilterChip('short', 'Short', isDarkMode),
                    const SizedBox(width: 8),
                    _buildFilterChip('medium', 'Medium', isDarkMode),
                    const SizedBox(width: 8),
                    _buildFilterChip('long', 'Long', isDarkMode),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Creating Hairstyle State
        if (isCreating)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFB16CEA).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFB16CEA).withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      const Color(0xFFB16CEA),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Creating New Hairstyle',
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFB16CEA),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Please wait while we create your new hairstyle...',
                        style: TextStyle(
                          fontSize: isTablet ? 14 : 12,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

        // Updating Hairstyle State
        if (isUpdating)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.blue.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Updating Hairstyle',
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Please wait while we update the hairstyle...',
                        style: TextStyle(
                          fontSize: isTablet ? 14 : 12,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

        // Deleting Hairstyle State
        if (isDeleting)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.red.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.red,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deleting Hairstyle',
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Please wait while we remove the hairstyle...',
                        style: TextStyle(
                          fontSize: isTablet ? 14 : 12,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

        // Hairstyles list
        if (searchFilteredHairstyles.isEmpty)
          Expanded(
            child: Container(
              // Add bottom padding to account for FAB and prevent overflow
              padding: const EdgeInsets.only(bottom: 100),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _searchQuery.isNotEmpty || _selectedFilter != 'all'
                            ? [Colors.orange.withOpacity(0.1), Colors.red.withOpacity(0.1)]
                            : [const Color(0xFFB16CEA).withOpacity(0.1), const Color(0xFFFF6FB5).withOpacity(0.1)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: _searchQuery.isNotEmpty || _selectedFilter != 'all'
                            ? Colors.orange.withOpacity(0.3)
                            : const Color(0xFFB16CEA).withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        _searchQuery.isNotEmpty || _selectedFilter != 'all' 
                          ? Icons.search_off 
                          : Icons.style_outlined,
                        size: isTablet ? 80 : 64,
                        color: _searchQuery.isNotEmpty || _selectedFilter != 'all'
                          ? Colors.orange[400]
                          : const Color(0xFFB16CEA),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _searchQuery.isNotEmpty || _selectedFilter != 'all'
                        ? 'No matching hairstyles'
                        : 'No Hairstyles Yet',
                      style: TextStyle(
                        fontSize: isTablet ? 28 : 24,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.grey[200] : Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        _searchQuery.isNotEmpty || _selectedFilter != 'all'
                          ? 'Try adjusting your search or filters to find what you\'re looking for'
                          : 'Start by adding your first hairstyle to showcase your salon\'s expertise',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (_searchQuery.isNotEmpty || _selectedFilter != 'all') ...[
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                            _selectedFilter = 'all';
                          });
                        },
                        icon: const Icon(Icons.clear_all),
                        label: const Text('Clear Filters'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ] else ...[
                      ElevatedButton.icon(
                        onPressed: () => _showAddHairstyleScreen(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add First Hairstyle'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB16CEA),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          )
        else
          // Enhanced responsive hairstyles grid
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 32 : 24,
                vertical: 16,
              ),
              child: RepaintBoundary(
                child: GridView.builder(
                  gridDelegate: _getResponsiveGridDelegate(context),
                  itemCount: searchFilteredHairstyles.length,
                  // Add bottom padding to account for FAB and prevent overflow
                  padding: const EdgeInsets.only(bottom: 100),
                  itemBuilder: (context, index) {
                    final hairstyle = searchFilteredHairstyles[index];
                    return HairstyleCard(
                      hairstyle: hairstyle,
                      onTap: () => _showHairstyleDetails(context, hairstyle),
                      onEdit: () => _showEditHairstyleScreen(context, hairstyle),
                      onDelete: () => _showDeleteConfirmation(context, hairstyle),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }

  // New method to get responsive grid delegate
  SliverGridDelegateWithFixedCrossAxisCount _getResponsiveGridDelegate(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isLandscape = screenWidth > screenHeight;
    
    // Calculate responsive grid parameters
    int crossAxisCount;
    double childAspectRatio;
    double crossAxisSpacing;
    double mainAxisSpacing;
    
    if (screenWidth > 1200) {
      // Large desktop
      crossAxisCount = 4;
      childAspectRatio = 0.75;
      crossAxisSpacing = 24;
      mainAxisSpacing = 24;
    } else if (screenWidth > 800) {
      // Tablet or small desktop
      crossAxisCount = 3;
      childAspectRatio = 0.8;
      crossAxisSpacing = 20;
      mainAxisSpacing = 20;
    } else if (screenWidth > 600) {
      // Large phone or small tablet
      crossAxisCount = 2;
      childAspectRatio = 0.85;
      crossAxisSpacing = 16;
      mainAxisSpacing = 16;
    } else {
      // Phone
      crossAxisCount = 1;
      childAspectRatio = 1.0; // Reduced from 1.2 to give more height
      crossAxisSpacing = 12;
      mainAxisSpacing = 12;
    }
    
    // Adjust for landscape orientation on phones
    if (isLandscape && screenWidth < 600) {
      crossAxisCount = 2;
      childAspectRatio = 0.9;
    }
    
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: crossAxisCount,
      childAspectRatio: childAspectRatio,
      crossAxisSpacing: crossAxisSpacing,
      mainAxisSpacing: mainAxisSpacing,
    );
  }

  Widget _buildFilterChip(String value, String label, bool isDarkMode) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : (isDarkMode ? Colors.grey[400] : Colors.grey[700]),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = value;
        });
      },
      backgroundColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[200],
      selectedColor: const Color(0xFFB16CEA),
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: isSelected ? const Color(0xFFB16CEA) : (isDarkMode ? Colors.grey[700]! : Colors.grey[300]!),
        width: 1,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  void _showAddHairstyleScreen(BuildContext context) {
    try {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const AddHairstyleScreen(),
        ),
      );
    } catch (e) {
      print('Error navigating to AddHairstyleScreen: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error opening hairstyle form: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showHairstyleDetails(BuildContext context, Hairstyle hairstyle) {
    // Navigate to hairstyle details screen or show details dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(hairstyle.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hairstyle.imageUrl != null)
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(hairstyle.imageUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              'Description:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(hairstyle.description ?? 'No description available'),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildDetailChip('Gender', hairstyle.gender ?? 'N/A'),
                const SizedBox(width: 8),
                _buildDetailChip('Length', hairstyle.length ?? 'N/A'),
              ],
            ),
            if (hairstyle.color != null) ...[
              const SizedBox(height: 8),
              _buildDetailChip('Color', hairstyle.color!),
            ],
            if (hairstyle.tags != null && hairstyle.tags!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Tags:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _processTags(hairstyle.tags!).map((tag) {
                  return Chip(
                    label: Text(
                      tag,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    backgroundColor: const Color(0xFFB16CEA).withOpacity(0.1),
                    side: BorderSide(
                      color: const Color(0xFFB16CEA).withOpacity(0.3),
                      width: 1,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFB16CEA).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFB16CEA).withOpacity(0.3),
        ),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          color: const Color(0xFFB16CEA),
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  void _showEditHairstyleScreen(BuildContext context, hairstyle) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddHairstyleScreen(hairstyle: hairstyle),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, hairstyle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Hairstyle'),
        content: Text('Are you sure you want to delete "${hairstyle.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              // Delete the hairstyle
              final success = await ref.read(hairstyleProvider.notifier).deleteHairstyle(hairstyle.id);
              
              if (success) {
                _showEnhancedSnackBar(
                  context,
                  'Hairstyle deleted successfully!',
                  Icons.check_circle,
                  Colors.green,
                );
              } else {
                _showEnhancedSnackBar(
                  context,
                  'Failed to delete hairstyle',
                  Icons.error_outline,
                  Colors.red,
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showEnhancedSnackBar(BuildContext context, String message, IconData icon, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
} 