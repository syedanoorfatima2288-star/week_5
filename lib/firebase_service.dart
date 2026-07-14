import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Task 1 & 2: Sign Up with Email & Passwo2w rd + Store data in Firestore
  Future<String?> signUpUser({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Create user in Firebase Authentication
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Task 3: Store user details in Cloud Firestore using their unique UID
      if (credential.user != null) {
        await _firestore.collection('users').doc(credential.user!.uid).set({
          'uid': credential.user!.uid,
          'name': name,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return null; // Return null if successful (no error message)
    } on FirebaseAuthException catch (e) {
      return e.message; // Return the exact Firebase error message
    } catch (e) {
      return "An unexpected error occurred.";
    }
  }

  // Task 2: Log In with Email & Password
  Future<String?> logInUser({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // Task 3: Retrieve and stream user data from Cloud Firestore in real-time
  Stream<DocumentSnapshot> streamUserData() {
    final user = _auth.currentUser;
    if (user != null) {
      return _firestore.collection('users').doc(user.uid).snapshots();
    }
    throw Exception("No authenticated user found.");
  }

  // Log Out
  Future<void> logOutUser() async {
    await _auth.signOut();
  }
}