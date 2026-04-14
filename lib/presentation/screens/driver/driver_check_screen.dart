import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/driver_provider.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import 'driver_risk_screen.dart';

class DriverCheckScreen extends ConsumerStatefulWidget {
  static const routeName = '/driver-check';
  const DriverCheckScreen({super.key});

  @override
  ConsumerState<DriverCheckScreen> createState() => _DriverCheckScreenState();
}

class _DriverCheckScreenState extends ConsumerState<DriverCheckScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _cabController = TextEditingController();

  @override
  void dispose() {
    _cabController.dispose();
    super.dispose();
  }

  Future<void> _searchDriver() async {
    if (!_formKey.currentState!.validate()) return;
    // This single call now:
    //   1) Fetches driver + all rides from Firestore
    //   2) Sends all review texts to GPT
    //   3) Attaches aggregate GPT analysis to the driver
    //   4) Updates state → triggers navigation below
    await ref
        .read(driverSearchProvider.notifier)
        .searchByCabNumber(_cabController.text);
  }

  @override
  Widget build(BuildContext context) {
    final driverState = ref.watch(driverSearchProvider);
    final isLoading   = driverState.isLoading;

    ref.listen(driverSearchProvider, (previous, next) {
      next.whenOrNull(
        data: (driver) {
          if (driver != null) {
            Navigator.of(context).pushNamed(DriverRiskScreen.routeName);
          }
        },
        error: (error, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error.toString()),
              backgroundColor: AppTheme.sosRed,
              action: SnackBarAction(
                label: 'Dismiss',
                textColor: Colors.white,
                onPressed: () {},
              ),
            ),
          );
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Check Driver Safety'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Hero banner ─────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.primaryColor, AppTheme.primaryLight],
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.search, size: 40, color: Colors.white),
                  ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
                  const SizedBox(height: 16),
                  const Text(
                    'AI Safety Verification',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Enter the cab number to check the driver\'s AI-generated safety score before your ride.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(
                      controller: _cabController,
                      label: 'Cab Number',
                      hint: 'e.g. MH10B7220',
                      prefixIcon: Icons.directions_car,
                      validator: AppValidators.cabNumber,
                      textCapitalization: TextCapitalization.characters,
                      onSubmitted: (_) => _searchDriver(),
                    ),
                    const SizedBox(height: 20),

                    PrimaryButton(
                      label: 'Check Safety Score',
                      onPressed: _searchDriver,
                      isLoading: isLoading,
                      icon: Icons.shield_outlined,
                    ),

                    // ── Loading steps shown while GPT runs ──
                    if (isLoading) ...[
                      const SizedBox(height: 20),
                      _LoadingStepsCard(),
                    ],

                    const SizedBox(height: 32),

                    // How it works
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.info_outline,
                                  color: AppTheme.primaryColor, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'How It Works',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ..._howItWorks.map((item) => _StepItem(item: item)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Score legend
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.legend_toggle,
                                  color: AppTheme.primaryColor, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Score Legend',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ..._scoreLegend.map((s) => _ScoreLegendItem(item: s)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const List<Map<String, String>> _howItWorks = [
    {'step': '1', 'text': 'Enter the cab registration number visible on the vehicle.'},
    {'step': '2', 'text': 'AI fetches all ride history and analyses every passenger review using GPT.'},
    {'step': '3', 'text': 'View the comprehensive driver safety score and full breakdown.'},
  ];

  static const List<Map<String, dynamic>> _scoreLegend = [
    {'range': '80–100',  'label': 'Excellent', 'color': AppTheme.excellentColor},
    {'range': '70–79',   'label': 'Good',      'color': AppTheme.goodColor},
    {'range': '50–69',   'label': 'Moderate',  'color': AppTheme.moderateColor},
    {'range': 'Below 50','label': 'Risky',     'color': AppTheme.riskyColor},
  ];
}

// ── Loading steps card shown while GPT analyses reviews ──────
class _LoadingStepsCard extends StatefulWidget {
  @override
  State<_LoadingStepsCard> createState() => _LoadingStepsCardState();
}

class _LoadingStepsCardState extends State<_LoadingStepsCard> {
  int _step = 0;

  static const _steps = [
    {'icon': Icons.cloud_download_outlined, 'text': 'Fetching driver & ride history…'},
    {'icon': Icons.rate_review_outlined,    'text': 'Reading all passenger reviews…'},
    {'icon': Icons.psychology_outlined,     'text': 'AI analysing review patterns…'},
    {'icon': Icons.calculate_outlined,      'text': 'Calculating safety score…'},
  ];

  @override
  void initState() {
    super.initState();
    _cycle();
  }

  void _cycle() async {
    for (int i = 0; i < _steps.length; i++) {
      if (!mounted) return;
      setState(() => _step = i);
      await Future.delayed(const Duration(milliseconds: 900));
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _steps[_step];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withAlpha(15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primaryColor.withAlpha(60)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(width: 14),
          Icon(current['icon'] as IconData,
              color: AppTheme.primaryColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              current['text'] as String,
              style: const TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _StepItem extends StatelessWidget {
  final Map<String, String> item;
  const _StepItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                item['step']!,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(item['text']!,
                style: const TextStyle(fontSize: 13, color: Colors.grey)),
          ),
        ],
      ),
    );
  }
}

class _ScoreLegendItem extends StatelessWidget {
  final Map<String, dynamic> item;
  const _ScoreLegendItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
                color: item['color'] as Color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(
            '${item['range']}',
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A2E)),
          ),
          const SizedBox(width: 8),
          Text(
            '→ ${item['label']}',
            style: TextStyle(fontSize: 13, color: item['color'] as Color),
          ),
        ],
      ),
    );
  }
}