import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:reminder_app/src/services/auth_services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  static const routeName = "signUp";

  @override
  Widget build(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passController = TextEditingController();
    final TextEditingController passRepController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.registerTitle,
          style: Theme.of(context).primaryTextTheme.headlineMedium,
        ),
        backgroundColor: Theme.of(context).primaryColor,
      ),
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
                        controller: nameController,
                        keyboardType: TextInputType.name,
                        decoration: InputDecoration(
                            labelText: AppLocalizations.of(context)!.nameLabel,
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.person)),
                      ),
                    ),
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
                            labelText: AppLocalizations.of(context)!
                                .repeatPasswordLabel,
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.lock)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: CupertinoButton.filled(
                        child: Text(AppLocalizations.of(context)!.submitLabel),
                        onPressed: () {
                          AuthServices.singUpWithEmail(
                              context,
                              nameController.text,
                              emailController.text,
                              passController.text,
                              passRepController.text);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                  padding: const EdgeInsets.all(24),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      AuthServices.loginWithGoogle(context);
                    },
                    label: Text(
                        AppLocalizations.of(context)!.signUpWithGoogleLabel),
                    icon: Image.asset(
                      "assets/images/google_icon.png",
                      width: 32,
                      height: 32,
                    ),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(16),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
