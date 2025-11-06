

import 'package:flutter/material.dart';
import '../models/tarea.dart';
import '../services/database_helper.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Lista para almacenar las tareas de la BD
  List<Tarea> _tareas = [];
  // Instancia del Helper para interactuar con SQLite
  final _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _loadTareas();
  }

  // R - Leer: Carga la lista de tareas [cite: 55]
  void _loadTareas() async {
    final tareas = await _dbHelper.getTareas();
    setState(() {
      _tareas = tareas;
    });
  }

  // U - Actualizar: Cambia el estado 'completada' [cite: 58]
  void _toggleCompleted(Tarea tarea) async {
    final updatedTarea = Tarea(
      id: tarea.id,
      titulo: tarea.titulo,
      descripcion: tarea.descripcion,
      prioridad: tarea.prioridad,
      fechaVencimiento: tarea.fechaVencimiento,
      // Cambia el estado: 0 -> 1, 1 -> 0
      completada: tarea.completada == 0 ? 1 : 0,
    );
    await _dbHelper.updateTarea(updatedTarea);
    _loadTareas(); // Recarga la lista
  }

  // D - Eliminar: Borra la tarea con confirmación [cite: 59]
  void _deleteTarea(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: const Text('¿Estás seguro de que quieres eliminar esta tarea?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Eliminar')),
        ],
      ),
    );

    if (confirmed == true) {
      await _dbHelper.deleteTarea(id);
      _loadTareas(); // Recarga la lista
      // Opcional: Mostrar un Snackbar de éxito
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tarea eliminada correctamente')),
        );
      }
    }
  }

  // Navegar a TaskFormScreen (para Crear o Editar)
  void _navigateToForm({Tarea? tarea}) async {
    final shouldReload = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TaskFormScreen(tarea: tarea),
      ),
    );
    // Si el formulario regresa 'true', recarga la lista
    if (shouldReload == true) {
      _loadTareas();
    }
  }

  // Función de ayuda para estilos de prioridad
  Color _getPrioridadColor(String prioridad) {
    switch (prioridad) {
      case 'alta':
        return const Color.fromARGB(255, 59, 47, 46);
      case 'media':
        return const Color.fromARGB(255, 212, 212, 212);
      case 'baja':
        return const Color.fromARGB(255, 0, 53, 2);
      default:
        return const Color.fromARGB(255, 61, 29, 29);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrador de Tareas UAC'),
        centerTitle: true,
      ),
      body: _tareas.isEmpty
          ? const Center(child: Text('No hay tareas. ¡Agrega una nueva!'))
          : ListView.builder(
        itemCount: _tareas.length,
        itemBuilder: (context, index) {
          final tarea = _tareas[index];
          final isCompleted = tarea.completada == 1;

          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: ListTile(
              // Checkbox para el estado [cite: 38]
              leading: Checkbox(
                value: isCompleted,
                onChanged: (_) => _toggleCompleted(tarea),
                activeColor: _getPrioridadColor(tarea.prioridad),
              ),
              // Título y Prioridad [cite: 35, 36]
              title: Text(
                tarea.titulo,
                style: TextStyle(
                  decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                'Prioridad: ${tarea.prioridad.toUpperCase()} | Vence: ${tarea.fechaVencimiento}', // [cite: 36, 37]
                style: TextStyle(
                  color: _getPrioridadColor(tarea.prioridad),
                  fontStyle: FontStyle.italic,
                ),
              ),
              // Botón de edición
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icono para navegar a editar
                  IconButton(
                    icon: const Icon(Icons.edit, color: Color.fromARGB(255, 179, 210, 235)),
                    onPressed: () => _navigateToForm(tarea: tarea),
                  ),
                  // Icono para eliminar
                  IconButton(
                    icon: const Icon(Icons.delete, color: Color.fromARGB(255, 133, 13, 93)),
                    onPressed: () => _deleteTarea(tarea.id!),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      // Botón flotante para agregar nuevas tareas [cite: 42]
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        tooltip: 'Agregar Tarea',
        child: const Icon(Icons.add),
      ),
    );
  }
}