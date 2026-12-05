# CIBERMURO 0.1.0

**Seguridad digital práctica · Comprueba · Entiende · Protege**

Primera implementación de código fuente para Windows 11 y Delphi 12.1 VCL.
No deriva de los ZIP históricos: se crea de nuevo a partir del inventario funcional.

## Funciones implementadas

- Consulta de Firewall de Windows por perfil: dominio, privado y público.
- Consulta de Defender mediante WMI: antivirus y protección en tiempo real.
- Consulta de UAC: EnableLUA, aviso para administradores y escritorio seguro.
- Consulta de elevación del proceso actual (no del tipo de cuenta).
- Resultados con cuatro estados y evidencias, análisis en un hilo secundario.
- Exportación voluntaria a TXT UTF-8 y accesos a Seguridad de Windows,
  Windows Update y cibermuro.es.

No se modifica la configuración, no se ejecuta PowerShell y no se eleva el proceso.
No se envían resultados. El botón de guías abre el navegador y requiere Internet.
El sistema o los proveedores consultados pueden generar su propia actividad.

## Abrir y compilar, paso a paso

1. Se descomprime el ZIP en una carpeta de Windows, por ejemplo `C:\Proyectos\Cibermuro`.
2. En Delphi 12.1 se selecciona **File > Open** y se abre `Cibermuro.dpr`.
3. Se permite que Delphi genere su archivo `.dproj` al guardar el proyecto.
4. Se selecciona el destino **Windows 32-bit** para la primera compilación.
5. Se comprueba que el manifiesto del proyecto utiliza **asInvoker** y no solicita administrador.
6. Se selecciona **Project > Build Cibermuro** y después **Run > Run** (F9).
7. Se pulsa **ANALIZAR MI PC**. Se selecciona cada fila para ver su explicación.

No se requieren componentes externos, base de datos, claves API ni paquetes adicionales.
Los controles se definen en `src/Main.dfm`: se editan con el diseñador y el Inspector de objetos.
Si Delphi pregunta por cambios de dimensiones de fuente, se conserva el formulario y se guarda.
No se incluye `.res`: el DPR solo carga el recurso del formulario mediante su unidad.

## Publicar en GitHub sin terminal

1. Se crea un repositorio vacío llamado `cibermuro` en GitHub.
2. Se elige **uploading an existing file** o **Add file > Upload files**.
3. Se arrastra el contenido de la carpeta descomprimida, manteniendo `src` y `docs`.
   Se incluye también `.gitignore`; no se sube únicamente el ZIP.
4. Se confirma con el mensaje `Versión inicial CIBERMURO 0.1.0`.
5. Después de compilar localmente se puede añadir el `.dproj` generado por Delphi.
   Los ejecutables, DCU, informes y archivos `.local` no forman parte del código fuente.

Alternativa desde Git, situado dentro de la carpeta del proyecto:

```bash
git init
git add .
git commit -m "Versión inicial CIBERMURO 0.1.0"
git branch -M main
git remote add origin https://github.com/TU_USUARIO/cibermuro.git
git push -u origin main
```

Se sustituye `TU_USUARIO` por la cuenta propia. Estas instrucciones se aplican a un repositorio vacío.
La autenticación se realiza mediante el gestor de credenciales o SSH, sin guardar tokens en archivos.

## Alcance y límites

Esta entrega contiene código fuente; no contiene un EXE compilado ni firmado.
La compilación y ejecución en Delphi/Windows no se verifican en el entorno de generación (Linux).
Las verificaciones efectuadas son estructurales, no sustituyen una compilación real.
Se utiliza `docs/PRUEBAS.md` para la validación local antes de distribuir ejecutables.

La v0.1 no incluye análisis de correos, casos interactivos, ladrillos gráficos, BitLocker,
SmartScreen, TPM, Secure Boot, inventario de antivirus ni detección de actualizaciones pendientes.
Windows Update es un acceso de revisión manual. Estos elementos no se simulan.

Un firewall activado no equivale a una política efectiva revisada. Defender inactivo
no implica ausencia de protección: puede coexistir otro producto o un modo pasivo.
UAC refleja configuración del registro y puede requerir reinicio para aplicar cambios.
Los errores de permisos o proveedores se muestran como **Desconocido**, nunca como éxito.

Las llamadas COM/WMI dependen de Windows y no tienen un tiempo máximo en esta versión.
La interfaz sigue respondiendo, pero el cierre se bloquea durante el análisis para proteger
la vida del hilo. Si un proveedor queda bloqueado indefinidamente, se puede finalizar
CIBERMURO desde el Administrador de tareas. El aislamiento de proveedores en procesos con
límite de tiempo constituye una mejora pendiente antes de distribuir ampliamente la app.

El informe no recopila deliberadamente usuario, hostname o rutas personales, pero los mensajes
de error del sistema pueden incluir datos locales. Se revisa el TXT antes de compartirlo.

## Estructura

- `Cibermuro.dpr`: entrada del programa.
- `src/Main.pas` y `Main.dfm`: interfaz y eventos.
- `src/SecurityChecks.pas`: consultas y clasificación.
- `docs/PRUEBAS.md`: pruebas manuales y estado de validación.
- `docs/REFERENCIAS.md`: documentación técnica en formato APA 7.

## Evolución propuesta

1. Compilación y validación real en Windows 11 / Delphi 12.1.
2. Ladrillos visuales accesibles y adaptación a escalado de pantalla.
3. Proveedores aislados con timeout; consulta del antivirus activo.
4. Comprobaciones adicionales con evidencias y estados desconocidos explícitos.
5. Asistente de correo y casos reales, sin prometer detección infalible.

## Licencia

El código se distribuye bajo la licencia MIT. Véase [LICENSE](LICENSE).
Copyright (c) 2026 informatoli.
