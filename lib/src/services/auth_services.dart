import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:reminder_app/src/app_view.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'dart:developer' as developer;

import 'package:reminder_app/src/login/login_view.dart';

class AuthServices {
  static final auth = FirebaseAuth.instance;

  static createUser(
    BuildContext context,
    String name,
    String email,
    String pass,
  ) async {
    context.loaderOverlay.show();
    try {
      final userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: pass,
      );
      await userCredential.user?.updateDisplayName(name);
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        Navigator.of(context).popAndPushNamed(AppView.routeName);
        showMsg(context, AppLocalizations.of(context)!.accountCreated);
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password' && context.mounted) {
        showMsg(context, AppLocalizations.of(context)!.weakPassword);
      } else if (e.code == "email-already-in-use" && context.mounted) {
        showMsg(context, AppLocalizations.of(context)!.emailAlreadyInUse);
      }
    }

    if (context.mounted) {
      context.loaderOverlay.hide();
    }
  }

  static loginWithEmail(BuildContext context, String email, String pass) async {

    email = email.trim();
    pass = pass.trim();

    if (email.isEmpty || pass.isEmpty) {
      showMsg(context, AppLocalizations.of(context)!.fillAllFields);
      return;
    }

    if (!RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$").hasMatch(email)) {
      showMsg(context, AppLocalizations.of(context)!.invalidEmail);
      return;
    }

    context.loaderOverlay.show();

    try {
      await auth.signInWithEmailAndPassword(
        email: email,
        password: pass,
      );
      if (context.mounted) {
        showMsg(context, "Inicio de sesión exitoso");
        Navigator.of(context).popUntil((route) => route.isFirst);
        Navigator.of(context).popAndPushNamed(AppView.routeName);
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == "INVALID_LOGIN_CREDENTIALS" && context.mounted) {
        showMsg(context, "Credenciales de inicio de sesión incorrectos");
      } else if (context.mounted) {
        showMsg(context, "Credenciales de inicio de sesión incorrectos");
      }
    }
    if (context.mounted) {
      context.loaderOverlay.hide();
    }
  }

  static showMsg(context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  static void loginWithGoogle(BuildContext context) async {
    context.loaderOverlay.show();

    if (kIsWeb) {
      // Si estamos en la web, usamos signInWithPopup
      await FirebaseAuth.instance
          .signInWithPopup(GoogleAuthProvider())
          .then((userCredential) {
        if (context.mounted) {
          showMsg(context, AppLocalizations.of(context)!.succesfulLoginWithGoogle);
          Navigator.of(context).popUntil((route) => route.isFirst);
          Navigator.of(context).popAndPushNamed(AppView.routeName);
        }
      }).catchError((error) {
        if (context.mounted) {
          developer.log(
              "${AppLocalizations.of(context)!.errorLoginWithGoogle}: $error");
          showMsg(context, AppLocalizations.of(context)!.errorLoginWithGoogle);
        }
      }).whenComplete(() {
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
      });
    } else {
      // Si estamos en móvil, usamos el flujo de Google Sign-In
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        if (context.mounted) context.loaderOverlay.hide();
        return;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the credential
      await FirebaseAuth.instance
          .signInWithCredential(credential)
          .then((userCredential) {
        if (context.mounted) {
          showMsg(
              context, AppLocalizations.of(context)!.succesfulLoginWithGoogle);
          Navigator.of(context).popUntil((route) => route.isFirst);
          Navigator.of(context).popAndPushNamed(AppView.routeName);
        }
      }).catchError((error) {
        if (context.mounted) {
          developer.log(
              "${AppLocalizations.of(context)!.errorLoginWithGoogle}: $error");
          showMsg(context, AppLocalizations.of(context)!.errorLoginWithGoogle);
        }
      }).whenComplete(() {
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
      });
    }
  }

  static void sendResetPasswordEmail(BuildContext context, String email) async {
    context.loaderOverlay.show();

    // Validar el correo electrónico

    await auth.sendPasswordResetEmail(email: email).then((userCredential) {
      if (context.mounted) {
        showMsg(context, AppLocalizations.of(context)!.resetPasswordEmailSent);
      }
    }).catchError((error) {
      if (context.mounted) {
        showMsg(context, AppLocalizations.of(context)!.errorSendingResetEmail);
      }
    }).whenComplete(() {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    });
  }

  static void singUpWithEmail(
    BuildContext context,
    String name,
    String email,
    String pass,
    String passRep,
  ) async {
    pass = pass.trim();
    passRep = passRep.trim();
    name = name.trim();
    email = email.trim();

    if (name.isEmpty || email.isEmpty || pass.isEmpty || passRep.isEmpty) {
      showMsg(context, AppLocalizations.of(context)!.fillAllFields);
      return;
    }

    if (!RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$").hasMatch(email)) {
      showMsg(context, AppLocalizations.of(context)!.invalidEmail);
      return;
    }

    if (pass != passRep) {
      showMsg(context, AppLocalizations.of(context)!.passwordsDontMatch);
      return;
    }

    await createUser(context, name, email, pass);
  }

  static void signOut(BuildContext context) async {
    context.loaderOverlay.show();
    await auth.signOut().then((value) {
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        Navigator.of(context).popAndPushNamed(LoginView.routeName);
        showMsg(context, AppLocalizations.of(context)!.signOutSuccess);
      }
    }).catchError((error) {
      if (context.mounted) {
        showMsg(context, AppLocalizations.of(context)!.signOutError);
      }
    }).whenComplete(() {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    });
  }
}
