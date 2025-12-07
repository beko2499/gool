import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/goal.dart';
import '../../services/timer_service.dart';
import '../../services/app_blocker_service.dart';
import '../../providers/goal_provider.dart';
import 'widgets/timer_display.dart';
import 'widgets/blocked_apps_list.dart';

class FocusModeScreen extends StatefulWidget {
  final Goal goal;

  const FocusModeScreen({super.key, required this.goal});

  @override
  State<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends State<FocusModeScreen>
    with WidgetsBindingObserver {
  bool _isStarted = false;
  bool _hasPermissions = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-check permissions when app is resumed (user may have granted them)
      if (!_hasPermissions) {
        _checkPermissions();
      }
    } else if (state == AppLifecycleState.paused && _isStarted) {
      // User tried to leave the app during focus mode
      _showWarningDialog();
    }
  }

  Future<void> _checkPermissions() async {
    final blocker = context.read<AppBlockerService>();
    final hasPermissions = await blocker.hasRequiredPermissions();
    setState(() {
      _hasPermissions = hasPermissions;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_isStarted) {
          return await _showExitConfirmation() ?? false;
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.goal.title),
          automaticallyImplyLeading: !_isStarted,
        ),
        body: !_hasPermissions
            ? _buildPermissionRequest()
            : _buildFocusMode(),
      ),
    );
  }

  Widget _buildPermissionRequest() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.security,
              size: 100,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'الأذونات المطلوبة',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'لكي يعمل التطبيق بشكل صحيح، نحتاج إلى بعض الأذونات:',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _buildPermissionTile(
              Icons.bar_chart,
              'إحصائيات استخدام التطبيقات',
              'لمراقبة التطبيقات المفتوحة',
            ),
            const SizedBox(height: 12),
            _buildPermissionTile(
              Icons.layers,
              'الظهور فوق التطبيقات',
              'لعرض شاشة الحظر عند فتح تطبيق محظور',
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _requestPermissions,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              child: const Text('منح الأذونات'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionTile(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFocusMode() {
    return Consumer2<TimerService, AppBlockerService>(
      builder: (context, timerService, blockerService, _) {
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    TimerDisplay(
                      goal: widget.goal,
                      isRunning: _isStarted,
                    ),
                    const SizedBox(height: 48),
                    _buildGoalInfo(),
                    const SizedBox(height: 24),
                    BlockedAppsList(blockedApps: widget.goal.blockedApps),
                  ],
                ),
              ),
            ),
            _buildControls(),
          ],
        );
      },
    );
  }

  Widget _buildGoalInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.goal.category.icon,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.goal.category.arabicName,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.goal.durationMinutes} دقيقة تركيز',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (widget.goal.description.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                widget.goal.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!_isStarted)
              ElevatedButton(
                onPressed: _startFocusMode,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: Colors.green,
                ),
                child: const Text('ابدأ التركيز'),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _pauseTimer,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      child: const Text('إيقاف مؤقت'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _completeGoal,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        backgroundColor: Colors.green,
                      ),
                      child: const Text('أنجزت الهدف'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _requestPermissions() async {
    final blocker = context.read<AppBlockerService>();
    
    // Check if usage stats permission is granted
    final hasUsage = await blocker.hasUsageStatsPermission();
    if (!hasUsage) {
      await blocker.requestUsageStatsPermission();
      // Wait for user to return from settings
      return;
    }
    
    // Check if overlay permission is granted
    final hasOverlay = await blocker.hasOverlayPermission();
    if (!hasOverlay) {
      await blocker.requestOverlayPermission();
      // Wait for user to return from settings
      return;
    }
    
    // Both permissions granted
    await _checkPermissions();
  }

  void _startFocusMode() async {
    final timerService = context.read<TimerService>();
    final blockerService = context.read<AppBlockerService>();
    final goalProvider = context.read<GoalProvider>();

    // Start timer
    timerService.startTimer(widget.goal);

    // Start app blocking
    if (widget.goal.blockedApps.isNotEmpty) {
      final success = await blockerService.startBlocking(widget.goal.blockedApps);
      if (!success) {
        _showErrorDialog('فشل بدء نظام الحظر');
        return;
      }
    }

    // Update goal status
    await goalProvider.startGoal(widget.goal);

    setState(() {
      _isStarted = true;
    });
  }

  void _pauseTimer() {
    final timerService = context.read<TimerService>();
    timerService.pauseTimer();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إيقاف مؤقت'),
        content: const Text('تم إيقاف المؤقت مؤقتاً'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              timerService.resumeTimer();
            },
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
  }

  void _completeGoal() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الإنجاز'),
        content: const Text(
          'هل أنت متأكد من أنك أنجزت الهدف؟\n\nالكذب يضرّك فقط.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('نعم، أنجزته'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      final timerService = context.read<TimerService>();
      final blockerService = context.read<AppBlockerService>();
      final goalProvider = context.read<GoalProvider>();

      // Stop timer and blocker
      timerService.completeGoal();
      await blockerService.stopBlocking();

      // Update goal
      await goalProvider.completeGoal(widget.goal);

      if (mounted) {
        _showSuccessDialog();
      }
    }
  }

  Future<bool?> _showExitConfirmation() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الخروج من وضع التركيز؟'),
        content: const Text(
          'إذا خرجت الآن، سيتم احتساب الهدف كفشل.\n\nهل أنت متأكد؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('البقاء'),
          ),
          TextButton(
            onPressed: () async {
              final timerService = context.read<TimerService>();
              final blockerService = context.read<AppBlockerService>();
              final goalProvider = context.read<GoalProvider>();

              timerService.failGoal();
              await blockerService.stopBlocking();
              await goalProvider.failGoal(widget.goal);

              if (mounted) {
                Navigator.pop(context, true);
                Navigator.pop(context);
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('الخروج'),
          ),
        ],
      ),
    );
  }

  void _showWarningDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            SizedBox(width: 8),
            Text('تحذير!'),
          ],
        ),
        content: const Text(
          'حاولت مغادرة التطبيق أثناء وضع التركيز!\n\nالرجاء العودة للتطبيق.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.celebration,
              size: 80,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            Text(
              'أحسنت!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'لقد أنجزت هدفك بنجاح',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('رائع'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خطأ'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }
}
