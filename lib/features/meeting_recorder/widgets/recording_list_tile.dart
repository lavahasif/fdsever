import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import '../models/meeting_recording.dart';
import 'rename_dialog.dart';
import '../../theme_studio/models/theme_studio_tokens.dart';

class RecordingListTile extends StatelessWidget {
  final MeetingRecording recording;
  final bool isPlaying;
  final bool isSelectionMode;
  final bool isSelected;
  final bool isTrackActive;
  final int playbackPositionMs;
  final int playbackDurationMs;
  final ValueChanged<int>? onSeek;
  final VoidCallback? onStop;
  final VoidCallback onPlayToggle;
  final ValueChanged<String> onRename;
  final Function(String notes, String tags) onNotesSaved;
  final VoidCallback onDelete;
  final VoidCallback? onShare;
  final VoidCallback? onWhatsAppShare;
  final VoidCallback? onGeminiExtract;
  final VoidCallback? onGeminiChatShare;
  final VoidCallback? onConfigureGeminiKey;
  final VoidCallback? onToggleSelect;
  final VoidCallback? onLongPress;

  const RecordingListTile({
    super.key,
    required this.recording,
    required this.isPlaying,
    this.isTrackActive = false,
    this.playbackPositionMs = 0,
    this.playbackDurationMs = 0,
    this.onSeek,
    this.onStop,
    this.isSelectionMode = false,
    this.isSelected = false,
    required this.onPlayToggle,
    required this.onRename,
    required this.onNotesSaved,
    required this.onDelete,
    this.onShare,
    this.onWhatsAppShare,
    this.onGeminiExtract,
    this.onGeminiChatShare,
    this.onConfigureGeminiKey,
    this.onToggleSelect,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeTokens;
    return InkWell(
      onTap: () {
        if (isSelectionMode) {
          onToggleSelect?.call();
        } else {
          onPlayToggle();
        }
      },
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? tokens.accent.withValues(
                  alpha: tokens.isDarkSurface ? 0.14 : 0.08,
                )
              : tokens.surface,
          borderRadius: BorderRadius.circular(tokens.radius),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF38BDF8)
                : (isPlaying ? const Color(0xFF2563EB) : tokens.border),
            width: isSelected || isPlaying ? 1.5 : tokens.borderWidth,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Multi-select Checkbox (if selection mode is active)
                  if (isSelectionMode) ...[
                    GestureDetector(
                      onTap: onToggleSelect,
                      child: Container(
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF2563EB)
                              : tokens.bg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF38BDF8)
                                : const Color(0xFF3F3F46),
                            width: 1.5,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                LucideIcons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ] else ...[
                    // Play / Pause round button
                    GestureDetector(
                      onTap: onPlayToggle,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isPlaying
                              ? const Color(0xFF38BDF8)
                              : const Color(0xFF2563EB),
                          boxShadow: isPlaying
                              ? [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF38BDF8,
                                    ).withValues(alpha: 0.4),
                                    blurRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          isPlaying ? LucideIcons.pause : LucideIcons.play,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],

                  // Title and metadata
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                recording.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!isSelectionMode)
                              GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => RenameDialog(
                                      currentTitle: recording.title,
                                      onSaved: onRename,
                                    ),
                                  );
                                },
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Icon(
                                    LucideIcons.pencil,
                                    size: 14,
                                    color: Color(0xFF71717A),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              recording.formattedDate,
                              style: TextStyle(
                                color: tokens.muted,
                                fontSize: 12,
                              ),
                            ),
                            _buildTriggerBadge(recording.triggerLabel),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // More Popup Menu on top right
                  if (!isSelectionMode)
                    PopupMenuButton<String>(
                      icon: Icon(
                        LucideIcons.ellipsisVertical,
                        color: tokens.muted,
                        size: 16,
                      ),
                      color: tokens.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(tokens.radius),
                        side: BorderSide(color: tokens.border),
                      ),
                      onSelected: (val) {
                        if (val == 'play') {
                          onPlayToggle();
                        } else if (val == 'gemini_extract') {
                          onGeminiExtract?.call();
                        } else if (val == 'gemini_chat') {
                          onGeminiChatShare?.call();
                        } else if (val == 'gemini_key') {
                          onConfigureGeminiKey?.call();
                        } else if (val == 'share') {
                          onShare?.call();
                        } else if (val == 'whatsapp') {
                          onWhatsAppShare?.call();
                        } else if (val == 'rename') {
                          showDialog(
                            context: context,
                            builder: (_) => RenameDialog(
                              currentTitle: recording.title,
                              onSaved: onRename,
                            ),
                          );
                        } else if (val == 'notes') {
                          _showNotesDialog(context);
                        } else if (val == 'delete') {
                          _showDeleteConfirmation(context);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'play',
                          child: Row(
                            children: [
                              Icon(
                                isPlaying
                                    ? LucideIcons.pause
                                    : LucideIcons.play,
                                size: 15,
                                color: const Color(0xFF38BDF8),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isPlaying ? 'Pause' : 'Play Audio',
                                style: TextStyle(
                                  color: tokens.fg,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'gemini_extract',
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.sparkles,
                                size: 15,
                                color: Color(0xFFA855F7),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Extract with Gemini AI',
                                style: TextStyle(
                                  color: tokens.fg,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'gemini_chat',
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.messageSquareShare,
                                size: 15,
                                color: Color(0xFF38BDF8),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Share to Gemini Chat',
                                style: TextStyle(
                                  color: tokens.fg,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'gemini_key',
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.keyRound,
                                size: 15,
                                color: Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Gemini API Key',
                                style: TextStyle(
                                  color: tokens.fg,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(height: 1),
                        PopupMenuItem(
                          value: 'share',
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.share2,
                                size: 15,
                                color: Color(0xFF38BDF8),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Share Audio',
                                style: TextStyle(
                                  color: tokens.fg,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'whatsapp',
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.messageCircle,
                                size: 15,
                                color: Color(0xFF22C55E),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'WhatsApp Share',
                                style: TextStyle(
                                  color: tokens.fg,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'rename',
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.pencil,
                                size: 15,
                                color: tokens.fg,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Rename Title',
                                style: TextStyle(
                                  color: tokens.fg,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'notes',
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.fileText,
                                size: 15,
                                color: tokens.fg,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Notes & Tags',
                                style: TextStyle(
                                  color: tokens.fg,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.trash2,
                                size: 15,
                                color: Color(0xFFEF4444),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Delete',
                                style: TextStyle(
                                  color: Color(0xFFEF4444),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),

              const SizedBox(height: 8),
              // Badges row: Duration, File size, Quick Extract button
              Row(
                children: [
                  _buildInfoBadge(
                    LucideIcons.clock,
                    recording.formattedDuration,
                  ),
                  const SizedBox(width: 6),
                  _buildInfoBadge(
                    LucideIcons.hardDrive,
                    recording.formattedSize,
                  ),
                  if (recording.tags.isEmpty && !isSelectionMode) ...[
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: onGeminiExtract,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFA855F7,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(
                              0xFFA855F7,
                            ).withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.sparkles,
                              size: 10,
                              color: Color(0xFFA855F7),
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Extract Tags',
                              style: TextStyle(
                                color: Color(0xFFD8B4FE),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              // Compact Tag Pills directly tagged with voice
              if (recording.tags.isNotEmpty) ...[
                const SizedBox(height: 7),
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  children: recording.tags
                      .split(',')
                      .map((t) => t.trim())
                      .where((t) => t.isNotEmpty)
                      .map((t) => _buildTagPill(t))
                      .toList(),
                ),
              ],

              // Key discussion points & summary (pure native cards, no rich HTML)
              if (recording.notes.isNotEmpty) ...[
                const SizedBox(height: 7),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.bg,
                    borderRadius: BorderRadius.circular(tokens.radius),
                    border: Border.all(color: tokens.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            LucideIcons.sparkle,
                            size: 10,
                            color: Color(0xFFA855F7),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'KEY POINTS & TAKEAWAYS',
                            style: TextStyle(
                              color: Color(0xFFA855F7),
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        recording.notes,
                        style: TextStyle(
                          color: tokens.fg,
                          fontSize: 11.5,
                          height: 1.35,
                        ),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],

              // ── Inline Audio Player Scrubber (when track is active / playing) ──
              if (isTrackActive) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.surface2,
                    borderRadius: BorderRadius.circular(tokens.radius),
                    border: Border.all(
                      color: isPlaying
                          ? const Color(0xFF38BDF8).withValues(alpha: 0.4)
                          : tokens.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Controls row: Rewind -10s, Play/Pause Button, Forward +10s, Stop Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              LucideIcons.rotateCcw,
                              size: 16,
                              color: tokens.fg,
                            ),
                            tooltip: 'Rewind 10s',
                            onPressed: onSeek != null && playbackDurationMs > 0
                                ? () => onSeek!(
                                    (playbackPositionMs - 10000).clamp(
                                      0,
                                      playbackDurationMs,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isPlaying
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFF38BDF8),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            icon: Icon(
                              isPlaying ? LucideIcons.pause : LucideIcons.play,
                              size: 15,
                            ),
                            label: Text(
                              isPlaying ? 'Pause' : 'Play',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: onPlayToggle,
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              LucideIcons.rotateCw,
                              size: 16,
                              color: tokens.fg,
                            ),
                            tooltip: 'Forward 10s',
                            onPressed: onSeek != null && playbackDurationMs > 0
                                ? () => onSeek!(
                                    (playbackPositionMs + 10000).clamp(
                                      0,
                                      playbackDurationMs,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              LucideIcons.square,
                              size: 15,
                              color: Color(0xFFEF4444),
                            ),
                            tooltip: 'Stop',
                            onPressed: onStop,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),

                      // Slider scrubber
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 12,
                          ),
                          activeTrackColor: const Color(0xFF38BDF8),
                          inactiveTrackColor: tokens.border,
                          thumbColor: const Color(0xFF38BDF8),
                        ),
                        child: Slider(
                          value: playbackDurationMs > 0
                              ? (playbackPositionMs / playbackDurationMs).clamp(
                                  0.0,
                                  1.0,
                                )
                              : 0.0,
                          onChanged: onSeek != null && playbackDurationMs > 0
                              ? (val) {
                                  final targetMs = (val * playbackDurationMs)
                                      .toInt();
                                  onSeek!(targetMs);
                                }
                              : null,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatMs(playbackPositionMs),
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.muted,
                                fontFamily: 'monospace',
                              ),
                            ),
                            Text(
                              _formatMs(playbackDurationMs),
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.muted,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTriggerBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF2563EB).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: const Color(0xFF2563EB).withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF60A5FA),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String text) {
    return Builder(
      builder: (context) {
        final tokens = context.themeTokens;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
          decoration: BoxDecoration(
            color: tokens.surface2,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 11, color: tokens.muted),
              const SizedBox(width: 4),
              Text(
                text,
                style: TextStyle(
                  color: tokens.fg,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTagPill(String tag) {
    final clean = tag.startsWith('#') ? tag : '#$tag';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: const Color(0xFFA855F7).withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: const Color(0xFFA855F7).withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.tag, size: 9.5, color: Color(0xFFA855F7)),
          const SizedBox(width: 4),
          Text(
            clean,
            style: const TextStyle(
              color: Color(0xFFA855F7),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showNotesDialog(BuildContext context) {
    final notesCtrl = TextEditingController(text: recording.notes);
    final tagsCtrl = TextEditingController(text: recording.tags);

    final tokens = context.themeTokens;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
        ),
        title: Text(
          'Notes & Tags',
          style: TextStyle(color: tokens.fg, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: tagsCtrl,
              style: TextStyle(color: tokens.fg),
              decoration: InputDecoration(
                labelText: 'Tags (e.g. #strategy, #standup)',
                labelStyle: TextStyle(color: tokens.muted),
                filled: true,
                fillColor: tokens.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.radius),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              maxLines: 3,
              style: TextStyle(color: tokens.fg),
              decoration: InputDecoration(
                labelText: 'Meeting Notes / Highlights',
                labelStyle: TextStyle(color: tokens.muted),
                filled: true,
                fillColor: tokens.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.radius),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
            ),
            onPressed: () {
              onNotesSaved(notesCtrl.text.trim(), tagsCtrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    final tokens = context.themeTokens;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
        ),
        title: Text('Delete Recording?', style: TextStyle(color: tokens.fg)),
        content: Text(
          'This will permanently delete "${recording.title}" and its audio file from device storage.',
          style: TextStyle(color: tokens.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            onPressed: () {
              Navigator.pop(context);
              onDelete();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  static String _formatMs(int ms) {
    final totalSec = ms ~/ 1000;
    final mins = totalSec ~/ 60;
    final secs = totalSec % 60;
    return '${mins >= 10 ? mins : "0$mins"}:${secs >= 10 ? secs : "0$secs"}';
  }
}
