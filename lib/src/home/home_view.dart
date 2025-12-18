import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:reminder_app/l10n/app_localizations.dart';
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
  late List<Task> _taskList;
  late List<Task> _filteredTaskList;
  bool _isLoading = false;
  final int _limit = 10;
  bool _hasMore = true;
  final Set<String> _loadedTaskIds = {};
  DocumentSnapshot? _lastDocument;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _taskList = [];
    _filteredTaskList = [];
    _searchController.addListener(_filterTasks);
    _resetAndLoadTasks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Filtra las tareas según el texto de búsqueda
  void _filterTasks() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredTaskList = List.from(_taskList);
      } else {
        _filteredTaskList = _taskList
            .where((task) => task.title.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  /// Agrupa tareas por mes/año
  Map<String, List<Task>> _groupTasksByMonth(List<Task> tasks) {
    final grouped = <String, List<Task>>{};
    
    for (var task in tasks) {
      final monthKey = DateFormat('MMMM yyyy', Localizations.localeOf(context).toString()).format(task.dueDate);
      // Capitalizar la primera letra
      final capitalizedMonthKey = _capitalizeFirstLetter(monthKey);
      grouped.putIfAbsent(capitalizedMonthKey, () => []);
      grouped[capitalizedMonthKey]!.add(task);
    }
    
    return grouped;
  }

  /// Capitaliza la primera letra de un string
  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  /// Construye la lista agrupada por meses
  Widget _buildGroupedTasksList() {
    final groupedTasks = _groupTasksByMonth(_filteredTaskList);
    final months = groupedTasks.keys.toList();

    return ListView.builder(
      itemCount: months.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, monthIndex) {
        if (monthIndex == months.length) {
          return _isLoading
              ? const Padding(
                  padding: EdgeInsets.only(top: 24.0),
                  child: Center(child: CircularProgressIndicator()),
                )
              : const SizedBox();
        }

        final month = months[monthIndex];
        final tasksInMonth = groupedTasks[month]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header del mes
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                month,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // Tareas del mes
            ...tasksInMonth.asMap().entries.map((entry) {
              final index = entry.key;
              final task = entry.value;
              return ListViewItem(
                task: task,
                index: index,
                onDelete: _deleteTask,
                onTaskChanged: () {
                  _resetAndLoadTasks();
                },
              );
            }),
          ],
        );
      },
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 18),
    );
  }

  /// Reinicia la lista y carga las tareas desde cero
  Future<void> _resetAndLoadTasks() async {
    _taskList.clear();
    _filteredTaskList.clear();
    _loadedTaskIds.clear();
    _lastDocument = null;
    _hasMore = true;
    await _getTasks();
  }

  /// Obtiene las tareas desde Firestore con paginación
  Future<void> _getTasks() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    try {
      Query query = FirebaseFirestore.instance
          .collection('tasks')
          .where('userId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
          .orderBy('dueDate', descending: false)
          .limit(_limit);

      // Si tenemos un último documento, continuar desde allí
      if (_lastDocument != null) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        _lastDocument = snapshot.docs.last;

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
            _taskList.add(task);
          }
        }
      }

      if (snapshot.docs.length < _limit) {
        _hasMore = false;
      }

      // Actualizar lista filtrada después de cargar nuevas tareas
      _filterTasks();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading tasks: $e')),
        );
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteTask(String id) async {
    try {
      await FirebaseFirestore.instance.collection('tasks').doc(id).delete();
      setState(() {
        _taskList.removeWhere((task) => task.id == id);
        _filteredTaskList.removeWhere((task) => task.id == id);
        _loadedTaskIds.remove(id);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting task: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: CupertinoSearchTextField(
          controller: _searchController,
          prefixIcon: const Icon(CupertinoIcons.search),
          placeholder: AppLocalizations.of(context)!.searchBarPlaceholder,
          placeholderStyle: Theme.of(context).textTheme.bodyLarge,
          onChanged: (_) {
            _filterTasks();
          },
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
        child: _filteredTaskList.isEmpty && !_isLoading
            ? Padding(padding:  const EdgeInsets.all(24.0),
                child: Center(
                  child: Text(
                    AppLocalizations.of(context)!.noTasksMessage,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : _buildGroupedTasksList(),
      ),
      backgroundColor: Theme.of(context).primaryColor,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColorLight,
        onPressed: () async {
          await Navigator.pushNamed(context, TaskFormView.routeName);
          await _resetAndLoadTasks();
        },
        tooltip: AppLocalizations.of(context)!.tooltipFloatingActionButton,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
