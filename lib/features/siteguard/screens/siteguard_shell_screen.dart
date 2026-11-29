import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../theme_studio/models/theme_studio_tokens.dart';
import '../providers/siteguard_providers.dart';
import 'siteguard_blocklist_screen.dart';
import 'siteguard_home_screen.dart';
import 'siteguard_message_editor_screen.dart';
import 'siteguard_onboarding_screen.dart';
import 'siteguard_settings_screen.dart';

/// Main SiteGuard host embedded in WorkspaceHubScreen.
/// Uses `WidgetsBindingObserver` so permissions & Accessibility status refresh automatically
/// whenever the user returns from Android Settings.
class SiteGuardShellScreen extends ConsumerStatefulWidget {
  const SiteGuardShellScreen({super.key});

  @override
  ConsumerState<SiteGuardShellScreen> createState() =>
      _SiteGuardShellScreenState();
}

class _SiteGuardShellScreenState extends ConsumerState<SiteGuardShellScreen>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(siteGuardProvider.notifier).refreshPermissionsAndStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(siteGuardProvider);
    final tokens = context.themeTokens;

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!state.onboardingCompleted) {
      return const SiteGuardOnboardingScreen();
    }

    return Column(
      children: [
        // Sub-navigation bar for SiteGuard tabs
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: tokens.surface,
            border: Border(
              bottom: BorderSide(
                color: tokens.border,
                width: tokens.borderWidth,
              ),
            ),
          ),
          child: Row(
            children: [
              _navTab(0, LucideIcons.shield, 'Home', tokens),
              const SizedBox(width: 6),
              _navTab(1, LucideIcons.globeLock, 'Blocklist', tokens),
              const SizedBox(width: 6),
              _navTab(2, LucideIcons.messageSquare, 'Message', tokens),
              const SizedBox(width: 6),
              _navTab(3, LucideIcons.settings, 'Settings', tokens),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              SiteGuardHomeScreen(
                onOpenBlocklist: () => setState(() => _selectedIndex = 1),
                onOpenSettings: () => setState(() => _selectedIndex = 3),
              ),
              const SiteGuardBlocklistScreen(),
              const SiteGuardMessageEditorScreen(),
              const SiteGuardSettingsScreen(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _navTab(int idx, IconData icon, String label, AppThemeTokens tokens) {
    final active = _selectedIndex == idx;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.radius),
        onTap: () => setState(() => _selectedIndex = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? tokens.surface2 : Colors.transparent,
            borderRadius: BorderRadius.circular(tokens.radius),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: active ? tokens.accent : tokens.muted,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: active ? tokens.fg : tokens.muted,
                    fontWeight: active ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
