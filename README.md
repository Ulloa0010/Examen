# Examen
Isaac Ulloa Méndez, Sebastián Rojas Alas, Jennifer Mata Leon, Sebastián Álvarez Chavarria

<img width="532" height="888" alt="image" src="https://github.com/user-attachments/assets/206b42a1-0d6e-452e-993f-1dedc62d168f" />
________________________________________
________________________________________

DECISIONES DE DISEÑO
1. Organización del proyecto en tres capas
Decidimos mantener el proyecto organizado en tres carpetas: `CapaPresentacion`, `CapaLogica` y `CapaDatos`, dentro de un mismo proyecto de Visual Studio. Esto permite separar las responsabilidades sin cambiar la estructura que utilizamos durante las clases.
________________________________________
2. Uso de procedimientos almacenados
Decidimos utilizar procedimientos almacenados para las operaciones de la base de datos. De esta manera, las consultas SQL se mantienen en SQL Server y desde C# se envían los parámetros necesarios. Esto facilita el mantenimiento y evita construir consultas concatenando texto.
________________________________________
3. Protección de las contraseñas mediante hash
Decidimos utilizar PBKDF2 con SHA-256 para proteger las contraseñas de los usuarios. En lugar de guardar las claves directamente, almacenamos un hash con una sal y un número de iteraciones. Así, las contraseñas no quedan almacenadas en texto plano.
________________________________________
4. Uso de Session para separar los datos de cada usuario
Decidimos utilizar las sesiones de ASP.NET para mantener la información del usuario autenticado y el estado temporal de su examen. Esto permite que cada estudiante tenga su propio progreso y evita compartir variables estáticas entre diferentes usuarios.
________________________________________
5. Guardado de las respuestas durante el examen
Decidimos guardar las respuestas seleccionadas en la base de datos conforme el estudiante avanza o retrocede entre las preguntas. Así, si vuelve a una pregunta, puede recuperar su respuesta y modificarla sin acumular puntos repetidamente. Además, cada respuesta queda relacionada con el intento correspondiente.
________________________________________
________________________________________

HALLAZGOS
________________________________________
Problema N.º 1: Inconsistencia entre la base de datos configurada y el script SQL proporcionado
Ubicación: Web.config (cadena de conexión conexion) y basedatos/basedatos.txt.
¿Por qué es un problema?
En el archivo Web.config, la cadena de conexión establece como base de datos Examen. Sin embargo, el script SQL proporcionado crea una base de datos llamada BANCO.
Además, el script solamente crea las tablas cliente y cuentacliente, mientras que el código de autenticación y el funcionamiento del examen requieren estructuras adicionales, como usuarios, preguntas y respuestas.
Esta diferencia impide reconstruir la base de datos necesaria para ejecutar todas las funcionalidades del sistema utilizando únicamente el script entregado.
Solución propuesta:
Desarrollar un nuevo script SQL llamado ExamenDB.sql, que cree la base de datos correspondiente y todas las tablas, relaciones, restricciones y procedimientos almacenados necesarios para el funcionamiento de la plataforma.
________________________________________
Problema N.º 2: Acceso directo a la base de datos desde la capa de presentación
Ubicación: CapaPresentacion/Clientes.aspx.cs, método LlenarGrid().
¿Por qué es un problema?
El método obtiene la cadena de conexión, crea una conexión SQL y ejecuta directamente la consulta SELECT * FROM cliente.
Esto provoca que la capa de presentación tenga responsabilidades relacionadas con el acceso a datos, incumpliendo la separación de responsabilidades esperada en una arquitectura por capas.
Solución propuesta:
Trasladar las operaciones de consulta a las capas correspondientes. La presentación debe solicitar los datos a la capa lógica, y esta debe comunicarse con la capa de datos para ejecutar los procedimientos almacenados.
________________________________________
Problema N.º 3: Uso de variables estáticas para almacenar las preguntas del examen
Ubicación: CapaLogica/Examen_Logica.cs, propiedad preguntasExamen.
¿Por qué es un problema?
La lista de preguntas se declara como estática y se utiliza para almacenar las preguntas obtenidas desde la base de datos.
Cada vez que se ejecuta ObtenerPreguntas(), se agregan nuevos elementos a esa misma lista sin limpiarla previamente.
Esto puede provocar que las preguntas se acumulen cuando se vuelve a cargar el examen, generando duplicados y resultados inesperados.
Solución propuesta:
Utilizar listas independientes para cada ejecución del examen y evitar mantener la colección de preguntas como una variable estática compartida por todos los usuarios.
________________________________________
Problema N.º 4: Estado del examen compartido entre diferentes usuarios
Ubicación: CapaDatos/Cls_Preguntas.cs, CapaDatos/Cls_Respuetas.cs y CapaDatos/cls_usuarios.cs.
¿Por qué es un problema?
El proyecto utiliza propiedades y variables estáticas para almacenar información como el índice de la pregunta, la cantidad de preguntas, los puntos obtenidos, el correo y el nombre del usuario.
Las variables estáticas pertenecen a la clase y no a una instancia individual de cada participante.
En una aplicación web con varios usuarios simultáneos, esto puede provocar que la información de un usuario interfiera con la de otro.
Por ejemplo, dos estudiantes podrían compartir el índice de la pregunta o modificar el mismo contador de puntos.
Solución propuesta:
Utilizar mecanismos de almacenamiento individual por usuario, principalmente Session de ASP.NET para el estado temporal del examen, y almacenar los intentos y respuestas de cada participante en la base de datos.
________________________________________
Problema N.º 5: Error en la navegación al llegar a la última pregunta
Ubicación: CapaPresentacion/Preguntas.aspx.cs, método btnsiguiente_Click().
¿Por qué es un problema?
La condición utilizada para controlar el índice permite que este se incremente incluso cuando se está procesando la última pregunta.
Posteriormente, el código intenta acceder a una posición de la lista que ya no existe, porque el índice alcanza el valor de la cantidad total de preguntas.
La excepción resultante queda oculta por el bloque catch, lo que impide identificar fácilmente el error.
Solución propuesta:
Corregir la lógica de navegación para comprobar si el usuario se encuentra en la última pregunta antes de incrementar el índice. Al finalizar, el sistema debe guardar el intento y mostrar los resultados sin acceder a posiciones inexistentes.
________________________________________
Problema N.º 6: Las respuestas seleccionadas no se conservan correctamente durante la navegación
Ubicación: CapaPresentacion/Preguntas.aspx.cs, métodos btnsiguiente_Click() y btnAnterior_Click().
¿Por qué es un problema?
El código evalúa la respuesta seleccionada y suma puntos cuando es correcta, pero no mantiene un registro individual de la respuesta elegida para cada pregunta.
Por este motivo, al regresar a una pregunta no existe un mecanismo adecuado para recuperar la selección anterior y permitir que el estudiante la modifique.
Además, la puntuación puede incrementarse nuevamente si el estudiante vuelve a procesar una pregunta, lo que puede producir resultados incorrectos.
Solución propuesta:
Almacenar la respuesta seleccionada para cada pregunta, asociándola con el intento y el estudiante correspondiente. Cuando se navegue hacia atrás o hacia adelante, el sistema debe recuperar la selección guardada y permitir modificarla sin duplicar puntos.
________________________________________
Problema N.º 7: Deficiencias en el cálculo de la nota final
Ubicación: CapaDatos/Cls_Respuetas.cs, método CalcularPorcentaje().
¿Por qué es un problema?
El cálculo actual utiliza división entera y puede provocar pérdida de decimales.
Además, si la cantidad de preguntas es cero, se puede producir una división entre cero.
La fórmula también depende de que los puntos acumulados y la cantidad de preguntas representen correctamente la misma escala, condición que no queda garantizada por la implementación actual.
Solución propuesta:
Implementar un cálculo de nota basado en la cantidad de respuestas correctas y el total de preguntas válidas, utilizando operaciones decimales y comprobando que exista al menos una pregunta antes de calcular el resultado.
La nota deberá expresarse en una escala de 0 a 100.
________________________________________
Problema N.º 8: Manejo inadecuado de excepciones
Ubicación: CapaLogica/Usuarios_Logica.cs, CapaLogica/Examen_Logica.cs y CapaPresentacion/Preguntas.aspx.cs.
¿Por qué es un problema?
Se encontraron bloques catch que ocultan las excepciones o devuelven resultados genéricos sin identificar la causa del problema.
Por ejemplo, en Usuarios_Logica.cs, si ocurre un error de conexión con SQL Server, el método devuelve el mismo resultado que cuando las credenciales son incorrectas.
En Preguntas.aspx.cs también existen bloques catch vacíos que impiden conocer los errores producidos durante la navegación.
Esto dificulta el mantenimiento, las pruebas y la identificación de fallos.
Solución propuesta:
Implementar un manejo de excepciones adecuado, registrar los errores técnicos y presentar mensajes comprensibles al usuario sin revelar información interna del sistema.
________________________________________
Problema N.º 9: Falta de protección de las páginas internas mediante sesiones
Ubicación: CapaPresentacion/Inicio.aspx.cs y CapaPresentacion/Menu.aspx.cs.
¿Por qué es un problema?
Las páginas revisadas no comprueban si existe un usuario autenticado antes de mostrar su contenido.
En Inicio.aspx.cs, el método Page_Load() únicamente obtiene el nombre del usuario para mostrarlo en pantalla.
No se encontró una implementación de autenticación mediante Session, ni una comprobación que impida el acceso directo a las páginas internas.
Solución propuesta:
Implementar sesiones ASP.NET para identificar a los usuarios autenticados y proteger las páginas internas. Si un usuario no ha iniciado sesión, debe ser redirigido al formulario de autenticación.
________________________________________
Problema N.º 10: Inconsistencia en el cierre de sesión
Ubicación: CapaPresentacion/Inicio.aspx.cs, método ImageButton1_Click().
¿Por qué es un problema?
El cierre de sesión actual solamente limpia las variables estáticas utilizadas para almacenar el nombre, correo y contraseña del usuario.
No se utiliza Session.Abandon() ni otro mecanismo para invalidar una sesión ASP.NET.
Además, después de ejecutar el cierre de sesión, el sistema redirige a WebForm1.aspx, aunque existe otro formulario de autenticación llamado Login.aspx.
Esto genera una inconsistencia en el flujo de autenticación.
Solución propuesta:
Implementar un único flujo oficial de inicio de sesión y cierre de sesión. El cierre debe invalidar la sesión del usuario y redirigirlo al formulario de autenticación correspondiente.
________________________________________
Problema N.º 11: Existencia de dos formularios de inicio de sesión
Ubicación: Login.aspx, Login.aspx.cs, CapaPresentacion/WebForm1.aspx y CapaPresentacion/WebForm1.aspx.cs.
¿Por qué es un problema?
El proyecto contiene dos formularios diferentes para iniciar sesión.
Ambos utilizan el mismo método Usuarios_Logica.validausuario(), pero presentan diferencias en sus validaciones y rutas de redirección.
Esto genera duplicación de funcionalidades y confusión sobre cuál es el formulario oficial del sistema.
Solución propuesta:
Conservar un único formulario de inicio de sesión y centralizar en él la validación de credenciales, la creación de la sesión y la redirección correspondiente.
________________________________________
Problema N.º 12: Ausencia de módulos administrativos para gestionar los datos del examen
Ubicación: Carpetas CapaPresentacion, CapaLogica y CapaDatos.
¿Por qué es un problema?
Durante la revisión de los archivos disponibles no se encontraron módulos completos para administrar los roles, tipos de empleado, personas, usuarios, preguntas y respuestas.
Las clases y páginas existentes se concentran principalmente en la gestión de clientes y en la presentación de preguntas para realizar el examen.
Por lo tanto, el proyecto no dispone de las funcionalidades administrativas requeridas para gestionar los datos de la plataforma.
Solución propuesta:
Desarrollar los módulos CRUD solicitados para cada entidad, respetando la separación de capas y utilizando procedimientos almacenados y parámetros SQL.
La administración de preguntas y respuestas deberá permitir gestionar ambas entidades de manera relacionada y garantizar que cada pregunta tenga una única respuesta correcta.
________________________________________
Problema N.º 13: Información insuficiente en la pantalla de resultados
Ubicación: CapaPresentacion/Notafinal.aspx y CapaPresentacion/Notafinal.aspx.cs.
¿Por qué es un problema?
La pantalla de resultados únicamente muestra la nota final calculada.
No se encontraron elementos que permitan mostrar si el estudiante aprobó o reprobó, cuántas respuestas fueron correctas o incorrectas, ni cuáles respuestas fueron incorrectas.
Tampoco se observa en el código revisado una operación que guarde el resultado del intento en la base de datos.
Solución propuesta:
Ampliar la pantalla de resultados para presentar la calificación, el estado de aprobación, la cantidad de respuestas correctas e incorrectas y la revisión de las respuestas.
Además, implementar el almacenamiento de los intentos y sus resultados para permitir consultar el historial de cada estudiante y el historial general desde la administración.
________________________________________
Problema N.º 14: Cantidad fija de opciones de respuesta en la interfaz
Ubicación: CapaPresentacion/Preguntas.aspx.
¿Por qué es un problema?
La interfaz contiene únicamente cuatro controles RadioButton definidos manualmente.
Esto limita la cantidad de opciones que puede mostrar cada pregunta y no permite representar dinámicamente preguntas que tengan una cantidad variable de respuestas.
Solución propuesta:
Utilizar un control dinámico, como RadioButtonList, enlazado a los datos obtenidos desde la base de datos. De esta forma, cada pregunta podrá mostrar la cantidad de opciones que tenga registrada.
________________________________________
________________________________________

DECLARACION DEL USO DE LA IA
Se uso la IA principalmente para ayudar a revisar errores durante el proceso, también para apoyar con lo que es la interfaz del diseño de las paginas para que se vieran ordenadas y más que nada bien equilibradas y no tan atractivas. También fue un asistente el cual ayudo en aconsejar una forma más efectiva o que haga lo mismo de manera más corta.
________________________________________
________________________________________

COMO EJECUTAR EL PROYECTO
________________________________________
Requisitos previos
- Visual Studio con soporte para ASP.NET y .NET Framework 4.7.2.
- SQL Server Express.
- SQL Server Management Studio (SSMS).
________________________________________
Pasos para ejecutar
1. Abrir SQL Server Management Studio y conectarse a la instancia de SQL Server correspondiente.
2. Ejecutar el archivo `ExamenDB.sql` para crear la base de datos, sus tablas, relaciones, procedimientos almacenados y datos iniciales.
3. Abrir la solución del proyecto en Visual Studio.
4. Verificar que la cadena de conexión llamada `conexion` en el archivo `Web.config` corresponda a la instancia de SQL Server utilizada y a la base de datos `ExamenDB`.
5. Compilar la solución para comprobar que no existan errores.
6. Ejecutar el proyecto desde Visual Studio utilizando la página de inicio de sesión.


