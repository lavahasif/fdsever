import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../models/siteguard_models.dart';

/// Live visual preview matching the native `TYPE_ACCESSIBILITY_OVERLAY` shown over Opera.
class OverlayPreviewCard extends StatelessWidget {
  final String message;
  final String domain;
  final SiteGuardDiversionMode diversionMode;
  final OverlayExitAction exitAction;

  const OverlayPreviewCard({
    super.key,
    required this.message,
    this.domain = 'example.com',
    required this.diversionMode,
    required this.exitAction,
  });

  @override
  Widget build(BuildContext context) {
    final divertLabel = diversionMode == SiteGuardDiversionMode.motivation
        ? 'Open Motivation & PDF Guide'
        : (diversionMode == SiteGuardDiversionMode.customVideo
            ? 'Play Custom Video'
            : 'Open Dhikr & Prayer Reset');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF090D0C),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: const Color(0xFF111B18),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF10B981)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF10B981)),
              ),
              child: const Icon(
                LucideIcons.shieldBan,
                color: Color(0xFF34D399),
                size: 26,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Site Blocked',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF3F1215),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFEF4444)),
              ),
              child: Text(
                domain,
                style: const TextStyle(
                  color: Color(0xFFFCA5A5),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message.trim().isEmpty
                  ? 'Stay focused. This website is blocked by SiteGuard.'
                  : message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFE4E4E7),
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF059669),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                divertLabel,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0xFF27272A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF3F3F46)),
              ),
              child: Text(
                exitAction == OverlayExitAction.home
                    ? 'Go Back (Exits to Home)'
                    : 'Go Back',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFE4E4E7),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
