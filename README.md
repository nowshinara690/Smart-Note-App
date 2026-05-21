# Smart Notes 📝

**Your thoughts, organized.**

Smart Notes is a feature-rich, cross-platform note-taking application built with Flutter and Firebase. It provides a seamless and intuitive experience for users to capture, organize, and manage their thoughts, ideas, and tasks.


## ✨ Key Features

*   **Comprehensive Note-Taking:**
    *   **✍️ Text Notes:** For simple, classic text-based notes.
    *   **✅ Todo Lists:** Create checklists to track tasks and sub-tasks.
    *   **🖼️ Image Notes:** Attach images to your notes with optional captions.
    *   **🎨 Drawings:** Sketch out your ideas directly within the app.

*   **Advanced Organization:**
    *   **📌 Pinning:** Keep important notes at the top for quick access.
    *   **🚦 Priority Levels:** Assign `High`, `Medium`, or `Low` priority to your notes.
    *   **🔍 Powerful Search:** Instantly find notes by title or content.

*   **Secure User Authentication:**
    *   **📧 Email & Password:** Secure registration and login system.
    *   **✅ Email Verification:** Ensures the validity of user emails.
    *   **🔒 Password Reset:** Allows users to reset their password if forgotten.

*   **Personalized Experience:**
    *   **👤 User Profiles:** Customize your profile with a name, occupation, and bio.
    *   **📊 Activity Dashboard:** View statistics on your note-taking habits.
    *   **🌗 Light & Dark Modes:** Switch between themes for your comfort.

*   **Cross-Platform:**
    *   Built with Flutter, Smart Notes is designed to run smoothly on Android, iOS, and the Web from a single codebase.


## 🛠️ Tech Stack

*   **Framework:** [Flutter](https://flutter.dev/)
*   **Backend & Authentication:** [Firebase](https://firebase.google.com/) (Auth, Firestore)
*   **State Management:** [Provider](https://pub.dev/packages/provider)
*   **Local Storage:** [shared_preferences](https://pub.dev/packages/shared_preferences)
*   **Drawing Canvas:** [painter](https://pub.dev/packages/painter)
*   **Unique IDs:** [uuid](https://pub.dev/packages/uuid)
*   **Fonts:** [google_fonts](https://pub.dev/packages/google_fonts)

## 🚀 Getting Started

Follow these instructions to get the project up and running on your local machine.

### Prerequisites

*   [Flutter SDK](https://flutter.dev/docs/get-started/install) installed.
*   A [Firebase project](https://console.firebase.google.com/) set up with Authentication (Email/Password) and Firestore enabled.
*   [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup) installed and configured.

### Installation

1.  **Clone the repository:**
    ```sh
    git clone <repository-url>
    cd myapp
    ```

2.  **Configure Firebase:**
    *   Run the FlutterFire configuration command to generate your `firebase_options.dart` file.
        ```sh
        flutterfire configure
        ```
    *   Ensure you have the correct `google-services.json` (for Android) and `GoogleService-Info.plist` (for iOS) files in your project if you are not using the FlutterFire CLI to its full extent.

3.  **Install dependencies:**
    ```sh
    flutter pub get
    ```

4.  **Run the application:**
    ```sh
    flutter run
    ```

## 📂 Project Structure

```
lib/
├── firebase_options.dart      # Firebase configuration
├── main.dart                  # Main application entry point, includes all widgets and providers
└── ...
```

*   `main.dart`: This file is the core of the application. It contains:
    *   The `main()` function and app initialization.
    *   All UI screens (`LoginScreen`, `RegisterScreen`, `MyHomePage`, `NoteDetailScreen`, etc.).
    *   All data models (`User`, `Note`, `TodoItem`).
    *   State management logic using `ChangeNotifier` and `Provider` (`AuthProvider`, `NoteProvider`, `ThemeProvider`).


## 💙 Contributing

Contributions are welcome! If you have suggestions for improvements or want to report a bug, please feel free to open an issue or submit a pull request.
