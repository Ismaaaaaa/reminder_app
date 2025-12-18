import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:reminder_app/l10n/app_localizations.dart';
import 'package:reminder_app/src/login/login_view.dart';
import 'package:reminder_app/src/login/register_view.dart';
import 'package:reminder_app/src/tasks/task_form_view.dart';
import 'package:reminder_app/src/services/auth_services.dart';
import 'package:reminder_app/src/tasks/task.dart';
import 'package:reminder_app/src/app_view.dart';
import 'package:reminder_app/src/settings/settings_controller.dart';

class MyApp extends StatefulWidget {
  MyApp({super.key, required this.settingsController});

  final SettingsController settingsController;
  final List<Task> taskList = <Task>[];

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  late StreamSubscription<User?> user;


Future<void> addTaskFireStore(Task task) async {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  await FirebaseFirestore.instance.collection('tasks').add({
    'title': task.title,
    'description': task.description,
    'dueDate': task.dueDate,
    'creationDate': task.creationDate,
    'userId': uid, // Importante para reglas
  });
}

  @override
  void initState() {
    super.initState();
    user = AuthServices.auth.authStateChanges().listen((User? user) {
      if (user == null) {
        // User is signed out, navigate to LoginView
        if (mounted) {
          print("User is signed out, navigating to LoginView");
        }
      } else {
        // User is signed in, navigate to HomeView
        if (mounted) {
          print("User is signed in, navigating to HomeView");
        }
      }
    });
  }

  @override
  void dispose() {
    widget.settingsController.dispose();
    user.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settingsController,
      builder: (BuildContext context, Widget? child) {
        return GlobalLoaderOverlay(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (BuildContext context) =>
                AppLocalizations.of(context)!.appTitle,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale("en"), //English
              Locale("es"), //Spanish
            ],
            locale: widget.settingsController.locale,
            theme: ThemeData(
              primaryColor: Colors.lightBlue,
              //textTheme: GoogleFonts.loraTextTheme(),
            ),
            darkTheme: ThemeData.dark(),
            themeMode: widget.settingsController.themeMode,
            initialRoute: AuthServices.auth.currentUser == null
                ? LoginView.routeName
                : AppView.routeName,
            onGenerateRoute: (RouteSettings routeSettings) {
              return MaterialPageRoute<void>(
                settings: routeSettings,
                builder: (BuildContext context) {
                  switch (routeSettings.name) {
                    case AppView.routeName:
                      return AppView(
                        settingsController: widget.settingsController,
                        taskList: widget.taskList,
                      );
                    case LoginView.routeName:
                      return const LoginView();
                    case TaskFormView.routeName:
                      final args = routeSettings.arguments as dynamic;
                      return TaskFormView(
                        task: args is Task ? args : null,
                        onCreateTask: (value) {
                          addTaskFireStore(value);
                          setState(() {}); 
                        },
                      );
                    case SignUpView.routeName:
                      return const SignUpView();
                    default:
                      return const LoginView();
                  }
                },
              );
            },
          ),
        );
      },
    );
  }
}
