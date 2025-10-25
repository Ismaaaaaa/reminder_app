import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reminder_app/src/home/listview_item.dart';
import 'package:reminder_app/src/settings/settings_controller.dart';
import 'package:reminder_app/src/tasks/task_form_view.dart';
import 'package:reminder_app/src/tasks/task.dart';

class HomeView extends StatefulWidget {
  const HomeView(
      {super.key,
      required this.settingsController,
      this.taskList = const <Task>[],
      });

  static const routeName = '/home';
  final SettingsController settingsController;
  final List<Task> taskList;

  @override
  State<StatefulWidget> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>{
  bool _isLoading = false;
  final int _limit = 10;
  bool _hasMore = true;
  final Set<String> _loadedTaskIds = {};

  @override
  void initState() {
    super.initState();
    _getTasks();
  }

  /// Fetches tasks from Firestore in a paginated manner.
  /// It retrieves a limited number of tasks at a time and updates the state accordingly.
Future<void> _getTasks() async {
  if (_isLoading || !_hasMore) return;
  setState(() => _isLoading = true);

  Query query = FirebaseFirestore.instance
      .collection('tasks')
      .where('userId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
      .orderBy('dueDate', descending: true)
      .limit(_limit);

  final snapshot = await query.get();

  if (snapshot.docs.isNotEmpty) {
    for (var doc in snapshot.docs) {
      if (!_loadedTaskIds.contains(doc.id)) {
        _loadedTaskIds.add(doc.id);
        final task = Task(
          id: doc.id,
          title: doc['title'] ?? 'No Title',
          description: doc['description'] ?? '',
          dueDate: (doc['dueDate'] as Timestamp).toDate(),
          creationDate: (doc['creationDate'] as Timestamp).toDate(),
        );
        widget.taskList.add(task);
      }
    }
  }

  widget.taskList.sort((a, b) => a.dueDate.compareTo(b.dueDate));

  if (snapshot.docs.length < _limit) {
    _hasMore = false;
  }

  setState(() => _isLoading = false);
}

  Future<void> _deleteTask(String id) async {
    await FirebaseFirestore.instance.collection('tasks').doc(id).delete();
    widget.taskList.removeWhere((task) => task.id == id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: CupertinoSearchTextField(
          prefixIcon: const Icon(CupertinoIcons.search),
          placeholder: AppLocalizations.of(context)!.searchBarPlaceholder,
          placeholderStyle: Theme.of(context).textTheme.bodyLarge,
        ),
        backgroundColor: Theme.of(context).primaryColorLight,
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          if (!_isLoading && _hasMore && scrollInfo.metrics.pixels ==
              scrollInfo.metrics.maxScrollExtent) {
            _getTasks();
          }
          return false;
        },
        child: ListView.builder(
          itemCount: widget.taskList.length + 1,
          itemBuilder: (context, index) {
            if (index < widget.taskList.length) {
              return ListViewItem(task: widget.taskList[index], index: index, onDelete: _deleteTask,);
            } else {
              return _isLoading
                  ? const Padding(
                      padding: EdgeInsets.only(top: 24.0),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : const SizedBox();
            }
          },
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 18),
        ),
      ),
      backgroundColor: Theme.of(context).primaryColor,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColorLight,
        onPressed: () async {
          await Navigator.pushNamed(context, TaskFormView.routeName);
          _hasMore = true;
          await _getTasks();
        },
        tooltip: AppLocalizations.of(context)!.tooltipFloatingActionButton,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
