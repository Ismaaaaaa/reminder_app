import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:reminder_app/src/login/register_view.dart';
import 'package:reminder_app/src/services/auth_services.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  static const routeName = 'login';

  void _showPasswordResetDialog(BuildContext parentContext) {
    final TextEditingController emailController = TextEditingController();

    showDialog(
      context: parentContext,
      builder: (context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.resetPasswordDialogTitle),
          content: TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.emailLabel,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.email),
            )
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cierra el diálogo
              },
              child: Text(AppLocalizations.of(context)!.cancelLabel),
            ),
            ElevatedButton(
              onPressed: () {
                AuthServices.sendResetPasswordEmail(parentContext, emailController.text);
                Navigator.of(context).pop(); // Cierra el diálogo
              },
              child: Text(AppLocalizations.of(context)!.submitLabel),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.loginTitle,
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
                      padding: const EdgeInsets.all(24),
                      child: CupertinoButton.filled(
                        child: Text(AppLocalizations.of(context)!.submitLabel),
                        onPressed: () {
                          AuthServices.loginWithEmail(
                              context, emailController.text, passController.text);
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
                    label:
                        Text(AppLocalizations.of(context)!.loginWithGoogleLabel),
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
              Wrap(
                direction: Axis.horizontal,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(AppLocalizations.of(context)!.forgotPasswordLabel),
                  CupertinoButton(
                    child: Text(AppLocalizations.of(context)!.resetPasswordLabel),
                    onPressed: () => _showPasswordResetDialog(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Wrap(
                  direction: Axis.horizontal,
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(AppLocalizations.of(context)!.noAccountLabel),
                    CupertinoButton(
                      child:
                          Text(AppLocalizations.of(context)!.signupButtonLabel),
                      onPressed: () {
                        Navigator.restorablePushNamed(
                            context, SignUpView.routeName);
                      },
                    ),
                  ],
                ),
              ),
            ],
          )),
    );
  }
}
