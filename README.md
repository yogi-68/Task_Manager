# Task_Manager

A smart task scheduling application with voice input, camera integration, obstacle detection, 2-minute alarms, calendar view, and modern UI. Built with Flutter, Riverpod, and SQLite.

[![Flutter](https://img.shields.io/badge/Flutter-3.0.6+-02569B?logo=flutter)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-purple.svg)](https://opensource.org/licenses/MIT)

## ✨ Features

### 🎯 Core Functionality
- ✅ **Smart Scheduling** - Create tasks with start and optional end times
- ✅ **Recurring Tasks** - Daily, weekly, monthly, or custom day patterns  
- ✅ **Sleep Mode Protection** - Prevents scheduling during configured sleep hours (default: 10 PM - 6 AM)
- ✅ **Overlap Detection** - Intelligent conflict checking prevents double-booking
- ✅ **Dual View Modes** - Toggle between List and Timeline views
- ✅ **Rich Notifications** - 10-minute reminders + exact-time alarms
- ✅ **Category System** - Education, Work, Health, Home, Shopping with color coding

### 🎨 Modern UI Design
- 🎨 **Gradient Task Cards** - Category-based color gradients with shadows
- 📊 **Timeline View** - Chronological daily schedule with visual indicators
- 📱 **Responsive Design** - Optimized for all screen sizes
- ✍️ **No Text Overflow** - All text properly truncated with ellipsis
- 📅 **Enhanced Calendar** - TableCalendar with task markers
- 🌈 **Material 3 Theming** - Beautiful color schemes and typography

### ⚙️ Smart Validations
- 🛌 Sleep time blocking with customizable hours
- ⏰ Time conflict detection (checks all recurring occurrences)
- ⌛ End time must be after start time
- 📝 Title required validation
- 💬 User-friendly error dialogs with actionable messages

---

## 📱 Screenshots & Usage

### Home Screen
- **Header**: Shows selected date with tap-to-change calendar
- **App Bar**: Settings icon and view toggle (List ↔ Timeline)
- **Task List**: Modern cards with gradients, icons, and details
- **Add Button**: Create new tasks or use FAB in timeline view

### Timeline View
- Chronological hour-by-hour schedule
- Visual timeline with connecting lines
- Task duration display
- Category color coding
- Tap to edit tasks

### Create/Edit Task Flow
1. **Title** (required) - Task name
2. **Category** - Choose from 5 categories with icons
3. **Date** - Pick from enhanced calendar
4. **Start Time** - Task start time
5. **End Time** (optional) - For time range tracking
6. **Recurrence** - None, Daily, Weekly, Monthly, Custom days
7. **Notes** - Additional details

**Validations:**
- ✅ Sleep mode check (configurable in Settings)
- ✅ Overlap detection (shows conflicting task)
- ✅ Time range validation

### Settings Screen
- **Sleep Mode Toggle** - Enable/disable sleep protection
- **Sleep Hours** - Customize start/end times
- **Visual Feedback** - Active hours display
- **Info Cards** - How it works guidance

---

## 🏗️ Architecture

### State Management (Riverpod)
```dart
Providers:
├── tasksProvider          // All tasks (StateNotifierProvider)
├── dateProvider          // Selected date (StateProvider<DateTime>)
├── timeProvider          // Selected time (StateProvider<TimeOfDay>)
├── categoryProvider      // Selected category (StateProvider)
└── viewModeProvider      // List/Timeline toggle (StateProvider<bool>)
```

### Data Layer
```dart
Task Model:
├── id: int?                    // Database ID
├── title: String               // Task name
├── note: String                // Description
├── category: TaskCategory      // Category enum
├── time: String                // Start time (formatted)
├── endTime: String?            // End time (optional)
├── date: String                // Task date
├── recurrenceType: enum        // Recurrence pattern
└── customDays: List<int>?      // Custom day numbers (1-31)

RecurrenceType enum:
├── none      // One-time task
├── daily     // Every day
├── weekly    // Same day each week
├── monthly   // Same date each month
└── custom    // Selected days (1-31)
```

### Database Schema (SQLite v3)
```sql
CREATE TABLE tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  note TEXT,
  date TEXT NOT NULL,
  time TEXT NOT NULL,
  endTime TEXT,              -- v3: Optional end time
  category TEXT NOT NULL,
  recurrenceType TEXT,       -- v2: Recurrence pattern
  customDays TEXT            -- v2: Comma-separated days
);
```

**Migration History:**
- v1: Initial schema (id, title, note, date, time, category)
- v2: Added `recurrenceType` and `customDays` for recurring tasks
- v3: Added `endTime` for time range support

---

## 🔧 Core Services

### 📬 NotificationService
Manages all notification scheduling and cancellation.

**Key Methods:**
```dart
- scheduleTaskNotifications(Task)  // Schedule 10-min reminder + exact alarm
- cancelTaskNotifications(int)     // Remove notifications on delete/edit
- showTestNotification()           // Debug: Test notification system
- printPendingNotifications()      // Debug: List scheduled notifications
```

**Features:**
- Android 13+ permission handling
- Exact alarm scheduling with `exactAllowWhileIdle`
- Timezone-aware scheduling
- LED lights, vibration, and sound
- Notification channels with importance

### 🛌 SleepModeService
Protects sleep schedule from late-night task creation.

**Key Methods:**
```dart
- setSleepTimes(start, end)       // Configure sleep hours
- setSleepEnabled(bool)           // Toggle feature
- getSleepStartTime()             // Retrieve configured start
- getSleepEndTime()               // Retrieve configured end
- isInSleepTime(TimeOfDay)       // Check if time is blocked
```

**Implementation:**
```dart
// Handles midnight crossing (e.g., 22:00 → 06:00)
Future<bool> isInSleepTime(TimeOfDay time) async {
  final enabled = await isSleepEnabled();
  if (!enabled) return false;

  final start = await getSleepStartTime();
  final end = await getSleepEndTime();

  final timeInMinutes = time.hour * 60 + time.minute;
  final startInMinutes = start.hour * 60 + start.minute;
  final endInMinutes = end.hour * 60 + end.minute;

  if (startInMinutes > endInMinutes) {
    // Crosses midnight (e.g., 22:00 to 06:00)
    return timeInMinutes >= startInMinutes || timeInMinutes < endInMinutes;
  } else {
    // Normal range (e.g., 01:00 to 05:00)
    return timeInMinutes >= startInMinutes && timeInMinutes < endInMinutes;
  }
}
```

### ⚠️ TaskValidationService
Prevents scheduling conflicts and validates task data.

**Key Methods:**
```dart
- hasTimeOverlap(Task, List<Task>, excludeTaskId?)  // Check conflicts
- getConflictingTask(Task, List<Task>)             // Find overlapping task
- formatTimeRange(start, end)                       // Display helper
- getTaskDurationMinutes(Task)                     // Calculate duration
```

**Overlap Detection Logic:**
```dart
static bool hasTimeOverlap(Task newTask, List<Task> existing, {int? excludeTaskId}) {
  final newStart = Helpers.stringToTimeOfDay(newTask.time);
  final newEnd = newTask.endTime != null
      ? Helpers.stringToTimeOfDay(newTask.endTime!)
      : TimeOfDay(hour: (newStart.hour + 1) % 24, minute: newStart.minute);

  final newStartMinutes = newStart.hour * 60 + newStart.minute;
  final newEndMinutes = newEnd.hour * 60 + newEnd.minute;

  for (final task in existing) {
    if (excludeTaskId != null && task.id == excludeTaskId) continue;
    if (task.date != newTask.date) continue;

    final existingStart = Helpers.stringToTimeOfDay(task.time);
    final existingEnd = task.endTime != null
        ? Helpers.stringToTimeOfDay(task.endTime!)
        : TimeOfDay(hour: (existingStart.hour + 1) % 24, minute: existingStart.minute);

    final existingStartMinutes = existingStart.hour * 60 + existingStart.minute;
    final existingEndMinutes = existingEnd.hour * 60 + existingEnd.minute;

    // Overlap if: new starts before existing ends AND new ends after existing starts
    if (newStartMinutes < existingEndMinutes && newEndMinutes > existingStartMinutes) {
      return true;  // Conflict detected!
    }
  }
  return false;
}
```

---

## 🎨 UI Components

### Modern Task Tile
**Design Features:**
- Category-based gradient background
- 3px colored border on top
- Shadow effects for depth
- Icon with gradient container
- Title with proper truncation
- Time range display with icon
- Recurrence indicator
- Note preview (if present)
- Edit button with hover effect

**Code Structure:**
```dart
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: [categoryColor.withOpacity(0.15), categoryColor.withOpacity(0.05)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: categoryColor.withOpacity(0.3), width: 1.5),
    boxShadow: [
      BoxShadow(
        color: categoryColor.withOpacity(0.1),
        blurRadius: 8,
        offset: Offset(0, 2),
      ),
    ],
  ),
  child: Column(
    children: [
      // Color bar border
      Border(top: BorderSide(color: categoryColor, width: 3)),
      // Task content with overflow protection
      Row(
        children: [
          // Category icon with gradient
          // Title (maxLines: 2, overflow: ellipsis)
          // Time & recurrence
          // Edit button
        ],
      ),
    ],
  ),
)
```

### Timeline View
**Features:**
- Custom implementation without external packages
- Hour-by-hour chronological layout
- Timeline dots with category colors
- Gradient connecting lines between tasks
- Time indicators on the left
- Task cards with full details
- Duration display
- Responsive and scrollable

**Structure:**
```dart
ListView.builder(
  itemCount: sortedTasks.length,
  itemBuilder: (context, index) {
    return IntrinsicHeight(
      child: Row(
        children: [
          // Time column (80px)
          SizedBox(
            width: 80,
            child: Column([
              Text(task.time),  // Start time
              if (endTime) Text(task.endTime),  // End time
            ]),
          ),
          
          // Timeline indicator
          Column([
            Container(/* Dot with category color */),
            if (!isLast) Expanded(/* Gradient line */),
          ]),
          
          // Task content card
          Expanded(
            child: GestureDetector(
              onTap: () => editTask(task),
              child: Container(/* Gradient card */),
            ),
          ),
        ],
      ),
    );
  },
)
```

### Text Overflow Protection
All text widgets implement:
```dart
Text(
  content,
  style: TextStyle(fontSize: 16),
  maxLines: 2,
  overflow: TextOverflow.ellipsis,
  softWrap: true,
)
```

---

## 📦 Dependencies

```yaml
dependencies:
  # State Management
  flutter_riverpod: ^2.3.6          # Reactive state management
  equatable: ^2.0.5                 # Value equality

  # Data & Storage
  sqflite: ^2.3.0                   # Local SQLite database
  shared_preferences: ^2.2.2        # Settings storage
  path: ^1.8.3                      # File path utilities

  # Notifications
  flutter_local_notifications: ^17.2.3  # Local notifications
  timezone: ^0.9.4                  # Timezone handling
  permission_handler: ^11.3.1       # Runtime permissions

  # UI & Navigation
  go_router: ^10.0.0                # Declarative routing
  table_calendar: ^3.0.9            # Calendar widget
  gap: ^3.0.1                       # Spacing widgets
  font_awesome_flutter: ^10.5.0     # Icon pack

  # Theming & Formatting
  flex_color_scheme: ^8.0.0         # Advanced theming
  google_fonts: ^5.1.0              # Custom fonts
  intl: ^0.18.1                     # Date/time formatting
```

**Dev Dependencies:**
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^2.0.0             # Flutter style rules
```

---

## 🚀 Getting Started

### Prerequisites
- **Flutter SDK**: >=3.0.6
- **Dart SDK**: >=2.17.0
- **Android Studio** / **VS Code**
- **Android SDK** (for Android) or **Xcode** (for iOS)

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/IsaiasCuvula/flutter_riverpod_todo_app.git
   cd flutter_riverpod_todo_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

4. **Build for release**
   ```bash
   # Android APK
   flutter build apk --release

   # iOS
   flutter build ios --release
   ```

### First Run Setup
1. **Grant Permissions**: Allow notifications and exact alarms when prompted
2. **Configure Sleep Mode**: Go to Settings → Set your sleep hours (default: 10 PM - 6 AM)
3. **Create First Task**: Tap "Add New Task" and fill in details
4. **Test Notifications**: Create a task 15 minutes in the future to test reminders

---

## 🔔 Notifications Configuration

### Android Setup

**AndroidManifest.xml Permissions:**
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
```

**build.gradle Configuration:**
```gradle
android {
    compileSdk 36
    
    defaultConfig {
        minSdkVersion flutter.minSdkVersion
        targetSdkVersion flutter.targetSdkVersion
    }

    compileOptions {
        coreLibraryDesugaringEnabled true  // Required for notifications
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }
}

dependencies {
    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'
}
```

**Gradle Versions:**
- Gradle: 8.7
- Android Gradle Plugin: 8.6.0
- Kotlin: 2.1.0

### Notification Flow

1. **Task Created** → `NotificationService.scheduleTaskNotifications(task)`
2. **Two Notifications Scheduled:**
   - **Reminder**: 10 minutes before task time (ID: taskId * 2)
   - **Alarm**: Exact task time (ID: taskId * 2 + 1)
3. **Scheduling Mode**: `AndroidScheduleMode.exactAllowWhileIdle` (works even in Doze mode)
4. **Task Deleted/Edited** → `cancelTaskNotifications(taskId)` removes both notifications

### Debugging Notifications

**Check Logs:**
```
I/flutter: 📱 Notification permission: PermissionStatus.granted
I/flutter: ⏰ Exact alarm permission: PermissionStatus.granted
I/flutter: 📅 Scheduling notifications for: Study Math
I/flutter: ✅ Scheduling 10-min reminder (ID: 42)
I/flutter: ✅ Scheduling exact alarm (ID: 43)
I/flutter: 📋 Pending notifications: 2
```

**Test Notification:**
App shows test notification on launch to verify system is working.

---

## 📖 User Guide

### Creating a Task

**Step-by-Step:**

1. Tap **"Add New Task"** button (or FAB in timeline view)

2. **Enter Details:**
   - **Title** (required) - Task name
   - **Category** - Select icon (Education, Work, Health, Home, Shopping)
   - **Date** - Tap to open calendar picker
   - **Time** - Tap to open time picker (start time)
   - **End Time** (optional) - Tap to add end time for duration tracking
   - **Recurrence** - Choose pattern:
     - None (default)
     - Daily
     - Weekly
     - Monthly
     - Custom Days (select specific days 1-31)
   - **Notes** (optional) - Additional details

3. **Validation Checks Run Automatically:**
   - ❌ **Sleep Mode Check**: "This time is reserved for sleep (10:00 PM - 6:00 AM)"
   - ❌ **Overlap Check**: "This time slot is already occupied by: [Task Name]"
   - ❌ **Title Required**: "Title cannot be empty"
   - ❌ **Time Range**: "End time must be after start time"

4. **Save** - If all validations pass:
   - Task saved to database
   - Notifications scheduled (10-min reminder + exact alarm)
   - Redirected to home screen
   - Success message shown

### Editing a Task

1. **Open Task**: Tap **edit icon** on task card
2. **Modify Fields**: Change any detail (title, time, recurrence, etc.)
3. **Validations**: Re-run automatically (current task excluded from overlap check)
4. **Update**: 
   - Old notifications cancelled
   - Task updated in database
   - New notifications scheduled
   - Success message shown

### Deleting a Task

1. **Delete**: Tap task → Details modal → Delete button (coming soon)
2. **Confirmation**: Confirm deletion
3. **Cleanup**:
   - Notifications cancelled
   - Task removed from database
   - List refreshed

---

## 🛌 Sleep Mode Guide

### Purpose
Protect your sleep schedule by preventing task creation during configured sleep hours.

### Configuration

**Access Settings:**
1. Tap **Settings icon** (⚙️) in home screen app bar
2. **Sleep Mode** section appears at top

**Configure Hours:**
1. **Toggle Sleep Mode** - ON/OFF switch
2. **Sleep Start Time** - Tap to set (e.g., 10:00 PM)
   - Time picker opens
   - Select hour and minute
   - Tap OK
3. **Wake Up Time** - Tap to set (e.g., 6:00 AM)
   - Time picker opens
   - Select hour and minute
   - Tap OK
4. **View Active Range** - Info card shows: "Active: 10:00 PM - 6:00 AM"

**Default Settings:**
- Enabled: `true`
- Sleep Start: `22:00` (10:00 PM)
- Sleep End: `06:00` (6:00 AM)

### Behavior

**When Enabled:**
- Creating/editing task during sleep hours → ❌ **Dialog appears**
  - Icon: 🛌 Bedtime
  - Title: "Sleep Mode Active"
  - Message: "This time is reserved for sleep (10:00 PM - 6:00 AM). Please choose a different time or adjust your sleep settings."
  - Actions:
    - **Change Time** - Dismiss and select different time
    - **Go to Settings** - Navigate to settings to adjust hours

**When Disabled:**
- No sleep time restrictions
- Tasks can be created at any time

**Midnight Crossing:**
Sleep mode correctly handles ranges that cross midnight:
- 22:00 → 06:00 blocks: 10 PM-11:59 PM and 12:00 AM-5:59 AM
- 01:00 → 05:00 blocks: 1:00 AM-4:59 AM (normal range)

---

## ⚠️ Conflict Resolution

### Overlap Detection

**How It Works:**
1. User creates/edits task with time range
2. System checks all existing tasks on **same date**
3. For each existing task:
   - If no end time → assumes 1-hour duration
   - Calculates start/end in minutes
   - Checks if ranges overlap:
     ```
     Overlap = (newStart < existingEnd) AND (newEnd > existingStart)
     ```
4. If overlap found → Show conflict dialog

**Conflict Dialog:**
- Icon: ⚠️ Warning
- Title: "Time Slot Conflict"
- Content:
  - "This time slot is already occupied by:"
  - **Task Card** with:
    - Conflicting task title
    - Time range (e.g., "3:00 PM - 4:30 PM")
    - Category color border
  - "Please choose a different time slot."
- Action: **OK** button (dismiss)

### Resolution Strategies

**Option 1: Change Start Time**
- Move task earlier or later
- Ensure no overlap with existing tasks

**Option 2: Adjust End Time**
- Shorten duration
- Reduce overlap period

**Option 3: Change Date**
- Schedule on different day
- Same time slot may be available

**Option 4: Edit Conflicting Task**
- Go to home screen
- Edit the conflicting task
- Move it to different time
- Return and try again

**Example Scenario:**
```
Existing: "Study Math" → 3:00 PM - 4:30 PM
New:      "Team Meeting" → 4:00 PM - 5:00 PM
Overlap:  4:00 PM - 4:30 PM (30 minutes)
Result:   ❌ Conflict detected

Solutions:
✅ Move meeting to 4:30 PM - 5:30 PM
✅ Move meeting to 2:00 PM - 3:00 PM
✅ Shorten study to 3:00 PM - 4:00 PM
```

---

## 🎯 Usage Examples

### Example 1: Daily Study Routine
```yaml
Task:
  title: "Study Mathematics"
  category: Education (🎓 Green)
  date: Dec 6, 2025
  time: "3:00 PM"
  endTime: "4:30 PM"
  recurrence: Daily
  notes: "Complete homework chapter 5"

Result:
  - Creates daily recurring task
  - 90-minute duration (3:00 PM - 4:30 PM)
  - Repeats every day at same time
  - Notifications:
    • 2:50 PM - Reminder
    • 3:00 PM - Alarm
```

### Example 2: Weekly Team Meeting
```yaml
Task:
  title: "Team Standup"
  category: Work (💼 Blue)
  date: Monday, Dec 6, 2025
  time: "10:00 AM"
  endTime: "10:30 AM"
  recurrence: Weekly
  notes: "Zoom link: zoom.us/j/123456"

Result:
  - Repeats every Monday
  - 30-minute duration
  - Shows in timeline view with work category color
  - Overlap detection prevents scheduling conflicts
```

### Example 3: Monthly Health Checkup
```yaml
Task:
  title: "Vitamin D Supplement"
  category: Health (🏥 Red)
  date: Dec 1, 2025
  time: "8:00 AM"
  recurrence: Custom Days [1, 15]
  notes: "Take with breakfast"

Result:
  - Occurs on 1st and 15th of every month
  - No end time (assumes 1-hour default)
  - Notifications on both days
  - Custom recurrence pattern
```

### Example 4: Weekend Shopping
```yaml
Task:
  title: "Grocery Shopping"
  category: Shopping (🛒 Purple)
  date: Saturday, Dec 6, 2025
  time: "9:00 AM"
  endTime: "10:30 AM"
  recurrence: Weekly
  notes: "Farmer's market + supermarket"

Result:
  - Every Saturday at 9 AM
  - 90-minute shopping window
  - Purple gradient task card
  - Sleep mode doesn't block (daytime task)
```

---

## 🎨 View Modes

### List View (Default)

**Features:**
- Vertical scrolling list
- Modern gradient task cards
- Category color coding
- Time range display
- Recurrence indicators
- Note previews
- Edit buttons
- Add task button at bottom

**Best For:**
- Quick task overview
- Browsing all tasks
- Rapid task creation
- Mobile-friendly scrolling

**UI Layout:**
```
┌─────────────────────────┐
│    [Date] My Todo List  │
├─────────────────────────┤
│  ╔═══════════════════╗  │
│  ║ 🎓 Study Math     ║  │ ← Gradient card
│  ║ 3:00 PM - 4:30 PM ║  │   with shadow
│  ║ Daily • Complete  ║  │
│  ╚═══════════════════╝  │
│  ╔═══════════════════╗  │
│  ║ 💼 Team Meeting   ║  │
│  ║ 10:00 AM - 10:30  ║  │
│  ╚═══════════════════╝  │
│                         │
│  [  Add New Task  ]     │ ← Button
└─────────────────────────┘
```

### Timeline View

**Features:**
- Chronological hour-by-hour display
- Visual timeline with dots and lines
- Time indicators on left (80px column)
- Gradient connecting lines
- Task duration visible
- Category color coding
- Tap to edit
- FAB for adding tasks

**Best For:**
- Daily planning
- Visualizing schedule
- Spotting free time
- Understanding task flow
- Desktop/tablet viewing

**UI Layout:**
```
┌─────────────────────────┐
│    [Date] My Todo List  │
│    [📋] [⚙️]             │ ← Toggle icons
├─────────────────────────┤
│ 3:00 PM    ●────────┐   │
│ 4:30 PM    │  Study │   │ ← Timeline
│            │  Math  │   │   with dots
│            └────────┘   │
│ 10:00 AM   ●────────┐   │
│ 10:30 AM   │ Meeting│   │
│            └────────┘   │
│                    [+]  │ ← FAB
└─────────────────────────┘
```

**Toggling:**
1. Tap **icon button** in app bar
2. Icon changes:
   - 📋 List icon → Shows in timeline view (tap to switch to list)
   - 📊 Timeline icon → Shows in list view (tap to switch to timeline)
3. View updates instantly
4. State persists during session

---

## 🛠️ Troubleshooting

### Notifications Not Appearing

**Symptoms:**
- ✅ Task created successfully
- ❌ No notification at scheduled time
- ❌ No reminder 10 minutes before

**Solutions:**

1. **Check Notification Permissions**
   ```
   Settings → Apps → Task Scheduler → Permissions → Notifications
   ✅ Ensure "Allowed" is selected
   ```

2. **Verify Exact Alarm Permission** (Android 12+)
   ```
   Settings → Apps → Task Scheduler → Alarms & reminders
   ✅ Enable "Allow setting alarms and reminders"
   ```

3. **Disable Battery Optimization**
   ```
   Settings → Battery → Battery optimization
   → Find "Task Scheduler"
   → Select "Don't optimize"
   ```

4. **Check Do Not Disturb Mode**
   ```
   Settings → Sound & vibration → Do Not Disturb
   → Ensure app is in "Priority" or "All" modes
   ```

5. **Test Notification System**
   - App shows test notification on launch
   - Look for: "✅ Notifications Working!"
   - If not appearing → Permission issue

6. **Review Logs**
   ```bash
   flutter run
   # Look for:
   # ✅ Notification permission: PermissionStatus.granted
   # ✅ Scheduling 10-min reminder (ID: X)
   ```

7. **Reinstall App**
   - Uninstall completely
   - Reinstall from build
   - Grant all permissions
   - Test with new task

### Sleep Mode Not Blocking

**Symptoms:**
- Sleep mode enabled in Settings
- Creating task at 11 PM allowed
- No sleep mode dialog

**Solutions:**

1. **Verify Settings**
   ```
   Settings screen → Sleep Mode
   ✅ Toggle is ON (blue)
   ✅ Sleep Start: 22:00 (10:00 PM)
   ✅ Sleep End: 06:00 (6:00 AM)
   ```

2. **Check Time Picker Format**
   - Ensure AM/PM selected correctly
   - 10:00 PM = 22:00 in 24-hour format
   - 6:00 AM = 06:00 in 24-hour format

3. **Restart App**
   - Settings saved to SharedPreferences
   - Restart app to reload settings
   - Try creating task again

4. **Verify isInSleepTime Logic**
   - If still not working, check implementation
   - Midnight crossing handled correctly
   - Minutes calculation accurate

### Overlaps Not Detected

**Symptoms:**
- Creating overlapping tasks allowed
- No conflict dialog appears
- Multiple tasks at same time

**Solutions:**

1. **Verify Same Date**
   - Overlap detection only checks same date
   - Tasks on different dates won't conflict
   - Check selected date matches existing task

2. **Check Time Ranges**
   - Ensure times actually overlap
   - Example overlap:
     ```
     Task A: 3:00 PM - 4:00 PM
     Task B: 3:30 PM - 5:00 PM
     Overlap: 3:30 PM - 4:00 PM ✅
     ```
   - Example no overlap:
     ```
     Task A: 3:00 PM - 4:00 PM
     Task B: 4:00 PM - 5:00 PM
     No overlap ❌ (end = next start)
     ```

3. **Database Migration**
   - Ensure database migrated to v3
   - Check `endTime` column exists
   - Old tasks may need end time added

4. **Edit vs Create**
   - When editing, current task excluded from check
   - Prevents false positive for same task
   - Normal behavior

5. **Check Validation Code**
   - `TaskValidationService.hasTimeOverlap()` called
   - `allTasks` includes all tasks for date
   - `excludeTaskId` set correctly when editing

### App Crashes

**Common Causes & Fixes:**

1. **Database Migration Failed**
   ```bash
   # Clear app data
   flutter clean
   flutter pub get
   # Uninstall app from device
   flutter run
   ```

2. **Null Safety Errors**
   - Ensure all providers initialized
   - Check task model parsing
   - Verify database schema matches code

3. **Build Errors**
   ```bash
   # Clean build
   flutter clean
   rm -rf build/
   flutter pub get
   flutter build apk
   ```

4. **Gradle Issues**
   - Check `android/build.gradle` versions
   - Gradle: 8.7
   - AGP: 8.6.0
   - Kotlin: 2.1.0

### Text Overflow

**If text still overflows:**

1. **Check Widget Implementation**
   ```dart
   Text(
     task.title,
     maxLines: 2,
     overflow: TextOverflow.ellipsis,
     softWrap: true,
   )
   ```

2. **Verify Container Constraints**
   - Use `Expanded` or `Flexible` in Rows
   - Set `maxWidth` if necessary
   - Avoid hardcoded widths

3. **Font Size**
   - Larger fonts need more space
   - Reduce `maxLines` if needed
   - Adjust padding/margins

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. **Fork the repository**
2. **Create feature branch**
   ```bash
   git checkout -b feature/AmazingFeature
   ```
3. **Commit changes**
   ```bash
   git commit -m 'Add some AmazingFeature'
   ```
4. **Push to branch**
   ```bash
   git push origin feature/AmazingFeature
   ```
5. **Open Pull Request**

### Code Style
- Follow [Flutter style guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful variable names
- Add comments for complex logic
- Format code: `flutter format .`
- Run lints: `flutter analyze`

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Isaias Cuvula**
- GitHub: [@IsaiasCuvula](https://github.com/IsaiasCuvula)

---

## 🙏 Acknowledgments

- Flutter team for amazing framework
- Riverpod for elegant state management
- Community for package contributions

---

## 📞 Support

Having issues? Please:
1. Check [Troubleshooting](#-troubleshooting) section
2. Search [existing issues](https://github.com/IsaiasCuvula/flutter_riverpod_todo_app/issues)
3. Create [new issue](https://github.com/IsaiasCuvula/flutter_riverpod_todo_app/issues/new) with:
   - Device info (OS version, model)
   - Flutter version (`flutter --version`)
   - Steps to reproduce
   - Screenshots/logs
   - Expected vs actual behavior

---

## 🚀 Future Enhancements

**Planned Features:**
- [ ] Task categories customization
- [ ] Export/import tasks (JSON/CSV)
- [ ] Task templates
- [ ] Subtasks/checklists
- [ ] Task priority levels
- [ ] Search and filter
- [ ] Statistics dashboard
- [ ] Cloud sync (Firebase)
- [ ] Dark mode toggle
- [ ] Multiple language support
- [ ] Widget for home screen
- [ ] Task attachments
- [ ] Voice input
- [ ] AI-powered suggestions

---

**Built with ❤️ using Flutter**
