// lib/core/models/mascota.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Mascota {
  final String id;
  final String nombre;
  final String especie;
  final String raza;
  final int edad;
  final String propietarioId;

  Mascota({
    required this.id,
    required this.nombre,
    required this.especie,
    required this.raza,
    required this.edad,
    required this.propietarioId,
  });

  factory Mascota.fromJson(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return Mascota(
      id: doc.id,
      nombre: (data?['nombre'] as String?) ?? '',
      especie: (data?['especie'] as String?) ?? '',
      raza: (data?['raza'] as String?) ?? '',
      edad: (data?['edad'] as int?) ?? 0,
      propietarioId: (data?['propietarioId'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'especie': especie,
      'raza': raza,
      'edad': edad,
      'propietarioId': propietarioId,
    };
  }
}
