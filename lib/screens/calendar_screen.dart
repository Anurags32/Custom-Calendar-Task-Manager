import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../screens/task_form_screen.dart';
import '../db/app_database.dart';
import '../widgets/task_tile.dart';
import '../utils/notification_helper.dart';

class CalendarScreen extends StatefulWidget {
  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  late AppDatabase _database;
  int _refreshKey = 0;

  @override
  void initState() {
    super.initState();
    _database = AppDatabase();
  }

  @override
  void dispose() {
    _database.close();
    super.dispose();
  }

  List<DateTime> getCurrentMonthDays() {
    final firstDay = DateTime(_selectedDate.year, _selectedDate.month, 1);
    final lastDay = DateTime(_selectedDate.year, _selectedDate.month + 1, 0);

    final firstWeekday = firstDay.weekday;

    final daysFromPreviousMonth = firstWeekday - 1;

    List<DateTime> days = [];

    if (daysFromPreviousMonth > 0) {
      final lastDayOfPreviousMonth =
          DateTime(_selectedDate.year, _selectedDate.month, 0);
      final startDay = lastDayOfPreviousMonth.day - daysFromPreviousMonth + 1;

      for (int i = startDay; i <= lastDayOfPreviousMonth.day; i++) {
        days.add(DateTime(_selectedDate.year, _selectedDate.month - 1, i));
      }
    }

    for (int i = 1; i <= lastDay.day; i++) {
      days.add(DateTime(_selectedDate.year, _selectedDate.month, i));
    }

    // Add days from next month to complete the grid
    final remainingDays = 42 - days.length; // 6 rows * 7 days = 42
    for (int i = 1; i <= remainingDays; i++) {
      days.add(DateTime(_selectedDate.year, _selectedDate.month + 1, i));
    }

    return days;
  }

  void _previousMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
    });
  }

  Future<void> _testNotification() async {
    final success = await NotificationService.showImmediateNotification(
      id: 999,
      title: 'Test Notification',
      body:
          'This is a test notification to verify that notifications are working!',
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Test notification sent successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Failed to send test notification. Please check notification permissions.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _testScheduledNotification() async {
    final success = await NotificationService.testScheduledNotification(
      id: 998,
      title: 'Test Scheduled Notification',
      body: 'This is a test scheduled notification (10 seconds delay)!',
      delaySeconds: 10,
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Test scheduled notification set! Check in 10 seconds.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to schedule test notification.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _printDebugInfo() {
    NotificationService.printTimezoneInfo();
    NotificationService.printExactAlarmInfo();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Debug info printed to console'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _forceRefreshCalendar() {
    _forceRefresh();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Calendar refreshed'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _showPendingNotifications() async {
    final pending = await NotificationService.getPendingNotifications();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pending notifications: ${pending.length}'),
        duration: Duration(seconds: 3),
      ),
    );
    print('Pending notifications: ${pending.length}');
    for (var notification in pending) {
      print('ID: ${notification.id}, Title: ${notification.title}');
    }
  }

  void _forceRefresh() {
    setState(() {
      _refreshKey++;
    });
  }

  Future<void> _refreshAfterTaskOperation() async {
    await Future.delayed(Duration(milliseconds: 300));
    _forceRefresh();
  }

  @override
  Widget build(BuildContext context) {
    final days = getCurrentMonthDays();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('My Task Calendar'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () => _testNotification(),
            tooltip: 'Test Immediate Notification',
          ),
          // IconButton(
          //   icon: Icon(Icons.schedule),
          //   onPressed: () => _testScheduledNotification(),
          //   tooltip: 'Test Scheduled Notification (10s)',
          // ),
          // IconButton(
          //   icon: Icon(Icons.info),
          //   onPressed: () => _printDebugInfo(),
          //   tooltip: 'Debug Info',
          // ),
          // IconButton(
          //   icon: Icon(Icons.list),
          //   onPressed: () => _showPendingNotifications(),
          //   tooltip: 'Show Pending Notifications',
          // ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => _forceRefreshCalendar(),
            tooltip: 'Refresh Calendar',
          ),
        ],
      ),
      body: Column(
        children: [
          // Month navigation
          Container(
            padding: EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _previousMonth,
                  icon: Icon(Icons.chevron_left),
                ),
                Text(
                  DateFormat('MMMM yyyy').format(_selectedDate),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                IconButton(
                  onPressed: _nextMonth,
                  icon: Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),

          // Weekday headers
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                  .map((day) => Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            day,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),

          // Calendar grid
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: 1,
                ),
                itemCount: days.length,
                itemBuilder: (context, index) {
                  final day = days[index];
                  final isCurrentMonth = day.month == _selectedDate.month;
                  final isSelected = DateFormat('yyyy-MM-dd').format(day) ==
                      DateFormat('yyyy-MM-dd').format(_selectedDate);
                  final isToday = DateFormat('yyyy-MM-dd').format(day) ==
                      DateFormat('yyyy-MM-dd').format(DateTime.now());

                  return GestureDetector(
                    onTap: () => setState(() => _selectedDate = day),
                    child: Container(
                      margin: EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.blue
                            : isToday
                                ? Colors.blue.withValues(alpha: 0.1)
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: isToday
                            ? Border.all(color: Colors.blue, width: 2)
                            : null,
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Text(
                              DateFormat('d').format(day),
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : isCurrentMonth
                                        ? Colors.black
                                        : Colors.grey,
                                fontWeight: isToday
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          // Task indicator
                          if (isCurrentMonth)
                            StreamBuilder<List<Task>>(
                              key: ValueKey(
                                  'task_indicator_${day.day}_${_refreshKey}'),
                              stream: _database.watchTasksForDate(
                                  DateFormat('yyyy-MM-dd').format(day)),
                              builder: (context, snapshot) {
                                if (snapshot.hasData &&
                                    snapshot.data!.isNotEmpty) {
                                  return Positioned(
                                    bottom: 4,
                                    right: 4,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  );
                                }
                                return SizedBox.shrink();
                              },
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Selected date tasks
          Container(
            height: 500,
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tasks for ${DateFormat('MMM dd, yyyy').format(_selectedDate)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            _forceRefresh(); // Manual refresh
                          },
                          icon: Icon(Icons.refresh),
                          tooltip: 'Refresh',
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TaskFormScreen(
                                  date: _selectedDate,
                                  onTaskModified: _refreshAfterTaskOperation,
                                ),
                              ),
                            );
                            if (result == true) {
                              await _refreshAfterTaskOperation();
                            }
                          },
                          icon: Icon(Icons.add),
                          label: Text('Add Task'),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Expanded(
                  child: StreamBuilder<List<Task>>(
                    key: ValueKey(
                        'task_list_${_selectedDate.day}_${_refreshKey}'),
                    stream: _database.watchTasksForDate(
                        DateFormat('yyyy-MM-dd').format(_selectedDate)),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Text('Error: ${snapshot.error}'),
                        );
                      }

                      final tasks = snapshot.data ?? [];

                      if (tasks.isEmpty) {
                        return Center(
                          child: Text(
                            'No tasks for this date',
                            style: TextStyle(color: Colors.grey),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return Dismissible(
                            key: Key(task.id.toString()),
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: EdgeInsets.only(right: 16),
                              child: Icon(Icons.delete, color: Colors.white),
                            ),
                            direction: DismissDirection.endToStart,
                            onDismissed: (direction) async {
                              // Cancel notification if exists
                              await NotificationService.cancelNotification(
                                  task.id);
                              await _database.deleteTask(task.id);
                              // Force refresh after deletion
                              await _refreshAfterTaskOperation();
                            },
                            child: TaskTile(
                              title: task.title,
                              description: task.description,
                              time: task.time,
                              isCompleted: task.isCompleted,
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TaskFormScreen(
                                      date: _selectedDate,
                                      task: task,
                                      onTaskModified:
                                          _refreshAfterTaskOperation,
                                    ),
                                  ),
                                );
                                if (result == true) {
                                  await _refreshAfterTaskOperation();
                                }
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
