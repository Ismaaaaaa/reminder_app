import 'package:flutter/material.dart';
import 'listview_item.dart';
import '../tasks/task.dart';

class MainListView extends StatelessWidget {
  const MainListView({super.key, this.taskList = const <Task>[]});

  final List<Task> taskList;
  
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      restorationId: "main_list_view",
      itemCount: taskList.length,
      itemBuilder:  (context, index){
        final task = taskList[index];

        return ListViewItem(task: task, index: index,);
      },
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 18),
    );
  }
}

