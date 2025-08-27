// lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:app_vet/core/services/auth_service.dart';
import 'package:app_vet/core/services/firestore_service.dart';
import 'package:app_vet/core/models/usuario.dart';
import 'package:app_vet/features/auth/screens/login_screen.dart';
import 'package:app_vet/features/clients/screens/admin_dashboard.dart';
import 'package:app_vet/features/home/screens/client_dashboard.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final FirestoreService firestoreService = FirestoreService();

    return MaterialApp(
      title: 'App Vet',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: StreamBuilder<User?>(
        stream: authService.authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData) {
            final User? user = snapshot.data;
            if (user == null) {
              return const LoginScreen();
            }
            return FutureBuilder<Usuario?>(
              future: firestoreService.getUserRole(user.uid),
              builder: (context, roleSnapshot) {
                if (roleSnapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                // CÓDIGO CORREGIDO PARA MANEJAR VALORES NULOS
                final Usuario? usuario = roleSnapshot.data;
                if (usuario != null && usuario.role == 'administrador') {
                  if (usuario.clinicId != null) {
                    return AdminDashboard(clinicId: usuario.clinicId);
                  }
                } else if (usuario != null && usuario.role == 'cliente') {
                  return const ClientDashboard();
                }
                // Si el rol o el clinicId no son válidos, regresa a la pantalla de login
                return const LoginScreen();
              },
            );
          }
          return const LoginScreen();
        },
      ),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/admin': (context) {
          final user = FirebaseAuth.instance.currentUser;
          if (user == null) {
            return const LoginScreen();
          }
          return FutureBuilder<Usuario?>(
            future: firestoreService.getUserRole(user.uid),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final Usuario? usuario = snapshot.data;
                if (usuario != null && usuario.role == 'administrador') {
                  if (usuario.clinicId != null) {
                    return AdminDashboard(clinicId: usuario.clinicId);
                  }
                }
              }
              return const LoginScreen();
            },
          );
        },
        '/client': (context) {
          final user = FirebaseAuth.instance.currentUser;
          if (user == null) {
            return const LoginScreen();
          }
          return FutureBuilder<Usuario?>(
            future: firestoreService.getUserRole(user.uid),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final Usuario? usuario = snapshot.data;
                if (usuario != null && usuario.role == 'cliente') {
                  return const ClientDashboard();
                }
              }
              return const LoginScreen();
            },
          );
        },
      },
    );
  }
}
