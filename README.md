# Personal Manager 2.0

Personal Manager is a Flutter mobile application designed to help users
organize daily tasks, manage priorities, track progress, and stay productive.

The application uses Supabase as its backend through Dio REST API,
with Riverpod for state management and local storage for offline access.

## Features

- User registration and authentication.
- Secure and persistent authentication sessions.
- Automatic access token refresh.
- Personal profile with cached profile data and avatar.
- Dashboard with task statistics and recent tasks.
- Full task CRUD operations.
- Unified task editor with automatic saving.
- Task priorities and due dates.
- Task completion tracking.
- Undo and redo for task descriptions.
- Undo task deletion.
- Offline task management.
- Local data persistence and manual synchronization.
- Account-scoped task data.
- Light and Dark Mode.
- Responsive user interface.
- Custom Alexandria font.

## Screenshots

| Screen | Light Mode | Dark Mode |
| :--- | :---: | :---: |
| Login | <img src="screenshots/light/login.png" width="240"> | <img src="screenshots/dark/login.png" width="240"> |
| Register | <img src="screenshots/light/register.png" width="240"> | <img src="screenshots/dark/register.png" width="240"> |
| Home | <img src="screenshots/light/home.png" width="240"> | <img src="screenshots/dark/home.png" width="240"> |
| Tasks | <img src="screenshots/light/tasks.png" width="240"> | <img src="screenshots/dark/tasks.png" width="240"> |
| Task Editor | <img src="screenshots/light/task_editor.png" width="240"> | <img src="screenshots/dark/task_editor.png" width="240"> |
| Profile | <img src="screenshots/light/profile.png" width="240"> | <img src="screenshots/dark/profile.png" width="240"> |

## Technologies and Packages

| Technology / Package | Purpose |
| :--- | :--- |
| Flutter | Cross-platform application development |
| Dart | Programming language |
| Supabase | Backend, authentication, database and storage |
| dio | HTTP requests and REST API integration |
| flutter_riverpod | State management |
| go_router | Navigation and route protection |
| flutter_secure_storage | Secure authentication token storage |
| shared_preferences | Local data persistence |
| path_provider | Local file storage |
| toastification | User notifications |
| uuid | Unique task identifiers |
| flutter_launcher_icons | Application icon generation |
| flutter_test | Automated testing |

## Project Structure

```text
lib/
├── authentication/
├── core/
│   ├── network/
│   ├── storage/
│   └── utils/
├── data/
├── pages/
├── providers/
├── router/
├── services/
├── theme/
├── widgets/
└── main.dart
```

The project separates presentation, state management, networking,
models and local storage to improve readability and maintainability.

## Application Architecture

- **Presentation:** Screens and reusable Flutter widgets.
- **State Management:** Riverpod providers and notifiers.
- **Services:** Communication with Supabase REST API.
- **Models:** Data representation and JSON serialization.
- **Local Storage:** Persistent authentication, profiles, avatars and tasks.
- **Navigation:** GoRouter with authentication-based route guards.

## Offline Support

Personal Manager allows users to access and manage previously loaded tasks
without an internet connection.

New tasks, updates and deletions are saved locally and registered as pending
changes. When an internet connection becomes available, users can synchronize
their pending changes with Supabase using the Sync button.

Task data is stored separately for each account. Local task data and pending
changes are retained so that the same account can recover them after signing
in again.

## Security

- Authentication is handled by Supabase Auth.
- Access and refresh tokens are stored using Flutter Secure Storage.
- Dio interceptors handle authenticated requests and token refresh.
- Supabase Row Level Security policies restrict access to user-owned data.
- Environment configuration is excluded from version control.
- User passwords are not stored locally.

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or another Flutter-compatible IDE
- Configured Supabase project

### Installation

Clone the repository and install dependencies:

```bash
flutter pub get
```

Create a `.env.json` file in the project root:

```json
{
  "SUPABASE_URL": "YOUR_SUPABASE_URL",
  "SUPABASE_PUBLISHABLE_KEY": "YOUR_SUPABASE_PUBLISHABLE_KEY"
}
```

Configure the required Supabase tables, authentication settings
and Row Level Security policies.

Use a publishable key, not a service-role or secret key.

### Run the Application

```bash
flutter run --dart-define-from-file=.env.json
```

### Run Unit Tests

```bash
flutter test test/task_snapshot_test.dart
```

### Build Release APK

```bash
flutter build apk --release --dart-define-from-file=.env.json
```

The generated APK can be found at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Testing

The following features have been tested:

- Authentication and session persistence.
- Profile retrieval.
- Task creation, reading, updating and deletion.
- Task completion and dashboard statistics.
- Automatic task saving.
- Undo and redo.
- Offline operations and local persistence.
- Synchronization with Supabase.
- Account data isolation.
- Light and Dark Mode.
- Portrait and landscape layouts.

Five automated unit tests also passed successfully.

## Future Improvements

- Password recovery.
- Profile editing and avatar uploads.
- Automatic synchronization when internet connectivity returns.
- Advanced synchronization and conflict resolution.
- Task categories and reminders.

## Author

Mostafa Saad

Faculty of Artificial Intelligence — Kafr El-Sheikh University

Flutter Final Project — Personal Manager 2.0
