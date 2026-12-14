enum UserRole { student, admin, anonymous }

class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.role,
    this.idNumber = '',
    this.department = '',
  });

  final String name;
  final String email;
  final UserRole role;
  final String idNumber;
  final String department;

  bool get isAdmin => role == UserRole.admin;
  bool get isAnonymous => role == UserRole.anonymous;

  String get roleLabel {
    switch (role) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.student:
        return 'Student';
      case UserRole.anonymous:
        return 'Anonymous Guest';
    }
  }
}

class AuthService {
  static AppUser currentUser = const AppUser(
    name: 'Guest Student',
    email: 'anonymous@student.local',
    role: UserRole.anonymous,
    department: 'College of Computer Studies',
  );

  static void login({
    required String email,
    required UserRole role,
  }) {
    final cleanEmail = email.trim();
    if (role == UserRole.admin) {
      currentUser = AppUser(
        name: 'Admin Coordinator',
        email: cleanEmail.isEmpty ? 'admin@university.edu' : cleanEmail,
        role: UserRole.admin,
        idNumber: 'ADM-001',
        department: 'Academic Affairs',
      );
    } else {
      currentUser = AppUser(
        name: 'Loucille Marie Tupaz',
        email: cleanEmail.isEmpty ? 'student@university.edu' : cleanEmail,
        role: UserRole.student,
        idNumber: '2024-0019',
        department: 'BS Information Technology',
      );
    }
  }

  static void continueAnonymously() {
    currentUser = const AppUser(
      name: 'Guest Student',
      email: 'anonymous@student.local',
      role: UserRole.anonymous,
      department: 'College of Computer Studies',
    );
  }

  static void logout() {
    continueAnonymously();
  }
}
