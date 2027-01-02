# Gains

**Entrena con intención. Registra tu progreso.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Estado-Riverpod-2563EB)
![Offline](https://img.shields.io/badge/Enfoque-offline--first-0F172A)

Gains es una aplicación de entrenamiento para organizar tus rutinas y seguir tu progreso en el gimnasio. Su diseño está pensado para que registrar una serie sea sencillo y para que puedas continuar entrenando aunque no tengas conexión.

## ¿Qué podrás hacer?

- Crear un perfil y definir tus objetivos de entrenamiento.
- Explorar una selección de ejercicios y organizar rutinas a tu medida.
- Registrar series, repeticiones y cargas mientras entrenas, con un temporizador de descanso.
- Consultar tu historial, evolución, asistencia y marcas personales.
- Personalizar la experiencia con temas claro y oscuro.

## Estado del proyecto

Gains se encuentra en desarrollo activo. La aplicación permite completar la bienvenida, crear y editar rutinas, seleccionar ejercicios, registrar entrenamientos en vivo con temporizador de descanso y resumen, y consultar el progreso, el historial y los ajustes.

Los datos del usuario (perfil, ajustes, rutinas, pesajes, historial y sesiones en curso) se guardan localmente sin conexión mediante Drift y SQLite, tanto en dispositivos móviles como en navegador web. La aplicación inicia limpia y ofrece en Ajustes la opción de cargar datos demo para explorar todas las pantallas. Además, si cierras o recargas la aplicación durante un entrenamiento, Gains detecta la sesión interrumpida al volver a abrirla para reanudarla en el punto exacto donde la dejaste o descartarla.

El catálogo de 106 ejercicios carga miniaturas y animaciones técnicas bajo demanda desde CDN y las almacena en una caché local para consulta sin conexión. Desde Ajustes es posible descargar de forma manual todo el material visual de tus rutinas antes de entrenar offline y limpiar la caché cuando lo necesites; si un ejercicio aún no fue descargado, la interfaz muestra un respaldo limpio para que puedas seguir entrenando sin interrupciones.

En próximas etapas se incorporarán servicios opcionales de respaldo en la nube.

## Vista previa

Para ejecutar el proyecto en un navegador con Flutter instalado:

```sh
flutter pub get
flutter run -d chrome
```

El diseño, las imágenes y las fuentes utilizadas en la interfaz se describen en el [inventario de recursos](assets/README.md).
