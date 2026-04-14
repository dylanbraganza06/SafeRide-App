import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../driver/driver_check_screen.dart';
import '../account/account_screen.dart';

class HomeScreen extends ConsumerWidget {
  static const routeName = '/home';
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(currentUserProfileProvider);
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Blue Header ───────────────────────────────────
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.primaryDark, AppTheme.primaryColor],
                ),
              ),
              padding: EdgeInsets.fromLTRB(24, topPadding + 16, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Logo
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white, // white square
                          borderRadius: BorderRadius.circular(18), // smooth rounded
                        ),
                        child: const Icon(
                          Icons.shield_rounded,
                          color: AppTheme.primaryColor, // blue shield
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Welcome text
                      Expanded(
                        child: userProfile.when(
                          data: (user) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Welcome back,',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 13)),
                              Text(
                                user?.name ?? 'Passenger',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          loading: () => const Text('SafeRide',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700)),
                          error: (_, __) => const Text('SafeRide',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ),
                      // ── Profile Avatar ───────────────────────
                      userProfile.when(
                        data: (user) => GestureDetector(
                          onTap: () => Navigator.of(context)
                              .pushNamed(AccountScreen.routeName),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.white,
                            child: Text(
                              (user?.name.isNotEmpty == true)
                                  ? user!.name[0].toUpperCase()
                                  : 'P',
                              style: const TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        loading: () => const CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white24,
                          child: Icon(Icons.person,
                              color: Colors.white, size: 20),
                        ),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_user,
                            size: 14, color: Colors.white),
                        SizedBox(width: 6),
                        Text('AI-Powered Safety Analysis',
                            style: TextStyle(
                                color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Body ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CheckDriverCard()
                      .animate()
                      .slideY(begin: 0.3, duration: 500.ms,
                          curve: Curves.easeOut),

                  const SizedBox(height: 32),

                  const Text('How It Works',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E)))
                      .animate()
                      .fadeIn(delay: 200.ms),
                  const SizedBox(height: 14),

                  ..._steps.asMap().entries.map((e) =>
                      _StepCard(step: e.value, index: e.key + 1)
                          .animate()
                          .fadeIn(delay: Duration(
                              milliseconds: 250 + e.key * 80))),

                  const SizedBox(height: 32),

                  const Text('Score Legend',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E)))
                      .animate()
                      .fadeIn(delay: 400.ms),
                  const SizedBox(height: 14),
                  _ScoreLegendCard().animate().fadeIn(delay: 450.ms),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const List<Map<String, dynamic>> _steps = [
    {
      'icon': Icons.directions_car,
      'title': 'Enter Cab Number',
      'body': 'Type the cab registration number shown on the vehicle.',
      'color': AppTheme.primaryColor,
    },
    {
      'icon': Icons.analytics_outlined,
      'title': 'AI Analyses the Driver',
      'body':
          'Our system calculates a safety score using trip history, ratings, and incident reports.',
      'color': Color(0xFF2E7D32),
    },
    {
      'icon': Icons.shield_outlined,
      'title': 'View Safety Score',
      'body':
          'See the full breakdown and decide whether to proceed with the ride.',
      'color': Color(0xFF6A1B9A),
    },
    {
      'icon': Icons.sos_rounded,
      'title': 'SOS During Ride',
      'body':
          'Once in the ride, hold the SOS button for 3 seconds to alert your emergency contact.',
      'color': AppTheme.sosRed,
    },
  ];
}

class _CheckDriverCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          Navigator.of(context).pushNamed(DriverCheckScreen.routeName),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.primaryColor, AppTheme.primaryDark],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withAlpha(80),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.search_rounded,
                  color: Colors.white, size: 36),
            ),
            const SizedBox(height: 20),
            const Text('Check Driver Safety',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
              "Enter the cab number to instantly view the driver's AI-generated safety score before you ride.",
              style: TextStyle(
                  color: Colors.white70, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12)),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_forward_rounded,
                      color: AppTheme.primaryColor, size: 20),
                  SizedBox(width: 8),
                  Text('Check Now',
                      style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final Map<String, dynamic> step;
  final int index;
  const _StepCard({required this.step, required this.index});

  @override
  Widget build(BuildContext context) {
    final color = step['color'] as Color;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: color.withAlpha(30),
                borderRadius: BorderRadius.circular(10)),
            child: Center(
              child: Text('$index',
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontSize: 16)),
            ),
          ),
          const SizedBox(width: 14),
          Icon(step['icon'] as IconData, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step['title'] as String,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Color(0xFF1A1A2E))),
                const SizedBox(height: 2),
                Text(step['body'] as String,
                    style: const TextStyle(
                        color: Color.fromARGB(255, 65, 65, 65), fontSize: 13, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreLegendCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const items = [
      {'range': '80 – 100', 'label': 'Excellent', 'color': AppTheme.excellentColor},
      {'range': '65 – 79',  'label': 'Good',      'color': AppTheme.goodColor},
      {'range': '40 – 64',  'label': 'Moderate',  'color': AppTheme.moderateColor},
      {'range': 'Below 40', 'label': 'Risky',     'color': AppTheme.riskyColor},
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: items.map((item) {
          final color = item['color'] as Color;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                        color: color, shape: BoxShape.circle)),
                const SizedBox(width: 12),
                Text(item['range'] as String,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Color(0xFF1A1A2E))),
                const SizedBox(width: 8),
                Text('→',
                    style: TextStyle(color: Colors.grey.shade400)),
                const SizedBox(width: 8),
                Text(item['label'] as String,
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}