import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../providers/siteguard_providers.dart';

class SiteGuardHomeScreen extends ConsumerWidget {
  final VoidCallback onOpenBlocklist;
  final VoidCallback onOpenSettings;

  const SiteGuardHomeScreen({
    super.key,
    required this.onOpenBlocklist,
    required this.onOpenSettings,
  });

  String _formatDuration(Duration d) {
    if (d.inMinutes < 1) return '${d.inSeconds}s';
    if (d.inHours < 1) return '${d.inMinutes}m';
    final hrs = d.inHours;
    final mins = d.inMinutes % 60;
    return '${hrs}h ${mins}m';
  }

  String _browserLabel(String pkg) {
    switch (pkg) {
      case 'com.opera.browser':
        return 'Opera';
      case 'com.opera.browser.beta':
        return 'Opera Beta';
      case 'com.opera.gx':
        return 'Opera GX';
      case 'com.opera.mini.native':
        return 'Opera Mini';
      case 'com.opera.mini.native.beta':
        return 'Opera Mini Beta';
      case 'com.android.chrome':
        return 'Chrome';
      case 'com.chrome.beta':
        return 'Chrome Beta';
      case 'com.chrome.dev':
        return 'Chrome Dev';
      case 'com.chrome.canary':
        return 'Chrome Canary';
      case 'com.sec.android.app.sbrowser':
        return 'Samsung Internet';
      case 'com.sec.android.app.sbrowser.beta':
        return 'Samsung Internet Beta';
      case 'org.mozilla.firefox':
        return 'Firefox';
      case 'org.mozilla.firefox_beta':
        return 'Firefox Beta';
      case 'org.mozilla.focus':
        return 'Firefox Focus';
      case 'com.brave.browser':
        return 'Brave';
      case 'com.microsoft.emmx':
        return 'Edge';
      case 'com.duckduckgo.mobile.android':
        return 'DuckDuckGo';
      case 'com.vivaldi.browser':
        return 'Vivaldi';
      case 'com.kiwibrowser.browser':
        return 'Kiwi';
      case 'com.yandex.browser':
        return 'Yandex';
      case 'com.UCMobile.intl':
        return 'UC Browser';
      case 'mark.via.gp':
        return 'Via';
      case 'com.mi.globalbrowser':
        return 'Mi Browser';
      case 'com.android.browser':
        return 'Android Browser';
      default:
        return pkg;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(siteGuardProvider);
    final channel = ref.read(siteGuardChannelProvider);
    final notifier = ref.read(siteGuardProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timeFmt = DateFormat('MMM d, HH:mm');

    return RefreshIndicator(
      onRefresh: () => notifier.refreshAll(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Big Status Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: state.isServiceEnabled
                    ? const [Color(0xFF065F46), Color(0xFF022C22)]
                    : const [Color(0xFF991B1B), Color(0xFF450A0A)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: state.isServiceEnabled
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      state.isServiceEnabled
                          ? LucideIcons.shieldCheck
                          : LucideIcons.shieldAlert,
                      color: Colors.white,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.isServiceEnabled
                                ? 'SiteGuard Active'
                                : 'SiteGuard Inactive',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            state.isServiceEnabled
                                ? 'Monitoring browsers for ${state.blocklist.length} blocked domains'
                                : 'Browser website blocking is currently OFF',
                            style: TextStyle(
                              color: state.isServiceEnabled
                                  ? const Color(0xFFA7F3D0)
                                  : const Color(0xFFFCA5A5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (!state.isServiceEnabled)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF991B1B),
                      ),
                      onPressed: () => channel.openAccessibilitySettings(),
                      icon: const Icon(LucideIcons.wrench, size: 16),
                      label: const Text(
                        'Fix Now — Enable Accessibility',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _heroPill(
                        LucideIcons.sparkles,
                        state.diversionMode.title,
                      ),
                      if (state.isDnsVpnEnabled)
                        _heroPill(LucideIcons.shield, 'DNS VPN Layer ON'),
                    ],
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Stats Row
          Row(
            children: [
              Expanded(
                child: _statCard(
                  isDark: isDark,
                  icon: LucideIcons.ban,
                  accent: const Color(0xFFEF4444),
                  label: 'Blocks Today',
                  value: '${state.blocksToday}',
                  subtitle: 'Count only • No URL history',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onOpenBlocklist,
                  child: _statCard(
                    isDark: isDark,
                    icon: LucideIcons.globeLock,
                    accent: const Color(0xFF10B981),
                    label: 'Blocked Domains',
                    value: '${state.blocklist.length}',
                    subtitle: 'Tap to manage list',
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Opera Installed Indicator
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
                    Icon(
                      state.installedOperaPackages.isNotEmpty
                          ? LucideIcons.checkCircle2
                          : LucideIcons.alertTriangle,
                      size: 16,
                      color: state.installedOperaPackages.isNotEmpty
                          ? const Color(0xFF10B981)
                          : const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Protected Browsers Detected',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (state.installedOperaPackages.isEmpty)
                  const Text(
                    'No supported browser detected yet. Supports Chrome, Opera, Samsung Internet, Firefox, Brave, Edge, DuckDuckGo, and more.',
                    style: TextStyle(fontSize: 12, color: Color(0xFFA1A1AA)),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: state.installedOperaPackages.map((pkg) {
                      return Chip(
                        avatar: const Icon(LucideIcons.globe, size: 14, color: Color(0xFF10B981)),
                        label: Text(_browserLabel(pkg), style: const TextStyle(fontSize: 11.5)),
                        visualDensity: VisualDensity.compact,
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Recent Off-Time Gaps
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
                    const Icon(LucideIcons.history, size: 16, color: Color(0xFFF59E0B)),
                    const SizedBox(width: 8),
                    const Text(
                      'Recent Off-Time Gaps',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: onOpenSettings,
                      child: const Text('Setup Guard', style: TextStyle(fontSize: 11.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (state.offHistory.isEmpty)
                  const Text(
                    'No protection downtime recorded. Great consistency!',
                    style: TextStyle(fontSize: 12, color: Color(0xFFA1A1AA)),
                  )
                else
                  ...state.offHistory.take(8).map((gap) {
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        gap.isOngoing
                            ? LucideIcons.alertCircle
                            : LucideIcons.clock,
                        size: 16,
                        color: gap.isOngoing
                            ? const Color(0xFFEF4444)
                            : const Color(0xFFF59E0B),
                      ),
                      title: Text(
                        gap.isOngoing
                            ? 'OFF since ${timeFmt.format(gap.from)}'
                            : '${timeFmt.format(gap.from)} → ${timeFmt.format(gap.to!)}',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                      ),
                      trailing: Text(
                        gap.isOngoing ? 'ONGOING' : _formatDuration(gap.duration),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: gap.isOngoing
                              ? const Color(0xFFEF4444)
                              : const Color(0xFFA1A1AA),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required bool isDark,
    required IconData icon,
    required Color accent,
    required String label,
    required String value,
    required String subtitle,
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
          Row(
            children: [
              Icon(icon, size: 15, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 11.5, color: Color(0xFFA1A1AA)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10.5, color: Color(0xFF71717A)),
          ),
        ],
      ),
    );
  }
}
