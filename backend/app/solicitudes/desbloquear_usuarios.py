# Módulo para que el administrador desbloquee a los trabajadores y ciudadanos
# cuya cuenta fue bloqueada por intentos fallidos de ingreso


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
