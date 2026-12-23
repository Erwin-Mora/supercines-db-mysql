# Sistema de Gestión de Cine - Supercines DB

Proyecto académico de Sistemas de Bases de Datos (SBD) en FIEC – ESPOL (Guayaquil, Ecuador). Implementa la base de datos relacional `supercines_db` en **MySQL** (8 tablas) conectada a una aplicación CLI en **Python** para administrar clientes, emisión/reserva de boletos y generación de reportes.

## Estructura de la Base de Datos (`supercines_db`)

El script `schema.sql` crea 8 tablas con restricciones de integridad (`PRIMARY KEY`, `FOREIGN KEY` con `ON DELETE CASCADE`, `CHECK` y `UNIQUE`) e inserta registros ficticios de prueba:

| Tabla | Clave Primaria (PK) | Claves Foráneas (FK) | Registros de prueba |
| :--- | :--- | :--- | :--- |
| `COMPLEJO` | `ID_Complejo` | — | 12 |
| `SALA` | `ID_Sala` | `ID_Complejo` → `COMPLEJO` | 15 |
| `ASIENTO` | `ID_Asiento` | `ID_Sala` → `SALA` | 15 |
| `PELICULA` | `Codigo_Pelicula` | — | 15 |
| `FUNCION` | `Codigo_Funcion` | `ID_Sala` → `SALA`, `Codigo_Pelicula` → `PELICULA` | 15 |
| `CLIENTE` | `Cedula` | — | 15 (`Edad >= 13`, `Email UNIQUE`) |
| `BOLETO` | `ID_Boleto` | `Codigo_Funcion` → `FUNCION`, `Cedula` → `CLIENTE` | 15 (9 emitidos, 3 reservados, 3 cancelados) |
| `RESERVACUMPLEAÑOS` | `ID_Reserva` | `Cedula` → `CLIENTE` | 15 (`Num_Invitados > 0`) |

## Contenido del repositorio
* `aplicacionProyecto.py`: aplicación interactiva en consola con operaciones CRUD, transacciones y reportes SQL.
* `schema.sql`: script DDL de creación de tablas e inserción de datos ficticios (`supercines_db`).
* `requirements.txt`: dependencia de conexión (`mysql-connector-python==26.7.0`).

## Requisitos previos
1. **Python 3.8+** instalado.
2. **Servidor MySQL** activo con el script `schema.sql` ejecutado previamente (desde MySQL Workbench o cliente CLI).

## Instalación y configuración

### 1. Clonar el repositorio e instalar dependencias
**Windows (PowerShell):**
```powershell
git clone [https://github.com/Erwin-Mora/supercines-db-mysql.git](https://github.com/Erwin-Mora/supercines-db-mysql.git)
cd supercines-db-mysql
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
