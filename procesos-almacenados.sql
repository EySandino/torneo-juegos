-- Inscripcion de usuarios

CREATE OR ALTER PROCEDURE sp_InsertarJugadorConDireccion
    @numero_cedula    VARCHAR(20),
    @nombre_usuario   VARCHAR(30),
    @nombre_natural   VARCHAR(30),
    @apellido         VARCHAR(20),
    @telefono         VARCHAR(20),
    @correo           VARCHAR(50),
    @fecha_nacimiento DATE,
    @cod_postal       VARCHAR(10),
    @pais             VARCHAR(30),
    @estado           VARCHAR(30),
    @ciudad           VARCHAR(30),
    @direccion_exacta VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO Jugadores (
            numero_cedula,
            nombre_usuario,
            nombre_natural,
            apellido,
            telefono,
            correo,
            fecha_nacimiento
        )
        VALUES (
            @numero_cedula,
            @nombre_usuario,
            @nombre_natural,
            @apellido,
            @telefono,
            @correo,
            @fecha_nacimiento
        );

        INSERT INTO DireccionesJugadores (
            numero_cedula,
            cod_postal,
            pais,
            estado,
            ciudad,
            direccion_exacta
        )
        VALUES (
            @numero_cedula,
            @cod_postal,
            @pais,
            @estado,
            @ciudad,
            @direccion_exacta
        );

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

-- Creacion de equipos

CREATE OR ALTER PROCEDURE sp_CrearEquipo
    @nombre VARCHAR(100) 
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO Equipos (nombre) 
        VALUES (@nombre);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

-- Crear Torneos

CREATE OR ALTER PROCEDURE sp_CrearTorneo
    @id_juego     VARCHAR(10),
    @nombre       VARCHAR(40),
    @estado       VARCHAR(20) = 'Programado',
    @modalidad    VARCHAR(20),
    @tipo_juego   VARCHAR(20),
    @fecha_inicio DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF @id_juego IS NULL OR LTRIM(RTRIM(@id_juego)) = ''
            THROW 50010, 'El id_juego es obligatorio.', 1;

        IF @nombre IS NULL OR LTRIM(RTRIM(@nombre)) = ''
            THROW 50011, 'El nombre del torneo no puede estar vacio.', 1;

        IF @modalidad IS NULL OR LTRIM(RTRIM(@modalidad)) = ''
            THROW 50012, 'La modalidad del torneo es obligatoria.', 1;

        IF @tipo_juego IS NULL OR LTRIM(RTRIM(@tipo_juego)) = ''
            THROW 50013, 'El tipo_juego del torneo es obligatorio.', 1;

        BEGIN TRANSACTION;

        INSERT INTO Torneos (
            id_juego,
            nombre,
            estado,
            modalidad,
            tipo_juego,
            fecha_inicio
        )
        VALUES (
            LTRIM(RTRIM(@id_juego)),
            LTRIM(RTRIM(@nombre)),
            LTRIM(RTRIM(@estado)),
            LTRIM(RTRIM(@modalidad)),
            LTRIM(RTRIM(@tipo_juego)),
            @fecha_inicio
        );

        COMMIT TRANSACTION;

        SELECT
            id_torneo,
            id_juego,
            nombre,
            estado,
            modalidad,
            tipo_juego,
            fecha_inicio
        FROM Torneos
        WHERE id_torneo = SCOPE_IDENTITY();
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

-- Programacion de partidas

CREATE OR ALTER PROCEDURE sp_ProgramarPartido
    @id_torneo          INT,
    @fecha_inicio       DATE,
    @hora_inicio        TIME,
    @primer_competidor  INT,
    @segundo_competidor INT,
    @link_estadisticas  VARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Torneos WHERE id_torneo = @id_torneo)
            THROW 50020, 'El torneo indicado no existe.', 1;

        IF @primer_competidor = @segundo_competidor
            THROW 50021, 'El primer y segundo competidor deben ser distintos.', 1;

        BEGIN TRANSACTION;

        INSERT INTO Partidos (
            id_torneo,
            fecha_inicio,
            hora_inicio,
            primer_competidor,
            segundo_competidor,
            id_ganador,
            link_estadisticas
        )
        VALUES (
            @id_torneo,
            @fecha_inicio,
            @hora_inicio,
            @primer_competidor,
            @segundo_competidor,
            NULL,
            @link_estadisticas
        );

        COMMIT TRANSACTION;

        SELECT
            id_partido,
            id_torneo,
            fecha_inicio,
            hora_inicio,
            primer_competidor,
            segundo_competidor,
            id_ganador,
            link_estadisticas
        FROM Partidos
        WHERE id_partido = SCOPE_IDENTITY();
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

-- Actualizar torneos

CREATE OR ALTER PROCEDURE sp_ActualizarEstadoTorneo
    @id_torneo           INT,
    @nuevo_estado        VARCHAR(20),
    @nueva_fecha_inicio  DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Torneos WHERE id_torneo = @id_torneo)
            THROW 50030, 'El torneo indicado no existe.', 1;

        IF @nuevo_estado IS NULL OR LTRIM(RTRIM(@nuevo_estado)) = ''
            THROW 50031, 'El nuevo estado no puede estar vacio.', 1;

        BEGIN TRANSACTION;

        UPDATE Torneos
        SET
            estado = LTRIM(RTRIM(@nuevo_estado)),
            fecha_inicio = COALESCE(@nueva_fecha_inicio, fecha_inicio)
        WHERE id_torneo = @id_torneo;

        COMMIT TRANSACTION;

        SELECT
            id_torneo,
            id_juego,
            nombre,
            estado,
            modalidad,
            tipo_juego,
            fecha_inicio
        FROM Torneos
        WHERE id_torneo = @id_torneo;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO