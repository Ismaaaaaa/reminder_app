import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:reminder_app/src/services/auth_services.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  static const routeName = '/settings';
  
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
      body: Center(
        child: CupertinoButton(child: const Text("Hola"), onPressed: () {
          // Aquí puedes agregar la lógica para manejar el botón
          AuthServices.signOut(context);
        }
      ),
      ),
    );
  }
}