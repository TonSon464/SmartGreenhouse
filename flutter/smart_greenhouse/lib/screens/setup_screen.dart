import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/app_strings.dart';
import '../services/app_config.dart';
import '../widgets/language_button.dart';
import 'dashboard_screen.dart';

class _WifiNetwork {
  final String ssid;
  final int rssi;

  const _WifiNetwork({required this.ssid, required this.rssi});
}

class SetupScreen extends StatefulWidget {
  final bool offline;

  const SetupScreen({super.key, this.offline = false});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _ssid = TextEditingController();
  final _password = TextEditingController();
  final _staticIp = TextEditingController();
  final _boardUrl = TextEditingController();
  final _remoteUrl = TextEditingController();

  bool _busy = false;
  bool _scanning = false;
  bool _manualSsid = false;
  int _step = 0;
  String? _message;
  String? _selectedSsid;
  List<_WifiNetwork> _networks = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scan());
  }

  @override
  void dispose() {
    _ssid.dispose();
    _password.dispose();
    _staticIp.dispose();
    _boardUrl.dispose();
    _remoteUrl.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    if (_scanning) return;
    final s = AppStrings.of(context);
    setState(() {
      _scanning = true;
      _message = null;
    });
    try {
      final response = await http
          .get(Uri.parse('${AppConstants.baseUrl}/api/wifi/scan'))
          .timeout(const Duration(seconds: 8));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final raw = (data['networks'] as List?) ?? const [];
      final seen = <String>{};
      final list = <_WifiNetwork>[];
      for (final item in raw) {
        if (item is! Map) continue;
        final ssid = (item['ssid'] ?? '').toString();
        if (ssid.isEmpty || !seen.add(ssid)) continue;
        list.add(
          _WifiNetwork(
            ssid: ssid,
            rssi: (item['rssi'] as num?)?.toInt() ?? -100,
          ),
        );
      }
      list.sort((a, b) => b.rssi.compareTo(a.rssi));
      if (!mounted) return;
      setState(() {
        _networks = list;
        if (list.isEmpty) _message = s.noNetworksFound;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _networks = [];
        _message = s.scanFailed(AppConstants.baseUrl);
      });
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Color _signalColor(int rssi) {
    if (rssi >= -60) return Colors.green;
    if (rssi >= -75) return Colors.orange;
    return Colors.red;
  }

  Future<void> _saveWifi() async {
    final s = AppStrings.of(context);
    final ssid = _ssid.text.trim();
    if (ssid.isEmpty) {
      setState(() => _message = s.enterHomeWifiName);
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final response = await http
          .post(
            Uri.parse('${AppConstants.baseUrl}/api/wifi/config'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'ssid': ssid,
              'password': _password.text,
              'ip': _staticIp.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 8));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['ok'] == true) {
        final staticIp = _staticIp.text.trim();
        if (staticIp.isNotEmpty) {
          _boardUrl.text = 'http://$staticIp';
        }
        setState(() {
          _step = 1;
          _message = null;
        });
      } else {
        setState(
          () => _message = s.failedWith(
            '${data['error'] ?? 'unknown error'}',
          ),
        );
      }
    } catch (_) {
      setState(() {
        _message = s.couldNotReachBoardSetup;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _connectToBoard() async {
    final s = AppStrings.of(context);
    final raw = _boardUrl.text.trim();
    final url = raw.isEmpty
        ? AppConstants.baseUrl
        : (raw.startsWith('http') ? raw : 'http://$raw');
    await AppConfig.setBaseUrl(url);
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final response = await http
          .get(Uri.parse('$url/api/wifi/status'))
          .timeout(const Duration(seconds: 5));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['mode'] == 'sta') {
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
          (route) => false,
        );
        return;
      }
      setState(() {
        _message = s.boardStillSetup;
      });
    } catch (_) {
      setState(() {
        _message = s.couldNotReachUrl(url);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveRemote() async {
    final text = _remoteUrl.text.trim();
    if (text.isEmpty) return;
    final url = text.startsWith('http') ? text : 'https://$text';
    await AppConfig.setBaseUrl(url);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
      (route) => false,
    );
  }

  Widget _stepWifi() {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final showDetails = _manualSsid || _selectedSsid != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wifi_tethering),
                    const SizedBox(width: 8),
                    Text(
                      s.connectToTheBoard,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(s.wifiStep1),
                Text(s.wifiStep2),
                Text(s.wifiStep3),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(s.chooseWifi, style: theme.textTheme.titleMedium),
            ),
            IconButton(
              tooltip: s.scanAgain,
              onPressed: _scanning || _busy ? null : _scan,
              icon: _scanning
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
            ),
          ],
        ),
        Text(
          s.tapNetwork,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        if (_scanning)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: LinearProgressIndicator(),
          )
        else if (_networks.isEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.wifi_off),
              title: Text(s.noNetworksFound),
              subtitle: Text(s.scanHint),
              trailing: TextButton(
                onPressed: _busy ? null : _scan,
                child: Text(s.scanAgain),
              ),
            ),
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < _networks.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.wifi,
                      color: _signalColor(_networks[i].rssi),
                    ),
                    title: Text(_networks[i].ssid),
                    subtitle: Text(s.signalStrength(_networks[i].rssi)),
                    trailing: _selectedSsid == _networks[i].ssid
                        ? Icon(
                            Icons.check_circle,
                            color: theme.colorScheme.primary,
                          )
                        : const Icon(Icons.chevron_right),
                    selected: _selectedSsid == _networks[i].ssid,
                    selectedTileColor: theme.colorScheme.primaryContainer,
                    onTap: _busy
                        ? null
                        : () {
                            setState(() {
                              _selectedSsid = _networks[i].ssid;
                              _ssid.text = _networks[i].ssid;
                              _manualSsid = false;
                            });
                          },
                  ),
                ],
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _busy
                ? null
                : () {
                    setState(() {
                      _manualSsid = !_manualSsid;
                      _selectedSsid = null;
                      _ssid.clear();
                    });
                  },
            icon: Icon(_manualSsid ? Icons.list : Icons.edit_outlined),
            label: Text(_manualSsid ? s.chooseFromList : s.joinAnotherNetwork),
          ),
        ),
        if (_manualSsid)
          TextField(
            controller: _ssid,
            decoration: InputDecoration(
              labelText: s.networkName,
              border: const OutlineInputBorder(),
            ),
          ),
        if (showDetails) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(
              labelText: s.wifiPassword,
              helperText: s.openNetworkHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _staticIp,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: s.staticIpOptional,
              hintText: '192.168.1.50',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy || _scanning ? null : _saveWifi,
            icon: const Icon(Icons.check),
            label: Text(s.saveConnectBoard),
          ),
        ],
      ],
    );
  }

  Widget _stepReconnect() {
    final s = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.boardRebooting),
                const SizedBox(height: 6),
                Text(s.reconnectPhone),
              ],
            ),
          ),
        ),
        TextField(
          controller: _boardUrl,
          decoration: InputDecoration(
            labelText: s.boardAddressHome,
            hintText: 'http://192.168.1.50',
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Text(s.staticIpTip, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _busy ? null : _connectToBoard,
          icon: const Icon(Icons.link),
          label: Text(s.connectToBoardBtn),
        ),
        TextButton(
          onPressed: () => setState(() => _step = 0),
          child: Text(s.backToWifiSetup),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.connectGreenhouse),
        actions: [
          const LanguageButton(),
          IconButton(
            tooltip: s.useMockServer,
            onPressed: () async {
              await AppConfig.setBaseUrl('http://localhost:8000');
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.science),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
          if (widget.offline)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                s.noBoardFoundFollow,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          _step == 0 ? _stepWifi() : _stepReconnect(),
          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(
              _message!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 8),
          Text(
            s.remoteAccess,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(s.remoteBody, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 8),
          TextField(
            controller: _remoteUrl,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: s.publicTunnelUrl,
              hintText: 'https://xxxx.ngrok-free.app',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy ? null : _saveRemote,
            icon: const Icon(Icons.public),
            label: Text(s.saveRemoteUrl),
          ),
            ],
          ),
        ),
      ),
    );
  }
}
