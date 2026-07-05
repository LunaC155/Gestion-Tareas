import 'package:hive/hive.dart';

// Esta línea le dirá a Flutter que debe generar un archivo con el código de Hive
part 'task.g.dart'; 

@HiveType(typeId: 1)
enum TaskPriority { 
  @HiveField(0) low, 
  @HiveField(1) medium, 
  @HiveField(2) high 
}

@HiveType(typeId: 2)
enum SyncStatus { 
  @HiveField(0) synced, 
  @HiveField(1) pending, 
  @HiveField(2) conflict 
}

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  String title;
  
  @HiveField(2)
  String? description;
  
  @HiveField(3)
  bool isCompleted;
  
  @HiveField(4)
  DateTime? dueDate;
  
  @HiveField(5)
  TaskPriority priority;
  
  @HiveField(6)
  List<String> filePaths;
  
  @HiveField(7)
  SyncStatus syncStatus;
  
  @HiveField(8)
  DateTime updatedAt;

  Task({
    required this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    this.dueDate,
    this.priority = TaskPriority.medium,
    this.filePaths = const [],
    this.syncStatus = SyncStatus.pending,
    required this.updatedAt,
  });
}