import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../providers/siteguard_providers.dart';
import '../widgets/overlay_preview_card.dart';

class SiteGuardMessageEditorScreen extends ConsumerStatefulWidget {
  const SiteGuardMessageEditorScreen({super.key});

  @override
  ConsumerState<SiteGuardMessageEditorScreen> createState() =>
      _SiteGuardMessageEditorScreenState();
}

class _SiteGuardMessageEditorScreenState
    extends ConsumerState<SiteGuardMessageEditorScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _initialized = false;

  static const List<String> _presets = [
    'Stay focused. This website is blocked by SiteGuard to protect your time and peace of mind.',
    'Pause and remember your goals. Take 60 seconds for Dhikr instead of scrolling.',
    'Not now. Your future self will thank you for walking away from this distraction.',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(siteGuardProvider);
    final notifier = ref.read(siteGuardProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!_initialized && !state.isLoading) {
      _controller.text = state.customMessage;
      _initialized = true;
    }

    final previewDomain =
        state.blocklist.isNotEmpty ? state.blocklist.first : 'example.com';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Custom Block Message',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'Shown full-screen over Opera the instant a blocked domain opens.',
          style: TextStyle(fontSize: 12, color: Color(0xFFA1A1AA)),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          maxLines: 4,
          maxLength: 240,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Write a personal reminder...',
            filled: true,
            fillColor: isDark ? const Color(0xFF18181B) : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: _presets.asMap().entries.map((entry) {
            return ActionChip(
              label: Text('Preset ${entry.key + 1}', style: const TextStyle(fontSize: 11.5)),
              onPressed: () {
                setState(() => _controller.text = entry.value);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () async {
              await notifier.updateMessage(_controller.text);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Block message saved to native service')),
              );
            },
            icon: const Icon(LucideIcons.save, size: 16),
            label: const Text('Save Message'),
          ),
        ),
        const SizedBox(height: 22),
        const Row(
          children: [
            Icon(LucideIcons.eye, size: 16, color: Color(0xFF10B981)),
            SizedBox(width: 8),
            Text(
              'Live Overlay Preview',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 10),
        OverlayPreviewCard(
          message: _controller.text,
          domain: previewDomain,
          diversionMode: state.diversionMode,
          exitAction: state.overlayAction,
        ),
      ],
    );
  }
}
