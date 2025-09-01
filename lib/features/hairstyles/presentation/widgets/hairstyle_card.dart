import 'package:flutter/material.dart';
import '../../domain/entities/hairstyle.dart';

class HairstyleCard extends StatelessWidget {
  final Hairstyle hairstyle;
  final VoidCallback? onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const HairstyleCard({
    super.key,
    required this.hairstyle,
    this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Responsive sizing
    final isTablet = screenWidth > 600;
    final isLargeScreen = screenWidth > 1200;
    final isPhone = screenWidth <= 600;
    
    // Responsive dimensions
    final imageHeight = isLargeScreen ? 180.0 : isTablet ? 160.0 : 140.0;
    final titleFontSize = isLargeScreen ? 22.0 : isTablet ? 20.0 : 18.0;
    final descriptionFontSize = isLargeScreen ? 15.0 : isTablet ? 14.0 : 13.0;
    final chipFontSize = isLargeScreen ? 12.0 : isTablet ? 11.0 : 10.0;
    final tagFontSize = isLargeScreen ? 12.0 : isTablet ? 11.0 : 10.0;
    final padding = isLargeScreen ? 24.0 : isTablet ? 20.0 : 16.0;
    final borderRadius = isLargeScreen ? 24.0 : isTablet ? 20.0 : 16.0;
    
    Widget cardContent = Container(
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: isDarkMode 
              ? Colors.black.withOpacity(0.3)
              : Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
            spreadRadius: 1,
          ),
        ],
        border: Border.all(
          color: isDarkMode ? Colors.grey[800]! : Colors.grey[100]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Enhanced Image section
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(borderRadius),
              topRight: Radius.circular(borderRadius),
            ),
            child: Stack(
              children: [
                Container(
                  height: imageHeight,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDarkMode ? const Color(0xFF1A1A1A) : Colors.grey[100]!,
                  ),
                  child: hairstyle.imageUrl.isNotEmpty
                      ? Image.network(
                          _constructImageUrl(hairstyle.imageUrl),
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: imageHeight,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: isDarkMode ? const Color(0xFF1A1A1A) : Colors.grey[100]!,
                              ),
                              child: Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded / 
                                        loadingProgress.expectedTotalBytes!
                                      : null,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isDarkMode ? Colors.white70 : Colors.grey[600]!,
                                  ),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            // Log the error for debugging
                            print('Image loading error for hairstyle ${hairstyle.id}: $error');
                            return _buildImagePlaceholder(isDarkMode, isTablet);
                          },
                        )
                      : _buildImagePlaceholder(isDarkMode, isTablet),
                ),
                // Gradient overlay for better text readability
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.3),
                        ],
                      ),
                    ),
                  ),
                ),
                // Action buttons overlay
                Positioned(
                  top: isTablet ? 16 : 12,
                  right: isTablet ? 16 : 12,
                  child: Row(
                    children: [
                      _buildActionButton(
                        icon: Icons.edit,
                        color: const Color(0xFFB16CEA),
                        onPressed: onEdit,
                        isTablet: isTablet,
                      ),
                      SizedBox(width: isTablet ? 12 : 8),
                      _buildActionButton(
                        icon: Icons.delete,
                        color: Colors.red[400]!,
                        onPressed: onDelete,
                        isTablet: isTablet,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Enhanced Content section with flexible height
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    hairstyle.name,
                    style: TextStyle(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black,
                      height: 1.2,
                    ),
                    maxLines: isPhone ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: isTablet ? 12 : 8),
                  // Gender and length chips
                  Row(
                    children: [
                      _buildEnhancedChip(
                        label: hairstyle.gender.toUpperCase(),
                        color: _getGenderColor(hairstyle.gender),
                        isDarkMode: isDarkMode,
                        fontSize: chipFontSize,
                      ),
                      SizedBox(width: isTablet ? 8 : 6),
                      _buildEnhancedChip(
                        label: hairstyle.length.toUpperCase(),
                        color: isDarkMode ? Colors.grey[600]! : Colors.grey[500]!,
                        isDarkMode: isDarkMode,
                        fontSize: chipFontSize,
                      ),
                    ],
                  ),
                  SizedBox(height: isTablet ? 12 : 8),
                  // Description
                  if (hairstyle.description.isNotEmpty)
                    Expanded(
                      child: Text(
                        hairstyle.description,
                        style: TextStyle(
                          fontSize: descriptionFontSize,
                          color: isDarkMode ? Colors.grey[400] : Colors.grey[600]!,
                          height: 1.4,
                        ),
                        maxLines: isPhone ? 2 : 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  SizedBox(height: isTablet ? 12 : 8),
                  // Enhanced Tags
                  if (hairstyle.tags.isNotEmpty)
                    Wrap(
                      spacing: isTablet ? 6 : 4,
                      runSpacing: isTablet ? 6 : 4,
                      children: _processTags(hairstyle.tags).take(isPhone ? 2 : 3).map((tag) {
                        return Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 8 : 6,
                            vertical: isTablet ? 4 : 3,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFB16CEA), Color(0xFFFF6FB5)],
                            ),
                            borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFB16CEA).withOpacity(0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: tagFontSize,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    // Wrap with GestureDetector if onTap is provided
    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: cardContent,
      );
    }

    return cardContent;
  }

  Widget _buildImagePlaceholder(bool isDarkMode, bool isTablet) {
    return Container(
      height: isTablet ? 160.0 : 140.0,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1A1A1A) : Colors.grey[100]!,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image,
            size: isTablet ? 48 : 40,
            color: isDarkMode ? Colors.white54 : Colors.grey[400]!,
          ),
          SizedBox(height: isTablet ? 12 : 8),
          Text(
            'No Image',
            style: TextStyle(
              fontSize: isTablet ? 16 : 14,
              color: isDarkMode ? Colors.white54 : Colors.grey[600]!,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _constructImageUrl(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return '';
    }
    
    // If it's already a full URL, return as is
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return imageUrl;
    }
    
    // If it's a relative path, construct the full URL
    if (imageUrl.startsWith('/')) {
      return 'https://hairvana.uplancerps.com/backend$imageUrl';
    }
    
    // If it's just a filename, construct the full URL
    return 'https://hairvana.uplancerps.com/backend/images/hairstyles/original/$imageUrl';
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required bool isTablet,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(isTablet ? 10 : 8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: color, size: isTablet ? 20 : 18),
        padding: EdgeInsets.all(isTablet ? 10 : 8),
        constraints: BoxConstraints(
          minWidth: isTablet ? 40 : 32,
          minHeight: isTablet ? 40 : 32,
        ),
      ),
    );
  }

  Widget _buildEnhancedChip({
    required String label,
    required Color color,
    required bool isDarkMode,
    required double fontSize,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: fontSize > 11 ? 12 : 10,
        vertical: fontSize > 11 ? 8 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(fontSize > 11 ? 14 : 12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Color _getGenderColor(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
        return Colors.blue[600]!;
      case 'female':
        return const Color(0xFFFF6FB5);
      default:
        return const Color(0xFFB16CEA);
    }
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
} 