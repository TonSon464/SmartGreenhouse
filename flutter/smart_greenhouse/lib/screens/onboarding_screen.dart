import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../services/app_config.dart';
import '../widgets/language_button.dart';
import '../widgets/setup_steps.dart';
import 'dashboard_screen.dart';
import 'device_scan_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: LanguageButton(),
            ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF66BB6A), Color(0xFF1B5E20)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1B5E20).withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(Icons.eco, size: 52, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              s.appName,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              s.onboardingSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.beforeYouStart, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    _NeedRow(
                      icon: Icons.router,
                      text: s.needBoardOn,
                    ),
                    const SizedBox(height: 8),
                    _NeedRow(
                      icon: Icons.smartphone,
                      text: s.needPhoneWifi,
                    ),
                    const SizedBox(height: 8),
                    _NeedRow(
                      icon: Icons.wifi,
                      text: s.needHomeWifi,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(s.howItWorks, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            const SetupSteps(),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DeviceScanScreen()),
                );
              },
              icon: const Icon(Icons.add),
              label: Text(s.addDevice),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const DashboardScreen(demo: true),
                  ),
                );
              },
              icon: const Icon(Icons.visibility_outlined),
              label: Text(s.previewTheDashboard),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => const _ManualConnectSheet(),
                );
              },
              child: Text(s.alreadySetItUp),
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NeedRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _NeedRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}

class _ManualConnectSheet extends StatefulWidget {
  const _ManualConnectSheet();

  @override
  State<_ManualConnectSheet> createState() => _ManualConnectSheetState();
}

class _ManualConnectSheetState extends State<_ManualConnectSheet> {
  final _url = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final s = AppStrings.of(context);
    var raw = _url.text.trim();
    if (raw.isEmpty) {
      setState(() => _error = s.enterBoardAddress);
      return;
    }
    if (!raw.startsWith('http')) raw = 'http://$raw';
    raw = raw.replaceAll(RegExp(r'/+$'), '');
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await http
          .get(Uri.parse('$raw/api/wifi/status'))
          .timeout(const Duration(seconds: 5));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['ok'] != true) throw Exception('Unexpected response');
      await AppConfig.setBaseUrl(raw);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = s.couldNotReachAddress(raw));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 4,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.manualConnectTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            s.manualConnectBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _url,
            autofocus: true,
            keyboardType: TextInputType.url,
            onSubmitted: (_) => _connect(),
            decoration: InputDecoration(
              labelText: s.boardIpOrUrl,
              hintText: s.boardIpHint,
              border: const OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _connect,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(s.connect),
          ),
        ],
      ),
    );
  }
}
