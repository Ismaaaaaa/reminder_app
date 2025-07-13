import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:reminder_app/src/calendar/main_calendar_widget.dart';

class CalendarView extends StatelessWidget{
  const CalendarView({super.key});

  static const routeName = '/calendar';

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.calendar),
        titleTextStyle: Theme.of(context).textTheme.headlineMedium,
        backgroundColor: Theme.of(context).primaryColorLight,
        centerTitle: true,
      ),
      backgroundColor: Theme.of(context).primaryColor,
      body: const MainCalendar(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColorLight,
        onPressed: ()  async {
        },
        tooltip: AppLocalizations.of(context)!.tooltipFloatingActionButton,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}