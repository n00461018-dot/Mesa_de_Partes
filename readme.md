# 🏛️ Mesa de Partes Digital – Municipalidad Distrital de San Juan de Lurigancho

> **Proyecto Final – CIIN1205P: Fundamentos de Programación**  
> **Título del Desafío:** *Del archivador al algoritmo, un prototipo para la mesa de partes digital*  
> **Institución:** Universidad Privada del Norte (UPN) – Facultad de Ingeniería  

---

## 📋 Descripción del Proyecto

Prototipo funcional de **Mesa de Partes Virtual** desarrollado en **Python** (aplicación de consola) con persistencia relacional en **MySQL**, diseñado para digitalizar la recepción, validación, derivación, seguimiento, atención y notificación de trámites documentarios de la **Municipalidad Distrital de San Juan de Lurigancho (SJL)**.

El sistema reemplaza el registro manual en archivadores físicos por un flujo algorítmico estructurado, alineado con la **Ley N.° 31170** (Ley de mesas de partes digitales y notificaciones electrónicas), el **Decreto Legislativo N.° 1412** (Ley de Gobierno Digital) y la **Ley N.° 29733** (Protección de Datos Personales).

---

## ✨ Funcionalidades Principales por Rol

El acceso se realiza con **DNI (8 dígitos) o correo electrónico** y contraseña oculta (`getpass`). Según el perfil, el sistema muestra un menú dinámico.

### 👤 Ciudadano (`id_rol = 3`)

| Opción | Descripción |
| :--- | :--- |
| Registrarse (pantalla de inicio) | Registro autónomo validado con RENIEC: dígito verificador del DNI (módulo 11), existencia en el padrón (`padron_reniec.txt`), fechas de emisión/caducidad y control de duplicados en la base de datos. |
| Registrar trámite | Selección entre 27 tipos de procedimientos municipales, código correlativo anual automático (`AAAA-00001`) y adjunto de 1 a 10 documentos. |
| Seguimiento de expediente | Estado actual e historial cronológico de movimientos y observaciones. |
| Mis trámites | Lista de todos sus expedientes. |
| Bandeja de correos | Lectura en consola de las respuestas formales emitidas por las áreas municipales. |

### 🧑‍💼 Trabajador Municipal (`id_rol = 2`)

| Opción | Descripción |
| :--- | :--- |
| Registrar trámite | Registro de expedientes en nombre de ciudadanos. |
| Bandeja de mi área | Expedientes asignados exclusivamente a su subgerencia (`id_area`). Permite **exportar la lista mostrada a CSV**. |
| Buscar trámites | Búsqueda filtrada por su área (código, asunto, DNI o correo del ciudadano). |
| Seguimiento de expediente | Consulta del historial del expediente. |
| Cambio de estado | Transiciones válidas `Derivado` → `En proceso` → `Observado` / `Atendido` / `Rechazado`, con validación de permisos por área. |
| Derivar trámites | Transferencia entre las 16 oficinas municipales. Un expediente `Atendido` o `Rechazado` ya no se puede derivar. |
| Registrar respuesta por correo | Comunicación oficial dirigida al correo del ciudadano dueño del expediente; solo para expedientes de su área. |
| Registrar incidencia | Anomalías operativas (`Documentación incompleta`, `Error de derivación`, `Error de datos`, `Problema técnico`, `Otro`) sobre expedientes en proceso. |

### 🛠️ Administrador (`id_rol = 1`)

| Opción | Descripción |
| :--- | :--- |
| Registrar trámite, Derivar trámites, Cambio de estado, Seguimiento, Registrar respuesta por correo | Mismas funciones que el trabajador, sin la restricción de área. |
| Registrar personal | Alta de trabajadores y administradores. |
| Gestionar ciudadanos | Consulta y administración de ciudadanos registrados. |
| Gestionar personal y áreas | Reasignación de áreas del personal. |
| Reportes (trámites por área y estado) | Reporte consolidado con filtros por área y estado, ordenamiento (algoritmo burbuja optimizado) y **exportación a CSV**. |
| Buscar trámites de todas las áreas | Búsqueda global de expedientes. |
| Desbloquear usuario | Lista las cuentas bloqueadas por intentos fallidos (de cualquier rol, excepto la propia) y permite reactivarlas. |

---

## 🔐 Bloqueo de cuenta por intentos fallidos

- Cada contraseña incorrecta suma 1 al campo `intentos_fallidos` del usuario y la pantalla muestra los intentos restantes.
- Al llegar a **3 intentos** la cuenta se marca como `bloqueado = 1` y el sistema regresa al menú principal **sin cerrarse**.
- El estado se guarda en MySQL, por lo que **el bloqueo se mantiene aunque se cierre y se vuelva a abrir el programa**.
- Una cuenta bloqueada no puede ingresar ni con la contraseña correcta; solo un administrador puede desbloquearla desde el menú.
- Un ingreso correcto reinicia el contador a 0.

---

## 📤 Exportación de trámites a CSV

- **Administrador:** desde *Reportes*, opción *Exportar reportes a csv*.
- **Trabajador:** desde *Bandeja de mi área*, opción de exportar. Solo exporta expedientes de su propia área.
- El archivo se guarda en `backend/app/documentos/` con el nombre `reporte_tramites_AAAAMMDD_HHMMSS.csv` o `bandeja_area_AAAAMMDD_HHMMSS.csv` (la fecha y hora evitan sobrescribir exportaciones anteriores).
- Incluye una fila de encabezados y una fila por trámite, separadas por `;` y codificadas en UTF-8 para que Excel reconozca tildes y `ñ`.
- Si la vista no tiene registros, el sistema informa **"No hay información para exportar."** y no genera archivo.
- Los CSV generados están excluidos del repositorio mediante `.gitignore`.

---

## 🏗️ Estructura del Repositorio

```text
Mesa_de_Partes/
├── backend/
│   └── app/
│       ├── main.py                      # Punto de entrada del sistema
│       ├── auth/
│       │   └── login.py                 # Validación de formato, getpass y bloqueo tras 3 intentos
│       ├── database/
│       │   ├── conexion_bd.py           # Conexión centralizada a MySQL
│       │   ├── consultas_bd.py          # Consultas SQL reutilizables
│       │   ├── reniec.py                # Validación de DNI y lectura del padrón (arreglos paralelos)
│       │   └── padron_reniec.txt        # Archivo plano con datos del padrón RENIEC
│       ├── solicitudes/
│       │   ├── menu.py                  # Menú dinámico de opciones por rol
│       │   ├── ciudadanos.py            # Registro y gestión de ciudadanos
│       │   ├── tramites.py              # Registro transaccional de expedientes y "Mis trámites"
│       │   ├── bandeja_area.py          # Bandeja del área del trabajador (con exportación)
│       │   ├── buscar_tramites.py       # Búsqueda multicriterio filtrada por área
│       │   ├── Expedientes_areas.py     # Búsqueda global de expedientes (Administrador)
│       │   ├── reportes.py              # Reportes consolidados, ordenamiento burbuja y exportación
│       │   ├── exportar_tramites.py     # Exportación común a CSV para administrador y trabajador
│       │   ├── registrar_personal.py    # Alta de usuarios internos
│       │   ├── gestionar_personal.py    # Reasignación de áreas del personal
│       │   ├── desbloquear_usuarios.py  # Desbloqueo de cuentas por el administrador
│       │   └── extra.py                 # Utilidades de consola, constantes de rol y validadores
│       ├── seguimiento/
│       │   ├── estados.py               # Máquina de estados y transacciones de actualización
│       │   ├── routes.py                # Menús de seguimiento y cambio de estado
│       │   ├── derivacion.py            # Transferencia de expedientes entre subgerencias
│       │   ├── incidencias.py           # Registro de incidencias en expedientes
│       │   └── service.py               # Servicios auxiliares de seguimiento
│       ├── notificaciones/
│       │   ├── notificacion.py          # Notificaciones automáticas de trazabilidad
│       │   └── notificador_correo.py    # Respuestas por correo y bandeja del ciudadano
│       └── documentos/                  # Carpeta de salida de los CSV exportados
├── database/
│   ├── mesa_de_partes.sql               # Script DDL: crea el esquema y las 12 tablas
│   ├── mesa_de_partes_datos.sql         # Datos de prueba (¡vacía las tablas antes de cargar!)
│   └── modelo_entidad_relacion.mwb      # Modelo ER para MySQL Workbench
├── docs/                                # Documentación del proyecto (ver sección Documentación)
└── readme.md
```

> Las carpetas `frontend/`, `backend/tests/`, `backend/migrations/` y otras con `.gitkeep` están reservadas para futuras ampliaciones.

---

## 🗄️ Modelo de Base de Datos (`mesa_de_partes`)

El esquema relacional está implementado en **MySQL (InnoDB, `utf8mb4`)**, normalizado hasta la Tercera Forma Normal (3FN), con **12 tablas interconectadas**:

| Tabla | Descripción |
| :--- | :--- |
| `rol` | Perfiles de acceso (`Administrador`, `Trabajador`, `Ciudadano`). |
| `area` | Catálogo de las 16 subgerencias y oficinas municipales. |
| `usuario` | Credenciales y datos base (`dni` y `correo` únicos), más `intentos_fallidos` y `bloqueado` para el control de acceso. |
| `ciudadano` | Datos complementarios de contacto (`telefono`, `direccion`). |
| `tipo_tramite` | Catálogo de 27 procedimientos administrativos municipales. |
| `expediente` | Registro principal del trámite (`numero_expediente`, `asunto`, `estado`). |
| `documento` | Archivos adjuntos asociados a cada expediente. |
| `seguimiento` | Bitácora cronológica de cambios de estado y observaciones. |
| `derivacion` | Historial de transferencias entre área origen y área destino. |
| `incidencia` | Observaciones operativas durante la atención del trámite. |
| `notificacion` | Alertas automáticas generadas ante movimientos del expediente. |
| `respuesta_correo` | Comunicaciones formales emitidas por las áreas hacia el ciudadano. |

---

## 🚀 Requisitos e Instalación

### 1. Prerrequisitos

* **Python 3.10** o superior.
* **MySQL Server 8.0** o superior (y MySQL Workbench, opcional).
* Conector oficial de MySQL para Python:

  ```bash
  pip install mysql-connector-python
  ```

### 2. Configuración de la Base de Datos

Con un usuario con permisos de administración (por ejemplo `root`), en MySQL Workbench o en el cliente de línea de comandos:

1. Ejecutar `database/mesa_de_partes.sql` para crear el esquema `mesa_de_partes` y sus 12 tablas.
2. Ejecutar `database/mesa_de_partes_datos.sql` para cargar los datos de prueba.

   > ⚠️ Este script ejecuta `TRUNCATE` sobre las tablas antes de insertar: **borra los datos existentes**. Úsalo solo para reiniciar la base.

3. Si tu base de datos **ya existía** antes del control de bloqueo y no tiene las columnas nuevas, agrégalas sin recrear nada:

   ```sql
   USE mesa_de_partes;

   ALTER TABLE usuario
     ADD COLUMN intentos_fallidos INT NOT NULL DEFAULT 0,
     ADD COLUMN bloqueado TINYINT(1) NOT NULL DEFAULT 0;
   ```

4. Revisar las credenciales de conexión (`host`, `port`, `user`, `password`, `database`) en `backend/app/database/conexion_bd.py` y ajustarlas a tu instalación local. **No subas tu contraseña real al repositorio.**

### 3. Ejecución del Sistema

Desde la carpeta `backend/app`:

```bash
cd backend/app
python main.py
```

---

## 🧪 Datos y Cuentas de Prueba

El script de datos carga: 3 roles, 16 áreas, 27 tipos de trámite, 45 usuarios (5 administradores, 10 trabajadores y 30 ciudadanos) y expedientes de ejemplo con su seguimiento, derivaciones, incidencias, notificaciones y respuestas por correo. Algunas cuentas vienen **bloqueadas** para probar el desbloqueo.

| Rol | DNI | Contraseña |
| :--- | :--- | :--- |
| Administrador | `10000001` | `1234` |
| Trabajador | `20000001` | `1234` |
| Ciudadano | `71714684` | `ciud123` |

### Escenarios de prueba sugeridos

1. **Bloqueo:** ingresar 3 veces una contraseña incorrecta; la cuenta se bloquea y el sistema vuelve al menú principal sin cerrarse.
2. **Cuenta bloqueada con contraseña correcta:** el acceso se niega e indica que la cuenta está bloqueada.
3. **Acierto antes del bloqueo:** fallar 2 veces y acertar a la tercera; ingresa y el contador vuelve a 0.
4. **DNI no registrado:** muestra credenciales incorrectas y no bloquea ninguna cuenta.
5. **Bloqueo persistente:** cerrar y volver a abrir el programa; la cuenta sigue bloqueada.
6. **Sin cuentas bloqueadas:** el administrador entra a *Desbloquear usuario* y ve "No hay usuarios bloqueados".
7. **Exportación vacía:** exportar una vista sin registros informa que no hay información y no genera archivo.

---

## 🛡️ Seguridad e Ingeniería Aplicada

* **Control de concurrencia (ACID):** uso de `start_transaction()`, bloqueo `SELECT ... FOR UPDATE`, `commit()` y `rollback()` para evitar duplicidad de códigos correlativos y mantener la consistencia entre tablas.
* **Prevención de inyección SQL:** todas las consultas usan parámetros (`%s`) y se valida el formato de los datos antes de consultar la base.
* **Control de acceso:** contraseña sin eco en pantalla (`getpass`) y bloqueo de cuenta tras 3 intentos fallidos, guardado en MySQL.
* **Validación de permisos por rol y área:** se verifica el rol y el área responsable (`id_area`) antes de cambiar estados, derivar, responder por correo o exportar.
* **Manejo de errores:** cada módulo captura los errores de MySQL, informa al usuario y cierra siempre cursor y conexión (`finally`).

### Alcance actual y mejoras futuras

* Las contraseñas se guardan en texto plano por tratarse de un prototipo académico; la mejora prevista es almacenar un *hash* (por ejemplo, `bcrypt`).
* La interfaz es de consola; las carpetas `frontend/` quedan reservadas para una futura interfaz gráfica o web.
* Pendiente incorporar pruebas automatizadas (`backend/tests/`).

---

## 📚 Documentación (`docs/`)

| Carpeta | Contenido |
| :--- | :--- |
| `levantamiento_requisitos/` | Bitácora de visita y levantamiento de requisitos en la Municipalidad de SJL. |
| `casos_de_uso/` | Casos de uso del sistema. |
| `diagramas/` y `bizagi/` | Diagrama de flujo del proceso y diagrama del login. |
| `pseudocodigo/` | Pseudocódigo de login, registro de trámite y búsqueda/ordenamiento. |
| `Informe avanzado/` | Informe del avance del proyecto. |
| `Actas de compromisos/` y `Bitácora de Visita/` | Actas y bitácora de las visitas. |
| `registro_correccion_commits.md` | Registro de correcciones de commits. |

---

## 👥 Equipo de Desarrollo – Grupo 06

* **Graciela Lizet Ruiz Ramos**
* **Aaron Keneth Gonzales Cortez**
* **Alejandro Miguel Huilcaya Dominguez**
* **Joan Narciso Villar**
* **Manuel Anthony Ruiz Perez**

**Docente:** Prof. Percy Angel Pardo Zapata  
**Curso:** Fundamentos de Programación (`CIIN1205P`) – Universidad Privada del Norte (2026)
