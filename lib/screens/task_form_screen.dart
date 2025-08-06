import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:drift/drift.dart';
import '../db/app_database.dart';
import '../utils/notification_helper.dart';

class TaskFormScreen extends StatefulWidget {
  final DateTime date;
  final Task? task; // For editing existing tasks
  final VoidCallback? onTaskModified; // Callback when task is modified

  const TaskFormScreen({
    required this.date,
    this.task,
    this.onTaskModified,
  });

  @override
  _TaskFormScreenState createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _selectedTime;
  DateTime? _selectedReminder;
  bool _isCompleted = false;
  late AppDatabase _database;

  @override
  void initState() {
    super.initState();
    _database = AppDatabase();

    // Pre-fill form if editing existing task
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description ?? '';
      _selectedTime = widget.task!.time != null
          ? DateFormat('HH:mm').parse(widget.task!.time!)
          : null;
      _selectedReminder = widget.task!.reminder;
      _isCompleted = widget.task!.isCompleted;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _database.close();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime != null
          ? TimeOfDay.fromDateTime(_selectedTime!)
          : TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = DateTime(
          widget.date.year,
          widget.date.month,
          widget.date.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _selectReminder() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedReminder ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (picked != null) {
      final TimeOfDay? timePicked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (timePicked != null) {
        setState(() {
          _selectedReminder = DateTime(
            picked.year,
            picked.month,
            picked.day,
            timePicked.hour,
            timePicked.minute,
          );
        });
      }
    }
  }

  Future<void> _saveTask() async {
    if (_formKey.currentState!.validate()) {
      final dateString = DateFormat('yyyy-MM-dd').format(widget.date);
      final timeString = _selectedTime != null
          ? DateFormat('HH:mm').format(_selectedTime!)
          : null;

      final task = TasksCompanion(
        title: Value(_titleController.text),
        description: Value(_descriptionController.text.isEmpty
            ? null
            : _descriptionController.text),
        date: Value(dateString),
        time: Value(timeString),
        reminder: Value(_selectedReminder),
        isCompleted: Value(_isCompleted),
      );

      try {
        if (widget.task != null) {
          // Update existing task
          final updatedTask = Task(
            id: widget.task!.id,
            title: _titleController.text,
            description: _descriptionController.text.isEmpty
                ? null
                : _descriptionController.text,
            date: dateString,
            time: timeString,
            reminder: _selectedReminder,
            isCompleted: _isCompleted,
          );
          await _database.updateTask(updatedTask);

          // Cancel old notification if exists and schedule new one
          await NotificationService.cancelNotification(widget.task!.id);

          if (_selectedReminder != null) {
            final success = await NotificationService.showNotification(
              id: widget.task!.id,
              title: _titleController.text,
              body: _descriptionController.text.isEmpty
                  ? 'Task reminder'
                  : _descriptionController.text,
              scheduledDate: _selectedReminder!,
            );

            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Task updated and reminder rescheduled!'),
                  backgroundColor: Colors.green,
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Task updated but reminder scheduling failed. Please check notification permissions.'),
                  backgroundColor: Colors.orange,
                ),
              );
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Task updated successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          // Insert new task
          final id = await _database.insertTask(task);

          // Schedule notification if reminder is set
          if (_selectedReminder != null) {
            final success = await NotificationService.showNotification(
              id: id,
              title: _titleController.text,
              body: _descriptionController.text.isEmpty
                  ? 'Task reminder'
                  : _descriptionController.text,
              scheduledDate: _selectedReminder!,
            );

            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Task saved and reminder scheduled!'),
                  backgroundColor: Colors.green,
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Task saved but reminder scheduling failed. Please check notification permissions.'),
                  backgroundColor: Colors.orange,
                ),
              );
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Task saved successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }

        // Notify parent about task modification
        widget.onTaskModified?.call();
        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateString = DateFormat('yyyy-MM-dd').format(widget.date);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task != null ? 'Edit Task' : 'Add Task'),
        actions: [
          if (widget.task != null)
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: () => _deleteTask(),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Date: $dateString',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Task Title *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a task title';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 16),
              ListTile(
                title: Text('Time (Optional)'),
                subtitle: Text(_selectedTime != null
                    ? DateFormat('HH:mm').format(_selectedTime!)
                    : 'No time set'),
                trailing: Icon(Icons.access_time),
                onTap: _selectTime,
              ),
              SizedBox(height: 16),
              ListTile(
                title: Text('Reminder (Optional)'),
                subtitle: Text(_selectedReminder != null
                    ? DateFormat('yyyy-MM-dd HH:mm').format(_selectedReminder!)
                    : 'No reminder set'),
                trailing: Icon(Icons.alarm),
                onTap: _selectReminder,
              ),
              SizedBox(height: 16),
              if (widget.task != null)
                CheckboxListTile(
                  title: Text('Completed'),
                  value: _isCompleted,
                  onChanged: (value) {
                    setState(() {
                      _isCompleted = value ?? false;
                    });
                  },
                ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveTask,
                child: Text(widget.task != null ? 'Update Task' : 'Save Task'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Task'),
        content: Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // Cancel notification if exists
        await NotificationService.cancelNotification(widget.task!.id);

        await _database.deleteTask(widget.task!.id);
        // Notify parent about task modification
        widget.onTaskModified?.call();
        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
