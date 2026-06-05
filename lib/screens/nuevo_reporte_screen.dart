// lib/screens/nuevo_reporte_screen.dart
// Pantalla para registrar un nuevo reporte de incidencia (CREATE).

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/reporte_model.dart';
import '../services/reporte_service.dart';

class NuevoReporteScreen extends StatefulWidget {
  const NuevoReporteScreen({super.key});

  @override
  State<NuevoReporteScreen> createState() => _NuevoReporteScreenState();
}

class _NuevoReporteScreenState extends State<NuevoReporteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _equipoController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _reporteService = ReporteService();

  String? _tipoSeleccionado;
  bool _enviando = false;

  final List<String> _tiposProblema = [
    'Falla en computadora',
    'Problema de red / internet',
    'Error de sistema o software',
    'Impresora',
    'Correo electrónico',
    'Teléfono / extensión',
    'Servidor / acceso remoto',
    'Otro',
  ];

  @override
  void dispose() {
    _equipoController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _enviarReporte() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tipoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona el tipo de problema')),
      );
      return;
    }

    setState(() => _enviando = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final reporte = Reporte(
        usuarioId: user.uid,
        usuarioEmail: user.email ?? '',
        tipoProblema: _tipoSeleccionado!,
        equipoAfectado: _equipoController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        fechaCreacion: DateTime.now(),
      );

      await _reporteService.crearReporte(reporte);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reporte enviado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Reporte'),
        backgroundColor: const Color(0xFF1D9E75),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tipo de problema
              const Text('Tipo de problema *',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _tipoSeleccionado,
                hint: const Text('Selecciona una opción'),
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
                items: _tiposProblema
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _tipoSeleccionado = v),
              ),
              const SizedBox(height: 18),

              // Equipo afectado
              const Text('Equipo o área afectada *',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _equipoController,
                decoration: InputDecoration(
                  hintText: 'Ej: PC-015, Sala de juntas, Impresora piso 3',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 18),

              // Descripción
              const Text('Descripción del problema *',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descripcionController,
                maxLines: 4,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: 'Describe el problema con detalle...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Campo requerido';
                  if (v.trim().length < 10) return 'Descripción muy corta';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Botón enviar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _enviando ? null : _enviarReporte,
                  icon: _enviando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.send, color: Colors.white),
                  label: Text(
                    _enviando ? 'Enviando...' : 'Enviar Reporte',
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D9E75),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
