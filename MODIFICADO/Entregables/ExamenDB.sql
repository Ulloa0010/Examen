USE master;
GO

IF DB_ID('ExamenDB') IS NULL
BEGIN
    CREATE DATABASE ExamenDB;
END;
GO

USE ExamenDB;
GO

PRINT 'Base de datos ExamenDB preparada correctamente.';
GO

/* ==========================================
   1. TABLA: ROLES
   ========================================== */

CREATE TABLE Roles
(
    IdRol INT IDENTITY(1,1) PRIMARY KEY,
    Descripcion VARCHAR(50) NOT NULL UNIQUE
);
GO


/* ==========================================
   2. TABLA: TIPO
   ========================================== */

CREATE TABLE Tipo
(
    IdTipo INT IDENTITY(1,1) PRIMARY KEY,
    Descripcion VARCHAR(50) NOT NULL UNIQUE
);
GO


/* ==========================================
   3. TABLA: PERSONA
   ========================================== */

CREATE TABLE Persona
(
    IdPersona INT IDENTITY(1,1) PRIMARY KEY,
    Cedula VARCHAR(20) NOT NULL UNIQUE,
    Nombre VARCHAR(100) NOT NULL,
    Telefono VARCHAR(20) NULL,
    IdTipo INT NOT NULL,

    CONSTRAINT FK_Persona_Tipo
        FOREIGN KEY (IdTipo)
        REFERENCES Tipo(IdTipo)
);
GO

/* ==========================================
   4. TABLA: USUARIO
   ========================================== */

CREATE TABLE Usuario
(
    IdUsuario INT IDENTITY(1,1) PRIMARY KEY,
    IdPersona INT NOT NULL UNIQUE,
    IdRol INT NOT NULL,
    Correo VARCHAR(150) NOT NULL UNIQUE,
    ClaveHash VARCHAR(255) NOT NULL,
    Activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Usuario_Persona
        FOREIGN KEY (IdPersona)
        REFERENCES Persona(IdPersona),

    CONSTRAINT FK_Usuario_Roles
        FOREIGN KEY (IdRol)
        REFERENCES Roles(IdRol)
);
GO


/* ==========================================
   5. TABLA: PREGUNTA
   ========================================== */

CREATE TABLE Pregunta
(
    IdPregunta INT IDENTITY(1,1) PRIMARY KEY,
    Descripcion VARCHAR(500) NOT NULL,
    Activa BIT NOT NULL DEFAULT 1
);
GO

/* ==========================================
   6. TABLA: RESPUESTA
   ========================================== */

CREATE TABLE Respuesta
(
    IdRespuesta INT IDENTITY(1,1) PRIMARY KEY,
    IdPregunta INT NOT NULL,
    Descripcion VARCHAR(500) NOT NULL,
    Correcta BIT NOT NULL,
    Activa BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Respuesta_Pregunta
        FOREIGN KEY (IdPregunta)
        REFERENCES Pregunta(IdPregunta),

    CONSTRAINT UQ_Respuesta_Pregunta
        UNIQUE (IdPregunta, IdRespuesta)
);
GO

/* Una pregunta no puede tener más de una respuesta correcta */

CREATE UNIQUE INDEX UX_Respuesta_Correcta
ON Respuesta(IdPregunta)
WHERE Correcta = 1;
GO

/* ==========================================
   7. TABLA: EXAMEN
   ========================================== */

CREATE TABLE Examen
(
    IdExamen INT IDENTITY(1,1) PRIMARY KEY,
    IdUsuario INT NOT NULL,
    FechaInicio DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    FechaFinalizacion DATETIME2 NULL,
    Nota DECIMAL(5,2) NULL,
    Estado VARCHAR(20) NOT NULL DEFAULT 'En curso',

    CONSTRAINT FK_Examen_Usuario
        FOREIGN KEY (IdUsuario)
        REFERENCES Usuario(IdUsuario),

    CONSTRAINT CK_Examen_Nota
        CHECK (Nota IS NULL OR (Nota >= 0 AND Nota <= 100)),

    CONSTRAINT CK_Examen_Estado
        CHECK (Estado IN ('En curso', 'Finalizado')),

    CONSTRAINT CK_Examen_Fechas
    CHECK (
        FechaFinalizacion IS NULL
        OR FechaFinalizacion >= FechaInicio
    ),

CONSTRAINT CK_Examen_Consistencia
    CHECK (
        (Estado = 'En curso'
            AND FechaFinalizacion IS NULL
            AND Nota IS NULL)
        OR
        (Estado = 'Finalizado'
            AND FechaFinalizacion IS NOT NULL
            AND Nota IS NOT NULL)
    )
);
GO

USE ExamenDB;
GO

/* Un estudiante solo puede tener un examen pendiente */

CREATE UNIQUE INDEX UX_Examen_UnicoEnCurso
ON Examen(IdUsuario)
WHERE Estado = 'En curso';
GO

/* ==========================================
   8. TABLA: DETALLEEXAMEN
   ========================================== */

CREATE TABLE DetalleExamen
(
    IdDetalle INT IDENTITY(1,1) PRIMARY KEY,
    IdExamen INT NOT NULL,
    IdPregunta INT NOT NULL,
    IdRespuesta INT NULL,
    EsCorrecta BIT NULL,
    FechaRespuesta DATETIME2 NULL,

    CONSTRAINT FK_DetalleExamen_Examen
        FOREIGN KEY (IdExamen)
        REFERENCES Examen(IdExamen),

    CONSTRAINT FK_DetalleExamen_Pregunta
        FOREIGN KEY (IdPregunta)
        REFERENCES Pregunta(IdPregunta),

    CONSTRAINT FK_DetalleExamen_Respuesta
        FOREIGN KEY (IdPregunta, IdRespuesta)
        REFERENCES Respuesta(IdPregunta, IdRespuesta),

    CONSTRAINT UQ_DetalleExamen_Pregunta
        UNIQUE (IdExamen, IdPregunta),

    CONSTRAINT CK_DetalleExamen_Respuesta
        CHECK (
            (IdRespuesta IS NULL
                AND EsCorrecta IS NULL
                AND FechaRespuesta IS NULL)
            OR
            (IdRespuesta IS NOT NULL
                AND EsCorrecta IS NOT NULL
                AND FechaRespuesta IS NOT NULL)
        )
);
GO

USE ExamenDB;
GO

/* ==========================================
   PROCEDIMIENTOS DE ROLES
   ========================================== */

-- 1. Listar roles
CREATE OR ALTER PROCEDURE usp_Roles_Listar
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdRol, Descripcion
    FROM Roles
    ORDER BY IdRol;
END;
GO

-- 2. Insertar rol
CREATE OR ALTER PROCEDURE usp_Roles_Insertar
    @Descripcion VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@Descripcion)), '') IS NULL
        THROW 50001, 'La descripcion del rol es obligatoria.', 1;

    INSERT INTO Roles (Descripcion)
    VALUES (LTRIM(RTRIM(@Descripcion)));
END;
GO

-- 3. Modificar rol
CREATE OR ALTER PROCEDURE usp_Roles_Modificar
    @IdRol INT,
    @Descripcion VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@Descripcion)), '') IS NULL
        THROW 50002, 'La descripcion del rol es obligatoria.', 1;

    IF NOT EXISTS (SELECT 1 FROM Roles WHERE IdRol = @IdRol)
        THROW 50003, 'El rol indicado no existe.', 1;

    UPDATE Roles
    SET Descripcion = LTRIM(RTRIM(@Descripcion))
    WHERE IdRol = @IdRol;
END;
GO

-- 4. Eliminar rol

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Roles_Eliminar
    @IdRol INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1
            FROM Roles WITH (UPDLOCK, HOLDLOCK)
            WHERE IdRol = @IdRol
        )
            THROW 50007, 'El rol no existe.', 1;

        IF EXISTS (
            SELECT 1
            FROM Usuario WITH (UPDLOCK, HOLDLOCK)
            WHERE IdRol = @IdRol
        )
            THROW 50008, 'No se puede eliminar un rol que tiene usuarios asociados.', 1;

        DELETE FROM Roles
        WHERE IdRol = @IdRol;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

/* ==========================================
   PROCEDIMIENTOS DE TIPO
   ========================================== */

-- 5. Listar tipos
CREATE OR ALTER PROCEDURE usp_Tipo_Listar
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdTipo, Descripcion
    FROM Tipo
    ORDER BY IdTipo;
END;
GO

-- 6. Insertar tipo
CREATE OR ALTER PROCEDURE usp_Tipo_Insertar
    @Descripcion VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@Descripcion)), '') IS NULL
        THROW 50006, 'La descripcion del tipo es obligatoria.', 1;

    INSERT INTO Tipo (Descripcion)
    VALUES (LTRIM(RTRIM(@Descripcion)));
END;
GO

-- 7. Modificar tipo
CREATE OR ALTER PROCEDURE usp_Tipo_Modificar
    @IdTipo INT,
    @Descripcion VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@Descripcion)), '') IS NULL
        THROW 50007, 'La descripcion del tipo es obligatoria.', 1;

    IF NOT EXISTS (SELECT 1 FROM Tipo WHERE IdTipo = @IdTipo)
        THROW 50008, 'El tipo indicado no existe.', 1;

    UPDATE Tipo
    SET Descripcion = LTRIM(RTRIM(@Descripcion))
    WHERE IdTipo = @IdTipo;
END;
GO

-- 8. Eliminar tipo

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Tipo_Eliminar
    @IdTipo INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1
            FROM Tipo WITH (UPDLOCK, HOLDLOCK)
            WHERE IdTipo = @IdTipo
        )
            THROW 50009, 'El tipo no existe.', 1;

        IF EXISTS (
            SELECT 1
            FROM Persona WITH (UPDLOCK, HOLDLOCK)
            WHERE IdTipo = @IdTipo
        )
            THROW 50010, 'No se puede eliminar un tipo que tiene personas asociadas.', 1;

        DELETE FROM Tipo
        WHERE IdTipo = @IdTipo;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

/* ==========================================
   PROCEDIMIENTOS DE PERSONA
   ========================================== */

-- 1. Listar personas
CREATE OR ALTER PROCEDURE usp_Persona_Listar
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        P.IdPersona,
        P.Cedula,
        P.Nombre,
        P.Telefono,
        P.IdTipo,
        T.Descripcion AS TipoPersona
    FROM Persona P
    INNER JOIN Tipo T ON P.IdTipo = T.IdTipo
    ORDER BY P.IdPersona;
END;
GO

-- 2. Insertar persona

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Persona_Insertar
    @Cedula VARCHAR(20),
    @Nombre VARCHAR(100),
    @Telefono VARCHAR(20),
    @IdTipo INT
AS
BEGIN
    SET NOCOUNT ON;

    SET @Cedula = LTRIM(RTRIM(@Cedula));
    SET @Nombre = LTRIM(RTRIM(@Nombre));
    SET @Telefono = NULLIF(LTRIM(RTRIM(@Telefono)), '');

    IF NULLIF(@Cedula, '') IS NULL
        THROW 50011, 'La cedula es obligatoria.', 1;

    IF NULLIF(@Nombre, '') IS NULL
        THROW 50012, 'El nombre es obligatorio.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM Tipo
        WHERE IdTipo = @IdTipo
    )
        THROW 50013, 'El tipo de persona no existe.', 1;

    IF EXISTS (
        SELECT 1
        FROM Persona
        WHERE Cedula = @Cedula
    )
        THROW 50014, 'La cedula ya esta registrada.', 1;

    INSERT INTO Persona (
        Cedula,
        Nombre,
        Telefono,
        IdTipo
    )
    VALUES (
        @Cedula,
        @Nombre,
        @Telefono,
        @IdTipo
    );
END;
GO

-- 3. Modificar persona

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Persona_Modificar
    @IdPersona INT,
    @Cedula VARCHAR(20),
    @Nombre VARCHAR(100),
    @Telefono VARCHAR(20),
    @IdTipo INT
AS
BEGIN
    SET NOCOUNT ON;

    SET @Cedula = LTRIM(RTRIM(@Cedula));
    SET @Nombre = LTRIM(RTRIM(@Nombre));
    SET @Telefono = NULLIF(LTRIM(RTRIM(@Telefono)), '');

    IF NOT EXISTS (
        SELECT 1
        FROM Persona
        WHERE IdPersona = @IdPersona
    )
        THROW 50015, 'La persona no existe.', 1;

    IF NULLIF(@Cedula, '') IS NULL
        THROW 50016, 'La cedula es obligatoria.', 1;

    IF NULLIF(@Nombre, '') IS NULL
        THROW 50017, 'El nombre es obligatorio.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM Tipo
        WHERE IdTipo = @IdTipo
    )
        THROW 50018, 'El tipo de persona no existe.', 1;

    IF EXISTS (
        SELECT 1
        FROM Persona
        WHERE Cedula = @Cedula
          AND IdPersona <> @IdPersona
    )
        THROW 50019, 'La cedula ya pertenece a otra persona.', 1;

    UPDATE Persona
    SET Cedula = @Cedula,
        Nombre = @Nombre,
        Telefono = @Telefono,
        IdTipo = @IdTipo
    WHERE IdPersona = @IdPersona;
END;
GO

-- 4. Eliminar persona

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Persona_Eliminar
    @IdPersona INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1
            FROM Persona WITH (UPDLOCK, HOLDLOCK)
            WHERE IdPersona = @IdPersona
        )
            THROW 50017, 'La persona no existe.', 1;

        IF EXISTS (
            SELECT 1
            FROM Usuario WITH (UPDLOCK, HOLDLOCK)
            WHERE IdPersona = @IdPersona
        )
            THROW 50018, 'No se puede eliminar una persona que tiene una cuenta de usuario.', 1;

        DELETE FROM Persona
        WHERE IdPersona = @IdPersona;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

/* ==========================================
   PROCEDIMIENTOS DE USUARIO
   ========================================== */

-- 5. Listar usuarios
CREATE OR ALTER PROCEDURE usp_Usuario_Listar
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        U.IdUsuario,
        U.Correo,
        U.Activo,
        P.Cedula,
        P.Nombre,
        R.Descripcion AS Rol
    FROM Usuario U
    INNER JOIN Persona P ON U.IdPersona = P.IdPersona
    INNER JOIN Roles R ON U.IdRol = R.IdRol
    ORDER BY U.IdUsuario;
END;
GO

-- 6. Consultar usuario por correo para el login

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Usuario_ObtenerPorCorreo
    @Correo VARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;

    SET @Correo = LTRIM(RTRIM(@Correo));

    IF NULLIF(@Correo, '') IS NULL
        THROW 50029, 'El correo es obligatorio.', 1;

    SELECT
        U.IdUsuario,
        U.Correo,
        U.ClaveHash,
        U.IdRol,
        U.Activo,
        P.Nombre,
        R.Descripcion AS Rol
    FROM Usuario U
    INNER JOIN Persona P
        ON U.IdPersona = P.IdPersona
    INNER JOIN Roles R
        ON U.IdRol = R.IdRol
    WHERE U.Correo = @Correo;
END;
GO

-- 7. Insertar usuario

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Usuario_Insertar
    @IdPersona INT,
    @IdRol INT,
    @Correo VARCHAR(150),
    @ClaveHash VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    SET @Correo = LTRIM(RTRIM(@Correo));

    IF NULLIF(@Correo, '') IS NULL
        THROW 50019, 'El correo es obligatorio.', 1;

    IF NULLIF(LTRIM(RTRIM(@ClaveHash)), '') IS NULL
        THROW 50020, 'El hash de la contrasena es obligatorio.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM Persona
        WHERE IdPersona = @IdPersona
    )
        THROW 50021, 'La persona no existe.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM Roles
        WHERE IdRol = @IdRol
    )
        THROW 50022, 'El rol no existe.', 1;

    IF EXISTS (
        SELECT 1
        FROM Usuario
        WHERE Correo = @Correo
    )
        THROW 50023, 'El correo ya esta registrado.', 1;

    IF EXISTS (
        SELECT 1
        FROM Usuario
        WHERE IdPersona = @IdPersona
    )
        THROW 50024, 'La persona ya tiene una cuenta.', 1;

    INSERT INTO Usuario (
        IdPersona,
        IdRol,
        Correo,
        ClaveHash
    )
    VALUES (
        @IdPersona,
        @IdRol,
        @Correo,
        @ClaveHash
    );
END;
GO

-- 8. Modificar usuario

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Usuario_Modificar
    @IdUsuario INT,
    @IdRol INT,
    @Correo VARCHAR(150),
    @ClaveHash VARCHAR(255) = NULL,
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;

    SET @Correo = LTRIM(RTRIM(@Correo));

    IF NOT EXISTS (
        SELECT 1
        FROM Usuario
        WHERE IdUsuario = @IdUsuario
    )
        THROW 50023, 'El usuario no existe.', 1;

    IF NULLIF(@Correo, '') IS NULL
        THROW 50024, 'El correo es obligatorio.', 1;

    IF @Activo IS NULL
        THROW 50025, 'El estado del usuario es obligatorio.', 1;

    IF @ClaveHash IS NOT NULL
       AND NULLIF(LTRIM(RTRIM(@ClaveHash)), '') IS NULL
        THROW 50026, 'El hash de la contrasena no puede estar vacio.', 1;

    IF NOT EXISTS (
        SELECT 1
        FROM Roles
        WHERE IdRol = @IdRol
    )
        THROW 50027, 'El rol no existe.', 1;

    IF EXISTS (
        SELECT 1
        FROM Usuario
        WHERE Correo = @Correo
          AND IdUsuario <> @IdUsuario
    )
        THROW 50028, 'El correo ya pertenece a otro usuario.', 1;

    UPDATE Usuario
    SET IdRol = @IdRol,
        Correo = @Correo,
        ClaveHash = COALESCE(@ClaveHash, ClaveHash),
        Activo = @Activo
    WHERE IdUsuario = @IdUsuario;
END;
GO

-- 9. Eliminar usuario

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Usuario_Eliminar
    @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1
            FROM Usuario WITH (UPDLOCK, HOLDLOCK)
            WHERE IdUsuario = @IdUsuario
        )
            THROW 50026, 'El usuario no existe.', 1;

        IF EXISTS (
            SELECT 1
            FROM Examen WITH (UPDLOCK, HOLDLOCK)
            WHERE IdUsuario = @IdUsuario
        )
            THROW 50027, 'No se puede eliminar un usuario que tiene examenes registrados.', 1;

        DELETE FROM Usuario
        WHERE IdUsuario = @IdUsuario;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

/* ==========================================
   PROCEDIMIENTOS DE PREGUNTAS Y RESPUESTAS
   ========================================== */

-- 1. Listar preguntas
CREATE OR ALTER PROCEDURE usp_Pregunta_Listar
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        P.IdPregunta,
        P.Descripcion,
        P.Activa,
        COUNT(R.IdRespuesta) AS CantidadRespuestas
    FROM Pregunta P
    LEFT JOIN Respuesta R
        ON P.IdPregunta = R.IdPregunta
    GROUP BY P.IdPregunta, P.Descripcion, P.Activa
    ORDER BY P.IdPregunta;
END;
GO

-- 2. Consultar una pregunta con todas sus respuestas
CREATE OR ALTER PROCEDURE usp_Pregunta_ObtenerConRespuestas
    @IdPregunta INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1 FROM Pregunta
        WHERE IdPregunta = @IdPregunta
    )
        THROW 50028, 'La pregunta no existe.', 1;

    SELECT IdPregunta, Descripcion, Activa
    FROM Pregunta
    WHERE IdPregunta = @IdPregunta;

    SELECT IdRespuesta, Descripcion, Correcta, Activa
    FROM Respuesta
    WHERE IdPregunta = @IdPregunta
    ORDER BY IdRespuesta;
END;
GO

-- 3. Guardar pregunta y sus respuestas
-- Para insertar, @IdPregunta debe ser NULL.
-- Para modificar, se debe indicar su identificador.
-- @Respuestas recibe un arreglo JSON.

USE ExamenDB;
GO

-- Guarda una pregunta y todas sus respuestas.
-- @IdPregunta = NULL: insertar.
-- @IdPregunta con valor: modificar.
-- @Respuestas: arreglo JSON.

CREATE OR ALTER PROCEDURE dbo.usp_Pregunta_Guardar
    @IdPregunta INT = NULL,
    @Descripcion VARCHAR(500),
    @Activa BIT = 1,
    @Respuestas NVARCHAR(MAX)

-- INICIO DEL PROCEDIMIENTO
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Opciones TABLE
    (
        Descripcion VARCHAR(500),
        Correcta BIT,
        Activa BIT
    );

    IF NULLIF(LTRIM(RTRIM(@Descripcion)), '') IS NULL
        THROW 50029, 'La descripcion de la pregunta es obligatoria.', 1;

    IF @Activa IS NULL
        THROW 50036, 'El estado de la pregunta es obligatorio.', 1;

    IF ISJSON(@Respuestas) <> 1
        THROW 50030, 'Las respuestas deben enviarse en formato JSON valido.', 1;

    INSERT INTO @Opciones (Descripcion, Correcta, Activa)
    SELECT Descripcion, Correcta, Activa
    FROM OPENJSON(@Respuestas)
    WITH
    (
        Descripcion VARCHAR(500) '$.Descripcion',
        Correcta BIT '$.Correcta',
        Activa BIT '$.Activa'
    );

-- Validar que existan al menos dos respuestas
IF (SELECT COUNT(*) FROM @Opciones) < 2
    THROW 50031, 'La pregunta debe tener al menos dos respuestas.', 1;

-- Validar los datos de todas las respuestas
IF EXISTS
(
    SELECT 1
    FROM @Opciones
    WHERE NULLIF(LTRIM(RTRIM(Descripcion)), '') IS NULL
       OR Correcta IS NULL
       OR Activa IS NULL
)
    THROW 50032, 'Todas las respuestas deben tener descripcion y valores validos.', 1;

-- Validar que existan al menos dos respuestas activas
IF (SELECT COUNT(*) FROM @Opciones WHERE Activa = 1) < 2
    THROW 50052, 'La pregunta debe tener al menos dos respuestas activas.', 1;

-- Validar que exista exactamente una respuesta correcta activa
IF (
    SELECT COUNT(*)
    FROM @Opciones
    WHERE Correcta = 1 AND Activa = 1
) <> 1
    THROW 50053, 'Debe existir exactamente una respuesta correcta activa.', 1;

    IF (SELECT COUNT(*) FROM @Opciones WHERE Correcta = 1) <> 1
        THROW 50033, 'Debe existir exactamente una respuesta correcta.', 1;

        -- Limpiar espacios innecesarios
        SET @Descripcion = LTRIM(RTRIM(@Descripcion));

        UPDATE @Opciones
        SET Descripcion = LTRIM(RTRIM(Descripcion));

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @IdPregunta IS NULL
        BEGIN
            INSERT INTO Pregunta (Descripcion, Activa)
            VALUES (@Descripcion, @Activa);

            SET @IdPregunta = CONVERT(INT, SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            IF NOT EXISTS
            (
                SELECT 1
                FROM Pregunta WITH (UPDLOCK, HOLDLOCK)
                WHERE IdPregunta = @IdPregunta
            )
                THROW 50034, 'La pregunta no existe.', 1;

            IF EXISTS
            (
                SELECT 1
                FROM DetalleExamen WITH (UPDLOCK, HOLDLOCK)
                WHERE IdPregunta = @IdPregunta
            )
                THROW 50035, 'No se puede modificar una pregunta que ya fue utilizada en un examen.', 1;

            UPDATE Pregunta
            SET Descripcion = @Descripcion,
                Activa = @Activa
            WHERE IdPregunta = @IdPregunta;

            DELETE FROM Respuesta
            WHERE IdPregunta = @IdPregunta;
        END;

        INSERT INTO Respuesta
            (IdPregunta, Descripcion, Correcta, Activa)
        SELECT
            @IdPregunta,
            Descripcion,
            Correcta,
            Activa
        FROM @Opciones;

        COMMIT TRANSACTION;

        SELECT @IdPregunta AS IdPregunta;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

-- 4. Desactivar pregunta
CREATE OR ALTER PROCEDURE usp_Pregunta_Desactivar
    @IdPregunta INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Pregunta
    SET Activa = 0
    WHERE IdPregunta = @IdPregunta;

    IF @@ROWCOUNT = 0
        THROW 50036, 'La pregunta no existe.', 1;
END;
GO

-- 5. Eliminar pregunta si no ha sido utilizada

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Pregunta_Eliminar
    @IdPregunta INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1
            FROM Pregunta WITH (UPDLOCK, HOLDLOCK)
            WHERE IdPregunta = @IdPregunta
        )
            THROW 50037, 'La pregunta no existe.', 1;

        IF EXISTS (
            SELECT 1
            FROM DetalleExamen WITH (UPDLOCK, HOLDLOCK)
            WHERE IdPregunta = @IdPregunta
        )
            THROW 50038, 'No se puede eliminar una pregunta que ya fue utilizada en un examen.', 1;

        DELETE FROM Respuesta
        WHERE IdPregunta = @IdPregunta;

        DELETE FROM Pregunta
        WHERE IdPregunta = @IdPregunta;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Examen_ObtenerPendiente
    @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @IdExamen INT;

    -- Comprobar que el usuario esté activo
    IF NOT EXISTS (
        SELECT 1
        FROM Usuario
        WHERE IdUsuario = @IdUsuario
          AND Activo = 1
    )
        THROW 50042, 'El usuario no existe o esta inactivo.', 1;

    -- Obtener el examen pendiente
    SELECT TOP 1
        @IdExamen = IdExamen
    FROM Examen
    WHERE IdUsuario = @IdUsuario
      AND Estado = 'En curso'
    ORDER BY FechaInicio;

    -- Si no existe un examen pendiente
    IF @IdExamen IS NULL
    BEGIN
        SELECT
            CAST(NULL AS INT) AS IdExamen,
            CAST(NULL AS DATETIME2) AS FechaInicio,
            CAST(NULL AS VARCHAR(20)) AS Estado
        WHERE 1 = 0;

        SELECT
            CAST(NULL AS INT) AS IdDetalle,
            CAST(NULL AS INT) AS IdExamen,
            CAST(NULL AS INT) AS IdPregunta,
            CAST(NULL AS VARCHAR(500)) AS Pregunta,
            CAST(NULL AS INT) AS RespuestaSeleccionada,
            CAST(NULL AS INT) AS IdRespuesta,
            CAST(NULL AS VARCHAR(500)) AS Opcion
        WHERE 1 = 0;

        RETURN;
    END;

    -- Primer resultado: información del examen
    SELECT
        IdExamen,
        FechaInicio,
        Estado
    FROM Examen
    WHERE IdExamen = @IdExamen;

    -- Segundo resultado: preguntas y opciones
    SELECT
        D.IdDetalle,
        D.IdExamen,
        P.IdPregunta,
        P.Descripcion AS Pregunta,
        D.IdRespuesta AS RespuestaSeleccionada,
        R.IdRespuesta,
        R.Descripcion AS Opcion
    FROM DetalleExamen D
    INNER JOIN Pregunta P
        ON D.IdPregunta = P.IdPregunta
    LEFT JOIN Respuesta R
        ON P.IdPregunta = R.IdPregunta
       AND R.Activa = 1
    WHERE D.IdExamen = @IdExamen
    ORDER BY D.IdDetalle, R.IdRespuesta;
END;
GO

/* ==========================================
   GUARDAR O MODIFICAR RESPUESTA
   ========================================== */

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Examen_GuardarRespuesta
    @IdUsuario INT,
    @IdExamen INT,
    @IdPregunta INT,
    @IdRespuesta INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @EsCorrecta BIT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Comprobar que el examen pertenece al usuario
        -- y que sigue en curso.
        IF NOT EXISTS (
            SELECT 1
            FROM Examen WITH (UPDLOCK, HOLDLOCK)
            WHERE IdExamen = @IdExamen
              AND IdUsuario = @IdUsuario
              AND Estado = 'En curso'
        )
            THROW 50043, 'El examen no existe, no pertenece al usuario o ya finalizo.', 1;

        -- Comprobar que la pregunta pertenece al examen.
        IF NOT EXISTS (
            SELECT 1
            FROM DetalleExamen
            WHERE IdExamen = @IdExamen
              AND IdPregunta = @IdPregunta
        )
            THROW 50044, 'La pregunta no pertenece a este examen.', 1;

        -- Si se selecciono una respuesta, validar su pertenencia.
        IF @IdRespuesta IS NOT NULL
        BEGIN
            SELECT @EsCorrecta = Correcta
            FROM Respuesta WITH (UPDLOCK, HOLDLOCK)
            WHERE IdRespuesta = @IdRespuesta
              AND IdPregunta = @IdPregunta
              AND Activa = 1;

            IF @EsCorrecta IS NULL
                THROW 50045, 'La respuesta seleccionada no es valida.', 1;
        END;

        -- Guardar, modificar o limpiar la respuesta.
        UPDATE DetalleExamen
        SET IdRespuesta = @IdRespuesta,
            EsCorrecta = @EsCorrecta,
            FechaRespuesta = CASE
                WHEN @IdRespuesta IS NULL THEN NULL
                ELSE SYSDATETIME()
            END
        WHERE IdExamen = @IdExamen
          AND IdPregunta = @IdPregunta;

        COMMIT TRANSACTION;

        -- No revelar si la respuesta es correcta.
        SELECT
            IdExamen,
            IdPregunta,
            IdRespuesta,
            FechaRespuesta
        FROM DetalleExamen
        WHERE IdExamen = @IdExamen
          AND IdPregunta = @IdPregunta;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

USE ExamenDB;
GO

/* ==========================================
   FINALIZAR EXAMEN Y CALCULAR NOTA
   ========================================== */

CREATE OR ALTER PROCEDURE usp_Examen_Finalizar
    @IdUsuario INT,
    @IdExamen INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @TotalPreguntas INT;
    DECLARE @Correctas INT;
    DECLARE @Nota DECIMAL(5,2);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Comprobar que el examen pertenece al usuario
        IF NOT EXISTS (
            SELECT 1
            FROM Examen WITH (UPDLOCK, HOLDLOCK)
            WHERE IdExamen = @IdExamen
              AND IdUsuario = @IdUsuario
              AND Estado = 'En curso'
        )
            THROW 50046, 'El examen no existe, no pertenece al usuario o ya fue finalizado.', 1;

        -- Contar preguntas
        SELECT @TotalPreguntas = COUNT(*)
        FROM DetalleExamen
        WHERE IdExamen = @IdExamen;

        IF @TotalPreguntas = 0
            THROW 50047, 'El examen no contiene preguntas.', 1;

        -- Contar respuestas correctas
        SELECT @Correctas = COUNT(*)
        FROM DetalleExamen
        WHERE IdExamen = @IdExamen
          AND EsCorrecta = 1;

        -- Calcular nota de 0 a 100
        SET @Nota = ROUND(
            (@Correctas * 100.0) / @TotalPreguntas,
            2
        );

        -- Guardar resultado y finalizar
        UPDATE Examen
        SET Nota = @Nota,
            FechaFinalizacion = SYSDATETIME(),
            Estado = 'Finalizado'
        WHERE IdExamen = @IdExamen
          AND IdUsuario = @IdUsuario
          AND Estado = 'En curso';

        COMMIT TRANSACTION;

        SELECT
            @IdExamen AS IdExamen,
            @TotalPreguntas AS TotalPreguntas,
            @Correctas AS RespuestasCorrectas,
            (@TotalPreguntas - @Correctas) AS RespuestasIncorrectas,
            @Nota AS Nota,
            CASE
                WHEN @Nota >= 70 THEN 'Aprobado'
                ELSE 'Reprobado'
            END AS Resultado;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

USE ExamenDB;
GO


/* ==========================================
   CONSULTAR RESULTADO DE UN EXAMEN
   ========================================== */

CREATE OR ALTER PROCEDURE usp_Examen_Resultado
    @IdUsuario INT,
    @IdExamen INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM Examen
        WHERE IdExamen = @IdExamen
          AND IdUsuario = @IdUsuario
          AND Estado = 'Finalizado'
    )
        THROW 50048, 'El resultado no existe o no pertenece al usuario.', 1;

    SELECT
        E.IdExamen,
        U.Correo,
        E.FechaInicio,
        E.FechaFinalizacion,
        E.Nota,
        COUNT(D.IdDetalle) AS TotalPreguntas,
        SUM(CASE WHEN D.EsCorrecta = 1 THEN 1 ELSE 0 END) AS Correctas,
        SUM(CASE WHEN D.EsCorrecta = 0 OR D.IdRespuesta IS NULL THEN 1 ELSE 0 END) AS Incorrectas,
        CASE
            WHEN E.Nota >= 70 THEN 'Aprobado'
            ELSE 'Reprobado'
        END AS Resultado
    FROM Examen E
    INNER JOIN Usuario U ON E.IdUsuario = U.IdUsuario
    INNER JOIN DetalleExamen D ON E.IdExamen = D.IdExamen
    WHERE E.IdExamen = @IdExamen
    GROUP BY
        E.IdExamen,
        U.Correo,
        E.FechaInicio,
        E.FechaFinalizacion,
        E.Nota;
END;
GO

/* ==========================================
   CONSULTAR PREGUNTAS INCORRECTAS
   ========================================== */

CREATE OR ALTER PROCEDURE usp_Examen_RespuestasIncorrectas
    @IdUsuario INT,
    @IdExamen INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM Examen
        WHERE IdExamen = @IdExamen
          AND IdUsuario = @IdUsuario
          AND Estado = 'Finalizado'
    )
        THROW 50049, 'El examen no existe o no pertenece al usuario.', 1;

    SELECT
        P.IdPregunta,
        P.Descripcion AS Pregunta,
        R.Descripcion AS RespuestaSeleccionada,
        RC.Descripcion AS RespuestaCorrecta
    FROM Examen E
    INNER JOIN DetalleExamen D
        ON E.IdExamen = D.IdExamen
    INNER JOIN Pregunta P
        ON D.IdPregunta = P.IdPregunta
    LEFT JOIN Respuesta R
        ON D.IdRespuesta = R.IdRespuesta
    LEFT JOIN Respuesta RC
        ON RC.IdPregunta = D.IdPregunta
       AND RC.Correcta = 1
    WHERE E.IdExamen = @IdExamen
      AND E.IdUsuario = @IdUsuario
      AND E.Estado = 'Finalizado'
      AND (D.EsCorrecta = 0 OR D.IdRespuesta IS NULL)
    ORDER BY P.IdPregunta;
END;
GO

USE ExamenDB;
GO

/* ==========================================
   HISTORIAL DE EXAMENES DEL ESTUDIANTE
   ========================================== */

CREATE OR ALTER PROCEDURE usp_Examen_HistorialEstudiante
    @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        E.IdExamen,
        E.FechaInicio,
        E.FechaFinalizacion,
        E.Nota,
        E.Estado,
        COUNT(D.IdDetalle) AS TotalPreguntas,
        SUM(CASE WHEN D.EsCorrecta = 1 THEN 1 ELSE 0 END) AS Correctas,
        SUM(
            CASE
                WHEN D.EsCorrecta = 0 OR D.IdRespuesta IS NULL THEN 1
                ELSE 0
            END
        ) AS Incorrectas
    FROM Examen E
    LEFT JOIN DetalleExamen D
        ON E.IdExamen = D.IdExamen
    WHERE E.IdUsuario = @IdUsuario
    GROUP BY
        E.IdExamen,
        E.FechaInicio,
        E.FechaFinalizacion,
        E.Nota,
        E.Estado
    ORDER BY E.FechaInicio DESC;
END;
GO

/* ==========================================
   HISTORIAL GENERAL DEL ADMINISTRADOR
   ========================================== */

CREATE OR ALTER PROCEDURE usp_Examen_HistorialAdministrador
    @IdUsuarioAdministrador INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Verificar que el usuario tenga rol de administrador
    IF NOT EXISTS (
        SELECT 1
        FROM Usuario U
        INNER JOIN Roles R ON U.IdRol = R.IdRol
        WHERE U.IdUsuario = @IdUsuarioAdministrador
          AND LOWER(R.Descripcion) = 'administrador'
          AND U.Activo = 1
    )
        THROW 50050, 'No tiene permisos para consultar el historial general.', 1;

    SELECT
        E.IdExamen,
        U.IdUsuario,
        U.Correo,
        P.Nombre,
        E.FechaInicio,
        E.FechaFinalizacion,
        E.Nota,
        E.Estado,
        COUNT(D.IdDetalle) AS TotalPreguntas,
        SUM(CASE WHEN D.EsCorrecta = 1 THEN 1 ELSE 0 END) AS Correctas,
        SUM(
            CASE
                WHEN D.EsCorrecta = 0 OR D.IdRespuesta IS NULL THEN 1
                ELSE 0
            END
        ) AS Incorrectas
    FROM Examen E
    INNER JOIN Usuario U ON E.IdUsuario = U.IdUsuario
    INNER JOIN Persona P ON U.IdPersona = P.IdPersona
    LEFT JOIN DetalleExamen D ON E.IdExamen = D.IdExamen
    GROUP BY
        E.IdExamen,
        U.IdUsuario,
        U.Correo,
        P.Nombre,
        E.FechaInicio,
        E.FechaFinalizacion,
        E.Nota,
        E.Estado
    ORDER BY E.FechaInicio DESC;
END;
GO

USE ExamenDB;
GO

ALTER TABLE dbo.Examen
ADD CONSTRAINT CK_Examen_Consistencia
CHECK (
    (
        Estado = 'En curso'
        AND FechaFinalizacion IS NULL
        AND Nota IS NULL
    )
    OR
    (
        Estado = 'Finalizado'
        AND FechaFinalizacion IS NOT NULL
        AND Nota IS NOT NULL
    )
);
GO

USE ExamenDB;
GO

ALTER TABLE dbo.DetalleExamen
ADD CONSTRAINT CK_DetalleExamen_Respuesta
CHECK (
    (
        IdRespuesta IS NULL
        AND EsCorrecta IS NULL
        AND FechaRespuesta IS NULL
    )
    OR
    (
        IdRespuesta IS NOT NULL
        AND EsCorrecta IS NOT NULL
        AND FechaRespuesta IS NOT NULL
    )
);
GO

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Examen_Iniciar
    @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @IdExamen INT;
    DECLARE @ResultadoLock INT;
    DECLARE @Recurso NVARCHAR(255);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Bloqueo exclusivo para este estudiante
        SET @Recurso = N'Examen_Iniciar_Usuario_'
                     + CONVERT(NVARCHAR(20), @IdUsuario);

        EXEC @ResultadoLock = sp_getapplock
            @Resource = @Recurso,
            @LockMode = 'Exclusive',
            @LockOwner = 'Transaction',
            @LockTimeout = 10000;

        IF @ResultadoLock < 0
            THROW 50051, 'No fue posible bloquear el inicio del examen. Intente nuevamente.', 1;

        -- Comprobar que el usuario esté activo
        IF NOT EXISTS (
            SELECT 1
            FROM Usuario
            WHERE IdUsuario = @IdUsuario
              AND Activo = 1
        )
            THROW 50039, 'El usuario no existe o esta inactivo.', 1;

        -- Buscar un examen pendiente
        SELECT TOP 1
            @IdExamen = IdExamen
        FROM Examen WITH (UPDLOCK, HOLDLOCK)
        WHERE IdUsuario = @IdUsuario
          AND Estado = 'En curso'
        ORDER BY FechaInicio;

        -- Si no existe, crear uno nuevo
        IF @IdExamen IS NULL
        BEGIN
            IF NOT EXISTS (
                SELECT 1
                FROM Pregunta
                WHERE Activa = 1
            )
                THROW 50040, 'No existen preguntas activas para iniciar el examen.', 1;

            -- Validar las opciones de cada pregunta
            IF EXISTS (
                SELECT P.IdPregunta
                FROM Pregunta P
                LEFT JOIN Respuesta R
                    ON P.IdPregunta = R.IdPregunta
                   AND R.Activa = 1
                WHERE P.Activa = 1
                GROUP BY P.IdPregunta
                HAVING COUNT(R.IdRespuesta) < 2
                    OR SUM(CASE WHEN R.Correcta = 1 THEN 1 ELSE 0 END) <> 1
            )
                THROW 50041, 'Hay preguntas que no tienen dos opciones activas y exactamente una correcta.', 1;

            INSERT INTO Examen (IdUsuario)
            VALUES (@IdUsuario);

            SET @IdExamen = CONVERT(INT, SCOPE_IDENTITY());

            -- Registrar las preguntas activas del intento
            INSERT INTO DetalleExamen (IdExamen, IdPregunta)
            SELECT
                @IdExamen,
                IdPregunta
            FROM Pregunta
            WHERE Activa = 1;
        END;

        COMMIT TRANSACTION;

        SELECT
            IdExamen,
            IdUsuario,
            FechaInicio,
            Estado
        FROM Examen
        WHERE IdExamen = @IdExamen;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO


USE ExamenDB;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- PREGUNTA 1
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 15 + 8?');

    DECLARE @P INT = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '21', 0, 1),
    (@P, '23', 1, 1),
    (@P, '24', 0, 1),
    (@P, '25', 0, 1);

    -- PREGUNTA 2
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 30 - 12?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '16', 0, 1),
    (@P, '17', 0, 1),
    (@P, '18', 1, 1),
    (@P, '20', 0, 1);

    -- PREGUNTA 3
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 6 × 7?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '36', 0, 1),
    (@P, '40', 0, 1),
    (@P, '42', 1, 1),
    (@P, '48', 0, 1);

    -- PREGUNTA 4
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 56 ÷ 8?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '6', 0, 1),
    (@P, '7', 1, 1),
    (@P, '8', 0, 1),
    (@P, '9', 0, 1);

    -- PREGUNTA 5
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 125 + 75?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '175', 0, 1),
    (@P, '190', 0, 1),
    (@P, '200', 1, 1),
    (@P, '225', 0, 1);

    -- PREGUNTA 6
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 90 - 35?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '45', 0, 1),
    (@P, '55', 1, 1),
    (@P, '65', 0, 1),
    (@P, '75', 0, 1);

    -- PREGUNTA 7
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 9 × 8?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '64', 0, 1),
    (@P, '72', 1, 1),
    (@P, '81', 0, 1),
    (@P, '89', 0, 1);

    -- PREGUNTA 8
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 144 ÷ 12?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '10', 0, 1),
    (@P, '11', 0, 1),
    (@P, '12', 1, 1),
    (@P, '14', 0, 1);

    -- PREGUNTA 9
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 47 + 36?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '73', 0, 1),
    (@P, '81', 0, 1),
    (@P, '83', 1, 1),
    (@P, '93', 0, 1);

    -- PREGUNTA 10
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 100 - 64?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '34', 0, 1),
    (@P, '36', 1, 1),
    (@P, '38', 0, 1),
    (@P, '46', 0, 1);

    -- PREGUNTA 11
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 12 × 5?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '50', 0, 1),
    (@P, '55', 0, 1),
    (@P, '60', 1, 1),
    (@P, '65', 0, 1);

    -- PREGUNTA 12
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 81 ÷ 9?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '7', 0, 1),
    (@P, '8', 0, 1),
    (@P, '9', 1, 1),
    (@P, '10', 0, 1);

    -- PREGUNTA 13
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 235 + 115?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '340', 0, 1),
    (@P, '350', 1, 1),
    (@P, '360', 0, 1),
    (@P, '370', 0, 1);

    -- PREGUNTA 14
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 200 - 85?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '105', 0, 1),
    (@P, '115', 1, 1),
    (@P, '125', 0, 1),
    (@P, '135', 0, 1);

    -- PREGUNTA 15
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 15 × 4?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '45', 0, 1),
    (@P, '50', 0, 1),
    (@P, '60', 1, 1),
    (@P, '65', 0, 1);

    -- PREGUNTA 16
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 225 ÷ 15?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '12', 0, 1),
    (@P, '13', 0, 1),
    (@P, '15', 1, 1),
    (@P, '18', 0, 1);

    -- PREGUNTA 17
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 68 + 27?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '85', 0, 1),
    (@P, '95', 1, 1),
    (@P, '96', 0, 1),
    (@P, '105', 0, 1);

    -- PREGUNTA 18
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 150 - 75?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '65', 0, 1),
    (@P, '70', 0, 1),
    (@P, '75', 1, 1),
    (@P, '85', 0, 1);

    -- PREGUNTA 19
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 11 × 11?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '111', 0, 1),
    (@P, '120', 0, 1),
    (@P, '121', 1, 1),
    (@P, '131', 0, 1);

    -- PREGUNTA 20
    INSERT INTO dbo.Pregunta (Descripcion)
    VALUES ('¿Cuánto es 168 ÷ 12?');

    SET @P = SCOPE_IDENTITY();

    INSERT INTO dbo.Respuesta (IdPregunta, Descripcion, Correcta, Activa)
    VALUES
    (@P, '12', 0, 1),
    (@P, '13', 0, 1),
    (@P, '14', 1, 1),
    (@P, '16', 0, 1);

    COMMIT TRANSACTION;

    PRINT 'Se insertaron correctamente las 20 preguntas y sus 80 respuestas.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO

USE ExamenDB;
GO

CREATE OR ALTER PROCEDURE usp_Usuario_Listar
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        U.IdUsuario,
        U.IdPersona,
        U.IdRol,
        U.Correo,
        U.Activo,
        P.Cedula,
        P.Nombre,
        R.Descripcion AS Rol
    FROM Usuario U
    INNER JOIN Persona P
        ON U.IdPersona = P.IdPersona
    INNER JOIN Roles R
        ON U.IdRol = R.IdRol
    ORDER BY U.IdUsuario;
END;
GO