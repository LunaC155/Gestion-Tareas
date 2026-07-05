import 'dart:math';
import '../../domain/entities/task.dart';

class FakeApi {
  // Simula enviar una tarea al servidor Node.js
  Future<bool> uploadTask(Task task) async {
    print("🛰️ Intentando subir tarea: ${task.title}...");
    
    // Simulamos latencia de red (2 segundos)
    await Future.delayed(const Duration(seconds: 2));

    // Por ahora siempre devuelve 'true' (éxito). 
    // Después podrías usar Random().nextBool() para simular errores.
    print("✅ Tarea ${task.title} guardada en el servidor.");
    return true;
  }
}