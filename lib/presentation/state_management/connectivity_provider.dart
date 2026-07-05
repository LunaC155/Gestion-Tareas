import 'package:flutter/material.dart';

class ConnectivityProvider extends ChangeNotifier {
  bool _isOnline = true; // Empezamos online por defecto

  bool get isOnline => _isOnline;

  void toggleConnection() {
    _isOnline = !_isOnline;
    notifyListeners(); // Avisa a la UI y al motor para que reaccionen
    print("🌐 Red cambiada a: ${_isOnline ? 'ONLINE' : 'OFFLINE'}");
  }
}