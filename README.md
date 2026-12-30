# To-Do List App

![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Project](https://img.shields.io/badge/InternCircle-Project%2003-6D28D9)

A single-screen Flutter To-Do List app built with a separate `TodoItem` data model, `ListView.builder`, `CheckboxListTile`, `Dismissible` swipe-to-delete with Undo support, and a live remaining-tasks counter.

## Preview

<!-- Upload your mobile preview screenshot to the repo root as screenshot.png -->
<p align="center">
  <img src="Screenshot.png" alt="To-Do List App mobile preview" width="320" />
</p>

## Features

- Add tasks via `TextField` + **Add** button (or keyboard Submit), trimming spaces and ignoring blank input
- Toggle task completion with `CheckboxListTile` and strikethrough text styling
- Swipe left or right to delete tasks using `Dismissible` with unique `ValueKey(task.id)` keys
- **Undo** SnackBar immediately after deleting a task
- Live remaining tasks counter displayed in the `AppBar` title and summary bar
- One-tap **Clear completed** icon button when completed tasks exist
- Friendly empty-state view when the list has no tasks
- Properly disposes `TextEditingController` in `dispose()`
- Zero third-party package dependencies (runs directly in DartPad)

## Project Structure

```text
todo_list_app/
├── lib/
│   └── main.dart             # Complete Flutter app (DartPad-ready)
├── analysis_options.yaml     # Flutter lint configuration
├── pubspec.yaml              # Package metadata & SDK constraints
├── screenshot.png            # Preview screenshot with tasks (add on upload)
└── README.md                 # Project documentation & test notes
```

## Run in DartPad

1. Open [dartpad.dev](https://dartpad.dev) and select **New** → **Flutter**.
2. Replace the sample code with the contents of [`lib/main.dart`](lib/main.dart).
3. Click **Run**.

## Run Locally

```bash
git clone https://github.com/MohamedImthiyas-M/todo_list_app.git
cd todo_list_app
flutter pub get
flutter run
```

## Testing Notes

1. **Empty state:** Verified that launching with zero tasks displays the *"Nothing to do yet"* message and `To-Do (0 left)`.
2. **Blank input guard:** Submitted empty text and spaces (`"   "`) — ignored cleanly with no blank items added.
3. **Core workflow:** Added **5** tasks (`5 left`), checked **2** complete (`3 left`, strikethrough applied), and swiped **1** away to delete (`2 left` if uncompleted, or `3 left` if completed).
4. **Undo & clear:** Verified the **Undo** SnackBar restores a swiped item cleanly and **Clear completed** removes checked items.

## Requirements Checklist

- [x] List of tasks rendered using `ListView.builder`
- [x] Add tasks from a `TextField` (blank/whitespace ignored)
- [x] Checkbox to complete and swipe (`Dismissible`) to delete
- [x] Accurate remaining-tasks counter in the `AppBar`
- [x] Friendly empty-state message and unique item keys
