import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/health_provider.dart';
import '../../models/health_models.dart';
import '../health/diet_plan_screen.dart';
import '../health/exercise_plan_screen.dart';
import '../health/medications_screen.dart';
import '../health/health_history_screen.dart';
import '../../services/health_service.dart';
import '../../services/notification_service.dart';
import '../profile/security_center_screen.dart';
import '../profile/settings_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/caregivers_screen.dart';
import '../../widgets/profile_dropdown.dart';
import '../../providers/caregiver_provider.dart';
import 'dart:async';
import '../../utils/in_app_notifier.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  String _currentKey = 'dashboard';
  Timer? _reminderTimer;
  final Set<String> _triggeredReminders = {};
  List<Map<String, dynamic>> _patientAlertItems = [];
  Timer? _patientFetchTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).user;
      if (user != null) {
        Provider.of<HealthProvider>(context, listen: false).fetchHealthData(user.id);
        _startPatientDataFetcher(); // Fetch Patient Alerts for Caregiver
        _checkForMissedRoutineAlerts(user.id); // Check for caregiver alerts
      }
    });
    _startGlobalTimer();
  }

  void _startGlobalTimer() {
    _reminderTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (!mounted) return;
      if (InAppNotifier.isAlerting) return; // Wait for current alert to be dismissed
      final now = DateTime.now();

      final currentHour = now.hour.toString().padLeft(2, '0');
      final currentMinute = now.minute.toString().padLeft(2, '0');
      final currentTimeStr = '$currentHour:$currentMinute';

      final healthProvider = Provider.of<HealthProvider>(context, listen: false);
      
      final medicines = healthProvider.medicines;
      final diets = healthProvider.diets;
      final exercises = healthProvider.exercises;

      // Collect Upcoming Today alerts
      List<Map<String, String>> upcomings = [];
      for (var m in medicines) {
        if (m.completed) continue;
        final mTime = m.reminderTime ?? '08:00';
        if (mTime.compareTo(currentTimeStr) > 0) {
          final p = mTime.split(':');
          if (p.length < 2) continue;
          final hour = int.parse(p[0]);
          final min = p[1];
          final period = hour >= 12 ? 'PM' : 'AM';
          final hr12 = hour % 12 == 0 ? 12 : hour % 12;
          upcomings.add({'title': m.medicineName, 'time': '$hr12:$min $period'});
        }
      }
      for (var d in diets) {
        if (d.completed) continue;
        final dTime = d.mealTime ?? '08:00';
        if (dTime.compareTo(currentTimeStr) > 0) {
          final p = dTime.split(':');
          if (p.length < 2) continue;
          final hour = int.parse(p[0]);
          final min = p[1];
          final period = hour >= 12 ? 'PM' : 'AM';
          final hr12 = hour % 12 == 0 ? 12 : hour % 12;
          upcomings.add({'title': d.mealType, 'time': '$hr12:$min $period'});
        }
      }
      for (var e in exercises) {
        if (e.completed) continue;
        final eTime = e.exerciseTime ?? '08:00';
        if (eTime.compareTo(currentTimeStr) > 0) {
          final p = eTime.split(':');
          if (p.length < 2) continue;
          final hour = int.parse(p[0]);
          final min = p[1];
          final period = hour >= 12 ? 'PM' : 'AM';
          final hr12 = hour % 12 == 0 ? 12 : hour % 12;
          upcomings.add({'title': e.exerciseName, 'time': '$hr12:$min $period'});
        }
      }

      // 1. Medicines
      for (var med in medicines) {
        if (med.completed) continue;
        final reminderTime = med.reminderTime ?? '08:00';
        final parts = reminderTime.split(':');
        if (parts.length < 2) continue;
        final medTimeStr = '${parts[0]}:${parts[1]}';

        if (currentTimeStr == medTimeStr) {
          final triggerKey = 'med-${med.id}-${now.day}-${now.hour}';
          if (!_triggeredReminders.contains(triggerKey)) {
            _triggeredReminders.add(triggerKey);
            InAppNotifier.showNotificationAlert(
              context, 
              title: 'Medication Alert: ${med.medicineName}', 
              message: 'Dosage: ${med.dosage ?? '1 dose'}',
              upcomingItems: upcomings,
              onTaken: () => healthProvider.updateMedicineStatus(med.id, true)
            );
          }
        }
      }

      // 2. Diets
      for (var diet in diets) {
        if (diet.completed) continue;
        final mealTime = diet.mealTime ?? '08:00';
        final parts = mealTime.split(':');
        if (parts.length < 2) continue;
        final dietTimeStr = '${parts[0]}:${parts[1]}';

        if (currentTimeStr == dietTimeStr) {
          final triggerKey = 'diet-${diet.id}-${now.day}-${now.hour}';
          if (!_triggeredReminders.contains(triggerKey)) {
            _triggeredReminders.add(triggerKey);
            InAppNotifier.showNotificationAlert(
              context, 
              title: 'Diet Reminder: ${diet.mealType}', 
              message: 'Items: ${diet.foodItems}',
              upcomingItems: upcomings,
              onTaken: () => healthProvider.updateDietStatus(diet.id, true)
            );
          }
        }
      }

      // 3. Exercises
      for (var exe in exercises) {
        if (exe.completed) continue;
        final exerciseTime = exe.exerciseTime ?? '08:00';
        final parts = exerciseTime.split(':');
        if (parts.length < 2) continue;
        final exeTimeStr = '${parts[0]}:${parts[1]}';

        if (currentTimeStr == exeTimeStr) {
          final triggerKey = 'exe-${exe.id}-${now.day}-${now.hour}';
          if (!_triggeredReminders.contains(triggerKey)) {
            _triggeredReminders.add(triggerKey);
            InAppNotifier.showNotificationAlert(
              context, 
              title: 'Exercise Reminder: ${exe.exerciseName}', 
              message: 'Duration: ${exe.duration ?? '10 mins'}',
              upcomingItems: upcomings,
              onTaken: () => healthProvider.updateExerciseStatus(exe.id, true)
            );
          }
        }
      }

      // 4. Patient Alerts (For Caregivers)
      for (var item in _patientAlertItems) {
        final parts = item['time'].toString().split(':');
        if (parts.length < 2) continue;
        final itemTimeStr = '${parts[0]}:${parts[1]}';

        if (currentTimeStr == itemTimeStr) {
          final triggerKey = 'patient-${item['type']}-${item['id']}-${now.day}-${now.hour}';
          if (!_triggeredReminders.contains(triggerKey)) {
            _triggeredReminders.add(triggerKey);
            InAppNotifier.showNotificationAlert(
              context, 
              title: '${item['patientName']} Alert: ${item['title']}', 
              message: item['message'] ?? '',
              onTaken: () {
                if (item['type'] == 'med') HealthService().updateMedicineStatus(item['id'], true);
                if (item['type'] == 'diet') HealthService().updateDietStatus(item['id'], true);
                if (item['type'] == 'exe') HealthService().updateExerciseStatus(item['id'], true);
              }
            );
          }
        }
      }
    });
  }

  Future<void> _checkForMissedRoutineAlerts(String userId) async {
    try {
      final notifications = await NotificationService().getNotifications(userId, unreadOnly: true);
      final alert = notifications.firstWhere(
        (n) => n['title'] == 'Missed Routine Alert',
        orElse: () => null
      );

      if (alert != null && mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Missed Routine Alert ⚠️', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.orange)),
            content: Text(alert['message'] ?? '', style: GoogleFonts.poppins()),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  NotificationService().markAsRead(alert['_id'] ?? alert['id']);
                },
                child: Text('OK', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFF6C63FF))),
              )
            ],
          )
        );
      }
    } catch (e) {
      print('Error checking routine alerts: $e');
    }
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    _patientFetchTimer?.cancel();
    super.dispose();
  }

  void _startPatientDataFetcher() {
    _fetchPatientSchedules(); // Initial fetch
    _patientFetchTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (!mounted) return;
      _fetchPatientSchedules();
    });
  }

  void _fetchPatientSchedules() async {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    if (user == null) return;

    final caregiverProvider = Provider.of<CaregiverProvider>(context, listen: false);
    await caregiverProvider.fetchCaregivers(user.id);
    final patients = caregiverProvider.caregivers.where((cg) => cg['patient_user'] != null).toList();

    final healthService = HealthService();
    List<Map<String, dynamic>> collectedItems = [];

    for (var p in patients) {
      final patient = p['patient_user'];
      final pId = patient['_id'] ?? patient['id'] ?? p['patient_id'];
      if (pId == null) continue;

      try {
        final meds = await healthService.getMedicines(pId);
        for (var med in meds) {
          if (!med.completed) {
            collectedItems.add({
              'patientId': pId.toString(),
              'patientName': patient['fullName'] ?? 'Patient',
              'id': med.id, 'type': 'med', 'title': med.medicineName, 'time': med.reminderTime ?? '08:00', 'message': 'Dosage: ${med.dosage ?? '1 dose'}'
            });
          }
        }
        final diets = await healthService.getDiets(pId);
        for (var diet in diets) {
          if (!diet.completed) {
            collectedItems.add({
              'patientId': pId.toString(),
              'patientName': patient['fullName'] ?? 'Patient',
              'id': diet.id, 'type': 'diet', 'title': diet.mealType, 'time': diet.mealTime ?? '08:00', 'message': 'Items: ${diet.foodItems}'
            });
          }
        }
        final exes = await healthService.getExercises(pId);
        for (var exe in exes) {
          if (!exe.completed) {
            collectedItems.add({
              'patientId': pId.toString(),
              'patientName': patient['fullName'] ?? 'Patient',
              'id': exe.id, 'type': 'exe', 'title': exe.exerciseName, 'time': exe.exerciseTime ?? '08:00', 'message': 'Duration: ${exe.duration ?? '10 mins'}'
            });
          }
        }
      } catch (e) {
        print('Error fetching patient schedules: $e');
      }
    }

    if (mounted) {
      setState(() {
        _patientAlertItems = collectedItems;
      });
    }
  }

  // All possible nav items with their screen keys
  static final List<Map<String, dynamic>> _allNavItems = [
    {'icon': LucideIcons.layoutDashboard, 'label': 'Dashboard', 'key': 'dashboard'},
    {'icon': LucideIcons.user, 'label': 'Profile', 'key': 'profile'},
    {'icon': LucideIcons.history, 'label': 'Health Tools', 'key': 'health_tools'},
    {'icon': LucideIcons.utensils, 'label': 'Diet Plan', 'key': 'diet'},
    {'icon': LucideIcons.dumbbell, 'label': 'Exercise', 'key': 'exercise'},
    {'icon': LucideIcons.link, 'label': 'Medications', 'key': 'medications'},
    {'icon': LucideIcons.users, 'label': 'Caregivers', 'key': 'caregivers'},
    {'icon': LucideIcons.settings, 'label': 'Settings', 'key': 'settings'},
  ];

  List<Map<String, dynamic>> _getNavItems(String? userType) {
    if (userType == 'youngster') {
      return _allNavItems.where((item) => item['key'] != 'medications' && item['key'] != 'caregivers').toList();
    }
    return _allNavItems.toList();
  }

  void _navigateToKey(String key) {
    final user = context.read<AuthProvider>().user;
    final navItems = _getNavItems(user?.userType);
    
    setState(() {
      _currentKey = key;
      final idx = navItems.indexWhere((item) => item['key'] == key);
      if (idx != -1) {
        _selectedIndex = idx;
      }
    });
  }

  Widget _buildScreenForKey(String key, Function(dynamic) onNavigate) {
    switch (key) {
      case 'dashboard': return _HomeBody(onNavigate: onNavigate, patientAlertItems: _patientAlertItems);
      case 'health_tools': return HealthHistoryScreen(onNavigate: onNavigate);
      case 'security': return SecurityCenterScreen(onNavigate: onNavigate);
      case 'diet': return DietPlanScreen(onNavigate: onNavigate);
      case 'exercise': return ExercisePlanScreen(onNavigate: onNavigate);
      case 'medications': return MedicationsScreen(onNavigate: onNavigate);
      case 'caregivers': return CaregiversScreen(onNavigate: onNavigate);
      case 'settings': return SettingsScreen(onNavigate: onNavigate);
      case 'profile': return ProfileScreen(onNavigate: onNavigate);
      default: return _HomeBody(onNavigate: onNavigate, patientAlertItems: _patientAlertItems);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 900;
        final navItems = _getNavItems(user?.userType);
        
        // Determine which screen to show
        String currentKey = _currentKey;

        return Scaffold(
          body: Row(
            children: [
              // Sidebar (Only on wide screens)
              if (isWide)
                Container(
                  width: 250,
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      // Logo
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6C63FF).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(LucideIcons.heart, color: Color(0xFF6C63FF), size: 24),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Vytalix',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1A1C1E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 48),
                      
                      // Navigation Items
                      Expanded(
                        child: ListView.builder(
                          itemCount: navItems.length,
                          itemBuilder: (context, index) {
                            bool isSelected = _selectedIndex == index;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              child: InkWell(
                                onTap: () => setState(() {
                                  _selectedIndex = index;
                                  _currentKey = navItems[index]['key'];
                                }),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: isSelected ? const Color(0xFF6C63FF).withOpacity(0.1) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        navItems[index]['icon'],
                                        color: isSelected ? const Color(0xFF6C63FF) : Colors.grey[600],
                                        size: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        navItems[index]['label'],
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                          color: isSelected ? const Color(0xFF6C63FF) : Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      
                      // Profile Footer
                      const Divider(),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Builder(
                          builder: (context) {
                            final profileKey = GlobalKey();
                            return ListTile(
                              key: profileKey,
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                              leading: ClipOval(
                                child: (user?.profilePhoto != null && user!.profilePhoto!.isNotEmpty)
                                  ? Image.memory(
                                      base64Decode(user!.profilePhoto!),
                                      fit: BoxFit.cover,
                                      width: 28,
                                      height: 28,
                                      errorBuilder: (context, error, stackTrace) => Container(
                                        color: Colors.blueGrey,
                                        child: const Icon(Icons.person, color: Colors.white, size: 16),
                                      ),
                                    )
                                  : Container(
                                      color: Colors.blueGrey,
                                      child: const Icon(Icons.person, color: Colors.white, size: 16),
                                    ),
                              ),
                              title: const Text('Account', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              subtitle: const Text('View Profile', style: TextStyle(fontSize: 11)),
                              onTap: () => showProfileDropdown(
                                context, 
                                profileKey,
                                onSettingsTap: () => _navigateToKey('settings'),
                                onSecurityTap: () => _navigateToKey('security'),
                                onProfileTap: () => _navigateToKey('profile'),
                              ),
                            );
                          }
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Main Content
              Expanded(
                child: _buildScreenForKey(currentKey, (val) {
                  if (val is int) {
                    setState(() => _selectedIndex = val);
                  } else if (val is String) {
                    _navigateToKey(val);
                  }
                }),
              ),
            ],
          ),
          bottomNavigationBar: !isWide ? BottomNavigationBar(
            currentIndex: _selectedIndex < navItems.length ? _selectedIndex : 0, 
            onTap: (index) => setState(() {
              _selectedIndex = index;
              _currentKey = navItems[index]['key'];
            }),
            type: BottomNavigationBarType.fixed,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            selectedItemColor: const Color(0xFF6C63FF),
            unselectedItemColor: Colors.grey[400],
            items: navItems.map((item) => BottomNavigationBarItem(
              icon: Icon(item['icon'], size: 22),
              label: item['label'],
            )).toList(),
          ) : null,
        );
      },
    );
  }

}

class _HomeBody extends StatefulWidget {
  final Function(dynamic) onNavigate;
  final List<Map<String, dynamic>> patientAlertItems;
  const _HomeBody({required this.onNavigate, required this.patientAlertItems});

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  String _formatTime(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return '00:00';
    try {
      final parts = timeStr.trim().split(':');
      if (parts.length < 2) return timeStr;
      final hour = int.parse(parts[0]);
      final min = parts[1].split(' ')[0]; // remove existing space am/pm if any
      final ampm = hour >= 12 ? 'PM' : 'AM';
      final formattedHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '${formattedHour.toString().padLeft(2, '0')}:${min.padLeft(2, '0')} $ampm';
    } catch (e) {
      return timeStr;
    }
  }

  List<dynamic> _scheduleItems = [];
  bool _isLoadingSchedule = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchSchedule();
      final auth = context.read<AuthProvider>();
      if (auth.user?.userType == 'caregiver') {
        context.read<CaregiverProvider>().fetchCaregivers(auth.user!.id);
      }
    });
  }

  Future<void> _fetchSchedule() async {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      final items = await HealthService().getTodaySchedule(user.id);
      if (mounted) {
        setState(() {
          _scheduleItems = items;
          _isLoadingSchedule = false;
        });
      }
    }
  }

  // Water Intake
  int _waterIntake = 0;
  final int _waterGoal = 2500;

  // Mood
  String? _selectedMood;

  // Screen Time
  final TextEditingController _screenTimeController = TextEditingController();
  int _screenTimeMinutes = 0;

  // Pregnancy Specifics
  int _kickCount = 0;
  final TextEditingController _bpSystolicController = TextEditingController();
  final TextEditingController _bpDiastolicController = TextEditingController();
  final TextEditingController _bloodSugarController = TextEditingController();

  // BMI
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  double? _bmiResult;
  String _bmiStatus = '';

  // AI Tips
  int _tipIndex = 0;
  final List<String> _tips = [
    '"Stay hydrated by drinking at least 8 glasses of water a day."',
    '"Take a 5-minute walk every hour to boost circulation and energy."',
    '"Practice deep breathing for 2 minutes to reduce stress."',
    '"Limit screen time before bed for better sleep quality."',
    '"Eat a balanced breakfast to kickstart your metabolism."',
    '"Stretch for 10 minutes daily to improve flexibility."',
  ];

  void _addWater(int ml) {
    setState(() {
      _waterIntake = (_waterIntake + ml).clamp(0, _waterGoal);
    });
    context.read<HealthProvider>().addLog(HealthLog(
      title: 'Water Intake',
      value: '+$ml ml',
      icon: LucideIcons.droplets,
      color: const Color(0xFF00D1FF),
      timestamp: DateTime.now(),
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('+${ml}ml added! Total: $_waterIntake ml', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF00D1FF),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _selectMood(String mood) {
    setState(() => _selectedMood = mood);
    context.read<HealthProvider>().addLog(HealthLog(
      title: 'Mood Tracked',
      value: mood,
      icon: LucideIcons.smile,
      color: const Color(0xFF6C63FF),
      timestamp: DateTime.now(),
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mood set to $mood', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF6C63FF),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _addScreenTime() {
    final mins = int.tryParse(_screenTimeController.text);
    if (mins != null && mins > 0) {
      setState(() {
        _screenTimeMinutes += mins;
        _screenTimeController.clear();
      });
      context.read<HealthProvider>().addLog(HealthLog(
        title: 'Screen Time',
        value: '+$mins mins',
        icon: LucideIcons.monitor,
        color: const Color(0xFFFF9F1C),
        timestamp: DateTime.now(),
      ));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('+$mins mins added! Total: $_screenTimeMinutes mins', style: GoogleFonts.poppins()),
          backgroundColor: const Color(0xFFFF9F1C),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _calculateBMI() {
    final weight = double.tryParse(_weightController.text);
    final height = double.tryParse(_heightController.text);
    if (weight != null && height != null && height > 0) {
      final heightM = height / 100;
      final bmi = weight / (heightM * heightM);
      String status;
      if (bmi < 18.5) {
        status = 'Underweight';
      } else if (bmi < 25) {
        status = 'Normal';
      } else if (bmi < 30) {
        status = 'Overweight';
      } else {
        status = 'Obese';
      }
      setState(() {
        _bmiResult = bmi;
        _bmiStatus = status;
      });
      context.read<HealthProvider>().addLog(HealthLog(
        title: 'BMI Calculated',
        value: '${bmi.toStringAsFixed(1)} ($status)',
        icon: LucideIcons.scale,
        color: const Color(0xFF6C63FF),
        timestamp: DateTime.now(),
      ));
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  void dispose() {
    _screenTimeController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _bpSystolicController.dispose();
    _bpDiastolicController.dispose();
    _bloodSugarController.dispose();
    super.dispose();
  }

  // ─── Pregnancy Helper ──────────────────────────────────────
  Map<String, dynamic> _calculatePregnancyProgress(String? lmpDate) {
    if (lmpDate == null || lmpDate.isEmpty) {
      return {'weeks': 0, 'days': 0, 'progress': 0.0, 'trimester': '1st', 'edd': 'TBD'};
    }
    try {
      final lmp = DateTime.parse(lmpDate);
      final now = DateTime.now();
      final diff = now.difference(lmp).inDays;
      final weeks = diff ~/ 7;
      final days = diff % 7;
      final progress = (diff / 280).clamp(0.0, 1.0); // 40 weeks = 280 days
      
      String trimester;
      if (weeks < 13) trimester = '1st';
      else if (weeks < 27) trimester = '2nd';
      else trimester = '3rd';
      
      final edd = lmp.add(const Duration(days: 280));
      
      return {
        'weeks': weeks,
        'days': days,
        'progress': progress,
        'trimester': trimester,
        'edd': DateFormat('MMM dd, yyyy').format(edd)
      };
    } catch (e) {
      return {'weeks': 0, 'days': 0, 'progress': 0.0, 'trimester': '1st', 'edd': 'TBD'};
    }
  }

  void _logKick() {
    setState(() => _kickCount++);
    context.read<HealthProvider>().addLog(HealthLog(
      title: 'Fetal Kick Logged',
      value: 'Daily count: $_kickCount',
      icon: LucideIcons.baby,
      color: const Color(0xFFFF4081),
      timestamp: DateTime.now(),
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Kick logged! Daily count: $_kickCount', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFFFF4081),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_getGreeting()}, ${user?.fullName?.split(" ")[0].toUpperCase() ?? "USER"}! 👋',
                        style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF1A1C1E)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.userType == 'elder/pregnant woman' || user?.userType == 'pregnant'
                            ? "Here's your pregnant health summary for today"
                            : "Here's your ${user?.userType ?? 'youngster'} health summary for today",
                        style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                      ),
                      Builder(builder: (context) {
                        final profile = context.watch<AuthProvider>().profile;
                        if (profile?.medicalConditions == null || profile!.medicalConditions!.isEmpty) return const SizedBox.shrink();
                        
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: profile!.medicalConditions!
                                .split(',')
                                .where((c) => c.trim().isNotEmpty && c.toLowerCase() != 'none')
                                .map((cond) => Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.red.withOpacity(0.2)),
                                      ),
                                      child: Text(
                                        cond.trim(),
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red[700],
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        final profile = context.read<AuthProvider>().profile;
                        final emergencyName = profile?.emergencyContactName;
                        final emergencyPhone = profile?.emergencyContactPhone;
                        
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            title: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.emergency, color: Colors.red, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Text('SOS Emergency', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
                              ],
                            ),
                            content: (emergencyName != null && emergencyName.isNotEmpty)
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.red.withOpacity(0.05),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(color: Colors.red.withOpacity(0.15)),
                                        ),
                                        child: Column(
                                          children: [
                                            CircleAvatar(
                                              radius: 28,
                                              backgroundColor: Colors.red.withOpacity(0.1),
                                              child: Text(
                                                emergencyName[0].toUpperCase(),
                                                style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red),
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            Text(emergencyName, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
                                            const SizedBox(height: 4),
                                            Text('Emergency Contact', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                                            const SizedBox(height: 12),
                                            InkWell(
                                              onTap: () async {
                                                if (emergencyPhone != null && emergencyPhone.isNotEmpty) {
                                                  Navigator.pop(ctx);
                                                  final uri = Uri(scheme: 'tel', path: emergencyPhone);
                                                  if (await canLaunchUrl(uri)) {
                                                    await launchUrl(uri);
                                                  }
                                                  if (!context.mounted) return;
                                                  showDialog(
                                                    context: context,
                                                    builder: (alertCtx) => AlertDialog(
                                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                                      content: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          Container(
                                                            padding: const EdgeInsets.all(16),
                                                            decoration: BoxDecoration(
                                                              color: Colors.green.withOpacity(0.1),
                                                              shape: BoxShape.circle,
                                                            ),
                                                            child: const Icon(Icons.check_circle, color: Colors.green, size: 48),
                                                          ),
                                                          const SizedBox(height: 16),
                                                          Text('SOS Alert Sent!', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                                                          const SizedBox(height: 8),
                                                          Text(
                                                            'Emergency alert message has been sent to',
                                                            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
                                                            textAlign: TextAlign.center,
                                                          ),
                                                          const SizedBox(height: 8),
                                                          Container(
                                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                                            decoration: BoxDecoration(
                                                              color: Colors.red.withOpacity(0.05),
                                                              borderRadius: BorderRadius.circular(12),
                                                              border: Border.all(color: Colors.red.withOpacity(0.15)),
                                                            ),
                                                            child: Column(
                                                              children: [
                                                                Text(emergencyName, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold)),
                                                                const SizedBox(height: 2),
                                                                Text(emergencyPhone, style: GoogleFonts.poppins(fontSize: 13, color: Colors.green[700], fontWeight: FontWeight.w600)),
                                                              ],
                                                            ),
                                                          ),
                                                          const SizedBox(height: 8),
                                                          Text(
                                                            'They will be notified immediately.',
                                                            style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                                                            textAlign: TextAlign.center,
                                                          ),
                                                        ],
                                                      ),
                                                      actions: [
                                                        SizedBox(
                                                          width: double.infinity,
                                                          child: ElevatedButton(
                                                            onPressed: () => Navigator.pop(alertCtx),
                                                            style: ElevatedButton.styleFrom(
                                                              backgroundColor: Colors.red,
                                                              padding: const EdgeInsets.symmetric(vertical: 12),
                                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                            ),
                                                            child: Text('OK', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }
                                              },
                                              borderRadius: BorderRadius.circular(12),
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                                decoration: BoxDecoration(
                                                  color: Colors.green.withOpacity(0.08),
                                                  borderRadius: BorderRadius.circular(12),
                                                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Icon(LucideIcons.phone, size: 16, color: Colors.green),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      emergencyPhone ?? 'No phone set',
                                                      style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.green[700]),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text('TAP TO CALL', style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green)),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(LucideIcons.userX, size: 48, color: Colors.grey[300]),
                                      const SizedBox(height: 12),
                                      Text('No emergency contact set', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 4),
                                      Text('Add one in your profile for quick access.', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey), textAlign: TextAlign.center),
                                    ],
                                  ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text('Close', style: GoogleFonts.poppins(color: Colors.grey)),
                              ),
                              if (emergencyName == null || emergencyName.isEmpty)
                                ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      widget.onNavigate('profile');
                                    },
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF)),
                                  child: Text('Go to Profile', style: GoogleFonts.poppins(color: Colors.white)),
                                ),
                            ],
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.red.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.emergency, color: Colors.red, size: 16),
                            const SizedBox(width: 4),
                            Text('SOS', style: GoogleFonts.poppins(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Builder(
                      builder: (context) {
                        final avatarKey = GlobalKey();
                        return InkWell(
                          key: avatarKey,
                            onTap: () => showProfileDropdown(
                              context,
                              avatarKey,
                              onSettingsTap: () => widget.onNavigate('settings'),
                              onSecurityTap: () => widget.onNavigate('security'),
                              onProfileTap: () => widget.onNavigate('profile'),
                            ),
                          child: ClipOval(
                            child: (user?.profilePhoto != null && user!.profilePhoto!.isNotEmpty)
                              ? Image.memory(
                                  base64Decode(user!.profilePhoto!),
                                  fit: BoxFit.cover,
                                  width: 36,
                                  height: 36,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: Colors.blueGrey[100],
                                    child: const Icon(Icons.person, color: Colors.white, size: 20),
                                  ),
                                )
                              : Container(
                                  color: Colors.blueGrey[100],
                                  child: const Icon(Icons.person, color: Colors.white, size: 20),
                                ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            Builder(
              builder: (context) {
                final caregiverProvider = context.watch<CaregiverProvider>();
                final user = Provider.of<AuthProvider>(context, listen: false).user;
                
                final activePatientIds = caregiverProvider.caregivers
                    .where((cg) => cg['status'] == 'active' && cg['patient_user'] != null)
                    .map((cg) => cg['patient_user']['_id']?.toString() ?? cg['patient_user']['id']?.toString())
                    .toList();

                final invites = caregiverProvider.caregivers.where((cg) {
                  final matches = cg['caregiver_id'] == user?.id && cg['status'] == 'pending';
                  if (!matches) return false;
                  final inviterId = cg['patient_user']?['_id']?.toString() ?? cg['patient_user']?['id']?.toString() ?? cg['user_id']?.toString();
                  return !activePatientIds.contains(inviterId);
                }).toList();

                return _buildInvitationsBanner(context, invites);
              }
            ),

            Builder(
              builder: (context) {
                final caregiverProvider = context.watch<CaregiverProvider>();
                final hasActivePatients = caregiverProvider.caregivers.any((cg) => cg['patient_user'] != null && cg['status'] == 'active');
                if (user?.userType == 'caregiver' || hasActivePatients) {
                  return Column(
                    children: [
                      _buildPatientSection(context),
                      const SizedBox(height: 24),
                    ],
                  );
                }
                return _buildYourScheduleSection(context);
              }
            ),

            // AI Tip Card
            _buildAITipCard(),
            const SizedBox(height: 32),

            if (user?.userType == 'elder/pregnant woman' || user?.userType == 'pregnant')
              _buildPregnancyDashboard(context)
            else ...[
              // Horizontal Stats Row
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.start,
                children: [
                  _buildWaterIntakeCard(),
                  _buildMoodTrackerCard(),
                  _buildScreenTimeCard(),
                ],
              ),
              const SizedBox(height: 32),

            // Grid section
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildBMICard()),
                const SizedBox(width: 20),
                if (user?.userType != 'youngster')
                  Expanded(
                    child: InkWell(
                      onTap: () => widget.onNavigate('caregivers'),
                      borderRadius: BorderRadius.circular(20),
                      child: _buildSimpleCard(
                        'Care Team',
                        LucideIcons.users,
                        const Color(0xFF6C63FF),
                        Column(
                          children: [
                            Row(
                              children: [
                                _buildAvatarGroup(),
                                const SizedBox(width: 8),
                                const Text('3 Members', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(8)),
                              child: const Center(child: Text('View Details', style: TextStyle(color: Colors.grey, fontSize: 12))),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Medications card — hidden for youngsters
            if (user?.userType != 'youngster') ...[
              const SizedBox(height: 20),
              InkWell(
                onTap: () => widget.onNavigate('medications'),
                borderRadius: BorderRadius.circular(20),
                child: _buildSimpleCard(
                  'Medications',
                  LucideIcons.pill,
                  const Color(0xFFFF5252),
                  Row(
                    children: [
                      const Expanded(child: Text('Next: Metformin (Daily)', style: TextStyle(fontSize: 13))),
                      const Text('8:00 AM', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF5252))),
                      const SizedBox(width: 8),
                      Icon(LucideIcons.chevronRight, size: 16, color: Colors.grey),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 48),
            ],
          ],
        ),
      ),
    );
  }

  // ─── Water Intake Card ─────────────────────────────────────
  Widget _buildWaterIntakeCard() {
    final progress = _waterGoal > 0 ? _waterIntake / _waterGoal : 0.0;
    return Container(
      width: MediaQuery.of(context).size.width > 600 ? 260 : double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.droplet, color: const Color(0xFF00D1FF), size: 18),
              const SizedBox(width: 8),
              Text('Water Intake', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Text('$_waterIntake / $_waterGoal ml', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 500),
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: value,
                backgroundColor: Colors.grey[100],
                valueColor: AlwaysStoppedAnimation(progress >= 1.0 ? Colors.green : const Color(0xFF00D1FF)),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildWaterButton('100ml', 100),
              _buildWaterButton('250ml', 250),
              _buildWaterButton('500ml', 500),
              InkWell(
                onTap: () => _showCustomWaterDialog(),
                borderRadius: BorderRadius.circular(12),
                child: Icon(Icons.add_circle_outline, color: const Color(0xFF00D1FF), size: 24),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWaterButton(String label, int ml) {
    return InkWell(
      onTap: () => _addWater(ml),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF00D1FF).withOpacity(0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF00D1FF).withOpacity(0.2)),
        ),
        child: Text(label, style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF00D1FF), fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _showCustomWaterDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Custom Amount', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Enter ml',
            suffixText: 'ml',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final ml = int.tryParse(controller.text);
              if (ml != null && ml > 0) {
                _addWater(ml);
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D1FF)),
            child: const Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ─── Mood Tracker Card ─────────────────────────────────────
  Widget _buildMoodTrackerCard() {
    return Container(
      width: MediaQuery.of(context).size.width > 600 ? 260 : double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.activity, color: const Color(0xFF6C63FF), size: 18),
              const SizedBox(width: 8),
              Text('Mood Tracker', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          if (_selectedMood != null) ...[
            const SizedBox(height: 8),
            Text('Feeling: $_selectedMood', style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF6C63FF), fontWeight: FontWeight.w500)),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildMoodItem('😊', 'Great')),
              Expanded(child: _buildMoodItem('🙂', 'Okay')),
              Expanded(child: _buildMoodItem('😟', 'Stressed')),
              Expanded(child: _buildMoodItem('😫', 'Anxious')),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // ─── Screen Time Card ──────────────────────────────────────
  Widget _buildScreenTimeCard() {
    return Container(
      width: MediaQuery.of(context).size.width > 600 ? 260 : double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.tablet, color: const Color(0xFFFF9F1C), size: 18),
              const SizedBox(width: 8),
              Text('Screen Time', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          if (_screenTimeMinutes > 0) ...[
            const SizedBox(height: 8),
            Text(
              '${(_screenTimeMinutes ~/ 60)}h ${_screenTimeMinutes % 60}m today',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: _screenTimeMinutes > 120 ? Colors.red : const Color(0xFF1A1C1E)),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _screenTimeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Mins today',
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                    filled: true,
                    fillColor: Colors.grey[50],
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[200]!)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[200]!)),
                  ),
                  style: GoogleFonts.poppins(fontSize: 13),
                  onSubmitted: (_) => _addScreenTime(),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _addScreenTime,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFF6C63FF), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _screenTimeMinutes > 120
                ? '"You\'ve exceeded 2 hours. Consider taking a break!"'
                : '"Try to keep it under 2 hours for better sleep."',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontStyle: FontStyle.italic,
              color: _screenTimeMinutes > 120 ? Colors.red[400] : Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ─── BMI Calculator Card ───────────────────────────────────
  Widget _buildBMICard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.calculator, color: const Color(0xFF6C63FF), size: 18),
              const SizedBox(width: 8),
              Text('BMI Calculator', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Weight (kg)', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '--',
                        filled: true,
                        fillColor: Colors.grey[50],
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[200]!)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[200]!)),
                      ),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      onChanged: (_) => _calculateBMI(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Height (cm)', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _heightController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '--',
                        filled: true,
                        fillColor: Colors.grey[50],
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[200]!)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[200]!)),
                      ),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      onChanged: (_) => _calculateBMI(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_bmiResult != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _bmiStatusColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _bmiStatusColor.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('BMI: ${_bmiResult!.toStringAsFixed(1)}', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: _bmiStatusColor)),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: _bmiStatusColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                    child: Text(_bmiStatus, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: _bmiStatusColor)),
                  ),
                ],
              ),
            )
          else
            InkWell(
              onTap: () {
                // Focus the weight field
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(child: Text('Enter weight & height above', style: TextStyle(color: const Color(0xFF6C63FF), fontSize: 12, fontWeight: FontWeight.w600))),
              ),
            ),
        ],
      ),
    );
  }

  Color get _bmiStatusColor {
    if (_bmiStatus == 'Normal') return Colors.green;
    if (_bmiStatus == 'Underweight') return Colors.orange;
    if (_bmiStatus == 'Overweight') return Colors.orange;
    return Colors.red;
  }

  // ─── AI Tip Card ───────────────────────────────────────────
  Widget _buildAITipCard() {
    return Container(
      width: double.infinity,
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(LucideIcons.sparkles, color: const Color(0xFF6C63FF), size: 20),
              ),
              const SizedBox(width: 12),
              Text('AI Personal Tip', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFF1A1C1E), borderRadius: BorderRadius.circular(4)),
                child: const Text('GEMINI AI', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  setState(() => _tipIndex = (_tipIndex + 1) % _tips.length);
                },
                icon: Icon(LucideIcons.refreshCw, size: 14, color: const Color(0xFF6C63FF)),
                label: const Text('Refresh Tip', style: TextStyle(color: Color(0xFF6C63FF), fontSize: 12, fontWeight: FontWeight.w600)),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Text(
              _tips[_tipIndex],
              key: ValueKey(_tipIndex),
              style: GoogleFonts.poppins(fontSize: 15, fontStyle: FontStyle.italic, color: const Color(0xFF1A1C1E), height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Patient Section for Caregiver ─────────────────────────
  Widget _buildPatientSection(BuildContext context) {
    final provider = context.watch<CaregiverProvider>();
    final rawPatients = provider.caregivers.where((cg) => cg['patient_user'] != null && cg['status'] == 'active').toList();
    final seenIds = <String>{};
    final patients = rawPatients.where((p) {
      final id = p['patient_user']?['_id']?.toString() ?? p['patient_user']?['id']?.toString();
      if (id == null) return true;
      if (seenIds.contains(id)) return false;
      seenIds.add(id);
      return true;
    }).toList();

    if (provider.isLoading) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (patients.isEmpty) {
      return _buildSimpleCard(
        'Assigned Patients', 
        LucideIcons.user, 
        Colors.grey, 
        const Text('No patients assigned yet.', style: TextStyle(color: Colors.grey))
      );
    }

    return Column(
      children: patients.map((p) => _buildSinglePatientCard(context, p)).toList(),
    );
  }

  Widget _buildSinglePatientCard(BuildContext context, dynamic p) {
    final activePatient = p['patient_user'];
    final relationship = p['relationship'] ?? 'Client';
    final activePatientId = activePatient?['_id']?.toString() ?? activePatient?['id']?.toString() ?? p['patient_id']?.toString() ?? '';
    
    final meds = widget.patientAlertItems.where((item) => item['type'] == 'med' && item['patientId'] == activePatientId).toList();
    final exes = widget.patientAlertItems.where((item) => item['type'] == 'exe' && item['patientId'] == activePatientId).toList();
    final hasAlerts = meds.isNotEmpty || exes.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.heartHandshake, color: hasAlerts ? Colors.orange : const Color(0xFF6C63FF), size: 18),
              const SizedBox(width: 8),
              Text('Assigned Patient', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
              if (hasAlerts) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                  child: Text('PENDING', style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.orange)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFF6C63FF),
                child: Icon(Icons.person, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activePatient['fullName'] ?? 'Patient', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(relationship, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _showPatientProfileModal(context, activePatient, p),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                child: Text('View Details', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),

          Builder(
            builder: (context) {
              final activePatientId = activePatient['_id']?.toString() ?? activePatient['id']?.toString() ?? p['patient_id']?.toString();
              final meds = widget.patientAlertItems.where((item) => item['type'] == 'med' && item['patientId'] == activePatientId).toList();
              final exes = widget.patientAlertItems.where((item) => item['type'] == 'exe' && item['patientId'] == activePatientId).toList();
              
              if (meds.isEmpty && exes.isEmpty) {
                return Text('No pending schedules due today.', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500], fontStyle: FontStyle.italic));
              }
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (meds.isNotEmpty) ...[
                    Text('Medications Due Today', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[800])),
                    const SizedBox(height: 8),
                    ...meds.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.medication, size: 16, color: Colors.redAccent),
                          const SizedBox(width: 8),
                          Expanded(child: Text(m['title'] ?? '', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500))),
                          Text(_formatTime(m['time']), style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
                        ],
                      ),
                    )).toList(),
                  ],
                  if (meds.isNotEmpty && exes.isNotEmpty) const SizedBox(height: 16),
                  if (exes.isNotEmpty) ...[
                    Text('Exercises Due Today', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[800])),
                    const SizedBox(height: 8),
                    ...exes.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          const Icon(LucideIcons.bike, size: 16, color: Colors.blueAccent),
                          const SizedBox(width: 8),
                          Expanded(child: Text(e['title'] ?? '', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500))),
                          Text(_formatTime(e['time']), style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
                        ],
                      ),
                    )).toList(),
                  ],
                ],
              );
            }
          ),
        ],
      ),
    );
  }

  Widget _buildYourScheduleSection(BuildContext context) {
    final healthProvider = context.watch<HealthProvider>();
    final meds = healthProvider.medicines.where((m) => !m.completed).toList();
    final exes = healthProvider.exercises.where((e) => !e.completed).toList();

    if (healthProvider.isLoading) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (meds.isEmpty && exes.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.calendarCheck, color: Color(0xFF6C63FF), size: 18),
              const SizedBox(width: 8),
              Text('Your Schedule Today', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
          if (meds.isNotEmpty) ...[
            Text('Medications', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[800])),
            const SizedBox(height: 8),
            ...meds.map((m) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.medication, size: 16, color: Colors.redAccent),
                  const SizedBox(width: 8),
                  Expanded(child: Text(m.medicineName, style: GoogleFonts.poppins(fontSize: 13))),
                  Text(_formatTime(m.reminderTime), style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
                ],
              ),
            )).toList(),
          ],
          if (meds.isNotEmpty && exes.isNotEmpty) const SizedBox(height: 16),
          if (exes.isNotEmpty) ...[
            Text('Exercises', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[800])),
            const SizedBox(height: 8),
            ...exes.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(LucideIcons.bike, size: 16, color: Colors.blueAccent),
                  const SizedBox(width: 8),
                  Expanded(child: Text(e.exerciseName, style: GoogleFonts.poppins(fontSize: 13))),
                  Text(_formatTime(e.exerciseTime), style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
                ],
              ),
            )).toList(),
          ],
        ],
      ),
    );
  }

  void _showPatientProfileModal(BuildContext context, dynamic patient, dynamic assignment) {
    Widget buildScheduleItemCard(dynamic item) {
      final bool completed = item['completed'] == true;
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: completed ? Colors.green.withOpacity(0.05) : Colors.grey[50],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: completed ? Colors.green.withOpacity(0.2) : Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Icon(
              item['type'] == 'Diet' ? LucideIcons.utensils : LucideIcons.dumbbell,
              size: 16,
              color: completed ? Colors.green : const Color(0xFF6C63FF),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title'] ?? 'Item',
                    style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, decoration: completed ? TextDecoration.lineThrough : null),
                  ),
                  if (item['description'] != null && item['description'].toString().isNotEmpty)
                    Text(
                      item['description'],
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (completed)
              const Icon(Icons.check_circle, color: Colors.green, size: 18)
            else
              Icon(Icons.radio_button_unchecked, color: Colors.grey[400], size: 18),
          ],
        ),
      );
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    patient['fullName'] ?? 'Patient Profile',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20, color: const Color(0xFF1A1C1E)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 16),
              _buildModalDetailRow(LucideIcons.mail, 'Email', patient['email'] ?? 'N/A'),
              const SizedBox(height: 12),
              _buildModalDetailRow(LucideIcons.phone, 'Phone', patient['phone'] ?? 'N/A'),
              const SizedBox(height: 12),
              _buildModalDetailRow(LucideIcons.user, 'Type', patient['userType'] ?? 'N/A'),
              const SizedBox(height: 24),
              Text('Medical Overview', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: const Color(0xFF1A1C1E))),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12)),
                child: Text(
                  patient['medicalConditions'] != null && patient['medicalConditions'].toString().isNotEmpty
                      ? patient['medicalConditions']
                      : 'No specific medical conditions listed.',
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
                ),
              ),
              Text('Daily Progress', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: const Color(0xFF1A1C1E))),
              const SizedBox(height: 12),
              FutureBuilder<List<dynamic>>(
                future: HealthService().getTodaySchedule(patient['_id'].toString()),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator()));
                  }
                  if (snapshot.hasError) {
                    return const Text('Error loading schedule', style: TextStyle(color: Colors.red));
                  }
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return Text('No schedule items for today', style: TextStyle(color: Colors.grey[500], fontStyle: FontStyle.italic));
                  }

                  final diets = items.where((i) => i['type'] == 'Diet').toList();
                  final exercises = items.where((i) => i['type'] == 'Exercise').toList();

                  final uncompleted = items.where((i) => i['completed'] != true).toList();
                  final hasUncompleted = uncompleted.isNotEmpty;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (diets.isNotEmpty) ...[
                        Text('Diet Plan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey[600])),
                        const SizedBox(height: 8),
                        ...diets.map((d) => buildScheduleItemCard(d)),
                        const SizedBox(height: 16),
                      ],
                      if (exercises.isNotEmpty) ...[
                        Text('Exercise Plan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey[600])),
                        const SizedBox(height: 8),
                        ...exercises.map((e) => buildScheduleItemCard(e)),
                      ],
                      if (diets.isEmpty && exercises.isEmpty)
                        Text('No active diet or exercise plans for today.', style: TextStyle(color: Colors.grey[400], fontSize: 12, fontStyle: FontStyle.italic)),
                      
                      if (hasUncompleted) ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _sendMissedRoutineAlert(context, patient['_id']?.toString() ?? patient['id']?.toString() ?? '', items),
                            icon: const Icon(Icons.notifications_active, color: Colors.white),
                            label: Text('Notify Patient of Missed Routine', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orangeAccent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendMissedRoutineAlert(BuildContext context, String patientId, List<dynamic> items) async {
    final uncompleted = items.where((i) => i['completed'] != true).toList();
    if (uncompleted.isEmpty) return;

    final itemNames = uncompleted.map((i) => i['title'] ?? i['type'] ?? 'item').join(', ');
    final message = "Friendly Reminder: You have pending items in your schedule today: $itemNames. Please update your progress.";

    final success = await NotificationService().createNotification(
      patientId,
      'Missed Routine Alert',
      message,
      'general',
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Alert sent to patient' : 'Failed to send alert'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Widget _buildModalDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text('$label: ', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600])),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF1A1C1E)),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ─── Shared Helpers ────────────────────────────────────────
  Widget _buildSimpleCard(String title, IconData icon, Color color, Widget child) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildMoodItem(String emoji, String label) {
    final isSelected = _selectedMood == label;
    return InkWell(
      onTap: () => _selectMood(label),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C63FF).withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? Border.all(color: const Color(0xFF6C63FF), width: 2) : null,
        ),
        child: Column(
          children: [
            Text(emoji, style: TextStyle(fontSize: isSelected ? 28 : 24)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 10, color: isSelected ? const Color(0xFF6C63FF) : Colors.grey, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarGroup() {
    return SizedBox(
      width: 60,
      height: 30,
      child: Stack(
        children: [
          Positioned(left: 0, child: CircleAvatar(radius: 14, backgroundColor: Colors.grey[200], child: const Icon(Icons.person, size: 16, color: Colors.white))),
          Positioned(left: 15, child: CircleAvatar(radius: 14, backgroundColor: Colors.grey[300], child: const Icon(Icons.person, size: 16, color: Colors.white))),
          Positioned(left: 30, child: CircleAvatar(radius: 14, backgroundColor: Colors.grey[400], child: const Icon(Icons.person, size: 16, color: Colors.white))),
        ],
      ),
    );
  }

  // ─── Pregnancy Specific Widgets ────────────────────────────
  Widget _buildPregnancyProgressCard(String? lmpDate) {
    final progress = _calculatePregnancyProgress(lmpDate);
    bool isMobile = MediaQuery.of(context).size.width <= 900;
    return Container(
      width: isMobile ? double.infinity : 320,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFF6C63FF).withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(LucideIcons.baby, color: Color(0xFF6C63FF), size: 18),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Week ${progress['weeks']}, Day ${progress['days']}', 
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF6C63FF)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF6C63FF).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Text('${progress['trimester']} Trimester', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF6C63FF))),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Progress to Delivery', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
              Text('${(progress['progress'] * 100).toInt()}%', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF1A1C1E))),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress['progress'],
              backgroundColor: Colors.grey[100],
              valueColor: const AlwaysStoppedAnimation(Color(0xFF6C63FF)),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF6C63FF).withOpacity(0.05), borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Baby's Development:", style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF6C63FF))),
                const SizedBox(height: 4),
                Text('Size of a lime. Baby starts moving arms and legs.', style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700])),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(LucideIcons.calendar, size: 14, color: Colors.grey[400]),
              const SizedBox(width: 8),
              Text('Estimated Delivery: ${progress['edd']}', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKickCounterCard() {
    bool isMobile = MediaQuery.of(context).size.width <= 900;
    return Container(
      width: isMobile ? double.infinity : 320,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFFFEBF2), shape: BoxShape.circle),
            child: const Icon(LucideIcons.baby, color: Color(0xFFFF4081), size: 32),
          ),
          const SizedBox(height: 16),
          Text('$_kickCount', style: GoogleFonts.poppins(fontSize: 48, fontWeight: FontWeight.bold, color: const Color(0xFF1A1C1E))),
          Text('Kicks Today', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500])),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _logKick,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4081),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('LOG A KICK', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                const SizedBox(width: 8),
                const Icon(LucideIcons.footprints, size: 18),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Average: 10-12 kicks every 2 hours is normal.',
            style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  Widget _buildPregnancyVitalsCard() {
    bool isMobile = MediaQuery.of(context).size.width <= 900;
    return Container(
      width: isMobile ? double.infinity : 320,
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
            children: [
              const Icon(LucideIcons.heartPulse, color: Color(0xFFFF5252), size: 18),
              const SizedBox(width: 8),
              Text('Health Vitals', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 20),
          Text('BLOOD PRESSURE (MMHG)', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _bpSystolicController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Sys',
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('/', style: TextStyle(fontSize: 20, color: Colors.grey))),
              Expanded(
                child: TextField(
                  controller: _bpDiastolicController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Dia',
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFF6C63FF), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('BLOOD SUGAR (MG/DL)', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _bloodSugarController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Value',
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFF6C63FF), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationScheduleCard() {
    final completedCount = _scheduleItems.where((item) => item['completed'] == true).length;
    final totalCount = _scheduleItems.length;

    return Container(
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
              Text("Today's Schedule", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                child: Text('$completedCount/$totalCount Done', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey[600])),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_isLoadingSchedule)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
          else if (_scheduleItems.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(child: Text('No schedule items for today.', style: TextStyle(color: Colors.grey[500]))),
            )
          else
            ..._scheduleItems.map((item) => _buildScheduleItem({
              'type': item['type'],
              'title': item['title'],
              'time': item['time'],
              'completed': item['completed']
            })).toList(),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(Map<String, dynamic> item) {
    String type = item['type'] ?? 'Medicine';
    String name = item['title'] ?? 'Item';
    String time = item['time'] ?? '00:00:00';
    bool completed = item['completed'] == true;

    IconData icon;
    Color color;

    if (type == 'Diet') {
      icon = LucideIcons.utensils;
      color = Colors.green;
    } else if (type == 'Exercise') {
      icon = LucideIcons.dumbbell;
      color = Colors.orange;
    } else {
      icon = LucideIcons.pill;
      color = const Color(0xFF6C63FF);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, decoration: completed ? TextDecoration.lineThrough : null)),
                  Row(
                    children: [
                      Icon(LucideIcons.clock, size: 12, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text(time, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500])),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                        child: Text(type, style: TextStyle(fontSize: 8, color: color, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(completed ? 'Done' : 'Mark Done', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: completed ? Colors.green : const Color(0xFF6C63FF))),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationScheduleItem(String name, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFF6C63FF).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: const Icon(LucideIcons.pill, color: Color(0xFF6C63FF), size: 18),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                  Row(
                    children: [
                      Icon(LucideIcons.clock, size: 12, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text(time, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500])),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(LucideIcons.externalLink, size: 16, color: Colors.grey),
            const SizedBox(width: 8),
            Text('Mark Done', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF6C63FF))),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessCard() {
    return _buildSimpleCard(
      'Quick Access',
      LucideIcons.layoutGrid,
      const Color(0xFF6C63FF),
      Column(
        children: [
          _buildQuickAccessItem('Profile', LucideIcons.user, 'profile'),
          _buildQuickAccessItem('Settings', LucideIcons.settings, 'settings'),
          _buildQuickAccessItem('Diet Plan', LucideIcons.utensils, 'diet'),
        ],
      ),
    );
  }

  Widget _buildQuickAccessItem(String label, IconData icon, String key) {
    return InkWell(
      onTap: () => widget.onNavigate(key),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Text(label, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[800])),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryGrid() {
    return _buildSimpleCard(
      'Summary',
      LucideIcons.listTodo,
      const Color(0xFF6C63FF),
      Column(
        children: [
          _buildSummaryItem('Daily Goal', '85%', Colors.green),
          _buildSummaryItem('Activity', 'Moderate', Colors.blue),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
          Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildPregnancyDashboard(BuildContext context) {
    final profile = context.read<AuthProvider>().profile;
    bool isMobile = MediaQuery.of(context).size.width <= 900;

    return Column(
      children: [
        if (isMobile) ...[
          _buildPregnancyProgressCard(profile?.lastPeriodDate),
          const SizedBox(height: 20),
          _buildKickCounterCard(),
          const SizedBox(height: 20),
          _buildPregnancyVitalsCard(),
        ] else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPregnancyProgressCard(profile?.lastPeriodDate),
                const SizedBox(width: 20),
                _buildKickCounterCard(),
                const SizedBox(width: 20),
                _buildPregnancyVitalsCard(),
              ],
            ),
          ),
        const SizedBox(height: 32),
        if (isMobile) ...[
          _buildMedicationScheduleCard(),
          const SizedBox(height: 20),
          _buildQuickAccessCard(),
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildMedicationScheduleCard()),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    _buildQuickAccessCard(),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildInvitationsBanner(BuildContext context, List<dynamic> invites) {
    if (invites.isEmpty) return const SizedBox.shrink();
    final invite = invites.first;
    final inviterName = invite['patient_user']?['fullName'] ?? invite['user']?['fullName'] ?? 'Someone'; 
    final role = invite['role']?.toString().toLowerCase() ?? 'caregiver';
    final title = role == 'doctor' ? 'Doctor Invitation' : 'Caregiver Invitation';

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.orange.withOpacity(0.15), shape: BoxShape.circle),
            child: const Icon(LucideIcons.userPlus, color: Colors.orange, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.orange[800], fontSize: 13)),
                const SizedBox(height: 2),
                Text('$inviterName invited you.', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700])),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final provider = Provider.of<CaregiverProvider>(context, listen: false);
              final auth = Provider.of<AuthProvider>(context, listen: false);
              await provider.respondInvitation(invite['_id'].toString(), 'active', auth.user!.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invitation Accepted!'), backgroundColor: Colors.green));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text('Accept', style: GoogleFonts.poppins(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
