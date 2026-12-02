import csv
from pathlib import Path
from datetime import datetime
from solicitudes.extra import ROL_ADMIN, ROL_TRABAJADOR

#Se obtiene la ruta del archivo actual y se sube dos niveles (.parent) hasta llegar a app, luego se añade a la ruta la carpeta de documentos
#Para guardar la ruta en donde se exportaran los tramites (app/documentos)
carpeta_documentos = Path(__file__).resolve().parent.parent / "documentos"

#Definimos el separador para el csv
SEPARADOR_CSV = ";"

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

    #Se crea la ruta completa del archivo a exportar
    #El archivo tendra el prefijo + fecha y hora de la exportacion
    #Se incluyen los milisegundos para que dos exportaciones en el mismo segundo no se sobrescriban
    #(%f da microsegundos con 6 dígitos y [:-3] los recorta a milisegundos)
    fecha_hora = datetime.now().strftime("%Y%m%d_%H%M%S_%f")[:-3]
    ruta = carpeta_documentos / f"{prefijo}_{fecha_hora}.csv"

    try:
        #Se crea la carpeta "documentos" en caso sea borrada o no exista
        carpeta_documentos.mkdir(parents=True, exist_ok=True)

        #Se selecciona el encoding utf8 para que al importar a excel se reconozcan las tildes y ñ
        #Se evita que aparezcan lineas vacias al guardar el csv usando newline=""
        with open(ruta, "w", newline="", encoding="utf-8-sig") as archivo:
            escritor = csv.writer(archivo, delimiter=SEPARADOR_CSV)

            #Se completa la primera fila del archivo con los encabezados (las claves del diccionario inicial)
            escritor.writerow(columnas.keys())

            #Se recorre la lista de diccionarios "tramites" para poder procesar cada trámite en el CSV
            for t in tramites:
                #Se crea la lista que tendra los valores de cada fila
                fila = []
                #Se recorren los campos del diccionario de Columnas y se va agregando a la lista "fila"
                for campo in columnas.values():
                    #Si el campo es la fecha de registro se ajusta el formato a uno que sea reconocido por excel
                    if campo == "fecha_registro":
                        fila.append(t[campo].strftime("%Y-%m-%d %H:%M"))
                    else:
                    #Se agregan los demas campos a la lista "fila"
                        fila.append(t[campo])

                #Luego de recorrer los campos se procede a completar la fila del trámite en el CSV 
                escritor.writerow(fila)

    #Si se presenta algun error de Sistema Operativo al crear el csv se informa el error
    except OSError as error:
        print(f"No se pudo crear el archivo: {error}")
        return None

    #Confirmación con la ruta completa y la cantidad de registros exportados
    print(f"\nArchivo exportado en: {ruta}")
    print(f"Registros exportados: {len(tramites)}")
    return ruta

