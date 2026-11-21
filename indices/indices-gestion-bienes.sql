IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Inventario_id_categoria' AND object_id = OBJECT_ID('dbo.Inventario'))
    CREATE NONCLUSTERED INDEX IX_Inventario_id_categoria ON dbo.Inventario(id_categoria);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_BienesDonados_id_patrocinador' AND object_id = OBJECT_ID('dbo.BienesDonados'))
    CREATE NONCLUSTERED INDEX IX_BienesDonados_id_patrocinador ON dbo.BienesDonados(id_patrocinador);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_BienesDonados_numero_serie' AND object_id = OBJECT_ID('dbo.BienesDonados'))
    CREATE NONCLUSTERED INDEX IX_BienesDonados_numero_serie ON dbo.BienesDonados(numero_serie);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AlmacenesInventario_id_almacen' AND object_id = OBJECT_ID('dbo.AlmacenesInventario'))
    CREATE NONCLUSTERED INDEX IX_AlmacenesInventario_id_almacen ON dbo.AlmacenesInventario(id_almacen);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AlmacenesInventario_numero_serie' AND object_id = OBJECT_ID('dbo.AlmacenesInventario'))
    CREATE NONCLUSTERED INDEX IX_AlmacenesInventario_numero_serie ON dbo.AlmacenesInventario(numero_serie);
GO
