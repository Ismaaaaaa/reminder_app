import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'utils.dart';

typedef SelectedDateCallBack = void Function(DateTime? value); //Callback definition

class CustomCalendar extends StatefulWidget {
  const CustomCalendar({super.key, this.taskDate, this.selectedDateCallBack});

  final DateTime? taskDate;
  final SelectedDateCallBack? selectedDateCallBack;

  @override
  State<CustomCalendar> createState() => _CustomCalendarState();
}

class _CustomCalendarState extends State<CustomCalendar> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDate;
  
  @override
  Widget build(BuildContext context) {
    return TableCalendar(
      firstDay: kFirstDay,
      lastDay: kLastDay,
      focusedDay: widget.taskDate??_focusedDay,
      calendarFormat: CalendarFormat.month,
      availableGestures: AvailableGestures.horizontalSwipe,
      locale: Localizations.localeOf(context).toString(),
      startingDayOfWeek: Localizations.localeOf(context).toString() == 'en'?StartingDayOfWeek.sunday:StartingDayOfWeek.monday,
      headerStyle: const HeaderStyle(
        formatButtonVisible: false,
      ),
      selectedDayPredicate: (day) {
        // Use `selectedDayPredicate` to determine which day is currently selected.
        // If this returns true, then `day` will be marked as selected.

        // Using `isSameDay` is recommended to disregard
        // the time-part of compared DateTime objects.
        return isSameDay(_selectedDate ?? widget.taskDate, day);
      },
      onDaySelected: (selectedDay, focusedDay) {
        if (!isSameDay(selectedDay, _selectedDate)) {
          // Call `setState()` when updating the selected day
          setState(() {
            _selectedDate = selectedDay;
            _focusedDay = focusedDay;
          });
          widget.selectedDateCallBack!(selectedDay);
        }
      },
      onPageChanged: (focusedDay) {
        // No need to call `setState()` here
        _focusedDay = focusedDay;
      },
    );
  }
}
