// lib/screens/soporte_screen.dart
// Panel de soporte técnico: visualiza todos los reportes y los actualiza (UPDATE + READ).

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/reporte_model.dart';
import '../services/reporte_service.dart';

class SoporteScreen extends StatelessWidget {
  const SoporteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reporteService = ReporteService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Soporte'),
        backgroundColor: const Color(0xFF6A1B9A),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Reporte>>(
        stream: reporteService.obtenerTodosLosReportes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final reportes = snapshot.data ?? [];

          if (reportes.isEmpty) {
            return const Center(
              child: Text('No hay reportes registrados',
                  style: TextStyle(color: Colors.grey)),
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
                child: ExpansionTile(
                  title: Text(r.tipoProblema,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('${r.usuarioEmail} · ${r.estado}',
                      style: const TextStyle(fontSize: 12)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Equipo: ${r.equipoAfectado}',
                              style: const TextStyle(fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(r.descripcion, style: const TextStyle(fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(
                            'Fecha: ${DateFormat('dd/MM/yyyy HH:mm').format(r.fechaCreacion)}',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          const SizedBox(height: 12),
                          // Botón para actualizar el reporte (UPDATE)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: const Text('Actualizar reporte'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6A1B9A),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () =>
                                  _mostrarDialogActualizar(context, r, reporteService),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _mostrarDialogActualizar(
      BuildContext context, Reporte reporte, ReporteService service) {
    String? estadoSeleccionado = reporte.estado;
    final tecnicoCtrl = TextEditingController(text: reporte.tecnicoAsignado ?? '');
    final comentarioCtrl = TextEditingController(text: reporte.comentarioSolucion ?? '');

    final estados = ['Pendiente', 'En proceso', 'Asignado a técnico', 'Resuelto'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Actualizar reporte',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              const Text('Estado del reporte',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: estadoSeleccionado,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                items: estados
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setModalState(() => estadoSeleccionado = v),
              ),
              const SizedBox(height: 12),

              const Text('Técnico asignado',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: tecnicoCtrl,
                decoration: InputDecoration(
                  hintText: 'Nombre del técnico',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              const SizedBox(height: 12),

              const Text('Comentario de solución',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: comentarioCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Describe la solución aplicada...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A1B9A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () async {
                    await service.actualizarReporte(
                      reporteId: reporte.id!,
                      estado: estadoSeleccionado,
                      tecnicoAsignado: tecnicoCtrl.text.trim().isEmpty
                          ? null : tecnicoCtrl.text.trim(),
                      comentarioSolucion: comentarioCtrl.text.trim().isEmpty
                          ? null : comentarioCtrl.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reporte actualizado'),
                          backgroundColor: Colors.purple,
                        ),
                      );
                    }
                  },
                  child: const Text('Guardar cambios', style: TextStyle(fontSize: 15)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
