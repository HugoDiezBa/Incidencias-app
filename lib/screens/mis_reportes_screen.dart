// lib/screens/mis_reportes_screen.dart
// Pantalla de seguimiento de reportes del usuario (READ + DELETE).

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/reporte_model.dart';
import '../services/reporte_service.dart';

class MisReportesScreen extends StatelessWidget {
  const MisReportesScreen({super.key});

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'Pendiente': return Colors.orange;
      case 'En proceso': return Colors.blue;
      case 'Asignado a técnico': return Colors.purple;
      case 'Resuelto': return Colors.green;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final reporteService = ReporteService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Reportes'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Reporte>>(
        stream: reporteService.obtenerReportesUsuario(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final reportes = snapshot.data ?? [];

          if (reportes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No tienes reportes registrados',
                      style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reportes.length,
            itemBuilder: (context, index) {
              final r = reportes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(r.tipoProblema,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _colorEstado(r.estado).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _colorEstado(r.estado), width: 0.8),
                            ),
                            child: Text(
                              r.estado,
                              style: TextStyle(
                                color: _colorEstado(r.estado),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Equipo: ${r.equipoAfectado}',
                          style: const TextStyle(fontSize: 13, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(r.descripcion,
                          style: const TextStyle(fontSize: 13),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),

                      if (r.tecnicoAsignado != null) ...[
                        const SizedBox(height: 6),
                        Text('Técnico: ${r.tecnicoAsignado}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.purple, fontWeight: FontWeight.w500)),
                      ],

                      if (r.comentarioSolucion != null) ...[
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('Solución: ${r.comentarioSolucion}',
                              style: const TextStyle(fontSize: 12, color: Colors.green)),
                        ),
                      ],

                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('dd/MM/yyyy HH:mm').format(r.fechaCreacion),
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          // DELETE: solo disponible si el reporte está pendiente
                          if (r.estado == 'Pendiente')
                            TextButton.icon(
                              icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                              label: const Text('Eliminar',
                                  style: TextStyle(color: Colors.red, fontSize: 12)),
                              onPressed: () => _confirmarEliminar(context, r.id!, reporteService),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, String id, ReporteService service) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar reporte'),
        content: const Text('¿Estás seguro de que deseas eliminar este reporte?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await service.eliminarReporte(id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Reporte eliminado'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
