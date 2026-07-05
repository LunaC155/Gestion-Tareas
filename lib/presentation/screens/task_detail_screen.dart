import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/task.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task task; // Recibe la tarea a visualizar/editar

  const TaskDetailScreen({Key? key, required this.task}) : super(key: key);

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  // Controles del formulario
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TaskPriority _selectedPriority;
  late DateTime? _selectedDueDate;
  
  bool _isEditing = false; // Estado para alternar entre "Ver" y "Editar"

  @override
  void initState() {
    super.initState();
    // Inicializamos los controles con los datos actuales de la tarea
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(text: widget.task.description);
    _selectedPriority = widget.task.priority;
    _selectedDueDate = widget.task.dueDate;
  }

  // Función para guardar los cambios en Hive
  void _saveChanges() {
    // Actualizamos el objeto Task local
    widget.task.title = _titleController.text;
    widget.task.description = _descriptionController.text;
    widget.task.priority = _selectedPriority;
    widget.task.dueDate = _selectedDueDate;
    widget.task.syncStatus = SyncStatus.pending; // Marcar como pendiente de subir de nuevo
    widget.task.updatedAt = DateTime.now(); // Actualizar fecha de modificación
    
    widget.task.save(); // Magia de HiveObject, guarda en la DB

    setState(() { _isEditing = false; }); // Volver al modo vista
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tarea actualizada')));
  }

 
void _deleteTask() {
    // Elimina la tarea físicamente de la base de datos de Hive
    widget.task.delete(); 
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tarea eliminada localmente'))
    );
    Navigator.pop(context); // Regresamos a la lista principal
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Tarea' : 'Detalles'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.visibility : Icons.edit),
            onPressed: () {
              setState(() { _isEditing = !_isEditing; });
            },
            tooltip: _isEditing ? 'Cancelar edición' : 'Editar',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteTask,
            tooltip: 'Borrar tarea',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sección de detalles fijos (Estado de sincronización e ID)
            Wrap(
              spacing: 12,
              children: [
                _StatusIndicator(status: widget.task.syncStatus),
                Chip(label: Text('Prioridad: ${widget.task.priority.name.toUpperCase()}')),
              ],
            ),
            const SizedBox(height: 24),

            // Campos de Texto (Title/Description)
            TextFormField(
              controller: _titleController,
              enabled: _isEditing, // Se desactiva si no estamos editando
              decoration: const InputDecoration(labelText: 'Título'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              enabled: _isEditing,
              decoration: const InputDecoration(labelText: 'Descripción'),
              maxLines: 5,
            ),
            const SizedBox(height: 24),

            // Sección de Archivos Adjuntos (Vista Completa)
            const Text('Archivos Adjuntos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (widget.task.filePaths.isEmpty)
              const Center(child: Text('No hay archivos adjuntos'))
            else
              // Usaremos un Grid simple por ahora. 
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8,
                ),
                itemCount: widget.task.filePaths.length,
                itemBuilder: (context, index) {
                  // Aquí simularemos previsualización de archivos
                  return Container(
                    color: Colors.grey[200],
                    child: Center(child: Text('Archivo ${index + 1}')),
                  );
                },
              ),
            
            // Botón de subir archivo (solo en edición)
            if (_isEditing) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {}, // Simulación de subir archivo
                icon: const Icon(Icons.attach_file),
                label: const Text('Adjuntar Nuevo Archivo'),
              )
            ],

            const SizedBox(height: 48),

            // Botón Guardar (solo en edición)
            if (_isEditing)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveChanges,
                  icon: const Icon(Icons.check),
                  label: const Text('Guardar Cambios Localmente'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Un widget privado para mostrar el estado de sincronización en esta pantalla
class _StatusIndicator extends StatelessWidget {
  final SyncStatus status;
  const _StatusIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == SyncStatus.synced) {
      return Chip(avatar: Icon(Icons.cloud_done, color: Colors.green), label: Text('Sincronizado'));
    } else {
      return Chip(avatar: Icon(Icons.cloud_sync, color: Colors.orange), label: Text('Pendiente de subir'));
    }
  }
}