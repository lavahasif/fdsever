import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../../../core/services/crash_log_service.dart';
import '../../diagnostics/screens/crash_logs_screen.dart';
import '../../theme_studio/models/theme_studio_tokens.dart';
import '../../theme_studio/providers/theme_studio_provider.dart';
import '../../theme_studio/screens/theme_studio_screen.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _ipController;
  late final TextEditingController _portController;
  late final TextEditingController _timeoutController;
  late final TextEditingController _timeout2Controller;

  @override
  void initState() {
    super.initState();
    final provider = context.read<SettingsProvider>();
    _ipController = TextEditingController(text: provider.favIp);
    _portController = TextEditingController(text: provider.favPort);
    _timeoutController = TextEditingController(
      text: provider.timeoutMs.toString(),
    );
    _timeout2Controller = TextEditingController(
      text: provider.timeout2Ms.toString(),
    );
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    _timeoutController.dispose();
    _timeout2Controller.dispose();
    super.dispose();
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Application Settings',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            'Configure network defaults, timeouts, and visual theme.',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),

          const SizedBox(height: 20),

          // Network defaults
          ShadCard(
            title: const Text('Default Network Parameters'),
            description: const Text(
              'Pre-filled IP and port values used across modules.',
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 400;
                      if (isWide) {
                        return Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Favorite IP'),
                                  ShadInput(
                                    controller: _ipController,
                                    placeholder: const Text('192.168.1.10'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Default Port'),
                                  ShadInput(
                                    controller: _portController,
                                    placeholder: const Text('8069'),
                                    keyboardType: TextInputType.number,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Favorite IP'),
                          ShadInput(
                            controller: _ipController,
                            placeholder: const Text('192.168.1.10'),
                          ),
                          const SizedBox(height: 10),
                          _label('Default Port'),
                          ShadInput(
                            controller: _portController,
                            placeholder: const Text('8069'),
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 400;
                      if (isWide) {
                        return Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Probe Timeout (ms)'),
                                  ShadInput(
                                    controller: _timeoutController,
                                    placeholder: const Text('5000'),
                                    keyboardType: TextInputType.number,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Secondary Timeout (ms)'),
                                  ShadInput(
                                    controller: _timeout2Controller,
                                    placeholder: const Text('5000'),
                                    keyboardType: TextInputType.number,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Probe Timeout (ms)'),
                          ShadInput(
                            controller: _timeoutController,
                            placeholder: const Text('5000'),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 10),
                          _label('Secondary Timeout (ms)'),
                          ShadInput(
                            controller: _timeout2Controller,
                            placeholder: const Text('5000'),
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 18),
                  ShadButton(
                    onPressed: () {
                      settingsProvider.saveSettings(
                        favPort: _portController.text,
                        favIp: _ipController.text,
                        timeoutMs: _timeoutController.text,
                        timeout2Ms: _timeout2Controller.text,
                      );
                      ShadToaster.of(context).show(
                        const ShadToast(
                          title: Text('Settings Saved'),
                          description: Text(
                            'Network configuration updated successfully',
                          ),
                        ),
                      );
                    },
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.save, size: 15),
                        SizedBox(width: 8),
                        Text('Save Preferences'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Background Execution & Battery Optimization Card
          ShadCard(
            title: const Text('Background Execution & Battery Optimization'),
            description: const Text(
              'Prevent Auto Installer, Proxy Server, and local servers from stopping when the screen turns off.',
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Battery Optimization Status Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: settingsProvider.isIgnoringBattery
                          ? const Color(0xFF10B981).withValues(alpha: 0.1)
                          : const Color(0xFFF59E0B).withValues(alpha: 0.1),
                      border: Border.all(
                        color: settingsProvider.isIgnoringBattery
                            ? const Color(0xFF10B981).withValues(alpha: 0.4)
                            : const Color(0xFFF59E0B).withValues(alpha: 0.4),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              settingsProvider.isIgnoringBattery
                                  ? LucideIcons.shieldCheck
                                  : LucideIcons.triangleAlert,
                              color: settingsProvider.isIgnoringBattery
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFF59E0B),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                settingsProvider.isIgnoringBattery
                                    ? 'Battery Optimization: Unrestricted'
                                    : 'Battery Optimization: Restricted (Active)',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: settingsProvider.isIgnoringBattery
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFF59E0B),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          settingsProvider.isIgnoringBattery
                              ? 'FDServer has unrestricted power rights. Android will NOT sleep CPU or close sockets when the screen is off.'
                              : 'Android battery optimization is currently active. Android will suspend sockets, downloads, and proxy tunnels when the screen dies.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        if (!settingsProvider.isIgnoringBattery) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              ShadButton(
                                size: ShadButtonSize.sm,
                                onPressed: () async {
                                  await settingsProvider
                                      .requestDisableBatteryOptimization();
                                },
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(LucideIcons.batteryCharging, size: 14),
                                    SizedBox(width: 6),
                                    Text('Remove Battery Optimization'),
                                  ],
                                ),
                              ),
                              ShadButton.outline(
                                size: ShadButtonSize.sm,
                                onPressed: () {
                                  settingsProvider.openBatterySettings();
                                },
                                child: const Text('Open System Settings'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Keep Screen Awake Switch
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Keep Screen Awake',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Prevents the display from sleeping or turning off while using FDServer.',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: settingsProvider.keepScreenOn,
                        onChanged: (val) =>
                            settingsProvider.toggleKeepScreenOn(val),
                      ),
                    ],
                  ),

                  const Divider(height: 24),

                  // Keep CPU Awake Switch (WakeLock)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                const Text(
                                  'Continuous CPU Wake Lock',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                if (settingsProvider.isWakeLockHeld)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF10B981,
                                      ).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'ACTIVE',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF10B981),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Keeps CPU running in background so Auto Installer and Proxy never pause even if the screen turns off.',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: settingsProvider.keepCpuAwake,
                        onChanged: (val) =>
                            settingsProvider.toggleKeepCpuAwake(val),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Theme Studio Launcher Card
          ShadCard(
            title: const Text('Theme Studio'),
            description: const Text(
              '5 curated aesthetic presets, 8 semantic color tokens, font pairings, surface textures & JSON export/import.',
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: ShadButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ThemeStudioScreen(),
                    ),
                  );
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.palette, size: 15),
                    SizedBox(width: 8),
                    Text('Open Theme Studio'),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Theme Card
          Builder(
            builder: (context) {
              final studioConfig = ref.watch(themeStudioProvider);
              final studioNotifier = ref.read(themeStudioProvider.notifier);
              final currentMode = studioConfig.brightness == Brightness.light
                  ? ThemeMode.light
                  : ThemeMode.dark;
              return ShadCard(
                title: const Text('Visual Appearance'),
                description: Text('Active Theme: ${studioConfig.name}'),
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _themeOption(
                        title: 'System',
                        icon: LucideIcons.laptop,
                        mode: ThemeMode.system,
                        current: settingsProvider.themeMode,
                        onTap: () {
                          settingsProvider.setThemeMode(ThemeMode.system);
                          studioNotifier.setBrightness(
                            MediaQuery.platformBrightnessOf(context),
                          );
                        },
                      ),
                      _themeOption(
                        title: 'Light',
                        icon: LucideIcons.sun,
                        mode: ThemeMode.light,
                        current: currentMode,
                        onTap: () {
                          settingsProvider.setThemeMode(ThemeMode.light);
                          studioNotifier.setBrightness(Brightness.light);
                        },
                      ),
                      _themeOption(
                        title: 'Dark',
                        icon: LucideIcons.moon,
                        mode: ThemeMode.dark,
                        current: currentMode,
                        onTap: () {
                          settingsProvider.setThemeMode(ThemeMode.dark);
                          studioNotifier.setBrightness(Brightness.dark);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 22),

          // Crash Logs & AI Diagnostics Card
          ListenableBuilder(
            listenable: CrashLogService(),
            builder: (context, _) {
              final crashService = CrashLogService();
              final count = crashService.logs.length;

              return ShadCard(
                title: Row(
                  children: [
                    const Icon(
                      LucideIcons.fileWarning,
                      size: 18,
                      color: Color(0xFFEF4444),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'App Diagnostics & Crash Logs',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (count > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withAlpha(30),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.withAlpha(60)),
                        ),
                        child: Text(
                          '$count Recorded',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                description: const Text(
                  'Records any crash, exception, or platform failure with full stack traces and activity breadcrumbs ready to copy into AI for instant diagnosis.',
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const CrashLogsScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(LucideIcons.eye, size: 16),
                              label: Text('Open Crash Viewer ($count)'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF4F46E5),
                              ),
                              onPressed: () {
                                final prompt = crashService
                                    .generateFullDiagnosticsAiPrompt();
                                Clipboard.setData(ClipboardData(text: prompt));
                                if (!context.mounted) return;
                                ScaffoldMessenger.maybeOf(
                                  context,
                                )?.showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Copied full AI Diagnostic report to clipboard! Ready to paste into AI.',
                                    ),
                                    backgroundColor: Color(0xFF18181B),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              icon: const Icon(LucideIcons.copy, size: 16),
                              label: const Text('Copy for AI'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 22),

          // About Card
          ShadCard(
            title: const Text('About FDServer'),
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FDServer Suite 5.0.0',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Flutter 3.44 + Shadcn UI. Local web server, port scanner, WhatsApp direct, socket hub, and file transfer.',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ShadBadge.outline(child: const Text('Flutter 3.44')),
                      ShadBadge.outline(child: const Text('Dart 3.12')),
                      ShadBadge.outline(child: const Text('Shadcn UI 0.57')),
                      ShadBadge.outline(child: const Text('Shelf HTTP 1.4')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeOption({
    required String title,
    required IconData icon,
    required ThemeMode mode,
    required ThemeMode current,
    required VoidCallback onTap,
  }) {
    final isSelected = mode == current;
    final tokens = context.themeTokens;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? tokens.accent : tokens.border,
            width: isSelected ? 2 : tokens.borderWidth,
          ),
          borderRadius: BorderRadius.circular(tokens.radius),
          color: isSelected
              ? tokens.accent.withValues(alpha: 0.08)
              : Colors.transparent,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.blue : Colors.grey),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.blue : null,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
