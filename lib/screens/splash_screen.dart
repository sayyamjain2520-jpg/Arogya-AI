import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ═══════════════════════════════════════════════════════════════════
// SPLASH SCREEN — warm India colors, loads in 2 seconds
// ═══════════════════════════════════════════════════════════════════

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoCtrl;
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;

  @override
  void initState() {
    super.initState();
    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
        CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
    _logoFade = CurvedAnimation(parent: _logoCtrl, curve: Curves.easeIn);
    _logoCtrl.forward();

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.pushReplacementNamed(context, '/onboarding');
    });
  }

  @override
  void dispose() { _logoCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1B6B3A), Color(0xFF0D4A28)],
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _logoFade,
              child: ScaleTransition(
                scale: _logoScale,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                      ),
                      child: const Center(child: Text('🌿', style: TextStyle(fontSize: 52))),
                    ),
                    const SizedBox(height: 20),
                    RichText(text: const TextSpan(
                      style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900),
                      children: [
                        TextSpan(text: 'Arogya', style: TextStyle(color: Colors.white)),
                        TextSpan(text: 'AI', style: TextStyle(color: Color(0xFFFFA726))),
                      ],
                    )),
                    const SizedBox(height: 8),
                    const Text('आरोग्य AI', style: TextStyle(
                      color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w600,
                    )),
                    const SizedBox(height: 12),
                    const Text('Rural Healthcare Intelligence', style: TextStyle(
                      color: Colors.white54, fontSize: 14,
                    )),

                    const SizedBox(height: 48),

                    // Loading dots
                    _LoadingDots(),

                    const SizedBox(height: 32),

                    // SDG badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: const Text('🇮🇳  SDG 3: Good Health & Well-Being', style: TextStyle(
                        color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600,
                      )),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingDots extends StatefulWidget {
  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots> with TickerProviderStateMixin {
  final List<AnimationController> _controllers = [];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 3; i++) {
      final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
          ..repeat(reverse: true);
      Future.delayed(Duration(milliseconds: i * 200), () {
        if (mounted) c.repeat(reverse: true);
      });
      _controllers.add(c);
    }
  }

  @override
  void dispose() { for (final c in _controllers) c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) => AnimatedBuilder(
        animation: _controllers[i],
        builder: (_, __) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8, height: 8,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3 + _controllers[i].value * 0.7),
            shape: BoxShape.circle,
          ),
        ),
      )),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// ONBOARDING — 4 slides with India-focused messaging
// ═══════════════════════════════════════════════════════════════════

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  final _pageCtrl = PageController();
  int _page = 0;
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideIn;

  final _pages = const [
    _Page('🗣️', 'अपनी भाषा में बोलें', 'Speak in Your Language',
      'हिंदी, मराठी, तमिल या 22+ भाषाओं में लक्षण बताएं। AI सेकंड में निदान करता है — इंटरनेट की ज़रूरत नहीं।',
      'Speak symptoms in any Indian language. Gemini AI diagnoses in seconds — no internet needed.',
      Color(0xFF1565C0)),
    _Page('📸', 'फोटो से बीमारी पहचानें', 'Photo Diagnosis',
      'त्वचा, आँख या X-Ray की फोटो लें। Cloud Vision AI 50+ बीमारियाँ पहचानता है।',
      'Photograph skin, eyes or X-rays. Cloud Vision detects 50+ conditions instantly.',
      Color(0xFF6A1B9A)),
    _Page('🔋', 'बिना इंटरनेट के काम करे', 'Works Fully Offline',
      'Gemini Nano आपके फोन पर चलता है — बिना नेटवर्क के। दूर-दराज के गाँव में भी काम करे।',
      'Gemini Nano runs fully on-device. Works in zero-connectivity zones.',
      Color(0xFF1B6B3A)),
    _Page('🔒', 'सुरक्षित Blockchain रिकॉर्ड', 'Blockchain-Secured Records',
      'हर मरीज का रिकॉर्ड blockchain पर सुरक्षित। सिर्फ सही व्यक्ति देख सकते हैं।',
      'Every health record is blockchain-secured. Only authorized people can view.',
      Color(0xFFBF360C)),
  ];

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _slideIn = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));
    _slideCtrl.forward();
  }

  @override
  void dispose() { _slideCtrl.dispose(); _pageCtrl.dispose(); super.dispose(); }

  void _next() {
    if (_page < _pages.length - 1) {
      _pageCtrl.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Skip
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                child: const Text('छोड़ें  •  Skip', style: TextStyle(color: AppColors.textLight, fontSize: 13)),
              ),
            ),

            // Pages
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                onPageChanged: (i) {
                  setState(() => _page = i);
                  _slideCtrl.reset(); _slideCtrl.forward();
                },
                itemCount: _pages.length,
                itemBuilder: (_, i) => SlideTransition(
                  position: i == _page ? _slideIn : const AlwaysStoppedAnimation(Offset.zero),
                  child: _PageContent(page: _pages[i]),
                ),
              ),
            ),

            // Dots + button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page ? 28 : 8, height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? _pages[_page].color : AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    )),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: _next,
                    child: Container(
                      width: double.infinity, height: 56,
                      decoration: BoxDecoration(
                        color: _pages[_page].color,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(
                          color: _pages[_page].color.withOpacity(0.3),
                          blurRadius: 16, offset: const Offset(0, 4),
                        )],
                      ),
                      child: Center(
                        child: Text(
                          _page == _pages.length - 1 ? 'शुरू करें  •  Get Started →' : 'अगला  •  Next →',
                          style: const TextStyle(
                            color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  final _Page page;
  const _PageContent({required this.page});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: page.color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: page.color.withOpacity(0.3), width: 2),
            ),
            child: Center(child: Text(page.emoji, style: const TextStyle(fontSize: 56))),
          ),
          const SizedBox(height: 28),
          Text(page.titleHi, textAlign: TextAlign.center, style: TextStyle(
            fontSize: 24, fontWeight: FontWeight.w900, color: page.color, height: 1.2,
          )),
          const SizedBox(height: 4),
          Text(page.titleEn, textAlign: TextAlign.center, style: const TextStyle(
            fontSize: 14, color: AppColors.textLight, fontWeight: FontWeight.w600,
          )),
          const SizedBox(height: 20),
          Text(page.descHi, textAlign: TextAlign.center, style: const TextStyle(
            fontSize: 14, color: AppColors.textDark, height: 1.6,
          )),
          const SizedBox(height: 8),
          Text(page.descEn, textAlign: TextAlign.center, style: const TextStyle(
            fontSize: 12, color: AppColors.textLight, height: 1.5,
          )),
        ],
      ),
    );
  }
}

class _Page {
  final String emoji, titleHi, titleEn, descHi, descEn;
  final Color color;
  const _Page(this.emoji, this.titleHi, this.titleEn, this.descHi, this.descEn, this.color);
}
