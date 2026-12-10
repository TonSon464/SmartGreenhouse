import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/app_strings.dart';
import '../models/greenhouse_state.dart';
import '../services/api_service.dart';
import '../widgets/control_switch.dart';
import '../widgets/language_button.dart';
import '../widgets/metric_card.dart';
import '../widgets/setup_steps.dart';
import 'device_scan_screen.dart';
import 'setup_screen.dart';

class DashboardScreen extends StatefulWidget {
  final bool demo;

  const DashboardScreen({super.key, this.demo = false});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _api = ApiService();
  Timer? _timer;
  GreenhouseState? _state;
  bool _busy = false;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    if (widget.demo) {
      _state = GreenhouseState.demo();
      return;
    }
    _refresh();
    _timer = Timer.periodic(AppConstants.pollInterval, (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _api.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (widget.demo) return;
    try {
      final state = await _api.fetchStatus();
      if (!mounted) return;
      setState(() {
        _state = state;
        _offline = false;
      });
    } catch (_) {
      if (!mounted) return;
      final current = _state;
      if (current == null) {
        setState(() => _offline = true);
        return;
      }
      setState(() {
        _offline = true;
        _state = GreenhouseState(
          online: false,
          mode: current.mode,
          ip: current.ip,
          uptime: current.uptime,
          sensors: current.sensors,
          actuators: current.actuators,
        );
      });
    }
  }

  Future<void> _command(Future<GreenhouseState> Function() action) async {
    setState(() => _busy = true);
    try {
      final state = await action();
      if (mounted) setState(() => _state = state);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Command failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _previewCard(ThemeData theme) {
    final s = AppStrings.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: ListTile(
        leading: const Icon(Icons.visibility_outlined),
        title: Text(s.previewMode),
        subtitle: Text(s.previewBody),
        trailing: TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const DeviceScanScreen()),
          ),
          child: Text(s.connect),
        ),
      ),
    );
  }

  Widget _offlineCard(ThemeData theme) {
    final s = AppStrings.of(context);
    return Card(
      color: theme.colorScheme.errorContainer,
      child: ListTile(
        leading: Icon(
          Icons.cloud_off,
          color: theme.colorScheme.onErrorContainer,
        ),
        title: Text(s.offlineLastKnown),
        trailing: TextButton(onPressed: _refresh, child: Text(s.retry)),
      ),
    );
  }

  Widget _offlineBody(ThemeData theme) {
    final s = AppStrings.of(context);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 24),
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: theme.colorScheme.errorContainer,
              child: Icon(
                Icons.cloud_off,
                size: 44,
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            s.boardNotConnected,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            s.boardNotConnectedBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            label: Text(s.tryAgain),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const DeviceScanScreen()),
            ),
            icon: const Icon(Icons.search),
            label: Text(s.findMyDevice),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.setupSteps, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  const SetupSteps(dense: true),
                  const SizedBox(height: 8),
                  const Divider(),
                  const PairingHelp(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.demo ? s.dashboardPreview : s.appName),
        actions: [
          const LanguageButton(),
          IconButton(
            tooltip: s.connectionSetup,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SetupScreen()),
              );
            },
            icon: const Icon(Icons.settings),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: (_state?.online ?? false)
                        ? Colors.green
                        : Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text((_state?.online ?? false) ? s.online : s.offline),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: widget.demo
          ? null
          : FloatingActionButton(
              onPressed: _refresh,
              child: const Icon(Icons.refresh),
            ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // Phone portrait: 2 columns. Landscape phone / tablet / split
          // window: 3. Wide PC window: all four sensors in one row.
          final sensorCols = width >= 1024 ? 4 : (width >= 600 ? 3 : 2);
          // On wide screens the controls and automation cards sit side by
          // side instead of stacking.
          final sideBySide = width >= 900;

          Widget centered(Widget child, double maxWidth) {
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: child,
              ),
            );
          }

          final state = _state;
          if (state == null) {
            return _offline
                ? centered(_offlineBody(theme), 640)
                : const Center(child: CircularProgressIndicator());
          }
          final online = state.online;

          final controlsCard = Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ControlSwitch(
                  icon: Icons.local_drink,
                  title: s.waterPump,
                  subtitle: state.actuators.pump ? s.running : s.idle,
                  value: state.actuators.pump,
                  enabled: online && !_busy,
                  onChanged: (v) => _command(() => _api.setPump(v)),
                ),
                const Divider(height: 1),
                ControlSwitch(
                  icon: Icons.lightbulb,
                  title: s.growLight,
                  subtitle:
                      state.actuators.growLight ? s.onLabel : s.offLabel,
                  value: state.actuators.growLight,
                  enabled: online && !_busy,
                  onChanged: (v) => _command(() => _api.setGrowLight(v)),
                ),
              ],
            ),
          );

          final automationCard = Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.automationMode,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'auto',
                        label: Text(s.autoMode),
                        icon: const Icon(Icons.auto_mode),
                        enabled: online && !_busy,
                      ),
                      ButtonSegment(
                        value: 'manual',
                        label: Text(s.manualMode),
                        icon: const Icon(Icons.handyman),
                        enabled: online && !_busy,
                      ),
                    ],
                    selected: {state.mode},
                    onSelectionChanged: (selection) =>
                        _command(() => _api.setMode(selection.first)),
                  ),
                ],
              ),
            ),
          );

          return centered(
            RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (widget.demo) ...[
                    _previewCard(theme),
                    const SizedBox(height: 12),
                  ],
                  if (!online && !widget.demo) ...[
                    _offlineCard(theme),
                    const SizedBox(height: 12),
                  ],
                  Text(s.liveSensors, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: sensorCols,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      MetricCard(
                        icon: Icons.water_drop,
                        label: s.soilMoisture,
                        value: '${state.sensors.soilMoisture}',
                        unit: '%',
                        color: Colors.blue,
                      ),
                      MetricCard(
                        icon: Icons.thermostat,
                        label: s.temperature,
                        value: state.sensors.temperature.toStringAsFixed(1),
                        unit: '°C',
                        color: Colors.orange,
                      ),
                      MetricCard(
                        icon: Icons.air,
                        label: s.humidity,
                        value: state.sensors.humidity.toStringAsFixed(1),
                        unit: '%',
                        color: Colors.cyan,
                      ),
                      MetricCard(
                        icon: Icons.wb_sunny,
                        label: s.lightLevel,
                        value: '${state.sensors.light}',
                        unit: '%',
                        color: Colors.amber,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(s.controls, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  if (sideBySide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: controlsCard),
                        const SizedBox(width: 12),
                        Expanded(child: automationCard),
                      ],
                    )
                  else ...[
                    controlsCard,
                    const SizedBox(height: 12),
                    automationCard,
                  ],
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.router),
                      title: Text(s.arduinoIp(state.ip)),
                      subtitle: Text(
                        s.statusLine(
                          state.uptime,
                          state.mode == 'auto' ? s.autoMode : s.manualMode,
                          AppConstants.pollInterval.inSeconds,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            1100,
          );
        },
      ),
    );
  }
}
