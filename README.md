<div align="center">
  <img src="https://storage.googleapis.com/cms-storage-bucket/0dbfcc7a59cd1cf16282.png" alt="Flutter Logo" width="100"/>

  # 📋 Gestión de Tareas App
  
  **Tu productividad, sin interrupciones. Incluso sin conexión.**
  
  [![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](#)
  [![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)](#)
  [![Clean Architecture](https://img.shields.io/badge/Clean-Architecture-success?style=for-the-badge)](#)
</div>

<br/>

## 🚀 Sobre el Proyecto

**Gestión de Tareas** es una solución móvil robusta creada con **Flutter**, cuyo objetivo principal es brindar una experiencia fluida para la administración del tiempo y las responsabilidades, independientemente de tu conectividad de red.

El proyecto destaca por su enfoque **offline-first**, asegurando que nunca pierdas tu flujo de trabajo si te quedas sin internet. 

---

## ✨ Características Principales

- 📡 **Offline-First (Cero interrupciones):** Trabaja sin internet. Tus tareas se guardan de forma local y segura.
- 📎 **Archivos Adjuntos:** Sube imágenes o documentos directamente desde tu dispositivo a cada tarea.
- ⭐ **Gestión de Prioridades:** Clasifica tus pendientes para enfocarte en lo que realmente importa.
- 🔄 **Preparada para la Nube:** Cada tarea genera un identificador único (UUID), sentando las bases para una futura sincronización en tiempo real sin colisiones de datos.

---

## 🛠️ Tecnologías y Arquitectura

Esta aplicación no es solo un simple "To-Do List", está construida siguiendo estándares profesionales de la industria:

### 🏗 Arquitectura Limpia (Clean Architecture)
El código base está rigurosamente estructurado en capas para facilitar el mantenimiento y la escalabilidad:
- 🧱 `core/` - Utilidades y configuraciones globales.
- 🧠 `domain/` - Reglas de negocio puras (Entidades y Repositorios).
- 💾 `data/` - Implementación de la base de datos y fuentes de datos.
- 📱 `presentation/` - Interfaz de usuario y manejo de estado.

### 📦 Paquetes Clave
*   **[Hive](https://pub.dev/packages/hive)**: Base de datos local NoSQL ultrarrápida.
*   **[Provider](https://pub.dev/packages/provider)**: Inyección de dependencias y gestión del estado global (incluyendo el monitoreo de conectividad de red).
*   **[File Picker](https://pub.dev/packages/file_picker)**: Acceso nativo para adjuntar archivos del dispositivo.
*   **[UUID](https://pub.dev/packages/uuid)**: Generación de identificadores únicos universales.

---

<div align="center">
  <i>Construido con ❤️ usando Flutter</i>
</div>
