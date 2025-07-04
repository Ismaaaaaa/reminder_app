import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:reminder_app/src/services/auth_services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';


class SignUpView extends StatelessWidget{
  const SignUpView({super.key});

  static const routeName = "signUp";

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passController = TextEditingController();
    final TextEditingController passRepController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text("Registro"), backgroundColor: Theme.of(context).primaryColor,),
      backgroundColor: Theme.of(context).primaryColor,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Card(
                elevation: 6,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
                      child: TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                            labelText: AppLocalizations.of(context)!.emailLabel,
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.email)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
                      child: TextField(
                        controller: passController,
                        obscureText: true,
                        decoration: InputDecoration(
                            labelText:
                                AppLocalizations.of(context)!.passwordLabel,
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.lock)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
                      child: TextField(
                        controller: passRepController,
                        obscureText: true,
                        decoration: InputDecoration(
                            labelText:
                                AppLocalizations.of(context)!.passwordLabel,
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.lock)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: CupertinoButton.filled(
                        child: Text(AppLocalizations.of(context)!.submitLabel),
                        onPressed: () {
                          AuthServices.login(
                              context, emailController.text, passController.text);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
        ),
      ),
    ),
    );
  }
}
