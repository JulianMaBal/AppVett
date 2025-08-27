// lib/features/clients/screens/admin_dashboard.dart

import 'package:flutter/material.dart';
import 'package:app_vet/core/services/auth_service.dart';
import 'package:app_vet/core/services/firestore_service.dart';
import 'package:app_vet/core/models/cliente.dart';
import 'package:app_vet/features/clients/screens/client_details_screen.dart';
import 'package:app_vet/features/services/screens/manage_services_screen.dart';
import 'package:app_vet/features/clinics/screens/manage_clinics_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminDashboard extends StatefulWidget {
  final String clinicId;
  const AdminDashboard({super.key, required this.clinicId});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  late Stream<List<Cliente>> _clientesStream;
  bool _showActiveClients = true;

  @override
  void initState() {
    super.initState();
    _clientesStream = FirestoreService().getClientes(
      widget.clinicId,
      activos: _showActiveClients,
    );
  }

  void _showCreateClientDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Registrar Nuevo Cliente'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Correo Electrónico',
                  ),
                ),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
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
                    emailController.text.isNotEmpty) {
                  try {
                    final userCredential = await AuthService()
                        .signUpAndSendPasswordReset(
                          email: emailController.text,
                          password: 'password_temporal',
                        );

                    if (userCredential != null) {
                      final user = userCredential.user;
                      if (user != null) {
                        final firestoreService = FirestoreService();
                        final adminClinicId = widget.clinicId;

                        // 1. Crear el documento del rol para el nuevo cliente
                        await firestoreService.setClientRole(
                          uid: user.uid,
                          clinicId: adminClinicId,
                        );

                        // 2. Añadir el documento del cliente en la subcolección de la clínica
                        await firestoreService.addClient(
                          clinicId: adminClinicId,
                          uid: user.uid,
                          nombre: nameController.text,
                          email: emailController.text,
                          telefono: phoneController.text,
                        );
                      }
                    }

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Cliente creado y correo de restablecimiento enviado.',
                          ),
                        ),
                      );
                    }
                  } on FirebaseAuthException catch (e) {
                    String errorMessage;
                    if (e.code == 'email-already-in-use') {
                      errorMessage = 'El correo ya está registrado.';
                    } else {
                      errorMessage = 'Error al registrar cliente: ${e.message}';
                    }
                    if (mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(errorMessage)));
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error al registrar cliente: $e'),
                        ),
                      );
                    }
                  } finally {
                    if (mounted) {
                      Navigator.of(context).pop();
                    }
                  }
                }
              },
              child: const Text('Registrar'),
            ),
          ],
        );
      },
    );
  }

  void _showEditClientDialog(BuildContext context, Cliente cliente) {
    final TextEditingController nameController = TextEditingController(
      text: cliente.nombre,
    );
    final TextEditingController emailController = TextEditingController(
      text: cliente.email,
    );
    final TextEditingController phoneController = TextEditingController(
      text: cliente.telefono,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Editar Cliente'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Correo Electrónico',
                ),
              ),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Teléfono'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty &&
                    emailController.text.isNotEmpty) {
                  try {
                    await FirestoreService().updateClient(
                      clinicId: widget.clinicId,
                      clientId: cliente.uid,
                      nombre: nameController.text,
                      email: emailController.text,
                      telefono: phoneController.text,
                    );
                    if (mounted) {
                      Navigator.of(context).pop();
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error al actualizar: $e')),
                      );
                    }
                  }
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeactivateClient(BuildContext context, Cliente cliente) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Desactivar Cliente'),
          content: Text(
            '¿Estás seguro de que quieres desactivar a ${cliente.nombre}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await FirestoreService().desactivarCliente(
                    clinicId: widget.clinicId,
                    clientId: cliente.uid,
                  );
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${cliente.nombre} ha sido desactivado.'),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error al desactivar: $e')),
                    );
                  }
                }
              },
              child: const Text('Desactivar'),
            ),
          ],
        );
      },
    );
  }

  void _confirmReactivateClient(BuildContext context, Cliente cliente) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reactivar Cliente'),
          content: Text(
            '¿Estás seguro de que quieres reactivar a ${cliente.nombre}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await FirestoreService().activarCliente(
                    clinicId: widget.clinicId,
                    clientId: cliente.uid,
                  );
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${cliente.nombre} ha sido reactivado.'),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error al reactivar: $e')),
                    );
                  }
                }
              },
              child: const Text('Reactivar'),
            ),
          ],
        );
      },
    );
  }

  void _showClientOptions(BuildContext context, Cliente cliente) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Editar cliente'),
              onTap: () {
                Navigator.of(context).pop();
                _showEditClientDialog(context, cliente);
              },
            ),
            if (cliente.activo)
              ListTile(
                leading: const Icon(Icons.person_off),
                title: const Text('Desactivar cliente'),
                onTap: () {
                  Navigator.of(context).pop();
                  _confirmDeactivateClient(context, cliente);
                },
              )
            else
              ListTile(
                leading: const Icon(Icons.person_add),
                title: const Text('Reactivar cliente'),
                onTap: () {
                  Navigator.of(context).pop();
                  _confirmReactivateClient(context, cliente);
                },
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administrador'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().signOut();
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                'Menú de Administración',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.local_hospital),
              title: const Text('Gestionar Clínicas'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ManageClinicsScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Gestionar Clientes'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        AdminDashboard(clinicId: widget.clinicId),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.miscellaneous_services),
              title: const Text('Gestionar Servicios'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        ManageServicesScreen(clinicId: widget.clinicId),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Cerrar Sesión'),
              onTap: () async {
                Navigator.of(context).pop();
                await AuthService().signOut();
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Clientes Inactivos'),
                Switch(
                  value: _showActiveClients,
                  onChanged: (value) {
                    setState(() {
                      _showActiveClients = value;
                      _clientesStream = FirestoreService().getClientes(
                        widget.clinicId,
                        activos: _showActiveClients,
                      );
                    });
                  },
                ),
                const Text('Clientes Activos'),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Cliente>>(
              stream: _clientesStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Algo salió mal: ${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text(
                      _showActiveClients
                          ? 'No hay clientes activos registrados.'
                          : 'No hay clientes inactivos registrados.',
                    ),
                  );
                }

                final clientes = snapshot.data!;
                return ListView.builder(
                  itemCount: clientes.length,
                  itemBuilder: (context, index) {
                    final cliente = clientes[index];
                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      child: ListTile(
                        title: Text(cliente.nombre),
                        subtitle: Text(cliente.email),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => ClientDetailsScreen(
                                clinicId: widget.clinicId,
                                clientId: cliente.uid,
                              ),
                            ),
                          );
                        },
                        trailing: IconButton(
                          icon: const Icon(Icons.more_vert),
                          onPressed: () {
                            _showClientOptions(context, cliente);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateClientDialog,
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
