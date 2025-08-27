// lib/core/models/servicio.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Servicio {
  final String id;
  final String nombre;
  final String descripcion;
  final double precio;

  const Servicio({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
  });

  factory Servicio.fromJson(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return Servicio(
      id: doc.id,
      nombre: (data?['nombre'] as String?) ?? '',
      descripcion: (data?['descripcion'] as String?) ?? '',
      precio: (data?['precio'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'nombre': nombre, 'descripcion': descripcion, 'precio': precio};
  }
}
