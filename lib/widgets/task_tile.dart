import 'package:flutter/material.dart';

class TaskTile extends StatelessWidget {
  final String title;
  final String? description;
  final String? time;
  final bool isCompleted;
  final VoidCallback? onTap;

  const TaskTile({
    required this.title,
    this.description,
    this.time,
    this.isCompleted = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        title: Text(
          title,
          style: TextStyle(
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: description != null ? Text(description!) : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (time != null)
              Text(
                time!,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            if (isCompleted)
              Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 20,
              ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
