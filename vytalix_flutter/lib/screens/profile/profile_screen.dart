import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/profile_dropdown.dart';
import '../../widgets/user_avatar.dart';
import '../home/notifications_screen.dart';

class ProfileScreen extends StatelessWidget {
  final Function(dynamic)? onNavigate;
  const ProfileScreen({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return _ProfileBody(onNavigate: onNavigate);
  }
}

class _ProfileBody extends StatefulWidget {
  final Function(dynamic)? onNavigate;
  const _ProfileBody({this.onNavigate});

  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();
  final _bloodGroupController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    // Fetch latest from server
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchProfile();
    });
  }

  Future<void> _fetchProfile() async {
    final auth = context.read<AuthProvider>();
    final result = await auth.fetchProfile();
    if (mounted) {
      if (result['success']) {
        _loadUserData();
      } else if (result['message'] != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load profile: ${result['message']}', style: GoogleFonts.poppins()),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _loadUserData() {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    final profile = auth.profile;
    
    if (user != null) {
      final names = user.fullName.split(' ');
      final first = names.isNotEmpty ? names.first : '';
      final last = names.length > 1 ? names.skip(1).join(' ') : '';
      
      if (_firstNameController.text != first) _firstNameController.text = first;
      if (_lastNameController.text != last) _lastNameController.text = last;
      if (_emailController.text != user.email) _emailController.text = user.email;
      
      // Use profile data with fallbacks to user data
      final phone = profile?.phone ?? user.phone ?? '';
      if (_phoneController.text != phone) _phoneController.text = phone;
      if (_dobController.text != (profile?.dateOfBirth ?? '')) _dobController.text = profile?.dateOfBirth ?? '';
      if (_bloodGroupController.text != (profile?.bloodGroup ?? '')) _bloodGroupController.text = profile?.bloodGroup ?? '';
      if (_cityController.text != (profile?.district ?? '')) _cityController.text = profile?.district ?? '';
      if (_stateController.text != (profile?.state ?? '')) _stateController.text = profile?.state ?? '';
      if (_countryController.text != (profile?.country ?? '')) _countryController.text = profile?.country ?? '';
      if (_emergencyNameController.text != (profile?.emergencyContactName ?? '')) _emergencyNameController.text = profile?.emergencyContactName ?? '';
      if (_emergencyPhoneController.text != (profile?.emergencyContactPhone ?? '')) _emergencyPhoneController.text = profile?.emergencyContactPhone ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isLoading = auth.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('My Profile', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: auth.isLoading ? null : () async {
              await _fetchProfile();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Profile data refreshed', style: GoogleFonts.poppins()), behavior: SnackBarBehavior.floating),
                );
              }
            }, 
            icon: auth.isLoading 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(LucideIcons.refreshCw, size: 20)
          ),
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
                    onSecurityTap: widget.onNavigate != null ? () => widget.onNavigate!('security') : null,
                    onProfileTap: () {}, // Already on Profile
                  ),
                  child: const UserAvatar(radius: 16),
                );
              },
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isWide = constraints.maxWidth > 900;
          
          return RefreshIndicator(
            onRefresh: () async {
              await _fetchProfile();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Text('My Profile', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
                Text('Manage your personal and medical information', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600])),
                const SizedBox(height: 32),
                
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 1, child: _buildProfileAvatarCard()),
                      const SizedBox(width: 24),
                      Expanded(flex: 2, child: _buildPersonalInformationCard()),
                    ],
                  )
                else
                  Column(
                    children: [
                      _buildProfileAvatarCard(),
                      const SizedBox(height: 24),
                      _buildPersonalInformationCard(),
                    ],
                  ),
                
                const SizedBox(height: 24),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _buildMedicalCard()),
                      const SizedBox(width: 24),
                      Expanded(flex: 1, child: _buildAllergiesCard()),
                    ],
                  )
                else
                  Column(
                    children: [
                      _buildMedicalCard(),
                      const SizedBox(height: 24),
                      _buildAllergiesCard(),
                    ],
                  ),
                  
                const SizedBox(height: 24),
                _buildCareTeamCard(),
                const SizedBox(height: 24),
                _buildSecurityCard(),
                const SizedBox(height: 48),
              ],
            ),
          ),
        );
      },
    ),
  );
}

  Widget _buildProfileAvatarCard() {
    final user = context.watch<AuthProvider>().user;
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE0E0E0),
                  border: Border.all(color: Colors.grey.shade100, width: 4),
                ),
                child: (user?.profilePhoto != null && user!.profilePhoto!.isNotEmpty)
                  ? ClipOval(
                      child: Image.memory(
                        base64Decode(user!.profilePhoto!),
                        fit: BoxFit.cover,
                        width: 120,
                        height: 120,
                      ),
                    )
                  : Icon(Icons.person, size: 60, color: Colors.grey[600]),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Color(0xFF1A1C1E), shape: BoxShape.circle),
                  child: Icon(LucideIcons.camera, color: Colors.white, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(user?.fullName ?? 'Edith', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
          Text('Member since ${user?.createdAt != null ? DateFormat('MMM yyyy').format(DateTime.parse(user!.createdAt!)) : 'Feb 2026'}', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[500])),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFF6C63FF).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text('Active', style: GoogleFonts.poppins(color: const Color(0xFF6C63FF), fontSize: 13, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 40),
          _buildInfoRow(LucideIcons.mail, _emailController.text),
          const SizedBox(height: 20),
          _buildInfoRow(LucideIcons.phone, _phoneController.text),
          const SizedBox(height: 20),
          _buildInfoRow(LucideIcons.mapPin, '${_cityController.text}, ${_stateController.text}, ${_countryController.text}'),
          const SizedBox(height: 20),
          _buildInfoRow(LucideIcons.cake, 'Born: ${_dobController.text}'),
        ],
      ),
    );
  }

  Widget _buildPersonalInformationCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.user, color: Color(0xFF6C63FF), size: 22),
                const SizedBox(width: 12),
                Text('Personal Information', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Text('Update your personal details', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[500])),
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(child: _buildTextField('First Name', _firstNameController)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField('Last Name', _lastNameController)),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _buildTextField('Email', _emailController)),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField('Phone', _phoneController)),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(child: _buildTextField('Date of Birth', _dobController, suffix: Icon(LucideIcons.calendar, size: 18, color: Colors.grey))),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField('Blood Group', _bloodGroupController)),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(flex: 2, child: _buildTextField('City', _cityController)),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: _buildTextField('State', _stateController)),
                const SizedBox(width: 12),
                Expanded(flex: 1, child: _buildTextField('Country', _countryController)),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _buildTextField('Emergency Contact Name', _emergencyNameController, suffix: Icon(LucideIcons.user, size: 18, color: Colors.grey))),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField('Emergency Contact Phone', _emergencyPhoneController, suffix: Icon(LucideIcons.phone, size: 18, color: Colors.grey))),
              ],
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _isSaving ? null : _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Save Changes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  bool _isSaving = false;

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      
      final auth = context.read<AuthProvider>();
      final data = {
        'user_id': auth.user?.id,
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'dateOfBirth': _dobController.text,
        'blood_group': _bloodGroupController.text,
        'district': _cityController.text,
        'state': _stateController.text,
        'country': _countryController.text,
        'emergency_contact_name': _emergencyNameController.text,
        'emergency_contact_phone': _emergencyPhoneController.text,
      };

      final result = await auth.updateProfile(data);
      
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? (result['success'] ? 'Profile updated!' : 'Update failed'), style: GoogleFonts.poppins()),
            backgroundColor: result['success'] ? Colors.green : Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _buildMedicalCard() {
    final profile = context.watch<AuthProvider>().profile;
    return Container(
      padding: const EdgeInsets.all(32),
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
              Icon(LucideIcons.heart, color: const Color(0xFFFF5252), size: 22),
              const SizedBox(width: 12),
              Text('Medical Condition / Medication', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 32),
          Text('CONDITIONS', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 1.2)),
          const SizedBox(height: 16),
          if (profile?.medicalConditions != null && profile!.medicalConditions!.isNotEmpty)
            ...profile.medicalConditions!.split(',').map((cond) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(cond.trim(), style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF1A1C1E), fontWeight: FontWeight.w500)),
                )).toList()
          else
            Text('No conditions added yet', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500])),
          const SizedBox(height: 20),
          _buildAddButton('Add Condition'),
          const SizedBox(height: 40),
          Text('CURRENT MEDICATIONS', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 1.2)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.link, color: const Color(0xFFFF5252), size: 18),
                    const SizedBox(width: 10),
                    Text('Medications', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                if (profile?.medications != null && profile!.medications!.isNotEmpty)
                  ...profile.medications!.split(',').map((med) => Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _buildMedicationItem(med.trim(), 'As prescribed'),
                      )).toList()
                else
                  Center(child: Text('No medications listed', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[500], fontWeight: FontWeight.w500))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllergiesCard() {
    return Container(
      padding: const EdgeInsets.all(32),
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
              const Icon(LucideIcons.alertTriangle, color: Color(0xFFFFB300), size: 22),
              const SizedBox(width: 12),
              Text('Allergies', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          Text('No allergies added yet', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500])),
          const SizedBox(height: 32),
          _buildAddButton('Add Allergy'),
        ],
      ),
    );
  }

  Widget _buildCareTeamCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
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
              const Icon(LucideIcons.users, color: Color(0xFF6C63FF), size: 22),
              const SizedBox(width: 12),
              Text('Care Team', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 32),
          Center(
            child: Column(
              children: [
                Icon(LucideIcons.users, color: Colors.grey[300], size: 48),
                const SizedBox(height: 16),
                Text('No caregivers assigned', style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[400])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {Widget? suffix}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: const Color(0xFF1A1C1E))),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF8F9FA),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade100)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade100)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1)),
            suffixIcon: suffix,
          ),
          style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF1A1C1E)),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text, 
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w400),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildAddButton(String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, style: BorderStyle.solid),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.plus, size: 18, color: Color(0xFF1A1C1E)),
          const SizedBox(width: 10),
          Text(label, style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF1A1C1E), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMedicationItem(String name, String dose) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFF6C63FF).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: const Icon(LucideIcons.link, color: Color(0xFF6C63FF), size: 16),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1C1E))),
                const SizedBox(height: 2),
                Text(dose, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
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
              const Icon(LucideIcons.shieldAlert, color: Color(0xFF6C63FF), size: 18),
              const SizedBox(width: 12),
              Text('Security Center', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Manage account protection and monitor activity', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: widget.onNavigate != null ? () => widget.onNavigate!('security') : null,
              icon: const Icon(LucideIcons.shield, size: 16, color: Colors.white),
              label: const Text('Go to Security Center', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _bloodGroupController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }
}
