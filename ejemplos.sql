EXEC sp_InsertarJugadorConDireccion
    @numero_cedula    = '101010152',
    @nombre_usuario   = 'ValkyrieCR',
    @nombre_natural   = 'Sofia',
    @apellido         = 'Vargas',
    @telefono         = '8888-1152',
    @correo           = 'sofia.vargas@mail.com',
    @fecha_nacimiento = '1999-03-24',
    @cod_postal       = '40104',
    @pais             = 'Costa Rica',
    @estado           = 'Heredia',
    @ciudad           = 'Barreal',
    @direccion_exacta = '150m este de la plaza';

EXEC sp_CrearEquipo
    @nombre = 'Crimson Valkyries';

EXEC sp_CrearTorneo
    @nombre       = 'Copa Heredia Apertura',
    @fecha_inicio = '2026-05-01',
    @estado       = 'Programado';

EXEC sp_CrearTorneo
    @id_juego     = 'VAL',
    @nombre       = 'Copa Heredia Apertura',
    @estado       = 'Programado',
    @modalidad    = 'Eliminacion Directa',
    @tipo_juego   = 'Por Equipos',
    @fecha_inicio = '2026-05-01';

EXEC sp_ProgramarPartido
    @id_torneo          = 1,
    @fecha_inicio       = '2026-01-25',
    @hora_inicio        = '19:00:00',
    @primer_competidor  = 623,
    @segundo_competidor = 624,
    @link_estadisticas  = 'https://stats.example.com/p51';

SELECT id_partido, rol_ganador FROM vw_Ganadores_Partidos;

-- Reprogramar torneo a una nueva fecha
EXEC sp_ActualizarEstadoTorneo
    @id_torneo          = 2,
    @nuevo_estado       = 'Reprogramado',
    @nueva_fecha_inicio = '2026-06-05';

-- Cancelar torneo sin cambiar la fecha registrada
EXEC sp_ActualizarEstadoTorneo
    @id_torneo          = 3,
    @nuevo_estado       = 'Cancelado',
    @nueva_fecha_inicio = NULL;

SELECT * FROM vw_Torneos_Activos_Inactivos;

SELECT * FROM vw_Equipos_Participantes;

SELECT * FROM vw_Historial_Partidos;

SELECT * FROM vw_Ranking_Jugadores;

SELECT * FROM vw_Estadisticas_Equipos;

SELECT * FROM vw_Asistencia_Presencial;

SELECT * FROM vw_Premios_Entregados;

-- 1. Reporte general de jugadores
SELECT *
FROM vw_Reporte_General_Jugadores
ORDER BY nombre_usuario;

-- 2. Reporte de equipos inscritos
SELECT *
FROM vw_Reporte_Equipos_Inscritos
ORDER BY id_equipo;

-- 3. Reporte de torneos activos
SELECT *
FROM vw_Reporte_Torneos_Activos
ORDER BY fecha_inicio, id_torneo;

-- 4. Reporte de resultados de partidas
SELECT *
FROM vw_Reporte_Resultados_Partidas
ORDER BY fecha_inicio DESC, hora_inicio DESC, id_partido DESC;

-- 5. Reporte de premios otorgados
SELECT *
FROM vw_Reporte_Premios_Otorgados
ORDER BY id_torneo, id_premio, id_participante;

-- 6. Reporte de patrocinadores
SELECT *
FROM vw_Reporte_Patrocinadores
ORDER BY id_torneo, id_patrocinador, id_moneda;

-- 7. Reporte de torneos cancelados
SELECT *
FROM vw_Reporte_Torneos_Cancelados
ORDER BY fecha_inicio DESC, id_torneo;

-- 8. Historial de competencias
SELECT *
FROM vw_Historial_Competencias
ORDER BY fecha_inicio_torneo DESC, id_torneo DESC;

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