# Módulo de Notificaciones para Gestión de Plantas 🌱

## Descripción General

Este módulo implementa un sistema completo de notificaciones locales para una aplicación móvil de gestión del cuidado de plantas. Proporciona recordatorios automáticos, notificaciones de confirmación y un historial completo de actividades.

## Características Principales

### 1. Notificaciones al Añadir Plantas
- **Confirmación automática**: Se genera una notificación local cuando se añade una nueva planta
- **Mensaje personalizado**: "¡Planta [Nombre] añadida con éxito! 🌱 No olvides regarla."
- **Funcionamiento offline**: No requiere conexión a internet

### 2. Recordatorios de Riego
- **Programación personalizada**: Configuración de frecuencia y horario por el usuario
- **Acciones interactivas**: Botones para marcar como completado o posponer
- **Mensajes personalizables**: Tres estilos disponibles (amigable, formal, motivacional)
- **Notificaciones recurrentes**: Se reprograman automáticamente después de completar el riego

### 3. Configuración Avanzada
- **Activación/desactivación por planta**: Control individual de notificaciones
- **Frecuencias predefinidas**: 12 horas, 1 día, 2 días, 3 días, 1 semana
- **Horario personalizado**: Selección de hora específica para recordatorios
- **Estilos de mensaje**:
  - **Amigable**: "¡Es hora de regar tu [Planta]! 🌱 Mantenla feliz y saludable."
  - **Formal**: "Es momento de regar su planta [Planta]. Mantenga un horario regular..."
  - **Motivacional**: "¡Es hora de nutrir tu [Planta]! 💪 Cada gota cuenta..."

### 4. Historial de Notificaciones
- **Registro completo**: Todas las notificaciones enviadas se almacenan localmente
- **Categorización**: Por tipo (confirmación, riego, recordatorio)
- **Estados de seguimiento**: Completadas/pendientes
- **Limpieza automática**: Opción para eliminar historial antiguo (>30 días)

## Arquitectura del Sistema

### Componentes Principales

#### 1. Modelos de Datos
- **`ConfiguracionNotificacion`**: Configuración de notificaciones por planta
- **`HistorialNotificacion`**: Registro de notificaciones enviadas

#### 2. Servicio de Notificaciones
- **`NotificacionService`**: Clase principal que maneja todas las notificaciones
- **Inicialización automática**: Se configura al iniciar la aplicación
- **Gestión de permisos**: Solicitud automática de permisos necesarios

#### 3. Interfaces de Usuario
- **`ConfiguracionNotificaciones`**: Pantalla de configuración por planta
- **`HistorialNotificaciones`**: Visualización del historial completo

#### 4. Base de Datos
- **Tablas SQLite**: Almacenamiento local de configuraciones e historial
- **Sincronización**: Preparado para sincronización con servidor (opcional)

## Instalación y Configuración

### Dependencias Requeridas
```yaml
dependencies:
  flutter_local_notifications: ^17.2.2
  timezone: ^0.9.4
  shared_preferences: ^2.2.2
  workmanager: ^0.5.2
  permission_handler: ^11.3.1
```

### Configuración Android
```xml
<!-- Permisos en AndroidManifest.xml -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>

<!-- Receptores para notificaciones -->
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <category android:name="android.intent.category.DEFAULT" />
    </intent-filter>
</receiver>
```

### Inicialización
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar el servicio de notificaciones
  await NotificacionService.initialize();
  
  runApp(MyApp());
}
```

## Uso del Sistema

### 1. Configurar Notificaciones para una Planta
```dart
// Navegar a la configuración
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => ConfiguracionNotificaciones(
      planta: planta,
    ),
  ),
);
```

### 2. Mostrar Notificación al Añadir Planta
```dart
// Automático al guardar nueva planta
await NotificacionService.mostrarNotificacionPlantaAnadida(planta);
```

### 3. Ver Historial de Notificaciones
```dart
// Navegar al historial
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => HistorialNotificaciones(),
  ),
);
```

## Compatibilidad

### Plataformas Soportadas
- **Android**: Versión 9 (API 28) o superior
- **iOS**: Versión 13.0 o superior

### Características por Plataforma

#### Android
- ✅ Notificaciones con acciones interactivas
- ✅ Notificaciones programadas exactas
- ✅ Persistencia después del reinicio
- ✅ Iconos personalizados
- ✅ Imágenes en notificaciones

#### iOS
- ✅ Notificaciones programadas
- ✅ Persistencia después del reinicio
- ✅ Solicitud de permisos
- ⚠️ Acciones limitadas (depende de la configuración)

## Optimización y Rendimiento

### Gestión de Batería
- **Notificaciones exactas**: Solo cuando es necesario
- **Cancelación automática**: Las notificaciones obsoletas se eliminan
- **Límite de notificaciones**: Máximo una por planta por día (configurable)

### Almacenamiento
- **Base de datos local**: SQLite para configuraciones e historial
- **Limpieza automática**: Historial antiguo se puede eliminar
- **Sincronización opcional**: Preparado para sincronización con servidor

### Gestión de Memoria
- **Singleton**: Una sola instancia del servicio de notificaciones
- **Lazy loading**: Los datos se cargan solo cuando son necesarios
- **Disposición correcta**: Recursos liberados apropiadamente

## Solución de Problemas

### Problemas Comunes

#### Las notificaciones no aparecen
1. **Verificar permisos**: Usar `NotificacionService.notificacionesHabilitadas()`
2. **Solicitar permisos**: Usar `NotificacionService.solicitarPermisos()`
3. **Verificar configuración**: Asegurar que están activadas para la planta

#### Las notificaciones no persisten después del reinicio
1. **Verificar permisos BOOT_COMPLETED** en AndroidManifest.xml
2. **Verificar receptores** configurados correctamente
3. **Verificar optimización de batería** en configuración del dispositivo

#### Acciones interactivas no funcionan
1. **Verificar configuración Android** de receptores
2. **Verificar payload** de notificaciones
3. **Verificar manejo de respuestas** en el servicio

### Debugging
```dart
// Verificar notificaciones pendientes
final pendientes = await NotificacionService.obtenerNotificacionesPendientes();
print('Notificaciones pendientes: ${pendientes.length}');

// Verificar permisos
final permisos = await NotificacionService.notificacionesHabilitadas();
print('Permisos habilitados: $permisos');
```

## Futuras Mejoras

### Funcionalidades Planificadas
- [ ] Notificaciones push remotas
- [ ] Integración con calendario del sistema
- [ ] Notificaciones basadas en geolocalización
- [ ] Análisis de patrones de riego
- [ ] Notificaciones inteligentes basadas en clima
- [ ] Integración con sensores IoT

### Mejoras Técnicas
- [ ] Migración a WorkManager para tareas en segundo plano
- [ ] Implementación de notificaciones grupales
- [ ] Soporte para notificaciones ricas (multimedia)
- [ ] Análisis de rendimiento y optimización
- [ ] Tests unitarios y de integración

## Contribución

Para contribuir al desarrollo del módulo:

1. **Fork** el repositorio
2. **Crear** una rama para la nueva funcionalidad
3. **Implementar** los cambios con tests
4. **Documentar** las nuevas funcionalidades
5. **Enviar** un pull request

## Licencia

Este módulo está bajo la licencia MIT. Ver el archivo LICENSE para más detalles.

---

**Desarrollado con ❤️ para el cuidado de plantas 🌱**
