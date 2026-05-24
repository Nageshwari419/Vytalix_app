import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../widgets/profile_dropdown.dart';
import '../../widgets/user_avatar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/health_provider.dart';
import '../../models/health_models.dart';
import 'package:flutter/material.dart'; 
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../home/notifications_screen.dart';

class ExercisePlanScreen extends StatefulWidget {
  final Function(dynamic)? onNavigate;
  const ExercisePlanScreen({super.key, this.onNavigate});

  @override
  State<ExercisePlanScreen> createState() => _ExercisePlanScreenState();
}

class _ExercisePlanScreenState extends State<ExercisePlanScreen> {
  String _formatTime(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return '00:00';
    try {
      final parts = timeStr.trim().split(':');
      if (parts.length < 2) return timeStr;
      final hour = int.parse(parts[0]);
      final min = parts[1].split(' ')[0];
      final ampm = hour >= 12 ? 'PM' : 'AM';
      final formattedHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '${formattedHour.toString().padLeft(2, '0')}:${min.padLeft(2, '0')} $ampm';
    } catch (e) {
      return timeStr;
    }
  }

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
    final allExercises = healthProvider.exercises;

    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    final exercises = allExercises.where((e) => e.date == null || e.date == todayStr).toList();

    // Calculate stats
    int completedCount = exercises.where((e) => e.completed).length;
    int totalMinutes = 0;
    int completedMinutes = 0;
    for (var ex in exercises) {
      int mins = int.tryParse(ex.duration?.replaceAll(RegExp(r'[^0-9]'), '') ?? '0') ?? 0;
      totalMinutes += mins;
      if (ex.completed) completedMinutes += mins;
    }
    double progress = exercises.isNotEmpty ? completedCount / exercises.length : 0.0;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Exercise', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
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
                    Text(
                      'Exercise Plan',
                      style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Safe and effective routines',
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () {
                        final auth = Provider.of<AuthProvider>(context, listen: false);
                        if (auth.user != null) {
                          healthProvider.generateAIPlan(auth.user!.id);
                        }
                      },
                      child: _buildActionButton(LucideIcons.sparkles, 'AI Suggest', const Color(0xFF6C63FF), isOutline: true),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            // Stats Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('${completedCount}/${exercises.length}', 'Exercises Done'),
                      _buildVerticalDivider(),
                      _buildStatItem('${completedMinutes}', 'Minutes Active'),
                      _buildVerticalDivider(),
                      _buildStatItem('0.0', 'km Walked'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress > 0 ? progress : 0.05,
                      backgroundColor: Colors.grey[100],
                      valueColor: const AlwaysStoppedAnimation(Color(0xFF6C63FF)),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text("Today's Workout", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1A1C1E))),
            const SizedBox(height: 20),
            
            if (healthProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (exercises.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text('No exercises planned for today.', style: GoogleFonts.poppins(color: Colors.grey)),
                ),
              )
            else
              ...exercises.map((ex) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildExerciseCard(
                  context,
                  ex.id,
                  ex.exerciseName,
                  ex.description ?? 'Personalized exercise for your health',
                  ex.duration ?? '15 min',
                  '${ex.calories ?? 0} cal',
                  ex.intensity ?? 'Moderate',
                  ex.completed,
                  ex.videoUrl,
                  ex.exerciseTime,
                  healthProvider,
                ),
              )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF1A1C1E))),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w500)),
      ],
    );
  }

  Future<void> _launchURL(String? urlString) async {
    if (urlString == null || urlString.isEmpty) return;
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch video link')),
        );
      }
    }
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 30,
      width: 1,
      color: Colors.grey[200],
    );
  }

  Widget _buildExerciseCard(BuildContext context, dynamic id, String title, String description, String duration, String calories, String intensity, bool isChecked, String? videoUrl, String? exerciseTime, HealthProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FE),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(
                    isChecked ? Icons.check_circle : LucideIcons.bike, 
                    color: const Color(0xFF6C63FF), 
                    size: 20
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title, 
                      style: GoogleFonts.poppins(
                        fontSize: 16, 
                        fontWeight: FontWeight.bold, 
                        color: const Color(0xFF1A1C1E),
                        decoration: isChecked ? TextDecoration.lineThrough : null
                      )
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description, 
                      style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600], height: 1.4)
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildExerciseIconStat(LucideIcons.clock, duration),
                        const SizedBox(width: 12),
                        _buildExerciseIconStat(LucideIcons.flame, calories),
                        const SizedBox(width: 12),
                        _buildIntensityPill(intensity),
                        if (exerciseTime != null && exerciseTime.isNotEmpty) ...[
                          const SizedBox(width: 12),
                          _buildExercisePill(_formatTime(exerciseTime), Colors.orange),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  GestureDetector(
                    onTap: () => provider.deleteExercise(id),
                    child: Icon(LucideIcons.trash2, size: 18, color: Colors.red[300]),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (picked != null) {
                        provider.updateExerciseTime(id, picked.format(context));
                      }
                    },
                    child: Icon(LucideIcons.calendarClock, size: 18, color: Colors.blue[400]),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (videoUrl != null && videoUrl.isNotEmpty)
                _buildSecondaryActionButton(LucideIcons.play, 'Watch on YouTube', () => _launchURL(videoUrl)),
              const SizedBox(width: 12),
              if (!isChecked)
                _buildPrimaryActionButton('Start', () => provider.updateExerciseStatus(id, true)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseIconStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildExercisePill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        text, 
        style: GoogleFonts.poppins(fontSize: 11, color: color, fontWeight: FontWeight.w600)
      ),
    );
  }

  Widget _buildIntensityPill(String intensity) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Text(
        intensity, 
        style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[800], fontWeight: FontWeight.w600)
      ),
    );
  }

  Widget _buildSecondaryActionButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: Colors.black),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black)),
          ],
        ),
      ),
    );
  }

  Widget _buildPrimaryActionButton(String label, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color, {bool isOutline = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isOutline ? Colors.transparent : color,
        borderRadius: BorderRadius.circular(10),
        border: isOutline ? Border.all(color: color.withOpacity(0.3)) : null,
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: isOutline ? color : Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isOutline ? color : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
