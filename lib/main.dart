import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/firebase_auth_repository.dart';
import 'data/firebase_parcel_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    ClothyCargoApp(
      authRepository: FirebaseAuthRepository(
        FirebaseAuth.instance,
        FirebaseFirestore.instance,
      ),
      parcelRepository: FirebaseParcelRepository(FirebaseFirestore.instance),
    ),
  );
}
