import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

// ═══════════════════════════════════════════════════════════════════
// ROLE SELECTION SCREEN — First screen user sees after onboarding
// Big, friendly cards for Patient / ASHA Worker / PHC Admin
// ═══════════════════════════════════════════════════════════════════

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // Logo + title
              Row(
                children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                      gradient: AppGradients.green,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(
                        color: AppColors.green.withOpacity(0.3),
                        blurRadius: 12, offset: const Offset(0, 4),
                      )],
                    ),
                    child: const Center(child: Text('🌿', style: TextStyle(fontSize: 26))),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(text: const TextSpan(
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                        children: [
                          TextSpan(text: 'Arogya', style: TextStyle(color: AppColors.textDark)),
                          TextSpan(text: 'AI', style: TextStyle(color: AppColors.saffron)),
                        ],
                      )),
                      const Text('आरोग्य AI', style: TextStyle(
                        fontSize: 13, color: AppColors.textLight, fontWeight: FontWeight.w600,
                      )),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 36),

              const Text('आप कौन हैं?', style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.w900,
                color: AppColors.textDark,
              )),
              const Text('Who are you?', style: TextStyle(
                fontSize: 16, color: AppColors.textLight, fontWeight: FontWeight.w500,
              )),

              const SizedBox(height: 8),
              const Text(
                'अपनी भूमिका चुनें • Choose your role',
                style: TextStyle(fontSize: 13, color: AppColors.textLight),
              ),

              const SizedBox(height: 32),

              // Role cards
              _RoleCard(
                emoji: '🙏',
                titleHi: 'मरीज / परिवार',
                titleEn: 'Patient / Family',
                descHi: 'अपने लक्षण बताएं, दवाई याद दिलाएं, डॉक्टर से बात करें',
                descEn: 'Check symptoms, medicine reminders, see doctor',
                gradient: AppGradients.patient,
                color: AppColors.patientAccent,
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const LoginScreen(role: UserRole.patient),
                )),
              ),

              const SizedBox(height: 16),

              _RoleCard(
                emoji: '👩‍⚕️',
                titleHi: 'ASHA / ANM कार्यकर्ता',
                titleEn: 'ASHA / ANM Worker',
                descHi: 'मरीजों का रिकॉर्ड, बीमारी पहचान, गाँव की रिपोर्ट',
                descEn: 'Patient records, diagnosis support, village reports',
                gradient: AppGradients.asha,
                color: AppColors.ashaAccent,
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const LoginScreen(role: UserRole.asha),
                )),
              ),

              const SizedBox(height: 16),

              _RoleCard(
                emoji: '🏥',
                titleHi: 'PHC डॉक्टर / प्रशासक',
                titleEn: 'PHC Doctor / Admin',
                descHi: 'सभी मरीज, आँकड़े, महामारी अलर्ट, पूरा डेटा',
                descEn: 'All patients, analytics, outbreak alerts, full access',
                gradient: AppGradients.admin,
                color: AppColors.adminAccent,
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const LoginScreen(role: UserRole.admin),
                )),
              ),

              const SizedBox(height: 32),

              // Trust badges
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.successLt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.success.withOpacity(0.2)),
                ),
                child: Column(
                  children: const [
                    Row(children: [
                      Text('🔒', style: TextStyle(fontSize: 18)),
                      SizedBox(width: 8),
                      Expanded(child: Text(
                        'Blockchain secured • ABDM compatible • Offline ready',
                        style: TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w600),
                      )),
                    ]),
                    SizedBox(height: 6),
                    Row(children: [
                      Text('🇮🇳', style: TextStyle(fontSize: 18)),
                      SizedBox(width: 8),
                      Expanded(child: Text(
                        '22+ Indian languages • Works without internet',
                        style: TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w600),
                      )),
                    ]),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              Center(child: Text(
                'Powered by Google Gemini AI  •  SDG 3: Good Health',
                style: TextStyle(fontSize: 11, color: AppColors.textLight),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// ROLE CARD WIDGET
// ═══════════════════════════════════════════════════════════════════

class _RoleCard extends StatefulWidget {
  final String emoji, titleHi, titleEn, descHi, descEn;
  final LinearGradient gradient;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.emoji, required this.titleHi, required this.titleEn,
    required this.descHi, required this.descEn,
    required this.gradient, required this.color, required this.onTap,
  });

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween<double>(begin: 1.0, end: 0.97).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) { HapticFeedback.lightImpact(); _ctrl.forward(); },
      onTapUp: (_) { _ctrl.reverse(); widget.onTap(); },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: widget.color.withOpacity(0.2), width: 1.5),
            boxShadow: [BoxShadow(
              color: widget.color.withOpacity(0.08),
              blurRadius: 16, offset: const Offset(0, 4),
            )],
          ),
          child: Row(
            children: [
              // Color strip
              Container(
                width: 6,
                height: 100,
                decoration: BoxDecoration(
                  gradient: widget.gradient,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20), bottomLeft: Radius.circular(20),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Emoji
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  gradient: widget.gradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(
                    color: widget.color.withOpacity(0.25),
                    blurRadius: 8, offset: const Offset(0, 3),
                  )],
                ),
                child: Center(child: Text(widget.emoji, style: const TextStyle(fontSize: 28))),
              ),

              const SizedBox(width: 14),

              // Text
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.titleHi, style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800, color: widget.color,
                      )),
                      Text(widget.titleEn, style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMid,
                      )),
                      const SizedBox(height: 6),
                      Text(widget.descHi, style: const TextStyle(
                        fontSize: 12, color: AppColors.textLight, height: 1.4,
                      )),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Icon(Icons.arrow_forward_ios_rounded, color: widget.color, size: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// LOGIN SCREEN — Role-specific login form
// ═══════════════════════════════════════════════════════════════════

class LoginScreen extends StatefulWidget {
  final UserRole role;
  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _idCtrl = TextEditingController();    // employee ID for ASHA/admin
  bool _otpSent = false;
  bool _isLoading = false;
  String? _error;

  Color get _accent {
    switch (widget.role) {
      case UserRole.patient: return AppColors.patientAccent;
      case UserRole.asha: return AppColors.ashaAccent;
      case UserRole.admin: return AppColors.adminAccent;
    }
  }

  LinearGradient get _gradient {
    switch (widget.role) {
      case UserRole.patient: return AppGradients.patient;
      case UserRole.asha: return AppGradients.asha;
      case UserRole.admin: return AppGradients.admin;
    }
  }

  String get _roleEmoji {
    switch (widget.role) {
      case UserRole.patient: return '🙏';
      case UserRole.asha: return '👩‍⚕️';
      case UserRole.admin: return '🏥';
    }
  }

  String get _roleTitleHi {
    switch (widget.role) {
      case UserRole.patient: return 'मरीज लॉगिन';
      case UserRole.asha: return 'ASHA कार्यकर्ता लॉगिन';
      case UserRole.admin: return 'PHC प्रशासक लॉगिन';
    }
  }

  String get _roleTitleEn {
    switch (widget.role) {
      case UserRole.patient: return 'Patient Login';
      case UserRole.asha: return 'ASHA Worker Login';
      case UserRole.admin: return 'PHC Admin Login';
    }
  }

  void _sendOtp() async {
    if (_phoneCtrl.text.length != 10) {
      setState(() => _error = 'कृपया 10 अंकों का फोन नंबर दर्ज करें\nPlease enter 10-digit phone number');
      return;
    }
    if (widget.role != UserRole.patient && _idCtrl.text.isEmpty) {
      setState(() => _error = 'कृपया कर्मचारी ID दर्ज करें\nPlease enter Employee ID');
      return;
    }
    setState(() { _isLoading = true; _error = null; });
    await Future.delayed(const Duration(seconds: 1)); // Simulate OTP send
    setState(() { _isLoading = false; _otpSent = true; });
  }

  void _verify() async {
    if (_otpCtrl.text.length != 6) {
      setState(() => _error = 'कृपया 6 अंकों का OTP दर्ज करें\nEnter 6-digit OTP');
      return;
    }
    setState(() { _isLoading = true; _error = null; });
    await Future.delayed(const Duration(seconds: 1));

    // Demo: accept any 6-digit OTP
    final user = switch (widget.role) {
      UserRole.patient => AppUser.samplePatient,
      UserRole.asha    => AppUser.sampleAsha,
      UserRole.admin   => AppUser.sampleAdmin,
    };

    if (mounted) {
      context.read<AppState>().login(user);
      Navigator.pushNamedAndRemoveUntil(context, '/main', (_) => false);
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose(); _otpCtrl.dispose(); _idCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          // Header gradient banner
          Container(
            width: double.infinity,
            decoration: BoxDecoration(gradient: _gradient),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Text(_roleTitleEn, style: const TextStyle(
                        color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600,
                      )),
                    ]),
                    const SizedBox(height: 20),
                    Row(children: [
                      Text(_roleEmoji, style: const TextStyle(fontSize: 40)),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_roleTitleHi, style: const TextStyle(
                            color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900,
                          )),
                          Text(_roleTitleEn, style: const TextStyle(
                            color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500,
                          )),
                        ],
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),

          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),

                  // Employee ID field (only for ASHA/Admin)
                  if (widget.role != UserRole.patient) ...[
                    _FieldLabel(
                      hi: widget.role == UserRole.asha ? 'ASHA ID नंबर' : 'कर्मचारी ID',
                      en: widget.role == UserRole.asha ? 'ASHA Employee ID' : 'Staff / Doctor ID',
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _idCtrl,
                      enabled: !_otpSent,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: widget.role == UserRole.asha ? 'जैसे: ASHA-PUN-0042' : 'जैसे: PHC-DHL-007',
                        prefixIcon: Icon(Icons.badge_rounded, color: _accent),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  _FieldLabel(hi: 'मोबाइल नंबर', en: 'Mobile Number'),
                  const SizedBox(height: 8),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                      decoration: BoxDecoration(
                        color: AppColors.bgMuted,
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text('+91', style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textDark,
                      )),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _phoneCtrl,
                        enabled: !_otpSent,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        decoration: InputDecoration(
                          hintText: '10 अंक • 10-digit number',
                          counterText: '',
                          prefixIcon: Icon(Icons.phone_rounded, color: _accent),
                        ),
                      ),
                    ),
                  ]),

                  if (_otpSent) ...[
                    const SizedBox(height: 20),
                    _FieldLabel(hi: 'OTP दर्ज करें', en: 'Enter OTP sent to your phone'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _otpCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 8,
                      ),
                      decoration: InputDecoration(
                        hintText: '• • • • • •',
                        counterText: '',
                        prefixIcon: Icon(Icons.lock_rounded, color: _accent),
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => setState(() => _otpSent = false),
                      child: Text('OTP नहीं मिला? दोबारा भेजें • Resend OTP',
                        style: TextStyle(color: _accent, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],

                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.dangerLt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.danger.withOpacity(0.3)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_error!, style: const TextStyle(
                          color: AppColors.danger, fontSize: 13, height: 1.5,
                        ))),
                      ]),
                    ),
                  ],

                  const SizedBox(height: 28),

                  // Action button
                  SizedBox(
                    width: double.infinity, height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : (_otpSent ? _verify : _sendOtp),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white,
                            ))
                          : Text(
                              _otpSent ? 'लॉगिन करें • Login' : 'OTP भेजें • Send OTP',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // What this role sees
                  _AccessInfoCard(role: widget.role, accent: _accent),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String hi, en;
  const _FieldLabel({required this.hi, required this.en});

  @override
  Widget build(BuildContext context) {
    return RichText(text: TextSpan(
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textDark),
      children: [
        TextSpan(text: '$hi  '),
        TextSpan(text: en, style: const TextStyle(
          fontWeight: FontWeight.w400, fontSize: 13, color: AppColors.textLight,
        )),
      ],
    ));
  }
}

// Shows what data each role can access
class _AccessInfoCard extends StatelessWidget {
  final UserRole role;
  final Color accent;
  const _AccessInfoCard({required this.role, required this.accent});

  @override
  Widget build(BuildContext context) {
    final items = switch (role) {
      UserRole.patient => [
        ('✅', 'अपना निदान देखें • View your diagnosis'),
        ('✅', 'दवाई की याद दिलाएं • Medicine reminders'),
        ('✅', 'डॉक्टर से बात करें • Talk to doctor'),
        ('✅', 'SOS आपातकाल • Emergency SOS'),
        ('🔒', 'दूसरों के रिकॉर्ड नहीं • No access to others'),
      ],
      UserRole.asha => [
        ('✅', 'मरीजों का रिकॉर्ड • Patient records'),
        ('✅', 'AI बीमारी पहचान • AI diagnosis support'),
        ('✅', 'गाँव की रिपोर्ट • Village health report'),
        ('✅', 'टीकाकरण ट्रैकिंग • Vaccination tracking'),
        ('🔒', 'वित्तीय/प्रशासनिक डेटा नहीं • No financial data'),
      ],
      UserRole.admin => [
        ('✅', 'सभी मरीज • All patient records'),
        ('✅', 'महामारी अलर्ट • Outbreak alerts'),
        ('✅', 'ASHA कार्यकर्ता रिपोर्ट • ASHA reports'),
        ('✅', 'ब्लॉकचेन ऑडिट • Blockchain audit'),
        ('✅', 'पूरी एनालिटिक्स • Full analytics'),
      ],
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('इस लॉगिन से आप देख सकते हैं:', style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w700, color: accent,
          )),
          const SizedBox(height: 10),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Text(item.$1, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 8),
              Expanded(child: Text(item.$2, style: const TextStyle(
                fontSize: 12, color: AppColors.textMid, height: 1.4,
              ))),
            ]),
          )),
        ],
      ),
    );
  }
}
