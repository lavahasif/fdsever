import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../models/domain_validator.dart';
import '../providers/siteguard_providers.dart';
import '../widgets/pin_and_dhikr_gate.dart';
import '../../theme_studio/models/theme_studio_tokens.dart';

class SiteGuardBlocklistScreen extends ConsumerStatefulWidget {
  const SiteGuardBlocklistScreen({super.key});

  @override
  ConsumerState<SiteGuardBlocklistScreen> createState() =>
      _SiteGuardBlocklistScreenState();
}

class _SiteGuardBlocklistScreenState
    extends ConsumerState<SiteGuardBlocklistScreen> {
  final TextEditingController _addController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String? _inputError;
  String _searchQuery = '';

  @override
  void dispose() {
    _addController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleAddDomain() async {
    final raw = _addController.text.trim();
    final err = DomainValidator.validateUserInput(raw);
    if (err != null) {
      setState(() => _inputError = err);
      return;
    }

    final added = await ref.read(siteGuardProvider.notifier).addDomain(raw);
    if (!mounted) return;
    if (added) {
      _addController.clear();
      setState(() => _inputError = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Blocked ${DomainValidator.normalizeRule(raw)}')),
      );
    } else {
      setState(() => _inputError = 'Domain is already in your blocklist');
    }
  }

  Future<bool> _handleRemoveDomain(String domain) async {
    final authorized = await authorizeProtectedSiteGuardAction(
      context: context,
      ref: ref,
      actionTitle: 'remove $domain',
      includeDhikrChallenge: true,
    );
    if (!authorized || !mounted) return false;

    await ref.read(siteGuardProvider.notifier).removeDomain(domain);
    if (!mounted) return true;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed $domain'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            ref.read(siteGuardProvider.notifier).addDomain(domain);
          },
        ),
      ),
    );
    return true;
  }

  Future<void> _showImportExportDialog() async {
    final state = ref.read(siteGuardProvider);
    final importCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import / Export Blocklist', style: TextStyle(fontSize: 16)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Paste domains separated by new lines or commas (supports *.example.com):',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: importCtrl,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'reddit.com\n*.tiktok.com\nyoutube.com',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  final text = state.blocklist.join('\n');
                  Clipboard.setData(ClipboardData(text: text));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Copied ${state.blocklist.length} domains to clipboard',
                      ),
                    ),
                  );
                },
                icon: const Icon(LucideIcons.copy, size: 14),
                label: Text('Export Current List (${state.blocklist.length})'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () async {
              final count = await ref
                  .read(siteGuardProvider.notifier)
                  .importDomainsFromText(importCtrl.text);
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
              }
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Imported $count new domain(s)')),
                );
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );

    importCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(siteGuardProvider);
    final tokens = context.themeTokens;

    final filtered = state.blocklist.where((d) {
      if (_searchQuery.isEmpty) return true;
      return d.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(
            children: [
              // Add domain row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _addController,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleAddDomain(),
                      onChanged: (_) {
                        if (_inputError != null) {
                          setState(() => _inputError = null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Add domain (e.g. reddit.com or *.x.com)',
                        errorText: _inputError,
                        prefixIcon: const Icon(LucideIcons.globe, size: 18),
                        filled: true,
                        fillColor: tokens.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(tokens.radius),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _handleAddDomain,
                    child: const Text('Block'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Search + Import/Export
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: InputDecoration(
                        hintText: 'Search ${state.blocklist.length} blocked domains...',
                        prefixIcon: const Icon(LucideIcons.search, size: 16),
                        isDense: true,
                        filled: true,
                        fillColor: tokens.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(tokens.radius),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    tooltip: 'Import / Export',
                    icon: const Icon(LucideIcons.arrowUpDown, size: 18),
                    onPressed: _showImportExportDialog,
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      state.blocklist.isEmpty
                          ? 'No websites blocked yet.\nAdd a domain above (e.g. reddit.com or *.example.com).'
                          : 'No domains matching "$_searchQuery".',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: tokens.muted, fontSize: 13),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final domain = filtered[index];
                    return Dismissible(
                      key: ValueKey('siteguard_$domain'),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) => _handleRemoveDomain(domain),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDC2626),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(LucideIcons.trash2, color: Colors.white),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: tokens.surface,
                          borderRadius: BorderRadius.circular(tokens.radius),
                          border: Border.all(
                            color: tokens.border,
                            width: tokens.borderWidth,
                          ),
                        ),
                        child: ListTile(
                          leading: Icon(
                            domain.startsWith('*.')
                                ? LucideIcons.asterisk
                                : LucideIcons.shieldBan,
                            color: tokens.dangerColor,
                            size: 18,
                          ),
                          title: Text(
                            domain,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: tokens.fg,
                            ),
                          ),
                          subtitle: Text(
                            domain.startsWith('*.')
                                ? 'Blocks root & all subdomains'
                                : 'Blocks exact domain & subdomains',
                            style: TextStyle(fontSize: 11, color: tokens.muted),
                          ),
                          trailing: IconButton(
                            icon: Icon(LucideIcons.trash2, size: 17, color: tokens.dangerColor),
                            tooltip: 'Remove',
                            onPressed: () => _handleRemoveDomain(domain),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
