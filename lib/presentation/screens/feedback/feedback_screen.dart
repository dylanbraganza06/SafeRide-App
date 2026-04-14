import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/driver_provider.dart';
import '../../widgets/primary_button.dart';
import '../../../data/models/driver_model.dart';
import '../../../core/theme/app_theme.dart';
import '../home/home_screen.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  static const routeName = '/feedback';
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  double _behaviorRating    = 3;
  double _skillRating       = 3;
  double _cleanlinessRating = 3;
  int    _speedingReports   = 0;
  final  _reviewController  = TextEditingController();
  DriverModel? _driver;
  bool _submitted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _driver =
        ModalRoute.of(context)?.settings.arguments as DriverModel?;
    if (_driver == null) {
      _driver = ref.read(driverSearchProvider).valueOrNull;
    }
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_driver == null) return;
    await ref.read(feedbackNotifierProvider.notifier).submitFeedback(
          driverId:          _driver!.driverId,
          behaviorRating:    _behaviorRating,
          drivingSkillRating: _skillRating,
          cleanlinessRating: _cleanlinessRating,
          speedingReports:   _speedingReports,
          reviewText: _reviewController.text.isNotEmpty
              ? _reviewController.text
              : null,
          acceptanceRate:    4.0,
          cancellationRate:  1.0,
          onTimePickupRate:  4.0,
        );
  }

  @override
  Widget build(BuildContext context) {
    final feedbackState = ref.watch(feedbackNotifierProvider);

    ref.listen(feedbackNotifierProvider, (prev, next) {
      next.whenOrNull(
        data: (submitted) {
          if (submitted && !_submitted) {
            setState(() => _submitted = true);
            // ── Show success dialog then go to HomeScreen ─────
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8F5E9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_rounded,
                          color: AppTheme.successGreen, size: 44),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Feedback Submitted!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Thank you for helping keep the community safe. Our AI has analysed your review.',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: Color.fromARGB(255, 87, 86, 86), fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        ref
                            .read(feedbackNotifierProvider.notifier)
                            .reset();
                        // Pop dialog then go all the way back to home
                        Navigator.of(ctx).pop();
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          HomeScreen.routeName,
                          (route) => false,
                        );
                      },
                      child: const Text('Back to Home'),
                    ),
                  ],
                ),
              ),
            );
          }
        },
        error: (e, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppTheme.sosRed,
            ),
          );
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit Feedback'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Driver summary card
            if (_driver != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppTheme.primaryColor.withAlpha(50)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person,
                        color: AppTheme.primaryColor, size: 36),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _driver!.driverName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        Text(
                          '${_driver!.cabNumber} • ${_driver!.cabModel}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // ── Ratings ────────────────────────────────────────
            _SectionTitle(
                title: 'Rate Your Experience', icon: Icons.star),
            const SizedBox(height: 16),

            _RatingSlider(
              label: 'Driving Skill',
              icon: Icons.drive_eta,
              value: _skillRating,
              color: const Color(0xFF1565C0),
              onChanged: (v) => setState(() => _skillRating = v),
            ),
            const SizedBox(height: 16),
            _RatingSlider(
              label: 'Behavior & Attitude',
              icon: Icons.sentiment_satisfied,
              value: _behaviorRating,
              color: const Color(0xFF2E7D32),
              onChanged: (v) => setState(() => _behaviorRating = v),
            ),
            const SizedBox(height: 16),
            _RatingSlider(
              label: 'Cleanliness',
              icon: Icons.cleaning_services,
              value: _cleanlinessRating,
              color: const Color(0xFF6A1B9A),
              onChanged: (v) =>
                  setState(() => _cleanlinessRating = v),
            ),

            const SizedBox(height: 24),
            _SectionTitle(
                title: 'Incident Reports',
                icon: Icons.warning_amber),
            const SizedBox(height: 12),

            // Speeding counter
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.speed,
                      color: AppTheme.warningOrange),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('Speeding Reports',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: _speedingReports > 0
                        ? () =>
                            setState(() => _speedingReports--)
                        : null,
                    color: AppTheme.sosRed,
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '$_speedingReports',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () =>
                        setState(() => _speedingReports++),
                    color: AppTheme.successGreen,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            _SectionTitle(
                title: 'Written Review', icon: Icons.edit),
            const SizedBox(height: 4),
            const Text(
              'Optional — Our AI analyses your review for safety keywords',
              style: TextStyle(color: Color.fromARGB(255, 71, 70, 70), fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reviewController,
              maxLines: 5,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: 'Describe your experience...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Color(0xFFE0E0E0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Color(0xFFE0E0E0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppTheme.primaryColor, width: 2),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // AI notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE8EAF6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome,
                      color: AppTheme.primaryColor, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your review will be analysed by our AI to detect safety concerns.',
                      style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Submit Feedback',
              onPressed: _submit,
              isLoading: feedbackState.isLoading,
              icon: Icons.send,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),
      ],
    );
  }
}

class _RatingSlider extends StatelessWidget {
  final String label;
  final IconData icon;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;
  const _RatingSlider({
    required this.label,
    required this.icon,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  String get _ratingLabel {
    if (value <= 1) return 'Very Poor';
    if (value <= 2) return 'Poor';
    if (value <= 3) return 'Average';
    if (value <= 4) return 'Good';
    return 'Excellent';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A2E))),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${value.toInt()}/5 – $_ratingLabel',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: color,
                      fontSize: 12),
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: 1,
            max: 5,
            divisions: 4,
            activeColor: color,
            inactiveColor: color.withAlpha(50),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}