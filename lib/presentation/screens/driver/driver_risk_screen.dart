import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/driver_provider.dart';
import '../../../data/models/driver_model.dart';
import '../../../data/models/safety_score_model.dart';
import '../../../core/theme/app_theme.dart';
import '../sos/sos_screen.dart';

class DriverRiskScreen extends ConsumerWidget {
  static const routeName = '/driver-risk';
  const DriverRiskScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driverState = ref.watch(driverSearchProvider);
    final safetyScore = ref.watch(safetyScoreProvider);

    return driverState.when(
      data: (driver) {
        if (driver == null || safetyScore == null) {
          return const Scaffold(
            body: Center(child: Text('No driver data found')),
          );
        }
        return _DriverRiskContent(driver: driver, score: safetyScore);
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text(e.toString())),
      ),
    );
  }
}

class _DriverRiskContent extends StatelessWidget {
  final DriverModel driver;
  final SafetyScoreModel score;

  const _DriverRiskContent({required this.driver, required this.score});

  @override
  Widget build(BuildContext context) {
    final classColor = AppTheme.getScoreColor(score.classification);
    final classIcon  = AppTheme.getScoreIcon(score.classification);

    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      body: CustomScrollView(
        slivers: [
          // ── Score Hero Header ─────────────────────────────────
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: classColor,
            foregroundColor: Colors.white,
            title: const Text('Safety Analysis'),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      classColor.withAlpha(200),
                      classColor,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 50),
                      // Score ring
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 120,
                            height: 120,
                            child: CircularProgressIndicator(
                              value: score.finalScore / 100,
                              strokeWidth: 10,
                              backgroundColor: Colors.white30,
                              valueColor: const AlwaysStoppedAnimation(
                                  Colors.white),
                            ),
                          ),
                          Column(
                            children: [
                              Text(
                                score.finalScore.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Text(
                                'Safety Score',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 11),
                              ),
                            ],
                          ),
                        ],
                      ).animate().scale(
                          duration: 600.ms, curve: Curves.elasticOut),
                      const SizedBox(height: 16),
                      // Classification badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(classIcon,
                                color: Colors.white, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              score.classification.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 300.ms),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Driver info
                _DriverInfoCard(driver: driver)
                    .animate()
                    .slideY(begin: 0.3, duration: 400.ms),
                const SizedBox(height: 16),

                // Score breakdown
                _ScoreBreakdownCard(score: score)
                    .animate()
                    .slideY(begin: 0.3, delay: 100.ms, duration: 400.ms),
                const SizedBox(height: 16),

                // Risk metrics
                _RiskMetricsCard(score: score)
                    .animate()
                    .slideY(begin: 0.3, delay: 150.ms, duration: 400.ms),
                const SizedBox(height: 16),

                // Radar chart
                _RatingChart(score: score)
                    .animate()
                    .slideY(begin: 0.3, delay: 200.ms, duration: 400.ms),
                const SizedBox(height: 16),

                // ── Recommendation message ──────────────────────
                _RecommendationCard(score: score.finalScore)
                    .animate()
                    .fadeIn(delay: 250.ms),
                const SizedBox(height: 24),

                // ── Action Buttons ──────────────────────────────
                _ActionButtons(driver: driver, score: score)
                    .animate()
                    .fadeIn(delay: 300.ms),
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Driver Info Card ──────────────────────────────────────────
class _DriverInfoCard extends StatelessWidget {
  final DriverModel driver;
  const _DriverInfoCard({required this.driver});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.person,
                      color: AppTheme.primaryColor, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        driver.driverName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${driver.cabModel} • ${driver.cabColor}',
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                _InfoChip(
                    icon: Icons.directions_car,
                    text: driver.cabNumber),
                _InfoChip(
                    icon: Icons.work,
                    text: '${driver.yearsOfExperience} yrs exp.'),
                _InfoChip(
                    icon: Icons.route,
                    text: '${driver.totalTrips} trips'),
                _InfoChip(
                    icon: driver.gender.toLowerCase() == 'female'
                        ? Icons.female
                        : Icons.male,
                    text: driver.gender),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primaryColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Score Breakdown Card ──────────────────────────────────────
class _ScoreBreakdownCard extends StatelessWidget {
  final SafetyScoreModel score;
  const _ScoreBreakdownCard({required this.score});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Score Breakdown',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E)),
            ),
            const SizedBox(height: 16),
            _ScoreBar(
              label: 'Driver Performance (DPS)',
              value: score.dps,
              color: const Color(0xFF1565C0),
              icon: Icons.drive_eta,
            ),
            const SizedBox(height: 12),
            _ScoreBar(
              label: 'Customer Satisfaction (CSI)',
              value: score.csi,
              color: const Color(0xFF2E7D32),
              icon: Icons.star,
            ),
            const SizedBox(height: 12),
            _ScoreBar(
              label: 'Operational Dependability (ODS)',
              value: score.ods,
              color: const Color(0xFF6A1B9A),
              icon: Icons.timer,
            ),
            const SizedBox(height: 12),
            _ScoreBar(
              label: 'Risk Factor',
              value: score.totalRisk.clamp(0, 100),
              color: AppTheme.sosRed,
              icon: Icons.warning_amber,
              isRisk: true,
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.workspace_premium,
                    color: Colors.amber, size: 20),
                const SizedBox(width: 6),
                Text(
                  'Experience Bonus: +${score.experienceBonus.toStringAsFixed(2)} pts',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.amber,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;
  final bool isRisk;

  const _ScoreBar({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.isRisk = false,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (value / 100).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey))),
            Text(
              value.toStringAsFixed(1),
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 8,
            backgroundColor: color.withAlpha(40),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

// ── Risk Metrics Card ─────────────────────────────────────────
class _RiskMetricsCard extends StatelessWidget {
  final SafetyScoreModel score;
  const _RiskMetricsCard({required this.score});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Incident Risk Metrics',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E)),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Accident Rate',
                    value: '${(score.accRate * 100).toStringAsFixed(1)}%',
                    icon: Icons.car_crash,
                    color: AppTheme.sosRed,
                  ),
                ),
                Expanded(
                  child: _MetricTile(
                    label: 'Speeding Rate',
                    value:
                        '${(score.speedRate * 100).toStringAsFixed(1)}%',
                    icon: Icons.speed,
                    color: AppTheme.warningOrange,
                  ),
                ),
                Expanded(
                  child: _MetricTile(
                    label: 'Panic Button',
                    value:
                        '${(score.panicRate * 100).toStringAsFixed(1)}%',
                    icon: Icons.sos,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Avg Skill',
                    value: score.avgSkill.toStringAsFixed(1),
                    icon: Icons.drive_eta,
                    color: const Color(0xFF1565C0),
                    suffix: '/5',
                  ),
                ),
                Expanded(
                  child: _MetricTile(
                    label: 'Avg Behavior',
                    value: score.avgBehavior.toStringAsFixed(1),
                    icon: Icons.sentiment_satisfied,
                    color: const Color(0xFF2E7D32),
                    suffix: '/5',
                  ),
                ),
                Expanded(
                  child: _MetricTile(
                    label: 'Cleanliness',
                    value: score.avgCleanliness.toStringAsFixed(1),
                    icon: Icons.cleaning_services,
                    color: const Color(0xFF6A1B9A),
                    suffix: '/5',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String suffix;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            '$value$suffix',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: color),
          ),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 9, color: Colors.grey)),
        ],
      ),
    );
  }
}

// ── Radar Chart ───────────────────────────────────────────────
class _RatingChart extends StatelessWidget {
  final SafetyScoreModel score;
  const _RatingChart({required this.score});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rating Distribution',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: RadarChart(
                RadarChartData(
                  radarShape: RadarShape.polygon,
                  tickCount: 5,
                  ticksTextStyle:
                      const TextStyle(fontSize: 9, color: Colors.grey),
                  gridBorderData:
                      const BorderSide(color: Colors.grey, width: 1),
                  radarBorderData: BorderSide(
                      color: AppTheme.primaryColor.withAlpha(75)),
                  titlePositionPercentageOffset: 0.2,
                  getTitle: (index, _) {
                    const titles = ['Skill', 'Behavior', 'Cleanliness'];
                    return RadarChartTitle(
                      text: titles[index],
                      positionPercentageOffset: 0.1,
                    );
                  },
                  dataSets: [
                    RadarDataSet(
                      fillColor: AppTheme.primaryColor.withAlpha(50),
                      borderColor: AppTheme.primaryColor,
                      borderWidth: 2,
                      dataEntries: [
                        RadarEntry(value: score.avgSkill),
                        RadarEntry(value: score.avgBehavior),
                        RadarEntry(value: score.avgCleanliness),
                      ],
                    ),
                  ],
                  radarBackgroundColor: Colors.transparent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Action Buttons — UPDATED ──────────────────────────────────
class _ActionButtons extends StatelessWidget {
  final DriverModel driver;
  final SafetyScoreModel score;

  const _ActionButtons({required this.driver, required this.score});

  @override
  Widget build(BuildContext context) {
    final isRisky = score.classification == 'Risky';

    return Column(
      children: [
        // Warning banner for risky drivers
        if (isRisky)
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: AppTheme.sosRed.withAlpha(75)),
            ),
            child: const Row(
              children: [
                Icon(Icons.warning, color: AppTheme.sosRed),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '⚠️ This driver has a RISKY safety score. We recommend choosing a different cab.',
                    style: TextStyle(
                        color: AppTheme.sosRed,
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),

        // ── BUTTON 1: Continue Ride → SOSScreen ──────────────
        ElevatedButton.icon(
          icon: const Icon(Icons.directions_car_rounded),
          label: const Text('Continue Ride'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.successGreen,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () =>
              Navigator.of(context).pushNamed(SOSScreen.routeName),
        ),

        const SizedBox(height: 12),

        // ── BUTTON 2: Check Another Driver → pop back ────────
        OutlinedButton.icon(
          icon: const Icon(Icons.search_rounded,
              color: AppTheme.primaryColor),
          label: const Text(
            'Check Another Driver',
            style: TextStyle(color: AppTheme.primaryColor),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppTheme.primaryColor),
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

// ── Recommendation Helper ─────────────────────────────────────────────
Map<String, dynamic> _getDriverRecommendation(double score) {
  if (score >= 80) {
    return {
      'message': 'I would recommend continuing the ride. The driver appears very safe.',
      'color':   AppTheme.successGreen,
      'icon':    Icons.check_circle_outline,
      'bg':      const Color(0xFFE8F5E9),
    };
  } else if (score >= 70) {
    return {
      'message': 'The driver seems safe overall, but stay attentive.',
      'color':   AppTheme.primaryColor,
      'icon':    Icons.info_outline,
      'bg':      const Color(0xFFE8EAF6),
    };
  } else if (score >= 50) {
    return {
      'message': 'Caution advised. Keep monitoring the ride closely.',
      'color':   AppTheme.warningOrange,
      'icon':    Icons.warning_amber_outlined,
      'bg':      const Color(0xFFFFF3E0),
    };
  } else {
    return {
      'message': 'High risk detected. Consider ending the ride for your safety.',
      'color':   AppTheme.sosRed,
      'icon':    Icons.dangerous_outlined,
      'bg':      const Color(0xFFFFEBEE),
    };
  }
}

// ── Recommendation Card Widget ────────────────────────────────────────
class _RecommendationCard extends StatelessWidget {
  final double score;
  const _RecommendationCard({required this.score});

  @override
  Widget build(BuildContext context) {
    final rec     = _getDriverRecommendation(score);
    final color   = rec['color']   as Color;
    final icon    = rec['icon']    as IconData;
    final bg      = rec['bg']      as Color;
    final message = rec['message'] as String;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}