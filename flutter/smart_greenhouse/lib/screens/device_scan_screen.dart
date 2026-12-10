import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/app_strings.dart';
import '../services/app_config.dart';
import '../widgets/language_button.dart';
import '../widgets/setup_steps.dart';
import 'dashboard_screen.dart';
import 'setup_screen.dart';

class DeviceScanScreen extends StatefulWidget {
  const DeviceScanScreen({super.key});

  @override
  State<DeviceScanScreen> createState() => _DeviceScanScreenState();
}

class _DeviceScanScreenState extends State<DeviceScanScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  bool _searching = true;
  String? _foundUrl;
  String _foundMode = 'sta';
  Map<String, dynamic>? _status;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _search();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (mounted) {
      setState(() {
        _searching = true;
        _foundUrl = null;
        _status = null;
      });
    }

    final candidates = <String>[];
    void add(String? url) {
      if (url == null || url.trim().isEmpty) return;
      final clean = url.trim().replaceAll(RegExp(r'/+$'), '');
      if (!candidates.contains(clean)) candidates.add(clean);
    }

    add(AppConstants.baseUrl);
    add('http://192.168.4.1');
    if (AppConfig.hasSavedUrl) add(AppConfig.savedUrl);

    for (final base in candidates) {
      try {
        final response = await http
            .get(Uri.parse('$base/api/wifi/status'))
            .timeout(const Duration(seconds: 2));
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['ok'] == true) {
          if (!mounted) return;
          setState(() {
            _searching = false;
            _foundUrl = base;
            _status = data;
            _foundMode =
                (data['needsSetup'] == true || data['mode'] == 'ap') ? 'ap' : 'sta';
          });
          return;
        }
      } catch (_) {
        // Try the next candidate.
      }
    }

    if (!mounted) return;
    setState(() => _searching = false);
  }

  Future<void> _connectFound() async {
    final base = _foundUrl;
    if (base == null) return;

    if (_foundMode == 'ap') {
      AppConstants.baseUrl = base;
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SetupScreen()),
        (route) => false,
      );
      return;
    }

    await AppConfig.setBaseUrl(base);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
      (route) => false,
    );
  }

  void _manualSetup() {
    AppConstants.baseUrl = 'http://192.168.4.1';
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SetupScreen()),
    );
  }

  Widget _radar(ThemeData theme) {
    final isAp = _foundMode == 'ap';
    return Stack(
      alignment: Alignment.center,
      children: [
        if (_searching)
          for (var i = 0; i < 3; i++)
            Builder(
              builder: (_) {
                final phase = (_pulse.value + i / 3) % 1;
                final size = 92 + phase * 120;
                return Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.primary
                          .withValues(alpha: (1 - phase) * 0.35),
                      width: 2,
                    ),
                  ),
                );
              },
            ),
        Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.primaryContainer,
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            _searching
                ? Icons.router
                : _foundUrl != null
                    ? (isAp ? Icons.settings : Icons.check)
                    : Icons.search_off,
            size: 48,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _foundCard(ThemeData theme) {
    final s = AppStrings.of(context);
    final data = _status ?? const <String, dynamic>{};
    final ssid = data['ssid']?.toString();
    final isAp = _foundMode == 'ap';
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.eco,
                    size: 30,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.deviceName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        isAp ? s.readyToSetUp : s.connectedTo(ssid),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.check_circle, color: Colors.green.shade600),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _connectFound,
                icon: Icon(isAp ? Icons.settings : Icons.login),
                label: Text(isAp ? s.setUpHomeWifi : s.openDashboard),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.addDevice),
        actions: const [LanguageButton()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
          SizedBox(
            height: 230,
            child: Center(
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) => _radar(theme),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (_searching) ...[
            Text(
              s.lookingForGreenhouse,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              s.keepBoardNear,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            const LinearProgressIndicator(),
          ] else if (_foundUrl != null) ...[
            _foundCard(theme),
            const SizedBox(height: 16),
            Text(
              _foundMode == 'ap' ? s.boardNeedsWifi : s.boardOnlineReady,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ] else ...[
            Text(
              s.noDeviceFound,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              s.putInPairingMode,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            const Card(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: PairingHelp(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _search,
              icon: const Icon(Icons.refresh),
              label: Text(s.searchAgain),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _manualSetup,
              icon: const Icon(Icons.wifi_tethering),
              label: Text(s.setUpManually),
            ),
          ],
          if (_searching) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: _manualSetup,
              child: Text(s.enterSetupManually),
            ),
          ],
            ],
          ),
        ),
      ),
    );
  }
}
