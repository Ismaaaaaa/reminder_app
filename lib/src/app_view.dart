import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:reminder_app/src/calendar/calendar_view.dart';
import 'package:reminder_app/src/home/home_view.dart';
import 'package:reminder_app/src/settings/settings_controller.dart';
import 'package:reminder_app/src/settings/settings_view.dart';
import 'package:reminder_app/src/tasks/task.dart';

class AppView extends StatefulWidget {
  const AppView({
    super.key,
    required this.settingsController,
    this.taskList = const <Task>[],
  });

  static const routeName = '/';
  final SettingsController settingsController;
  final List<Task> taskList;

  final List<Icon> bottomNavIcons = const [
    Icon(Icons.home),
    Icon(Icons.calendar_month),
    Icon(Icons.settings),
  ];

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  int _selectedIndex = 0;
  late PageController _pageController;

  List<Widget> get _views => [
        HomeView(
          settingsController: widget.settingsController,
          taskList: widget.taskList,
        ), // Home view with the task list passed in
        const CalendarView(),
        const SettingsView(),
      ];

  String get _bottomNavTooltips {
    switch (_selectedIndex) {
      case 0:
        return AppLocalizations.of(context)!.home;
      case 1:
        return AppLocalizations.of(context)!.calendar;
      case 2:
        return AppLocalizations.of(context)!.settings;
      default:
        return '';
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        children: _views, // Use the list of views defined above
        onPageChanged: (int index) {
          setState(() {
            _selectedIndex =
                index; // Update the selected index when the page changes
          });
        },
      ),
      /*bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: AppLocalizations.of(context)!.home,
          ),
          BottomNavigationBarItem(icon: 
            const Icon(Icons.calendar_month),
            label: AppLocalizations.of(context)!.calendar,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: AppLocalizations.of(context)!.settings,
          ),
        ],
        currentIndex: _selectedIndex, // Set the current index to the selected index
        onTap: (int index) {
          _pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        },
      ),*/
      backgroundColor: Theme.of(context).primaryColor,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        child: Container(
          height: 60,
          //margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
              color: Theme.of(context).primaryColorLight.withOpacity(0.7),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 20),
                ),
              ]),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(3, (index) {
              return IconButton(
                icon: widget.bottomNavIcons[index],
                iconSize: 32,
                tooltip: _bottomNavTooltips[index],
                onPressed: () {
                  setState(() {
                    _selectedIndex = index;
                    _pageController.jumpToPage(index);
                  });
                },
                color: _selectedIndex == index
                    ? Theme.of(context).primaryColorDark
                    : Theme.of(context).primaryColorLight,
              );
            }),
          ),
        ),
      ),
    );
  }
}
