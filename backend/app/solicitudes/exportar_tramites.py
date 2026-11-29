import csv
from pathlib import Path
from datetime import datetime
from solicitudes.extra import ROL_ADMIN, ROL_TRABAJADOR

#Se obtiene la ruta del archivo actual y se sube dos niveles (.parent) hasta llegar a app, luego se añade a la ruta la carpeta de documentos
#Para guardar la ruta en donde se exportaran los tramites (app/documentos)
carpeta_documentos = Path(__file__).resolve().parent.parent / "documentos"

#Definimos el separador para el csv
SEPARADOR_CSV = ","

#Se crean diccionarios para mantener el encabezado y el campo ordenado en una estructura
COLUMNAS_REPORTE = {
    "N° Exp.": "numero_expediente",
    "Trámite": "tipo_tramite",
    "Fecha": "fecha_registro",
    "Área": "area",
    "Estado": "estado",
}

COLUMNAS_BANDEJA = {
    "Código": "numero_expediente",
    "Ciudadano": "ciudadano",
    "Asunto": "asunto",
    "Fecha": "fecha_registro",
    "Estado": "estado",
}

#Función comun para ambos roles para exportar la lista mostrada en consola
def exportar_tramites(usuario, tramites):

    #Se establece un prefijo para exportar de acuerdo al rol y se asigna el valor de columnas con el diccionario creado
    #En caso no tenga el rol necesario se mostrará el mensaje correspondiente
    if usuario["id_rol"] == ROL_ADMIN:
        columnas, prefijo = COLUMNAS_REPORTE, "reporte_tramites"
    elif usuario["id_rol"] == ROL_TRABAJADOR:
        columnas, prefijo = COLUMNAS_BANDEJA, "bandeja_area"
    else:
        print("No tiene permiso para exportar trámites.")
        return None

    #Si la vista no tiene registros se informa y no se genera el archivo
    if not tramites:
        print("No hay información para exportar.")
        return None