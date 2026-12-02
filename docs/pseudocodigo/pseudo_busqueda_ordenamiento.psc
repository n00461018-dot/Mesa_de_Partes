// Pseudocódigo ejecutable en PSeInt de la búsqueda de trámites del área (solicitudes/buscar_tramites.py)
// y del ordenamiento burbuja de los reportes (rep_ordenar_burbuja en solicitudes/reportes.py)
// Funciona con los perfiles UPN, Flexible y el perfil por defecto de PSeInt.
// La tabla expediente se simula con arreglos paralelos (datos reales de la BD, áreas 2 y 7).
// En Python la consulta ordena con ORDER BY fecha_registro DESC; aquí se ordena con el mismo burbuja de los reportes.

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
	i <- b
	Mientras i <= Longitud(texto) - 1 + b Hacer
		c <- Subcadena(texto, i, i)
		Si c < "0" O c > "9" Entonces
			solo_numeros <- Falso
		FinSi
		i <- i + 1
	FinMientras
FinSubProceso

// Devuelve Verdadero si buscado aparece dentro de texto, sin importar mayúsculas (LIKE '%valor%' en MySQL)
SubProceso aparece <- contiene_texto(texto, buscado)
	Definir aparece Como Logico
	Definir t, s Como Caracter
	Definir i, b Como Entero
	b <- base_indices
	t <- Minusculas(texto)
	s <- Minusculas(buscado)
	aparece <- Falso
	i <- b
	Mientras i <= Longitud(t) - Longitud(s) + b Hacer
		Si Subcadena(t, i, i + Longitud(s) - 1) = s Entonces
			aparece <- Verdadero
		FinSi
		i <- i + 1
	FinMientras
FinSubProceso

// Nombre del criterio según la opción del submenú (como el diccionario etiquetas de Python)
SubProceso criterio <- nombre_criterio(num_opcion)
	Definir criterio Como Caracter
	Si num_opcion = 1 Entonces
		criterio <- "código"
	SiNo
		Si num_opcion = 2 Entonces
			criterio <- "asunto"
		SiNo
			Si num_opcion = 3 Entonces
				criterio <- "dni"
			SiNo
				criterio <- "correo"
			FinSi
		FinSi
	FinSi
FinSubProceso

// capturar_valor_busqueda: pide el valor hasta que no esté vacío; si es DNI, valida 8 dígitos
SubProceso valor <- capturar_valor_busqueda(num_opcion)
	Definir valor Como Caracter
	Definir seguir Como Logico
	seguir <- Verdadero
	Mientras seguir Hacer
		Si num_opcion = 1 Entonces
			Escribir "Ingrese el código de expediente (exacto o parcial): "
		SiNo
			Si num_opcion = 2 Entonces
				Escribir "Ingrese el asunto o palabra clave: "
			SiNo
				Si num_opcion = 3 Entonces
					Escribir "Ingrese el DNI del ciudadano (8 dígitos): "
				SiNo
					Escribir "Ingrese el correo del ciudadano: "
				FinSi
			FinSi
		FinSi
		Leer valor
		Si valor = "" Entonces
			Escribir "Aviso: El campo de búsqueda no puede estar vacío."
		SiNo
			Si num_opcion = 3 Y No (es_numerico(valor) Y Longitud(valor) = 8) Entonces
				Escribir "Aviso: El DNI debe tener 8 dígitos numéricos."
			SiNo
				seguir <- Falso
			FinSi
		FinSi
	FinMientras
FinSubProceso

// consultar_tramites_por_criterio: guarda en resultados las posiciones de los expedientes del área del
// trabajador que cumplen el criterio, y devuelve cuántos encontró
SubProceso n <- consultar_tramites_por_criterio(id_area, num_opcion, valor, areas_id, codigos, asuntos, dnis, correos, total, resultados)
	Definir n, i, b Como Entero
	Definir cumple Como Logico
	b <- base_indices
	n <- 0
	Para i <- b Hasta total - 1 + b Hacer
		// Filtro obligatorio: solo expedientes del área del trabajador
		Si areas_id[i] = id_area Entonces
			Si num_opcion = 1 Entonces
				cumple <- contiene_texto(codigos[i], valor)
			SiNo
				Si num_opcion = 2 Entonces
					cumple <- contiene_texto(asuntos[i], valor)
				SiNo
					Si num_opcion = 3 Entonces
						cumple <- dnis[i] = valor
					SiNo
						cumple <- contiene_texto(correos[i], valor)
					FinSi
				FinSi
			FinSi
			Si cumple Entonces
				resultados[n + b] <- i
				n <- n + 1
			FinSi
		FinSi
	FinPara
FinSubProceso

// rep_ordenar_burbuja (reportes.py): ordenamiento burbuja con parada temprana
// Ordena las posiciones de la lista según el campo (fecha_registro o area), ascendente o descendente
SubProceso rep_ordenar_burbuja(lista, n, fechas, areas_nombre, campo, descendente)
	Definir i, j, b, aux Como Entero
	Definir actual, siguiente Como Caracter
	Definir cambio Como Logico
	b <- base_indices
	i <- 0
	cambio <- Verdadero
	// Si en un recorrido no hubo cambios, la lista ya está ordenada y se termina antes (break en Python)
	Mientras i < n - 1 Y cambio Hacer
		cambio <- Falso
		Para j <- b Hasta n - 2 - i + b Hacer
			Si campo = "fecha_registro" Entonces
				actual <- fechas[lista[j]]
				siguiente <- fechas[lista[j + 1]]
			SiNo
				actual <- areas_nombre[lista[j]]
				siguiente <- areas_nombre[lista[j + 1]]
			FinSi
			// Se evalúa (actual > siguiente) para orden ascendente y (actual < siguiente) para descendente
			Si (actual > siguiente Y No descendente) O (actual < siguiente Y descendente) Entonces
				aux <- lista[j]
				lista[j] <- lista[j + 1]
				lista[j + 1] <- aux
				cambio <- Verdadero
			FinSi
		FinPara
		i <- i + 1
	FinMientras
FinSubProceso

// rep_mostrar_tabla (reportes.py): muestra los trámites con su tipo, fecha, área y estado
SubProceso rep_mostrar_tabla(lista, n, codigos, tipos, fechas, areas_nombre, estados)
	Definir i, b Como Entero
	b <- base_indices
	Escribir "N° Exp.    | Trámite | Fecha | Área | Estado"
	Para i <- b Hasta n - 1 + b Hacer
		Escribir codigos[lista[i]], " | ", tipos[lista[i]], " | ", fechas[lista[i]], " | ", areas_nombre[lista[i]], " | ", estados[lista[i]]
	FinPara
	Escribir "Total de trámites: ", n
FinSubProceso

// buscar_tramites_area: submenú de búsqueda, exclusivo para trabajadores con área asignada
Algoritmo Buscar_Tramites_Area
	Definir codigos, tipos, dnis, correos, asuntos, fechas, estados, areas_nombre, rol, eleccion, valor Como Caracter
	Definir areas_id, resultados, total, id_area, num_opcion, n, b Como Entero
	Definir seguir Como Logico
	b <- base_indices
	total <- 12
	Dimension codigos[total], tipos[total], dnis[total], correos[total], asuntos[total], fechas[total], estados[total], areas_nombre[total], areas_id[total], resultados[total]
	codigos[b] <- "2026-00002"; tipos[b] <- "Licencia de funcionamiento - riesgo medio"; dnis[b] <- "48014546"; correos[b] <- "ptapia@outlook.com"; asuntos[b] <- "Licencia de funcionamiento riesgo medio para academia en Av. Lurigancho 219"; fechas[b] <- "2026-08-04 10:21"; estados[b] <- "Atendido"; areas_id[b] <- 7
	codigos[b + 1] <- "2026-00003"; tipos[b + 1] <- "Licencia de funcionamiento - riesgo medio"; dnis[b + 1] <- "46471298"; correos[b + 1] <- "srios@hotmail.com"; asuntos[b + 1] <- "Licencia de funcionamiento riesgo medio para academia en Jr. Los Girasoles 2055"; fechas[b + 1] <- "2026-08-04 14:20"; estados[b + 1] <- "Atendido"; areas_id[b + 1] <- 7
	codigos[b + 2] <- "2026-00005"; tipos[b + 2] <- "Declaración jurada de actualización de datos"; dnis[b + 2] <- "59956963"; correos[b + 2] <- "lccori@gmail.com"; asuntos[b + 2] <- "Rectificación de datos de la declaración jurada del predio en Av. Canto Grande 2616"; fechas[b + 2] <- "2026-08-12 09:31"; estados[b + 2] <- "Atendido"; areas_id[b + 2] <- 2
	codigos[b + 3] <- "2026-00006"; tipos[b + 3] <- "Declaración jurada de actualización de datos"; dnis[b + 3] <- "73721723"; correos[b + 3] <- "grios@outlook.com"; asuntos[b + 3] <- "Rectificación de datos de la declaración jurada del predio en Jr. Los Pinos 1481"; fechas[b + 3] <- "2026-08-18 12:04"; estados[b + 3] <- "Atendido"; areas_id[b + 3] <- 2
	codigos[b + 4] <- "2026-00007"; tipos[b + 4] <- "Licencia de funcionamiento - riesgo medio"; dnis[b + 4] <- "40856092"; correos[b + 4] <- "jvargas@gmail.com"; asuntos[b + 4] <- "Licencia de funcionamiento riesgo medio para academia en Av. Santa Rosa 2968"; fechas[b + 4] <- "2026-08-19 11:27"; estados[b + 4] <- "Atendido"; areas_id[b + 4] <- 7
	codigos[b + 5] <- "2026-00009"; tipos[b + 5] <- "Licencia de funcionamiento - riesgo bajo"; dnis[b + 5] <- "45147732"; correos[b + 5] <- "fpizarro@outlook.com"; asuntos[b + 5] <- "Licencia de funcionamiento riesgo bajo para oficina administrativa"; fechas[b + 5] <- "2026-08-20 12:02"; estados[b + 5] <- "Atendido"; areas_id[b + 5] <- 7
	codigos[b + 6] <- "2026-00012"; tipos[b + 6] <- "Licencia de funcionamiento - riesgo muy alto"; dnis[b + 6] <- "44046090"; correos[b + 6] <- "ngonzales@outlook.com"; asuntos[b + 6] <- "Licencia de funcionamiento riesgo muy alto para clínica en Av. Malecón Checa 758"; fechas[b + 6] <- "2026-08-27 14:13"; estados[b + 6] <- "Atendido"; areas_id[b + 6] <- 7
	codigos[b + 7] <- "2026-00013"; tipos[b + 7] <- "Licencia de funcionamiento - riesgo medio"; dnis[b + 7] <- "48014546"; correos[b + 7] <- "ptapia@outlook.com"; asuntos[b + 7] <- "Licencia de funcionamiento riesgo medio para academia en Av. Malecón Checa 2832"; fechas[b + 7] <- "2026-08-31 15:15"; estados[b + 7] <- "Atendido"; areas_id[b + 7] <- 7
	codigos[b + 8] <- "2026-00015"; tipos[b + 8] <- "Licencia de funcionamiento - riesgo bajo"; dnis[b + 8] <- "71741948"; correos[b + 8] <- "salarcon@hotmail.com"; asuntos[b + 8] <- "Licencia de funcionamiento riesgo bajo para oficina administrativa en Jr. Los Jazmines 396"; fechas[b + 8] <- "2026-09-01 14:23"; estados[b + 8] <- "Atendido"; areas_id[b + 8] <- 7
	codigos[b + 9] <- "2026-00016"; tipos[b + 9] <- "Constancia de contribuyente"; dnis[b + 9] <- "48014546"; correos[b + 9] <- "ptapia@outlook.com"; asuntos[b + 9] <- "Solicito constancia de contribuyente del impuesto predial, predio en Av. Malecón Checa 3462"; fechas[b + 9] <- "2026-09-09 09:13"; estados[b + 9] <- "Atendido"; areas_id[b + 9] <- 2
	codigos[b + 10] <- "2026-00019"; tipos[b + 10] <- "Constancia de no adeudo tributario"; dnis[b + 10] <- "53480941"; correos[b + 10] <- "mleon@outlook.com"; asuntos[b + 10] <- "Constancia de no adeudo tributario del predio en Av. El Sol 1048"; fechas[b + 10] <- "2026-09-11 10:16"; estados[b + 10] <- "En proceso"; areas_id[b + 10] <- 2
	codigos[b + 11] <- "2026-00020"; tipos[b + 11] <- "Constancia de contribuyente"; dnis[b + 11] <- "59989049"; correos[b + 11] <- "ppizarro@gmail.com"; asuntos[b + 11] <- "Constancia de contribuyente para trámite bancario, predio en Av. Lurigancho 868"; fechas[b + 11] <- "2026-09-11 13:27"; estados[b + 11] <- "Atendido"; areas_id[b + 11] <- 2
	Para n <- b Hasta total - 1 + b Hacer
		Si areas_id[n] = 2 Entonces
			areas_nombre[n] <- "Subgerencia de Registro, Orientación y Fiscalización Tributaria"
		SiNo
			areas_nombre[n] <- "Subgerencia de Promoción y Formalización Empresarial"
		FinSi
	FinPara

	// Usuario que inició sesión (en Python llega desde pantalla_login): Jorge Luis Salazar Quispe, área 2
	rol <- "Trabajador"
	id_area <- 2

	Si rol <> "Trabajador" O id_area = 0 Entonces
		Escribir "Acceso denegado. Esta opción es exclusiva para trabajadores con área asignada."
	SiNo
		seguir <- Verdadero
		Mientras seguir Hacer
			Escribir "=== BUSCAR TRÁMITES DE MI ÁREA ==="
			Escribir "Área: Subgerencia de Registro, Orientación y Fiscalización Tributaria"
			Escribir " 1. Buscar por código de expediente"
			Escribir " 2. Buscar por asunto"
			Escribir " 3. Buscar por DNI del ciudadano"
			Escribir " 4. Buscar por correo del ciudadano"
			Escribir " 5. Volver al menú"
			Escribir "Seleccione una opción: "
			Leer eleccion
			Si No es_numerico(eleccion) Entonces
				Escribir "Opción no válida."
			SiNo
				num_opcion <- ConvertirANumero(eleccion)
				Si num_opcion < 1 O num_opcion > 5 Entonces
					Escribir "Opción no válida."
				SiNo
					Si num_opcion = 5 Entonces
						seguir <- Falso
					SiNo
						valor <- capturar_valor_busqueda(num_opcion)
						n <- consultar_tramites_por_criterio(id_area, num_opcion, valor, areas_id, codigos, asuntos, dnis, correos, total, resultados)
						// manejar_sin_resultados: aviso cuando la búsqueda no devuelve trámites
						Si n = 0 Entonces
							Escribir "Aviso: No se encontraron trámites en tu área con ", nombre_criterio(num_opcion), ": ", valor, "."
						SiNo
							rep_ordenar_burbuja(resultados, n, fechas, areas_nombre, "fecha_registro", Verdadero)
							Escribir "=== RESULTADOS DE BÚSQUEDA ==="
							Escribir "Criterio: ", nombre_criterio(num_opcion), " | Búsqueda: ", valor, " | Orden: Fecha (más reciente primero)"
							rep_mostrar_tabla(resultados, n, codigos, tipos, fechas, areas_nombre, estados)
						FinSi
					FinSi
				FinSi
			FinSi
		FinMientras
	FinSi
FinAlgoritmo
