// lib/features/clinics/screens/manage_clinics_screen.dart

import 'package:flutter/material.dart';
import 'package:app_vet/core/services/firestore_service.dart';
import 'package:app_vet/core/models/clinica.dart';

class ManageClinicsScreen extends StatefulWidget {
  const ManageClinicsScreen({super.key});

  @override
  State<ManageClinicsScreen> createState() => _ManageClinicsScreenState();
}

class _ManageClinicsScreenState extends State<ManageClinicsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final int maxClinics = 1;

  void _showAddClinicDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController addressController = TextEditingController();
    final TextEditingController inviteCodeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Agregar Nueva Clínica'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Dirección'),
                ),
                TextField(
                  controller: inviteCodeController,
                  decoration: const InputDecoration(
                    labelText: 'Código de Invitación',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty &&
                    addressController.text.isNotEmpty &&
                    inviteCodeController.text.isNotEmpty) {
                  try {
                    await _firestoreService.addClinica(
                      nombre: nameController.text,
                      direccion: addressController.text,
                      codigoInvitacion: inviteCodeController.text,
                    );
                    if (mounted) {
                      Navigator.of(context).pop();
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error al agregar clínica: $e')),
                      );
                    }
                  }
                }
              },
              child: const Text('Agregar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestionar Clínicas')),
      body: FutureBuilder<bool>(
        future: _firestoreService.checkClinicaLimit(maxClinics),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final isLimitReached = snapshot.data ?? false;
          return StreamBuilder<List<Clinica>>(
            stream: _firestoreService.getClinicas(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Algo salió mal: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text('No hay clínicas registradas.'),
                );
              }
              final clinicas = snapshot.data!;
              return ListView.builder(
                itemCount: clinicas.length,
                itemBuilder: (context, index) {
                  final clinica = clinicas[index];
                  return ListTile(
                    title: Text(clinica.nombre),
                    subtitle: Text(clinica.direccion),
                    trailing: Text('Código: ${clinica.codigoInvitacion}'),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final isLimitReached = await _firestoreService.checkClinicaLimit(
            maxClinics,
          );
          if (isLimitReached) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'No puedes agregar más clínicas. Límite alcanzado.',
                  ),
                ),
              );
            }
          } else {
            _showAddClinicDialog();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
