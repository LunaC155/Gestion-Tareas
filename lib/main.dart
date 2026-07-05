import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart'; 
import 'domain/entities/task.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/state_management/connectivity_provider.dart'; 

void main() async {
  // Asegura que Flutter esté listo antes de inicializar Hive
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa Hive para la web/móvil
  await Hive.initFlutter();
  
  // Registra los adaptadores de forma segura (verifica si ya existen)
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(TaskPriorityAdapter());
  if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(SyncStatusAdapter());
  
  // Abre la "caja" (tabla) donde guardaremos las tareas
  await Hive.openBox<Task>('tasksBox');

  runApp(
    // Envolvemos la App con MultiProvider para manejar estados globales (como el internet)
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
      ],
      child: const GestionTareasApp(),
    ),
  );
}

class GestionTareasApp extends StatelessWidget {
  const GestionTareasApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión de Tareas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}