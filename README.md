# My Task Calendar

A comprehensive Flutter application that provides a custom calendar interface with task management capabilities, local database storage, and reminder notifications.

## Features

### ✅ **Custom Calendar UI**

- **No third-party calendar packages** - Built from scratch using Flutter widgets
- **Month navigation** - Navigate between months with intuitive controls
- **Visual indicators** - Today's date is highlighted, selected date is clearly marked
- **Task indicators** - Small dots show which days have tasks scheduled
- **Responsive design** - Works on various screen sizes

### ✅ **Task Management**

- **Add tasks** - Create new tasks for specific dates
- **Edit tasks** - Modify existing task details
- **Delete tasks** - Swipe to delete or use the delete button
- **Task completion** - Mark tasks as completed with visual indicators
- **Task details** - Title, description, time, and reminder settings

### ✅ **Local Database Storage**

- **Drift database** - Modern SQLite wrapper for Flutter
- **Persistent storage** - Tasks are saved locally and persist between app sessions
- **Real-time updates** - UI updates automatically when data changes
- **Efficient queries** - Optimized database operations

### ✅ **Reminder Notifications**

- **Local notifications** - Built-in reminder system using `flutter_local_notifications`
- **Scheduled reminders** - Set custom reminder times for tasks
- **Cross-platform** - Works on both Android and iOS
- **Error handling** - Graceful handling of notification failures

### ✅ **User Experience**

- **Intuitive interface** - Clean, modern Material Design
- **Smooth navigation** - Seamless transitions between screens
- **Visual feedback** - Clear indicators for all user actions
- **Error handling** - User-friendly error messages

## Technical Architecture

### **Project Structure**

```
lib/
├── main.dart                 # App entry point and initialization
├── db/
│   └── app_database.dart     # Database configuration and operations
├── models/
│   └── task_model.dart       # Task data model
├── screens/
│   ├── calendar_screen.dart  # Main calendar interface
│   └── task_form_screen.dart # Task creation/editing form
├── utils/
│   └── notification_helper.dart # Notification service
└── widgets/
    └── task_tile.dart        # Reusable task display widget
```

### **Dependencies**

- **drift**: Modern SQLite wrapper for Flutter
- **flutter_local_notifications**: Local notification system
- **intl**: Internationalization and date formatting
- **path_provider**: File system access
- **timezone**: Timezone handling for notifications

## Setup and Installation

### **Prerequisites**

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code with Flutter extensions

### **Installation Steps**

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd my_task_calendar
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Generate database code**

   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the application**
   ```bash
   flutter run
   ```

### **Platform Setup**

#### **Android**

- Minimum SDK: API 21 (Android 5.0)
- No additional setup required

#### **iOS**

- iOS 11.0 or higher
- Add notification permissions to `Info.plist`:
  ```xml
  <key>NSUserNotificationUsageDescription</key>
  <string>This app needs notification permissions to send task reminders.</string>
  ```

## Usage Guide

### **Navigating the Calendar**

1. **Month Navigation**: Use the arrow buttons to move between months
2. **Date Selection**: Tap any date to select it and view its tasks
3. **Today's Date**: Highlighted with a blue border
4. **Task Indicators**: Red dots show days with scheduled tasks

### **Managing Tasks**

1. **Adding Tasks**:

   - Select a date on the calendar
   - Tap "Add Task" button
   - Fill in task details (title required, others optional)
   - Set reminder time if needed
   - Tap "Save Task"

2. **Editing Tasks**:

   - Tap on any task in the list
   - Modify the details as needed
   - Tap "Update Task"

3. **Deleting Tasks**:

   - Swipe left on a task, or
   - Tap the task and use the delete button in the form

4. **Marking as Complete**:
   - Edit a task and check the "Completed" checkbox
   - Completed tasks show with strikethrough text and a green checkmark

### **Setting Reminders**

1. In the task form, tap "Reminder (Optional)"
2. Select the date and time for the reminder
3. The app will send a notification at the specified time
4. Reminders are stored locally and work offline

### **Testing Notifications**

1. Tap the notification bell icon in the app bar to send a test notification
2. If the test notification works, scheduled reminders will also work
3. If the test fails, check your device's notification permissions

### **Notification Troubleshooting**

**If notifications are not working:**

1. **Check App Permissions:**

   - Go to Settings > Apps > My Task Calendar > Permissions
   - Ensure "Notifications" permission is granted

2. **Check Device Settings:**

   - Go to Settings > Notifications > My Task Calendar
   - Enable notifications and ensure "Allow notifications" is turned on

3. **Test Notifications:**

   - Use the test notification button in the app bar
   - Try creating a task with a reminder set for 1-2 minutes in the future

4. **Common Issues:**
   - **Battery optimization**: Disable battery optimization for the app
   - **Do Not Disturb**: Ensure Do Not Disturb mode is not blocking notifications
   - **App background restrictions**: Allow the app to run in the background

## Development Notes

### **Database Schema**

```sql
CREATE TABLE tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT,
  date TEXT NOT NULL, -- Format: yyyy-MM-dd
  time TEXT, -- Format: HH:mm
  isCompleted BOOLEAN DEFAULT FALSE,
  reminder DATETIME
);
```

### **State Management**

- Uses Flutter's built-in `StatefulWidget` for local state
- Database streams provide real-time updates
- No external state management libraries required

### **Error Handling**

- Database operations wrapped in try-catch blocks
- User-friendly error messages via SnackBar
- Graceful degradation for notification failures

## Future Enhancements

### **Planned Features**

- [ ] Google Calendar integration
- [ ] Task categories and tags
- [ ] Recurring tasks
- [ ] Task search and filtering
- [ ] Data export/import
- [ ] Dark theme support
- [ ] Widget support for home screen

### **Technical Improvements**

- [ ] Unit and widget tests
- [ ] Performance optimization
- [ ] Accessibility improvements
- [ ] Internationalization (i18n)

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues and questions:

1. Check the existing issues
2. Create a new issue with detailed information
3. Include device information and steps to reproduce

---

**Built with ❤️ using Flutter**
