import 'package:flutter/material.dart';

import 'app_words.dart';

class AppSettings extends ChangeNotifier {
  bool isKurdish = false;
  bool isDarkMode = false;

  void setLanguage(bool kurdish) {
    isKurdish = kurdish;
    notifyListeners();
  }

  void setDarkMode(bool enabled) {
    isDarkMode = enabled;
    notifyListeners();
  }
}

class AppSettingsScope extends InheritedNotifier<AppSettings> {
  const AppSettingsScope({
    super.key,
    required AppSettings settings,
    required super.child,
  }) : super(notifier: settings);

  static AppSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppSettingsScope>()!.notifier!;
}

String appWord(
  BuildContext context,
  String key, {
  Map<String, String> values = const {},
}) {
  final settings = AppSettingsScope.of(context);
  final language = settings.isKurdish ? 'ku' : 'en';
  var value = appWords[language]?[key] ?? appWords['en']?[key] ?? key;
  for (final entry in values.entries) {
    value = value.replaceAll('{${entry.key}}', entry.value);
  }
  return value;
}

String appBodyPart(BuildContext context, String name) => switch (name) {
  'Abs' => appWord(context, 'abs'),
  'Chest' => appWord(context, 'chest'),
  'Arms' => appWord(context, 'arms'),
  'Forearms' => appWord(context, 'forearms'),
  'Shoulders' => appWord(context, 'shoulders'),
  'Back' => appWord(context, 'back'),
  'Legs' => appWord(context, 'legs'),
  'Full Body' => appWord(context, 'fullBody'),
  _ => name,
};
