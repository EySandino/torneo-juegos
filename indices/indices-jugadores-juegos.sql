IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Videojuegos_id_categoria' AND object_id = OBJECT_ID('dbo.Videojuegos'))
    CREATE NONCLUSTERED INDEX IX_Videojuegos_id_categoria ON dbo.Videojuegos(id_categoria);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_DireccionesJugadores_numero_cedula' AND object_id = OBJECT_ID('dbo.DireccionesJugadores'))
    CREATE NONCLUSTERED INDEX IX_DireccionesJugadores_numero_cedula ON dbo.DireccionesJugadores(numero_cedula);
GO