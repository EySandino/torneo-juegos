CREATE TRIGGER TR_Moneda_Patrocinio ON PatrocinadoesTorneos INSTEAD OF INSERT AS
BEGIN
	INSERT INTO PatrocinadoesTorneos (id_torneo, id_patrocinador, id_moneda, monto_aportado)
		SELECT id_torneo, id_patrocinador, 'USD', monto_aportado FROM inserted;
END;

CREATE TRIGGER TR_Coversiones_Premio ON Premios INSTEAD OF INSERT AS
BEGIN
	INSERT INTO Premios (id_torneo, tipo_premio, id_moneda, monto, bienes_ganados)
		SELECT inserted.id_torneo, inserted.tipo_premio,
		CASE
			WHEN inserted.monto IS NULL THEN NULL
			WHEN VW_Torneo_Equivalencia.pais IS NULL THEN 'USD'
			ELSE VW_Torneo_Equivalencia.id_moneda
		END,
		CASE
			WHEN inserted.monto IS NULL THEN NULL
			ELSE CAST(inserted.monto * VW_Torneo_Equivalencia.equivalencia_usd AS DECIMAL(18,2))
		END,
		bienes_ganados
		FROM inserted INNER JOIN VW_Torneo_Equivalencia ON inserted.id_torneo = VW_Torneo_Equivalencia.id_torneo;
END;

CREATE TRIGGER TR_Conversiones_Salarios ON Salario INSTEAD OF INSERT AS
BEGIN
	INSERT INTO Salario (id_personal, id_moneda, monto, frecuencia_pago)
		SELECT
			inserted.id_personal,
			VW_Personal_Equivalencia.id_moneda,
			CAST(inserted.monto * VW_Personal_Equivalencia.equivalencia_usd AS DECIMAL(18,2)),
			inserted.frecuencia_pago
		FROM inserted INNER JOIN VW_Personal_Equivalencia ON inserted.id_personal = VW_Personal_Equivalencia.id_personal;
END;

CREATE TRIGGER TR_Asignar_Activo ON ActivosTorneo AFTER INSERT AS
BEGIN
    UPDATE Inventario
        SET cantidad_disponible = cantidad_disponible - 1
        WHERE numero_serie IN (SELECT numero_serie FROM inserted);
END;

CREATE TRIGGER TR_Auditoria_Salario ON Salario AFTER UPDATE AS
BEGIN
    INSERT INTO AuditoriaSalario (id_personal, monto_anterior, monto_nuevo, fecha)
        SELECT I.id_personal, D.monto, I.monto, GETDATE()
        FROM inserted I
            INNER JOIN deleted D ON I.id_personal = D.id_personal;
END;