import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:loader_overlay/loader_overlay.dart';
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
  final List<Task> taskList = <Task>[
    Task(
        id: 1,
        title: "Tarea 1",
        progressValue: 0.3,
        description: "Lorem ipsum amor...",
        date: DateTime.now()),
    Task(
      id: 2,
      title: "Tarea 2",
      progressValue: 0.7,
      description: "Lorem ipsum amor...",
      date: DateTime.now(),
    ),
    Task(
      id: 3,
      title: "Tarea 3",
      progressValue: 0.55,
      description: "Lorem ipsum amor...",
      date: DateTime.now(),
    ),
  ];

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  late StreamSubscription<User?> user;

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
                        task: args == null ? null : widget.taskList[args['index']],
                        onCreateTask: (value) => widget.taskList.add(value),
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
