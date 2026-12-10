CREATE OR ALTER VIEW vw_Reporte_General_Jugadores
AS
SELECT
    j.numero_cedula,
    j.nombre_usuario,
    j.nombre_natural,
    j.apellido,
    CONCAT(j.nombre_natural, ' ', j.apellido) AS nombre_completo,
    j.telefono,
    j.correo,
    j.fecha_nacimiento,
    DATEDIFF(YEAR, j.fecha_nacimiento, CAST(GETDATE() AS DATE))
        - CASE
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, j.fecha_nacimiento, CAST(GETDATE() AS DATE)), j.fecha_nacimiento) > CAST(GETDATE() AS DATE)
            THEN 1 ELSE 0
          END AS edad,
    d.pais,
    d.estado,
    d.ciudad,
    d.direccion_exacta,
    d.cod_postal
FROM Jugadores AS j
LEFT JOIN DireccionesJugadores AS d
    ON j.numero_cedula = d.numero_cedula;
GO

CREATE OR ALTER VIEW vw_Reporte_Equipos_Inscritos
AS
SELECT
    e.id_equipo,
    e.nombre AS nombre_equipo,
    COUNT(ej.numero_cedula) AS total_jugadores_inscritos,
    CASE
        WHEN COUNT(ej.numero_cedula) = 0 THEN 'Sin jugadores'
        ELSE 'Con jugadores'
    END AS estado_plantilla
FROM Equipos AS e
LEFT JOIN EquiposJugadores AS ej
    ON e.id_equipo = ej.id_equipo
GROUP BY
    e.id_equipo,
    e.nombre;
GO

CREATE OR ALTER VIEW vw_Reporte_Torneos_Activos
AS
SELECT
    id_torneo,
    id_juego,
    nombre AS nombre_torneo,
    estado,
    modalidad,
    tipo_juego,
    fecha_inicio
FROM Torneos
WHERE estado NOT IN ('Cancelado', 'Finalizado', 'Inactivo');
GO

CREATE OR ALTER VIEW vw_Reporte_Resultados_Partidas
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
        WHEN p.id_ganador = p.primer_competidor THEN 'Gana Competidor 1'
        WHEN p.id_ganador = p.segundo_competidor THEN 'Gana Competidor 2'
        ELSE 'Registrado'
    END AS resultado_partida,
    p.link_estadisticas
FROM Partidos AS p
INNER JOIN Torneos AS t
    ON p.id_torneo = t.id_torneo;
GO

CREATE OR ALTER VIEW vw_Reporte_Premios_Otorgados
AS
SELECT
    g.id_premio,
    pr.id_torneo,
    t.nombre AS nombre_torneo,
    t.id_juego,
    t.estado AS estado_torneo,
    g.id_participante,
    pr.monto AS monto_otorgado
FROM Ganadores AS g
INNER JOIN Premios AS pr
    ON g.id_premio = pr.id_premio
LEFT JOIN Torneos AS t
    ON pr.id_torneo = t.id_torneo;
GO

CREATE OR ALTER VIEW vw_Reporte_Patrocinadores
AS
SELECT
    pt.id_torneo,
    t.nombre AS nombre_torneo,
    t.id_juego,
    t.estado AS estado_torneo,
    pt.id_patrocinador,
    p.nombre AS nombre_patrocinador,
    pt.id_moneda,
    m.nombre AS nombre_moneda,
    pt.monto_aportado
FROM PatrocinadoesTorneos AS pt
INNER JOIN Patrocinadores AS p
    ON pt.id_patrocinador = p.id_patrocinador
LEFT JOIN Torneos AS t
    ON pt.id_torneo = t.id_torneo
LEFT JOIN Monedas AS m
    ON pt.id_moneda = m.id_moneda;
GO
CREATE OR ALTER VIEW vw_Reporte_Torneos_Cancelados
AS
SELECT
    t.id_torneo,
    t.id_juego,
    t.nombre AS nombre_torneo,
    t.estado,
    t.modalidad,
    t.tipo_juego,
    t.fecha_inicio,
    COUNT(p.id_partido) AS total_partidos_asociados
FROM Torneos AS t
LEFT JOIN Partidos AS p
    ON t.id_torneo = p.id_torneo
WHERE t.estado = 'Cancelado'
GROUP BY
    t.id_torneo,
    t.id_juego,
    t.nombre,
    t.estado,
    t.modalidad,
    t.tipo_juego,
    t.fecha_inicio;
GO

CREATE OR ALTER VIEW vw_Historial_Competencias
AS
WITH PartidosResumen AS (
    SELECT
        id_torneo,
        COUNT(*) AS total_partidos,
        SUM(CASE WHEN id_ganador IS NOT NULL THEN 1 ELSE 0 END) AS partidas_resueltas,
        SUM(CASE WHEN id_ganador IS NULL THEN 1 ELSE 0 END) AS partidas_pendientes,
        MIN(fecha_inicio) AS primera_partida,
        MAX(fecha_inicio) AS ultima_partida
    FROM Partidos
    GROUP BY id_torneo
),
PremiosResumen AS (
    SELECT
        pr.id_torneo,
        COUNT(g.id_premio) AS premios_otorgados,
        COALESCE(SUM(pr.monto), 0) AS monto_total_premios
    FROM Premios AS pr
    LEFT JOIN Ganadores AS g
        ON pr.id_premio = g.id_premio
    GROUP BY pr.id_torneo
)
SELECT
    t.id_torneo,
    t.id_juego,
    t.nombre AS nombre_torneo,
    t.tipo_juego,
    t.modalidad,
    t.estado AS estado_torneo,
    t.fecha_inicio AS fecha_inicio_torneo,
    COALESCE(pr_res.total_partidos, 0) AS total_partidos,
    COALESCE(pr_res.partidas_resueltas, 0) AS partidas_resueltas,
    COALESCE(pr_res.partidas_pendientes, 0) AS partidas_pendientes,
    pr_res.primera_partida,
    pr_res.ultima_partida,
    COALESCE(pm_res.premios_otorgados, 0) AS premios_otorgados,
    COALESCE(pm_res.monto_total_premios, 0) AS monto_total_premios
FROM Torneos AS t
LEFT JOIN PartidosResumen AS pr_res
    ON t.id_torneo = pr_res.id_torneo
LEFT JOIN PremiosResumen AS pm_res
    ON t.id_torneo = pm_res.id_torneo;
GO