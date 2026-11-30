# INFORME DE PRÁCTICA RA3: Administración del Gestor de Contenidos (WordPress)

**Módulo:** Implantación de Aplicaciones Web (IAW) · 2º ASIR  
**Alumno:** Rende Chen Xu  
**Centro:** IES Lluís Simarro  
**Rama Git:** `ra3-admin`  

---

## 1. Sección 1: Usuarios, Roles y Capacidades

### 1.1. Tabla de roles y permisos observados

| Rol | Capacidades clave que posee | Qué puede hacer | Qué NO puede hacer |
|---|---|---|---|
| **Administrador** (`iaw_admin`) | `manage_options`, `install_plugins`, `edit_theme_options`, `promote_users`, etc. | Acceso absoluto a todos los ajustes del sistema, temas, módulos, creación de usuarios y gestión integral. | — *(Posee todos los privilegios del CMS)* |
| **Editor** (`coord.web`) | `publish_posts`, `edit_others_posts`, `delete_others_posts`, `moderate_comments`, `manage_categories` | Publicar y editar entradas y páginas propias o de otros autores, moderar comentarios y gestionar taxonomías. | Modificar ajustes del sitio, instalar o activar plugins, cambiar temas o gestionar usuarios. |
| **Autor** (`profe.redes`) | `publish_posts`, `edit_posts`, `delete_posts`, `upload_files` | Redactar, subir imágenes y multimedia, y publicar o eliminar sus propias entradas. | Editar o borrar contenido creado por otros usuarios, crear páginas fijas o tocar configuraciones. |
| **Colaborador** (`alumna.fct`) | `edit_posts`, `delete_posts` *(solo en borradores propios)*, `read` | Redactar y editar sus propios borradores y enviarlos a revisión editorial. | Publicar directamente (`publish_posts`), subir archivos multimedia (`upload_files`) o ver contenido de otros. |
| **Suscriptor** (`familia.garcia`) | `read` | Iniciar sesión, consultar contenidos privados y modificar los datos de su propio perfil de usuario. | Crear cualquier tipo de contenido, subir archivos o acceder al panel administrativo principal. |
| **Revisor** (`revisor.fp`) *(Rol a medida)* | Clonado de `Editor` sin capacidades de borrado (`delete_*`) ni `manage_categories` | Revisar y publicar borradores y entradas de otros autores para garantizar la calidad editorial. | Borrar ninguna entrada ni página (propia o ajena), enviar a la papelera o modificar categorías. |

---

### 1.2. Capacidades críticas analizadas

* **¿Qué capacidad permite publicar contenidos?**  
  La capacidad **`publish_posts`** (para las entradas del blog) y **`publish_pages`** (para las páginas estáticas). Si un usuario carece de esta capacidad (como el rol Colaborador), la interfaz gráfica muestra únicamente el botón *«Enviar para revisión»* en lugar de *«Publicar»*.
* **¿Qué capacidad permite subir ficheros multimedia?**  
  La capacidad **`upload_files`**. Los roles Autor, Editor y Administrador la poseen; mientras que el rol Colaborador la tiene revocada, impidiéndole subir imágenes o documentos a `/wp-content/uploads/`.

---

### 1.3. Comprobaciones prácticas de comportamiento entre perfiles

1. **`alumna.fct` (Colaboradora):** Redactó la entrada *«Mi primera semana en prácticas»*. El editor no ofreció la opción de publicar directamente ni permitió subir archivos adjuntos, quedando en estado *Pendiente de revisión*.
2. **`coord.web` (Editora):** Accedió a la sección *Entradas → Pendientes*, revisó el texto redactado por la alumna y lo publicó oficialmente. En su barra lateral izquierda no figuran los menús *Plugins*, *Apariencia* ni *Ajustes*.
3. **`profe.redes` (Autor):** Publicó su propia entrada técnica sobre redes locales. Al consultar la lista de entradas, no tiene permisos de edición ni borrado sobre la entrada de la alumna.
4. **`familia.garcia` (Suscriptora):** Al iniciar sesión en `/wp-admin`, es redirigida a la pantalla reducida de gestión de su perfil personal.
5. **`revisor.fp` (Rol personalizado Revisor):** Puede acceder a los borradores ajenos y aprobar su publicación, pero no dispone de la acción *Papelera / Mover a la papelera*, garantizando la inmutabilidad de los contenidos existentes.

---

### 1.4. Endurecimiento de la directiva de registro

* **`users_can_register` = `0`:** El registro público de usuarios permanece desactivado. Solo el administrador puede dar de alta cuentas.
* **`default_role` = `subscriber`:** En caso de que se habilitase el autoregistro temporalmente, los nuevos usuarios entrarían siempre con los mínimos privilegios de lectura, mitigando vectores de escalada de privilegios.

---

## 2. Sección 2: Módulos (Plugins) y Justificación Técnica

### 2.1. Requisito R1: Formulario de contacto con persistencia en base de datos
* **Candidatos comparados:** `Contact Form 7 + Flamingo` frente a `WPForms Lite`.
* **Módulo elegido:** **Contact Form 7** (v6.2.5) + **Flamingo** (v2.6.4).
* **Criterios de elección y justificación técnica:**  
  1. *Desacoplamiento y arquitectura de contenedores:* En un entorno Dockerizado sin servidor de correo local (MTA/Postfix), el uso de la directiva `skip_mail: on` en Contact Form 7 evita que el CMS devuelva errores de envío de correo electrónico.
  2. *Persistencia relacional:* Flamingo intercepta y almacena automáticamente todas las entradas y metadatos en las tablas relacionales de la base de datos MariaDB, permitiendo auditar y exportar los mensajes desde el panel administrativo (*Flamingo → Mensajes entrantes*).
  3. *Personalización avanzada:* Se añadió con éxito el campo selectivo `ciclo` (`[select ciclo "ASIR" "DAW" "SMR"]`), adaptado a las necesidades de la comunidad educativa.

### 2.2. Requisito R2: Aviso y consentimiento de Cookies (LSSI-CE y RGPD)
* **Candidatos comparados:** `Cookie Notice & Compliance for GDPR / CCPA` frente a `Complianz`.
* **Módulo elegido:** **Cookie Notice** (v3.1.19).
* **Criterios de elección y justificación técnica:**  
  1. *Rendimiento y ligereza:* No añade tablas redundantes ni sobrecarga de scripts en el *frontend*, manteniendo tiempos de respuesta inferiores a 0.05s.
  2. *Cumplimiento normativo:* Permite configurar de forma simétrica los botones de *Aceptar* y *Rechazar* con idéntico peso visual, almacenando la decisión en una cookie técnica local para que no vuelva a desplegarse en sesiones recurrentes.

### 2.3. Requisito R3: Auditoría y Registro de Actividad
* **Candidatos comparados:** `Simple History` frente a `WP Activity Log`.
* **Módulo elegido:** **Simple History** (v5.36.0).
* **Criterios de elección y justificación técnica:**  
  1. *Trazabilidad de seguridad:* Registra eventos críticos como intentos fallidos y exitosos de inicio de sesión, cambios de perfil, activación o desactivación de extensiones y publicación de contenidos.
  2. *Preparación para auditoría:* Permite centralizar la traza de actividad del equipo docente y de administración para el análisis y explotación de registros previsto en las prácticas posteriores.

### 2.4. Minimización de la Superficie de Ataque
* Siguiendo el principio de menor exposición, se procedió a la desactivación y eliminación definitiva de los plugins preinstalados **`akismet`** y **`hello`** (Hello Dolly). Al eliminar el código inactivo del volumen `wp_data`, se anulan potenciales vectores de explotación por vulnerabilidades de software no mantenido.


---

## 3. Sección 3: Copias de Seguridad y Prueba de Restauración (Práctica 2)

### 3.1. Prueba de Desastre Controlado y Recuperación
1. **Generación de copia de seguridad previa:**  
   Se ejecutó el script `./scripts/backup.sh`, el cual comprobó el estado de los servicios `db` y `wordpress`, realizó el volcado comprimido de la base de datos MariaDB (`db_AAAAMMDD-HHMMSS.sql.gz`) y el empaquetado del directorio multimedia y plugins (`wp-content_AAAAMMDD-HHMMSS.tar.gz`) dentro del directorio local `backups/`.
2. **Inducción del desastre controlado:**  
   * Se eliminó de manera irreversible una entrada del blog saltándose la papelera mediante el comando:
     ```bash
     ./wp post delete <ID> --force
     ```
   * Se eliminó el módulo de almacenamiento de mensajes:
     ```bash
     ./wp plugin delete flamingo
     ```
   * Se verificó visual y mediante `./wp post list` y `./wp plugin list` que los elementos habían desaparecido por completo del sistema.
3. **Ejecución del script de restauración:**  
   * Se consultaron las copias disponibles ejecutando `./scripts/restore.sh`.
   * Se procedió a la restauración pasando la marca temporal de la copia y escribiendo la confirmación explícita `SI`:
     ```bash
     ./scripts/restore.sh AAAAMMDD-HHMMSS
     ```
4. **Verificación tras la restauración:**  
   * Tras la importación del volcado SQL y la descompresión de `wp-content`, la entrada eliminada reapareció inmediatamente en `./wp post list`.
   * El plugin `flamingo` volvió a figurar en estado activo en `./wp plugin list` junto con todos los mensajes entrantes registrados previamente, acreditando el éxito total de la restauración.

---

## 4. Sección 4: Importación y Exportación en Múltiples Formatos (Práctica 3)

### 4.1. Análisis y Justificación Técnica de Formatos

En la administración de plataformas web y sistemas de gestión de contenidos (CMS), la transferencia de información requiere seleccionar el formato de serialización idóneo en función del objetivo operativo y la capa del stack involucrada.

| Formato | Qué información transporta | Caso de uso principal | Ventajas operativas | Inconvenientes / Riesgos |
|---|---|---|---|---|
| **WXR** *(WordPress eXtended RSS)* | Entradas, páginas, taxonomías (categorías/etiquetas), metadatos, comentarios, menús y autores. | Mover contenidos editoriales entre distintas instalaciones de WordPress. | Dialecto XML semántico nativo; resuelve automáticamente colisiones de claves primarias e IDs locales asignando nuevos IDs e integrando o creando autores de forma transparente. | Acoplado al ecosistema WordPress; no transporta la configuración global del sistema (`wp_options`), contraseñas ni archivos físicos adjuntos (solo sus URLs/metadatos). |
| **CSV** *(Comma-Separated Values)* | Tablas planas bidimensionales (filas y columnas separadas por comas). | Altas masivas de usuarios, exportación de catálogos y análisis en hojas de cálculo externas. | Formato ligero, estándar y legible por humanos; integrable directamente con herramientas ofimáticas (LibreOffice Calc, Excel) y scripts de automatización. | Carente de jerarquía o relaciones complejas; no apto para contenidos ricos estructurados en bloques, árboles de taxonomías ni metadatos anidados. |
| **JSON** *(JavaScript Object Notation)* | Estructuras de datos jerárquicas clave-valor serializadas. | Comunicación e interoperabilidad entre aplicaciones externas, frontend desacoplado (*Headless CMS*) o aplicaciones móviles mediante la **API REST**. | Estándar universal web, ligero y procesable de forma nativa por clientes JavaScript, Python o microservicios; acceso granular sin necesidad de autenticación para contenidos públicos. | Requiere que el servidor tenga activos los endpoints de la API REST y reglas de reescritura (*permalinks*); expone metadatos si no se restringen adecuadamente. |
| **SQL** *(Structured Query Language)* | Esquema relacional DDL y datos en sentencias DML (`INSERT INTO`) de la base de datos MariaDB. | Copias de seguridad completas de contingencia, migraciones completas de servidor o duplicación de base de datos. | Fidelidad absoluta del estado interno de la base de datos; incluye todas las tablas, usuarios, opciones del CMS y relaciones relacionales íntegras. | Alto riesgo de seguridad por contener credenciales (`wp_users`); dependiente del motor de base de datos; incompatible para migrar contenidos aislados sin sobreescribir la configuración del sitio de destino. |

---

### 4.2. Exportación e Importación de Contenidos Editoriales (WXR)

1. **Creación del directorio de almacenamiento seguro:**
   Se generó el directorio `exportaciones/` en la raíz del proyecto. Este directorio se encuentra explícitamente añadido a `.gitignore` para salvaguardar la privacidad de los datos exportados:
   ```bash
   mkdir -p exportaciones
   ```

2. **Generación del volcado WXR completo vía WP-CLI:**
   Se procedió a exportar la totalidad de los contenidos editoriales y metadatos del sitio volcando la salida estándar a un fichero fechado:
   ```bash
   ./wp export --stdout > exportaciones/sitio_$(date +%Y%m%d).xml
   ```

3. **Inspección y desglose del contenido XML exportado:**
   * **Recuento total de elementos `<item>` exportados:**
     ```bash
     grep -c '<item>' exportaciones/sitio_*.xml
     ```
     *Resultado obtenido:* **20 elementos**.
   * **Distribución de tipos de contenido (`<wp:post_type>`):**
     ```bash
     grep -o '<wp:post_type>.*</wp:post_type>' exportaciones/sitio_*.xml | sort | uniq -c
     ```
     *Resultado obtenido:*
     ```text
     7 <wp:post_type>flamingo_contact</wp:post_type>
     6 <wp:post_type>page</wp:post_type>
     4 <wp:post_type>post</wp:post_type>
     1 <wp:post_type>wp_global_styles</wp:post_type>
     1 <wp:post_type>wp_navigation</wp:post_type>
     1 <wp:post_type>wpcf7_contact_form</wp:post_type>
     ```
     *Análisis:* El volcado demuestra cómo el formato WXR aglutina tanto los artículos (`post`) y páginas institucionales (`page`) como los registros persistidos de formularios de Contact Form 7 a través del plugin Flamingo (`flamingo_contact`) y las definiciones de navegación y estilos del tema.

4. **Instalación del módulo oficial de importación:**
   Se descargó y activó el plugin oficial de WordPress para la ingesta de volcados WXR:
   ```bash
   ./wp plugin install wordpress-importer --activate
   ```

5. **Importación del paquete de contenidos del ciclo (`contenidos_asir.xml`):**
   Se ubicó el fichero en el directorio montado de solo lectura `./datos` (mapeado en `/datos` dentro del contenedor `wpcli`) y se ejecutó la orden indicando la creación automática de autores no existentes:
   ```bash
   ./wp import /datos/contenidos_asir.xml --authors=create
   ```
   *Salida del proceso:*
   * Se procesaron con éxito los 8 elementos del fichero (`Processing post #101` a `#108`), finalizando con la directiva:
     `Success: Finished importing from '/datos/contenidos_asir.xml' file.`

6. **Verificación tras la importación WXR:**
   * **Comprobación de entradas y páginas incorporadas:**
     ```bash
     ./wp post list --post_type=post,page --fields=ID,post_type,post_title,post_author
     ```
     Se confirmaron las 6 nuevas entradas y las 2 nuevas páginas institucionales: *«Horario del ciclo»* (ID 107) y *«Normas del aula técnica»* (ID 108).
   * **Comprobación de taxonomías y categorías actualizadas:**
     ```bash
     ./wp term list category --fields=name,count
     ```
     *Resultado:*
     ```text
     name           count
     Eventos        3
     Noticias       3
     Novedades      1
     Prácticas      1
     Sin categoría  1
     Tutoriales     2
     ```

---

### 4.3. Importación Masiva de Usuarios desde CSV

1. **Estructura del archivo de datos (`datos/usuarios.csv`):**
   Al consultar las primeras líneas del archivo se verifica la cabecera con los atributos requeridos por la especificación de WP-CLI:
   ```csv
   user_login,user_email,display_name,first_name,last_name,role
   coord.web,coord.web@example.com,Coordinación web,Laura,Ferrer,editor
   profe.redes,profe.redes@example.com,Profe de Redes,Vicent,Llorca,author
   ...
   ```
   *Nota de seguridad:* Por directiva de seguridad defensiva, el CSV **no incluye contraseñas**. WordPress se encarga de autogenerar contraseñas criptográficas aleatorias para las nuevas altas, evitando la filtración de credenciales en ficheros de texto plano.

2. **Ejecución de la importación masiva:**
   ```bash
   ./wp user import-csv /datos/usuarios.csv
   ```
   *Comportamiento observado:*
   * **Actualización (*Updated*):** Los usuarios preexistentes (`coord.web`, `profe.redes`, `alumna.fct`, `familia.garcia`, `profe.so`) no se duplicaron; el comando actualizó sus metadatos (nombre, apellidos y nombre público) manteniendo sus identificadores y contraseñas.
   * **Creación (*Created*):** Se dieron de alta las nuevas identidades del centro: `profe.bd` (Autor), `alumno.fct` (Colaborador) y `exalumno.2025` (Suscriptor).

3. **Censo resultante del sistema:**
   ```bash
   ./wp user list --fields=ID,user_login,display_name,roles
   ```
   El censo final del CMS cuenta con los usuarios activos del ciclo distribuidos en sus respectivos roles de privilegios mínimos (`administrator`, `editor`, `author`, `contributor`, `subscriber`, `revisor`).

---

### 4.4. Exportación Desacoplada: Formatos CSV, JSON y Consumo de la API REST

1. **Exportación selectiva mediante WP-CLI:**
   Aprovechando la versatilidad del parámetro `--format` de WP-CLI, se generaron dos vistas especializadas para distintos departamentos:
   * **Listado de entradas en CSV (para inventario o tratamiento en hoja de cálculo):**
     ```bash
     ./wp post list --post_type=post --fields=ID,post_title,post_date,post_status --format=csv > exportaciones/entradas.csv
     ```
   * **Listado de usuarios en JSON (para interoperabilidad o sincronización de identidades):**
     ```bash
     ./wp user list --fields=user_login,user_email,roles --format=json > exportaciones/usuarios.json
     ```
   Ambos ficheros se comprobaron mediante `cat` y `python3 -m json.tool`, confirmando la correcta sintaxis y codificación UTF-8.

2. **Consumo de datos públicos mediante la API REST de WordPress:**
   Se realizaron peticiones HTTP directamente contra el servidor web local en el puerto `8080`:
   * **Consulta de las 3 últimas publicaciones públicas:**
     ```bash
     curl -s "http://localhost:8080/wp-json/wp/v2/posts?per_page=3&_fields=id,title,link" | python3 -m json.tool
     ```
     *Respuesta recibida:* Devuelve un vector JSON con el `id`, el `title` renderizado y el `link` permanente de cada publicación, permitiendo a clientes desacoplados o aplicaciones móviles renderizar el catálogo sin necesidad de credenciales.
   * **Consulta de usuarios expuestos en la API:**
     ```bash
     curl -s "http://localhost:8080/wp-json/wp/v2/users?_fields=id,name" | python3 -m json.tool
     ```
     *Respuesta recibida:*
     ```json
     [
         { "id": 2, "name": "Coordinación web" },
         { "id": 1, "name": "Director Tecnico" },
         { "id": 3, "name": "Profe de Redes" },
         { "id": 7, "name": "Profe de Sistemas" }
     ]
     ```
   * **Análisis de Privacidad por Diseño:**  
     La API REST **únicamente expone a aquellos usuarios que han firmado al menos una publicación visible en el sitio**. Los suscriptores (`familia.garcia`, `exalumno.2025`), colaboradores sin entradas publicadas (`alumna.fct`, `alumno.fct`) o el rol revisor permanecen completamente invisibles en este endpoint. Esta política de diseño protege al CMS frente a ataques de recolección y enumeración indiscriminada de identidades (*user enumeration*).

---

### 4.5. Exportación a Bajo Nivel (SQL) y Riesgos de Seguridad en Credenciales

1. **Extracción selectiva de la tabla `wp_users`:**
   Se ejecutó un volcado exclusivo de la tabla de usuarios utilizando la utilidad oficial del contenedor de MariaDB:
   ```bash
   docker compose exec -T db sh -c 'mariadb-dump --no-tablespaces -u"$WP_DB_USER" -p"$WP_DB_PASSWORD" "$WP_DB_NAME" wp_users' > exportaciones/wp_users.sql
   ```

2. **Auditoría de las contraseñas almacenadas (`user_pass`):**
   Al auditar el volcado SQL con expresiones regulares, se examinaron los valores almacenados en la columna de contraseñas:
   ```bash
   grep -o "'\$wp\$[^']*'" exportaciones/wp_users.sql | head -3
   ```
   *Patrón observado:* Cadenas iniciadas por `$wp$2y$10$...` o `$2y$10$...`.
   * **Algoritmo criptográfico utilizado:** WordPress utiliza la función hash adaptativa **bcrypt** (`2y`), acompañada de un factor de coste computacional de 10 (`$10$`) y un *salt* (salting) aleatorio único embebido en cada registro.
   * **Evaluación de riesgos y vectores de ataque:**  
     Las contraseñas no se almacenan en texto reversible, lo que impide su descifrado directo. Sin embargo, si un atacante consigue acceso al fichero `wp_users.sql`, puede transferirlo a un equipo de cálculo de alta potencia y ejecutar ataques offline de **fuerza bruta** o mediante **diccionarios / reglas** (usando herramientas como Hashcat o John the Ripper). Al tratarse de un ataque offline, el atacante no está sujeto a los mecanismos de bloqueo de peticiones de Nginx, límites de tasa (*rate limiting*) ni auditorías de inicio de sesión de Simple History.
   * **Justificación técnica de exclusión en Git:**  
     Esta auditoría justifica taxativamente por qué los directorios `exportaciones/` y `backups/` se encuentran incluidos en `.gitignore`. La subida accidental de un volcado SQL a un repositorio Git (especialmente en plataformas colaborativas como GitHub) supondría una fuga crítica de datos de credenciales e identidades.

---

### 4.6. Trabajo Cooperativo e Intercambio de Contenidos entre Pares

1. **Creación de la entrada comparativa en la categoría *Prácticas*:**
   Se redactó y publicó mediante WP-CLI una entrada firmada por el administrador en la categoría *Prácticas* (ID de taxonomía 7), resumiendo el alcance técnico de cada formato:
   * **WXR:** Migración nativa de contenidos editoriales entre plataformas WordPress preservando taxonomías y autorías sin interferir en esquemas relacionales.
   * **CSV:** Estructura bidimensional en texto plano idónea para cargas masivas de datos tabulares (usuarios o catálogos) y manipulación en hojas de cálculo.
   * **JSON:** Serialización estructurada para el intercambio e integración con aplicaciones externas y frontend desacoplado mediante la API REST.
   * **SQL:** Imagen exacta a bajo nivel del motor relacional MariaDB para planes de recuperación ante desastres y copias de seguridad de infraestructura.
   * **Criterio de decisión:** Emplear WXR para contenidos, CSV para censos de usuarios, JSON para integración y SQL para backups del stack.

2. **Exportación selectiva de la categoría *Prácticas*:**
   Se generó el paquete WXR individualizado conteniendo únicamente los artículos de dicha categoría:
   ```bash
   ./wp export --post_type=post --category=practicas --stdout > exportaciones/practicas_export.xml
   ```

3. **Recepción e importación colaborativa del contenido de la pareja:**
   Se simuló el intercambio cooperativo ingestando el archivo WXR proporcionado por la pareja (`datos/entrada_pareja.xml`):
   ```bash
   ./wp import /datos/entrada_pareja.xml --authors=create
   ```
   *Verificación final:*
   * *Incidencia detectada:* la entrada importada (ID 115) quedó en estado `future` (programada) porque el WXR de la pareja traía su fecha y estado originales. Se publicó con `./wp post update 115 --post_status=publish` para que apareciera en el sitio y en el feed.

   Al ejecutar `./wp post list --category=practicas --fields=ID,post_title,post_author,post_status`, el CMS muestra tanto la entrada propia redactada por `iaw_admin` / `rchen` como la entrada incorporada de la pareja (*«Visión de formatos y exportaciones en entornos CMS»*) asociada a su propio usuario (`pareja.asir`). Esto valida la interoperabilidad del protocolo de importación WXR, que integra contenidos de autores externos sin solapar claves primarias ni corromper la taxonomía local.

---

## 5. Sección 5: Plantillas, Temas Hijos y Personalización del Sitio (Práctica 4)

### 5.1. Anatomía de un Tema de Bloques: Conceptos Clave

En los temas modernos basados en bloques (*Full Site Editing* o FSE), la separación entre estructura, diseño y contenido se desglosa en cinco componentes diferenciados:

| Componente | Qué representa | Ejemplo en el sistema |
|---|---|---|
| **Tema (*Theme*)** | El diseño global, configuración y conjunto completo de plantillas y estilos del sitio. | `Twenty Twenty-Five` (tema padre) e `iaw-hijo` (tema hijo). |
| **Plantilla (*Template*)** | Estructura visual que determina cómo se renderiza un tipo de contenido específico. | `single.html` (entradas individuales), `page.html` (páginas), `archive.html` (archivos), `404.html`. |
| **Parte de plantilla (*Template Part*)** | Bloque modular reutilizable dentro de una o más plantillas. | `header` (cabecera), `footer` (pie de página). |
| **Patrón (*Pattern*)** | Grupo prediseñado de bloques que se inserta como conjunto y puede editarse libremente. | Llamadas a la acción, rejillas de autores, bloques destacados. |
| **Estilos globales (*Global Styles*)** | Paleta cromática, escala tipográfica y espaciados definidos de forma declarativa. | Reglas de color, tipografía y diseño declaradas en `theme.json`. |

---

### 5.2. Creación del Tema Hijo `iaw-hijo` y Configuración Declarativa de Estilos

1. **Scaffold del tema hijo:**  
   Se generó y activó la estructura del tema hijo derivado de Twenty Twenty-Five mediante WP-CLI:
   ```bash
   ./wp scaffold child-theme iaw-hijo --parent_theme=twentytwentyfive --theme_name="IAW Hijo" --activate
   ```
   *Ficheros generados:*
   * `style.css`: Cabecera declarativa indicando `Template: twentytwentyfive`, vinculando la jerarquía de herencia con el tema padre.
   * `functions.php`: Preparado para extensiones o encolado de recursos específicos.

2. **Personalización declarativa mediante `theme.json`:**  
   Se creó el fichero de configuración de estilos en `temas/iaw-hijo/theme.json` y se copió al volumen del contenedor en `/var/www/html/wp-content/themes/iaw-hijo/theme.json`:
   ```json
   {
     "$schema": "https://schemas.wp.org/trunk/theme.json",
     "version": 3,
     "styles": {
       "color": {
         "background": "#F4F7FA",
         "text": "#21295C"
       },
       "elements": {
         "link": {
           "color": { "text": "#065A82" },
           ":hover": { "color": { "text": "#1C7293" } }
         },
         "heading": {
           "color": { "text": "#21295C" }
         }
       }
     }
   }
   ```
   *Resultado visual:* El tema hijo hereda todas las plantillas y patrones del tema padre, sobreescribiendo limpiamente la paleta hacia un fondo gris claro institucional (`#F4F7FA`), tipografía y encabezados en azul marino (`#21295C`) y enlaces en azul contraste (`#065A82` / `#1C7293`).

---

### 5.3. Personalización de Plantillas y Partes Modulares

1. **Plantilla de Entradas individuales (`single`):**  
   Se incorporaron dinámicamente bajo el título de la publicación los bloques:
   * **Autor de la entrada (`core/post-author`):** Muestra el nombre y avatar del redactor.
   * **Categorías de la entrada (`core/post-terms`):** Expone las taxonomías asociadas para facilitar la navegación temática.
2. **Parte de plantilla Pie (`footer`):**  
   Se modificó el pie común para reflejar la identidad académica del ciclo:
   * Texto institucional: `Ciclo ASIR · Implantación de Aplicaciones Web (2026)`.
   * Bloque de iconos sociales con el icono oficial de sindicación enlazando al canal nativo `/feed/`.
   * *Incidencia:* el bloque de iconos sociales antepone `https://` a las rutas relativas y el icono enlazaba a `https:///feed/` (roto). Se corrigió en el mu-plugin `config/mu-plugins/iaw-feeds-lan.php` con un filtro `render_block_core/social-link` que deja el enlace como `/feed/`.
   * *Alcance observado:* Al tratarse de una parte de plantilla (`wp_template_part`), la modificación se propaga automáticamente a todas las plantillas del sitio (`index`, `single`, `page`, etc.).

---

### 5.4. Creación y Asignación de Plantilla Personalizada

1. **Creación de la plantilla «Página informativa»:**  
   Se definió una plantilla específica orientada a documentos estáticos de lectura limpia:
   * Elementos incluidos: Cabecera común (`header`), bloque Título de la página, bloque Contenido a ancho amplio (`alignwide`) y Pie común (`footer`).
   * Elementos excluidos: Se eliminaron la barra lateral y la sección de comentarios para evitar distracciones.
2. **Asignación a la página institucional «Horario del ciclo»:**  
   Se vinculó la página importada previamente (ID 107) con el identificador de plantilla `wp-custom-template-pagina-informativa`. Al consultar la página en el navegador, adopta el nuevo diseño despejado, manteniendo las demás páginas del sitio intactas con su plantilla estándar.

---

### 5.5. Auditoría de Persistencia: Base de Datos frente a Ficheros

Una de las diferencias fundamentales del editor de bloques frente a temas clásicos es el destino físico de las personalizaciones:

```bash
./wp post list --post_type=wp_template,wp_template_part --fields=ID,post_name,post_type,post_modified
```

*Salida obtenida:*
```text
ID   post_name                              post_type          post_modified
116  single                                 wp_template        2026-11-25 13:43:57
117  footer                                 wp_template_part   2026-11-25 13:43:57
118  wp-custom-template-pagina-informativa  wp_template        2026-11-25 13:43:57
```

* **Comprobación en el sistema de archivos:**
  ```bash
  docker compose exec wordpress ls wp-content/themes/iaw-hijo
  ```
  *Resultado:* En el disco **únicamente continúan existiendo `style.css`, `functions.php` y `theme.json`**.
* **Conclusiones arquitectónicas:**
  1. *Inmutabilidad del código:* Las modificaciones realizadas a través del editor visual de WordPress **se persisten como registros en la tabla relacional `wp_posts`** con los tipos personalizados `wp_template` y `wp_template_part`, asociados a la taxonomía `wp_theme`.
  2. *Estrategia de copia de seguridad:* Para salvaguardar el diseño y personalización de las plantillas de un sitio FSE, es imprescindible contar con un volcado SQL de la base de datos (como el implementado en la Práctica 2 con `backup.sh`).
  3. *Mecanismo de reversión (*Reset*):* Si se restablece una plantilla desde el editor, WordPress simplemente elimina el registro correspondiente de la base de datos y vuelve a leer la plantilla HTML original suministrada por el tema padre en disco.

---

## 6. Sección 6: Sindicación de Contenidos: Canales RSS y Atom (Práctica 4)

### 6.1. Comparativa Técnica entre los Estándares RSS 2.0 y Atom 1.0

A continuación se detalla la comparativa entre los dos principales estándares de sindicación web, contrastada con ejemplos extraídos de los canales reales generados por el sitio:

| Criterio técnico | RSS 2.0 | Atom 1.0 | Ejemplo real observado en el servidor |
|---|---|---|---|
| **Elemento raíz** | `<rss version="2.0">`<br>`  <channel>` | `<feed xmlns="http://www.w3.org/2005/Atom">` | `/feed/` arranca con `<rss version="2.0">`<br>`/feed/atom/` arranca con `<feed ...>` |
| **Elemento por publicación** | `<item>` | `<entry>` | `<item>` encierra cada noticia en RSS;<br>`<entry>` estructura cada publicación en Atom. |
| **Formato de fecha** | `<pubDate>` en formato **RFC 822** | `<updated>` y `<published>` en formato **ISO 8601** | **RSS:** `<pubDate>Tue, 24 Nov 2026 15:14:42 +0000</pubDate>`<br>**Atom:** `<updated>2026-11-24T15:14:42Z</updated>` |
| **Identificador unívoco** | `<guid>` (opcional / permalink) | `<id>` (estrictamente obligatorio) | **RSS:** `<guid isPermaLink="false">http://localhost:8080/?p=112</guid>`<br>**Atom:** `<id>http://localhost:8080/?p=112</id>` |
| **Organismo rector** | Especificación original de Harvard / Berkman Center | Estándar formal **RFC 4287** de la IETF | RSS 2.0 es histórico y ampliamente compatible; Atom 1.0 es el estándar normativo de ingeniería de Internet. |

---

### 6.2. Inspección y Comprobación de Canales Autogenerados

WordPress genera automáticamente canales sindicados granulares según el contexto de consulta:

* **Canal global RSS 2.0:**  
  `curl -s http://localhost:8080/feed/ | head -25`
* **Canal global Atom 1.0:**  
  `curl -s http://localhost:8080/feed/atom/ | head -15`
* **Canal especializado por categoría (*Eventos*):**  
  `curl -s http://localhost:8080/category/eventos/feed/ | grep '<title>'`  
  *Salida:* Filtra exclusivamente las entradas de dicha categoría (*Hackathon de ciberseguridad*, *Charla contenedores en producción*, *Jornada de puertas abiertas*).
* **Canal de comentarios del sitio:**  
  `curl -s http://localhost:8080/comments/feed/ | grep -c '<item>'`  
  *Salida:* Devuelve los comentarios moderados en el sistema (1 elemento).

---

### 6.3. Configuración Editorial y Validación del Canal

1. **Ajuste de parámetros en `wp_options`:**  
   Se aplicaron los límites de difusión sindicada a través de WP-CLI:
   ```bash
   ./wp option update posts_per_rss 5
   ./wp option update rss_use_excerpt 1
   ```
2. **Auditoría de difusión mediante `curl`:**
   * Recuento de elementos: `curl -s http://localhost:8080/feed/ | grep -c '<item>'` devuelve exactamente **5**.
   * Ausencia de texto completo: `curl -s http://localhost:8080/feed/ | grep -c 'content:encoded'` devuelve **0**.
3. **Justificación editorial:**  
   Enviar únicamente el extracto (*excerpt*) reduce el consumo de ancho de banda del servidor e incentiva el tráfico web, obligando al lector o usuario del agregador RSS a visitar la URL original para consumir el cuerpo completo del artículo.
4. **Validación formal:**  
   El fichero generado (`exportaciones/feed.xml`) cumple con la sintaxis XML y la especificación del *W3C Feed Validation Service* (*«This is a valid RSS feed»*).

---

### 6.4. Integración como Productor y Consumidor de Canales

1. **Rol de Productor (Difusión):**
   * Se incluyó el acceso directo al feed general mediante el icono social oficial en el pie del sitio (`/feed/`).
   * Se facilitó la suscripción temática a Eventos con el enlace relativo `/category/eventos/feed/`, añadido en dos sitios: en el menú (submenú *Ciclo ASIR → «Suscríbete a los eventos»*) y en la descripción de la categoría Eventos, que se muestra en su página de archivo. El uso de rutas relativas asegura la operatividad sin discrepancias de host tanto en entornos locales (`localhost:8080`), en red de área local (`http://IP:8080`) o en entornos de nube como GitHub Codespaces.
2. **Rol de Consumidor (Agregación):**
   * Se publicó la página institucional **«Noticias del sector»** integrando dos bloques nativos de sindicación RSS:
     * **Canal tecnológico externo:** `https://wordpress.org/news/feed/`, configurado a 5 noticias con fecha y extracto.
     * **Canal cooperativo entre pares:** `http://192.168.1.149:8080/feed/` (dirección del equipo en la red del aula, obtenida con `hostname -I` / `ipconfig`). Se comprobó antes desde el contenedor: `docker compose exec wordpress curl -sI http://192.168.1.149:8080/feed/` → `HTTP/1.1 200 OK`. *(Si la pareja usa otra IP, basta con cambiar la URL del bloque.)*
   * *Consideración de redes en contenedores:*  
     En un primer intento el bloque usaba `http://localhost:8080/feed/` y no mostraba nada: desde el contenedor `wordpress`, `localhost` es el propio contenedor (PHP-FPM, puerto 9000), no el nginx del equipo. Hay que usar la IP del equipo en la red.
   * *Segunda incidencia: protección SSRF de WordPress.*  
     Con la IP privada el bloque mostraba «Error de RSS: No se ha facilitado una URL válida». WordPress descarga los feeds con `wp_safe_remote_get()`, que **rechaza las IP privadas** (10.x, 172.16-31.x, 192.168.x) para evitar ataques SSRF (que alguien use el servidor para sondear la red interna). Se solucionó con un *mu-plugin* versionado en `config/mu-plugins/iaw-feeds-lan.php` que añade el filtro `http_request_host_is_external` solo para `192.168.0.0/16`, copiado al volumen con:
     ```bash
     docker compose cp config/mu-plugins/iaw-feeds-lan.php wordpress:/var/www/html/wp-content/mu-plugins/
     ```
     Tras ello la página *Noticias del sector* muestra las 5 noticias de WordPress.org y las 5 entradas del canal de la red del aula.

---

## 7. Sección 7: Actualizaciones Controladas del Stack (Práctica 5)

### 7.1. Procedimiento seguido

1. **Inventario** de versiones (`docker compose images`, `php -v`, `./wp core version --extra`, `./wp core check-update`, `./wp plugin list`, `./wp theme list`).
2. **Copia de seguridad del mismo día:** `./scripts/backup.sh` → `backups/db_20261130-224345.sql.gz` y `backups/wp-content_20261130-224345.tar.gz`.
3. **Árbol de trabajo limpio y rama propia:** `git status` sin cambios y `git switch -c ra3-actualizacion`.
4. **Una capa cada vez** (plugins → imagen → núcleo), comprobando cada una antes de pasar a la siguiente.
5. **Verificación** del sitio completo.
6. **Fusión** en `ra3-admin` (`git merge ra3-actualizacion`), al no detectarse fallos.

### 7.2. Versiones antes y después

| Capa | Componente | Versión antes | Versión después | Cómo se actualiza |
|---|---|---|---|---|
| Imagen | PHP (`wordpress:7.1-phpX-fpm`) | 8.3.35 | **8.4.28** | Etiqueta en `docker-compose.yml` + `docker compose pull` + `up -d` |
| Imagen | WP-CLI (`wordpress:cli-phpX`) | cli-php8.3 | **cli-php8.4** | Etiqueta en `docker-compose.yml` |
| Imagen | nginx (`nginx:stable`) | 1.30.5 | 1.30.5 | Sin cambios |
| Imagen | MariaDB (`mariadb:11`) | 11.8.9 | 11.8.9 | Sin cambios |
| Núcleo | WordPress | 7.1.4 | **7.1.5** | `./wp core update --minor` + `update-db` |
| Plugin | Contact Form 7 | 6.2.5 *(instalada a propósito)* | **6.2.6** | `./wp plugin update --all` |
| Plugin | Simple History | 5.36.0 | **5.37.0** | `./wp plugin update --all` |
| Plugin | Cookie Notice | 3.1.21 | 3.1.21 | Ya actualizado |
| Plugin | Flamingo | 2.6.4 | 2.6.4 | Ya actualizado |
| Plugin | WordPress Importer | 0.9.7 | 0.9.7 | Ya actualizado |
| Tema | Twenty Twenty-Five (padre) / IAW Hijo | 1.5 / 0.1.0 | 1.5 / 0.1.0 | Sin actualizaciones (`update: none`) |

### 7.3. Capa 1: plugins

Para practicar se instaló la versión anterior de Contact Form 7:
```bash
./wp plugin install contact-form-7 --version=6.2.5 --force
./wp plugin list --name=contact-form-7 --fields=name,version,update_version   # 6.2.5 → update_version 6.2.6
./wp plugin update --all --dry-run
./wp plugin update --all
```
*Resultado:*
```text
name            old_version  new_version  status
contact-form-7  6.2.5        6.2.6        Updated
simple-history  5.36.0       5.37.0       Updated
Success: Updated 2 of 2 plugins.
```
`--dry-run` permitió ver **antes** qué se iba a actualizar sin tocar nada. Durante la actualización WordPress activó el *modo de mantenimiento* (fichero `.maintenance`) y lo desactivó al terminar.

### 7.4. Capa 2: la imagen (PHP 8.3 → 8.4)

Se cambiaron en `docker-compose.yml` las etiquetas `wordpress:7.1-php8.3-fpm` → `wordpress:7.1-php8.4-fpm` y `wordpress:cli-php8.3` → `wordpress:cli-php8.4`:
```bash
docker compose pull wordpress && docker compose up -d
docker compose exec wordpress php -v | head -1   # PHP 8.4.28 (cli)
./wp core version                                 # 7.1.4  ← ¡la misma que antes!
```
**¿Por qué no cambia la versión de WordPress al cambiar de imagen?**  
La imagen oficial trae una copia de WordPress en `/usr/src/wordpress`, pero su script de arranque (`docker-entrypoint.sh`) **solo la copia a `/var/www/html` si el volumen está vacío**, es decir, la primera vez. Nuestro volumen `wp_data` ya contiene una instalación (con plugins, temas, subidas y `wp-config.php`), así que el contenedor nuevo la respeta y no la sobrescribe. Al recrear el contenedor cambian el **intérprete PHP y sus extensiones** (lo que vive en la imagen), pero el **código de WordPress** vive en el volumen y hay que actualizarlo desde el propio WordPress (capa 3). Es lo que permite que los datos sobrevivan a cambios de imagen.

### 7.5. Capa 3: el núcleo de WordPress

```bash
./wp core check-update        # 7.1.5  minor
./wp core update --minor      # Success: WordPress updated successfully.
./wp core update-db           # Success: WordPress database already at latest db version 61833.
./wp core verify-checksums    # Success: WordPress installation verifies against checksums.
```
* `--minor` limita la actualización a versiones de mantenimiento/seguridad de la misma rama (7.1.x). La 7.2 (en *Release Candidate* según el feed de WordPress.org) se planificaría aparte, probándola antes.
* `update-db` no tuvo que cambiar el esquema (misma revisión 61833): una versión menor no suele tocar la base de datos.
* `verify-checksums` compara cada fichero del núcleo con las sumas MD5 oficiales de wordpress.org: **todo verifica**. Solo avisa de `wp-config-docker.php`, que es un fichero que añade la imagen Docker (plantilla de configuración), no una modificación maliciosa. Si apareciera un fichero del núcleo que «doesn't verify against checksum», en un servidor real sería indicio de intrusión.

### 7.6. Verificación y fusión

| Prueba | Resultado |
|---|---|
| Portada `/`, `/horario-del-ciclo/`, `/noticias-del-sector/`, `/wp-login.php` | `200 OK` |
| Feed `/feed/` | `200 OK`, 5 elementos |
| Formulario **Contacto** (CF7 6.2.6 con PHP 8.4) | `"status":"mail_sent"` y mensaje guardado en **Flamingo** (ID 128, «Verificación PHP 8.4») |
| `logs/error.log` | Solo avisos `[notice]` de arranque de nginx; ningún error |

Como todo funcionaba:
```bash
git commit -am "RA3: PHP 8.4 y actualizaciones"
git switch ra3-admin && git merge ra3-actualizacion
```
**Plan de vuelta atrás** (no fue necesario): `git restore docker-compose.yml && docker compose up -d` devuelve la imagen a PHP 8.3 (la imagen se versiona en Git) y `./scripts/restore.sh 20261130-224345` devuelve datos, núcleo y plugins al estado anterior (los datos se versionan con la copia).

---

## 8. Sección 8: Informes de Acceso (Práctica 5)

### 8.1. Formato del registro de nginx

`docker compose exec nginx grep -A3 log_format /etc/nginx/nginx.conf`:
```nginx
log_format  main  '$remote_addr - $remote_user [$time_local] "$request" '
                  '$status $body_bytes_sent "$http_referer" '
                  '"$http_user_agent" "$http_x_forwarded_for"';
```
Línea real del log y su lectura:
```text
172.23.0.1 - - [30/Nov/2026:21:49:11 +0000] "POST /wp-login.php HTTP/1.1" 200 12649 "-" "Mozilla/5.0 (pareja)" "-"
```
| Campo | Valor | Significado |
|---|---|---|
| `$remote_addr` | `172.23.0.1` | IP que hace la petición (la pasarela de la red de Docker: Docker Desktop hace NAT y todas las peticiones llegan desde ella) |
| `[$time_local]` | `[30/Nov/2026:21:49:11 +0000]` | Fecha y hora (el contenedor está en UTC) |
| `"$request"` | `"POST /wp-login.php HTTP/1.1"` | Método, URL y protocolo |
| `$status` | `200` | Código de respuesta: un POST a `wp-login.php` con **200 = intento fallido** (vuelve a mostrar el formulario); con **302 = acceso correcto** (redirige al panel) |
| `$body_bytes_sent` | `12649` | Bytes enviados |
| `"$http_referer"` | `"-"` | Página de origen (vacía) |
| `"$http_user_agent"` | `"Mozilla/5.0 (pareja)"` | Navegador o programa |
| `"$http_x_forwarded_for"` | `"-"` | IP real si hubiera un proxy delante |

### 8.2. Tráfico generado

```bash
for i in $(seq 1 30); do curl -s -o /dev/null "http://localhost:8080/?p=$i"; done
curl -s -o /dev/null http://localhost:8080/no-existe
```
Además, visitas desde la dirección de red del equipo (`http://192.168.1.149:8080/…`, como haría la pareja en el aula) y **tres intentos de acceso con contraseña incorrecta** para el usuario `coord.web`.

### 8.3. Script `scripts/informe-accesos.sh`

Copiado del material del profesorado, con un único añadido para que funcione también en Windows con Git Bash (`MSYS_NO_PATHCONV=1` y la ruta del repositorio en formato `C:/…` para los volúmenes de `docker run`). Resultado:

```text
== Resumen de logs/access.log ==
Peticiones totales:      496
Direcciones IP distintas: 1

-- Códigos de respuesta --
    370 200
     53 404
     50 304
     11 302
     11 301
      1 499

-- 10 URL más pedidas --
     45 /wp-admin/admin-ajax.php
     37 /horario-del-ciclo/
     28 /
     11 /wp-login.php
     10 /feed/
     10 /contacto/
      9 /noticias-del-sector/
      8 /sobre-el-proyecto/
      6 /wp-content/plugins/cookie-notice/js/front.min.js?ver=3.1.19
      6 /wp-content/plugins/cookie-notice/css/front.min.css?ver=3.1.19

-- Intentos de acceso al panel (POST /wp-login.php) --
7

-- IP con más intentos de acceso --
      7 172.23.0.1

-> Generando informe HTML con GoAccess...
OK. Abre informes/accesos_20261130-2249.html en el navegador.
```

**Análisis:**
* **Accesos al panel:** de los 7 `POST /wp-login.php`, **3 son correctos (302)** —los inicios de sesión del administrador en días anteriores— y **4 fallidos (200)**: uno del 17/11 y los **3 intentos de hoy** a las 21:49 en apenas un segundo, todos con el mismo *user agent*. Tres fallos seguidos en un segundo es un patrón típico de prueba de contraseñas (en un caso real, de un ataque de fuerza bruta).
* **Errores 404:** 53. La mayoría (28) son de `/horario-del-ciclo/` el 25/11, **antes** del commit «nginx: redirección amigable para horario del ciclo»; desde entonces responde 200. El resto son las entradas `/?p=N` que no existen (IDs borrados o de otros tipos) y `/no-existe`.
* **`admin-ajax.php`** es la URL más pedida: son las peticiones periódicas (*heartbeat*) del panel de WordPress mientras está abierto.
* **Una sola IP:** con Docker Desktop todas las peticiones (incluidas las hechas a la IP de red del equipo) llegan a nginx desde la pasarela `172.23.0.1`. En un servidor Linux con la pareja conectándose desde otro equipo aparecería su IP real (`192.168.x.x`); detrás de un proxy habría que mirar el campo `$http_x_forwarded_for`.
* **Informe HTML (GoAccess):** `informes/accesos_20261130-2249.html` (≈1,9 MB) con 496 peticiones, gráficos de visitantes por día, URL, códigos de estado, sistemas operativos y navegadores. Se abre con doble clic. `informes/` está en `.gitignore`.

### 8.4. El otro registro: Simple History

`Escritorio → Historial` (o `./wp simple-history list`):

| Filtro | Evento registrado |
|---|---|
| **Inicios de sesión** | «Ha fallado el acceso con el usuario **«coord.web»** (contraseña incorrecta)» ×3, iniciador *Usuario web anónimo*, 30/11/2026 22:49 |
| **Plugins** | «Plugin «Contact Form 7» **degradado** a la versión 6.2.5 desde la 6.2.6» |
| **Plugins** | «Actualizado el plugin «Contact Form 7» a la versión **6.2.6 desde la versión 6.2.5**» |
| **Plugins** | «Actualizado el plugin «Simple History» a la versión 5.37.0 desde la versión 5.36.0» |
| **Núcleo** | «Actualización de WordPress **a 7.1.5 desde 7.1.4**» (iniciador: WP-CLI) |

### 8.5. Comparación: nginx frente a Simple History

| | Log de nginx (`logs/access.log`) | Simple History |
|---|---|---|
| **Qué registra** | **Qué IP pidió qué URL**, cuándo, con qué resultado (código) y con qué programa | **Qué usuario de WordPress hizo qué** dentro del CMS y qué cambió |
| **Intento de acceso fallido** | `POST /wp-login.php` con `200`: sabe la IP pero **no** el usuario que se intentó | «Ha fallado el acceso con el usuario coord.web (contraseña incorrecta)»: sabe el usuario y el motivo, pero no ve bien la IP real tras el proxy |
| **Actualización de un plugin** | Invisible (se hizo por WP-CLI, sin petición HTTP) | Plugin, versión antigua y nueva, y quién lo hizo (WP-CLI) |
| **Visitas, 404, recursos estáticos** | Todo, incluidas peticiones que no llegan a PHP | Nada |
| **Dónde vive** | Fichero de texto fuera de WordPress (sobrevive aunque el CMS esté comprometido) | Tabla de la base de datos de WordPress |

**Conclusión:** son complementarios. nginx da la visión de **red/servidor** (tráfico, errores, patrones de ataque por IP) y Simple History la visión **de aplicación** (identidad del usuario y cambios en el contenido y la configuración). Un informe de accesos completo cruza los dos: por la hora (21:49:11–12) se ve que los 3 `POST` con 200 del log de nginx son los 3 fallos de `coord.web` de Simple History.

---

## 9. Cierre del Bloque RA3

* **Commits del bloque en `ra3-admin`:** WP-CLI/usuarios/módulos → scripts de copia y restauración → importación/exportación → plantillas y sindicación → PHP 8.4 y actualizaciones → informe de administración.
* **No se versionan** (están en `.gitignore`): `backups/`, `exportaciones/`, `logs/`, `informes/` y `.env`, porque contienen datos personales, hashes de contraseñas o credenciales.
* **Pull request:** de `ra3-admin` hacia `main`, titulada «RA3 · Administración del gestor de contenidos», con enlace a este `INFORME_RA3.md`.
* El stack queda en marcha (`docker compose ps`) para la revisión.
