import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:reminder_app/src/login/login_view.dart';
import 'package:reminder_app/src/login/register_view.dart';
import 'package:reminder_app/src/tasks/task_form_view.dart';

import 'tasks/task.dart';
import 'home/home_view.dart';
import 'settings/settings_controller.dart';

class MyApp extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsController,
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
            themeMode: settingsController.themeMode,
            initialRoute: LoginView.routeName,
            onGenerateRoute: (RouteSettings routeSettings) {
              return MaterialPageRoute<void>(
                settings: routeSettings,
                builder: (BuildContext context) {
                  switch (routeSettings.name) {
                    case HomeView.routeName:
                      return HomeView(
                        settingsController: settingsController,
                        taskList: taskList,
                      );
                    case LoginView.routeName:
                      return const LoginView();
                    case TaskFormView.routeName:
                      final args = routeSettings.arguments as dynamic;
                      return TaskFormView(
                        task: args == null ? null : taskList[args['index']],
                        onCreateTask: (value) => taskList.add(value),
                      );
                    case SignUpView.routeName:
                      return const SignUpView();
                    default:
                      return HomeView(
                        settingsController: settingsController,
                        taskList: taskList,
                      );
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
