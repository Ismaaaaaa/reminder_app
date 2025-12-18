import 'package:flutter/material.dart';
import 'package:reminder_app/l10n/app_localizations.dart';
import 'package:reminder_app/src/settings/settings_controller.dart';
import 'package:reminder_app/src/services/auth_services.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key, required this.settingsController});

  static const routeName = '/settings';
  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.settings,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        backgroundColor: Theme.of(context).primaryColorLight,
        centerTitle: true,
      ),
      backgroundColor: Theme.of(context).primaryColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Card(
            margin: const EdgeInsets.all(8.0),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              leading: const Icon(Icons.person),
              title: Text(
                AuthServices.auth.currentUser?.displayName ?? "Unknown",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              subtitle: Text(
                AuthServices.auth.currentUser?.email ?? "Unknown",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              onTap: () {
                // Implement user profile functionality
              },
            ),
          ),
          Card(
            margin: const EdgeInsets.all(8.0),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              leading: const Icon(Icons.language),
              title: Text(
                "Language",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              subtitle: Text(
                _getLanguageName(settingsController.locale),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              onTap: () {
                _showLanguageDialog(context);
              },
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.themeText,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              CustomSegmentedButton(settingsController: settingsController,),
            ],
          ),
          Expanded(child: Container()),
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                    onPressed: () {
                      AuthServices.signOut(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.delete),
                        const SizedBox(
                          width: 8,
                        ),
                        Text(AppLocalizations.of(context)!.deleteAcountText)
                      ],
                    )),
                ElevatedButton(
                    onPressed: () {
                      AuthServices.signOut(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.logout),
                        const SizedBox(
                          width: 8,
                        ),
                        Text(AppLocalizations.of(context)!.signOutText)
                      ],
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getLanguageName(Locale? locale) {
    if (locale == null) {
      return "System Language";
    } else if (locale.languageCode == 'en') {
      return "English";
    } else if (locale.languageCode == 'es') {
      return "Español";
    }
    return "Unknown";
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.selectLanguage),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(AppLocalizations.of(context)!.languageSystemDefault),
                onTap: () {
                  settingsController.updateLocale(null);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text(AppLocalizations.of(context)!.languageEnglish),
                onTap: () {
                  settingsController.updateLocale(const Locale('en'));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text(AppLocalizations.of(context)!.languageSpanish),
                onTap: () {
                  settingsController.updateLocale(const Locale('es'));
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class CustomSegmentedButton extends StatefulWidget {
  const CustomSegmentedButton({super.key, required this.settingsController});

  final SettingsController settingsController;

  @override
  State<StatefulWidget> createState() => _CustomSegmentedButtonState();
}

class _CustomSegmentedButtonState extends State<CustomSegmentedButton> {
  @override
  Widget build(BuildContext context) {

    Set<ThemeMode> selected = {widget.settingsController.themeMode};

    return SegmentedButton(
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(AppLocalizations.of(context)!.lightTheme),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(AppLocalizations.of(context)!.darkTheme),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(AppLocalizations.of(context)!.systemTheme),
                    ),
                  ],
                  selected: selected,
                  onSelectionChanged: (newSelection) {
                    // Implement theme mode change functionality
                    widget.settingsController.updateThemeMode(newSelection.first);
                    setState(() {
                      selected = newSelection;
                    });
                  });
  }
}