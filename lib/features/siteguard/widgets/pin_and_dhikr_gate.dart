import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../focus_guard/screens/prayer_intervention_screen.dart';
import '../providers/siteguard_providers.dart';

/// Prompts the user for their PIN (if enabled) and/or a 50-Dhikr challenge (if enabled)
/// before permitting sensitive actions such as removing a blocked domain or disabling protection.
Future<bool> authorizeProtectedSiteGuardAction({
  required BuildContext context,
  required WidgetRef ref,
  required String actionTitle,
  bool includeDhikrChallenge = true,
}) async {
  final state = ref.read(siteGuardProvider);
  final notifier = ref.read(siteGuardProvider.notifier);

  // 1. PIN verification gate (if configured)
  if (state.isPinEnabled) {
    final pinPassed = await showPinVerificationDialog(
      context: context,
      title: 'PIN Required',
      subtitle: 'Enter your SiteGuard PIN to $actionTitle.',
      verifyPin: notifier.verifyPin,
    );
    if (!pinPassed || !context.mounted) return false;
  }

  // 2. Optional 50-Dhikr friction challenge
  if (includeDhikrChallenge && state.requireDhikrForUnblock) {
    final dhikrPassed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PrayerInterventionScreen(
          targetAppName: actionTitle,
          blockedPackage: actionTitle,
          blockReason: 'siteguard_unblock',
          isUnblockChallenge: true,
          requiredDhikrCount: 50,
        ),
      ),
    );
    if (dhikrPassed != true) return false;
  }

  return true;
}

Future<bool> showPinVerificationDialog({
  required BuildContext context,
  required String title,
  required String subtitle,
  required Future<bool> Function(String pin) verifyPin,
}) async {
  final ctrl = TextEditingController();
  String? errorText;

  final passed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(LucideIcons.lock, size: 18, color: Color(0xFF10B981)),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 16)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitle, style: const TextStyle(fontSize: 12.5)),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Enter 4-6 digit PIN',
                  errorText: errorText,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final ok = await verifyPin(ctrl.text.trim());
                if (ok) {
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                } else {
                  setState(() => errorText = 'Incorrect PIN');
                }
              },
              child: const Text('Unlock'),
            ),
          ],
        );
      },
    ),
  );

  ctrl.dispose();
  return passed == true;
}

Future<String?> showPinSetupDialog(BuildContext context) async {
  final pinCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  String? errorText;

  final result = await showDialog<String?>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        return AlertDialog(
          title: const Text('Set SiteGuard PIN', style: TextStyle(fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose a 4 to 6 digit PIN to prevent impulsive blocklist or settings edits.',
                style: TextStyle(fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pinCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'New PIN (4-6 digits)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: confirmCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: 'Confirm PIN',
                  errorText: errorText,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(null),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final p1 = pinCtrl.text.trim();
                final p2 = confirmCtrl.text.trim();
                if (!RegExp(r'^\d{4,6}$').hasMatch(p1)) {
                  setState(() => errorText = 'PIN must be 4 to 6 digits');
                  return;
                }
                if (p1 != p2) {
                  setState(() => errorText = 'PINs do not match');
                  return;
                }
                Navigator.of(ctx).pop(p1);
              },
              child: const Text('Save PIN'),
            ),
          ],
        );
      },
    ),
  );

  pinCtrl.dispose();
  confirmCtrl.dispose();
  return result;
}
