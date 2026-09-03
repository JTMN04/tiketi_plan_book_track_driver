import 'package:firebase_auth/firebase_auth.dart';
import 'package:tiketi_plan_book_track_driver/services/firestore_service.dart';

class AuthenticationService {
  final String errorMessage = 'An error occured';

  //Log in fuction
  static Future<String?> login({
    required String emailControllerText,
    required String passwordControllerText,
  }) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailControllerText,
        password: passwordControllerText,
      );
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred';
      if (e.code == 'user-not-found') {
        message = 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        message = 'Wrong password provided for that user.';
      } else if (e.code == 'invalid-email') {
        message = 'The email address is not valid.';
      }
      return message;
    } catch (e) {
      return 'Failed to login, please try again';
    }

    return null;
  }

  //Sign out function
  static Future<void> signout() async {
    await FirebaseAuth.instance.signOut();
  }

  //create accout
  static Future<String?> signup({
    required String emailControllerText,
    required String passwordControllerText,
    required String phoneNumberControllerText,
    required String fullNameControllerText,
  }) async {
    try {
      //Register the user
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailControllerText,
        password: passwordControllerText,
      );
      User? user = FirebaseAuth.instance.currentUser;
      print(user);
      if (user != null) {
        print('firing add user');
        FirestoreService.addUserDetails(
          detail: {
            'userName': fullNameControllerText,
            'email': emailControllerText,
            'phoneNumber': phoneNumberControllerText.trim(),
          },
          uid: user.uid,
        );

        await user.updateDisplayName(fullNameControllerText);
      }
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred';
      if (e.code == 'weak-password') {
        message = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        message = 'An account already exists for that email.';
      } else if (e.code == 'invalid-email') {
        message = 'The email address is not valid.';
      }
      return message;
    } catch (e) {
      return 'Failed to sign up, please try again';
    }

    print('successfully created acc');

    return null;
  }
}
