import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';

class _Step {
  final String title;
  final String body;
  const _Step(this.title, this.body);
}

class SetupSteps extends StatelessWidget {
  final bool dense;

  const SetupSteps({super.key, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    final steps = [
      _Step(s.step1Title, s.step1Body),
      _Step(s.step2Title, s.step2Body),
      _Step(s.step3Title, s.step3Body),
    ];
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${i + 1}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      steps[i].title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      steps[i].body,
                      style: dense
                          ? theme.textTheme.bodySmall
                          : theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class PairingHelp extends StatelessWidget {
  const PairingHelp({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      leading: const Icon(Icons.help_outline),
      title: Text(s.pairingHelpTitle),
      children: [
        ListTile(
          dense: true,
          leading: const Icon(Icons.wifi),
          title: Text(s.helpJoinTitle),
          subtitle: Text(s.helpJoinBody),
        ),
        ListTile(
          dense: true,
          leading: const Icon(Icons.power_settings_new),
          title: Text(s.helpPowerTitle),
          subtitle: Text(s.helpPowerBody),
        ),
        ListTile(
          dense: true,
          leading: const Icon(Icons.restart_alt),
          title: Text(s.helpResetTitle),
          subtitle: Text(s.helpResetBody),
        ),
      ],
    );
  }
}
