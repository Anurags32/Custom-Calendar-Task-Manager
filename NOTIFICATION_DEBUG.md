# Notification Debugging Guide

## Problem Description

The user reports that immediate notifications work (test button), but scheduled notifications fail with "Task saved but reminder scheduling failed" error.

**SOLUTION FOUND:** The error was `PlatformException(exact_alarms_not_permitted, Exact alarms are not permitted, null, null)`. This has been fixed by:

1. **Added required permissions** to AndroidManifest.xml
2. **Changed scheduling mode** from `exactAllowWhileIdle` to `inexactAllowWhileIdle`
3. **Added proper error handling** for alarm permissions

## Debugging Steps

### 1. Test Immediate Notifications

- Tap the notification bell icon (🔔) in the app bar
- Should show immediate notification
- If this fails, check device permissions

### 2. Test Scheduled Notifications

- Tap the schedule icon (⏰) in the app bar
- Should schedule a notification for 10 seconds later
- Check if notification appears after 10 seconds

### 3. Check Debug Information

- Tap the info icon (ℹ️) in the app bar
- Check console output for timezone information
- Verify current time and timezone settings

### 4. Check Pending Notifications

- Tap the list icon (📋) in the app bar
- Shows count of pending notifications
- Check console for detailed list

### 5. Test Task Creation with Reminder

- Create a task with reminder set for 1-2 minutes in the future
- Check console output for scheduling details
- Look for any error messages

## Common Issues and Solutions

### Issue 1: Exact Alarm Permission (FIXED)

**Symptoms:** `PlatformException(exact_alarms_not_permitted, Exact alarms are not permitted, null, null)`
**Solution:**

- ✅ **FIXED:** Added required permissions to AndroidManifest.xml
- ✅ **FIXED:** Changed to inexact alarm scheduling mode
- ✅ **FIXED:** Added proper error handling

### Issue 2: Timezone Problems

**Symptoms:** Scheduled notifications don't appear
**Solution:**

- Check debug info for timezone mismatch
- Ensure system timezone is correct
- Try using system default timezone

### Issue 2: Permission Issues

**Symptoms:** All notifications fail
**Solution:**

- Check app permissions in device settings
- Ensure notifications are enabled
- Grant all required permissions

### Issue 3: Battery Optimization

**Symptoms:** Notifications work sometimes but not always
**Solution:**

- Disable battery optimization for the app
- Allow app to run in background
- Check Do Not Disturb settings

### Issue 4: Date/Time Issues

**Symptoms:** "Cannot schedule notification for past time" error
**Solution:**

- Check device date and time settings
- Ensure automatic date/time is enabled
- Verify timezone is correct

## Console Output Analysis

### Successful Scheduling

```
Scheduling notification for: 2024-01-15 14:30:00.000
Current time: 2024-01-15 14:29:50.000
Time difference: 10 minutes
Notification scheduled successfully for ID: 123
```

### Failed Scheduling

```
Error scheduling notification: [Error details]
Error details: [Specific error message]
```

### Timezone Issues

```
Current timezone: [Timezone name]
Current time: [TZDateTime]
System time: [DateTime]
```

## Testing Checklist

- [ ] Immediate notifications work
- [ ] Scheduled notifications work (10-second test)
- [ ] Task creation with reminder works
- [ ] Debug info shows correct timezone
- [ ] Pending notifications count is accurate
- [ ] No console errors during scheduling

## Next Steps

1. Run the app and test all debugging buttons
2. Check console output for any errors
3. Try creating a task with a reminder set for 1-2 minutes
4. Report any specific error messages found
5. Check if the issue is timezone-related or permission-related
