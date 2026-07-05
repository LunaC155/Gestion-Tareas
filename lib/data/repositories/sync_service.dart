import 'package:hive/hive.dart';
import '../../domain/entities/task.dart';
import '../datasources/fake_api.dart';

class SyncService {
  final FakeApi _api = FakeApi();

  // Función principal del motor
  Future<void> syncTasksWithServer() async {
    final box = Hive.box<Task>('tasksBox');
    
    // Buscamos solo las tareas que están en estado 'pending'
    final pendingTasks = box.values.where((t) => t.syncStatus == SyncStatus.pending).toList();

    if (pendingTasks.isEmpty) return;

    print("🔄 Sincronización iniciada: ${pendingTasks.length} tareas pendientes.");

    for (var task in pendingTasks) {
      bool success = await _api.uploadTask(task);
      
      if (success) {
        // Si el servidor dijo OK, actualizamos localmente a 'synced'
        task.syncStatus = SyncStatus.synced;
        task.updatedAt = DateTime.now();
        task.save(); // Esto actualiza la UI automáticamente gracias al ValueListenableBuilder
      }
    }
  }
}