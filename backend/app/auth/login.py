import sys
from getpass import getpass
from mysql.connector import Error
from solicitudes.extra import titulo_menu
from database.conexion_bd import conectar_bd

LIMITE_INTENTOS = 3


# Función para pedir la contraseña sin que se vea en pantalla mientras se escribe
# Si el programa no se ejecuta en una terminal (por ejemplo, en pruebas automáticas) se usa input normal
def leer_contrasena(mensaje):
    if sys.stdin.isatty():
        return getpass(mensaje)
    return input(mensaje)


# Función básica para validar el formato antes de consultar la BD
def validar_formato_entrada(identificador, clave):
    if identificador == "" or clave == "":
        print("\n[!] Error: No puede dejar el usuario o la contraseña en blanco.")
        return False

    # En la BD el DNI tiene 8 dígitos numéricos
    es_dni = identificador.isdigit() and len(identificador) == 8
    # El correo debe contener un @, un punto (.), no debe tener espacios y debe de tener 6 caracteres o más
    es_correo = (
        "@" in identificador
        and "." in identificador
        and " " not in identificador
        and len(identificador) >= 6
    )

    if not es_dni and not es_correo:
        print("\n[!] Formato inválido: Ingrese un DNI de 8 dígitos o un correo válido.")
        return False

    return True


# Función para buscar el usuario y su estado de bloqueo en la BD
def buscar_usuario_login(identificador):
    # Devuelve un diccionario con los datos del usuario, None si no existe
    # o False si hubo un error con la base de datos
    conexion = conectar_bd()
    if conexion is None:
        return False

    cursor = None
    try:
        cursor = conexion.cursor(dictionary=True)
        sql = """
            SELECT u.id_usuario, u.dni, u.nombre, u.apellido, u.correo,
                   u.contrasena, u.id_rol, u.id_area, a.nombre AS nombre_area,
                   c.id_ciudadano, u.intentos_fallidos, u.bloqueado
            FROM usuario u
            LEFT JOIN area a ON u.id_area = a.id_area
            LEFT JOIN ciudadano c ON u.id_usuario = c.id_usuario
            WHERE u.dni = %s OR u.correo = %s
        """
        cursor.execute(sql, (identificador, identificador))
        return cursor.fetchone()

    except Error as e:
        print(f"Error en la consulta: {e}")
        return False
    finally:
        # Siempre se cierran el cursor y la conexión
        if cursor is not None:
            cursor.close()
        conexion.close()


# Función para registrar un intento fallido y bloquear la cuenta al llegar a 3
# Devuelve un dict con {'intentos_fallidos': ..., 'bloqueado': ...} o None si hubo error
def registrar_intento_fallido(id_usuario, intentos_actuales):
    conexion = conectar_bd()
    if conexion is None:
        return None

    nuevos_intentos = int(intentos_actuales or 0) + 1
    bloqueado = 1 if nuevos_intentos >= LIMITE_INTENTOS else 0

    cursor = None
    try:
        cursor = conexion.cursor()
        sql = """
            UPDATE usuario
            SET intentos_fallidos = %s, bloqueado = %s
            WHERE id_usuario = %s
        """
        cursor.execute(sql, (nuevos_intentos, bloqueado, id_usuario))
        conexion.commit()
        return {
            "intentos_fallidos": nuevos_intentos,
            "bloqueado": bloqueado,
        }

    except Error as e:
        conexion.rollback()
        print(f"Error al registrar intento fallido: {e}")
        return None
    finally:
        if cursor is not None:
            cursor.close()
        conexion.close()


# Función para dejar el contador de intentos en cero al iniciar sesión correctamente
def reiniciar_intentos(id_usuario):
    conexion = conectar_bd()
    if conexion is None:
        return False

    cursor = None
    try:
        cursor = conexion.cursor()
        sql = """
            UPDATE usuario
            SET intentos_fallidos = 0, bloqueado = 0
            WHERE id_usuario = %s
        """
        cursor.execute(sql, (id_usuario,))
        conexion.commit()
        return True

    except Error as e:
        conexion.rollback()
        print(f"Error al reiniciar los intentos: {e}")
        return False
    finally:
        if cursor is not None:
            cursor.close()
        conexion.close()


# Función para mostrar el login con bloqueo persistido en BD
# Devuelve el diccionario del usuario si ingresa, o None si escribe 'salir',
# si la cuenta está bloqueada o si alcanza el límite de intentos (así se vuelve al menú principal)
def pantalla_login():
    while True:
        titulo_menu("Acceso al Sistema")
        print(f"Máximo de intentos fallidos permitidos: {LIMITE_INTENTOS}")
        print("-" * 54)

        identificador = input("Ingrese DNI o correo (o 'salir'): ").strip()
        if identificador.lower() == "salir":
            return None

        clave = leer_contrasena("Contraseña: ").strip()

        # Primero validamos el formato sin gastar conexión a MySQL
        if not validar_formato_entrada(identificador, clave):
            input("\nPresione Enter para intentar de nuevo.")
            continue

        # Si el formato es correcto, consultamos en la Base de Datos
        usuario = buscar_usuario_login(identificador)

        if usuario is False:
            print("\nNo se pudo consultar la base de datos. Intente de nuevo.")
            input("\nPresione Enter para continuar.")
        elif usuario is None:
            print("\n[X] DNI/correo o contraseña incorrectos.")
            input("\nPresione Enter para continuar.")
        elif int(usuario.get("bloqueado") or 0) == 1:
            print("\n[!] Esta cuenta se encuentra bloqueada. Contacte al administrador.")
            input("\nPresione Enter para volver al menú principal.")
            return None
        elif usuario["contrasena"] != clave:
            resultado = registrar_intento_fallido(
                usuario["id_usuario"],
                usuario.get("intentos_fallidos"),
            )
            print("\n[X] DNI/correo o contraseña incorrectos.")

            if resultado is None:
                input("\nNo se pudo actualizar el estado de la cuenta. Presione Enter para continuar.")
            elif resultado["bloqueado"] == 1:
                print(
                    f"\n[!] Ha alcanzado el límite de {LIMITE_INTENTOS} intentos fallidos. "
                    "Su cuenta ha sido bloqueada."
                )
                input("\nPresione Enter para volver al menú principal.")
                return None
            else:
                restantes = LIMITE_INTENTOS - resultado["intentos_fallidos"]
                input(
                    f"\nIntento {resultado['intentos_fallidos']} de {LIMITE_INTENTOS}. "
                    f"Le quedan {restantes} intento(s). Presione Enter para continuar."
                )
        else:
            # Si las credenciales son correctas, reiniciamos los contadores si tenían algún valor previo
            if int(usuario.get("intentos_fallidos") or 0) != 0 or int(usuario.get("bloqueado") or 0) != 0:
                reiniciar_intentos(usuario["id_usuario"])
                usuario["intentos_fallidos"] = 0
                usuario["bloqueado"] = 0

            print(f"\n[OK] ¡Bienvenido(a), {usuario['nombre']} {usuario['apellido']}!")
            input("Presione Enter para ingresar a su menú...")
            return usuario