// lib/core/models/clinica.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class Clinica {
  final String id;
  final String nombre;
  final String direccion;
  final String codigoInvitacion;

  Clinica({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.codigoInvitacion,
  });

  // Mantén el método fromJson para uso general
  factory Clinica.fromJson(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Clinica(
      id: doc.id,
      nombre: data['nombre'] as String,
      direccion: data['direccion'] as String,
      codigoInvitacion: data['codigoInvitacion'] as String,
    );
  }

  // Agrega un nuevo método fromFirestore que llame a fromJson
  factory Clinica.fromFirestore(DocumentSnapshot doc) {
    return Clinica.fromJson(doc);
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'direccion': direccion,
      'codigoInvitacion': codigoInvitacion,
    };
  }
}
