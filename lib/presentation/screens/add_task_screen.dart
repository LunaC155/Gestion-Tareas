// En lib/presentation/screens/add_task_screen.dart

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:file_picker/file_picker.dart'; // Importamos el paquete de archivos
import '../../domain/entities/task.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({Key? key}) : super(key: key);

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  TaskPriority _selectedPriority = TaskPriority.medium;
  
  // Lista para guardar las rutas de archivos seleccionados
  List<String> _selectedFilePaths = [];

  // Función para simular el selector de fecha (lo integraremos en el siguiente paso)
  void _selectDueDate() {
    showDatePicker(
      context: context, 
      initialDate: DateTime.now(), 
      firstDate: DateTime.now(), 
      lastDate: DateTime.now().add(const Duration(days: 365))
    ).then((date) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fecha seleccionada: $date'))));
  }

  // Función para seleccionar archivos
  void _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true, 
      type: FileType.any, // Puedes cambiar a FileType.image si solo quieres fotos
    );

    if (result != null) {
      // En la web, las rutas 'paths' no siempre funcionan, necesitaremos guardar bytes 
      // o manejar IndexedDB. Por ahora, para la vista, guardamos los nombres.
      setState(() {
        _selectedFilePaths = result.files.map((file) => file.name).toList();
      });
    }
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      // Crear objeto Tarea con archivos
      final newTask = Task(
        id: const Uuid().v4(),
        title: _titleController.text,
        description: _descriptionController.text,
        priority: _selectedPriority,
        syncStatus: SyncStatus.pending,
        filePaths: _selectedFilePaths, // Guardamos los nombres
        updatedAt: DateTime.now(),
      );

      final box = Hive.box<Task>('tasksBox');
      box.put(newTask.id, newTask);

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Tarea')),
      body: SingleChildScrollView( // Usar SingleChildScrollView para formularios largos
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Título'),
                validator: (value) => value!.isEmpty ? 'Ingresa un título' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descripción (Opcional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              // Botón de Selector de Fecha
              OutlinedButton.icon(
                onPressed: _selectDueDate, 
                icon: const Icon(Icons.date_range), 
                label: const Text('Seleccionar Fecha de Vencimiento')
              ),
              const SizedBox(height: 16),
              // Dropdown de Prioridad
              DropdownButtonFormField<TaskPriority>(
                value: _selectedPriority,
                decoration: const InputDecoration(labelText: 'Prioridad'),
                items: TaskPriority.values.map((priority) {
                  return DropdownMenuItem(
                    value: priority,
                    child: Text(priority.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() { _selectedPriority = value!; });
                },
              ),
              const SizedBox(height: 24),
              
              // Sección de Archivos Adjuntos (Punto central de este hito)
              const Text('Archivos Adjuntos (simulación local)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ..._selectedFilePaths.map((name) => Chip(
                    label: Text(name),
                    onDeleted: () {
                      setState(() { _selectedFilePaths.remove(name); });
                    },
                  )).toList(),
                  ActionChip(
                    avatar: const Icon(Icons.add),
                    label: const Text('Añadir archivo'),
                    onPressed: _pickFiles,
                  )
                ],
              ),

              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: _saveTask,
                icon: const Icon(Icons.save),
                label: const Text('Guardar Tarea Localmente'),
              )
            ],
          ),
        ),
      ),
    );
  }
}