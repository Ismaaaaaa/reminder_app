# Reminder App

Aplicación de recordatorios hecha con Flutter y Firebase. Crea tareas con fecha y hora y recibe una notificación en el móvil cuando llegue el momento.

![Demo de la aplicación](assets/images/demo.gif)

## Funcionalidades

- Autenticación de usuarios con Firebase
- Tareas con título, descripción, fecha y hora, guardadas en Cloud Firestore
- Creación y edición de tareas con selector de calendario y de hora
- Notificaciones locales programadas
- Interfaz preparada para cambiar entre idiomas y temas

## Tecnologías

- [Flutter](https://flutter.dev)
- Firebase Authentication y Cloud Firestore
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) y [timezone](https://pub.dev/packages/timezone)

## Requisitos

- Flutter SDK
- Android SDK 37
- Un Mac con Xcode para compilar en iOS
- Un proyecto de Firebase

## Instalación

1. Clona el repositorio y entra en la carpeta del proyecto.
2. Instala las dependencias:

   ```bash
   flutter pub get
   ```

3. Conecta tu proyecto de Firebase con [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup):

   ```bash
   flutterfire configure
   ```

4. En la consola de Firebase, activa Authentication y Cloud Firestore.
5. Ejecuta la aplicación:

   ```bash
   flutter run
   ```

