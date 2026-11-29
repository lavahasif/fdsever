import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../providers/siteguard_providers.dart';

/// 3-step SiteGuard Onboarding with:
/// - Plain-language Prominent Disclosure shown BEFORE opening Accessibility Settings
/// - Android 13+ "Allow restricted settings" guidance for sideloaded installs
/// - Notification & Battery Optimization setup
/// - Live green-tick checklist that updates automatically when the user returns to the app
class SiteGuardOnboardingScreen extends ConsumerStatefulWidget {
  const SiteGuardOnboardingScreen({super.key});

  @override
  ConsumerState<SiteGuardOnboardingScreen> createState() =>
      _SiteGuardOnboardingScreenState();
}

class _SiteGuardOnboardingScreenState
    extends ConsumerState<SiteGuardOnboardingScreen> {
  int _step = 0;
  bool _disclosureAccepted = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(siteGuardProvider);
    final channel = ref.read(siteGuardChannelProvider);
    final notifier = ref.read(siteGuardProvider.notifier);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  LucideIcons.shieldCheck,
                  color: Color(0xFF10B981),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SiteGuard Setup',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '3 quick steps to protect your Android browsers',
                      style: TextStyle(fontSize: 12, color: Color(0xFFA1A1AA)),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => notifier.completeOnboarding(),
                child: const Text('Skip'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Live Permission Checklist
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF18181B) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Live Setup Checklist',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(LucideIcons.refreshCw, size: 15),
                      tooltip: 'Refresh status',
                      onPressed: () => notifier.refreshPermissionsAndStatus(),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _checkRow(
                  'SiteGuard Accessibility Service',
                  state.isServiceEnabled,
                ),
                _checkRow(
                  'Notifications (Alerts if blocking turns off)',
                  state.hasNotificationPermission,
                ),
                _checkRow(
                  'Battery Optimization Exempt',
                  state.isBatteryOptimizationIgnored,
                ),
                _checkRow(
                  'Supported Browsers Detected (${state.installedOperaPackages.length})',
                  state.installedOperaPackages.isNotEmpty,
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Step indicators
          Row(
            children: [
              _stepPill(0, '1. Disclosure'),
              const SizedBox(width: 8),
              _stepPill(1, '2. Accessibility'),
              const SizedBox(width: 8),
              _stepPill(2, '3. Reliability'),
            ],
          ),

          const SizedBox(height: 16),

          if (_step == 0) _buildStep1Disclosure(isDark),
          if (_step == 1) _buildStep2Accessibility(isDark, state, channel),
          if (_step == 2) _buildStep3Reliability(isDark, state, channel, notifier),

          const SizedBox(height: 20),

          Row(
            children: [
              if (_step > 0)
                OutlinedButton(
                  onPressed: () => setState(() => _step--),
                  child: const Text('Back'),
                ),
              const Spacer(),
              if (_step < 2)
                FilledButton.icon(
                  onPressed: (_step == 0 && !_disclosureAccepted)
                      ? null
                      : () => setState(() => _step++),
                  icon: const Icon(LucideIcons.arrowRight, size: 16),
                  label: Text(_step == 0 ? 'I Understand & Agree' : 'Next Step'),
                )
              else
                FilledButton.icon(
                  onPressed: () => notifier.completeOnboarding(),
                  icon: const Icon(LucideIcons.check, size: 16),
                  label: const Text('Finish Setup'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepPill(int index, String label) {
    final active = _step == index;
    final done = _step > index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (index == 0 || _disclosureAccepted) {
            setState(() => _step = index);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFF10B981)
                : (done
                    ? const Color(0xFF10B981).withValues(alpha: 0.2)
                    : const Color(0xFF27272A)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: active ? Colors.black : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _checkRow(String title, bool done) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            done ? LucideIcons.checkCircle2 : LucideIcons.circle,
            size: 16,
            color: done ? const Color(0xFF10B981) : const Color(0xFF71717A),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: done ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1Disclosure(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF10B981).withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.eye, color: Color(0xFF10B981), size: 18),
              SizedBox(width: 8),
              Text(
                'Prominent Accessibility Disclosure',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'SiteGuard uses the Android AccessibilityService API solely to detect websites you have added to your personal blocklist inside supported Android browsers (Chrome, Opera, Samsung Internet, Firefox, Brave, Edge, DuckDuckGo, and more).',
            style: TextStyle(fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 10),
          _bullet('What is read: Only the website address bar inside supported browsers.'),
          _bullet('Why it is needed: To immediately cover blocked domains with your custom message and navigate away.'),
          _bullet('Privacy guarantee: Your browsing history and full URLs are NEVER logged, stored on disk, or sent off your device. Everything runs 100% locally.'),
          const SizedBox(height: 12),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _disclosureAccepted,
            onChanged: (v) => setState(() => _disclosureAccepted = v ?? false),
            title: const Text(
              'I understand how SiteGuard uses Android Accessibility and want to continue.',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2Accessibility(
    bool isDark,
    dynamic state,
    dynamic channel,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enable SiteGuard Browser Blocker',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the button below, find "SiteGuard Browser Blocker" under Installed Apps, and switch it ON.',
            style: TextStyle(fontSize: 12.5, height: 1.45),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => channel.openAccessibilitySettings(),
              icon: const Icon(LucideIcons.settings, size: 16),
              label: Text(
                state.isServiceEnabled
                    ? 'Accessibility Enabled ✓ (Open Settings)'
                    : 'Open Accessibility Settings',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(LucideIcons.info, size: 15, color: Color(0xFFF59E0B)),
                    SizedBox(width: 6),
                    Text(
                      'Android 13+ Sideloaded APK? ("Restricted setting")',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  '1. Tap "Open App Info" below.\n'
                  '2. Tap the three dots (⋮) in the top-right corner.\n'
                  '3. Tap "Allow restricted settings" and confirm.\n'
                  '4. Return to Accessibility Settings and enable SiteGuard Opera Blocker.',
                  style: TextStyle(fontSize: 11.5, height: 1.45),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => channel.openAppDetailsSettings(),
                  icon: const Icon(LucideIcons.externalLink, size: 14),
                  label: const Text('Open App Info'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3Reliability(
    bool isDark,
    dynamic state,
    dynamic channel,
    dynamic notifier,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Keep Blocking Reliable in Background',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Grant notifications so SiteGuard can alert you immediately if blocking is ever turned off, and exempt the app from battery optimization.',
            style: TextStyle(fontSize: 12.5, height: 1.45),
          ),
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              state.hasNotificationPermission
                  ? LucideIcons.checkCircle2
                  : LucideIcons.bell,
              color: state.hasNotificationPermission
                  ? const Color(0xFF10B981)
                  : const Color(0xFFF59E0B),
            ),
            title: const Text('Notification Permission', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
            subtitle: const Text('Required on Android 13+ for "Blocking is OFF" alerts', style: TextStyle(fontSize: 11.5)),
            trailing: OutlinedButton(
              onPressed: () async {
                await channel.requestNotificationPermission();
                await notifier.refreshPermissionsAndStatus();
              },
              child: Text(state.hasNotificationPermission ? 'Granted' : 'Allow'),
            ),
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              state.isBatteryOptimizationIgnored
                  ? LucideIcons.checkCircle2
                  : LucideIcons.batteryCharging,
              color: state.isBatteryOptimizationIgnored
                  ? const Color(0xFF10B981)
                  : const Color(0xFFF59E0B),
            ),
            title: const Text('Ignore Battery Optimization', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
            subtitle: const Text('Prevents Android from killing background health checks', style: TextStyle(fontSize: 11.5)),
            trailing: OutlinedButton(
              onPressed: () => channel.requestIgnoreBatteryOptimization(),
              child: Text(state.isBatteryOptimizationIgnored ? 'Exempt' : 'Allow'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12.5, height: 1.4))),
        ],
      ),
    );
  }
}
