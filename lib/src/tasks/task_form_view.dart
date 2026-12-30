import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reminder_app/l10n/app_localizations.dart';

import 'task.dart';
import 'calendar/calendar_widget.dart';
import 'button_time_picker.dart';

typedef OnCreateTask = void Function(Task value);

class TaskFormView extends StatefulWidget {
  const TaskFormView({super.key, this.task, this.onCreateTask});

  static const routeName = '/task';
  final Task? task;
  final OnCreateTask? onCreateTask;

  @override
  State<TaskFormView> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskFormView> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  bool formValidation() {
    //Mellor quedaría acumulando todos os errores e mostralos todos cos bordes rojos
    if (_selectedDate == null) {
      //Mostrar mensaje
      return false;
    }

    if (_selectedTime == null) {
      //Mostrar mensaje
      return false;
    }

    return true;
  }

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController.text = task?.title ?? '';
    _descriptionController.text = task?.description ?? '';
    _selectedDate = task?.dueDate;
    _selectedTime = task == null ? null : TimeOfDay.fromDateTime(task.dueDate);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.createTaskTitle),
        backgroundColor: Theme.of(context).primaryColorLight,
        actions: [
          IconButton(
            onPressed: () {
              if (formValidation()) {
                _selectedDate = DateTime(
                  _selectedDate!.year,
                  _selectedDate!.month,
                  _selectedDate!.day,
                  _selectedTime!.hour,
                  _selectedTime!.minute,
                );

                if (widget.task != null) {
                  // Actualizar tarea existente en Firestore
                  FirebaseFirestore.instance
                      .collection('tasks')
                      .doc(widget.task!.id)
                      .update({
                    'title': _titleController.text,
                    'description': _descriptionController.text,
                    'dueDate': Timestamp.fromDate(_selectedDate!),
                  });
                } else {
                  widget.onCreateTask!(Task(
                      title: _titleController.text,
                      dueDate: _selectedDate!,
                      description: _descriptionController.text,
                      creationDate: DateTime.now()));
                }
                Navigator.pop(context);
              }
            },
            icon: Icon(
              CupertinoIcons.check_mark,
              color: Theme.of(context).textTheme.bodyLarge!.color,
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          const Padding(padding: EdgeInsets.only(top: 8)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
            child: CupertinoTextField(
              controller: _titleController,
              placeholder: AppLocalizations.of(context)!.title,
              padding: const EdgeInsets.all(10),
              maxLength: 35,
              style: Theme.of(context).primaryTextTheme.bodyLarge,
              //decoration: BoxDecoration(border: Border.all(color: Colors.red), borderRadius: const BorderRadius.all(Radius.circular(8))),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            child: CupertinoTextField(
              controller: _descriptionController,
              placeholder: AppLocalizations.of(context)!.description,
              padding: const EdgeInsets.all(10),
              maxLines: 5,
              style: Theme.of(context).primaryTextTheme.bodyLarge,
              textAlign: TextAlign.justify,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
            child: CustomCalendar(
                taskDate: widget.task?.dueDate,
                selectedDateCallBack: (value) => _selectedDate = value),
          ),
          const Padding(padding: EdgeInsets.only(top: 14)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text('${AppLocalizations.of(context)!.time}:'),
              ),
              ButtonTimePicker(
                taskTime: widget.task == null
                    ? null
                    : TimeOfDay.fromDateTime(widget.task!.dueDate),
                selectedTimeCallBack: (value) => _selectedTime = value,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(right: 8.0),
          ),
        ],
      ),
      backgroundColor: Theme.of(context).primaryColor,
    );
  }
}
