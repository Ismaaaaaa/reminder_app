import 'package:flutter/material.dart';
import 'package:reminder_app/src/tasks/task.dart';
import 'package:reminder_app/src/tasks/task_form_view.dart';

class ListViewItem extends StatefulWidget {
  const ListViewItem({super.key, required this.task, required this.index});

  final Task task;
  final int index;
  
  @override
  State<ListViewItem> createState() => _ListViewItemState();
}

class _ListViewItemState extends State<ListViewItem>{
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Navigator.pushNamed(
          context,
          TaskFormView.routeName,
          arguments: <String, int>{'index': widget.index},
        );
        setState(() {});
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(4, 3),
            )
          ],
        ),
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          textColor: Colors.black,
          title: Text(widget.task.title),
          subtitle: LinearProgressIndicator(
            value: widget.task.progressValue,
            color: Theme.of(context).primaryColorDark,
            backgroundColor: Theme.of(context).primaryColorLight,
            borderRadius: BorderRadius.circular(8),
            minHeight: 6,
          ),
        ),
      ),
    );
  }
}