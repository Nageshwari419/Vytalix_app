import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/profile_dropdown.dart';
import '../../widgets/user_avatar.dart';

import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/caregiver_provider.dart';
import '../home/notifications_screen.dart';

class CaregiversScreen extends StatefulWidget {
  final Function(dynamic)? onNavigate;
  const CaregiversScreen({super.key, this.onNavigate});

  @override
  State<CaregiversScreen> createState() => _CaregiversScreenState();
}

class _CaregiversScreenState extends State<CaregiversScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String _role = 'Family Member';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.user != null) {
        Provider.of<CaregiverProvider>(context, listen: false).fetchCaregivers(auth.user!.id);
      }
    });
  }

  void _showInviteDialog({bool forDoctor = false}) {
    if (forDoctor) {
      _role = 'Doctor';
    } else {
      _role = 'Family Member';
    }
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(forDoctor ? 'Invite Doctor' : 'Invite Caregiver', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.person)),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email)),
                    validator: (v) => v == null || !v.contains('@') ? 'Enter valid email' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: 'Phone (Optional)', prefixIcon: Icon(Icons.phone)),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _role,
                    items: ['Family Member', 'Doctor', 'Nurse', 'Friend'].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                    onChanged: (v) => setStateDialog(() => _role = v!),
                    decoration: const InputDecoration(labelText: 'Role', prefixIcon: Icon(Icons.badge)),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: _submitInvite,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white, // Ensure text is white
              ),
              child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _submitInvite() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final provider = Provider.of<CaregiverProvider>(context, listen: false);
    
    final success = await provider.inviteCaregiver({
      'user_id': auth.user!.id,
      'email': _emailController.text,
      'name': _nameController.text,
      'phone': _phoneController.text,
      'role': _role,
    });

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? 'Invitation Sent!' : 'Invitation Failed')),
      );
      _emailController.clear();
      _nameController.clear();
      _phoneController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final caregiverProvider = Provider.of<CaregiverProvider>(context);
    final caregivers = caregiverProvider.caregivers;
    final filteredCaregivers = caregivers.where((cg) => cg['caregiver_id'] != auth.user?.id).toList();
    final receivedInvitations = caregivers.where((cg) => cg['caregiver_id'] == auth.user?.id && cg['status'] == 'pending').toList();
    
    final doctors = filteredCaregivers.where((cg) => cg['role']?.toString().toLowerCase() == 'doctor').toList();
    final familyCaregivers = filteredCaregivers.where((cg) => cg['role']?.toString().toLowerCase() != 'doctor').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Care Team', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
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
                    onSecurityTap: widget.onNavigate != null ? () => widget.onNavigate!('security') : null,
                    onProfileTap: widget.onNavigate != null ? () => widget.onNavigate!('profile') : null,
                  ),
                  child: const UserAvatar(radius: 16),
                );
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Care Team', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
                    Text(
                      'Manage who can monitor and assist with your health', 
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                      overflow: TextOverflow.clip,
                    ),
                  ],
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showInviteDialog(forDoctor: false),
                      icon: const Icon(LucideIcons.userPlus, size: 16, color: Colors.white),
                      label: const Text('Invite Caregiver', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showInviteDialog(forDoctor: true),
                      icon: const Icon(LucideIcons.stethoscope, size: 16, color: Colors.white),
                      label: const Text('Invite Doctor', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            if (caregiverProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (filteredCaregivers.isEmpty && receivedInvitations.isEmpty)
              _buildEmptyState()
            else ...[
              if (receivedInvitations.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('Invitations Received', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange)),
                ),
                ...receivedInvitations.map((cg) => _buildCaregiverItem(cg, caregiverProvider)),
                const SizedBox(height: 24),
              ],
              if (doctors.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('Doctors', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF6C63FF))),
                ),
                ...doctors.map((cg) => _buildCaregiverItem(cg, caregiverProvider)),
                const SizedBox(height: 24),
              ],
              if (familyCaregivers.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('Caregivers', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[700])),
                ),
                ...familyCaregivers.map((cg) => _buildCaregiverItem(cg, caregiverProvider)),
              ],
            ],
            
            const SizedBox(height: 32),
            
            // Recent Activity Section
            Text('Recent Activity', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(LucideIcons.activity, color: Colors.grey[300], size: 48),
                    const SizedBox(height: 16),
                    Text('No recent activity', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[400])),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200, style: BorderStyle.solid),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.plus, color: Color(0xFF6C63FF), size: 32),
          ),
          const SizedBox(height: 24),
          Text('Add a Caregiver', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            'Invite a family member, friend, or healthcare\nprovider to help monitor your health journey',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () => _showInviteDialog(forDoctor: false),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Text('Invite Caregiver', style: GoogleFonts.poppins(color: const Color(0xFF1A1C1E), fontWeight: FontWeight.w600)),
              ),
              ElevatedButton(
                onPressed: () => _showInviteDialog(forDoctor: true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text('Invite Doctor', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCaregiverItem(dynamic cg, CaregiverProvider provider) {
    final name = cg['caregiver_name'] ?? cg['caregiver_email'] ?? 'Caregiver';
    final role = cg['role'] ?? 'Family Member';
    final status = cg['status'] ?? 'pending';
    final assignmentId = cg['_id'].toString();
    final auth = Provider.of<AuthProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFF6C63FF), child: Icon(Icons.person, color: Colors.white)),
        title: Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        subtitle: Text(role, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
        trailing: cg['caregiver_id'] == auth.user!.id && status == 'pending' 
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => provider.respondInvitation(assignmentId, 'active', auth.user!.id)),
                IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => provider.respondInvitation(assignmentId, 'rejected', auth.user!.id)),
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: status == 'active' ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.toUpperCase(), 
                    style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: status == 'active' ? Colors.green : Colors.orange)
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                  onPressed: () => provider.deleteCaregiver(assignmentId, auth.user!.id),
                ),
              ],
            ),
      ),
    );
  }
}
