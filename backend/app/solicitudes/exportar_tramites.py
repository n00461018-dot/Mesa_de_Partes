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
ENCABEZADO_REPORTE = {
    "N° Exp.": "numero_expediente",
    "Trámite": "tipo_tramite",
    "Fecha": "fecha_registro",
    "Área": "area",
    "Estado": "estado",
}

ENCABEZADO_BANDEJA = {
    "Código": "numero_expediente",
    "Ciudadano": "ciudadano",
    "Asunto": "asunto",
    "Fecha": "fecha_registro",
    "Estado": "estado",
}

