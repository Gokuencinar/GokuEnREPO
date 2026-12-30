# BandLock Global — LTE/4G + 5G NR Band Control App for iOS 15–18

**BandLock Global** is the public worldwide edition of BandLock for **iOS 15–18**. Starting with 1.0 it is published in three jailbreak variants: **RootHide**, **Dopamine rootless**, and **classic rootful**.

**BandLock Global** es la edición pública internacional de BandLock para **iOS 15–18**. Desde 1.0 se publica en tres variantes de jailbreak: **RootHide**, **Dopamine rootless** y **rootful clásico**.

> Current version / Versión actual: **1.6.2** · RootHide: **iphoneos-arm64e** · Dopamine: **iphoneos-arm64** · Rootful: **iphoneos-arm**


## Español

### Interfaz

BandLock se divide en cuatro pestañas. CoreTelephony/CommCenter se ejecuta dentro de un LaunchDaemon separado (`BandLockDaemon`) y la app se comunica con él por un socket Unix local. La interfaz no crea procesos mediante `posix_spawn`:

- **Control** — estado del módem, red actual, banda servidora, modos Automático/Solo LTE/5G Auto/5G On/5G Only, selección independiente LTE y 5G NR, aplicar/restaurar y Field Test. El selector de idioma aparece arriba a la derecha junto al idioma actual.
- **Analizador** — mediciones de señal y capturas guardadas. En iOS 18, el barrido activo requiere un modo de red anterior verificado.
- **Países** — buscador con referencias LTE/NR para 160 países y territorios. Cada país muestra bandas LTE y 5G NR de referencia y su intersección con lo que reporta el módem del iPhone.
- **Ajustes** — configuración del módulo del Centro de Control (visibilidad de 2G/3G/4G/5G y modos 5G avanzados), seguida de versión actual, créditos, comprobación de actualizaciones, notas de versión, GokuEnREPO, glosario técnico y **Buy Me a Coffee**.

### Cómo funcionan los perfiles de país

Los perfiles de país son una **referencia**, no una orden automática al módem. Al pulsar **Preparar bandas compatibles**, BandLock calcula:

`bandas LTE/NR del país ∩ bandas LTE/NR soportadas por el iPhone`

El resultado se copia a **Selección pendiente**. Después debes ir a Control, revisarlo y pulsar **Aplicar selección**. Elegir un país nunca cambia el módem automáticamente.

Que una banda figure para un país no garantiza que todos los operadores la utilicen, ni que esté desplegada en tu ubicación. Los despliegues pueden variar por operador, zona, roaming y fecha.

### Funciones

- App UIKit independiente con icono en SpringBoard.
- Módulo 1×1 para Control Center con selector rápido de **Auto / 2G / 3G / 4G / 5G** y visibilidad configurable por modo. **Auto** siempre permanece disponible.
- El modo 5G puede mostrarse de forma simple como **5G** (usa 5G Auto) o, activando los modos avanzados, como **5G Auto / 5G NSA / 5G SA**. Las opciones 5G se ocultan automáticamente en dispositivos/líneas sin soporte 5G.
- Selección de todas las bandas LTE que el módem reporta como soportadas.
- Selección independiente de bandas 5G NR que el módem reporte como configurables.
- Metadatos de frecuencia y clasificación **FDD / TDD / SDL**.
- Selector agrupado por FDD, TDD, SDL y otras bandas.
- Atajos: selección activa, todas las soportadas, solo FDD y solo TDD.
- Catálogo offline y buscador de países.
- Botón **Gestionar frecuencias de <país>** en Control tras preparar un país; solo modifica la selección pendiente.
- Intersección segura entre bandas del país y capacidades reales del iPhone.
- Modos **Automático**, **Solo LTE / 4G**, **5G Auto**, **5G On** y **5G Only (SA)**.
- Las selecciones pendientes LTE y NR se conservan al actualizar estado y entre reinicios de la app; un cambio de línea puede invalidarlas.
- La fila **Resultado** permanece vacía hasta pulsar explícitamente **Actualizar estado**.
- Restauración de la selección anterior o de todas las bandas soportadas.
- Verificación posterior mediante **CoreTelephony** y un reintento si CommCenter todavía devuelve el estado anterior.
- Relectura de `supportedBands` justo antes de escribir.
- Bloqueo de selecciones vacías y de selecciones compuestas únicamente por SDL.
- Lectura experimental de la banda LTE servidora.
- Acceso a **FTMInternal / Field Test Mode**.
- Logs de diagnóstico.
- Interfaz traducible desde la propia app a español, inglés, francés, alemán, chino tradicional, chino simplificado/mandarín y japonés.
- Créditos con avatar integrado para **Gokuencinar · GokuEn**.
- Sin cambios automáticos del módem al abrir la app o al arrancar.

### Datos de países

El snapshot incluido contiene **160 países y territorios**; **156** tienen bandas LTE de referencia y **99** tienen datos 5G NR explícitos en el snapshot del 27-09-2026. BandLock conserva el dataset dentro de la app para que la consulta funcione sin conexión.

El dataset no sustituye la información oficial de cada operador. El módem del propio iPhone sigue siendo la fuente de verdad para determinar qué bandas se pueden seleccionar en ese dispositivo.

### Compatibilidad y variantes

- **RootHide:** iOS 15.0–18.x where the installed RootHide version supports the device and firmware. iOS 17 and iOS 18 support are **experimental**. The package remains `iphoneos-arm64e` as required by RootHide, while its binaries contain both arm64 and arm64e slices for older iOS 15 hardware.
- **Dopamine rootless:** iOS 15.0–18.x where the installed Dopamine version supports the device/firmware combination. iOS 17 and iOS 18 support are **experimental** and rely on community testing.
- **Rootful:** iOS 15.x–16.x on supported classic/rootful jailbreaks.
- Sileo
- **RootHide**: `com.gokuencinar.bandlock` · `iphoneos-arm64e` · validación histórica de versiones anteriores en iPhone XS con iOS 16.3.1.
- **Dopamine rootless**: `com.gokuencinar.bandlock.dopamine` · `iphoneos-arm64` · binarios arm64 + arm64e.
- **Rootful**: `com.gokuencinar.bandlock.rootful` · `iphoneos-arm` · binarios arm64, rutas clásicas `/Applications`, `/usr/libexec` y `/Library/LaunchDaemons`.
- Las variantes declaran `Conflicts:` entre sí para impedir una instalación cruzada accidental.
- App bundle: `com.gokuencinar.bandlock.app`
- Control de bandas: LTE/4G y rutas de selección 5G NR cuando el módem las reporta como configurables. Los cambios NR dependen del hardware, operador y comportamiento privado de CoreTelephony.
- Para 1.6.2, el código candidato se ha comprobado en un iPhone 11 Pro con iOS 18.7.1 y RootHide: recorridos de lectura, interfaz, Field Test y Centro de Control. Los cambios de modo/bandas, la recuperación y 5G no se han probado físicamente en esta ronda. No certifica el resto de dispositivos o jailbreaks ni la compilación exacta de publicación. Las tres variantes han superado la compilación, firma y verificación de paquete y ABI en CI; la compilación exacta de publicación no se ha instalado en un dispositivo.

## English

### Interface

BandLock uses four main tabs. CoreTelephony/CommCenter runs inside a separate LaunchDaemon (`BandLockDaemon`) and communicates with the app through a local Unix socket. The UI does not create child processes with `posix_spawn`:

- **Control** — modem status, current network, serving band, Automatic/LTE-only/5G Auto/5G On/5G Only modes, independent LTE and 5G NR selections, apply/restore actions and Field Test. The language selector is shown at the top right beside the current language.
- **Analyzer** — signal readings and saved captures. On iOS 18, active scanning requires a verified previous network mode.
- **Countries** — searchable list with LTE/NR references for 160 countries and territories with LTE and 5G NR reference bands and modem-supported intersections.
- **Settings** — Control Center configuration (2G/3G/4G/5G visibility and advanced 5G modes), followed by current version, credits, update checking, release notes, GokuEnREPO, technical glossary and **Buy Me a Coffee**.

### Country profiles

Country profiles are **reference data**, not automatic modem commands. Tapping **Prepare compatible bands** computes:

`country LTE/NR bands ∩ iPhone modem-supported LTE/NR bands`

The result becomes the **pending selection**. The user must then review it in Control and explicitly tap **Apply selection**. Selecting a country never writes to the modem automatically.

A band being listed for a country does not mean every carrier uses it or that it is deployed at the current location. Deployments vary by carrier, region, roaming and time.

### Features

- Standalone UIKit app with a Home Screen icon.
- 1×1 Control Center module with a configurable **Auto / 2G / 3G / 4G / 5G** picker. **Auto** always remains available.
- 5G can be shown as one simple **5G** option (using 5G Auto) or, with advanced modes enabled, as **5G Auto / 5G NSA / 5G SA**. 5G entries are automatically hidden on devices/lines that do not report 5G support.
- Manual selection of every LTE band reported as supported by the modem.
- Independent 5G NR selection for bands reported as configurable by the modem.
- Frequency and **FDD / TDD / SDL** metadata.
- Dynamic FDD, TDD, SDL and other-LTE groups.
- Quick actions for current active, all supported, FDD-only and TDD-only selections.
- Offline searchable country catalogue.
- **Manage frequencies for <country>** in Control after preparing a country; it only changes the pending selection.
- Safe intersection of country bands with actual iPhone modem capabilities.
- **Automatic**, **LTE / 4G only**, **5G Auto**, **5G On** and **5G Only (SA)** network modes.
- Pending LTE/NR selections survive status refreshes and app restarts; a cellular line change may invalidate them.
- The **Result** row stays empty until **Refresh status** is explicitly tapped.
- Restore previous selection or every modem-supported LTE band.
- **CoreTelephony** write verification plus one retry when CommCenter still reports the previous state.
- Fresh `supportedBands` check immediately before a write.
- Empty and SDL-only selections are rejected.
- Experimental serving-cell LTE band reading.
- Direct **FTMInternal / Field Test Mode** launcher.
- Diagnostic logs.
- In-app language selection for Spanish, English, French, German, Traditional Chinese, Simplified Chinese/Mandarin and Japanese.
- Bundled avatar and **Gokuencinar · GokuEn** credits.
- No automatic modem writes at launch or boot.

### Country data

The bundled offline snapshot contains **160 countries and territories**; **156** include LTE reference bands and **99** include explicit 5G NR data in the snapshot dated 2026-09-27.

The dataset does not replace carrier-specific official information. The iPhone modem remains the source of truth for which LTE bands can actually be selected on the device.

### Compatibility and variants

- **RootHide:** iOS 15.0–18.x where the installed RootHide version supports the device and firmware. iOS 17 and iOS 18 support are **experimental**. The package remains `iphoneos-arm64e` as required by RootHide, while its binaries contain both arm64 and arm64e slices for older iOS 15 hardware.
- **Dopamine rootless:** iOS 15.0–18.x where the installed Dopamine version supports the device/firmware combination. iOS 17 and iOS 18 support are **experimental** and rely on community testing.
- **Rootful:** iOS 15.x–16.x on supported classic/rootful jailbreaks.
- Sileo
- **RootHide**: `com.gokuencinar.bandlock` · `iphoneos-arm64e` · historical real-device validation of earlier releases on iPhone XS / iOS 16.3.1.
- **Dopamine rootless**: `com.gokuencinar.bandlock.dopamine` · `iphoneos-arm64` · arm64 + arm64e binaries.
- **Rootful**: `com.gokuencinar.bandlock.rootful` · `iphoneos-arm` · arm64 binaries with classic `/Applications`, `/usr/libexec`, and `/Library/LaunchDaemons` paths.
- The three variants declare mutual `Conflicts:` to prevent accidental cross-installation.
- App bundle: `com.gokuencinar.bandlock.app`
- LTE/4G plus 5G NR selection paths where the modem reports configurable NR bands. NR behavior depends on hardware, carrier and private CoreTelephony behavior.
- For 1.6.2, the candidate code was checked on an iPhone 11 Pro running iOS 18.7.1 with RootHide: read-only status, UI navigation, Field Test and Control Center checks. Mode/band changes, recovery and 5G were not physically tested in this round. This does not certify other devices or jailbreaks or the exact publication build. All three variants passed CI compilation, signing, package and ABI verification; the exact publication build has not been installed on a device.

## Install / Instalación

Add this repository to Sileo / Añade este repositorio a Sileo:

```
https://raw.githubusercontent.com/Gokuencinar/GokuEnREPO/main/
```

Then install **BandLock (RootHide)**, **BandLock (Dopamine)**, or **BandLock (Rootful)** according to your jailbreak. The app will appear on the Home Screen after installation.

Después instala **BandLock (RootHide)**, **BandLock (Dopamine)** o **BandLock (Rootful)** según tu jailbreak. La app aparecerá en la pantalla de inicio tras la instalación.

## Community testing / Pruebas comunitarias

Compatibility reports from different iPhone models, carriers and countries are useful, especially corrections to country reference data:

**[BandLock Global — community compatibility reports / pruebas de compatibilidad](https://github.com/Gokuencinar/GokuEnREPO/issues/1)**

Please never publish IMEI, IMSI, ICCID, phone numbers or other personal identifiers.

## Support / Apoyo

☕ [Buy Me a Coffee](https://buymeacoffee.com/gokuen)

## Changelog

See / Ver: [BandLock changelog](CHANGELOG.md)

## Search terms

iOS jailbreak app · iOS 16 jailbreak · RootHide app · Dopamine tweak · LTE band lock · global LTE band selector · LTE bands by country · LTE FDD · LTE TDD · supplemental downlink · 4G band lock · 4G only · iPhone LTE bands · CoreTelephony · CommCenter · Field Test Mode · FTMInternal · arm64e · Sileo · Theos
