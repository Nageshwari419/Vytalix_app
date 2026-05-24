import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';

class ProfileDropdown extends StatelessWidget {
  final VoidCallback? onSettingsTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onSecurityTap;
  final VoidCallback? onSignOut;

  const ProfileDropdown({
    super.key,
    this.onSettingsTap,
    this.onProfileTap,
    this.onSecurityTap,
    this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Material(
      color: Colors.transparent,
      child: Container(
        width: 240,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // User Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.blueGrey,
                    backgroundImage: (user?.profilePhoto != null && user!.profilePhoto!.isNotEmpty)
                      ? MemoryImage(base64Decode(user!.profilePhoto!))
                      : null,
                    child: (user?.profilePhoto == null || user!.profilePhoto!.isEmpty)
                      ? Text(
                          user?.fullName?.substring(0, 1).toUpperCase() ?? 'U',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        )
                      : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'User Name',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: const Color(0xFF1A1C1E),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          user?.email ?? 'user@email.com',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            
            // Menu Items
            _buildMenuItem(LucideIcons.user, 'Profile', onProfileTap),
            _buildMenuItem(LucideIcons.settings, 'Settings', onSettingsTap),
            
            const Divider(height: 1),
            
            // Sign Out
            _buildMenuItem(
              LucideIcons.logOut, 
              'Sign out', 
              onSignOut,
              isDestructive: true,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String label, VoidCallback? onTap, {bool isDestructive = false}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              icon, 
              size: 20, 
              color: isDestructive ? Colors.red : Colors.grey[600],
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDestructive ? Colors.red : const Color(0xFF1A1C1E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Global Helper to show the dropdown
void showProfileDropdown(BuildContext context, GlobalKey buttonKey, {
  VoidCallback? onSettingsTap,
  VoidCallback? onProfileTap,
  VoidCallback? onSecurityTap,
}) {
  final RenderBox renderBox = buttonKey.currentContext!.findRenderObject() as RenderBox;
  final offset = renderBox.localToGlobal(Offset.zero);

  // Capture the outer navigator and auth provider BEFORE opening the dialog
  final outerNavigator = Navigator.of(context);
  final authProvider = Provider.of<AuthProvider>(context, listen: false);

  showDialog(
    context: context,
    barrierColor: Colors.transparent,
    builder: (dialogContext) {
      return Stack(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(dialogContext),
            child: Container(color: Colors.transparent),
          ),
          Positioned(
            top: offset.dy + renderBox.size.height + 8,
            right: 24,
            child: ProfileDropdown(
              onSettingsTap: () {
                Navigator.pop(dialogContext);
                if (onSettingsTap != null) onSettingsTap();
              },
              onProfileTap: () {
                Navigator.pop(dialogContext);
                if (onProfileTap != null) onProfileTap();
              },
              onSecurityTap: () {
                Navigator.pop(dialogContext);
                if (onSecurityTap != null) onSecurityTap();
              },
              onSignOut: () {
                Navigator.pop(dialogContext); // Close dropdown
                Future.microtask(() async {
                  await authProvider.logout(); // Clear user data
                  outerNavigator.pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                });
              },
            ),
          ),
        ],
      );
    },
  );
}
