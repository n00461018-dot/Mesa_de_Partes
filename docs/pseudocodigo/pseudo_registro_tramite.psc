// Pseudocódigo ejecutable en PSeInt del registro de trámite (solicitudes/tramites.py y solicitudes/extra.py)
// Funciona con los perfiles UPN, Flexible y el perfil por defecto de PSeInt.
// La base de datos se simula con arreglos paralelos (ciudadanos, tipos de trámite y expedientes).
// En Python el guardado es una sola transacción (commit o rollback); aquí se simula agregando a los arreglos.

// Devuelve 0 si los arreglos y cadenas empiezan en 0 (como en Python), o 1 si empiezan en 1
SubProceso b <- base_indices
	Definir b Como Entero
	b <- 0
	Si Subcadena("ab", 1, 1) = "a" Entonces
		b <- 1
	FinSi
FinSubProceso

// Devuelve Verdadero si todos los caracteres del texto son dígitos (como isdigit() en Python)
SubProceso solo_numeros <- es_numerico(texto)
	Definir solo_numeros Como Logico
	Definir i, b Como Entero
	Definir c Como Caracter
	solo_numeros <- Longitud(texto) > 0
	b <- base_indices
	// Se usa Mientras porque el rango puede estar vacío (en PSeInt un Para vacío cuenta hacia atrás)
	i <- b
	Mientras i <= Longitud(texto) - 1 + b Hacer
		c <- Subcadena(texto, i, i)
		Si c < "0" O c > "9" Entonces
			solo_numeros <- Falso
		FinSi
		i <- i + 1
	FinMientras
FinSubProceso

// Devuelve Verdadero si el texto contiene el carácter indicado
SubProceso encontrado <- contiene(texto, caracter)
	Definir encontrado Como Logico
	Definir i, b Como Entero
	encontrado <- Falso
	b <- base_indices
	// Se usa Mientras porque el rango puede estar vacío (en PSeInt un Para vacío cuenta hacia atrás)
	i <- b
	Mientras i <= Longitud(texto) - 1 + b Hacer
		Si Subcadena(texto, i, i) = caracter Entonces
			encontrado <- Verdadero
		FinSi
		i <- i + 1
	FinMientras
FinSubProceso

// Devuelve Verdadero si el texto termina con el sufijo (como endswith() en Python)
SubProceso termina <- termina_con(texto, sufijo)
	Definir termina Como Logico
	Definir b Como Entero
	b <- base_indices
	termina <- Falso
	Si Longitud(texto) >= Longitud(sufijo) Entonces
		termina <- Subcadena(texto, Longitud(texto) - Longitud(sufijo) + b, Longitud(texto) - 1 + b) = sufijo
	FinSi
FinSubProceso

// Devuelve la posición del último punto del nombre del archivo, o -1 si no tiene
SubProceso pos <- posicion_ultimo_punto(texto)
	Definir pos, i, b Como Entero
	b <- base_indices
	pos <- -1
	// Se usa Mientras porque el rango puede estar vacío (en PSeInt un Para vacío cuenta hacia atrás)
	i <- b
	Mientras i <= Longitud(texto) - 1 + b Hacer
		Si Subcadena(texto, i, i) = "." Entonces
			pos <- i
		FinSi
		i <- i + 1
	FinMientras
FinSubProceso

// validar_dni (extra.py): devuelve el mensaje de error o "" si el DNI es válido
SubProceso error <- validar_dni(dni)
	Definir error Como Caracter
	error <- ""
	Si No (es_numerico(dni) Y Longitud(dni) = 8) Entonces
		error <- "El DNI debe tener 8 dígitos numéricos."
	FinSi
FinSubProceso

// validar_asunto (extra.py): el asunto debe tener entre 10 y 300 caracteres
SubProceso error <- validar_asunto(asunto)
	Definir error Como Caracter
	error <- ""
	Si Longitud(asunto) < 10 Entonces
		error <- "El asunto debe tener al menos 10 caracteres."
	SiNo
		Si Longitud(asunto) > 300 Entonces
			error <- "El asunto no puede superar 300 caracteres."
		FinSi
	FinSi
FinSubProceso

// validar_nombre_archivo (extra.py): devuelve el mensaje de error o "" si el adjunto es válido
SubProceso error <- validar_nombre_archivo(adjunto, registrados, n_registrados)
	Definir error, nombre_lower, archivo Como Caracter
	Definir punto, i, b Como Entero
	b <- base_indices
	error <- ""
	nombre_lower <- Minusculas(adjunto)
	Si Longitud(adjunto) > 150 Entonces
		error <- "El nombre no puede superar 150 caracteres."
	SiNo
		Si contiene(adjunto, "/") O contiene(adjunto, "\") Entonces
			error <- "Escriba solo el nombre del archivo, sin carpetas."
		SiNo
			Si No (termina_con(nombre_lower, ".pdf") O termina_con(nombre_lower, ".jpg") O termina_con(nombre_lower, ".docx")) Entonces
				error <- "Formato inválido. Use: .pdf, .jpg, .docx."
			SiNo
				// Nombre sin la extensión (rsplit(".", 1)[0] en Python), sin contar los espacios
				punto <- posicion_ultimo_punto(adjunto)
				archivo <- ""
				// Se usa Mientras porque el rango puede estar vacío (en PSeInt un Para vacío cuenta hacia atrás)
				i <- b
				Mientras i <= punto - 1 Hacer
					Si Subcadena(adjunto, i, i) <> " " Entonces
						archivo <- Concatenar(archivo, Subcadena(adjunto, i, i))
					FinSi
					i <- i + 1
				FinMientras
				Si archivo = "" Entonces
					error <- "El nombre del archivo no puede estar vacío."
				SiNo
					// No se puede adjuntar dos veces el mismo archivo (sin importar mayúsculas)
					// Se usa Mientras porque el rango puede estar vacío (en PSeInt un Para vacío cuenta hacia atrás)
					i <- b
					Mientras i <= n_registrados - 1 + b Hacer
						Si Minusculas(registrados[i]) = nombre_lower Entonces
							error <- "Ese archivo ya fue adjuntado."
						FinSi
						i <- i + 1
					FinMientras
				FinSi
			FinSi
		FinSi
	FinSi
FinSubProceso

// extraer_tipo_doc (extra.py): devuelve la extensión en mayúsculas (PDF, JPG o DOCX)
SubProceso tipo <- extraer_tipo_doc(archivo)
	Definir tipo Como Caracter
	Definir b Como Entero
	b <- base_indices
	tipo <- Mayusculas(Subcadena(archivo, posicion_ultimo_punto(archivo) + 1, Longitud(archivo) - 1 + b))
FinSubProceso

// buscar_ciudadano_por_dni (consultas_bd.py): devuelve la posición del ciudadano o -1 si no existe
SubProceso pos <- buscar_ciudadano_por_dni(dni, dnis, total)
	Definir pos, i, b Como Entero
	b <- base_indices
	pos <- -1
	Para i <- b Hasta total - 1 + b Hacer
		Si dnis[i] = dni Entonces
			pos <- i
		FinSi
	FinPara
FinSubProceso

// reg_tramite_solicitante: el ciudadano registra a su nombre; el personal digita el DNI del solicitante
// Devuelve la posición del ciudadano o -1 si se cancela con Enter
SubProceso pos <- reg_tramite_solicitante(rol, dni_usuario, dnis, total)
	Definir pos Como Entero
	Definir dni, error Como Caracter
	Definir seguir Como Logico
	Escribir "=== REGISTRAR TRÁMITE - SOLICITANTE ==="
	Si rol = "Ciudadano" Entonces
		pos <- buscar_ciudadano_por_dni(dni_usuario, dnis, total)
	SiNo
		pos <- -1
		seguir <- Verdadero
		Mientras seguir Hacer
			Escribir "Ingresar el DNI del ciudadano solicitante (Enter para cancelar): "
			Leer dni
			Si dni = "" Entonces
				seguir <- Falso
			SiNo
				error <- validar_dni(dni)
				Si error <> "" Entonces
					Escribir "Error: ", error
				SiNo
					pos <- buscar_ciudadano_por_dni(dni, dnis, total)
					Si pos = -1 Entonces
						Escribir "Error: No existe un ciudadano registrado con ese DNI."
					SiNo
						seguir <- Falso
					FinSi
				FinSi
			FinSi
		FinMientras
	FinSi
FinSubProceso

// reg_tramite_tipo: muestra los tipos de trámite y devuelve la posición elegida, o -1 si se cancela con 0
SubProceso pos <- reg_tramite_tipo(tipos, total)
	Definir pos, i, b, num Como Entero
	Definir eleccion Como Caracter
	Definir seguir Como Logico
	b <- base_indices
	Escribir "=== REGISTRAR TRÁMITE - TIPO DE TRÁMITE ==="
	Para i <- b Hasta total - 1 + b Hacer
		Escribir i - b + 1, ". ", tipos[i]
	FinPara
	Escribir " 0. Cancelar"
	pos <- -1
	seguir <- Verdadero
	Mientras seguir Hacer
		Escribir "Seleccione el tipo de trámite: "
		Leer eleccion
		Si eleccion = "0" Entonces
			seguir <- Falso
		SiNo
			Si es_numerico(eleccion) Entonces
				num <- ConvertirANumero(eleccion)
				Si num >= 1 Y num <= total Entonces
					// Se resta 1 porque la lista se muestra desde 1
					pos <- num - 1 + b
					seguir <- Falso
				SiNo
					Escribir "Opción no válida."
				FinSi
			SiNo
				Escribir "Opción no válida."
			FinSi
		FinSi
	FinMientras
FinSubProceso

// reg_tramite_asunto: pide el asunto hasta que sea válido; devuelve "" si se cancela con 0
SubProceso asunto <- reg_tramite_asunto(nombre_tipo)
	Definir asunto, error Como Caracter
	Definir seguir Como Logico
	Escribir "=== REGISTRAR TRÁMITE - ASUNTO ==="
	Escribir "Trámite seleccionado: ", nombre_tipo
	seguir <- Verdadero
	Mientras seguir Hacer
		Escribir "Ingrese el asunto del trámite (0 para cancelar): "
		Leer asunto
		Si asunto = "0" Entonces
			asunto <- ""
			seguir <- Falso
		SiNo
			error <- validar_asunto(asunto)
			Si error = "" Entonces
				seguir <- Falso
			SiNo
				Escribir "Error: ", error
			FinSi
		FinSi
	FinMientras
FinSubProceso

// reg_tramite_adjuntos: guarda los nombres en el arreglo adjuntos (de 1 a 10)
// Devuelve la cantidad de adjuntos, o -1 si se cancela con 0
SubProceso n <- reg_tramite_adjuntos(adjuntos, max_adjuntos)
	Definir n, b Como Entero
	Definir nombre, error Como Caracter
	Definir seguir Como Logico
	b <- base_indices
	Escribir "=== REGISTRAR TRÁMITE - DOCUMENTOS ADJUNTOS ==="
	Escribir "Adjuntos: Ingrese el nombre del archivo (Ej: dni.pdf)"
	Escribir "Extensiones permitidas: .pdf, .jpg, .docx. Presione Enter para terminar, 0 para cancelar."
	n <- 0
	seguir <- Verdadero
	Mientras seguir Y n < max_adjuntos Hacer
		Escribir "Adjunto N° ", n + 1, ": "
		Leer nombre
		Si nombre = "0" Entonces
			n <- -1
			seguir <- Falso
		SiNo
			Si nombre = "" Entonces
				Si n >= 1 Entonces
					seguir <- Falso
				SiNo
					Escribir "Error: Debe adjuntar al menos 1 documento."
				FinSi
			SiNo
				error <- validar_nombre_archivo(nombre, adjuntos, n)
				Si error <> "" Entonces
					Escribir "Error: ", error
				SiNo
					adjuntos[n + b] <- nombre
					n <- n + 1
				FinSi
			FinSi
		FinSi
	FinMientras
FinSubProceso

// reg_tramite_generar_codigo: año actual + "-" + (último correlativo del año + 1) con 5 dígitos
// En Python: SELECT MAX(numero_expediente) ... WHERE numero_expediente LIKE '2026-%' FOR UPDATE
SubProceso codigo <- reg_tramite_generar_codigo(codigos, total)
	Definir codigo, prefijo, ultimo, numero_texto Como Caracter
	Definir i, b, numero Como Entero
	b <- base_indices
	prefijo <- Concatenar(ConvertirATexto(Trunc(FechaActual() / 10000)), "-")
	ultimo <- ""
	Para i <- b Hasta total - 1 + b Hacer
		Si Subcadena(codigos[i], b, 4 + b) = prefijo Y codigos[i] > ultimo Entonces
			ultimo <- codigos[i]
		FinSi
	FinPara
	Si ultimo = "" Entonces
		numero <- 1
	SiNo
		numero <- ConvertirANumero(Subcadena(ultimo, 5 + b, Longitud(ultimo) - 1 + b)) + 1
	FinSi
	// Se completa con ceros a la izquierda hasta tener 5 dígitos (formato 05d en Python)
	numero_texto <- ConvertirATexto(numero)
	Mientras Longitud(numero_texto) < 5 Hacer
		numero_texto <- Concatenar("0", numero_texto)
	FinMientras
	codigo <- Concatenar(prefijo, numero_texto)
FinSubProceso

// registrar_tramite: une todos los pasos del registro
Algoritmo Registrar_Tramite
	Definir dnis, nombres, correos, tipos, codigos, adjuntos, rol, dni_usuario, opcion Como Caracter
	Definir asunto, confirmacion, observacion, codigo Como Caracter
	Definir total_ciud, total_tipos, total_exp, n_adj, pos_ciud, pos_tipo, i, b Como Entero
	b <- base_indices
	total_ciud <- 3
	total_tipos <- 27
	total_exp <- 3
	Dimension dnis[total_ciud], nombres[total_ciud], correos[total_ciud], tipos[total_tipos], codigos[100], adjuntos[10]

	// Tabla ciudadano (datos reales de la BD)
	dnis[b] <- "71714684"; nombres[b] <- "Rosa María León Cruz"; correos[b] <- "rleon@gmail.com"
	dnis[b + 1] <- "75862418"; nombres[b + 1] <- "Luis Alberto Yupanqui Espinoza"; correos[b + 1] <- "lyupanqui@hotmail.com"
	dnis[b + 2] <- "46471298"; nombres[b + 2] <- "Silvia Ríos Poma"; correos[b + 2] <- "srios@hotmail.com"
	// Tabla tipo_tramite (los 27 tipos de la BD)
	tipos[b] <- "Reimpresión de declaración jurada HR o PU"
	tipos[b + 1] <- "Inscripción (alta) de predio por incorporación, compraventa u otras modalidades"
	tipos[b + 2] <- "Descargo (baja) de predio por venta, transferencia, demolición u otras causales"
	tipos[b + 3] <- "Declaración jurada de actualización o rectificación de datos del impuesto predial"
	tipos[b + 4] <- "Deducción de la base imponible del impuesto predial (pensionistas / adultos mayores)"
	tipos[b + 5] <- "Constancia de contribuyente (impuesto predial)"
	tipos[b + 6] <- "Recurso de reclamación"
	tipos[b + 7] <- "Solicitud de prescripción en materia tributaria"
	tipos[b + 8] <- "Licencia de funcionamiento - riesgo bajo (con ITSE posterior)"
	tipos[b + 9] <- "Licencia de funcionamiento - riesgo medio (con ITSE posterior)"
	tipos[b + 10] <- "Licencia de funcionamiento - riesgo alto (con ITSE previa)"
	tipos[b + 11] <- "Licencia de funcionamiento - riesgo muy alto (con ITSE previa)"
	tipos[b + 12] <- "Autorización de elemento de publicidad exterior en bienes de dominio privado"
	tipos[b + 13] <- "Separación convencional"
	tipos[b + 14] <- "Divorcio ulterior"
	tipos[b + 15] <- "Reconocimiento y registro de organizaciones sociales del distrito"
	tipos[b + 16] <- "Licencia provisional de funcionamiento para bodegas"
	tipos[b + 17] <- "Transferencia de licencia de funcionamiento o cambio de denominación o nombre comercial"
	tipos[b + 18] <- "Cese de actividades"
	tipos[b + 19] <- "ITSE posterior al inicio de actividades - riesgo bajo"
	tipos[b + 20] <- "Renovación del certificado de ITSE - riesgo bajo"
	tipos[b + 21] <- "Asignación de numeración municipal"
	tipos[b + 22] <- "Certificado de parámetros urbanísticos y edificatorios"
	tipos[b + 23] <- "Constancia de no adeudo tributario (impuesto predial y arbitrios municipales)"
	tipos[b + 24] <- "Fraccionamiento de deudas tributarias"
	tipos[b + 25] <- "Acceso a la información pública"
	tipos[b + 26] <- "Matrimonio civil"
	// Últimos expedientes de la tabla expediente
	codigos[b] <- "2026-00098"; codigos[b + 1] <- "2026-00099"; codigos[b + 2] <- "2026-00100"

	// Usuario que inició sesión (en Python llega desde pantalla_login)
	Escribir "Usuario que registra: 1 = Ciudadano (Rosa María León Cruz), 2 = Personal de mesa de partes"
	Leer opcion
	Si opcion = "1" Entonces
		rol <- "Ciudadano"
		dni_usuario <- "71714684"
	SiNo
		rol <- "Trabajador"
		dni_usuario <- ""
	FinSi

	pos_ciud <- reg_tramite_solicitante(rol, dni_usuario, dnis, total_ciud)
	Si pos_ciud = -1 Entonces
		Escribir "Operación cancelada."
	SiNo
		Escribir "Solicitante: ", nombres[pos_ciud]
		pos_tipo <- reg_tramite_tipo(tipos, total_tipos)
		Si pos_tipo = -1 Entonces
			Escribir "Operación cancelada."
		SiNo
			asunto <- reg_tramite_asunto(tipos[pos_tipo])
			Si asunto = "" Entonces
				Escribir "Operación cancelada."
			SiNo
				n_adj <- reg_tramite_adjuntos(adjuntos, 10)
				Si n_adj = -1 Entonces
					Escribir "Operación cancelada."
				SiNo
					Escribir "=== RESUMEN DEL TRÁMITE ==="
					Escribir "Solicitante : ", nombres[pos_ciud]
					Escribir "Correo      : ", correos[pos_ciud]
					Escribir "Tipo        : ", tipos[pos_tipo]
					Escribir "Estado      : Registrado"
					Escribir "Asunto      : ", asunto
					Para i <- b Hasta n_adj - 1 + b Hacer
						Escribir "Adjunto     : ", adjuntos[i]
					FinPara
					Escribir "Total adjuntos: ", n_adj, " documento(s)"
					Escribir "¿Confirmar registro? (S/N): "
					Leer confirmacion
					Si Mayusculas(confirmacion) = "S" Entonces
						Si rol = "Ciudadano" Entonces
							observacion <- "Trámite registrado por el ciudadano"
						SiNo
							observacion <- "Trámite registrado por el personal de mesa de partes"
						FinSi
						// reg_tramite_guardar_bd: en Python todo va en una transacción (commit o rollback)
						codigo <- reg_tramite_generar_codigo(codigos, total_exp)
						codigos[total_exp + b] <- codigo
						total_exp <- total_exp + 1
						Escribir "Guardado en expediente: ", codigo, " | Registrado | área: Mesa de Partes"
						Para i <- b Hasta n_adj - 1 + b Hacer
							Escribir "Guardado en documento: ", adjuntos[i], " (", extraer_tipo_doc(adjuntos[i]), ")"
						FinPara
						Escribir "Guardado en seguimiento: Registrado - ", observacion
						Escribir "Guardado en notificacion: para ", correos[pos_ciud]
						Escribir "[OK] Trámite registrado. Número de expediente: ", codigo
						// enviar_copia_tramite_correo (notificacion.py)
						Escribir "[OK] ¡Aviso! Se ha enviado una copia de respaldo a su correo: ", correos[pos_ciud]
					SiNo
						Escribir "Operación cancelada."
					FinSi
				FinSi
			FinSi
		FinSi
	FinSi
FinAlgoritmo
