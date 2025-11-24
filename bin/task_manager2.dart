// Main entry point for Task Manager application
import 'dart:io';

import 'package:task_manager2/result.dart';
import 'package:task_manager2/task.dart';
import 'package:task_manager2/task_manager.dart';

// Make main async to use await
Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  await runApp();
}

// Returns Dart runtime version information
String getDartVersion() {
  return 'Dart ${Platform.version.split(' ')[0]}';
}

// Main application logic
Future<void> runApp() async {
  final manager = TaskManager();
  while (true) {
    print('\n--- Task Manager Menu ---');
    print('1. Add Task');
    print('2. List All Tasks');
    print('3. Find Task by ID');
    print('4. Update Task');
    print('5. Delete Task');
    print('6. Exit');
    stdout.write('Select an option: ');
    final input = stdin.readLineSync();
    switch (input) {
      case '1':
        stdout.write('Enter Task ID: ');
        final id = stdin.readLineSync() ?? '';
        stdout.write('Enter Title: ');
        final title = stdin.readLineSync() ?? '';
        stdout.write('Enter Description (optional): ');
        final desc = stdin.readLineSync() ?? '';
        stdout.write('Enter Due Date (YYYY-MM-DD, optional): ');
        final dueInput = stdin.readLineSync();
        DateTime? dueDate;
        if (dueInput != null && dueInput.isNotEmpty) {
          try {
            dueDate = DateTime.parse(dueInput);
          } catch (_) {
            print('Invalid date format.');
          }
        }
        final result = manager.addTaskSafe(Task(id: id, title: title, description: desc, dueDate: dueDate));
        result.onSuccess((task) => print('Task added: $task'));
        result.onFailure((error) => print('Error: $error'));
        break;
      case '2':
        print('\nAll Tasks:');
        if (manager.allTasks.isEmpty) {
          print('No tasks found.');
        } else {
          for (final task in manager.allTasks) {
            print(task);
          }
        }
        break;
      case '3':
        stdout.write('Enter Task ID to find: ');
        final id = stdin.readLineSync() ?? '';
        final result = manager.findTaskSafe(id);
        result.onSuccess((task) => print('Found: $task'));
        result.onFailure((error) => print('Error: $error'));
        break;
      case '4':
        stdout.write('Enter Task ID to update: ');
        final id = stdin.readLineSync() ?? '';
        final result = manager.findTaskSafe(id);
        if (result.isSuccess) {
          final task = result.valueOrNull!;
          stdout.write('New Title (leave blank to keep "${task.title}"): ');
          final newTitle = stdin.readLineSync();
          if (newTitle != null && newTitle.isNotEmpty) task.title = newTitle;
          stdout.write('New Description (leave blank to keep): ');
          final newDesc = stdin.readLineSync();
          if (newDesc != null && newDesc.isNotEmpty) task.description = newDesc;
          stdout.write('New Due Date (YYYY-MM-DD, leave blank to keep): ');
          final newDue = stdin.readLineSync();
          if (newDue != null && newDue.isNotEmpty) {
            try {
              task.dueDate = DateTime.parse(newDue);
            } catch (_) {
              print('Invalid date format.');
            }
          }
          stdout.write('Mark as completed? (y/n): ');
          final comp = stdin.readLineSync();
          if (comp != null && comp.toLowerCase() == 'y') task.isCompleted = true;
          print('Task updated: $task');
        } else {
          print('Error: ${result.errorOrNull}');
        }
        break;
      case '5':
        stdout.write('Enter Task ID to delete: ');
        final id = stdin.readLineSync() ?? '';
        final result = manager.removeTaskSafe(id);
        result.onSuccess((msg) => print(msg));
        result.onFailure((error) => print('Error: $error'));
        break;
      case '6':
        print('Exiting Task Manager.');
        return;
      default:
        print('Invalid option. Please try again.');
    }
  }
}
