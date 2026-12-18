import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import 'login_screen.dart';
import 'lender_register_screen.dart';
import 'borrower_register_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  final List<Map<String, String>> partnerBanks = const [
    {"name": "Riyad Bank", "logo": "assets/images/Riyad-Bank-Logo.png"},
    {
      "name": "Saudi National Bank",
      "logo": "assets/images/Saudi_National_Bank_Logo.png",
    },
    {"name": "Bank Albilad", "logo": "assets/images/Albilad-Bank-Logo.png"},
    {"name": "Al Rajhi Bank", "logo": "assets/images/Alrajhi-Bank-Logo.png"},
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, _) {
        final viewportWidth = MediaQuery.sizeOf(context).width;
        // Keep the original desktop/tablet composition intact. Only phones
        // use the stacked header and hero layouts.
        final mobile = viewportWidth < 600;
        final pagePadding = mobile ? 16.0 : 80.0;
        return Directionality(
          textDirection: AppSettings.instance.isArabic
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: Scaffold(
            body: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppPalette.bg1, AppPalette.bg2, AppPalette.bg3],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // ================= HEADER =================
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: pagePadding,
                        vertical: 20,
                      ),
                      child: mobile
                          ? _compactHomeHeader(context)
                          : Row(
                              children: [
                                Image.asset(
                                  'assets/images/rushd_log.png',
                                  width: 180,
                                ),

                                const Spacer(),

                                // Language
                                _languageButton(),

                                const SizedBox(width: 10),

                                // Mode
                                _modeButton(),

                                const SizedBox(width: 16),

                                // Sign in
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.lightBlue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 22,
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const LoginScreen(),
                                      ),
                                    );
                                  },
                                  child: AppText(
                                    'Sign in',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),

                    SizedBox(height: mobile ? 24 : 40),

                    // ================= HERO =================
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: pagePadding),
                      child: mobile
                          ? _mobileHero(context)
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.withValues(
                                            alpha: 0.08,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.lightBlue.withValues(
                                              alpha: 0.4,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.auto_awesome,
                                              color: AppSettings.instance.isDark
                                                  ? Colors.white70
                                                  : const Color(0xff555566),
                                              size: 15,
                                            ),
                                            const SizedBox(width: 8),
                                            AppText(
                                              'AI-supported loan recommendations',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      RichAppText(
                                        text: const TextSpan(
                                          children: [
                                            TextSpan(
                                              text: 'Personalized\n',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 48,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            TextSpan(
                                              text: 'Loan Solutions\n',
                                              style: TextStyle(
                                                color: Colors.lightBlue,
                                                fontSize: 48,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            TextSpan(
                                              text: 'for You',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 48,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      AppText(
                                        'Enter your loan type and financial details,\n'
                                        'compare suitable offers, submit your request\n'
                                        'through Rushd, and let lender representatives\n'
                                        'review it inside the platform.',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          height: 1.5,
                                        ),
                                      ),

                                      const SizedBox(height: 30),

                                      Wrap(
                                        spacing: 15,
                                        runSpacing: 12,
                                        children: [
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.lightBlue,
                                              foregroundColor: Colors.white,
                                            ),
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const BorrowerRegisterScreen(),
                                                ),
                                              );
                                            },
                                            child: AppText(
                                              'Start Your Assessment →',
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          OutlinedButton(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const LenderRegisterScreen(),
                                                ),
                                              );
                                            },
                                            child: AppText('I am a Lender'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 50),

                                Expanded(
                                  child: Container(
                                    height: 350,
                                    width: 450,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(25),
                                      child: Image.asset(
                                        'assets/images/Home_logo.jpeg',
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),

                    const SizedBox(height: 80),

                    // ================= PROCESS =================
                    AppText(
                      'SIMPLE PROCESS',
                      style: const TextStyle(
                        color: Colors.lightBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                      ),
                    ),

                    const SizedBox(height: 10),

                    AppText(
                      'How Rushd Works',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: viewportWidth < 600 ? 16 : 250,
                      ),
                      child: AppText(
                        'A guided flow from loan type selection to lender decision, designed for a clearer borrowing experience.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        processCard(
                          '01',
                          'Choose Loan Type',
                          'Select Personal, Business, or Investment financing based on your need.',
                          Icons.credit_card_outlined,
                        ),
                        processCard(
                          '02',
                          'Enter Financial Details',
                          'Add income, obligations, expenses and requested amount for assessment.',
                          Icons.person_outline,
                        ),
                        processCard(
                          '03',
                          'Compare & Submit',
                          'Review suitable offers and submit your request directly through Rushd.',
                          Icons.compare_arrows,
                        ),
                      ],
                    ),

                    const SizedBox(height: 70),

                    // ================= WHY RUSHD =================
                    whyRushdSection(),

                    const SizedBox(height: 70),

                    // ================= PARTNERS =================
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: mobile ? 16 : 80,
                      ),
                      child: partnersSection(mobile: mobile),
                    ),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _compactHomeHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Image.asset(
            'assets/images/rushd_log.png',
            width: (MediaQuery.sizeOf(context).width * .42).clamp(
              110.0,
              180.0,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Row(
              children: [
                Expanded(child: _languageButton(compact: true)),
                const SizedBox(width: 8),
                Expanded(child: _modeButton(compact: true)),
                const SizedBox(width: 8),
                Expanded(child: _homeSignInButton(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _homeSignInButton(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.lightBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        ),
        child: const FittedBox(
          fit: BoxFit.scaleDown,
          child: AppText(
            'Sign in',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  /// Mobile hero layout deliberately avoids Expanded/Flexible. The whole
  /// landing page is in a vertical SingleChildScrollView, so its height is
  /// unbounded and flex children would trigger a RenderFlex exception.
  Widget _mobileHero(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.lightBlue.withValues(alpha: 0.4),
                ),
              ),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    color: AppSettings.instance.isDark
                        ? Colors.white70
                        : const Color(0xff555566),
                    size: 15,
                  ),
                  AppText(
                    'AI-supported loan recommendations',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            RichAppText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'Personalized\n',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  TextSpan(
                    text: 'Loan Solutions\n',
                    style: TextStyle(
                      color: Colors.lightBlue,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  TextSpan(
                    text: 'for You',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppText(
              'Enter your loan type and financial details,\n'
              'compare suitable offers, submit your request\n'
              'through Rushd, and let lender representatives\n'
              'review it inside the platform.',
              style: const TextStyle(color: Colors.white70, height: 1.5),
            ),
            const SizedBox(height: 30),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlue,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BorrowerRegisterScreen(),
                    ),
                  ),
                  child: AppText(
                    'Start Your Assessment â†’',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LenderRegisterScreen(),
                    ),
                  ),
                  child: AppText('I am a Lender'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 28),
        Container(
          height: 240,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(25),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Image.asset(
              'assets/images/Home_logo.jpeg',
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // LANGUAGE BUTTON
  // ============================================================

  Widget _languageButton({bool compact = false}) {
    return PopupMenuButton<bool>(
      tooltip: AppSettings.instance.tr('Language'),
      onSelected: (isArabic) {
        AppSettings.instance.setArabic(isArabic);
      },
      itemBuilder: (context) => [
        PopupMenuItem<bool>(
          value: false,
          child: Row(
            children: [
              Icon(
                !AppSettings.instance.isArabic ? Icons.check : Icons.language,
                size: 18,
              ),
              const SizedBox(width: 8),
              AppText('English'),
            ],
          ),
        ),
        PopupMenuItem<bool>(
          value: true,
          child: Row(
            children: [
              Icon(
                AppSettings.instance.isArabic ? Icons.check : Icons.language,
                size: 18,
              ),
              const SizedBox(width: 8),
              AppText('العربية'),
            ],
          ),
        ),
      ],
      child: _headerSettingButton(
        Icons.language,
        AppSettings.instance.isArabic ? 'اللغة' : 'Language',
        compact: compact,
      ),
    );
  }

  // ============================================================
  // MODE BUTTON
  // ============================================================

  Widget _modeButton({bool compact = false}) {
    return PopupMenuButton<bool>(
      tooltip: AppSettings.instance.tr('Mode'),
      onSelected: (isDark) {
        AppSettings.instance.setDark(isDark);
      },
      itemBuilder: (context) => [
        PopupMenuItem<bool>(
          value: false,
          child: Row(
            children: [
              Icon(
                !AppSettings.instance.isDark
                    ? Icons.check
                    : Icons.light_mode_outlined,
                size: 18,
              ),
              const SizedBox(width: 8),
              AppText('Light'),
            ],
          ),
        ),
        PopupMenuItem<bool>(
          value: true,
          child: Row(
            children: [
              Icon(
                AppSettings.instance.isDark
                    ? Icons.check
                    : Icons.dark_mode_outlined,
                size: 18,
              ),
              const SizedBox(width: 8),
              AppText('Dark'),
            ],
          ),
        ),
      ],
      child: _headerSettingButton(
        AppSettings.instance.isDark
            ? Icons.dark_mode_outlined
            : Icons.light_mode_outlined,
        AppSettings.instance.isArabic ? 'الوضع' : 'Mode',
        compact: compact,
      ),
    );
  }

  Widget _headerSettingButton(
    IconData icon,
    String label, {
    bool compact = false,
  }) {
    final foreground = AppSettings.instance.isDark
        ? Colors.white
        : const Color(0xff202033);

    if (compact) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: AppPalette.panel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppPalette.border),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: AppPalette.panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppPalette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: foreground),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down, size: 17, color: foreground),
        ],
      ),
    );
  }

  // ============================================================
  // PROCESS CARD
  // ============================================================

  Widget processCard(
    String number,
    String title,
    String description,
    IconData icon,
  ) {
    return Container(
      width: 300,
      height: 180,
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppPalette.panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppPalette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                number,
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.lightBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.lightBlue, size: 20),
              ),
            ],
          ),

          const SizedBox(height: 20),

          AppText(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 10),

          AppText(
            description,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // WHY RUSHD
  // ============================================================

  Widget whyRushdSection() {
    return LayoutBuilder(
      builder: (context, constraints) => Padding(
        padding: EdgeInsets.symmetric(
          horizontal: constraints.maxWidth < 600 ? 16 : 80,
        ),
        child: Flex(
          direction: constraints.maxWidth < 600
              ? Axis.vertical
              : Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: constraints.maxWidth < 600 ? double.infinity : 350,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: AppPalette.panel,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppPalette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText(
                    'WHY RUSHD?',
                    style: const TextStyle(
                      color: Colors.lightBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                    ),
                  ),

                  const SizedBox(height: 15),

                  AppText(
                    'A smarter way to find\nsuitable loan offers.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 15),

                  AppText(
                    'Rushd helps borrowers compare offers based on their financial profile and gives lenders a structured way to review submitted requests.',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            if (constraints.maxWidth < 600) ...[
              const SizedBox(height: 20),
              _featureGrid(compact: true),
            ] else ...[
              const SizedBox(width: 20),
              Expanded(child: _featureGrid()),
            ],
          ],
        ),
      ),
    );
  }

  Widget _featureGrid({bool compact = false}) {
    final cards = [
      featureCard('AI-supported eligibility score'),
      featureCard('Compare offers from banks shown (sample data)'),
      featureCard('Submit requests inside the platform'),
      featureCard('Track lender decisions clearly'),
    ];
    if (compact) {
      return Column(
        children: [
          for (final card in cards) ...[card, const SizedBox(height: 12)],
        ],
      );
    }
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 15),
            Expanded(child: cards[1]),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(child: cards[2]),
            const SizedBox(width: 15),
            Expanded(child: cards[3]),
          ],
        ),
      ],
    );
  }

  Widget featureCard(String text) {
    return Container(
      height: 95,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppPalette.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppPalette.border),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.lightBlue),
            ),
            child: const Icon(Icons.check, color: Colors.lightBlue, size: 14),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppText(
              text,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PARTNER BANKS
  // ============================================================

  Widget partnersSection({bool mobile = false}) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'BANKS SHOWN (SAMPLE DATA)',
          style: const TextStyle(
            color: Colors.lightBlue,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.5,
          ),
        ),
        const SizedBox(height: 6),
        AppText(
          'Compare offers from banks shown (sample data)',
          style: TextStyle(
            color: Colors.white,
            fontSize: mobile ? 20 : 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
    const description = AppText(
      'Rushd displays sample offers from the banks shown (sample data) to demonstrate the comparison and request flow.',
      style: TextStyle(
        color: Colors.white54,
        fontSize: 12,
        height: 1.4,
      ),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(mobile ? 20 : 35),
      decoration: BoxDecoration(
        color: AppPalette.panel,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppPalette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (mobile) ...[
            heading,
            const SizedBox(height: 12),
            description,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                heading,
                const SizedBox(width: 30),
                Flexible(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: description,
                  ),
                ),
              ],
            ),
          SizedBox(height: mobile ? 20 : 35),
          if (mobile)
            LayoutBuilder(
              builder: (context, constraints) {
                final available = constraints.maxWidth;
                final cardWidth = available >= 280
                    ? (available - 12) / 2
                    : available;
                return _bankCards(cardWidth: cardWidth, mobile: true);
              },
            )
          else
            _bankCards(),
          const SizedBox(height: 18),
          AppText(
            'Bank names are used for academic demonstration only; Rushd has no partnership with these banks.',
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _bankCards({double cardWidth = 220, bool mobile = false}) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 12,
      runSpacing: 12,
      children: partnerBanks.map((bank) {
        return Container(
          width: cardWidth,
          height: mobile ? null : 90,
          constraints: mobile
              ? const BoxConstraints(minHeight: 100)
              : null,
          padding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 12,
          ),
          decoration: BoxDecoration(
            color: AppSettings.instance.isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppPalette.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: mobile ? MainAxisSize.min : MainAxisSize.max,
            children: [
              SizedBox(
                height: 38,
                child: Image.asset(
                  bank['logo']!,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.account_balance,
                      color: Colors.blueGrey,
                      size: 28,
                    );
                  },
                ),
              ),

              const SizedBox(height: 6),

              AppText(
                bank['name']!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
