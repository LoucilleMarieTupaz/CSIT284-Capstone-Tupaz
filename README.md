# Student Feedback / Evaluation Form

## Project Overview
Student Feedback / Evaluation Form is a Flutter application that enables students to anonymously rate teachers and campus events. By providing a simple star-rating and comment workflow connected to Firebase Realtime Database, the application addresses the need for quick, accessible, and centralized post-class and post-event feedback collection without cumbersome paper forms or lengthy surveys.

- **Intended Users:** Students (evaluating teachers/events) and Academic Coordinators / Administrators (monitoring overall feedback and moderating submissions).
- **Purpose:** Collect structured feedback (1–5 star ratings and optional written comments) and present real-time average ratings and rating distributions.

## Project Objectives
- Simplify teacher and event evaluation into a fast, mobile-friendly 1–5 star rating and comment form.
- Preserve student anonymity when submitting feedback while supporting role-based access (`Student`, `Admin`, or `Anonymous Guest`).
- Store and retrieve feedback entries in real time using Firebase Realtime Database.
- Display clear average scores, star distribution breakdowns, and category filters (`All`, `Teachers`, `Events`).
- Provide a lightweight hidden administrative view for reviewing overall metrics and moderating feedback entries.

## Developer Information
- **Student Name:** Loucille Marie B. Tupaz
- **Course:** CSIT284 — Platform-based Development (Mobile)
- **Section:** G1
- **Workstation Number:** 19

## Features
- **Role-Based Entry & Anonymous Mode:** Sign in with hardcoded `Student` or `Admin` roles, or `Continue Anonymously`.
- **Teacher & Event Evaluation:** Toggle between `Teachers` and `Events`, select a target, choose a 1–5 star rating (`Poor` to `Excellent`), and add an optional comment (up to 500 characters).
- **Real-Time Results & Filtering:** View average ratings, total rating counts, 1–5 star distribution bars, and filter by `All`, `Teachers`, or `Events`.
- **Profile & Session Overview:** View current account/guest details, session evaluation count, anonymity status, and sign out / switch accounts.
- **Administrative Dashboard (Hidden Admin Tab):** View total reviews, overall average rating, target count, add/edit/delete teachers and events (`TargetService`), and delete/moderate submitted reviews from Firebase Realtime Database.

## Screens
| Screen | What it does |
|--------|--------------|
| Login | Role selector (`Student` / `Admin`), email/password validation, and `Continue Anonymously` |
| Home | Navigation shell with tabs for `Evaluate`, `Results`, `Profile`, and `Admin` (when signed in as Admin) |
| Evaluate | Target selector (`Teachers` / `Events`), 1–5 star rating, optional comment, and submit to Firebase |
| Results | Displays average rating, star distribution bars, and comments filtered by `All`, `Teachers`, or `Events` |
| Profile | Displays current user/guest details, session stats, anonymity status, and `Sign Out / Switch Account` |
| Admin | Hidden admin screen for overview metrics and deleting/moderating feedback entries |

## Technology Stack
- **Framework:** Flutter
- **Language:** Dart
- **Backend / Database:** Firebase Realtime Database (REST API via HTTPS)
- **Packages:** `http` (`^1.6.0`), `cupertino_icons` (`^1.0.8`), `flutter_lints` (`^6.0.0`)

## Installation and Setup Instructions
1. **Clone the repository:**
   ```bash
   git clone https://github.com/LoucilleMarieTupaz/CSIT284-Capstone-Tupaz
   cd CSIT284-Capstone-Tupaz/capstone_tupaz
   ```
2. **Install dependencies:**
   ```bash
   flutter pub get
   ```
3. **Firebase configuration:**
   - The app connects to Firebase Realtime Database via HTTPS in `lib/services/review_service.dart` (`capstone-tupaz-default-rtdb.asia-southeast1.firebasedatabase.app`).
   - If using your own Firebase project, update `ReviewService.host` in `lib/services/review_service.dart` to match your Realtime Database host.
4. **Run the application:**
   ```bash
   flutter run
   ```
5. **Run tests & static analysis:**
   ```bash
   flutter analyze
   flutter test
   ```

## Screenshots

### Login Screen
![Login Screen](screenshots/login_screen.png)

### Home Screen
![Home Screen](screenshots/home_screen.png)

### Main Functionalities (Evaluate Screen)
![Evaluate Screen](screenshots/evaluate_screen.png)

### Reports / Results Screen
![Results Screen](screenshots/results_screen.png)

### Profile Screen
![Profile Screen](screenshots/profile_screen.png)

### Administrative Features
![Admin Screen](screenshots/admin_screen.png)

## Application Architecture
- **Navigation Flow:** `LoginScreen` → `HomeScreen` (tabbed container switching between `EvaluateScreen`, `ResultsScreen`, `ProfileScreen`, and `AdminScreen` when `AuthService.currentUser.isAdmin` is `true`).
- **State Management:** Local widget state using `StatefulWidget` (`setState`) combined with `FutureBuilder` for asynchronous Firebase data loading and refresh.
- **Database Structure (Firebase Realtime Database):**
  ```json
  {
    "reviews": {
      "<generated-id>": {
        "targetId": "t1",
        "rating": 5,
        "comment": "Clear explanations and very approachable."
      }
    }
  }
  ```
- **API Integration:** `ReviewService` (`lib/services/review_service.dart`) performs `GET`, `POST`, `PATCH`, and `DELETE` requests against `reviews.json` using the `http` package.

## Project Structure
```text
CSIT284-Capstone-Tupaz/
  README.md
  screenshots/
    login_screen.png
    home_screen.png
    evaluate_screen.png
    results_screen.png
    profile_screen.png
    admin_screen.png
  capstone_tupaz/
    lib/
      main.dart
      data/
        dummy_data.dart
      models/
        review.dart
        target.dart
      screens/
        login_screen.dart
        home_screen.dart
        evaluate_screen.dart
        results_screen.dart
        profile_screen.dart
        admin_screen.dart
      services/
        auth_service.dart
        review_service.dart
        target_service.dart
      widgets/
        result_card.dart
    test/
      widget_test.dart
```

## Known Limitations
- **Hardcoded Roles (No Firebase Auth):** User roles (`AuthService`) use hardcoded `Student`, `Admin`, and `Anonymous Guest` sessions rather than Firebase Authentication.
- **Session-Only Submission Count:** The number of evaluations submitted in `ProfileScreen` (`ReviewService.myIds`) tracks submissions from the current app session only.
- **Default Widget Test:** `test/widget_test.dart` still contains the starter Flutter smoke test template and has not yet been updated for `LoginScreen`.

## Future Improvements
- Integrate Firebase Authentication for persistent student and administrator accounts (and one-submission-per-target tracking).
- Support soft-archiving teachers and events (instead of hard deletion) so historical ratings remain intact.
- Add pagination, search, and date/semester filtering on the Results and Admin screens.
- Export evaluation summaries to PDF or CSV reports.
- Update `test/widget_test.dart` with widget tests covering `LoginScreen`, `EvaluateScreen`, and `ResultsScreen`.