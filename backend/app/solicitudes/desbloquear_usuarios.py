# Módulo para que el administrador desbloquee a los trabajadores y ciudadanos
# cuya cuenta fue bloqueada por intentos fallidos de ingreso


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
