import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/app_info.dart';

class AppBlockerService extends ChangeNotifier {
  static const platform = MethodChannel('com.ahdafi.goals_app/blocker');

  bool _isBlocking = false;
  List<String> _blockedApps = [];
  Timer? _monitorTimer;

  bool get isBlocking => _isBlocking;
  List<String> get blockedApps => _blockedApps;

  // Initialize Service
  Future<void> init() async {
    try {
      // Setup method call handler for callbacks from native code
      platform.setMethodCallHandler(_handleMethodCall);
    } catch (e) {
      debugPrint('Error initializing app blocker: $e');
    }
  }

  // Handle method calls from native code
  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onAppOpened':
        final String packageName = call.arguments as String;
        _onAppOpened(packageName);
        break;
      case 'onBlockerStopped':
        _onBlockerStopped();
        break;
      default:
        throw MissingPluginException('Not implemented: ${call.method}');
    }
  }

  // Check if required permissions are granted
  Future<bool> hasRequiredPermissions() async {
    try {
      final bool hasUsageAccess = await hasUsageStatsPermission();
      final bool hasOverlay = await hasOverlayPermission();

      return hasUsageAccess && hasOverlay;
    } catch (e) {
      debugPrint('Error checking permissions: $e');
      return false;
    }
  }

  // Check if usage stats permission is granted
  Future<bool> hasUsageStatsPermission() async {
    try {
      final bool hasUsage = await platform.invokeMethod('hasUsageStatsPermission');
      return hasUsage;
    } catch (e) {
      debugPrint('Error checking usage stats permission: $e');
      return false;
    }
  }

  // Check if overlay permission is granted
  Future<bool> hasOverlayPermission() async {
    try {
      final bool hasOverlay = await platform.invokeMethod('hasOverlayPermission');
      return hasOverlay;
    } catch (e) {
      debugPrint('Error checking overlay permission: $e');
      return false;
    }
  }

  // Request Usage Stats Permission
  Future<void> requestUsageStatsPermission() async {
    try {
      await platform.invokeMethod('requestUsageStatsPermission');
    } catch (e) {
      debugPrint('Error requesting usage stats permission: $e');
    }
  }

  // Request Overlay Permission
  Future<void> requestOverlayPermission() async {
    try {
      await platform.invokeMethod('requestOverlayPermission');
    } catch (e) {
      debugPrint('Error requesting overlay permission: $e');
    }
  }

  // Get Installed Apps
  Future<List<AppInfo>> getInstalledApps() async {
    try {
      final List<dynamic> apps =
          await platform.invokeMethod('getInstalledApps');

      return apps.map((app) {
        return AppInfo(
          packageName: app['packageName'],
          appName: app['appName'],
          icon: app['icon'],
        );
      }).toList();
    } catch (e) {
      debugPrint('Error getting installed apps: $e');
      return [];
    }
  }

  // Start Blocking
  Future<bool> startBlocking(List<String> appsToBlock) async {
    try {
      if (appsToBlock.isEmpty) {
        debugPrint('No apps to block');
        return false;
      }

      final bool hasPermissions = await hasRequiredPermissions();
      if (!hasPermissions) {
        debugPrint('Missing required permissions');
        return false;
      }

      _blockedApps = appsToBlock;
      final bool success = await platform.invokeMethod(
        'startBlocking',
        {'blockedApps': appsToBlock},
      );

      if (success) {
        _isBlocking = true;
        _startMonitoring();
        notifyListeners();
      }

      return success;
    } catch (e) {
      debugPrint('Error starting blocker: $e');
      return false;
    }
  }

  // Stop Blocking
  Future<void> stopBlocking() async {
    try {
      await platform.invokeMethod('stopBlocking');
      _isBlocking = false;
      _blockedApps.clear();
      _stopMonitoring();
      notifyListeners();
    } catch (e) {
      debugPrint('Error stopping blocker: $e');
    }
  }

  // Start monitoring (check every second if blocked app is opened)
  void _startMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _checkForegroundApp();
    });
  }

  // Stop monitoring
  void _stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }

  // Check if a blocked app is in foreground
  Future<void> _checkForegroundApp() async {
    try {
      final String? currentApp =
          await platform.invokeMethod('getForegroundApp');

      if (currentApp != null && _blockedApps.contains(currentApp)) {
        _showBlockScreen(currentApp);
      }
    } catch (e) {
      debugPrint('Error checking foreground app: $e');
    }
  }

  // Show block screen overlay
  Future<void> _showBlockScreen(String packageName) async {
    try {
      await platform.invokeMethod('showBlockScreen', {
        'packageName': packageName,
        'appName': _getAppName(packageName),
      });
    } catch (e) {
      debugPrint('Error showing block screen: $e');
    }
  }

  // Get app name from package name
  String _getAppName(String packageName) {
    return DistractingApp.getArabicName(packageName);
  }

  // Callback when blocked app is opened
  void _onAppOpened(String packageName) {
    debugPrint('Blocked app opened: $packageName');
    notifyListeners();
  }

  // Callback when blocker is stopped externally
  void _onBlockerStopped() {
    _isBlocking = false;
    _blockedApps.clear();
    _stopMonitoring();
    notifyListeners();
  }

  // Check if app is blocked
  bool isAppBlocked(String packageName) {
    return _blockedApps.contains(packageName);
  }

  @override
  void dispose() {
    _stopMonitoring();
    super.dispose();
  }
}
