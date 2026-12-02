# Módulo para que el administrador desbloquee a los usuarios (administradores, trabajadores y ciudadanos)
# cuya cuenta fue bloqueada por intentos fallidos de ingreso
from mysql.connector import Error
from solicitudes.extra import titulo_menu, validar_lista_vacia, ROL_ADMIN
from database.conexion_bd import conectar_bd


# Función que consulta en la BD los usuarios con la cuenta bloqueada, sin importar su rol
# No incluye al administrador que está usando el sistema, porque no puede desbloquearse a sí mismo
# Devuelve una lista de diccionarios con id, DNI, nombre, rol y área (o False si hubo error de BD)
def listar_usuarios_bloqueados(conexion, id_usuario_actual):
    cursor = None
    try:
        cursor = conexion.cursor(dictionary=True)
        # El área queda vacía para los ciudadanos, por eso se usa LEFT JOIN
        cursor.execute("""
            SELECT u.id_usuario, u.dni, CONCAT(u.nombre, ' ', u.apellido) AS nombre,
                   r.nombre AS rol, a.nombre AS area
            FROM usuario u
            INNER JOIN rol r ON u.id_rol = r.id_rol
            LEFT JOIN area a ON u.id_area = a.id_area
            WHERE u.bloqueado = 1
              AND u.id_usuario <> %s
            ORDER BY u.apellido, u.nombre
        """, (id_usuario_actual,))
        return cursor.fetchall()
    except Error as e:
        print(f"\n[!] Error al consultar los usuarios bloqueados: {e}")
        return False
    finally:
        if cursor is not None:
            cursor.close()


# Función que imprime la tabla de bloqueados con el total encontrado
# Si no hay ninguno muestra un mensaje informativo y devuelve False
def mostrar_usuarios_bloqueados(bloqueados):
    if validar_lista_vacia(bloqueados, "No hay usuarios bloqueados."):
        return False

    print(f"{'N°':<4} | {'DNI':<9} | {'Nombre':<32} | {'Rol':<13} | {'Área':<40}")
    print("-" * 108)
    for posicion, u in enumerate(bloqueados, 1):
        # Los ciudadanos no tienen área, por eso se muestra un guion
        area = u["area"] if u["area"] is not None else "-"
        print(f"{posicion:<4} | {u['dni']:<9} | {u['nombre'][:32]:<32} | {u['rol']:<13} | {area[:40]:<40}")
    print("-" * 108)
    print(f"Total de usuarios bloqueados: {len(bloqueados)}")
    return True


# Función que pide el número de la lista, valida que sea numérico y esté en rango
# Devuelve el usuario elegido o None si se cancela con 0
def elegir_usuario_bloqueado(bloqueados):
    while True:
        eleccion = input("\nIngrese el número del usuario a desbloquear (0 para cancelar): ").strip()

        if eleccion == "0":
            return None

        # isdecimal solo acepta dígitos que int() puede convertir
        if eleccion.isdecimal() and 1 <= int(eleccion) <= len(bloqueados):
            return bloqueados[int(eleccion) - 1]

        print(f"[!] Opción no válida. Ingrese un número entre 1 y {len(bloqueados)}, o 0 para cancelar.")


# Función que pregunta S/N antes de desbloquear y repite el pedido si la respuesta no es válida
# Devuelve True si confirma con S y False si responde N
def confirmar_desbloqueo(usuario):
    while True:
        respuesta = input(f"\n¿Desbloquear la cuenta de {usuario['nombre']} (DNI {usuario['dni']})? (S/N): ").strip().upper()
        if respuesta == "S":
            return True
        if respuesta == "N":
            return False
        print("[!] Respuesta no válida. Ingrese S o N.")


# Función que deja la cuenta activa (bloqueado = 0) y reinicia el contador de intentos
# Devuelve True si se actualizó la cuenta y False si no se pudo
def desbloquear_usuario(conexion, id_usuario):
    cursor = None
    try:
        cursor = conexion.cursor()
        cursor.execute("""
            UPDATE usuario
            SET bloqueado = 0, intentos_fallidos = 0
            WHERE id_usuario = %s
              AND bloqueado = 1
        """, (id_usuario,))

        # Si ninguna fila cambió, la cuenta ya no estaba bloqueada
        if cursor.rowcount == 0:
            conexion.rollback()
            return False

        conexion.commit()
        return True
    except Error as e:
        conexion.rollback()
        print(f"\n[!] Error al desbloquear la cuenta: {e}")
        return False
    finally:
        if cursor is not None:
            cursor.close()


# Función principal del desbloqueo, solo para el usuario con rol administrador
def desbloquear_usuarios(usuario):
    if usuario["id_rol"] != ROL_ADMIN:
        print("No tiene permiso para desbloquear usuarios.")
        return

    conexion = conectar_bd()
    if conexion is None:
        print("No se pudo conectar a la base de datos.")
        return

    try:
        titulo_menu("Desbloquear usuario")
        bloqueados = listar_usuarios_bloqueados(conexion, usuario["id_usuario"])
        if bloqueados is False:
            return

        # Si no hay cuentas bloqueadas se informa y se vuelve al menú
        if not mostrar_usuarios_bloqueados(bloqueados):
            return

        elegido = elegir_usuario_bloqueado(bloqueados)
        if elegido is None or not confirmar_desbloqueo(elegido):
            print("\nOperación cancelada. La cuenta sigue bloqueada.")
            return

        if desbloquear_usuario(conexion, elegido["id_usuario"]):
            print(f"\n[OK] La cuenta de {elegido['nombre']} fue desbloqueada. Ya puede iniciar sesión.")
        else:
            print("\n[!] No se pudo desbloquear la cuenta (es posible que ya estuviera desbloqueada).")
    finally:
        conexion.close()
