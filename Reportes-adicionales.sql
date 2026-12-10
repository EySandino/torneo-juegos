CREATE OR ALTER VIEW vw_Reporte_Jugadores_Mas_Victorias
AS
WITH VictoriasPorEquipo AS (
    SELECT
        id_ganador AS id_equipo,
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
    COALESCE(SUM(ve.victorias), 0) AS total_victorias,
    DENSE_RANK() OVER (
        ORDER BY COALESCE(SUM(ve.victorias), 0) DESC, j.nombre_usuario ASC
    ) AS ranking_victorias
FROM Jugadores AS j
LEFT JOIN EquiposJugadores AS ej
    ON j.numero_cedula = ej.numero_cedula
LEFT JOIN VictoriasPorEquipo AS ve
    ON ej.id_equipo = ve.id_equipo
GROUP BY
    j.numero_cedula,
    j.nombre_usuario,
    j.nombre_natural,
    j.apellido;
GO

CREATE OR ALTER VIEW vw_Reporte_Equipos_Mejor_Rendimiento
AS
WITH Participaciones AS (
    SELECT
        id_partido,
        primer_competidor AS id_equipo,
        id_ganador
    FROM Partidos
    UNION ALL
    SELECT
        id_partido,
        segundo_competidor AS id_equipo,
        id_ganador
    FROM Partidos
)
SELECT
    e.id_equipo,
    e.nombre AS nombre_equipo,
    COUNT(pa.id_partido) AS partidos_totales,
    SUM(CASE WHEN pa.id_ganador IS NOT NULL THEN 1 ELSE 0 END) AS partidos_resueltos,
    SUM(CASE WHEN pa.id_ganador = e.id_equipo THEN 1 ELSE 0 END) AS victorias,
    SUM(
        CASE
            WHEN pa.id_ganador IS NOT NULL AND pa.id_ganador <> e.id_equipo THEN 1
            ELSE 0
        END
    ) AS derrotas,
    CAST(
        CASE
            WHEN SUM(CASE WHEN pa.id_ganador IS NOT NULL THEN 1 ELSE 0 END) = 0 THEN 0.00
            ELSE (
                100.0 * SUM(CASE WHEN pa.id_ganador = e.id_equipo THEN 1 ELSE 0 END)
                / SUM(CASE WHEN pa.id_ganador IS NOT NULL THEN 1 ELSE 0 END)
            )
        END AS DECIMAL(5, 2)
    ) AS porcentaje_victorias,
    DENSE_RANK() OVER (
        ORDER BY
            CAST(
                CASE
                    WHEN SUM(CASE WHEN pa.id_ganador IS NOT NULL THEN 1 ELSE 0 END) = 0 THEN 0.00
                    ELSE (
                        100.0 * SUM(CASE WHEN pa.id_ganador = e.id_equipo THEN 1 ELSE 0 END)
                        / SUM(CASE WHEN pa.id_ganador IS NOT NULL THEN 1 ELSE 0 END)
                    )
                END AS DECIMAL(5, 2)
            ) DESC,
            SUM(CASE WHEN pa.id_ganador = e.id_equipo THEN 1 ELSE 0 END) DESC
    ) AS ranking_rendimiento
FROM Equipos AS e
LEFT JOIN Participaciones AS pa
    ON e.id_equipo = pa.id_equipo
GROUP BY
    e.id_equipo,
    e.nombre;
GO

CREATE OR ALTER VIEW vw_Reporte_Videojuegos_Mas_Populares
AS
SELECT
    v.id_juego,
    v.nombre AS nombre_videojuego,
    COUNT(DISTINCT t.id_torneo) AS total_torneos,
    COUNT(p.id_partido) AS total_partidos,
    DENSE_RANK() OVER (
        ORDER BY COUNT(DISTINCT t.id_torneo) DESC, COUNT(p.id_partido) DESC, v.id_juego ASC
    ) AS ranking_popularidad
FROM Videojuegos AS v
LEFT JOIN Torneos AS t
    ON v.id_juego = t.id_juego
LEFT JOIN Partidos AS p
    ON t.id_torneo = p.id_torneo
GROUP BY
    v.id_juego,
    v.nombre;
GO

CREATE OR ALTER VIEW vw_Reporte_Premios_Por_Torneo
AS
SELECT
    t.id_torneo,
    t.nombre AS nombre_torneo,
    t.id_juego,
    t.estado AS estado_torneo,
    COUNT(DISTINCT pr.id_premio) AS total_premios_configurados,
    COUNT(g.id_premio) AS total_premios_entregados,
    COALESCE(SUM(DISTINCT pr.monto), 0) AS bolsa_total_torneo,
    COALESCE(SUM(CASE WHEN g.id_premio IS NOT NULL THEN pr.monto ELSE 0 END), 0) AS monto_entregado
FROM Torneos AS t
LEFT JOIN Premios AS pr
    ON t.id_torneo = pr.id_torneo
LEFT JOIN Ganadores AS g
    ON pr.id_premio = g.id_premio
GROUP BY
    t.id_torneo,
    t.nombre,
    t.id_juego,
    t.estado;
GO

CREATE OR ALTER VIEW vw_Reporte_Comparativo_Audiencia
AS
WITH ResumenEventos AS (
    SELECT
        t.id_torneo,
        t.nombre AS nombre_torneo,
        t.id_juego,
        t.estado AS estado_torneo,
        t.fecha_inicio,
        COALESCE(a.asistencias_presencial, 0) AS asistencia_presencial,
        COUNT(b.id_boleto) AS boletos_vendidos,
        SUM(CASE WHEN b.asistido = 1 THEN 1 ELSE 0 END) AS boletos_asistidos
    FROM Torneos AS t
    LEFT JOIN Audiencia AS a
        ON t.id_torneo = a.id_torneo
    LEFT JOIN Boletos AS b
        ON t.id_torneo = b.id_torneo
    GROUP BY
        t.id_torneo,
        t.nombre,
        t.id_juego,
        t.estado,
        t.fecha_inicio,
        a.asistencias_presencial
)
SELECT
    id_torneo,
    nombre_torneo,
    id_juego,
    estado_torneo,
    fecha_inicio,
    asistencia_presencial,
    boletos_vendidos,
    boletos_asistidos,
    CAST(AVG(CAST(asistencia_presencial AS DECIMAL(10, 2))) OVER () AS DECIMAL(10, 2)) AS promedio_asistencia_eventos,
    asistencia_presencial - CAST(AVG(CAST(asistencia_presencial AS DECIMAL(10, 2))) OVER () AS DECIMAL(10, 2)) AS diferencia_vs_promedio,
    DENSE_RANK() OVER (
        ORDER BY asistencia_presencial DESC, boletos_vendidos DESC, id_torneo ASC
    ) AS ranking_asistencia
FROM ResumenEventos;
GO

-- 1. Jugadores con más victorias
SELECT *
FROM vw_Reporte_Jugadores_Mas_Victorias
ORDER BY ranking_victorias, nombre_usuario;

-- 2. Equipos con mejor rendimiento
SELECT *
FROM vw_Reporte_Equipos_Mejor_Rendimiento
ORDER BY ranking_rendimiento, nombre_equipo;

-- 3. Videojuegos más populares
SELECT *
FROM vw_Reporte_Videojuegos_Mas_Populares
ORDER BY ranking_popularidad, id_juego;

-- 4. Premios entregados por torneo
SELECT *
FROM vw_Reporte_Premios_Por_Torneo
ORDER BY monto_entregado DESC, id_torneo;

-- 5. Comparativo de audiencia entre eventos
SELECT *
FROM vw_Reporte_Comparativo_Audiencia
ORDER BY ranking_asistencia, id_torneo;