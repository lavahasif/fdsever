import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../models/siteguard_models.dart';
import '../providers/siteguard_providers.dart';
import '../widgets/pin_and_dhikr_gate.dart';

class SiteGuardSettingsScreen extends ConsumerWidget {
  const SiteGuardSettingsScreen({super.key});

  Future<void> _showVideoUrlDialog(
    BuildContext context,
    WidgetRef ref,
    String currentSource,
  ) async {
    final ctrl = TextEditingController(
      text: currentSource.startsWith('http') ? currentSource : '',
    );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Custom Video URL', style: TextStyle(fontSize: 16)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            hintText: 'https://example.com/motivation.mp4 or YouTube link',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final url = ctrl.text.trim();
              if (url.isNotEmpty) {
                await ref
                    .read(siteGuardProvider.notifier)
                    .setCustomVideo(source: url, label: url);
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save URL'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  Future<void> _showUrlFieldIdsDialog(
    BuildContext context,
    WidgetRef ref,
    List<String> currentIds,
  ) async {
    final ctrl = TextEditingController(text: currentIds.join('\n'));
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Opera URL Field View IDs', style: TextStyle(fontSize: 16)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'One Android view ID per line. If an Opera update changes its address bar ID, add the new ID here (fallback scan remains active automatically).',
                style: TextStyle(fontSize: 11.5),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                maxLines: 8,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tip: Inspect Opera with:\nadb shell uiautomator dump /sdcard/ui.xml && adb pull /sdcard/ui.xml',
                style: TextStyle(fontSize: 10.5, color: Color(0xFFA1A1AA)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final ids = ctrl.text
                  .split(RegExp(r'[\r\n]+'))
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
              await ref.read(siteGuardProvider.notifier).setUrlFieldIds(ids);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save IDs'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  void _showPrivacyAndLimitationsDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Privacy & Known Limitations', style: TextStyle(fontSize: 16)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Privacy Guarantee', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              SizedBox(height: 4),
              Text(
                'SiteGuard reads only Opera\'s address bar on-device to compare against your local blocklist. No URLs or browsing history are stored or transmitted. Only an aggregate daily block counter is kept.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
              SizedBox(height: 12),
              Text('Known Limitations', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              SizedBox(height: 4),
              Text(
                '• Opera Private tabs may restrict accessibility window reads on some versions.\n'
                '• Opera often shows only the domain (not full path) in its address bar.\n'
                '• A brief visual flash (~150ms) can occur before the overlay covers the page.\n'
                '• Other browsers (Chrome, Firefox, etc.) are not monitored by OperaGuardService (enable the optional DNS VPN layer for device-wide domain filtering).\n'
                '• Android always allows a user to manually disable Accessibility in system settings unless Advanced Mode (ADB WRITE_SECURE_SETTINGS) is configured.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(siteGuardProvider);
    final notifier = ref.read(siteGuardProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final adbCommand =
        'adb shell pm grant ${state.packageName} android.permission.WRITE_SECURE_SETTINGS';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 1. Hybrid Diversion Mode
        _sectionCard(
          isDark: isDark,
          title: 'Block Diversion Behavior',
          subtitle: 'Choose what happens immediately after SiteGuard covers the browser',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RadioGroup<SiteGuardDiversionMode>(
                groupValue: state.diversionMode,
                onChanged: (val) {
                  if (val != null) notifier.setDiversionMode(val);
                },
                child: Column(
                  children: SiteGuardDiversionMode.values.map((mode) {
                    return RadioListTile<SiteGuardDiversionMode>(
                      contentPadding: EdgeInsets.zero,
                      value: mode,
                      title: Text(mode.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      subtitle: Text(mode.subtitle, style: const TextStyle(fontSize: 11.5)),
                    );
                  }).toList(),
                ),
              ),
              if (state.diversionMode == SiteGuardDiversionMode.customVideo &&
                  state.customVideoSource.isEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(LucideIcons.alertTriangle, size: 15, color: Color(0xFFF59E0B)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pick a local video or set a Video URL below so Custom Video diversion can play.',
                          style: TextStyle(fontSize: 11.5, color: Color(0xFFFDE68A)),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 1b. Custom Video Source (used by blocked URLs, blocked apps & YouTube 10m kill)
        _sectionCard(
          isDark: isDark,
          title: 'Custom Video Player Source',
          subtitle: 'Automatically plays when opening a blocked app/URL (or when YouTube 10m limit hits)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF09090B) : const Color(0xFFF4F4F5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.video, size: 16, color: Color(0xFF10B981)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.customVideoSource.isEmpty
                            ? 'No custom video selected yet'
                            : state.customVideoLabel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: state.customVideoSource.isEmpty
                              ? FontWeight.normal
                              : FontWeight.w600,
                          color: state.customVideoSource.isEmpty
                              ? const Color(0xFF71717A)
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () async {
                      final files = await FilePicker.pickFiles(
                        type: FileType.video,
                      );
                      final file = files.firstOrNull;
                      if (file?.path != null && file!.path!.isNotEmpty) {
                        await notifier.setCustomVideo(
                          source: file.path!,
                          label: file.name,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Custom video set: ${file.name}')),
                          );
                        }
                      }
                    },
                    icon: const Icon(LucideIcons.folderOpen, size: 14),
                    label: const Text('Pick Local Video'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _showVideoUrlDialog(
                      context,
                      ref,
                      state.customVideoSource,
                    ),
                    icon: const Icon(LucideIcons.link, size: 14),
                    label: const Text('Set Video URL'),
                  ),
                  if (state.customVideoSource.isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: () => notifier.playCustomVideoPreview(),
                      icon: const Icon(LucideIcons.play, size: 14),
                      label: const Text('Test Play'),
                    ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 1c. YouTube 10-Minute Continuous Watch Auto-Kill
        _sectionCard(
          isDark: isDark,
          title: 'YouTube 10-Min Continuous Auto-Kill',
          subtitle: 'Stops, closes & destroys YouTube without asking after 10 continuous minutes — even when YouTube is unblocked (works in YouTube app & browsers)',
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Auto-Kill YouTube After 10 Minutes',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Forces Home + kills YouTube background process immediately',
              style: TextStyle(fontSize: 11.5),
            ),
            value: state.youtubeAutoKillEnabled,
            onChanged: (val) async {
              if (!val) {
                final ok = await authorizeProtectedSiteGuardAction(
                  context: context,
                  ref: ref,
                  actionTitle: 'disable YouTube 10-Min Auto-Kill',
                  includeDhikrChallenge: true,
                );
                if (!ok) return;
              }
              await notifier.setYoutubeAutoKillEnabled(val);
            },
          ),
        ),

        const SizedBox(height: 14),

        // 2. Overlay Exit Action
        _sectionCard(
          isDark: isDark,
          title: 'Overlay Exit Action',
          subtitle: 'Action performed to evict the blocked page from Opera',
          child: SegmentedButton<OverlayExitAction>(
            segments: OverlayExitAction.values
                .map((a) => ButtonSegment(value: a, label: Text(a.label)))
                .toList(),
            selected: {state.overlayAction},
            onSelectionChanged: (set) {
              if (set.isNotEmpty) notifier.setOverlayAction(set.first);
            },
          ),
        ),

        const SizedBox(height: 14),

        // 3. Optional Second Layer: Local DNS VPN
        _sectionCard(
          isDark: isDark,
          title: 'Second Layer: Local DNS Shield (VPN)',
          subtitle: 'Blocks domains via local DNS NXDOMAIN even if Accessibility is OFF (off by default)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enable Local DNS Filtering VPN', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                subtitle: const Text(
                  'Routes DNS queries only (zero slowdown on normal traffic). Note: Android allows only one active VPN at a time.',
                  style: TextStyle(fontSize: 11.5),
                ),
                value: state.isDnsVpnEnabled,
                onChanged: (val) async {
                  if (!val) {
                    final ok = await authorizeProtectedSiteGuardAction(
                      context: context,
                      ref: ref,
                      actionTitle: 'disable DNS Shield',
                      includeDhikrChallenge: true,
                    );
                    if (!ok) return;
                  }
                  await notifier.setDnsVpnEnabled(val);
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 4. Impulsive-Edit Protection (PIN + 50-Dhikr)
        _sectionCard(
          isDark: isDark,
          title: 'Impulsive-Edit Protection',
          subtitle: 'Require PIN and/or 50 Dhikr to remove blocked domains or disable protections',
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('PIN Lock', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                subtitle: Text(
                  state.isPinEnabled ? '4-6 digit PIN active' : 'Tap to set a 4-6 digit PIN',
                  style: const TextStyle(fontSize: 11.5),
                ),
                value: state.isPinEnabled,
                onChanged: (enable) async {
                  if (enable) {
                    final pin = await showPinSetupDialog(context);
                    if (pin != null) {
                      await notifier.setPin(pin);
                    }
                  } else {
                    final ok = await authorizeProtectedSiteGuardAction(
                      context: context,
                      ref: ref,
                      actionTitle: 'disable PIN Lock',
                      includeDhikrChallenge: false,
                    );
                    if (ok) await notifier.clearPin();
                  }
                },
              ),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Require 50 Dhikr to Unblock', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                subtitle: const Text(
                  'Opens the Prayer & Dhikr Tasbih (50 count) before removing a domain or turning off DNS Shield',
                  style: TextStyle(fontSize: 11.5),
                ),
                value: state.requireDhikrForUnblock,
                onChanged: (val) async {
                  if (!val) {
                    final ok = await authorizeProtectedSiteGuardAction(
                      context: context,
                      ref: ref,
                      actionTitle: 'disable 50-Dhikr protection',
                      includeDhikrChallenge: true,
                    );
                    if (!ok) return;
                  }
                  await notifier.setRequireDhikrForUnblock(val);
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 5. Advanced Mode (WRITE_SECURE_SETTINGS via ADB)
        _sectionCard(
          isDark: isDark,
          title: 'Advanced Mode (ADB Auto Re-Enable)',
          subtitle: 'Automatically re-enables OperaGuardService if turned off',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    state.hasWriteSecureSettings
                        ? LucideIcons.checkCircle2
                        : LucideIcons.terminal,
                    size: 16,
                    color: state.hasWriteSecureSettings
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF59E0B),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    state.hasWriteSecureSettings
                        ? 'WRITE_SECURE_SETTINGS Granted'
                        : 'Permission Not Granted (ADB Required)',
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (state.hasWriteSecureSettings)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Auto Re-Enable Accessibility Service', style: TextStyle(fontSize: 13)),
                  value: state.advancedAutoReenable,
                  onChanged: (val) async {
                    if (!val) {
                      final ok = await authorizeProtectedSiteGuardAction(
                        context: context,
                        ref: ref,
                        actionTitle: 'disable Advanced Auto Re-Enable',
                        includeDhikrChallenge: true,
                      );
                      if (!ok) return;
                    }
                    await notifier.setAdvancedAutoReenable(val);
                  },
                )
              else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF09090B),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF27272A)),
                  ),
                  child: SelectableText(
                    adbCommand,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: Color(0xFF34D399),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: adbCommand));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('ADB command copied to clipboard')),
                    );
                  },
                  icon: const Icon(LucideIcons.copy, size: 14),
                  label: const Text('Copy ADB Command'),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 6. Diagnostics, Opera View IDs, Onboarding & Privacy
        _sectionCard(
          isDark: isDark,
          title: 'Configuration & Privacy',
          subtitle: 'Opera URL field IDs, setup wizard, and policy disclosure',
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(LucideIcons.code, size: 18),
                title: const Text('Configure Opera URL View IDs', style: TextStyle(fontSize: 13)),
                subtitle: Text('${state.urlFieldIds.length} configured IDs (+ regex fallback)', style: const TextStyle(fontSize: 11)),
                trailing: const Icon(LucideIcons.chevronRight, size: 16),
                onTap: () => _showUrlFieldIdsDialog(context, ref, state.urlFieldIds),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(LucideIcons.listChecks, size: 18),
                title: const Text('Re-open Setup Wizard & Checklist', style: TextStyle(fontSize: 13)),
                trailing: const Icon(LucideIcons.chevronRight, size: 16),
                onTap: () => notifier.reopenOnboarding(),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(LucideIcons.shieldQuestion, size: 18),
                title: const Text('Privacy Guarantee & Known Limitations', style: TextStyle(fontSize: 13)),
                trailing: const Icon(LucideIcons.chevronRight, size: 16),
                onTap: () => _showPrivacyAndLimitationsDialog(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _sectionCard({
    required bool isDark,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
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
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 11.5, color: Color(0xFFA1A1AA))),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
