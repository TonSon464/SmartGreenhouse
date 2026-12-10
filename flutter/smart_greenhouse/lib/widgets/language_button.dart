import 'package:material_ui/material_ui.dart';

import '../services/locale_service.dart';

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isThai = Localizations.localeOf(context).languageCode == 'th';
    return TextButton(
      onPressed: LocaleService.toggle,
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 40),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(
        isThai ? 'EN' : 'ไทย',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}
