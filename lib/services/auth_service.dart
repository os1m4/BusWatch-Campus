import 'package:firebase_auth/firebase_auth.dart';
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Stream<User?> get authChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;
  Future<UserCredential> register(String email,String password) => _auth.createUserWithEmailAndPassword(email:email.trim(),password:password);
  Future<UserCredential> login(String email,String password) => _auth.signInWithEmailAndPassword(email:email.trim(),password:password);
  Future<void> logout() => _auth.signOut();
}
