import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../widgets/profile_dropdown.dart';
import '../../widgets/user_avatar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/health_provider.dart';
import '../../models/health_models.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../home/notifications_screen.dart';
import '../../utils/time_utils.dart';
import 'dart:async';
import '../../utils/in_app_notifier.dart';

class MedicationsScreen extends StatefulWidget {
  final Function(dynamic)? onNavigate;
  const MedicationsScreen({super.key, this.onNavigate});

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).user;
      if (user != null) {
        Provider.of<HealthProvider>(context, listen: false).fetchHealthData(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final healthProvider = Provider.of<HealthProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final medicines = healthProvider.medicines;
    final profile = authProvider.profile;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Medications', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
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
                    Text('Medications', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
                    Text('Track your doses and adherence progress', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600])),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddMedicationDialog(context),
                  icon: Icon(LucideIcons.plus, size: 16, color: Colors.white),
                  label: const Text('Add Medication', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            // Adherence Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF00D1FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Weekly Adherence', style: GoogleFonts.poppins(color: Colors.white.withOpacity(0.8), fontSize: 14)),
                        const SizedBox(height: 4),
                        Text('95%', style: GoogleFonts.poppins(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: 0.95,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            valueColor: const AlwaysStoppedAnimation(Colors.white),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Only 1 dose missed this week! Keep it up!', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Container(
                    width: 80,
                    height: 80,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
                    child: Icon(LucideIcons.checkCircle2, color: Colors.white, size: 40),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            _buildAITipSection(),
            const SizedBox(height: 32),
            if (profile?.medications != null && profile!.medications!.trim().isNotEmpty) ...[
              Text('Registered Medications', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: profile.medications!
                    .split(',')
                    .where((m) => m.trim().isNotEmpty)
                    .map((med) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C63FF).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.15)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(LucideIcons.pill, color: Color(0xFF6C63FF), size: 14),
                              const SizedBox(width: 8),
                              Text(med.trim(), style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF1A1C1E), fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 32),
            ],
            Text('Daily Schedule', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            if (healthProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (medicines.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text('No medications scheduled for today.', style: GoogleFonts.poppins(color: Colors.grey)),
                ),
              )
            else
              ...medicines.map((med) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildMedicationCard(
                  med.id,
                  med.medicineName,
                  med.dosage ?? '1 dose',
                  med.reminderTime ?? '08:00',
                  med.completed,
                  healthProvider,
                ),
              )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAITipSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF6C63FF).withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(LucideIcons.sparkles, color: const Color(0xFF6C63FF), size: 20),
              const SizedBox(width: 12),
              Text('Smart Recommendation', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15)),
              const Spacer(),
              const Text('AI POWERED', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '"Taking Metformin with meals can help reduce stomach-related side effects. Always maintain at least a 12-hour gap between doses."',
            style: GoogleFonts.poppins(fontSize: 13, fontStyle: FontStyle.italic, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationCard(dynamic id, String title, String subtitle, String time, bool isChecked, HealthProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => provider.updateMedicineStatus(id, !isChecked),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: isChecked ? Colors.green : Colors.grey[400]!),
                color: isChecked ? Colors.green.withOpacity(0.1) : Colors.transparent,
              ),
              child: isChecked ? const Icon(Icons.check, size: 16, color: Colors.green) : const SizedBox(),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, decoration: isChecked ? TextDecoration.lineThrough : null)),
                Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
          ),
          Row(
            children: [
              Icon(LucideIcons.clock, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              Text(TimeUtils.formatTo12Hour(time), style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500])),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      title: Text('Delete Medication', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                      content: Text('Are you sure you want to delete "$title"?', style: GoogleFonts.poppins()),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey))),
                        ElevatedButton(
                          onPressed: () {
                            provider.deleteMedicine(id);
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          child: Text('Delete', style: GoogleFonts.poppins(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                },
                child: Icon(LucideIcons.trash2, size: 16, color: Colors.red[300]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddMedicationDialog(BuildContext context) {
    final nameController = TextEditingController();
    final dosageController = TextEditingController();
    String selectedTime24H = '08:00';
    final timeController = TextEditingController(text: TimeUtils.formatTo12Hour('08:00'));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Add Medication', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDialogTextField('Medicine Name', 'e.g. Paracetamol', nameController),
                  const SizedBox(height: 16),
                  _buildDialogTextField('Dosage', 'e.g. 500mg', dosageController),
                  const SizedBox(height: 16),
                  _buildDialogTextField(
                    'Reminder Time', 
                    'Select Time', 
                    timeController, 
                    icon: LucideIcons.clock,
                    readOnly: true,
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: int.parse(selectedTime24H.split(':')[0]),
                          minute: int.parse(selectedTime24H.split(':')[1]),
                        ),
                      );
                      if (picked != null) {
                        final h = picked.hour.toString().padLeft(2, '0');
                        final m = picked.minute.toString().padLeft(2, '0');
                        selectedTime24H = '$h:$m';
                        timeController.text = TimeUtils.formatTo12Hour('$h:$m');
                        setDialogState(() {}); // rebuild dialog content textfield
                      }
                    }
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey))),
              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.isEmpty) return;
                  
                  final auth = Provider.of<AuthProvider>(context, listen: false);
                  final health = Provider.of<HealthProvider>(context, listen: false);
                  
                  final data = {
                    'user_id': auth.user?.id,
                    'medicine_name': nameController.text,
                    'dosage': dosageController.text,
                    'reminder_time': selectedTime24H,
                    'completed': false,
                  };

                  final result = await health.addMedicine(data);
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(result['success'] == true ? 'Medication added!' : 'Failed: ${result['message']}', style: GoogleFonts.poppins()),
                        backgroundColor: result['success'] == true ? Colors.green : Colors.red,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
                child: Text('Save', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        }
      ),
    );
  }

  Widget _buildDialogTextField(String label, String hint, TextEditingController controller, {IconData? icon, bool readOnly = false, VoidCallback? onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[700])),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[400]),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
            suffixIcon: icon != null ? Icon(icon, size: 18, color: Colors.grey) : null,
          ),
          style: GoogleFonts.poppins(fontSize: 14),
        ),
      ],
    );
  }
}
