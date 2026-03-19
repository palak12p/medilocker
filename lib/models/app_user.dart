import 'package:firebase_auth/firebase_auth.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
  });

  final String uid;
  final String name;
  final String email;
  final String? photoUrl;

  factory AppUser.fromFirebase(User user) {
    return AppUser(
      uid: user.uid,
      name: user.displayName ?? 'MediLocker User',
      email: user.email ?? 'No email',
      photoUrl: user.photoURL,
    );
  }
}
