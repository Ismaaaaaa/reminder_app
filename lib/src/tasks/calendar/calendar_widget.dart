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
  late DateTime _focusedDay;
  DateTime? _selectedDate;
  
  @override
  void initState() {
    super.initState();
    // Inicializar _focusedDay basado en taskDate o fecha actual
    _focusedDay = widget.taskDate ?? DateTime.now();
  }

  @override
  void didUpdateWidget(CustomCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si taskDate cambió externamente, actualizar _focusedDay
    if (widget.taskDate != oldWidget.taskDate && widget.taskDate != null) {
      setState(() {
        _focusedDay = widget.taskDate!;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    // Validar que focusedDay esté dentro del rango válido
    DateTime focusedDay = _focusedDay;
    if (focusedDay.isBefore(kFirstDay)) {
      focusedDay = kFirstDay;
    } else if (focusedDay.isAfter(kLastDay)) {
      focusedDay = kLastDay;
    }

    return TableCalendar(
      firstDay: kFirstDay,
      lastDay: kLastDay,
      focusedDay: focusedDay,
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
        setState(() {
          _selectedDate = selectedDay;
          _focusedDay = focusedDay;
        });
        widget.selectedDateCallBack!(selectedDay);
      },
      onPageChanged: (focusedDay) {
        // Actualizar _focusedDay cuando el usuario navega entre meses
        setState(() {
          _focusedDay = focusedDay;
        });
      },
    );
  }
}
