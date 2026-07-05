import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart'; // Importación de Provider
import '../../domain/entities/task.dart';
import '../state_management/connectivity_provider.dart'; // Importación del estado de red
import '../../data/repositories/sync_service.dart'; // Importación del motor de sincronización
import 'add_task_screen.dart';
import 'task_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Escuchamos activamente el estado de la conexión en toda la pantalla
    final connectivity = Provider.of<ConnectivityProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Tareas'),
        actions: [
          IconButton(
            // El icono y el color cambian dinámicamente si estamos Online u Offline
            icon: Icon(
              connectivity.isOnline ? Icons.cloud_done : Icons.cloud_off,
              color: connectivity.isOnline ? Colors.green : Colors.red,
            ),
            onPressed: () {
              // Cambiamos el estado de la red (Interruptor manual para probar)
              connectivity.toggleConnection();
              
              // Si pasamos a estar Online, despertamos al motor de sincronización
              if (connectivity.isOnline) {
                SyncService().syncTasksWithServer();
              }
            },
            tooltip: connectivity.isOnline ? 'En línea (Toca para desconectar)' : 'Modo Offline (Toca para conectar)',
          )
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Task>('tasksBox').listenable(),
        builder: (context, Box<Task> box, _) {
          if (box.values.isEmpty) {
            return const Center(child: Text('No hay tareas. ¡Agrega una!'));
          }
          final tasks = box.values.toList();
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return _TaskCard(task: task);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTaskScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final Task task;

  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () {
          // Navegar a la pantalla de detalles al tocar la tarjeta
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TaskDetailScreen(task: task),
            ),
          );
        },
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (bool? value) {
            // Actualizar estado en Hive y marcar sincronización pendiente
            task.isCompleted = value!;
            task.updatedAt = DateTime.now();
            task.syncStatus = SyncStatus.pending;
            task.save(); // Guarda los cambios en Hive local
          },
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(task.description ?? ''),
        trailing: task.syncStatus == SyncStatus.pending
            ? const Tooltip(
                message: 'Pendiente de sincronizar',
                child: Icon(Icons.cloud_sync, color: Colors.orange),
              )
            : const Icon(Icons.cloud_done, color: Colors.green),
      ),
    );
  }
}