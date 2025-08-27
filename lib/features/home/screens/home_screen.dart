// lib/features/home/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:app_vet/core/services/auth_service.dart';
import 'package:app_vet/features/clinics/screens/clinics_list_screen.dart'; // ¡Importamos la nueva pantalla!

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              AuthService().signOut();
            },
          ),
        ],
      ),
      body: const ClinicsListScreen(), // Aquí mostramos la pantalla de clínicas
    );
  }
}
