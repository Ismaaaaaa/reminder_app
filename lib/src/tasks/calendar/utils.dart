import 'dart:collection';

import 'package:reminder_app/src/tasks/task.dart';
import 'package:table_calendar/table_calendar.dart';

/// Example events.
///
/// Using a [LinkedHashMap] is highly recommended if you decide to use a map.
final kEvents = LinkedHashMap<DateTime, List<Task>>(
  equals: isSameDay,
  hashCode: getHashCode,
)..addAll(_kEventSource);

final _kEventSource = {
  for (var item in List.generate(50, (index) => index))
    DateTime.utc(kFirstDay.year, kFirstDay.month, item * 5): List.generate(
      item % 4 + 1,
      (index) => Task(
        id: "${index + 2}",
        title: 'Event $item | ${index + 1}',
        dueDate: DateTime.utc(kFirstDay.year, kFirstDay.month, item * 5),
        creationDate: DateTime.now()
      ),
    )
}..addAll({
    kToday: [
      Task(
          id: '0',
          title: "Today's Event 1",
          dueDate: DateTime.now(),
          creationDate: DateTime.now()),
      Task(
          id: '1',
          title: "Today's Event 2",
          dueDate: DateTime.now(),
          creationDate: DateTime.now()),
    ],
  });

int getHashCode(DateTime key) {
  return key.day * 1000000 + key.month * 10000 + key.year;
}

/// Returns a list of [DateTime] objects from [first] to [last], inclusive.
List<DateTime> daysInRange(DateTime first, DateTime last) {
  final dayCount = last.difference(first).inDays + 1;
  return List.generate(
    dayCount,
    (index) => DateTime.utc(first.year, first.month, first.day + index),
  );
}

final kToday = DateTime.now();
final kFirstDay = DateTime(kToday.year, kToday.month, 1).subtract(const Duration(days: 365));
final kLastDay = kToday.add(const Duration(days: 365));
