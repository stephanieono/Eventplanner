import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/task.dart';
import 'month.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({Key? key}) : super(key: key);

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  double? _deviceHeight, _deviceWidth;
  String? content;
  Box? _box;

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: _deviceHeight! * 0.1,
        backgroundColor: Colors.pinkAccent,
        leading: const BackButton(color: Colors.white),
        title: const Text(
          "Events Planned",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        actions: [
          Row(
            children: const [
              Icon(Icons.schedule, color: Colors.white),
              SizedBox(width: 6),
              Text(
                "Schedule",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 16),
            ],
          ),
        ],
      ),
      body: _tasksWidget(),
      floatingActionButton: FloatingActionButton(
        onPressed: displayTaskPop,
        backgroundColor: Colors.pinkAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _todoList() {
    List tasks = _box!.values.toList();
    List fullMonth = months().values.toList();

    return ListView.builder(
      itemCount: tasks.length,
      padding: const EdgeInsets.only(top: 8),
      itemBuilder: (BuildContext context, int index) {
        var task = Task.fromMap(tasks[index]);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: InkWell(
            onTap: () {
              task.done = !task.done;
              _box!.putAt(index, task.toMap());
              setState(() {});
            },
            child: Row(
              children: [
                Checkbox(
                  value: task.done,
                  onChanged: (_) {
                    task.done = !task.done;
                    _box!.putAt(index, task.toMap());
                    setState(() {});
                  },
                  side: const BorderSide(color: Colors.pinkAccent),
                  activeColor: Colors.pink,
                  checkColor: Colors.white,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.todo,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: task.done ? Colors.grey : Colors.pinkAccent,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${fullMonth.elementAt(task.timeStamp.month - 1)} ${task.timeStamp.day}, "
                        "${task.timeStamp.year} • "
                        "${task.timeStamp.hour > 12 ? task.timeStamp.hour - 12 : task.timeStamp.hour}:${task.timeStamp.minute.toString().padLeft(2, '0')} "
                        "${task.timeStamp.hour >= 12 ? 'PM' : 'AM'}",
                        style: TextStyle(
                          color: Colors.pink,
                          fontSize: 14,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  color: Colors.white,
                  icon: const Icon(Icons.more_vert, color: Colors.pinkAccent),
                  onSelected: (value) {
                    if (value == "delete") {
                      _box!.deleteAt(index);
                      setState(() {});
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: "edit",
                      child: Text("Edit todo"),
                    ),
                    const PopupMenuItem(
                      value: "editdate",
                      child: Text("Edit date & time"),
                    ),
                    const PopupMenuItem(
                      value: "delete",
                      child: Text(
                        "Delete",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tasksWidget() {
    return FutureBuilder(
      future: Hive.openBox("tasks"),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.hasData) {
          _box = snapshot.data;
          return _todoList();
        } else {
          return const Center(
            child: CircularProgressIndicator(color: Colors.pinkAccent),
          );
        }
      },
    );
  }

  void displayTaskPop() {
    showDialog(
      context: context,
      builder: (BuildContext _context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            "Add a ToDo",
            style: TextStyle(color: Colors.pinkAccent),
          ),
          content: TextField(
            autofocus: true,
            onSubmitted: (value) {
              if (content != null && content!.trim().isNotEmpty) {
                var task = Task(
                  todo: content!,
                  timeStamp: DateTime.now(),
                  done: false,
                );
                _box!.add(task.toMap());
                setState(() {});
                Navigator.pop(context);
              }
            },
            onChanged: (value) {
              content = value;
            },
            decoration: const InputDecoration(
              hintText: "Enter task",
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.pinkAccent),
              ),
            ),
          ),
        );
      },
    );
  }
}
