// lib/features/clinics/screens/clinics_list_screen.dart

import 'package:flutter/material.dart';
import 'package:app_vet/core/models/clinica.dart';
import 'package:app_vet/core/services/firestore_service.dart';

class ClinicsListScreen extends StatelessWidget {
  const ClinicsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Clínicas')),
      body: StreamBuilder<List<Clinica>>(
        stream: FirestoreService().getClinicas(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Algo salió mal: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay clínicas registradas.'));
          }

          final clinics = snapshot.data!;

          return ListView.builder(
            itemCount: clinics.length,
            itemBuilder: (context, index) {
              final clinica = clinics[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text(clinica.nombre),
                  subtitle: Text(clinica.direccion),
                  trailing: Text('Código: ${clinica.codigoInvitacion}'),
                  onTap: () {
                    // TODO: Navegar a la pantalla de detalles de la clínica
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Navegar a la pantalla para agregar una nueva clínica
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
