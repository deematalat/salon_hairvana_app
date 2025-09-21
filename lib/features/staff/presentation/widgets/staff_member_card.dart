import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../domain/entities/staff_member.dart';
import '../../../../core/widgets/cached_image_widget.dart';

class StaffMemberCard extends StatelessWidget {
  final StaffMember staffMember;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const StaffMemberCard({
    super.key,
    required this.staffMember,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 30,
                backgroundColor: const Color(0xFFB16CEA),
                child: staffMember.avatar != null && staffMember.avatar!.isNotEmpty
                    ? ClipOval(
                        child: _buildAvatarWidget(),
                      )
                    : _buildFallbackAvatar(),
              ),
              const SizedBox(width: 16),
              
              // Staff Member Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      staffMember.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      staffMember.role,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    if (staffMember.salon != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        staffMember.salon!.name,
                        style: TextStyle(
                          color: const Color(0xFFB16CEA),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.email,
                          size: 16,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            staffMember.email,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.phone,
                          size: 16,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          staffMember.phone,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Status and Actions
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(staffMember.status),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      staffMember.status,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Action Buttons
                  if (onEdit != null || onDelete != null) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (onEdit != null)
                          IconButton(
                            onPressed: onEdit,
                            icon: const Icon(Icons.edit, size: 16),
                            color: const Color(0xFFB16CEA),
                            tooltip: 'Edit',
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            padding: EdgeInsets.zero,
                          ),
                        if (onDelete != null)
                          IconButton(
                            onPressed: onDelete,
                            icon: const Icon(Icons.delete, size: 16),
                            color: Colors.red,
                            tooltip: 'Delete',
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            padding: EdgeInsets.zero,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  
                  // Experience and Commission
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${staffMember.experienceYears} years',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${staffMember.commissionRate}% commission',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarWidget() {
    final avatarPath = staffMember.avatar!;
    
    print('Staff avatar path: $avatarPath');
    
    // Check if it's a URL (starts with http:// or https://)
    if (avatarPath.startsWith('http://') || avatarPath.startsWith('https://')) {
      print('Loading staff avatar from URL: $avatarPath');
      return CachedImageWidget(
        imageUrl: avatarPath,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        borderRadius: BorderRadius.circular(30),
        errorWidget: Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: Color(0xFFB16CEA),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(Icons.person, color: Colors.white),
          ),
        ),
        placeholder: Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: Color(0xFFB16CEA),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 2,
            ),
          ),
        ),
      );
    } else {
      // It's a local file path, use File
      print('Loading staff avatar from local file: $avatarPath');
      return FutureBuilder<bool>(
        future: File(avatarPath).exists(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data == true) {
            return Image.file(
              File(avatarPath),
              fit: BoxFit.cover,
              width: 60,
              height: 60,
              errorBuilder: (context, error, stackTrace) {
                print('Staff avatar file error: $error');
                return _buildFallbackAvatar();
              },
            );
          } else {
            print('Staff avatar file does not exist: $avatarPath');
            return _buildFallbackAvatar();
          }
        },
      );
    }
  }

  Widget _buildFallbackAvatar() {
    return Container(
      width: 60,
      height: 60,
      decoration: const BoxDecoration(
        color: Color(0xFFB16CEA),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          staffMember.name.isNotEmpty ? staffMember.name.toString()[0].toUpperCase() : '?',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.grey;
      case 'pending':
        return Colors.orange;
      case 'suspended':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
} 