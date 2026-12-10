IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Torneos_id_juego' AND object_id = OBJECT_ID('dbo.Torneos'))
    CREATE NONCLUSTERED INDEX IX_Torneos_id_juego ON dbo.Torneos(id_juego);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_PatrocinadoesTorneos_id_torneo' AND object_id = OBJECT_ID('dbo.PatrocinadoesTorneos'))
    CREATE NONCLUSTERED INDEX IX_PatrocinadoesTorneos_id_torneo ON dbo.PatrocinadoesTorneos(id_torneo);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_PatrocinadoesTorneos_id_patrocinador' AND object_id = OBJECT_ID('dbo.PatrocinadoesTorneos'))
    CREATE NONCLUSTERED INDEX IX_PatrocinadoesTorneos_id_patrocinador ON dbo.PatrocinadoesTorneos(id_patrocinador);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_PatrocinadoesTorneos_id_moneda' AND object_id = OBJECT_ID('dbo.PatrocinadoesTorneos'))
    CREATE NONCLUSTERED INDEX IX_PatrocinadoesTorneos_id_moneda ON dbo.PatrocinadoesTorneos(id_moneda);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ActivosTorneo_numero_serie' AND object_id = OBJECT_ID('dbo.ActivosTorneo'))
    CREATE NONCLUSTERED INDEX IX_ActivosTorneo_numero_serie ON dbo.ActivosTorneo(numero_serie);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ActivosTorneo_id_torneo' AND object_id = OBJECT_ID('dbo.ActivosTorneo'))
    CREATE NONCLUSTERED INDEX IX_ActivosTorneo_id_torneo ON dbo.ActivosTorneo(id_torneo);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Participantes_id_torneo' AND object_id = OBJECT_ID('dbo.Participantes'))
    CREATE NONCLUSTERED INDEX IX_Participantes_id_torneo ON dbo.Participantes(id_torneo);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Participantes_id_equipo' AND object_id = OBJECT_ID('dbo.Participantes'))
    CREATE NONCLUSTERED INDEX IX_Participantes_id_equipo ON dbo.Participantes(id_equipo);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Participantes_numero_cedula' AND object_id = OBJECT_ID('dbo.Participantes'))
    CREATE NONCLUSTERED INDEX IX_Participantes_numero_cedula ON dbo.Participantes(numero_cedula);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Partidos_id_torneo' AND object_id = OBJECT_ID('dbo.Partidos'))
    CREATE NONCLUSTERED INDEX IX_Partidos_id_torneo ON dbo.Partidos(id_torneo);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Partidos_primer_competidor' AND object_id = OBJECT_ID('dbo.Partidos'))
    CREATE NONCLUSTERED INDEX IX_Partidos_primer_competidor ON dbo.Partidos(primer_competidor);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Partidos_segundo_competidor' AND object_id = OBJECT_ID('dbo.Partidos'))
    CREATE NONCLUSTERED INDEX IX_Partidos_segundo_competidor ON dbo.Partidos(segundo_competidor);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Premios_id_torneo' AND object_id = OBJECT_ID('dbo.Premios'))
    CREATE NONCLUSTERED INDEX IX_Premios_id_torneo ON dbo.Premios(id_torneo);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Premios_id_moneda' AND object_id = OBJECT_ID('dbo.Premios'))
    CREATE NONCLUSTERED INDEX IX_Premios_id_moneda ON dbo.Premios(id_moneda);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Ganadores_id_participante' AND object_id = OBJECT_ID('dbo.Ganadores'))
    CREATE NONCLUSTERED INDEX IX_Ganadores_id_participante ON dbo.Ganadores(id_participante);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Ganadores_id_premio' AND object_id = OBJECT_ID('dbo.Ganadores'))
    CREATE NONCLUSTERED INDEX IX_Ganadores_id_premio ON dbo.Ganadores(id_premio);
GO