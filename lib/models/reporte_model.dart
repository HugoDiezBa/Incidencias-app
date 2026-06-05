// lib/models/reporte_model.dart
// Modelo de datos para los reportes de incidencias tecnológicas.

import 'package:cloud_firestore/cloud_firestore.dart';

class Reporte {
  final String? id;
  final String usuarioId;
  final String usuarioEmail;
  final String tipoProblema;
  final String equipoAfectado;
  final String descripcion;
  final String estado;
  final String? tecnicoAsignado;
  final String? comentarioSolucion;
  final DateTime fechaCreacion;
  final DateTime? fechaActualizacion;

  Reporte({
    this.id,
    required this.usuarioId,
    required this.usuarioEmail,
    required this.tipoProblema,
    required this.equipoAfectado,
    required this.descripcion,
    this.estado = 'Pendiente',
    this.tecnicoAsignado,
    this.comentarioSolucion,
    required this.fechaCreacion,
    this.fechaActualizacion,
  });

  // Convierte el modelo a un Map para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'usuarioId': usuarioId,
      'usuarioEmail': usuarioEmail,
      'tipoProblema': tipoProblema,
      'equipoAfectado': equipoAfectado,
      'descripcion': descripcion,
      'estado': estado,
      'tecnicoAsignado': tecnicoAsignado,
      'comentarioSolucion': comentarioSolucion,
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
      'fechaActualizacion': fechaActualizacion != null
          ? Timestamp.fromDate(fechaActualizacion!)
          : null,
    };
  }

  // Crea un modelo desde un DocumentSnapshot de Firestore (READ)
  factory Reporte.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Reporte(
      id: doc.id,
      usuarioId: data['usuarioId'] ?? '',
      usuarioEmail: data['usuarioEmail'] ?? '',
      tipoProblema: data['tipoProblema'] ?? '',
      equipoAfectado: data['equipoAfectado'] ?? '',
      descripcion: data['descripcion'] ?? '',
      estado: data['estado'] ?? 'Pendiente',
      tecnicoAsignado: data['tecnicoAsignado'],
      comentarioSolucion: data['comentarioSolucion'],
      fechaCreacion: (data['fechaCreacion'] as Timestamp).toDate(),
      fechaActualizacion: data['fechaActualizacion'] != null
          ? (data['fechaActualizacion'] as Timestamp).toDate()
          : null,
    );
  }

  // Crea una copia del modelo con campos modificados (para UPDATE)
  Reporte copyWith({
    String? estado,
    String? tecnicoAsignado,
    String? comentarioSolucion,
    String? descripcion,
    DateTime? fechaActualizacion,
  }) {
    return Reporte(
      id: id,
      usuarioId: usuarioId,
      usuarioEmail: usuarioEmail,
      tipoProblema: tipoProblema,
      equipoAfectado: equipoAfectado,
      descripcion: descripcion ?? this.descripcion,
      estado: estado ?? this.estado,
      tecnicoAsignado: tecnicoAsignado ?? this.tecnicoAsignado,
      comentarioSolucion: comentarioSolucion ?? this.comentarioSolucion,
      fechaCreacion: fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }
}
