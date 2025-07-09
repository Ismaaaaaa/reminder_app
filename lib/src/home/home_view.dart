import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:reminder_app/src/settings/settings_controller.dart';
import 'package:reminder_app/src/tasks/task_form_view.dart';
import '../tasks/task.dart';
import 'main_list_view.dart';

class HomeView extends StatefulWidget {
  const HomeView(
      {super.key,
      required this.settingsController,
      this.taskList = const <Task>[],
      });

  static const routeName = '/home';
  final SettingsController settingsController;
  final List<Task> taskList;

  @override
  State<StatefulWidget> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>{
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: CupertinoSearchTextField(
          prefixIcon: const Icon(CupertinoIcons.search),
          placeholder: AppLocalizations.of(context)!.searchBarPlaceholder,
          placeholderStyle: Theme.of(context).textTheme.bodyLarge,
        ),
        actions: [
          const Icon(Icons.light_mode),
          Switch(
            value: Theme.of(context).brightness == Brightness.dark,
            onChanged: widget.settingsController.updateThemeModeFromToggle,
            activeColor: Theme.of(context).primaryColorDark,
          ),
          const Icon(Icons.dark_mode),
        ],
        backgroundColor: Theme.of(context).primaryColorLight,
      ),
      body: Container(
        color: Theme.of(context).primaryColor,
        child: MainListView(
          taskList: widget.taskList,
        ),
      ),
      backgroundColor: Theme.of(context).primaryColor,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColorLight,
        onPressed: () async {
          await Navigator.pushNamed(context, TaskFormView.routeName);
          setState(() {});
        },
        tooltip: AppLocalizations.of(context)!.tooltipFloatingActionButton,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
