import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _errorMessage;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserModel?>? _userSub;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isStudent => _user?.role == 'student';
  bool get isStartup => _user?.role == 'startup';

  AuthProvider() {
    _initAuthListener();
  }

  void _initAuthListener() {
    _authSub = _authService.authStateChanges.listen((firebaseUser) {
      if (firebaseUser == null) {
        _status = AuthStatus.unauthenticated;
        _user = null;
        _userSub?.cancel();
        notifyListeners();
      } else {
        _userSub?.cancel();
        _userSub = _authService.userStream(firebaseUser.uid).listen((userModel) {
          _user = userModel;
          _status = AuthStatus.authenticated;
          notifyListeners();
        });
      }
    });
  }

  Future<void> signIn(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.signIn(email, password);
      // State will be updated by auth listener
    } on FirebaseAuthException catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = _mapAuthError(e.code);
      notifyListeners();
    }
  }

  Future<bool> signUpStudent({
    required String email,
    required String password,
    required String displayName,
    required String university,
    required String graduationYear,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.signUpStudent(
        email: email,
        password: password,
        displayName: displayName,
        university: university,
        graduationYear: graduationYear,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = _mapAuthError(e.code);
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUpStartup({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.signUpStartup(
        email: email,
        password: password,
        displayName: displayName,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = _mapAuthError(e.code);
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (_user == null) return;
    await _authService.updateProfile(_user!.uid, data);
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found': return 'No account found with that email.';
      case 'wrong-password': return 'Incorrect password.';
      case 'email-already-in-use': return 'This email is already registered.';
      case 'weak-password': return 'Password must be at least 8 characters.';
      case 'invalid-email': return 'Please enter a valid email address.';
      case 'network-request-failed': return 'Network error. Check your connection.';
      default: return 'Something went wrong. Please try again.';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}
