import 'package:flutter/material.dart';
import 'package:reminder_app/src/settings/settings_controller.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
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
              subtitle: Row(
                children: [
                  Text(
                    "Inglés",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              onTap: () {
                // Implement language change functionality
              },
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                "Theme Mode",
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
                    child: const Row(
                      children: [
                        Icon(Icons.delete),
                        SizedBox(
                          width: 8,
                        ),
                        Text("Delete Account")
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
                    child: const Row(
                      children: [
                        Icon(Icons.logout),
                        SizedBox(
                          width: 8,
                        ),
                        Text("Logout")
                      ],
                    )),
              ],
            ),
          ),
        ],
      ),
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