class OffTimeGap {
  final DateTime from;
  final DateTime? to; // null means currently still disabled

  const OffTimeGap({required this.from, this.to});

  Duration get duration => (to ?? DateTime.now()).difference(from);
  bool get isOngoing => to == null;

  factory OffTimeGap.fromMap(Map<dynamic, dynamic> map) {
    final fromMs = (map['from'] as num?)?.toInt() ?? 0;
    final toMs = (map['to'] as num?)?.toInt() ?? 0;
    return OffTimeGap(
      from: DateTime.fromMillisecondsSinceEpoch(fromMs),
      to: toMs > 0 ? DateTime.fromMillisecondsSinceEpoch(toMs) : null,
    );
  }
}

class SiteGuardBlockEvent {
  final String domain;
  final DateTime timestamp;

  const SiteGuardBlockEvent({
    required this.domain,
    required this.timestamp,
  });
}

enum OverlayExitAction {
  back('back', 'Go Back'),
  home('home', 'Go to Home Screen');

  final String wireValue;
  final String label;

  const OverlayExitAction(this.wireValue, this.label);

  static OverlayExitAction fromWire(String? value) {
    return value == 'home' ? OverlayExitAction.home : OverlayExitAction.back;
  }
}

enum SiteGuardDiversionMode {
  overlayOnly(
    'overlay_only',
    'Custom Overlay Only',
    'Shows your custom message overlay with buttons to open Dhikr/Motivation or Go Back.',
  ),
  dhikr(
    'dhikr',
    'Auto-Open Dhikr & Prayer',
    'Covers Opera instantly, exits the page, and opens the Dhikr & Prayer screen.',
  ),
  motivation(
    'motivation',
    'Auto-Open PDF & Motivation',
    'Covers the browser instantly, exits the page, and opens the Motivation & PDF Reader.',
  ),
  customVideo(
    'custom_video',
    'Auto-Play Custom Video',
    'Covers the browser instantly, exits the page, and plays your custom local video or URL.',
  );

  final String wireValue;
  final String title;
  final String subtitle;

  const SiteGuardDiversionMode(this.wireValue, this.title, this.subtitle);

  static SiteGuardDiversionMode fromWire(String? value) {
    switch (value) {
      case 'dhikr':
        return SiteGuardDiversionMode.dhikr;
      case 'motivation':
        return SiteGuardDiversionMode.motivation;
      case 'custom_video':
        return SiteGuardDiversionMode.customVideo;
      default:
        return SiteGuardDiversionMode.overlayOnly;
    }
  }
}

class SiteGuardState {
  final bool isLoading;
  final bool isServiceEnabled;
  final bool hasNotificationPermission;
  final bool isBatteryOptimizationIgnored;
  final bool hasWriteSecureSettings;
  final bool advancedAutoReenable;
  final bool isDnsVpnEnabled;
  final bool onboardingCompleted;
  final bool isPinEnabled;
  final bool requireDhikrForUnblock;
  final List<String> blocklist;
  final String customMessage;
  final OverlayExitAction overlayAction;
  final SiteGuardDiversionMode diversionMode;
  final List<String> installedOperaPackages;
  final int blocksToday;
  final List<OffTimeGap> offHistory;
  final List<String> urlFieldIds;
  final String packageName;
  final String customVideoSource;
  final String customVideoLabel;
  final bool youtubeAutoKillEnabled;
  final SiteGuardBlockEvent? lastBlockEvent;

  const SiteGuardState({
    this.isLoading = true,
    this.isServiceEnabled = false,
    this.hasNotificationPermission = false,
    this.isBatteryOptimizationIgnored = false,
    this.hasWriteSecureSettings = false,
    this.advancedAutoReenable = false,
    this.isDnsVpnEnabled = false,
    this.onboardingCompleted = false,
    this.isPinEnabled = false,
    this.requireDhikrForUnblock = true,
    this.blocklist = const [],
    this.customMessage =
        'Stay focused. This website is blocked by SiteGuard to protect your time and peace of mind.',
    this.overlayAction = OverlayExitAction.back,
    this.diversionMode = SiteGuardDiversionMode.overlayOnly,
    this.installedOperaPackages = const [],
    this.blocksToday = 0,
    this.offHistory = const [],
    this.urlFieldIds = const [],
    this.packageName = 'com.hasif.fdserver.fdserver',
    this.customVideoSource = '',
    this.customVideoLabel = '',
    this.youtubeAutoKillEnabled = true,
    this.lastBlockEvent,
  });

  SiteGuardState copyWith({
    bool? isLoading,
    bool? isServiceEnabled,
    bool? hasNotificationPermission,
    bool? isBatteryOptimizationIgnored,
    bool? hasWriteSecureSettings,
    bool? advancedAutoReenable,
    bool? isDnsVpnEnabled,
    bool? onboardingCompleted,
    bool? isPinEnabled,
    bool? requireDhikrForUnblock,
    List<String>? blocklist,
    String? customMessage,
    OverlayExitAction? overlayAction,
    SiteGuardDiversionMode? diversionMode,
    List<String>? installedOperaPackages,
    int? blocksToday,
    List<OffTimeGap>? offHistory,
    List<String>? urlFieldIds,
    String? packageName,
    String? customVideoSource,
    String? customVideoLabel,
    bool? youtubeAutoKillEnabled,
    SiteGuardBlockEvent? lastBlockEvent,
  }) {
    return SiteGuardState(
      isLoading: isLoading ?? this.isLoading,
      isServiceEnabled: isServiceEnabled ?? this.isServiceEnabled,
      hasNotificationPermission:
          hasNotificationPermission ?? this.hasNotificationPermission,
      isBatteryOptimizationIgnored:
          isBatteryOptimizationIgnored ?? this.isBatteryOptimizationIgnored,
      hasWriteSecureSettings:
          hasWriteSecureSettings ?? this.hasWriteSecureSettings,
      advancedAutoReenable: advancedAutoReenable ?? this.advancedAutoReenable,
      isDnsVpnEnabled: isDnsVpnEnabled ?? this.isDnsVpnEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      isPinEnabled: isPinEnabled ?? this.isPinEnabled,
      requireDhikrForUnblock:
          requireDhikrForUnblock ?? this.requireDhikrForUnblock,
      blocklist: blocklist ?? this.blocklist,
      customMessage: customMessage ?? this.customMessage,
      overlayAction: overlayAction ?? this.overlayAction,
      diversionMode: diversionMode ?? this.diversionMode,
      installedOperaPackages:
          installedOperaPackages ?? this.installedOperaPackages,
      blocksToday: blocksToday ?? this.blocksToday,
      offHistory: offHistory ?? this.offHistory,
      urlFieldIds: urlFieldIds ?? this.urlFieldIds,
      packageName: packageName ?? this.packageName,
      customVideoSource: customVideoSource ?? this.customVideoSource,
      customVideoLabel: customVideoLabel ?? this.customVideoLabel,
      youtubeAutoKillEnabled:
          youtubeAutoKillEnabled ?? this.youtubeAutoKillEnabled,
      lastBlockEvent: lastBlockEvent ?? this.lastBlockEvent,
    );
  }
}
