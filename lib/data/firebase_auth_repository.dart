import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CargoAccount {
  const CargoAccount({
    required this.uid,
    required this.email,
    required this.name,
    required this.phone,
    required this.isAdmin,
    required this.hasCargoProfile,
  });

  final String uid;
  final String email;
  final String name;
  final String phone;
  final bool isAdmin;
  final bool hasCargoProfile;
}

class FirebaseAuthRepository {
  FirebaseAuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<User> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) throw StateError('Firebase sign-in returned no user');
    return user;
  }

  Future<User> register(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase registration returned no user');
    }
    return user;
  }

  Future<CargoAccount> loadAccount(User user) async {
    final userDocument = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();
    final data = userDocument.data() ?? const <String, dynamic>{};
    final storedName = _nonEmptyString(data['name']);
    final storedPhone = _nonEmptyString(data['phone']);
    final name = storedName ?? user.displayName ?? '';
    final phone = storedPhone ?? '';
    final token = await user.getIdTokenResult();
    final claims = token.claims ?? const <String, dynamic>{};

    return CargoAccount(
      uid: user.uid,
      email: user.email ?? '',
      name: name,
      phone: phone,
      isAdmin: claims['admin'] == true || claims['role'] == 'admin',
      hasCargoProfile:
          storedName != null &&
          storedPhone != null &&
          _isValidPhone(storedPhone),
    );
  }

  Future<void> saveCargoProfile({
    required String uid,
    required String name,
    required String phone,
  }) async {
    final normalizedName = name.trim();
    final normalizedPhone = phone.trim();
    if (normalizedName.isEmpty) {
      throw const FormatException('Нэрээ оруулна уу.');
    }
    if (!_isValidPhone(normalizedPhone)) {
      throw const FormatException('Утас 6-9 цифрээр эхэлсэн 8 оронтой байна.');
    }

    await _firestore.collection('users').doc(uid).set({
      'name': normalizedName,
      'phone': normalizedPhone,
    }, SetOptions(merge: true));
  }

  Future<void> signOut() => _auth.signOut();
}

String? _nonEmptyString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

bool _isValidPhone(String phone) => RegExp(r'^[6-9][0-9]{7}$').hasMatch(phone);
