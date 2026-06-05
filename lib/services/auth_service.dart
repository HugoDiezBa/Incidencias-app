// lib/services/auth_service.dart
// Servicio de autenticación con Firebase Authentication.

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream que emite el usuario actual en tiempo real
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Retorna el usuario autenticado actualmente
  User? get currentUser => _auth.currentUser;

  // INICIO DE SESIÓN con correo y contraseña
  Future<UserCredential?> iniciarSesion({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      // Manejo de errores sin exponer mensajes internos de Firebase
      throw _mapAuthError(e.code);
    }
  }

  // REGISTRO de nuevo usuario
  Future<UserCredential?> registrarUsuario({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  // CIERRE DE SESIÓN
  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  // Mapeo de códigos de error a mensajes en español sin información sensible
  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'invalid-email':
        return 'El formato del correo no es válido.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada.';
      case 'email-already-in-use':
        return 'El correo ya está registrado.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde.';
      default:
        return 'Ocurrió un error. Intenta de nuevo.';
    }
  }
}
