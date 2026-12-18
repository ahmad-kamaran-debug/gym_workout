import 'package:flutter/material.dart';

import 'app_settings.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final kurdish = settings.isKurdish;

    return Directionality(
      textDirection: kurdish ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            appWord(context, 'settings'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionTitle(context, 'appearance'),
            Card(
              child: SwitchListTile(
                secondary: Icon(Icons.dark_mode_outlined, color: colors.primary),
                title: Text(appWord(context, 'darkMode')),
                subtitle: Text(
                  appWord(context, 'darkModeDescription'),
                ),
                value: settings.isDarkMode,
                onChanged: settings.setDarkMode,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: Text(appWord(context, 'language')),
                    subtitle: Text(appWord(context, 'changeLang')),
                    trailing: Icon(Icons.translate, color: colors.primary),
                    onTap: () => settings.setLanguage(!kurdish),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _languageTile(
                    context,
                    title: 'کوردی',
                    selected: kurdish,
                    onTap: () => settings.setLanguage(true),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _languageTile(
                    context,
                    title: 'English',
                    selected: !kurdish,
                    onTap: () => settings.setLanguage(false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle(context, 'about'),
            Card(
              child: ListTile(
                leading: Icon(Icons.info_outline, color: colors.primary),
                title: Text(appWord(context, 'appTitle')),
                subtitle: Text(appWord(context, 'workoutPlanner')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String key) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
        child: Text(
          appWord(context, key),
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  Widget _languageTile(
    BuildContext context, {
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      ListTile(
        title: Text(title),
        trailing: selected
            ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
            : const Icon(Icons.circle_outlined),
        onTap: onTap,
      );
}
