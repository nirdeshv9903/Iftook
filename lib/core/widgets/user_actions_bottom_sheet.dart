import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iftook/helpers/app_colors.dart';
import 'package:iftook/core/services/api_service.dart';
import 'dart:convert';

class UserActionsBottomSheet extends StatefulWidget {
  final String userId;
  final String userName;
  final String? userImage;
  final bool isBlocked;
  final VoidCallback? onUserBlocked;
  final VoidCallback? onUserUnblocked;

  const UserActionsBottomSheet({
    Key? key,
    required this.userId,
    required this.userName,
    this.userImage,
    this.isBlocked = false,
    this.onUserBlocked,
    this.onUserUnblocked,
  }) : super(key: key);

  @override
  _UserActionsBottomSheetState createState() => _UserActionsBottomSheetState();
}

class _UserActionsBottomSheetState extends State<UserActionsBottomSheet> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[600],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // User info
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundImage: widget.userImage != null && widget.userImage!.isNotEmpty
                      ? NetworkImage(widget.userImage!)
                      : null,
                  child: widget.userImage == null || widget.userImage!.isEmpty
                      ? Icon(Icons.person, color: Colors.white, size: 30)
                      : null,
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.userName,
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'User Actions',
                        style: GoogleFonts.manrope(
                          color: Colors.grey[400],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Divider(color: Colors.grey[700], height: 1),

          // Action buttons
          FutureBuilder<List<String>>(
            future: ApiService.getCurrentUserBlockedUsers(),
            builder: (context, snapshot) {
              final isBlocked = snapshot.hasData && 
                  snapshot.data!.contains(widget.userId);
              
              return Column(
                children: [
                  if (!isBlocked) ...[
                    _buildActionButton(
                      icon: Icons.block,
                      title: 'Block User',
                      subtitle: 'Block this user from contacting you',
                      color: Colors.red,
                      onTap: _showBlockConfirmation,
                    ),
                    Divider(color: Colors.grey[700], height: 1),
                  ],

                  _buildActionButton(
                    icon: Icons.report,
                    title: 'Report User',
                    subtitle: 'Report inappropriate behavior',
                    color: Colors.orange,
                    onTap: _showReportDialog,
                  ),

                  if (isBlocked) ...[
                    Divider(color: Colors.grey[700], height: 1),
                    _buildActionButton(
                      icon: Icons.block_outlined,
                      title: 'Unblock User',
                      subtitle: 'Allow this user to contact you again',
                      color: Colors.green,
                      onTap: _unblockUser,
                    ),
                  ],
                ],
              );
            },
          ),

          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.manrope(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.manrope(
          color: Colors.grey[400],
          fontSize: 12,
        ),
      ),
      onTap: isLoading ? null : onTap,
    );
  }

  void _showBlockConfirmation() {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          'Block User',
          style: GoogleFonts.manrope(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to block ${widget.userName}? They won\'t be able to send you meeting requests or messages.',
          style: GoogleFonts.manrope(
            color: Colors.grey[300],
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: GoogleFonts.manrope(color: Colors.grey[400]),
            ),
          ),
          ElevatedButton(
            onPressed: _blockUser,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Block',
              style: GoogleFonts.manrope(),
            ),
          ),
        ],
      ),
    );
  }

  void _showReportDialog() {
    final reasonController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedCategory = 'inappropriate';

    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          'Report User',
          style: GoogleFonts.manrope(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Container(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Category dropdown
              DropdownButtonFormField<String>(
                value: selectedCategory,
                dropdownColor: Colors.grey[800],
                style: GoogleFonts.manrope(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Category',
                  labelStyle: GoogleFonts.manrope(color: Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[600]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[600]!),
                  ),
                ),
                items: [
                  DropdownMenuItem(value: 'inappropriate', child: Text('Inappropriate Content')),
                  DropdownMenuItem(value: 'spam', child: Text('Spam')),
                  DropdownMenuItem(value: 'fake', child: Text('Fake Profile')),
                  DropdownMenuItem(value: 'harassment', child: Text('Harassment')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (value) {
                  selectedCategory = value!;
                },
              ),
              SizedBox(height: 16),
              
              // Reason field
              TextField(
                controller: reasonController,
                style: GoogleFonts.manrope(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Reason',
                  labelStyle: GoogleFonts.manrope(color: Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[600]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[600]!),
                  ),
                ),
              ),
              SizedBox(height: 16),
              
              // Description field
              TextField(
                controller: descriptionController,
                maxLines: 3,
                style: GoogleFonts.manrope(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Description (Optional)',
                  labelStyle: GoogleFonts.manrope(color: Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[600]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[600]!),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: GoogleFonts.manrope(color: Colors.grey[400]),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.trim().isEmpty) {
                Get.snackbar(
                  'Error',
                  'Please provide a reason for the report',
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }
              _reportUser(
                reasonController.text.trim(),
                descriptionController.text.trim(),
                selectedCategory,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Report',
              style: GoogleFonts.manrope(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _blockUser() async {
    setState(() => isLoading = true);
    
    try {
      final response = await ApiService.blockUser(widget.userId);
      
      if (response.statusCode == 200) {
        Get.back(); // Close confirmation dialog
        Get.back(); // Close bottom sheet
        Get.snackbar(
          'Success',
          'User blocked successfully and removed from friends list',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Call the callback to refresh data
        widget.onUserBlocked?.call();
      } else if (response.statusCode == 400) {
        // User is already blocked
        Get.back(); // Close confirmation dialog
        Get.back(); // Close bottom sheet
        Get.snackbar(
          'Already Blocked',
          'User is already blocked',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        
        // Call the callback to refresh data
        widget.onUserBlocked?.call();
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to block user');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _unblockUser() async {
    setState(() => isLoading = true);
    
    try {
      final response = await ApiService.unblockUser(widget.userId);
      
      if (response.statusCode == 200) {
        Get.back(); // Close bottom sheet
        Get.snackbar(
          'Success',
          'User unblocked successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        
        // Call the callback to refresh data
        widget.onUserUnblocked?.call();
      } else if (response.statusCode == 400) {
        // User is already unblocked
        Get.back(); // Close bottom sheet
        Get.snackbar(
          'Already Unblocked',
          'User is already unblocked',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        
        // Call the callback to refresh data
        widget.onUserUnblocked?.call();
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to unblock user');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _reportUser(String reason, String description, String category) async {
    setState(() => isLoading = true);
    
    try {
      final response = await ApiService.reportUser(
        widget.userId,
        reason,
        description,
        category,
      );
      
      if (response.statusCode == 200) {
        Get.back(); // Close report dialog
        Get.back(); // Close bottom sheet
        Get.snackbar(
          'Success',
          'User reported successfully. Our team will review the report.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to report user');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => isLoading = false);
    }
  }
} 