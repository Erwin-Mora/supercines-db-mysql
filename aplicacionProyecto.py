import os
import mysql.connector
from mysql.connector import Error


# --- CONFIGURACIÓN Y CONEXIÓN LOCAL (MySQL) ---
def obtener_conexion_local():
    """Establece conexión segura a MySQL local mediante variables de entorno."""
    try:
        conexion = mysql.connector.connect(
            host=os.getenv("DB_HOST", "localhost"),
            port=int(os.getenv("DB_PORT", 3306)),
            user=os.getenv("DB_USER", "root"),
            password=os.getenv("DB_PASSWORD", "tu_password"),
            database=os.getenv("DB_NAME", "supercines_db")
        )
        if conexion.is_connected():
            return conexion
    except Error as e:
        print(f"❌ Error al conectar a la base de datos local: {e}")
        return None


# --- OPERACIONES CUD (CREAR, MODIFICAR, ELIMINAR) ---
def crear_cliente(cedula, nombres, apellidos, edad, email, contrasena, telefono=None, ciudad='Guayaquil', direccion=None):
    """
    Inserta un nuevo cliente en la tabla CLIENTE respetando los campos NOT NULL (Edad, Contraseña)
    y la estructura real del esquema.
    """
    sql = """
        INSERT INTO CLIENTE (Cedula, Nombres, Apellidos, Edad, Telefono, Ciudad, Direccion, Email, Contraseña)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
    """
    conexion = obtener_conexion_local()
    if conexion:
        try:
            cursor = conexion.cursor()
            cursor.execute(sql, (cedula, nombres, apellidos, edad, telefono, ciudad, direccion, email, contrasena))
            conexion.commit()
            print("✅ Cliente creado exitosamente.")
        except Error as e:
            conexion.rollback()  # 🔄 Revisa y revierte transacciones no completadas
            print(f"❌ Error al crear cliente: {e}")
        finally:
            cursor.close()
            conexion.close()


def crear_boleto(cedula, codigo_funcion, precio_total, estado_reserva="Emitido"):
    """
    Inserta un nuevo boleto en la tabla BOLETO asociándolo a la cédula de un cliente existente
    y a un código de función.
    """
    sql = """
        INSERT INTO BOLETO (Estado_Reserva, Precio_Total, Codigo_Funcion, Cedula)
        VALUES (%s, %s, %s, %s)
    """
    conexion = obtener_conexion_local()
    if conexion:
        try:
            cursor = conexion.cursor()
            cursor.execute(sql, (estado_reserva, precio_total, codigo_funcion, cedula))
            conexion.commit()
            print(f"✅ Boleto creado exitosamente para el cliente con cédula {cedula}.")
        except Error as e:
            conexion.rollback()  # 🔄 Revisa y revierte transacciones no completadas
            print(f"❌ Error al crear boleto: {e}")
        finally:
            cursor.close()
            conexion.close()


def actualizar_contacto_cliente(cedula, nuevo_telefono, nueva_direccion):
    """Modifica la información de contacto de un cliente."""
    sql = """
        UPDATE CLIENTE 
        SET Telefono = %s, Direccion = %s
        WHERE Cedula = %s
    """
    conexion = obtener_conexion_local()
    if conexion:
        try:
            cursor = conexion.cursor()
            cursor.execute(sql, (nuevo_telefono, nueva_direccion, cedula))
            conexion.commit()
            print(f"✅ Datos del cliente {cedula} actualizados correctamente.")
        except Error as e:
            conexion.rollback()  # 🔄 Revisa y revierte transacciones no completadas
            print(f"❌ Error al actualizar cliente: {e}")
        finally:
            cursor.close()
            conexion.close()


def eliminar_cliente(cedula):
    """Elimina un cliente por su cédula."""
    sql = "DELETE FROM CLIENTE WHERE Cedula = %s"
    conexion = obtener_conexion_local()
    if conexion:
        try:
            cursor = conexion.cursor()
            cursor.execute(sql, (cedula,))
            conexion.commit()
            print(f"✅ Cliente {cedula} eliminado correctamente.")
        except Error as e:
            conexion.rollback()  # 🔄 Revisa y revierte transacciones no completadas
            print(f"❌ Error al eliminar cliente: {e}")
        finally:
            cursor.close()
            conexion.close()


# --- REPORTES Y CONSULTAS (JOIN, FILTROS Y ORDENAMIENTO) ---
def reporte_ventas_por_pelicula(categoria_filtro):
    """
    Reporte 1: Une CLIENTE, BOLETO, FUNCION y PELICULA.
    Filtra por categoría de película y ordena por precio de mayor a menor.
    """
    sql = """
        SELECT 
            CONCAT(C.Nombres, ' ', C.Apellidos) AS Cliente,
            P.Titulo AS Pelicula,
            F.Fecha,
            F.Hora,
            B.Precio_Total
        FROM BOLETO B
        INNER JOIN CLIENTE C ON B.Cedula = C.Cedula
        INNER JOIN FUNCION F ON B.Codigo_Funcion = F.Codigo_Funcion
        INNER JOIN PELICULA P ON F.Codigo_Pelicula = P.Codigo_Pelicula
        WHERE P.Categoria = %s
        ORDER BY B.Precio_Total DESC;
    """
    conexion = obtener_conexion_local()
    if conexion:
        try:
            cursor = conexion.cursor(dictionary=True)
            cursor.execute(sql, (categoria_filtro,))
            resultados = cursor.fetchall()

            print(f"\n--- REPORTE DE VENTAS PARA CATEGORÍA: {categoria_filtro} ---")
            if not resultados:
                print("No se encontraron registros para esta categoría.")
            for row in resultados:
                print(
                    f"Cliente: {row['Cliente']} | Película: {row['Pelicula']} | Fecha: {row['Fecha']} | Precio: ${row['Precio_Total']}")
        except Error as e:
            print(f"❌ Error al generar reporte de ventas: {e}")
        finally:
            cursor.close()
            conexion.close()


def reporte_reservas_cumpleanos(num_invitados_min):
    """
    Reporte 2: Une CLIENTE y RESERVACUMPLEAÑOS mediante Cedula.
    Filtra eventos con un mínimo de invitados y los ordena por fecha del evento.
    """
    sql = """
        SELECT 
            CONCAT(C.Nombres, ' ', C.Apellidos) AS Cliente,
            C.Telefono,
            R.Fecha_Evento,
            R.Num_Invitados,
            R.Tipo_Paquete
        FROM RESERVACUMPLEAÑOS R
        INNER JOIN CLIENTE C ON R.Cedula = C.Cedula
        WHERE R.Num_Invitados >= %s
        ORDER BY R.Fecha_Evento ASC;
    """
    conexion = obtener_conexion_local()
    if conexion:
        try:
            cursor = conexion.cursor(dictionary=True)
            cursor.execute(sql, (num_invitados_min,))
            resultados = cursor.fetchall()

            print(f"\n--- REPORTE DE RESERVAS DE CUMPLEAÑOS (>= {num_invitados_min} invitados) ---")
            if not resultados:
                print("No se encontraron reservas con esa cantidad de invitados.")
            for row in resultados:
                print(
                    f"Cliente: {row['Cliente']} | Teléfono: {row['Telefono']} | Fecha: {row['Fecha_Evento']} | Invitados: {row['Num_Invitados']} | Paquete: {row['Tipo_Paquete']}")
        except Error as e:
            print(f"❌ Error al generar reporte de cumpleaños: {e}")
        finally:
            cursor.close()
            conexion.close()


# --- MENÚ INTERACTIVO ---
def menu():
    while True:
        print("\n=== SISTEMA DE CINE (LOCAL) ===")
        print("1. Crear nuevo cliente")
        print("2. Registrar nuevo boleto")
        print("3. Modificar contacto de cliente")
        print("4. Eliminar cliente")
        print("5. Reporte: Ventas por Categoría de Película")
        print("6. Reporte: Reservas de Cumpleaños por escala")
        print("7. Salir")

        opcion = input("Seleccione una opción: ")

        if opcion == "1":
            cedula = input("Cédula: ")
            nombres = input("Nombres: ")
            apellidos = input("Apellidos: ")
            edad = int(input("Edad: "))
            email = input("Email: ")
            contrasena = input("Contraseña: ")
            telefono = input("Teléfono (opcional): ") or None
            direccion = input("Dirección (opcional): ") or None

            crear_cliente(cedula, nombres, apellidos, edad, email, contrasena, telefono, direccion=direccion)

        elif opcion == "2":
            cedula = input("Cédula del cliente existente: ")
            try:
                codigo_funcion = int(input("Código de la Función: "))
                precio_total = float(input("Precio Total ($): "))
                estado = input("Estado de reserva (Emitido/Reservado/Cancelado) [Por defecto: Emitido]: ")
                
                if estado.strip():
                    crear_boleto(cedula, codigo_funcion, precio_total, estado)
                else:
                    crear_boleto(cedula, codigo_funcion, precio_total)
            except ValueError:
                print("❌ Error: Código de función debe ser entero y Precio un número decimal.")

        elif opcion == "3":
            cedula = input("Cédula del cliente: ")
            telefono = input("Nuevo Teléfono: ")
            direccion = input("Nueva Dirección: ")
            actualizar_contacto_cliente(cedula, telefono, direccion)

        elif opcion == "4":
            cedula = input("Cédula del cliente a eliminar: ")
            eliminar_cliente(cedula)

        elif opcion == "5":
            categoria = input("Ingrese la Categoría de Película (ej. Accion, Drama, Ciencia Ficción): ")
            reporte_ventas_por_pelicula(categoria)

        elif opcion == "6":
            try:
                min_invitados = int(input("Mínimo de invitados a filtrar: "))
                reporte_reservas_cumpleanos(min_invitados)
            except ValueError:
                print("Por favor ingrese un número entero válido.")

        elif opcion == "7":
            print("Saliendo de la aplicación...")
            break
        else:
            print("Opción no válida.")


if __name__ == "__main__":
    menu()
