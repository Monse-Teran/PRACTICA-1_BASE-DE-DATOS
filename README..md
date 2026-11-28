# LUMINA — Sistema Web de Catálogo, Registro y Suscripciones Audiovisuales

## Descripción
Sistema web de gestión y visualización de producciones audiovisuales (películas y series) conectado a una base de datos relacional en PostgreSQL. Permite explorar el catálogo, registrar usuarios (planes Estándar y Premium) y procesar pagos simulados.

## Tecnologías Utilizadas
- **PHP (`^8.2`)**
- **Laravel (`^12.0`)**
- **PostgreSQL** (`practica3_db`)
- **HTML5 / CSS3 / Bootstrap 5 (`5.3.3`)**

## Instalación

1. **Descomprimir el proyecto y entrar al directorio:**
   ```bash
   unzip Proyecto_Base.zip
   cd Proyecto_Base
   ```

2. **Configurar la base de datos en PostgreSQL:**
   - Crea la base de datos `practica3_db`:
     ```sql
     CREATE DATABASE practica3_db;
     ```
   - Ejecuta el script `querys_proyecto_Final__DB_2.sql` dentro de `practica3_db` .

3. **Iniciar el servidor local:**
   ```bash
   php artisan serve
   ```

## Uso
Accede desde tu navegador a `http://127.0.0.1:8000`:
- **`/`**: Página principal.
- **`/catalogo`**: Catálogo de películas y series.
- **`/registro`**: Registro de usuarios (Estándar o Premium).
- **`/pago`**: Pago simulado ($149.00) para usuarios Premium.
