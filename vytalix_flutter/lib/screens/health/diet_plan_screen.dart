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

class DietPlanScreen extends StatefulWidget {
  final Function(dynamic)? onNavigate;
  const DietPlanScreen({super.key, this.onNavigate});

  @override
  State<DietPlanScreen> createState() => _DietPlanScreenState();
}

class _DietPlanScreenState extends State<DietPlanScreen> {
  String _activeTab = 'Breakfast';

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
    final allDiets = healthProvider.diets;
    
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    final todayDiets = allDiets.where((d) => d.date == null || d.date == todayStr).toList();

    final diets = todayDiets.where((d) {
      final type = (d.mealType ?? '').trim().toLowerCase();
      final active = _activeTab.trim().toLowerCase();
      return type == active || 
             (active.contains('supper') && type.contains('supper')) || 
             (active.contains('dinner') && type.contains('dinner'));
    }).toList();

    // Calculate progress
    double totalCalories = 0;
    double completedCalories = 0;
    double totalProtein = 0;
    double completedProtein = 0;

    for (var d in todayDiets) {
      double cal = d.calories.toDouble();
      totalCalories += cal;
      if (d.completed) completedCalories += cal;

      // Parse protein string e.g. "10g"
      double prot = double.tryParse(d.protein.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
      totalProtein += prot;
      if (d.completed) completedProtein += prot;
    }

    double calProgress = totalCalories > 0 ? completedCalories / totalCalories : 0.0;
    double protProgress = totalProtein > 0 ? completedProtein / totalProtein : 0.0;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Diet Plan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              final auth = Provider.of<AuthProvider>(context, listen: false);
              if (auth.user != null) {
                Provider.of<HealthProvider>(context, listen: false).generateAIPlan(auth.user!.id);
              }
            }, 
            icon: const Icon(LucideIcons.sparkles, size: 20, color: Color(0xFF6C63FF)),
            tooltip: 'Regenerate AI Plan',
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
                      'Your Diet Plan',
                      style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Personalized nutrition guidance',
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
            
            // Nutrient Summaries
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildNutrientCard('Calories', '${completedCalories.toInt()}/${totalCalories.toInt()}', 'kcal', calProgress, const Color(0xFF6C63FF)),
                  const SizedBox(width: 16),
                  _buildNutrientCard('Protein', '${completedProtein.toInt()}/${totalProtein.toInt()}', 'g', protProgress, const Color(0xFF6C63FF)),
                  const SizedBox(width: 16),
                  _buildNutrientCard('Water', '0/8', 'cups', 0.0, const Color(0xFF6C63FF)),
                  const SizedBox(width: 16),
                  _buildNutrientCard('Fiber', '0/28', 'g', 0.0, const Color(0xFF6C63FF)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Meal Plan Section
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Today's Meal Plan", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  
                  // Custom Tabs
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildTab('Breakfast'),
                        _buildTab('Lunch'),
                        _buildTab('Supper(Dinner)'),
                        _buildTab('Snacks'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  if (healthProvider.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (diets.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text('No $_activeTab planned for today.', style: GoogleFonts.poppins(color: Colors.grey)),
                      ),
                    )
                  else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            diets.first.planTitle ?? 'Personalized $_activeTab', 
                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A1C1E)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Row(
                          children: [
                            Icon(LucideIcons.clock, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              TimeUtils.formatTo12Hour(diets.first.mealTime), 
                              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ...diets.map((diet) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildMealItem(
                        diet.id,
                        diet.foodItems, 
                        '${diet.calories} cal', 
                        '${diet.protein} protein', 
                        diet.completed,
                        healthProvider,
                      ),
                    )).toList(),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Personalized Wellness Tips
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Personalized Wellness Tips',
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF6C63FF)),
                  ),
                  const SizedBox(height: 20),
                  _buildTipItem('Stay hydrated by drinking at least 8 glasses of water a day.'),
                  const SizedBox(height: 12),
                  _buildTipItem('Incorporate more leafy greens and seasonal fruits into your snacks.'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipItem(String tip) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 18,
          height: 18,
          decoration: const BoxDecoration(color: Color(0xFF6C63FF), shape: BoxShape.circle),
          child: const Center(child: Text('!', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            tip,
            style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF1A1C1E), height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildNutrientCard(String label, String value, String unit, double progress, Color color) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(20),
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
              Icon(LucideIcons.flame, color: color, size: 18),
              const SizedBox(width: 8),
              Text(label, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600])),
            ],
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(text: value.split('/')[0], style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF1A1C1E))),
                TextSpan(text: '/${value.split('/')[1]} ', style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[400])),
                TextSpan(text: unit, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[400])),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[100],
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label) {
    bool isSelected = _activeTab == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))] : [],
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? const Color(0xFF1A1C1E) : Colors.grey[500],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMealItem(dynamic id, String title, String calories, String protein, bool isChecked, HealthProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => provider.updateDietStatus(id, !isChecked),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey[800]!, width: 2),
                color: isChecked ? Colors.grey[800] : Colors.transparent,
              ),
              child: isChecked ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title, 
              style: GoogleFonts.poppins(
                fontSize: 14, 
                fontWeight: FontWeight.w500, 
                color: const Color(0xFF1A1C1E),
                decoration: isChecked ? TextDecoration.lineThrough : null
              )
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(calories, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
              Text(protein, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(width: 16),
          InkWell(
            onTap: () => provider.deleteDiet(id),
            child: Icon(LucideIcons.trash2, size: 18, color: Colors.red[300]),
          ),
        ],
      ),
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
