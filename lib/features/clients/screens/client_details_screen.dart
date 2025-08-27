// lib/features/clients/screens/client_details_screen.dart

import 'package:flutter/material.dart';
import 'package:app_vet/core/services/firestore_service.dart';
import 'package:app_vet/core/models/cliente.dart';
import 'package:app_vet/core/models/mascota.dart';

class ClientDetailsScreen extends StatefulWidget {
  final String clinicId;
  final String clientId;

  const ClientDetailsScreen({
    super.key,
    required this.clinicId,
    required this.clientId,
  });

  @override
  State<ClientDetailsScreen> createState() => _ClientDetailsScreenState();
}

class _ClientDetailsScreenState extends State<ClientDetailsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<Cliente?> _clienteFuture;
  late Stream<List<Mascota>> _mascotasStream;

  @override
  void initState() {
    super.initState();
    _clienteFuture = _firestoreService.getCliente(
      widget.clinicId,
      widget.clientId,
    );
    _mascotasStream = _firestoreService.getMascotas(
      widget.clinicId,
      widget.clientId,
    );
  }

  void _showAddMascotaDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController especieController = TextEditingController();
    final TextEditingController razaController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Agregar Nueva Mascota'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                TextField(
                  controller: especieController,
                  decoration: const InputDecoration(labelText: 'Especie'),
                ),
                TextField(
                  controller: razaController,
                  decoration: const InputDecoration(labelText: 'Raza'),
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
                if (nameController.text.isNotEmpty) {
                  try {
                    await _firestoreService.addMascota(
                      clinicId: widget.clinicId,
                      clientId: widget.clientId,
                      nombre: nameController.text,
                      especie: especieController.text,
                      raza: razaController.text,
                    );
                    Navigator.of(context).pop();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error al crear la mascota: $e')),
                    );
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
      appBar: AppBar(title: const Text('Detalles del Cliente')),
      body: FutureBuilder<Cliente?>(
        future: _clienteFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Algo salió mal: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Cliente no encontrado.'));
          }

          final cliente = snapshot.data!;
          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nombre: ${cliente.nombre}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Email: ${cliente.email}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Teléfono: ${cliente.telefono}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mascotas',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Mascota>>(
                  stream: _mascotasStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error al cargar mascotas: ${snapshot.error}',
                        ),
                      );
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text('Este cliente no tiene mascotas.'),
                      );
                    }

                    final mascotas = snapshot.data!;
                    return ListView.builder(
                      itemCount: mascotas.length,
                      itemBuilder: (context, index) {
                        final mascota = mascotas[index];
                        return ListTile(
                          title: Text(mascota.nombre),
                          subtitle: Text(
                            '${mascota.especie} - ${mascota.raza}',
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddMascotaDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
