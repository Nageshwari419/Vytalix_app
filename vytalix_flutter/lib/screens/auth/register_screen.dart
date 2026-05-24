import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import '../../providers/auth_provider.dart';
import '../../utils/data_constants.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // Form Controllers
  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  late final TextEditingController _phoneController;
  late final TextEditingController _dobController;
  late final TextEditingController _emergencyContactController;
  late final TextEditingController _emergencyPhoneController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _conditionsController;
  late final TextEditingController _otherConditionController;
  late final TextEditingController _doctorHospitalController;
  late final TextEditingController _medicalConditionsController;
  late final TextEditingController _allergiesController;
  late final TextEditingController _medicationsController;
  late final TextEditingController _surgeryDetailsController;
  late final TextEditingController _lmpController;
  late final TextEditingController _eddController;
  late final TextEditingController _hospitalNameController;
  late final TextEditingController _supplementsController;
  late final TextEditingController _complicationsController;
  late final TextEditingController _highRiskComplicationController;
  late final TextEditingController _medicineReminderController;
  late final TextEditingController _chronicDiseasesController;
  late final TextEditingController _lastVisitController;
  late final TextEditingController _hospitalPreferenceController;
  late final TextEditingController _patientNameController;
  late final TextEditingController _sleepHoursController;
  late final TextEditingController _physicalActivitiesController;
  final List<Uint8List> _selectedRecordBytes = [];

  Future<void> _pickMedicalRecord() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedRecordBytes.add(bytes);
      });
    }
  }
  
  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _phoneController = TextEditingController();
    _dobController = TextEditingController();
    _emergencyContactController = TextEditingController();
    _emergencyPhoneController = TextEditingController();
    _heightController = TextEditingController();
    _weightController = TextEditingController();
    _conditionsController = TextEditingController();
    _otherConditionController = TextEditingController();
    _doctorHospitalController = TextEditingController();
    _medicalConditionsController = TextEditingController();
    _allergiesController = TextEditingController();
    _medicationsController = TextEditingController();
    _surgeryDetailsController = TextEditingController();
    _lmpController = TextEditingController();
    _eddController = TextEditingController();
    _hospitalNameController = TextEditingController();
    _supplementsController = TextEditingController();
    _complicationsController = TextEditingController();
    _highRiskComplicationController = TextEditingController();
    _medicineReminderController = TextEditingController();
    _chronicDiseasesController = TextEditingController();
    _lastVisitController = TextEditingController();
    _hospitalPreferenceController = TextEditingController();
    _patientNameController = TextEditingController();
    _sleepHoursController = TextEditingController();
    _physicalActivitiesController = TextEditingController();

    _heightController.addListener(_calculateBMI);
    _weightController.addListener(_calculateBMI);
  }

  void _calculateBMI() {
    if (_heightController.text.isNotEmpty && _weightController.text.isNotEmpty) {
      double height = double.tryParse(_heightController.text) ?? 0;
      double weight = double.tryParse(_weightController.text) ?? 0;
      if (height > 0 && weight > 0) {
        setState(() {
          _bmi = weight / ((height / 100) * (height / 100));
          if (_bmi < 18.5) {
            _bmiCategory = 'Underweight';
            _bmiColor = Colors.blue;
          } else if (_bmi < 25) {
            _bmiCategory = 'Normal';
            _bmiColor = Colors.green;
          } else if (_bmi < 30) {
            _bmiCategory = 'Overweight';
            _bmiColor = Colors.orange;
          } else {
            _bmiCategory = 'Obese';
            _bmiColor = Colors.red;
          }
        });
      }
    }
  }

  // Selections
  String? _gender;
  String? _userType;
  String? _bloodGroup;
  String? _country = 'IN';
  String? _state;
  String? _district;
  String? _weightUnit = 'kg';
  String? _doctorSpecialty;
  String? _relationship;
  
  Uint8List? _profileImageBytes;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _acceptedTerms = false;
  List<String> _selectedConditions = [];
  
  // New state for refined flow
  bool? _hasSurgery;
  String? _trimester;
  bool? _isFirstPregnancy;
  bool? _isHighRisk;
  double _bmi = 0;
  String _bmiCategory = '';
  Color _bmiColor = Colors.grey;
  bool _isEmailVerified = false;

  // New Selections for Elder/Youngster
  String? _mobilityStatus;
  String? _fitnessGoal;
  String? _workType;
  String? _stressLevel;

  final List<String> _bloodGroups = ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"];

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _emergencyContactController.dispose();
    _emergencyPhoneController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _conditionsController.dispose();
    _otherConditionController.dispose();
    _doctorHospitalController.dispose();
    _medicalConditionsController.dispose();
    _allergiesController.dispose();
    _medicationsController.dispose();
    _surgeryDetailsController.dispose();
    _lmpController.dispose();
    _eddController.dispose();
    _hospitalNameController.dispose();
    _supplementsController.dispose();
    _complicationsController.dispose();
    _highRiskComplicationController.dispose();
    _medicineReminderController.dispose();
    _chronicDiseasesController.dispose();
    _lastVisitController.dispose();
    _hospitalPreferenceController.dispose();
    _patientNameController.dispose();
    _sleepHoursController.dispose();
    _physicalActivitiesController.dispose();
    super.dispose();
  }

  int _getTotalSteps() {
    return 6;
  }

  void _nextStep() {
    if (_currentStep == 0 && !_isEmailVerified) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please verify your email address first.')));
      return;
    }
    if (_currentStep < _getTotalSteps() - 1) {
      setState(() => _currentStep++);
    }
  }

  void _sendOTPAndShowDialog() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final res = await authProvider.sendOTP(_emailController.text);
    if (!mounted) return;
    Navigator.pop(context); // Close loading

    if (res['success'] == true) {
      _showEnterOTPDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Failed to send OTP')));
    }
  }

  void _showEnterOTPDialog() {
    final otpController = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Verify Email', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('We have sent an OTP code to ${_emailController.text}.', style: GoogleFonts.poppins(fontSize: 13)),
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
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              
              showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator()));
              final res = await authProvider.verifyOTP(_emailController.text, otpController.text);
              if (!mounted) return;
              Navigator.pop(context); // close loading

              if (res['success'] == true) {
                Navigator.pop(context); // close OTP Dialog
                setState(() => _isEmailVerified = true);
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

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  double _getPasswordStrength() {
    String p = _passwordController.text;
    if (p.isEmpty) return 0;
    double strength = 0;
    if (p.length >= 8) strength += 0.25;
    if (p.contains(RegExp(r'[A-Z]'))) strength += 0.25;
    if (p.contains(RegExp(r'[a-z]'))) strength += 0.15;
    if (p.contains(RegExp(r'[0-9]'))) strength += 0.15;
    if (p.contains(RegExp(r'[!@#\$&*~]'))) strength += 0.2;
    return strength;
  }

  String _getPasswordStrengthText() {
    double s = _getPasswordStrength();
    if (s == 0) return '';
    if (s < 0.4) return 'Weak';
    if (s < 0.7) return 'Fair';
    return 'Strong';
  }

  Color _getPasswordStrengthColor() {
    double s = _getPasswordStrength();
    if (s < 0.4) return Colors.red;
    if (s < 0.7) return Colors.orange;
    return Colors.green;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() => _profileImageBytes = bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: _currentStep > 0 ? IconButton(icon: Icon(LucideIcons.arrowLeft), onPressed: _prevStep) : null,
      ),
      body: Column(
        children: [
          _buildStepIndicator(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: _buildStepContent(),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    int totalSteps = _getTotalSteps();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(totalSteps, (index) {
          bool isCompleted = index < _currentStep;
          bool isCurrent = index == _currentStep;
          
          return Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted || isCurrent ? const Color(0xFF6C63FF) : Colors.grey[200],
                  border: isCurrent ? Border.all(color: const Color(0xFF6C63FF), width: 2) : null,
                ),
                child: Center(
                  child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 18)
                    : Text(
                        (index + 1).toString(),
                        style: TextStyle(
                          color: isCurrent ? Colors.white : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                ),
              ),
              if (index < totalSteps - 1)
                Container(
                  width: 30,
                  height: 2,
                  color: isCompleted ? const Color(0xFF6C63FF) : Colors.grey[200],
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildStepContent() {
    try {
      // Doctor sub-case removed to use generic 6 steps
      switch (_currentStep) {
        case 0: return _buildBasicInfoStep();
        case 1: return _buildProfilePhotoStep();
        case 2: return _buildHealthInfoStep();
        case 3: return _buildCategoryDetailsStep();
        case 4: return _buildReviewStep();
        case 5: return _buildConsentStep();
        default: return const SizedBox.shrink();
      }
    } catch (e) {
      return Center(
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('Error rendering step: $e', style: const TextStyle(color: Colors.red)),
          ],
        ),
      );
    }
  }

  Widget _buildCategoryDetailsStep() {
    if (_userType == 'elderly') return _buildElderStep();
    if (_userType == 'youngster') return _buildYoungsterStep();
    if (_userType == 'pregnant') return _buildPregnancyStep();
    if (_userType == 'doctor') return _buildYoungsterStep();
    return const Center(child: Text('No additional details required for this user type.'));
  }

  Widget _buildElderStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.user, size: 18, color: Color(0xFF6C63FF)),
            const SizedBox(width: 8),
            Text('Elder Specific Details', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _buildDropdownField('Mobility Status', LucideIcons.user, _mobilityStatus, const [
                DropdownMenuItem(value: 'independent', child: Text('Independent')),
                DropdownMenuItem(value: 'assistance', child: Text('Needs Assistance')),
                DropdownMenuItem(value: 'wheelchair', child: Text('Wheelchair')),
                DropdownMenuItem(value: 'bedridden', child: Text('Bedridden')),
              ], (v) => setState(() => _mobilityStatus = v)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTextField(
                _medicineReminderController, 
                'Medicine Reminder Time', 
                LucideIcons.clock, 
                hint: '-- : --',
                readOnly: true,
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (picked != null) {
                    setState(() {
                      _medicineReminderController.text = picked.format(context);
                    });
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(_chronicDiseasesController, 'Chronic Diseases (If any)', LucideIcons.activity, hint: 'e.g. Arthritis, Parkinson\'s'),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildTextField(_lastVisitController, 'Last Doctor Visit', LucideIcons.calendar, 
                readOnly: true, 
                hint: 'dd-mm-yyyy',
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context, 
                    initialDate: DateTime.now(), 
                    firstDate: DateTime(2000), 
                    lastDate: DateTime(2100), // Allowing future dates
                  );
                  if (picked != null) setState(() => _lastVisitController.text = DateFormat('dd-MM-yyyy').format(picked));
                },
                suffix: Icon(LucideIcons.calendar, size: 18)
              ),
            ),
            const SizedBox(width: 16),
            Expanded(child: _buildTextField(_hospitalPreferenceController, 'Hospital Preference', LucideIcons.home, hint: 'Preferred hospital name')),
          ],
        ),
      ],
    );
  }

  Widget _buildYoungsterStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.trendingUp, size: 18, color: Color(0xFF6C63FF)),
            const SizedBox(width: 8),
            Text('Fitness & Lifestyle', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _buildDropdownField('Fitness Goal', LucideIcons.user, _fitnessGoal, const [
                DropdownMenuItem(value: 'general', child: Text('General Fitness')),
                DropdownMenuItem(value: 'weightloss', child: Text('Weight Loss')),
                DropdownMenuItem(value: 'muscle', child: Text('Muscle Gain')),
                DropdownMenuItem(value: 'flexibility', child: Text('Flexibility')),
              ], (v) => setState(() => _fitnessGoal = v)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDropdownField('Work Type', LucideIcons.briefcase, _workType, const [
                DropdownMenuItem(value: 'doctor_work', child: Text('Doctor / Healthcare')),
                DropdownMenuItem(value: 'office', child: Text('Office / Desk Job')),
                DropdownMenuItem(value: 'active', child: Text('Field Work / Active')),
                DropdownMenuItem(value: 'manual', child: Text('Manual Labor')),
                DropdownMenuItem(value: 'student', child: Text('Student')),
              ], (v) => setState(() => _workType = v)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildTextField(_sleepHoursController, 'Daily Sleep Hours', LucideIcons.moon, hint: '7-8', keyboardType: TextInputType.number)),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDropdownField('Current Stress Level', LucideIcons.activity, _stressLevel, const [
                DropdownMenuItem(value: 'low', child: Text('Low')),
                DropdownMenuItem(value: 'moderate', child: Text('Moderate')),
                DropdownMenuItem(value: 'high', child: Text('High')),
              ], (v) => setState(() => _stressLevel = v)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(_physicalActivitiesController, 'Sports / Physical Activities', LucideIcons.activity, hint: 'e.g. Football, Swimming, Cricket'),
      ],
    );
  }

  Widget _buildBasicInfoStep() {
    bool passwordsMatch = _passwordController.text.isNotEmpty && 
                         _passwordController.text == _confirmPasswordController.text;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(_fullNameController, 'Full Name', LucideIcons.user, hint: 'NAGESHWARI S'),
        const SizedBox(height: 16),
        _buildTextField(
          _emailController, 
          'Email', 
          LucideIcons.mail, 
          keyboardType: TextInputType.emailAddress, 
          hint: 'nageshwari419@outlook.com',
          suffix: _isEmailVerified 
            ? const Icon(Icons.check_circle, color: Colors.green, size: 20)
            : TextButton(
                onPressed: () {
                  if (_emailController.text.isEmpty || !_emailController.text.contains('@')) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid email to verify')));
                    return;
                  }
                  _sendOTPAndShowDialog();
                },
                child: const Text('Verify', style: TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold)),
              ),
        ),
        const SizedBox(height: 16),
        _buildTextField(_passwordController, 'Password', LucideIcons.lock, 
          obscureText: !_isPasswordVisible, 
          hint: 'Enter password',
          onChanged: (v) => setState(() {}),
          suffix: IconButton(
            icon: Icon(_isPasswordVisible ? LucideIcons.eye : LucideIcons.eyeOff, size: 20),
            onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
          ),
        ),
        if (_passwordController.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Password strength: ', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              Text(_getPasswordStrengthText(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _getPasswordStrengthColor())),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: _getPasswordStrength(),
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(_getPasswordStrengthColor()),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 4),
          Text('Use 8+ characters with uppercase, lowercase, numbers, and symbols', 
            style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        ],
        const SizedBox(height: 16),
        _buildTextField(_confirmPasswordController, 'Confirm Password', LucideIcons.lock, 
          obscureText: !_isConfirmPasswordVisible, 
          hint: 'Confirm password',
          onChanged: (v) => setState(() {}),
          suffix: IconButton(
            icon: Icon(_isConfirmPasswordVisible ? LucideIcons.eye : LucideIcons.eyeOff, size: 20),
            onPressed: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
          ),
        ),
        if (_confirmPasswordController.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                _passwordController.text == _confirmPasswordController.text ? Icons.check : Icons.close,
                size: 14,
                color: _passwordController.text == _confirmPasswordController.text ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 4),
              Text(
                _passwordController.text == _confirmPasswordController.text ? 'Passwords match' : 'Passwords do not match',
                style: TextStyle(
                  fontSize: 12,
                  color: _passwordController.text == _confirmPasswordController.text ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildTextField(_phoneController, 'Phone', LucideIcons.phone, keyboardType: TextInputType.phone, hint: '09345549983')),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTextField(_dobController, 'Date of Birth', LucideIcons.calendar, 
                readOnly: true, 
                onTap: _selectDate,
                hint: '04-02-2002',
                suffix: Icon(LucideIcons.calendar, size: 18),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildGenderDropdown()),
            const SizedBox(width: 16),
            Expanded(child: _buildUserTypeDropdown()),
          ],
        ),
        const SizedBox(height: 16),
        _buildBloodGroupDropdown(),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: _buildTextField(_emergencyContactController, 'Emergency Contact Name', LucideIcons.user, hint: 'Edith')),
            const SizedBox(width: 16),
            Expanded(child: _buildTextField(_emergencyPhoneController, 'Emergency Contact Phone', LucideIcons.phone, keyboardType: TextInputType.phone, hint: '06369642106')),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Icon(LucideIcons.mapPin, size: 18, color: Color(0xFF6C63FF)),
            const SizedBox(width: 8),
            Text('Address Details', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildCountryDropdown()),
            const SizedBox(width: 16),
            Expanded(child: _buildStateDropdown()),
          ],
        ),
        const SizedBox(height: 16),
        _buildDistrictDropdown(),
        if (_userType == 'doctor') ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.stethoscope, size: 18, color: Color(0xFF6C63FF)),
                    const SizedBox(width: 8),
                    Text('Doctor Professional Details', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField(_doctorHospitalController, 'Hospital / Clinic Name', LucideIcons.building2, hint: 'General Hospital'),
                const SizedBox(height: 16),
                _buildDoctorSpecialtyDropdown(),
              ],
            ),
          ),
        ],
        // Professional details removed
        // Patient Details section removed
      ],
    );
  }


  Widget _buildProfilePhotoStep() {
    return Column(
      children: [
        const Text('Add a Profile Photo', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('This helps doctors and caregivers identify you easily.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 48),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[200],
              border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3), width: 2, style: BorderStyle.solid),
            ),
            child: ClipOval(
              child: _profileImageBytes != null 
                ? Image.memory(_profileImageBytes!, fit: BoxFit.cover, width: 160, height: 160)
                : const Icon(LucideIcons.camera, size: 48, color: Colors.grey),
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (_profileImageBytes != null)
          TextButton(onPressed: () => setState(() => _profileImageBytes = null), child: const Text('Remove Photo', style: TextStyle(color: Colors.red))),
      ],
    );
  }

  Widget _buildHealthInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.settings, size: 18, color: Color(0xFF6C63FF)),
            const SizedBox(width: 8),
            Text('Measurements & BMI', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildTextField(_heightController, 'Height (cm)', LucideIcons.ruler, keyboardType: TextInputType.number, hint: '153')),
            const SizedBox(width: 16),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: _buildTextField(_weightController, 'Weight', LucideIcons.scale, keyboardType: TextInputType.number, hint: '86')),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('kg', style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                        const Icon(Icons.keyboard_arrow_down, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_bmi > 0) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F0F7).withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E5E5)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Auto-calculated BMI', style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(_bmi.toStringAsFixed(1), style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: _bmiColor)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _bmiColor),
                  ),
                  child: Text(_bmiCategory, style: GoogleFonts.poppins(color: _bmiColor, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 32),
        Row(
          children: [
            Icon(LucideIcons.zap, size: 18, color: Color(0xFF6C63FF)),
            const SizedBox(width: 8),
            Text('Health Conditions & Habits', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 16),
        Text('Do you have any medical conditions?', style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF1A1C1E))),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: ["Diabetes", "Blood Pressure", "Thyroid", "Heart Disease", "Asthma", "Other", "None"].map((cond) {
            bool isSelected = _selectedConditions.contains(cond);
            return FilterChip(
              label: Text(cond, style: GoogleFonts.poppins(fontSize: 13, color: isSelected ? Colors.white : Colors.grey[700])),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (selected) {
                setState(() {
                  if (cond == "None") {
                    _selectedConditions = ["None"];
                  } else {
                    _selectedConditions.remove("None");
                    if (selected) {
                      _selectedConditions.add(cond);
                    } else {
                      _selectedConditions.remove(cond);
                    }
                  }
                });
              },
              selectedColor: const Color(0xFF917CFF),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: isSelected ? const Color(0xFF917CFF) : Colors.grey[300]!),
              ),
            );
          }).toList(),
        ),
        if (_selectedConditions.isNotEmpty && !_selectedConditions.contains("None")) ...[
          if (_selectedConditions.contains("Other")) ...[
            const SizedBox(height: 20),
            Text('Specify Other Condition', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            _buildTextField(_otherConditionController, '', LucideIcons.heart, hint: 'e.g. Thyroid, Migraine'),
          ],
          const SizedBox(height: 24),
          Text('Allergies', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          _buildTextField(_allergiesController, '', LucideIcons.alertTriangle, hint: 'Any drug or food allergies'),
          const SizedBox(height: 24),
          Text('Current Medications', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          _buildTextField(_medicationsController, '', LucideIcons.pill, hint: 'List your medicines'),
          const SizedBox(height: 24),
          Text('Any major surgery happened?', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildToggleButton('Yes', _hasSurgery == true, () => setState(() => _hasSurgery = true)),
              const SizedBox(width: 12),
              _buildToggleButton('No', _hasSurgery == false, () => setState(() => _hasSurgery = false)),
            ],
          ),
          if (_hasSurgery == true) ...[
            const SizedBox(height: 16),
            Text('Specify Surgery Details', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _surgeryDetailsController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Please describe the surgery and when it happened',
                hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 13),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
          const SizedBox(height: 32),
          Row(
            children: [
              Icon(LucideIcons.fileText, size: 18, color: Color(0xFF6C63FF)),
              const SizedBox(width: 8),
              Text('Medical Records & Reports', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _pickMedicalRecord,
            child: Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!, style: BorderStyle.none),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.upload, color: Colors.grey, size: 28),
                  const SizedBox(height: 8),
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
                      children: const [
                        TextSpan(text: 'Click to upload ', style: TextStyle(color: Color(0xFF917CFF), fontWeight: FontWeight.w600)),
                        TextSpan(text: 'or drag and drop'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Images (PNG, JPG)', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[400])),
                ],
              ),
            ),
          ),
          if (_selectedRecordBytes.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _selectedRecordBytes.asMap().entries.map((entry) {
                final index = entry.key;
                final bytes = entry.value;
                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(bytes, width: 80, height: 80, fit: BoxFit.cover),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedRecordBytes.removeAt(index)),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                          child: const Icon(LucideIcons.x, size: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildToggleButton(String label, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF917CFF) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? const Color(0xFF917CFF) : Colors.grey[300]!),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.grey[700],
              ),
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildPregnancyStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.activity, size: 18, color: Color(0xFF6C63FF)),
            const SizedBox(width: 8),
            Text('Pregnancy Tracker Details', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: _buildTextField(_lmpController, 'Last Menstrual Period (LMP)', LucideIcons.calendar, readOnly: true, onTap: () => _selectSpecificDate(_lmpController), hint: '28-01-2026')),
            const SizedBox(width: 16),
            Expanded(child: _buildTextField(_eddController, 'Due Date (EDD)', LucideIcons.calendar, readOnly: true, onTap: () => _selectSpecificDate(_eddController), hint: '04-11-2026')),
          ],
        ),
        const SizedBox(height: 16),
        _buildTrimesterDropdown(),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Is this your first pregnancy?', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildMiniToggleButton('Yes', _isFirstPregnancy == true, () => setState(() => _isFirstPregnancy = true)),
                      const SizedBox(width: 8),
                      _buildMiniToggleButton('No', _isFirstPregnancy == false, () => setState(() => _isFirstPregnancy = false)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Is this a high-risk pregnancy?', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildMiniToggleButton('Yes', _isHighRisk == true, () => setState(() => _isHighRisk = true)),
                      const SizedBox(width: 8),
                      _buildMiniToggleButton('No / Unsure', _isHighRisk == false, () => setState(() => _isHighRisk = false)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildTextField(_hospitalNameController, 'Hospital Name', LucideIcons.building, hint: 'CMC'),
        const SizedBox(height: 16),
        _buildTextField(_supplementsController, 'Supplements (Iron/Calcium)', LucideIcons.pill, hint: 'Folic Acid'),
        if (_isHighRisk == true) ...[
          const SizedBox(height: 24),
          _buildTextField(_highRiskComplicationController, 'High-Risk Pregnancy Details', LucideIcons.alertTriangle, hint: 'e.g. Gestational Diabetes, B.P issues'),
        ],
        if (_isFirstPregnancy != true) ...[
          const SizedBox(height: 24),
          _buildTextField(_complicationsController, 'Previous Medical Complications', LucideIcons.alertCircle, hint: 'e.g. Hypertension in past pregnancy'),
        ],
      ],
    );
  }

  Widget _buildDoctorStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.stethoscope, size: 18, color: Color(0xFF6C63FF)),
            const SizedBox(width: 8),
            Text('Doctor Professional Details', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 24),
        _buildTextField(_doctorHospitalController, 'Hospital / Clinic Name', LucideIcons.building2, hint: 'General Hospital'),
        const SizedBox(height: 16),
        _buildDoctorSpecialtyDropdown(),
      ],
    );
  }

  Widget _buildTrimesterDropdown() {
    return _buildDropdownField('Trimester', LucideIcons.list, _trimester, const [
      DropdownMenuItem(value: '1st', child: Text('1st Trimester')),
      DropdownMenuItem(value: '2nd', child: Text('2nd Trimester')),
      DropdownMenuItem(value: '3rd', child: Text('3rd Trimester')),
    ], (v) => setState(() => _trimester = v));
  }

  Widget _buildMiniToggleButton(String label, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF917CFF) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? const Color(0xFF917CFF) : Colors.grey[300]!),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.grey[700],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectSpecificDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        controller.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  Widget _buildDoctorSpecialtyDropdown() {
    return _buildDropdownField('Specialty', LucideIcons.stethoscope, _doctorSpecialty, const [
      DropdownMenuItem(value: 'General Physician', child: Text('General Physician')),
      DropdownMenuItem(value: 'Cardiologist', child: Text('Cardiologist')),
      DropdownMenuItem(value: 'Diabetologist', child: Text('Diabetologist')),
      DropdownMenuItem(value: 'Gynaecologist', child: Text('Gynaecologist')),
      DropdownMenuItem(value: 'Pediatrician', child: Text('Pediatrician')),
    ], (v) => setState(() => _doctorSpecialty = v));
  }

  Widget _buildReviewStep() {
    bool isSimplified = _userType == 'doctor';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.clipboardList, size: 18, color: Color(0xFF6C63FF)),
            const SizedBox(width: 8),
            Text('Review Your Information', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 16),
        _buildReviewCard('Personal Information', LucideIcons.user, 0, {
          'Name': _fullNameController.text,
          'Type': _getUserTypeLabel(),
          'Phone': _phoneController.text,
          'Gender': _gender ?? 'N/A',
          'Address': '${_district ?? "N/A"}, ${_state ?? "N/A"}',
        }),
        const SizedBox(height: 12),
        _buildPhotoReviewCard(),
        if (!isSimplified) ...[
          const SizedBox(height: 12),
          _buildReviewCard('Health & Measurements', LucideIcons.heart, 2, {
            'Height': '${_heightController.text} cm',
            'Weight': '${_weightController.text} kg',
            'BMI': _bmi.toStringAsFixed(1),
            'Blood': _bloodGroup ?? 'N/A',
            'Conditions': _selectedConditions.join(', '),
            'Major Surgery': _hasSurgery == true ? 'Yes' : 'No',
          }),
        ],
        if (_getCategoryDetails().isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildReviewCard('${_getUserTypeLabel()} Details', LucideIcons.activity, isSimplified ? 0 : 3, _getCategoryDetails()),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F0F7),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(LucideIcons.info, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Please ensure all information is correct. You can edit any section by clicking on it.',
                  style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[700]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewCard(String title, IconData icon, int stepIndex, Map<String, String> data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: const Color(0xFF6C63FF)),
                  const SizedBox(width: 8),
                  Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF1A1C1E))),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.edit, size: 16, color: Colors.grey),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _currentStep = stepIndex),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: data.entries.map((e) {
              return SizedBox(
                width: 140,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.key, style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 11)),
                    Text(e.value, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12, color: const Color(0xFF1A1C1E))),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoReviewCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(LucideIcons.camera, size: 16, color: Color(0xFF6C63FF)),
              const SizedBox(width: 8),
              Text('Profile Photo', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF1A1C1E))),
            ],
          ),
          Row(
            children: [
              if (_profileImageBytes != null)
                ClipOval(
                  child: Image.memory(_profileImageBytes!, fit: BoxFit.cover, width: 36, height: 36),
                )
              else
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.grey[200],
                  child: const Icon(LucideIcons.user, size: 18, color: Colors.grey),
                ),
              const SizedBox(width: 12),
              Text(_profileImageBytes != null ? 'Photo updated' : 'No photo selected', 
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.edit, size: 16, color: Colors.grey),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _currentStep = 1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getUserTypeLabel() {
    switch (_userType) {
      case 'elderly': return 'Elder';
      case 'pregnant': return 'Pregnant';
      case 'youngster': return 'Youngster';
      case 'doctor': return 'Doctor';
      default: return 'N/A';
    }
  }

  Map<String, String> _getCategoryDetails() {
    if (_userType == 'elderly') {
      return {
        'Mobility': _mobilityStatus ?? 'N/A',
        'Medicine Time': _medicineReminderController.text,
        'Chronic Diseases': _chronicDiseasesController.text,
        'Last Doctor Visit': _lastVisitController.text,
        'Hospital Preference': _hospitalPreferenceController.text,
      };
    }
    if (_userType == 'youngster') {
      return {
        'Fitness Goal': _fitnessGoal ?? 'N/A',
        'Work Type': _workType ?? 'N/A',
        'Sleep Hours': _sleepHoursController.text,
        'Stress Level': _stressLevel ?? 'N/A',
        'Activities': _physicalActivitiesController.text,
      };
    }
    if (_userType == 'pregnant') {
      return {
        'LMP': _lmpController.text,
        'EDD': _eddController.text,
        'Trimester': _trimester ?? 'N/A',
        'First Pregnancy': _isFirstPregnancy == true ? 'Yes' : 'No',
        'High Risk': _isHighRisk == true ? 'Yes' : 'No',
        if (_isHighRisk == true) 'High Risk Details': _highRiskComplicationController.text,
        'Hospital': _hospitalNameController.text,
        'Supplements': _supplementsController.text,
        if (_isFirstPregnancy != true) 'Complications': _complicationsController.text,
      };
    }
    if (_userType == 'doctor') {
      return {
        'Specialty': _doctorSpecialty ?? 'N/A',
        'Hospital': _doctorHospitalController.text.isNotEmpty ? _doctorHospitalController.text : 'N/A',
        'Fitness Goal': _fitnessGoal ?? 'N/A',
        'Work Type': _workType ?? 'N/A',
        'Sleep Hours': _sleepHoursController.text,
        'Stress Level': _stressLevel ?? 'N/A',
        'Activities': _physicalActivitiesController.text,
      };
    }
    // Additional details removed
    return {};
  }

  Widget _buildConsentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.check, color: Color(0xFF6C63FF), size: 18),
                  const SizedBox(width: 8),
                  Text('Final Consent & Agreement', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF6C63FF))),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF3F4F6)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 24,
                      width: 24,
                      child: Checkbox(
                        value: _acceptedTerms,
                        onChanged: (v) => setState(() => _acceptedTerms = v!),
                        activeColor: const Color(0xFF6C63FF),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Health Data Monitoring Consent', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF1A1C1E))),
                          const SizedBox(height: 4),
                          Text('I agree to share my health data for monitoring purposes to receive personalized health insights.', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFEF3C7)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706), size: 16),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your data is encrypted and secure. By completing registration, you agree to our privacy policy.',
                        style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF92400E)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    int lastStepIndex = _getTotalSteps() - 1;
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(onPressed: _prevStep, child: const Text('Back')),
            ),
          if (_currentStep > 0) const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _currentStep == lastStepIndex ? (_acceptedTerms ? _handleRegister : null) : _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_currentStep == lastStepIndex ? 'Complete Registration' : 'Next'),
                  const SizedBox(width: 8),
                  Icon(_currentStep == lastStepIndex ? Icons.check : Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleRegister() async {
    if (!_acceptedTerms) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final registrationData = {
      'full_name': _fullNameController.text,
      'email': _emailController.text,
      'password': _passwordController.text,
      'phone': _phoneController.text,
      'dob': _dobController.text,
      'gender': _gender,
      'user_type': _userType,
      'blood_group': _bloodGroup,
      'country': _country,
      'state': _state,
      'district': _district,
      'emergency_name': _emergencyContactController.text,
      'emergency_phone': _emergencyPhoneController.text,
      'height': _heightController.text,
      'weight': _weightController.text,
      'bmi': _bmi.toStringAsFixed(1),
      'has_surgery': _hasSurgery == true ? 'Yes' : 'No',
      'surgery_details': _surgeryDetailsController.text,
      'conditions': _selectedConditions.map((c) => c == 'Other' && _otherConditionController.text.isNotEmpty ? 'Other: ${_otherConditionController.text}' : c).join(','),
      'medications': _medicationsController.text,
      'allergies': _allergiesController.text,
      'profile_photo': _profileImageBytes != null ? base64Encode(_profileImageBytes!) : null,
      'medical_records': _selectedRecordBytes.isNotEmpty 
          ? _selectedRecordBytes.map((b) => base64Encode(b)).toList().join('||') 
          : null,
    };

    if (_userType == 'elderly') {
      registrationData.addAll({
        'mobility_status': _mobilityStatus,
        'medicine_reminder_time': _medicineReminderController.text,
        'chronic_diseases': _chronicDiseasesController.text,
        'last_doctor_visit': _lastVisitController.text,
        'hospital_preference': _hospitalPreferenceController.text,
      });
    } else if (_userType == 'youngster') {
      registrationData.addAll({
        'fitness_goal': _fitnessGoal,
        'work_type': _workType,
        'sleep_hours': _sleepHoursController.text,
        'stress_level': _stressLevel,
        'physical_activities': _physicalActivitiesController.text,
      });
    } else if (_userType == 'pregnant') {
      registrationData.addAll({
        'trimester': _trimester,
        'is_first_pregnancy': _isFirstPregnancy == true ? 'Yes' : 'No',
        'is_high_risk': _isHighRisk == true ? 'Yes' : 'No',
        if (_isHighRisk == true) 'high_risk_details': _highRiskComplicationController.text,
        'hospital_name': _hospitalNameController.text,
        'supplements': _supplementsController.text,
        if (_isFirstPregnancy != true) 'complications': _complicationsController.text,
        'lastPeriodDate': _lmpController.text.isNotEmpty 
            ? DateFormat('yyyy-MM-dd').format(DateFormat('dd-MM-yyyy').parse(_lmpController.text)) 
            : null,
        'edd': _eddController.text.isNotEmpty 
            ? DateFormat('yyyy-MM-dd').format(DateFormat('dd-MM-yyyy').parse(_eddController.text)) 
            : null,
      });
    } else if (_userType == 'doctor') {
      registrationData.addAll({
        'specialty': _doctorSpecialty ?? 'N/A',
        'hospital_name': _doctorHospitalController.text,
        'fitness_goal': _fitnessGoal,
        'work_type': _workType,
        'sleep_hours': _sleepHoursController.text,
        'stress_level': _stressLevel,
        'physical_activities': _physicalActivitiesController.text,
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Row(
        children: [
          CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          SizedBox(width: 12),
          Text('Processing registration...'),
        ],
      )),
    );

    final result = await authProvider.register(registrationData);

    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful!')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Registration failed')),
        );
      }
    }
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, 
      {bool obscureText = false, TextInputType? keyboardType, Widget? suffix, VoidCallback? onTap, bool readOnly = false, String? hint, ValueChanged<String>? onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: const Color(0xFF1A1C1E))),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          onChanged: onChanged,
          style: GoogleFonts.poppins(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 13),
            prefixIcon: Icon(icon, size: 20),
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(String label, IconData icon, String? value, List<DropdownMenuItem<String>> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: const Color(0xFF1A1C1E))),
          const SizedBox(height: 8),
        ],
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20),
          ),
          items: items,
          onChanged: onChanged,
          style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF1A1C1E)),
        ),
      ],
    );
  }

  Widget _buildGenderDropdown() {
    return _buildDropdownField('Gender', LucideIcons.user, _gender, const [
      DropdownMenuItem(value: 'male', child: Text('Male')),
      DropdownMenuItem(value: 'female', child: Text('Female')),
      DropdownMenuItem(value: 'other', child: Text('Other')),
    ], (v) => setState(() => _gender = v));
  }

  Widget _buildUserTypeDropdown() {
    return _buildDropdownField('User Type', LucideIcons.users, _userType, const [
      DropdownMenuItem(value: 'elderly', child: Text('Elder (60+)')),
      DropdownMenuItem(value: 'pregnant', child: Text('Pregnant')),
      DropdownMenuItem(value: 'youngster', child: Text('Youngster')),
      DropdownMenuItem(value: 'doctor', child: Text('Doctor')),
    ], (v) => setState(() => _userType = v));
  }

  Widget _buildBloodGroupDropdown() {
    return _buildDropdownField('Blood Group', LucideIcons.droplet, _bloodGroup, 
      _bloodGroups.map((bg) => DropdownMenuItem(value: bg, child: Text(bg))).toList(),
      (v) => setState(() => _bloodGroup = v)
    );
  }

  Widget _buildCountryDropdown() {
    return _buildDropdownField('Country', LucideIcons.globe, _country, 
      countries.map((c) => DropdownMenuItem(value: c['code'], child: Text(c['name']!))).toList(),
      (v) => setState(() {
        _country = v;
        _state = null;
        _district = null;
      })
    );
  }

  Widget _buildStateDropdown() {
    return _buildDropdownField('State', LucideIcons.mapPin, _state, 
      indianStatesAndDistricts.keys.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
      (v) => setState(() {
        _state = v;
        _district = null;
      })
    );
  }

  Widget _buildDistrictDropdown() {
    List<String> districts = _state != null ? (indianStatesAndDistricts[_state] ?? []) : [];
    return _buildDropdownField('City / District', LucideIcons.map, _district, 
      districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
      (v) => setState(() => _district = v)
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }
}
