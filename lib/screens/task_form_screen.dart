
import 'package:flutter/material.dart';
import '../models/tarea.dart';
import '../services/database_helper.dart';

class TaskFormScreen extends StatefulWidget {
  final Tarea? tarea;

  const TaskFormScreen({super.key, this.tarea});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  String _prioridadSeleccionada = 'media';
  DateTime _fechaVencimiento = DateTime.now();

  final List<String> _prioridades = ['alta', 'media', 'baja'];

  @override
  void initState() {
    super.initState();
    if (widget.tarea != null) {
      _tituloController.text = widget.tarea!.titulo;
      _descripcionController.text = widget.tarea!.descripcion ?? '';
      _prioridadSeleccionada = widget.tarea!.prioridad;
      _fechaVencimiento = DateTime.parse(widget.tarea!.fechaVencimiento);
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaVencimiento,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _fechaVencimiento) {
      setState(() {
        _fechaVencimiento = picked;
      });
    }
  }
  void _saveTask() async {
    if (_formKey.currentState!.validate()) {
      final nuevaTarea = Tarea(
        id: widget.tarea?.id,
        titulo: _tituloController.text,
        descripcion: _descripcionController.text.isEmpty ? null : _descripcionController.text,
        prioridad: _prioridadSeleccionada,
        fechaVencimiento: _fechaVencimiento.toIso8601String().split('T')[0],
        completada: widget.tarea?.completada ?? 0,
      );

      if (widget.tarea == null) {
        await DatabaseHelper().insertTarea(nuevaTarea);
      } else {
        await DatabaseHelper().updateTarea(nuevaTarea);
      }

      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tarea == null ? 'Nueva Tarea' : 'Editar Tarea'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: <Widget>[
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(labelText: 'Título'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El título es obligatorio';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(labelText: 'Descripción (Opcional)'),
                keyboardType: TextInputType.multiline,
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Prioridad'),
                value: _prioridadSeleccionada,
                items: _prioridades.map((String prioridad) {
                  return DropdownMenuItem<String>(
                    value: prioridad,
                    child: Text(prioridad.toUpperCase()),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _prioridadSeleccionada = newValue!;
                  });
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Vence: ${_fechaVencimiento.toIso8601String().split('T')[0]}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _selectDate(context),
                    child: const Text('Seleccionar Fecha'),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveTask,
                child: Text(widget.tarea == null ? 'GUARDAR TAREA' : 'ACTUALIZAR TAREA'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}