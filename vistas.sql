CREATE VIEW VW_Pais_Equivalencia AS
	SELECT Monedas.id_moneda,pais, equivalencia_usd FROM Monedas INNER JOIN Conversiones ON Monedas.id_moneda = Conversiones.id_moneda;

CREATE VIEW VW_Direcciones_Paises_General AS
	SELECT Torneos.id_torneo, pais FROM Torneos LEFT JOIN DireccionesTorneos ON Torneos.id_torneo = DireccionesTorneos.id_torneo;

-- Muestra cada id de todos los torneos junto con el pais al que pertenece y su respectiva moneda
CREATE VIEW VW_Torneo_Equivalencia AS
	SELECT id_torneo, id_moneda, VW_Direcciones_Paises_General.pais, equivalencia_usd FROM VW_Direcciones_Paises_General LEFT JOIN VW_Pais_Equivalencia
		ON VW_Direcciones_Paises_General.pais COLLATE Latin1_General_100_CI_AI = VW_Pais_Equivalencia.pais;

CREATE VIEW VW_Personal_Equivalencia AS
	SELECT id_personal, DireccionesPersonal.pais, id_moneda, equivalencia_usd FROM DireccionesPersonal INNER JOIN VW_Pais_Equivalencia
		ON DireccionesPersonal.pais COLLATE Latin1_General_100_CI_AI = VW_Pais_Equivalencia.pais;

CREATE VIEW Vista_Torneos AS
	SELECT T.nombre, T.estado, T.modalidad, T.fecha_inicio, T.ubicacion, V.nombre AS videojuego
		FROM Torneos T INNER JOIN Videojuegos V ON T.id_juego = V.id_juego;

CREATE VIEW Vista_Patrocinios AS
	SELECT T.nombre AS torneo, P.nombre AS patrocinador, TP.monto_aportado, M.nombre AS moneda
	FROM TorneoPatrocinador TP
		INNER JOIN Torneos T ON TP.id_torneo = T.id_torneo
			INNER JOIN Patrocinadores P ON TP.id_patrocinador = P.id_patrocinador
				INNER JOIN Monedas M ON TP.id_moneda = M.id_moneda;

CREATE VIEW Vista_Personal AS
SELECT P.nombre, P.apellido, R.nombre AS rol, D.nombre AS departamento
FROM Personal P
	INNER JOIN Roles R ON P.id_rol = R.id_rol
		INNER JOIN Departamentos D ON R.id_departamento = D.id_departamento;

CREATE OR ALTER VIEW vw_Ganadores_Partidos
AS
SELECT
    p.id_partido,
    p.id_torneo,
    t.nombre AS nombre_torneo,
    t.id_juego,
    t.tipo_juego,
    p.fecha_inicio,
    p.hora_inicio,
    p.primer_competidor,
    p.segundo_competidor,
    p.id_ganador,
    CASE
        WHEN p.id_ganador IS NULL THEN 'Pendiente'
        WHEN p.id_ganador = p.primer_competidor THEN 'Competidor 1'
        WHEN p.id_ganador = p.segundo_competidor THEN 'Competidor 2'
        ELSE 'Ganador fuera de partida'
    END AS rol_ganador,
    p.link_estadisticas
FROM Partidos AS p
INNER JOIN Torneos AS t
    ON p.id_torneo = t.id_torneo;
GO

CREATE OR ALTER VIEW vw_Torneos_Activos_Inactivos
AS
SELECT
    id_torneo,
    id_juego,
    nombre,
    estado,
    modalidad,
    tipo_juego,
    fecha_inicio,
    CASE
        WHEN estado IN ('Cancelado', 'Finalizado', 'Inactivo') THEN 'Inactivo'
        ELSE 'Activo'
    END AS clasificacion_vigencia
FROM Torneos;
GO

CREATE OR ALTER VIEW vw_Equipos_Participantes
AS
WITH PartidosPorEquipo AS (
    SELECT
        id_competidor,
        COUNT(*) AS total_partidos
    FROM (
        SELECT primer_competidor AS id_competidor FROM Partidos
        UNION ALL
        SELECT segundo_competidor AS id_competidor FROM Partidos
    ) AS u
    GROUP BY id_competidor
)
SELECT
    e.id_equipo,
    e.nombre AS nombre_equipo,
    COUNT(DISTINCT ej.numero_cedula) AS jugadores_registrados,
    COALESCE(ppe.total_partidos, 0) AS total_partidos
FROM Equipos AS e
LEFT JOIN EquiposJugadores AS ej
    ON e.id_equipo = ej.id_equipo
LEFT JOIN PartidosPorEquipo AS ppe
    ON e.id_equipo = ppe.id_competidor
GROUP BY
    e.id_equipo,
    e.nombre,
    ppe.total_partidos;
GO

CREATE OR ALTER VIEW vw_Historial_Partidos
AS
SELECT
    p.id_partido,
    p.id_torneo,
    t.nombre AS nombre_torneo,
    t.id_juego,
    t.estado AS estado_torneo,
    p.fecha_inicio,
    p.hora_inicio,
    p.primer_competidor,
    p.segundo_competidor,
    p.id_ganador,
    CASE
        WHEN p.id_ganador IS NULL THEN 'Pendiente'
        ELSE 'Completada'
    END AS estado_partido,
    p.link_estadisticas
FROM Partidos AS p
INNER JOIN Torneos AS t
    ON p.id_torneo = t.id_torneo;
GO

SELECT *
FROM vw_Historial_Partidos
ORDER BY
    fecha_inicio DESC,
    hora_inicio DESC,
    id_partido DESC;

CREATE OR ALTER VIEW vw_Ranking_Jugadores
AS
WITH VictoriasPorCompetidor AS (
    SELECT
        id_ganador,
        COUNT(*) AS victorias
    FROM Partidos
    WHERE id_ganador IS NOT NULL
    GROUP BY id_ganador
)
SELECT
    j.numero_cedula,
    j.nombre_usuario,
    CONCAT(j.nombre_natural, ' ', j.apellido) AS nombre_completo,
    COUNT(DISTINCT ej.id_equipo) AS equipos_vinculados,
    COALESCE(SUM(vc.victorias), 0) AS total_victorias,
    DENSE_RANK() OVER (
        ORDER BY COALESCE(SUM(vc.victorias), 0) DESC, j.nombre_usuario ASC
    ) AS puesto_ranking
FROM Jugadores AS j
LEFT JOIN EquiposJugadores AS ej
    ON j.numero_cedula = ej.numero_cedula
LEFT JOIN VictoriasPorCompetidor AS vc
    ON ej.id_equipo = vc.id_ganador
GROUP BY
    j.numero_cedula,
    j.nombre_usuario,
    j.nombre_natural,
    j.apellido;
GO

SELECT *
FROM vw_Ranking_Jugadores
ORDER BY
    puesto_ranking,
    nombre_usuario;

CREATE OR ALTER VIEW vw_Estadisticas_Equipos
AS
WITH Participaciones AS (
    SELECT
        p.id_partido,
        p.primer_competidor AS id_equipo,
        p.id_ganador
    FROM Partidos AS p
    UNION ALL
    SELECT
        p.id_partido,
        p.segundo_competidor AS id_equipo,
        p.id_ganador
    FROM Partidos AS p
)
SELECT
    e.id_equipo,
    e.nombre AS nombre_equipo,
    COUNT(pa.id_partido) AS partidos_totales,
    SUM(CASE WHEN pa.id_ganador = e.id_equipo THEN 1 ELSE 0 END) AS victorias,
    SUM(
        CASE
            WHEN pa.id_ganador IS NOT NULL AND pa.id_ganador <> e.id_equipo THEN 1
            ELSE 0
        END
    ) AS derrotas,
    SUM(CASE WHEN pa.id_ganador IS NULL THEN 1 ELSE 0 END) AS pendientes,
    CAST(
        CASE
            WHEN SUM(CASE WHEN pa.id_ganador IS NOT NULL THEN 1 ELSE 0 END) = 0 THEN 0.00
            ELSE (
                100.0 * SUM(CASE WHEN pa.id_ganador = e.id_equipo THEN 1 ELSE 0 END)
                / SUM(CASE WHEN pa.id_ganador IS NOT NULL THEN 1 ELSE 0 END)
            )
        END AS DECIMAL(5, 2)
    ) AS porcentaje_victorias
FROM Equipos AS e
LEFT JOIN Participaciones AS pa
    ON e.id_equipo = pa.id_equipo
GROUP BY
    e.id_equipo,
    e.nombre;
GO

SELECT *
FROM vw_Estadisticas_Equipos
ORDER BY
    victorias DESC,
    porcentaje_victorias DESC,
    nombre_equipo;

SELECT * FROM Premios;

CREATE OR ALTER VIEW vw_Asistencia_Presencial
AS
SELECT
    t.id_torneo,
    t.nombre AS nombre_torneo,
    t.fecha_inicio,
    t.estado AS estado_torneo,
    COALESCE(a.asistencias_presencial, 0) AS asistencia_audiencia,
    COUNT(b.id_boleto) AS boletos_vendidos,
    SUM(CASE WHEN b.asistido = 1 THEN 1 ELSE 0 END) AS boletos_marcados_asistidos,
    MIN(b.fecha_compra) AS primera_compra,
    MAX(b.fecha_compra) AS ultima_compra
FROM Torneos AS t
LEFT JOIN Audiencia AS a
    ON t.id_torneo = a.id_torneo
LEFT JOIN Boletos AS b
    ON t.id_torneo = b.id_torneo
GROUP BY
    t.id_torneo,
    t.nombre,
    t.fecha_inicio,
    t.estado,
    a.asistencias_presencial;
GO

SELECT *
FROM vw_Asistencia_Presencial
ORDER BY
    id_torneo;

CREATE OR ALTER VIEW vw_Premios_Entregados
AS
SELECT
    g.id_premio,
    pr.id_torneo,
    t.nombre AS nombre_torneo,
    t.id_juego,
    g.id_participante,
    pr.monto
FROM Ganadores AS g
INNER JOIN Premios AS pr
    ON g.id_premio = pr.id_premio
LEFT JOIN Torneos AS t
    ON pr.id_torneo = t.id_torneo;
GO