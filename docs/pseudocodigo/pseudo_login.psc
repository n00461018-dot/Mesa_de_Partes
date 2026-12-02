// Pseudocódigo ejecutable en PSeInt del inicio de sesión (auth/login.py y main.py)
// Funciona con cualquier perfil de PSeInt: base_indices() detecta si los arreglos empiezan en 0 o en 1.
// La base de datos se simula con arreglos paralelos: cada posición es una cuenta de la tabla usuario.
// Como en el sistema, el contador de intentos y el bloqueo se guardan por cuenta, así que no se
// reinician al volver al menú principal.
// Cuentas de prueba (las mismas de la BD): 10000001 / 1234 (Administrador),
// 20000002 / 1234 (Trabajador) y 71714684 o rleon@gmail.com / ciud123 (Ciudadano).

// Devuelve 0 si los arreglos y cadenas empiezan en 0 (como en Python), o 1 si empiezan en 1
SubProceso b <- base_indices
	Definir b Como Entero
	b <- 0
	Si Subcadena("ab", 1, 1) = "a" Entonces
		b <- 1
	FinSi
FinSubProceso

// Devuelve Verdadero si el texto contiene el carácter indicado
SubProceso encontrado <- contiene(texto, caracter)
	Definir encontrado Como Logico
	Definir i, b Como Entero
	encontrado <- Falso
	b <- base_indices()
	// Se usa Mientras porque el rango puede estar vacío (en PSeInt un Para vacío cuenta hacia atrás)
	i <- b
	Mientras i <= Longitud(texto) - 1 + b Hacer
		Si Subcadena(texto, i, i) = caracter Entonces
			encontrado <- Verdadero
		FinSi
		i <- i + 1
	FinMientras
FinSubProceso

// Devuelve Verdadero si todos los caracteres del texto son dígitos (como isdigit() en Python)
SubProceso solo_numeros <- es_numerico(texto)
	Definir solo_numeros Como Logico
	Definir i, b Como Entero
	Definir c Como Caracter
	solo_numeros <- Longitud(texto) > 0
	b <- base_indices()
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

// validar_formato_entrada: revisa el formato antes de consultar la BD (no gasta intentos)
SubProceso valido <- validar_formato_entrada(identificador, clave)
	Definir valido, es_dni, es_correo Como Logico
	valido <- Verdadero
	Si identificador = "" O clave = "" Entonces
		Escribir "[!] Error: No puede dejar el usuario o la contraseña en blanco."
		valido <- Falso
	SiNo
		// En la BD el DNI tiene 8 dígitos numéricos
		es_dni <- es_numerico(identificador) Y Longitud(identificador) = 8
		// El correo debe tener @, un punto, no tener espacios y tener 6 caracteres o más
		es_correo <- contiene(identificador, "@") Y contiene(identificador, ".") Y No contiene(identificador, " ") Y Longitud(identificador) >= 6
		Si No es_dni Y No es_correo Entonces
			Escribir "[!] Formato inválido: Ingrese un DNI de 8 dígitos o un correo válido."
			valido <- Falso
		FinSi
	FinSi
FinSubProceso

// buscar_usuario_login: devuelve la posición de la cuenta (WHERE dni = ? OR correo = ?) o -1 si no existe
SubProceso pos <- buscar_usuario_login(identificador, dnis, correos, total)
	Definir pos, i, b Como Entero
	pos <- -1
	b <- base_indices()
	Para i <- b Hasta total - 1 + b Hacer
		Si dnis[i] = identificador O correos[i] = identificador Entonces
			pos <- i
		FinSi
	FinPara
FinSubProceso

// pantalla_login: devuelve la posición del usuario si ingresa, o -1 si escribe 'salir',
// si la cuenta está bloqueada o si alcanza el límite de intentos (así se vuelve al menú principal)
SubProceso resultado <- pantalla_login(dnis, correos, claves, nombres, intentos, bloqueados, total, limite)
	Definir resultado, pos, restantes Como Entero
	Definir identificador, clave Como Caracter
	Definir continuar Como Logico
	resultado <- -1
	continuar <- Verdadero
	Mientras continuar Hacer
		Escribir "=== ACCESO AL SISTEMA ==="
		Escribir "Máximo de intentos fallidos permitidos: ", limite
		Escribir "Ingrese DNI o correo (o salir): "
		Leer identificador
		Si Minusculas(identificador) = "salir" Entonces
			continuar <- Falso
		SiNo
			Escribir "Contraseña: "
			Leer clave
			Si validar_formato_entrada(identificador, clave) Entonces
				pos <- buscar_usuario_login(identificador, dnis, correos, total)
				Si pos = -1 Entonces
					Escribir "[X] DNI/correo o contraseña incorrectos."
				SiNo
					Si bloqueados[pos] Entonces
						// Una cuenta bloqueada no entra, aunque la contraseña sea correcta
						Escribir "[!] Esta cuenta se encuentra bloqueada. Contacte al administrador."
						continuar <- Falso
					SiNo
						Si claves[pos] <> clave Entonces
							// registrar_intento_fallido: suma el intento y bloquea al llegar al límite
							intentos[pos] <- intentos[pos] + 1
							Escribir "[X] DNI/correo o contraseña incorrectos."
							Si intentos[pos] >= limite Entonces
								bloqueados[pos] <- Verdadero
								Escribir "[!] Ha alcanzado el límite de ", limite, " intentos fallidos. Su cuenta ha sido bloqueada."
								continuar <- Falso
							SiNo
								restantes <- limite - intentos[pos]
								Escribir "Intento ", intentos[pos], " de ", limite, ". Le quedan ", restantes, " intento(s)."
							FinSi
						SiNo
							// reiniciar_intentos: el ingreso correcto deja el contador en cero
							intentos[pos] <- 0
							Escribir "[OK] ¡Bienvenido(a), ", nombres[pos], "!"
							resultado <- pos
							continuar <- Falso
						FinSi
					FinSi
				FinSi
			FinSi
		FinSi
	FinMientras
FinSubProceso

// main: menú principal del sistema
Algoritmo Login_Mesa_De_Partes
	Definir dnis, correos, claves, nombres, roles, opcion Como Caracter
	Definir intentos, total, limite, usuario, b Como Entero
	Definir bloqueados Como Logico
	Definir salir_sistema Como Logico
	b <- base_indices()
	total <- 3
	limite <- 3
	Dimension dnis[total], correos[total], claves[total], nombres[total], roles[total], intentos[total], bloqueados[total]
	dnis[b] <- "10000001"; correos[b] <- "graciela.ruiz@munisjl.gob.pe"; claves[b] <- "1234"; nombres[b] <- "Graciela Lizet Ruiz Ramos"; roles[b] <- "Administrador"
	dnis[b + 1] <- "20000002"; correos[b + 1] <- "jsalazar@munisjl.gob.pe"; claves[b + 1] <- "1234"; nombres[b + 1] <- "Jorge Luis Salazar Quispe"; roles[b + 1] <- "Trabajador"
	dnis[b + 2] <- "71714684"; correos[b + 2] <- "rleon@gmail.com"; claves[b + 2] <- "ciud123"; nombres[b + 2] <- "Rosa María León Cruz"; roles[b + 2] <- "Ciudadano"
	intentos[b] <- 0; intentos[b + 1] <- 0; intentos[b + 2] <- 0
	bloqueados[b] <- Falso; bloqueados[b + 1] <- Falso; bloqueados[b + 2] <- Falso

	salir_sistema <- Falso
	Mientras No salir_sistema Hacer
		Escribir "=== BIENVENIDO AL SISTEMA ==="
		Escribir " 1. Iniciar sesión (DNI o correo)"
		Escribir " 2. Registrarse como nuevo ciudadano"
		Escribir " 3. Salir del sistema"
		Escribir "Seleccione una opción: "
		Leer opcion
		Si opcion = "1" Entonces
			usuario <- pantalla_login(dnis, correos, claves, nombres, intentos, bloqueados, total, limite)
			// Si no hay usuario (salir, cuenta bloqueada o límite alcanzado) se vuelve al menú sin cerrar el sistema
			Si usuario <> -1 Entonces
				Escribir "Abriendo el menú del rol ", roles[usuario], "... (en Python: ejecutar_menu)"
				Escribir "Sesión terminada."
			FinSi
		SiNo
			Si opcion = "2" Entonces
				Escribir "Registro de ciudadano con validación RENIEC (en Python: pantalla_registrar_ciudadano)"
			SiNo
				Si opcion = "3" Entonces
					Escribir "El sistema se ha cerrado correctamente."
					salir_sistema <- Verdadero
				SiNo
					Escribir "Opción no válida."
				FinSi
			FinSi
		FinSi
	FinMientras
	// Solo un administrador puede desbloquear una cuenta (solicitudes/desbloquear_usuarios.py)
FinAlgoritmo
