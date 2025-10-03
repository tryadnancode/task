# Task

This is a Flutter application that demonstrates **state management using BLoC** and **REST API integration**.  
The app fetches posts from the [JSONPlaceholder API](https://jsonplaceholder.typicode.com/posts) and displays them in a list with proper loading and error states.

---

## Features

- Fetch posts from a public API.
- Manage app state with the **BLoC pattern**.
- Show **loading, success, and error** states.
- Clean project structure with separation of concerns.

---

## Architecture

This project uses **Clean Architecture + BLoC**:

- **Data Layer** → API calls (`http`) + Post model.
- **Business Logic Layer (BLoC)** → Handles events & emits states.
- **Presentation Layer (UI)** → Flutter widgets that react to BLoC states.

**Why BLoC?**
- Keeps business logic separate from UI.
- Makes the app scalable and testable.
- Provides predictable state management.

---

## Dependencies

- [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) → State management.
- [`http`](https://pub.dev/packages/http) → REST API requests.
- [`equatable`](https://pub.dev/packages/equatable) → Simplifies equality checks in BLoC events/states.

---

## 📂 Project Structure  

lib/
│── main.dart # App entry point
│
├── models/
│ └── post.dart # Post data model
│
├── repository/
│ └── post_repository.dart # API service
│
├── bloc/
│ ├── post_bloc.dart # BLoC implementation
│ ├── post_event.dart # BLoC events
│ └── post_state.dart # BLoC states
│
└── screens/
|── post_list_screen.dart # Post list screen
└── post_detail_screen.dart # Post detail screen