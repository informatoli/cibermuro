# Validación de CIBERMURO 0.1

## Estado de la entrega

Se comprueba la correspondencia estática entre formulario, componentes y eventos,
la presencia de unidades y el contenido del ZIP. No se dispone de Delphi ni Windows
en el entorno de generación: compilación y pruebas funcionales quedan pendientes.

## Pruebas en Windows 11

| Prueba | Resultado esperado | Estado |
|---|---|---|
| Build Win32 en Delphi 12.1 | Compilación sin errores | Pendiente |
| Inicio sin administrador | Formulario visible y sin solicitud de elevación | Pendiente |
| Análisis normal | Seis filas, resumen y detalles seleccionables | Pendiente |
| Firewall | Los tres perfiles coinciden con Seguridad de Windows / Get-NetFirewallProfile | Pendiente |
| Defender | Propiedades coinciden con Get-MpComputerStatus si la consulta está permitida | Pendiente |
| UAC | Se muestran los tres valores consultados; ninguna escritura | Pendiente |
| Proceso sin elevar | Correcto, sin afirmar que la cuenta es estándar | Pendiente |
| Proceso elevado | Conviene revisar | Pendiente |
| Defender con otro antivirus | Revisar o Desconocido; no afirma equipo desprotegido | Pendiente |
| Fallo de proveedor/acceso denegado | Desconocido y explicación del error | Pendiente |
| Dos análisis consecutivos | Se reemplazan resultados, no se duplican | Pendiente |
| Doble clic en analizar | Solo existe un hilo activo | Pendiente |
| Cierre durante análisis | Mensaje de espera; no se destruye el formulario | Pendiente |
| Exportar/cancelar/sobrescribir | TXT UTF-8 correcto; cancelación sin escritura; confirmación de sobrescritura | Pendiente |
| Ruta de guardado sin permisos | Error visible, interfaz utilizable | Pendiente |
| Botones de Windows y web | Apertura solo tras clic del usuario | Pendiente |
| Escalado 100 %, 125 %, 150 % | Controles legibles y utilizables | Pendiente |

Se utiliza una VM desechable si se necesitan estados alternativos de protección.
No es necesario desactivar protecciones del equipo habitual para probar la interfaz.
Las pruebas pendientes no se presentan como superadas.
