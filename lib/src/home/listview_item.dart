import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:reminder_app/src/tasks/task.dart';
import 'package:reminder_app/src/tasks/task_form_view.dart';

class ListViewItem extends StatefulWidget {
  const ListViewItem({
    super.key,
    required this.task,
    required this.index,
    this.onDelete,
    this.onTaskChanged,
  });

  final Task task;
  final int index;
  final Function(String id)? onDelete;
  final VoidCallback? onTaskChanged;
  
  @override
  State<ListViewItem> createState() => _ListViewItemState();
}

class _ListViewItemState extends State<ListViewItem> {
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('list_view_item_${widget.index}'),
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
        onTap: () async {
          if (_isNavigating) return; // evita taps dobles
          _isNavigating = true;
          await Navigator.pushNamed(
            context,
            TaskFormView.routeName,
            arguments: widget.task,
          );

          // Notificar que la tarea cambió
          widget.onTaskChanged?.call();

          setState(() {
            _isNavigating = false;
          });
        },
        textColor: Colors.black,
        title: Text(widget.task.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        subtitle: Text(
          'Deadline at: ${DateFormat.yMd(Localizations.localeOf(context).toString()).format(widget.task.dueDate)} ${DateFormat.Hm(Localizations.localeOf(context).toString()).format(widget.task.dueDate)}',
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        trailing: widget.onDelete != null
            ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.grey),
                onPressed: () {
                  widget.onDelete!(widget.task.id!);
                },
              )
            : null,
      ),
    );
  }
}
