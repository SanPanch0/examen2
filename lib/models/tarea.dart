
// lib/models/tarea.dart

class Tarea {
  // Campos de la tabla Tareas [cite: 61]
  final int? id; // INTEGER, PRIMARY KEY, AUTOINCREMENT [cite: 62]
  final String titulo; // TEXT, NOT NULL [cite: 63]
  final String? descripcion; // TEXT [cite: 65]
  final String prioridad; // TEXT: "alta", "media", "baja" [cite: 66]
  // La fecha se almacena como String en formato ISO 8601 [cite: 68]
  final String fechaVencimiento;
  // INTEGER: 0 o 1 (para representar falso/verdadero) [cite: 69]
  final int completada;

  // Constructor
  Tarea({
    this.id,
    required this.titulo,
    this.descripcion,
    required this.prioridad,
    required this.fechaVencimiento,
    this.completada = 0, // Por defecto es 0 (pendiente)
  });

  // Método para convertir el objeto Tarea a Map (para insertar en la BD)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'prioridad': prioridad,
      'fecha_vencimiento': fechaVencimiento,
      'completada': completada,
    };
  }

  // Método para crear un objeto Tarea desde un Map (obtenido de la BD)
  factory Tarea.fromMap(Map<String, dynamic> map) {
    return Tarea(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      descripcion: map['descripcion'] as String?,
      prioridad: map['prioridad'] as String,
      fechaVencimiento: map['fecha_vencimiento'] as String,
      completada: map['completada'] as int,
    );
  }
}