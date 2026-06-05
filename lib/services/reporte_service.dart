// lib/services/reporte_service.dart
// Servicio CRUD para reportes de incidencias en Cloud Firestore.
// Implementa: Crear, Leer, Actualizar y Eliminar reportes.

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reporte_model.dart';

class ReporteService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _coleccion = 'reportes';

  // ─────────────────────────────────────────
  // CREATE – Crear nuevo reporte de incidencia
  // ─────────────────────────────────────────
  Future<void> crearReporte(Reporte reporte) async {
    await _db.collection(_coleccion).add(reporte.toMap());
  }

  // ─────────────────────────────────────────
  // READ – Obtener reportes del usuario actual (stream en tiempo real)
  // ─────────────────────────────────────────
  Stream<List<Reporte>> obtenerReportesUsuario(String usuarioId) {
    return _db
        .collection(_coleccion)
        .where('usuarioId', isEqualTo: usuarioId)
        .orderBy('fechaCreacion', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Reporte.fromFirestore).toList());
  }

  // READ – Obtener TODOS los reportes (solo para panel de soporte técnico)
  Stream<List<Reporte>> obtenerTodosLosReportes() {
    return _db
        .collection(_coleccion)
        .orderBy('fechaCreacion', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Reporte.fromFirestore).toList());
  }

  // READ – Obtener un reporte por ID
  Future<Reporte?> obtenerReportePorId(String id) async {
    final doc = await _db.collection(_coleccion).doc(id).get();
    if (!doc.exists) return null;
    return Reporte.fromFirestore(doc);
  }

  // ─────────────────────────────────────────
  // UPDATE – Actualizar estado y datos del reporte
  // ─────────────────────────────────────────
  Future<void> actualizarReporte({
    required String reporteId,
    String? estado,
    String? tecnicoAsignado,
    String? comentarioSolucion,
    String? descripcion,
  }) async {
    final Map<String, dynamic> datos = {
      'fechaActualizacion': Timestamp.fromDate(DateTime.now()),
    };

    if (estado != null) datos['estado'] = estado;
    if (tecnicoAsignado != null) datos['tecnicoAsignado'] = tecnicoAsignado;
    if (comentarioSolucion != null) datos['comentarioSolucion'] = comentarioSolucion;
    if (descripcion != null) datos['descripcion'] = descripcion;

    await _db.collection(_coleccion).doc(reporteId).update(datos);
  }

  // ─────────────────────────────────────────
  // DELETE – Eliminar un reporte por ID
  // ─────────────────────────────────────────
  Future<void> eliminarReporte(String reporteId) async {
    await _db.collection(_coleccion).doc(reporteId).delete();
  }
}
