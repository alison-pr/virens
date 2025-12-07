# Solución para Notificaciones en Segundo Plano

## Problema Identificado

Las notificaciones no aparecían cuando la aplicación estaba cerrada o en segundo plano. Esto se debía a varios factores:

1. **Falta de permisos adecuados** en Android
2. **WorkManager no configurado correctamente**
3. **Notificaciones programadas no se restauraban** al reiniciar la app
4. **Falta de verificación de estado** de las notificaciones

## Solución Implementada

### 1. Permisos de Android Mejorados

Se agregaron los siguientes permisos en `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- Permisos adicionales para WorkManager -->
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS"/>
<uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
```

### 2. Configuración de WorkManager

Se mejoró la configuración en `lib/servicios/trabajo_background.dart`:

- **Frecuencia reducida**: De 1 hora a 15 minutos (mínimo permitido)
- **Constraints agregadas**: Para mejor control del comportamiento
- **Manejo de errores**: Try-catch para evitar crashes
- **Métodos de verificación**: Para diagnosticar problemas

### 3. Servicio de Notificaciones Mejorado

Se agregaron nuevos métodos en `lib/servicios/notificacion_service.dart`:

- `verificarYReprogramarNotificaciones()`: Verifica y reprograma notificaciones al iniciar la app
- `verificarEstadoNotificaciones()`: Diagnostica si las notificaciones están funcionando
- Mejor manejo de errores y logging

### 4. Inicialización Mejorada

En `lib/main.dart` se agregó:

```dart
// Verificar y reprogramar notificaciones al iniciar la app
await NotificacionService.verificarYReprogramarNotificaciones();
```

### 5. Dependencias de Android

Se agregaron dependencias en `android/app/build.gradle.kts`:

```kotlin
dependencies {
    implementation("androidx.work:work-runtime-ktx:2.8.1")
    implementation("androidx.startup:startup-runtime:1.1.1")
}
```

## Cómo Funciona Ahora

### 1. Al Iniciar la Aplicación

1. Se inicializa el servicio de notificaciones
2. Se configura WorkManager para tareas en segundo plano
3. Se verifica si hay notificaciones programadas
4. Si faltan notificaciones, se reprograman automáticamente

### 2. En Segundo Plano

1. WorkManager ejecuta tareas cada 15 minutos
2. Se verifica si es hora de enviar notificaciones
3. Se envían notificaciones inmediatas si es necesario
4. Se actualiza el historial de notificaciones

### 3. Al Recibir Notificaciones

1. Se pueden marcar como completadas
2. Se pueden posponer (si está habilitado)
3. Se reprograma la siguiente notificación
4. Se guarda en el historial

## Pasos para Probar

### 1. Limpiar y Reconstruir

```bash
flutter clean
flutter pub get
flutter run
```

### 2. Verificar Permisos

1. Ir a Configuración > Aplicaciones > Tu App
2. Verificar que los permisos de notificación estén concedidos
3. Desactivar optimización de batería para la app

### 3. Probar Notificaciones

1. Configurar una planta con notificaciones
2. Cerrar la aplicación completamente
3. Esperar a que llegue la hora programada
4. Verificar que aparezca la notificación

## Troubleshooting

### Si las notificaciones no aparecen:

1. **Verificar permisos**: Ir a Configuración > Aplicaciones > Tu App > Permisos
2. **Desactivar optimización de batería**: Configuración > Batería > Optimización de batería
3. **Reiniciar el dispositivo**: A veces es necesario después de cambios de permisos
4. **Verificar logs**: Usar `flutter logs` para ver errores

### Comandos útiles:

```bash
# Ver logs en tiempo real
flutter logs

# Limpiar cache
flutter clean

# Reconstruir
flutter pub get
flutter run
```

## Notas Importantes

1. **Android 12+**: Requiere permisos adicionales para notificaciones exactas
2. **Optimización de batería**: Puede interferir con las notificaciones
3. **WorkManager**: Tiene limitaciones en frecuencia (mínimo 15 minutos)
4. **Notificaciones exactas**: Requieren permisos especiales en Android 12+

## Configuración Recomendada para Usuarios

1. **Desactivar optimización de batería** para la aplicación
2. **Conceder todos los permisos** de notificación
3. **Mantener la aplicación** en la lista de aplicaciones no optimizadas
4. **Verificar configuración** de notificaciones en el sistema

Esta solución debería resolver el problema de las notificaciones que no aparecen cuando la aplicación está cerrada. 