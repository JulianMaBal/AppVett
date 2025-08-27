// lib/core/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_vet/core/models/clinica.dart';
import 'package:app_vet/core/models/cliente.dart';
import 'package:app_vet/core/models/servicio.dart';
import 'package:app_vet/core/models/mascota.dart';
import 'package:app_vet/core/models/usuario.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference _clinicasCol() => _db.collection('clinicas');
  CollectionReference _rolesCol() => _db.collection('roles');
  CollectionReference _clientesCol(String clinicId) =>
      _clinicasCol().doc(clinicId).collection('clientes');
  CollectionReference _serviciosCol(String clinicId) =>
      _clinicasCol().doc(clinicId).collection('servicios');
  CollectionReference _mascotasCol(String clinicId, String clientId) =>
      _clientesCol(clinicId).doc(clientId).collection('mascotas');

  // NUEVO MÉTODO para asignar el rol de cliente
  Future<void> setClientRole({
    required String uid,
    required String clinicId,
  }) async {
    await _rolesCol().doc(uid).set({
      'uid': uid,
      'rol': 'cliente',
      'clinicId': clinicId,
    });
  }
  // ---------------------------
  // Usuarios y roles
  // ---------------------------

  Future<Usuario?> getUserRole(String uid) async {
    final userDoc = await _rolesCol().doc(uid).get();
    if (userDoc.exists) {
      return Usuario.fromJson(userDoc);
    }
    return null;
  }

  // ---------------------------
  // Clínicas
  // ---------------------------

  Future<bool> checkClinicaLimit(int limit) async {
    final snapshot = await _clinicasCol().limit(limit).get();
    return snapshot.docs.length >= limit;
  }

  Stream<List<Clinica>> getClinicas() {
    return _clinicasCol().snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => Clinica.fromJson(doc)).toList(),
    );
  }

  Future<void> addClinica({
    required String nombre,
    required String direccion,
    required String codigoInvitacion,
  }) async {
    final clinicaRef = _clinicasCol().doc(codigoInvitacion);
    await clinicaRef.set({
      'nombre': nombre,
      'direccion': direccion,
      'codigoInvitacion': codigoInvitacion,
    });
  }

  // ---------------------------
  // Clientes
  // ---------------------------

  Stream<List<Cliente>> getClientes(String clinicId, {bool activos = true}) {
    return _clientesCol(clinicId)
        .where('activo', isEqualTo: activos)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Cliente.fromJson(doc)).toList(),
        );
  }

  Future<Cliente?> getCliente(String clinicId, String clientId) async {
    final doc = await _clientesCol(clinicId).doc(clientId).get();
    if (doc.exists) {
      return Cliente.fromJson(doc);
    }
    return null;
  }

  Future<void> addClient({
    required String clinicId,
    required String uid,
    required String nombre,
    required String email,
    String? telefono,
  }) async {
    await _clientesCol(clinicId).doc(uid).set({
      'uid': uid,
      'nombre': nombre,
      'email': email,
      'telefono': telefono ?? '',
      'activo': true,
      'rol': 'cliente',
    });
  }

  Future<void> updateClient({
    required String clinicId,
    required String clientId,
    required String nombre,
    required String email,
    String? telefono,
  }) async {
    await _clientesCol(clinicId).doc(clientId).update({
      'nombre': nombre,
      'email': email,
      'telefono': telefono ?? '',
    });
  }

  Future<void> desactivarCliente({
    required String clinicId,
    required String clientId,
  }) async {
    await _clientesCol(clinicId).doc(clientId).update({'activo': false});
  }

  Future<void> activarCliente({
    required String clinicId,
    required String clientId,
  }) async {
    await _clientesCol(clinicId).doc(clientId).update({'activo': true});
  }

  // ---------------------------
  // Mascotas
  // ---------------------------

  Stream<List<Mascota>> getMascotas(String clinicId, String clientId) {
    return _mascotasCol(clinicId, clientId).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => Mascota.fromJson(doc)).toList(),
    );
  }

  Future<void> addMascota({
    required String clinicId,
    required String clientId,
    required String nombre,
    String especie = '',
    String raza = '',
  }) async {
    final newDoc = _mascotasCol(clinicId, clientId).doc();
    await newDoc.set({
      'id': newDoc.id,
      'nombre': nombre,
      'especie': especie,
      'raza': raza,
      'clienteId': clientId,
    });
  }

  // ---------------------------
  // Servicios
  // ---------------------------

  Stream<List<Servicio>> getServicios(String clinicId) {
    return _serviciosCol(clinicId).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => Servicio.fromJson(doc)).toList(),
    );
  }

  Future<void> addServicio({
    required String clinicId,
    required String nombre,
    required String descripcion,
    required double precio,
  }) async {
    final newDoc = _serviciosCol(clinicId).doc();
    await newDoc.set({
      'id': newDoc.id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
    });
  }
}
