import 'package:flutter/widgets.dart';

class CalendarView extends StatelessWidget{
  const CalendarView({super.key});

  static const routeName = '/calendar';

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Center(
        child: Text(
          "Calendar View",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}