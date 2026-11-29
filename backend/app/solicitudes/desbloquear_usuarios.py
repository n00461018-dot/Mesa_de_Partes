# Módulo para que el administrador desbloquee a los trabajadores y ciudadanos
# cuya cuenta fue bloqueada por intentos fallidos de ingreso
from solicitudes.extra import validar_lista_vacia


# Función que imprime la tabla de bloqueados con el total encontrado
# Si no hay ninguno muestra un mensaje informativo y devuelve False
def mostrar_usuarios_bloqueados(bloqueados):
    if validar_lista_vacia(bloqueados, "No hay usuarios bloqueados."):
        return False

    print(f"{'N°':<4} | {'DNI':<9} | {'Nombre':<32} | {'Rol':<11} | {'Área':<40}")
    print("-" * 106)
    for posicion, u in enumerate(bloqueados, 1):
        # Los ciudadanos no tienen área, por eso se muestra un guion
        area = u["area"] if u["area"] is not None else "-"
        print(f"{posicion:<4} | {u['dni']:<9} | {u['nombre'][:32]:<32} | {u['rol']:<11} | {area[:40]:<40}")
    print("-" * 106)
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
