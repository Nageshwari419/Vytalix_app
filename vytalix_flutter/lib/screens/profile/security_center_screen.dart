import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../../widgets/profile_dropdown.dart';
import '../../widgets/user_avatar.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../home/notifications_screen.dart';

class SecurityCenterScreen extends StatefulWidget {
  final Function(dynamic)? onNavigate;
  const SecurityCenterScreen({super.key, this.onNavigate});

  @override
  State<SecurityCenterScreen> createState() => _SecurityCenterScreenState();
}

class _SecurityCenterScreenState extends State<SecurityCenterScreen> with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  int _securityScore = 0;
  String _securityLevel = 'Calculating...';
  List<dynamic> _events = [];
  Map<String, dynamic> _checks = {};
  int _selectedTab = 0; // 0 = Activity, 1 = Protection

  @override
  void initState() {
    super.initState();
    _fetchSecurityData();
  }

  Future<void> _fetchSecurityData() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final statusRes = await _apiService.get('/security?user_id=${user.id}');
      final eventsRes = await _apiService.get('/security/events?user_id=${user.id}');

      if (mounted) {
        if (statusRes.statusCode == 200 && eventsRes.statusCode == 200) {
          final statusData = jsonDecode(statusRes.body);
          final eventsData = jsonDecode(eventsRes.body);

          setState(() {
            _securityScore = statusData['score'] ?? 0;
            _securityLevel = statusData['level'] ?? 'Low';
            _events = eventsData['events'] ?? [];
            _checks = statusData['checks'] ?? {};
            _isLoading = false;
          });
        } else {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _sendOTPAndShowDialog() async {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.user;
    if (user == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final res = await authProvider.sendOTP(user.email);
    if (!mounted) return;
    Navigator.pop(context); // Close loading

    if (res['success'] == true) {
      _showEnterOTPDialog(user.email);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Failed to send OTP')));
    }
  }

  void _showEnterOTPDialog(String email) {
    final otpController = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Verify Email', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('We have sent an OTP code to $email.', style: GoogleFonts.poppins(fontSize: 13)),
            const SizedBox(height: 16),
            TextFormField(
              controller: otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '4-Digit OTP', prefixIcon: Icon(Icons.lock)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (otpController.text.isEmpty) return;
              final authProvider = context.read<AuthProvider>();
              
              showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator()));
              final res = await authProvider.verifyOTP(email, otpController.text);
              if (!mounted) return;
              Navigator.pop(context); // close loading

              if (res['success'] == true) {
                Navigator.pop(context); // close OTP Dialog
                setState(() => _isLoading = true);
                await _fetchSecurityData(); // Refresh data to show verified status!
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email Verified Successfully!')));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Invalid OTP')));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
            ),
            child: const Text('Verify'),
          ),
        ],
      ),
    );
  }

  void _sendPhoneOTPAndShowDialog() async {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.user;
    if (user == null || user.phone == null || user.phone!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add a phone number in your profile first.')));
      if (widget.onNavigate != null) widget.onNavigate!('profile');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final res = await authProvider.sendPhoneOTP(user.phone!);
    if (!mounted) return;
    Navigator.pop(context); // Close loading

    if (res['success'] == true) {
      _showEnterPhoneOTPDialog(user.phone!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Failed to send OTP')));
    }
  }

  void _showEnterPhoneOTPDialog(String phone) {
    final otpController = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Verify Phone', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('We have sent an SMS with a code to $phone.', style: GoogleFonts.poppins(fontSize: 13)),
            const SizedBox(height: 16),
            TextFormField(
              controller: otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '4-Digit OTP', prefixIcon: Icon(Icons.lock)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (otpController.text.isEmpty) return;
              final authProvider = context.read<AuthProvider>();
              
              showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator()));
              final res = await authProvider.verifyPhoneOTP(phone, otpController.text);
              if (!mounted) return;
              Navigator.pop(context); // close loading

              if (res['success'] == true) {
                Navigator.pop(context); // close OTP Dialog
                setState(() => _isLoading = true);
                await _fetchSecurityData(); // Refresh data to show verified status!
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Phone Verified Successfully!')));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Invalid OTP')));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
            ),
            child: const Text('Verify'),
          ),
        ],
      ),
    );
  }

  Color get _scoreColor {
    if (_securityScore >= 80) return const Color(0xFF00C853);
    if (_securityScore >= 60) return const Color(0xFF00D1FF);
    if (_securityScore >= 40) return Colors.orange;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Security Center', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
            },
            icon: const Icon(LucideIcons.bell, size: 20),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Builder(
              builder: (context) {
                final avatarKey = GlobalKey();
                return InkWell(
                  key: avatarKey,
                  onTap: () => showProfileDropdown(
                    context,
                    avatarKey,
                    onSettingsTap: widget.onNavigate != null ? () => widget.onNavigate!('settings') : null,
                    onSecurityTap: () {},
                    onProfileTap: widget.onNavigate != null ? () => widget.onNavigate!('profile') : null,
                  ),
                  child: const UserAvatar(radius: 16),
                );
              },
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSecurityData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Security Center', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
                        Text('Manage your account protection and monitor activity.', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() => _isLoading = true);
                      _fetchSecurityData().then((_) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Security status synced!', style: GoogleFonts.poppins()),
                              backgroundColor: const Color(0xFF1A1C1E),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      });
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: _buildActionButton(LucideIcons.refreshCcw, 'Sync Protection', const Color(0xFF1A1C1E)),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Score Card + Recommendations
              LayoutBuilder(
                builder: (context, constraints) {
                  bool isMobile = constraints.maxWidth < 600;
                  return isMobile 
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildScoreCard(),
                          const SizedBox(height: 24),
                          _buildRecommendationsColumn(),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 2, child: _buildScoreCard()),
                          const SizedBox(width: 24),
                          Expanded(flex: 1, child: _buildRecommendationsColumn()),
                        ],
                      );
                }
              ),
              const SizedBox(height: 32),

              // Tabs
              Row(
                children: [
                  _buildTab('Activity', LucideIcons.activity, 0),
                  const SizedBox(width: 32),
                  _buildTab('Protection', LucideIcons.shield, 1),
                ],
              ),
              const SizedBox(height: 24),

              // Tab Content
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _selectedTab == 0 ? _buildActivityTab() : _buildProtectionTab(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Score Card ──────────────────────────────────────────────
  Widget _buildScoreCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C1E),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text('Security Health', style: GoogleFonts.poppins(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _scoreColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _securityScore >= 80 ? 'Protected' : 'Action Required',
                  style: GoogleFonts.poppins(fontSize: 10, color: _scoreColor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Overview of your account protection state', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[400])),
          const SizedBox(height: 32),
          Row(
            children: [
              // Animated Score Circle
              SizedBox(
                width: 100,
                height: 100,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: _securityScore / 100.0),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 8,
                            backgroundColor: Colors.white.withOpacity(0.1),
                            valueColor: AlwaysStoppedAnimation(_scoreColor),
                          ),
                        ),
                        Text(
                          '${(value * 100).toInt()}%',
                          style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _securityLevel,
                    style: GoogleFonts.poppins(fontSize: 24, color: _scoreColor, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_checks.values.where((v) => v == true).length} of ${_checks.length} checks passed',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[400]),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Mini check indicators
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: _checks.entries.map((entry) {
              final label = _formatCheckLabel(entry.key);
              final passed = entry.value == true;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: (passed ? Colors.green : Colors.redAccent).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(passed ? LucideIcons.checkCircle : LucideIcons.xCircle, size: 14, color: passed ? Colors.green : Colors.redAccent),
                    const SizedBox(width: 6),
                    Text(label, style: GoogleFonts.poppins(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w500)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ─── Recommendations Column ─────────────────────────────────
  Widget _buildRecommendationsColumn() {
    final recommendations = <Map<String, dynamic>>[];

    if (_checks['emailVerified'] != true) {
      recommendations.add({
        'title': 'Verify Your Email',
        'subtitle': 'Confirm your email address to secure account recovery.',
        'icon': LucideIcons.mail,
        'color': Colors.orange,
        'action': 'Verify now',
      });
    }
    if (_checks['profileCompleted'] != true) {
      recommendations.add({
        'title': 'Complete Profile',
        'subtitle': 'Fill in your blood group, country and other health details.',
        'icon': LucideIcons.userCheck,
        'color': Colors.blue,
        'action': 'Go to Profile',
      });
    }
    if (_checks['hasPhone'] != true) {
      recommendations.add({
        'title': 'Add Phone Number',
        'subtitle': 'A phone number helps with account recovery.',
        'icon': LucideIcons.phone,
        'color': Colors.purple,
        'action': 'Add now',
      });
    } else if (_checks['phoneVerified'] != true) {
      recommendations.add({
        'title': 'Verify Phone Number',
        'subtitle': 'Confirm your phone number to secure account recovery.',
        'icon': LucideIcons.smartphone,
        'color': Colors.purple,
        'action': 'Verify now',
      });
    }
    if (recommendations.isEmpty) {
      recommendations.add({
        'title': 'All Clear!',
        'subtitle': 'Your account security is in great shape. Keep it up!',
        'icon': LucideIcons.shieldCheck,
        'color': Colors.green,
        'action': null,
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recommendations', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
        Text('How to improve your score', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
        const SizedBox(height: 20),
        ...recommendations.map((rec) => Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: _buildRecommendationItem(rec),
        )),
      ],
    );
  }

  Widget _buildRecommendationItem(Map<String, dynamic> rec) {
    return InkWell(
      onTap: rec['action'] != null ? () => _handleRecommendationTap(rec) : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (rec['color'] as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(rec['icon'] as IconData, color: rec['color'] as Color, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(rec['title'] as String, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold))),
              ],
            ),
            const SizedBox(height: 8),
            Text(rec['subtitle'] as String, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600], height: 1.5)),
            if (rec['action'] != null) ...[
              const SizedBox(height: 12),
              Text(
                '${rec['action']} ›',
                style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: rec['color'] as Color),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _handleRecommendationTap(Map<String, dynamic> rec) {
    final title = rec['title'] as String;
    if (title.contains('Profile') && widget.onNavigate != null) {
      widget.onNavigate!('profile'); // Navigate to profile
    } else if (title.contains('Verify Your Email')) {
      _sendOTPAndShowDialog();
    } else if (title.contains('Verify Phone Number')) {
      _sendPhoneOTPAndShowDialog();
    } else if (title.contains('Add Phone Number') && widget.onNavigate != null) {
      widget.onNavigate!('profile');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$title: Coming soon!', style: GoogleFonts.poppins()),
          backgroundColor: rec['color'] as Color,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ─── Tabs ───────────────────────────────────────────────────
  Widget _buildTab(String label, IconData icon, int index) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      borderRadius: BorderRadius.circular(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: isSelected ? const Color(0xFF1A1C1E) : Colors.grey),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? const Color(0xFF1A1C1E) : Colors.grey,
                ),
              ),
            ],
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 2,
            width: isSelected ? 70 : 0,
            margin: const EdgeInsets.only(top: 4),
            color: const Color(0xFF1A1C1E),
          ),
        ],
      ),
    );
  }

  Future<void> _revokeSession(String eventId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Revoke Session', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to log out from this device?', style: GoogleFonts.poppins()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final res = await _apiService.post('/security/events/$eventId/revoke', {});
      if (res.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Session remote logout successful.')));
        }
        await _fetchSecurityData();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to logout session.')));
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  // ─── Activity Tab ───────────────────────────────────────────
  Widget _buildActivityTab() {
    return Container(
      key: const ValueKey('activity'),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Security Events', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
              Text('${_events.length} events', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 24),
          if (_events.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48.0),
                child: Column(
                  children: [
                    Icon(LucideIcons.shieldCheck, size: 48, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text('No recent activity detected.', style: GoogleFonts.poppins(color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text('Activities like logins and updates will appear here.', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[400])),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _events.length,
              separatorBuilder: (context, index) => const Divider(height: 32),
              itemBuilder: (context, index) {
                final event = _events[index];
                return _buildSecurityEvent(event);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSecurityEvent(Map<String, dynamic> event) {
    final type = (event['eventType'] ?? 'unknown') as String;
    final status = (event['status'] ?? 'info') as String;
    final ip = event['ip'] ?? 'Unknown';
    String date = 'Recent';
    if (event['createdAt'] != null) {
      try {
        date = DateFormat('MMM dd, yyyy HH:mm').format(DateTime.parse(event['createdAt']));
      } catch (_) {}
    }

    Color statusColor = status == 'success' ? Colors.green : (status == 'warning' ? Colors.orange : (status == 'revoked' ? Colors.grey : Colors.blue));
    IconData icon;
    if (type.contains('login')) {
      icon = LucideIcons.logIn;
    } else if (type.contains('register')) {
      icon = LucideIcons.userPlus;
    } else if (type.contains('profile')) {
      icon = LucideIcons.user;
    } else if (type.contains('password')) {
      icon = LucideIcons.key;
    } else {
      icon = LucideIcons.shield;
    }

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: statusColor.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, size: 18, color: statusColor),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatEventType(type),
                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              Text('IP: $ip', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600])),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(status.toUpperCase(), style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
        ),
        const SizedBox(width: 12),
        Text(date, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[400])),
        if (type.contains('login') && status == 'success' && event['_id'] != null) ...[
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(LucideIcons.power, size: 16, color: Colors.redAccent),
            onPressed: () => _revokeSession(event['_id']),
            tooltip: 'Logout from this device',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ],
    );
  }

  // ─── Protection Tab ─────────────────────────────────────────
  Widget _buildProtectionTab() {
    return Container(
      key: const ValueKey('protection'),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Protection Settings', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Review and manage the security features on your account.', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
          const SizedBox(height: 24),

          _buildProtectionItem(
            icon: LucideIcons.mail,
            title: 'Email Verification',
            subtitle: 'Your email address is ${_checks['emailVerified'] == true ? "verified" : "not verified yet"}.',
            isEnabled: _checks['emailVerified'] == true,
            onTap: () {
              if (_checks['emailVerified'] != true) {
                _sendOTPAndShowDialog();
              }
            },
          ),
          const Divider(height: 32),

          _buildProtectionItem(
            icon: LucideIcons.user,
            title: 'Profile Completion',
            subtitle: _checks['profileCompleted'] == true
                ? 'Your health profile is complete.'
                : 'Complete your profile for better protection.',
            isEnabled: _checks['profileCompleted'] == true,
            onTap: () {
              if (_checks['profileCompleted'] != true && widget.onNavigate != null) {
                widget.onNavigate!('profile'); // Profile screen is usually indexed as 8 based on other screens
              }
            },
          ),
          const Divider(height: 32),

          _buildProtectionItem(
            icon: LucideIcons.phone,
            title: 'Phone Number',
            subtitle: _checks['phoneVerified'] == true
                ? 'Your phone number is verified.'
                : (_checks['hasPhone'] == true ? 'Verify your phone number for extra security.' : 'Add a phone number for extra security.'),
            isEnabled: _checks['phoneVerified'] == true,
            onTap: () {
              if (_checks['phoneVerified'] == true && _checks['hasPhone'] == true) return;
              if (_checks['hasPhone'] == true) {
                _sendPhoneOTPAndShowDialog();
              } else if (widget.onNavigate != null) {
                widget.onNavigate!('profile'); // Navigation to profile to add phone
              }
            },
          ),
          const Divider(height: 32),

          _buildProtectionItem(
            icon: LucideIcons.activity,
            title: 'Recent Activity',
            subtitle: _checks['hasActivity'] == true
                ? 'Your account has recent activity logged.'
                : 'No recent activity — this may indicate an issue.',
            isEnabled: _checks['hasActivity'] == true,
            onTap: () => setState(() => _selectedTab = 0),
          ),
          const Divider(height: 32),

          _buildProtectionItem(
            icon: LucideIcons.fingerprint,
            title: 'Biometric Authentication',
            subtitle: 'Use fingerprint or face recognition for quick, secure access.',
            isEnabled: false,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Biometrics coming soon!', style: GoogleFonts.poppins()), backgroundColor: Colors.blue, behavior: SnackBarBehavior.floating),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProtectionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isEnabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (isEnabled ? Colors.green : Colors.grey).withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 20, color: isEnabled ? Colors.green : Colors.grey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
                Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isEnabled ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isEnabled ? 'Active' : 'Set up',
              style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: isEnabled ? Colors.green : Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ────────────────────────────────────────────────
  Widget _buildActionButton(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
        ],
      ),
    );
  }

  String _formatCheckLabel(String key) {
    switch (key) {
      case 'emailVerified': return 'Email';
      case 'profileCompleted': return 'Profile';
      case 'hasActivity': return 'Activity';
      case 'hasPhone': return 'Phone';
      default: return key;
    }
  }

  String _formatEventType(String type) {
    return type
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '')
        .join(' ');
  }
}

