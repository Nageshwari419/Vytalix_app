import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/profile_dropdown.dart';
import '../../widgets/user_avatar.dart';
import '../home/notifications_screen.dart';

class SettingsScreen extends StatefulWidget {
  final Function(dynamic)? onNavigate;
  const SettingsScreen({super.key, this.onNavigate});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _medReminders = true;
  bool _exerciseReminders = true;
  bool _dietUpdates = true;
  bool _caregiverAlerts = true;
  
  bool _twoFactor = false;
  bool _biometricLogin = true;
  String _language = 'English';
  String _timezone = 'Eastern Time (ET)';
  String _dateFormat = 'MM/DD/YYYY';
  
  bool _darkMode = false;
  bool _voiceAnnouncements = false;
  bool _highContrast = false;
  String _textSize = 'Medium';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Settings', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
            },
            icon: const Icon(LucideIcons.bell, size: 20),
          ),
          Builder(
            builder: (context) {
              final profileKey = GlobalKey();
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: InkWell(
                  key: profileKey,
                  onTap: () => showProfileDropdown(
                    context, 
                    profileKey,
                    onSettingsTap: () {}, // Already on Settings
                    onSecurityTap: widget.onNavigate != null ? () => widget.onNavigate!('security') : null,
                    onProfileTap: widget.onNavigate != null ? () => widget.onNavigate!('profile') : null,
                  ),
                  child: const UserAvatar(radius: 16),
                ),
              );
            }
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isWide = constraints.maxWidth > 800;
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isWide) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildNotificationsCard()),
                      const SizedBox(width: 24),
                      Expanded(child: _buildAccessibilityCard()),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildLanguageCard()),
                      const SizedBox(width: 24),
                      Expanded(child: _buildPrivacyCard()),
                    ],
                  ),
                ] else ...[
                  _buildNotificationsCard(),
                  const SizedBox(height: 24),
                  _buildAccessibilityCard(),
                  const SizedBox(height: 24),
                  _buildLanguageCard(),
                  const SizedBox(height: 24),
                  _buildPrivacyCard(),
                ],
                const SizedBox(height: 24),
                _buildDataManagementCard(isWide),
                const SizedBox(height: 48),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.bell, color: Color(0xFF6C63FF), size: 20),
              const SizedBox(width: 12),
              Text('Notifications', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          Text('Manage how you receive alerts', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
          const SizedBox(height: 24),
          _buildSwitchRow('Medication Reminders', 'Get notified for medication times', _medReminders, (v) => setState(() => _medReminders = v)),
          const Divider(height: 32),
          _buildSwitchRow('Exercise Reminders', 'Daily exercise notifications', _exerciseReminders, (v) => setState(() => _exerciseReminders = v)),
          const Divider(height: 32),
          _buildSwitchRow('Diet Plan Updates', 'Meal time notifications', _dietUpdates, (v) => setState(() => _dietUpdates = v)),
          const Divider(height: 32),
          _buildSwitchRow('Caregiver Alerts', 'Notify caregivers of important events', _caregiverAlerts, (v) => setState(() => _caregiverAlerts = v)),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(LucideIcons.bell, size: 16),
              label: const Text('Enable & Test Notifications'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                side: BorderSide(color: Colors.grey.shade200),
                foregroundColor: const Color(0xFF1A1C1E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccessibilityCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.eye, color: Color(0xFF6C63FF), size: 20),
              const SizedBox(width: 12),
              Text('Accessibility', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          Text('Customize display and audio settings', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
          const SizedBox(height: 24),
          _buildDropdownField('Text Size', _textSize, ['Small', 'Medium', 'Large', 'Extra Large'], (v) => setState(() => _textSize = v!)),
          const SizedBox(height: 24),
          _buildSimpleSwitchRow('Dark Mode', LucideIcons.moon, _darkMode, (v) => setState(() => _darkMode = v)),
          const SizedBox(height: 16),
          _buildSimpleSwitchRow('Voice Announcements', LucideIcons.volume2, _voiceAnnouncements, (v) => setState(() => _voiceAnnouncements = v)),
          const SizedBox(height: 16),
          _buildSimpleSwitchRow('High Contrast', LucideIcons.contrast, _highContrast, (v) => setState(() => _highContrast = v)),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildLanguageCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.globe, color: Color(0xFF6C63FF), size: 20),
              const SizedBox(width: 12),
              Text('Language & Region', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          Text('Set your preferred language and timezone', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
          const SizedBox(height: 24),
          _buildDropdownField('Language', _language, ['English', 'Spanish', 'French', 'Hindi'], (v) => setState(() => _language = v!)),
          const SizedBox(height: 20),
          _buildDropdownField('Timezone', _timezone, ['Eastern Time (ET)', 'Pacific Time (PT)', 'GMT', 'IST'], (v) => setState(() => _timezone = v!)),
          const SizedBox(height: 20),
          _buildDropdownField('Date Format', _dateFormat, ['MM/DD/YYYY', 'DD/MM/YYYY', 'YYYY/MM/DD'], (v) => setState(() => _dateFormat = v!)),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.shield, color: Color(0xFF6C63FF), size: 20),
              const SizedBox(width: 12),
              Text('Privacy & Security', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          Text('Manage your account security', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
          const SizedBox(height: 24),
          _buildSwitchRow('Two-Factor Authentication', 'Add extra security', _twoFactor, (v) => setState(() => _twoFactor = v)),
          const Divider(height: 32),
          _buildSwitchRow('Biometric Login', 'Use fingerprint or face', _biometricLogin, (v) => setState(() => _biometricLogin = v)),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: widget.onNavigate != null ? () => widget.onNavigate!('security') : null,
              icon: const Icon(LucideIcons.shieldAlert, size: 16, color: Colors.white),
              label: const Text('Open Security Center', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(LucideIcons.lock, size: 16),
              label: const Text('Change Password'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                side: BorderSide(color: Colors.grey.shade200),
                foregroundColor: const Color(0xFF1A1C1E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataManagementCard(bool isWide) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.download, color: Color(0xFF6C63FF), size: 20),
              const SizedBox(width: 12),
              Text('Data Management', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          Text('Export or delete your data', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
          const SizedBox(height: 24),
          if (isWide)
            Row(
              children: [
                Expanded(child: _buildSecondaryButton(LucideIcons.share2, 'Export Health Data')),
                const SizedBox(width: 16),
                Expanded(child: _buildSecondaryButton(LucideIcons.download, 'Download Medical Records')),
                const SizedBox(width: 16),
                Expanded(child: _buildDangerButton(LucideIcons.trash2, 'Delete Account')),
              ],
            )
          else
            Column(
              children: [
                _buildSecondaryButton(LucideIcons.share2, 'Export Health Data'),
                const SizedBox(height: 12),
                _buildSecondaryButton(LucideIcons.download, 'Download Medical Records'),
                const SizedBox(height: 12),
                _buildDangerButton(LucideIcons.trash2, 'Delete Account'),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDropdownField(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: items.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value, style: GoogleFonts.poppins(fontSize: 14)),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSecondaryButton(IconData icon, String label) {
    return OutlinedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: Colors.grey.shade200),
        foregroundColor: const Color(0xFF1A1C1E),
      ),
    );
  }

  Widget _buildDangerButton(IconData icon, String label) {
    return OutlinedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 16, color: Colors.red),
      label: Text(label, style: const TextStyle(color: Colors.red)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: Colors.red.withOpacity(0.2)),
        backgroundColor: Colors.red.withOpacity(0.05),
      ),
    );
  }

  Widget _buildSwitchRow(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
              Text(subtitle, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500])),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFF6C63FF),
        ),
      ],
    );
  }

  Widget _buildSimpleSwitchRow(String title, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: const Color(0xFF1A1C1E)),
            const SizedBox(width: 12),
            Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFF6C63FF),
        ),
      ],
    );
  }
}
