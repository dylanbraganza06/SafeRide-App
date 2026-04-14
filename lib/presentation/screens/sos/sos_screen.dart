import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/sos_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/driver_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../feedback/feedback_screen.dart';

class SOSScreen extends ConsumerStatefulWidget {
  static const routeName = '/sos';
  const SOSScreen({super.key});

  @override
  ConsumerState<SOSScreen> createState() => _SOSScreenState();
}

class _SOSScreenState extends ConsumerState<SOSScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _progressController;
  Timer? _holdTimer;
  bool _isHolding = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: Duration(seconds: AppConstants.sosLongPressDuration),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _progressController.dispose();
    _holdTimer?.cancel();
    super.dispose();
  }

  void _startHold() {
    if (ref.read(sosNotifierProvider).status != SOSStatus.idle) return;
    setState(() => _isHolding = true);
    _progressController.forward(from: 0);
    _holdTimer = Timer(
      Duration(seconds: AppConstants.sosLongPressDuration),
      _triggerSOS,
    );
  }

  void _cancelHold() {
    _holdTimer?.cancel();
    _progressController.stop();
    _progressController.reset();
    setState(() => _isHolding = false);
  }

  Future<void> _triggerSOS() async {
    final userProfile = await ref.read(currentUserProfileProvider.future);
    final driver = ref.read(driverSearchProvider).valueOrNull;

    if (!mounted) return;

    if (userProfile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in to use SOS'),
          backgroundColor: AppTheme.sosRed,
        ),
      );
      return;
    }

    if (driver == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'No active ride found. Please check a driver first.'),
          backgroundColor: AppTheme.warningOrange,
        ),
      );
      return;
    }

    await ref.read(sosNotifierProvider.notifier).triggerSOS(
          user: userProfile,
          driver: driver,
        );
  }

  void _navigateToFeedback() {
    final driver = ref.read(driverSearchProvider).valueOrNull;
    Navigator.of(context).pushReplacementNamed(
      FeedbackScreen.routeName,
      arguments: driver,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sosState = ref.watch(sosNotifierProvider);
    final driver   = ref.watch(driverSearchProvider).valueOrNull;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        title: const Text('Emergency SOS'),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Main SOS Area ─────────────────────────────────
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Status indicator
                  _StatusDisplay(status: sosState.status),
                  const SizedBox(height: 40),

                  // Animated SOS button
                  _SOSButton(
                    isHolding: _isHolding,
                    progressController: _progressController,
                    pulseController: _pulseController,
                    onPressStart: _startHold,
                    onPressEnd: _cancelHold,
                    status: sosState.status,
                  ),
                  const SizedBox(height: 32),

                  // Instructions
                  if (sosState.status == SOSStatus.idle) ...[
                    const Text(
                      'Hold for 3 seconds to send SOS',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Release to cancel',
                      style: TextStyle(
                          color: Colors.white38, fontSize: 13),
                    ),
                  ],

                  // Status message
                  if (sosState.message != null) ...[
                    const SizedBox(height: 16),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        sosState.message!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: sosState.status == SOSStatus.sent
                              ? AppTheme.successGreen
                              : sosState.status == SOSStatus.failed
                                  ? AppTheme.sosRed
                                  : Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],

                  // Location display
                  if (sosState.location != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 32),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on,
                              color: AppTheme.successGreen, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            '${sosState.location!.latitude.toStringAsFixed(4)}, ${sosState.location!.longitude.toStringAsFixed(4)}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // ── Bottom Section ────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  // Active ride card
                  if (driver != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.directions_car,
                              color: Colors.white70, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Active Ride',
                                  style: TextStyle(
                                      color: Colors.white38,
                                      fontSize: 11),
                                ),
                                Text(
                                  '${driver.driverName} • ${driver.cabNumber}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.successGreen.withAlpha(50),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'IN RIDE',
                              style: TextStyle(
                                  color: AppTheme.successGreen,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // ── Complete Ride Button → FeedbackScreen ───
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Complete Ride'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _navigateToFeedback,
                  ),

                  const SizedBox(height: 10),

                  // Reset button when sent/failed
                  if (sosState.status == SOSStatus.sent ||
                      sosState.status == SOSStatus.failed)
                    OutlinedButton(
                      onPressed: () =>
                          ref.read(sosNotifierProvider.notifier).reset(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white38),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 46),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Reset SOS'),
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

// ── Animated SOS Button ───────────────────────────────────────
class _SOSButton extends StatelessWidget {
  final bool isHolding;
  final AnimationController progressController;
  final AnimationController pulseController;
  final VoidCallback onPressStart;
  final VoidCallback onPressEnd;
  final SOSStatus status;

  const _SOSButton({
    required this.isHolding,
    required this.progressController,
    required this.pulseController,
    required this.onPressStart,
    required this.onPressEnd,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    // Sent state
    if (status == SOSStatus.sent) {
      return Container(
        width: 180,
        height: 180,
        decoration: const BoxDecoration(
            shape: BoxShape.circle, color: AppTheme.successGreen),
        child: const Icon(Icons.check, color: Colors.white, size: 80)
            .animate()
            .scale(duration: 400.ms, curve: Curves.elasticOut),
      );
    }

    // Loading state
    if (status == SOSStatus.locating || status == SOSStatus.sending) {
      return Container(
        width: 180,
        height: 180,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.sosRed.withAlpha(200)),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
                color: Colors.white, strokeWidth: 3),
            SizedBox(height: 12),
            Text('Sending...',
                style:
                    TextStyle(color: Colors.white, fontSize: 13)),
          ],
        ),
      );
    }

    // Idle / hold state with ripple animation
    return AnimatedBuilder(
      animation: pulseController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Ripple rings
            for (int i = 0; i < 3; i++)
              Transform.scale(
                scale: (1 + (i * 0.3 + pulseController.value * 0.5))
                    .clamp(0.0, 1.8),
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.sosRed.withAlpha(
                        ((1 - pulseController.value * 0.5 - i * 0.2)
                                .clamp(0.0, 1.0) *
                            255)
                            .toInt(),
                      ),
                      width: 2,
                    ),
                  ),
                ),
              ),

            // Progress ring
            SizedBox(
              width: 180,
              height: 180,
              child: AnimatedBuilder(
                animation: progressController,
                builder: (context, _) => CircularProgressIndicator(
                  value: progressController.value,
                  strokeWidth: 6,
                  backgroundColor: Colors.white24,
                  valueColor:
                      const AlwaysStoppedAnimation(Colors.white),
                ),
              ),
            ),

            // Main button
            GestureDetector(
              onLongPressStart: (_) => onPressStart(),
              onLongPressEnd: (_) => onPressEnd(),
              onLongPressCancel: onPressEnd,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                width: isHolding ? 155 : 160,
                height: isHolding ? 155 : 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isHolding
                      ? AppTheme.sosRedDark
                      : AppTheme.sosRed,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.sosRed.withAlpha(127),
                      blurRadius: isHolding ? 30 : 20,
                      spreadRadius: isHolding ? 10 : 5,
                    ),
                  ],
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.sos_rounded,
                        color: Colors.white, size: 52),
                    Text(
                      'SOS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Status Display ────────────────────────────────────────────
class _StatusDisplay extends StatelessWidget {
  final SOSStatus status;
  const _StatusDisplay({required this.status});

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;
    IconData icon;

    switch (status) {
      case SOSStatus.idle:
        label = 'Ready';
        color = Colors.white38;
        icon  = Icons.radio_button_checked;
        break;
      case SOSStatus.locating:
        label = 'Locating...';
        color = AppTheme.warningOrange;
        icon  = Icons.my_location;
        break;
      case SOSStatus.sending:
        label = 'Sending Alert';
        color = AppTheme.warningOrange;
        icon  = Icons.send;
        break;
      case SOSStatus.sent:
        label = 'SOS Sent!';
        color = AppTheme.successGreen;
        icon  = Icons.check_circle;
        break;
      case SOSStatus.failed:
        label = 'Failed';
        color = AppTheme.sosRed;
        icon  = Icons.error_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(40),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(100)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 13)),
        ],
      ),
    );
  }
}