import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ConsumerWidget, ProviderScope, WidgetRef;
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'core/services/app_navigator.dart';
import 'core/services/apk_install_service.dart';
import 'core/services/crash_log_service.dart';
import 'core/services/file_transfer_service.dart';
import 'core/services/network_service.dart';
import 'core/services/power_service.dart';
import 'core/services/proxy_server_service.dart';
import 'core/services/reverse_proxy_service.dart';
import 'core/services/socket_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/vpn_diverter_service.dart';
import 'core/services/web_server_service.dart';
import 'core/services/whatsapp_service.dart';
import 'core/theme/app_theme.dart';

import 'features/apk_installer/providers/apk_installer_provider.dart';
import 'features/auto_trail/providers/auto_trail_provider.dart';
import 'features/call_recorder/providers/call_recorder_provider.dart';
import 'features/meeting_recorder/providers/meeting_recorder_provider.dart';
import 'features/meeting_recorder/providers/meeting_schedule_provider.dart';
import 'features/focus_guard/providers/focus_guard_provider.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/file_transfer/providers/file_transfer_provider.dart';
import 'features/network_scanner/providers/scanner_provider.dart';
import 'features/notes/providers/notes_provider.dart';
import 'features/proxy_server/providers/proxy_provider.dart';
import 'features/realtime/providers/realtime_provider.dart';
import 'features/server/screens/server_hub_screen.dart';
import 'features/settings/providers/settings_provider.dart';
import 'features/settings/screens/settings_screen.dart';
import 'features/theme_studio/models/theme_studio_tokens.dart';
import 'features/theme_studio/providers/theme_studio_provider.dart';
import 'features/theme_studio/widgets/atmosphere_texture_overlay.dart';
import 'features/sharing/screens/sharing_hub_screen.dart';
import 'features/tutorials/providers/tutorials_provider.dart';
import 'features/web_server/providers/web_server_provider.dart';
import 'features/whatsapp/providers/whatsapp_provider.dart';
import 'features/workspace/screens/workspace_hub_screen.dart';
import 'shared/widgets/app_header.dart';
import 'shared/widgets/responsive_sidebar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize CrashLogService to record any startup or runtime errors
  final crashLogService = CrashLogService();
  await crashLogService.init();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    crashLogService.recordFlutterError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    crashLogService.recordAsyncError(error, stack);
    return true; // Prevents app termination on unhandled async exceptions
  };

  final storageService = await StorageService.init();
  final powerService = PowerService();
  await powerService.init(
    initialKeepScreenOn: storageService.getKeepScreenOn(),
    initialKeepCpuAwake: storageService.getKeepCpuAwake(),
  );

  final networkService = NetworkService();
  final webServerService = WebServerService();
  final whatsappService = WhatsAppService();
  final socketService = SocketService();
  final fileTransferService = FileTransferService();
  final apkInstallService = ApkInstallService();
  final proxyServerService = ProxyServerService();
  final reverseProxyService = ReverseProxyService();
  final vpnDiverterService = VpnDiverterService();

  // Wire APK install service into HTTP and WebSocket servers
  webServerService.apkInstallService = apkInstallService;
  socketService.apkInstallService = apkInstallService;

  runApp(
    ProviderScope(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<CrashLogService>.value(value: crashLogService),
          Provider<StorageService>.value(value: storageService),
          Provider<ApkInstallService>.value(value: apkInstallService),
          Provider<PowerService>.value(value: powerService),
          Provider<VpnDiverterService>.value(value: vpnDiverterService),
          ChangeNotifierProvider(
            create: (_) => SettingsProvider(storageService, powerService),
          ),
          ChangeNotifierProvider(create: (_) => NotesProvider(storageService)),
          ChangeNotifierProvider(
            create: (_) => TutorialsProvider(storageService),
          ),
          ChangeNotifierProvider(
            create: (ctx) => WebServerProvider(
              webServerService,
              ctx.read<NotesProvider>(),
              networkService,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => ScannerProvider(networkService),
          ),
          ChangeNotifierProvider(
            create: (_) => WhatsAppProvider(whatsappService, storageService),
          ),
          ChangeNotifierProvider(
            create: (_) => RealtimeProvider(socketService),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                FileTransferProvider(fileTransferService, storageService),
          ),
          ChangeNotifierProvider(
            create: (_) => ApkInstallerProvider(
              apkInstallService,
              networkService,
              powerService,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => ProxyServerProvider(
              proxyServerService,
              networkService,
              reverseProxyService,
              powerService,
              vpnDiverterService,
            ),
          ),
          ChangeNotifierProvider(create: (_) => AutoTrailProvider()),
          ChangeNotifierProvider(create: (_) => FocusGuardProvider()),
          ChangeNotifierProvider(create: (_) => CallRecorderProvider()),
          ChangeNotifierProvider(create: (_) => MeetingRecorderProvider()),
          ChangeNotifierProvider(create: (_) => MeetingScheduleProvider()),
        ],
        child: const FDServerApp(),
      ),
    ),
  );
}

class FDServerApp extends ConsumerWidget {
  const FDServerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studioConfig = ref.watch(themeStudioProvider);
    final studioShadTheme = AppTheme.fromStudio(studioConfig);
    final studioMaterialTheme = AppTheme.materialFromStudio(studioConfig);

    return ShadApp(
      navigatorKey: appNavigatorKey,
      title: 'FDServer',
      debugShowCheckedModeBanner: false,
      themeMode: studioConfig.brightness == Brightness.light
          ? ThemeMode.light
          : ThemeMode.dark,
      theme: studioShadTheme,
      darkTheme: studioShadTheme,
      materialThemeBuilder: (context, theme) => studioMaterialTheme,
      builder: (context, child) {
        return ScaffoldMessenger(
          child: AtmosphereTextureOverlay(
            texture: studioConfig.texture,
            brightness: studioConfig.brightness,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: const MainNavigationShell(),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  // 0: Hub (Dashboard)
  // 1: Server & Network
  // 2: Sharing & Transfer
  // 3: Workspace & Notes
  // 4: Settings
  int _selectedPillar = 0;

  // Sub-indices for hubs
  int _serverSubIndex = 0;
  int _sharingSubIndex = 0;
  int _workspaceSubIndex = 0;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _onNavigate(int pillarIndex, [int? subIndex]) {
    setState(() {
      _selectedPillar = pillarIndex;
      if (pillarIndex == 1 && subIndex != null) {
        _serverSubIndex = subIndex;
      } else if (pillarIndex == 2 && subIndex != null) {
        _sharingSubIndex = subIndex;
      } else if (pillarIndex == 3 && subIndex != null) {
        _workspaceSubIndex = subIndex;
      }
    });
  }

  int get _currentSubIndex {
    switch (_selectedPillar) {
      case 1:
        return _serverSubIndex;
      case 2:
        return _sharingSubIndex;
      case 3:
        return _workspaceSubIndex;
      default:
        return 0;
    }
  }

  Widget _buildBody() {
    switch (_selectedPillar) {
      case 0:
        return DashboardScreen(onNavigate: _onNavigate);
      case 1:
        return ServerHubScreen(
          key: ValueKey('server_$_serverSubIndex'),
          initialSubIndex: _serverSubIndex,
        );
      case 2:
        return SharingHubScreen(
          key: ValueKey('sharing_$_sharingSubIndex'),
          initialSubIndex: _sharingSubIndex,
        );
      case 3:
        return WorkspaceHubScreen(
          key: ValueKey('workspace_$_workspaceSubIndex'),
          initialSubIndex: _workspaceSubIndex,
        );
      case 4:
        return const SettingsScreen();
      default:
        return DashboardScreen(onNavigate: _onNavigate);
    }
  }

  int get _bottomNavIndex {
    if (_selectedPillar == 0) return 0;
    if (_selectedPillar == 1 && _serverSubIndex == 1) return 1; // Diverter
    if (_selectedPillar == 1) return 2; // Server
    if (_selectedPillar == 2) return 3; // Transfer
    if (_selectedPillar == 3) return 4; // Workspace
    if (_selectedPillar == 4) return 5; // Settings
    return 0;
  }

  void _onBottomNavSelected(int index) {
    switch (index) {
      case 0:
        _onNavigate(0);
        break;
      case 1:
        _onNavigate(1, 1);
        break;
      case 2:
        _onNavigate(1, _serverSubIndex == 1 ? 0 : _serverSubIndex);
        break;
      case 3:
        _onNavigate(2);
        break;
      case 4:
        _onNavigate(3);
        break;
      case 5:
        _onNavigate(4);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeTokens;
    final proxy = context.watch<ProxyServerProvider>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktopOrTablet = constraints.maxWidth >= 768;

        return Scaffold(
          key: _scaffoldKey,
          drawer: isDesktopOrTablet
              ? null
              : Drawer(
                  backgroundColor: tokens.surface,
                  child: SafeArea(
                    child: ResponsiveSidebar(
                      width: double.infinity,
                      selectedPillarIndex: _selectedPillar,
                      selectedSubIndex: _currentSubIndex,
                      onDestinationSelected: (pillar, [sub]) {
                        _onNavigate(pillar, sub);
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ),
          backgroundColor: tokens.bg,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                AppHeader(
                  onMenuPressed: isDesktopOrTablet
                      ? null
                      : () => _scaffoldKey.currentState?.openDrawer(),
                  onSettingsPressed: () => _onNavigate(4),
                ),
                Expanded(
                  child: Row(
                    children: [
                      if (isDesktopOrTablet)
                        ResponsiveSidebar(
                          selectedPillarIndex: _selectedPillar,
                          selectedSubIndex: _currentSubIndex,
                          onDestinationSelected: _onNavigate,
                        ),
                      Expanded(
                        child: Container(
                          color: tokens.bg,
                          child: _buildBody(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: isDesktopOrTablet
              ? null
              : NavigationBar(
                  selectedIndex: _bottomNavIndex,
                  onDestinationSelected: _onBottomNavSelected,
                  destinations: [
                    const NavigationDestination(
                      key: Key('bottom_nav_hub'),
                      icon: Icon(LucideIcons.layoutDashboard),
                      label: 'Hub',
                    ),
                    NavigationDestination(
                      key: const Key('bottom_nav_diverter'),
                      icon: proxy.isDiverterRunning
                          ? const Badge(
                              backgroundColor: Color(0xFF10B981),
                              smallSize: 8,
                              child: Icon(LucideIcons.route),
                            )
                          : const Icon(LucideIcons.route),
                      label: 'Diverter',
                    ),
                    const NavigationDestination(
                      key: Key('bottom_nav_server'),
                      icon: Icon(LucideIcons.globe),
                      label: 'Server',
                    ),
                    const NavigationDestination(
                      key: Key('bottom_nav_transfer'),
                      icon: Icon(LucideIcons.uploadCloud),
                      label: 'Transfer',
                    ),
                    const NavigationDestination(
                      key: Key('bottom_nav_workspace'),
                      icon: Icon(LucideIcons.notebookPen),
                      label: 'Workspace',
                    ),
                    const NavigationDestination(
                      key: Key('bottom_nav_settings'),
                      icon: Icon(LucideIcons.settings),
                      label: 'Settings',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
