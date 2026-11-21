IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Permisos_id_categoria' AND object_id = OBJECT_ID('dbo.Permisos'))
    CREATE NONCLUSTERED INDEX IX_Permisos_id_categoria ON dbo.Permisos(id_categoria);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Roles_id_departamento' AND object_id = OBJECT_ID('dbo.Roles'))
    CREATE NONCLUSTERED INDEX IX_Roles_id_departamento ON dbo.Roles(id_departamento);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_RolPermiso_id_rol' AND object_id = OBJECT_ID('dbo.RolPermiso'))
    CREATE NONCLUSTERED INDEX IX_RolPermiso_id_rol ON dbo.RolPermiso(id_rol);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_RolPermiso_id_permiso' AND object_id = OBJECT_ID('dbo.RolPermiso'))
    CREATE NONCLUSTERED INDEX IX_RolPermiso_id_permiso ON dbo.RolPermiso(id_permiso);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Personal_id_rol' AND object_id = OBJECT_ID('dbo.Personal'))
    CREATE NONCLUSTERED INDEX IX_Personal_id_rol ON dbo.Personal(id_rol);
GO


IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Salario_id_moneda' AND object_id = OBJECT_ID('dbo.Salario'))
    CREATE NONCLUSTERED INDEX IX_Salario_id_moneda ON dbo.Salario(id_moneda);
GO