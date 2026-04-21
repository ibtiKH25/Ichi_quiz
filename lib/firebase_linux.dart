import 'package:firebase_core/firebase_core.dart';

class FirebaseLinux {
  static FirebaseOptions get options {
    return const FirebaseOptions(
      apiKey: 'AIzaSyB8lxxxxxxxxxxxxxxxxxxx',  // À remplacer par votre vraie clé
      appId: '1:3071933608:web:05ce57aafa0c5c1692969d',
      messagingSenderId: '3071933608',
      projectId: 'ichi-quiz',
      storageBucket: 'ichi-quiz.appspot.com',
      authDomain: 'ichi-quiz.firebaseapp.com',
    );
  }
}
