import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/firebase_auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository) {
    _subscription = _repository.authStateChanges().listen(
      (user) => unawaited(_loadUser(user)),
      onError: (Object error, StackTrace stackTrace) {
        _error = _errorMessage(error);
        _isInitializing = false;
        notifyListeners();
      },
    );
  }

  final FirebaseAuthRepository _repository;
  StreamSubscription<User?>? _subscription;

  User? _firebaseUser;
  CargoAccount? _account;
  Object? _accountError;
  String? _error;
  bool _isInitializing = true;
  bool _isLoading = false;
  int _loadGeneration = 0;

  User? get firebaseUser => _firebaseUser;
  CargoAccount? get account => _account;
  String? get error => _error;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  bool get isSignedIn => _firebaseUser != null;
  bool get needsProfile => isSignedIn && _account?.hasCargoProfile != true;
  bool get hasAccountError => _accountError != null;
  Object? get accountError => _accountError;
  String? get uid => _account?.uid ?? _firebaseUser?.uid;
  bool get isAdmin => _account?.isAdmin == true;

  Future<void> signIn(String email, String password) => _run(() async {
    await _repository.signIn(email, password);
    await _loadUser(_repository.currentUser);
  });

  Future<void> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String studentId,
  }) => _run(() async {
    final user = await _repository.register(email, password);
    await _repository.saveCargoProfile(
      uid: user.uid,
      name: name,
      phone: phone,
      studentId: studentId,
    );
    await _loadUser(user);
  });

  Future<void> completeProfile({
    required String name,
    required String phone,
    required String studentId,
  }) => _run(() async {
    final user = _firebaseUser;
    if (user == null) throw StateError('Sign in before completing the profile');
    await _repository.saveCargoProfile(
      uid: user.uid,
      name: name,
      phone: phone,
      studentId: studentId,
    );
    await _loadUser(user);
  });

  Future<void> retryAccountLoad() async => _loadUser(_repository.currentUser);

  Future<void> signOut() => _run(_repository.signOut);

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<void> _loadUser(User? user) async {
    final generation = ++_loadGeneration;
    _firebaseUser = user;
    _account = null;
    _accountError = null;
    _error = null;
    if (user == null) {
      _isInitializing = false;
      notifyListeners();
      return;
    }

    _isInitializing = true;
    notifyListeners();
    try {
      final account = await _repository.loadAccount(user);
      if (generation != _loadGeneration) return;
      _account = account;
    } on FirebaseException catch (error) {
      if (generation != _loadGeneration) return;
      _accountError = error;
    } on FormatException catch (error) {
      if (generation != _loadGeneration) return;
      _accountError = error;
    } on StateError catch (error) {
      if (generation != _loadGeneration) return;
      _accountError = error;
    } finally {
      if (generation == _loadGeneration) {
        _isInitializing = false;
        notifyListeners();
      }
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      _error = error.message ?? error.code;
    } on FirebaseException catch (error) {
      _error = error.message ?? error.code;
    } on FormatException catch (error) {
      _error = error.message;
    } on StateError catch (error) {
      _error = error.message;
    } on Object catch (error) {
      _error = _errorMessage(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _errorMessage(Object error) => switch (error) {
    FirebaseAuthException(:final message, :final code) =>
      message ?? 'Firebase Authentication алдаа: $code',
    FirebaseException(:final message, :final code) =>
      message ?? 'Firebase алдаа: $code',
    FormatException(:final message) => message,
    _ => error.toString(),
  };

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
