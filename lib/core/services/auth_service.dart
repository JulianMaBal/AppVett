// lib/core/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Método para registrar un usuario con email y contraseña
  Future<UserCredential?> signUpWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Manejar excepciones de Firebase Auth
      print('Error de registro: ${e.message}');
      return null;
    }
  }

  // Método para iniciar sesión con email y contraseña
  Future<UserCredential?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Manejar excepciones de Firebase Auth
      print('Error de inicio de sesión: ${e.message}');
      rethrow; // Relanza la excepción para que pueda ser capturada en la UI
    }
  }

  // NUEVO MÉTODO para crear usuario y enviar correo
  Future<UserCredential?> signUpAndSendPasswordReset({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Enviar el correo de restablecimiento de contraseña inmediatamente
      await _auth.sendPasswordResetEmail(email: email);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Manejar errores de Firebase Auth
      return null;
    }
  }

  // Método para cerrar la sesión del usuario actual
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Stream para detectar cambios en el estado de autenticación del usuario
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}
