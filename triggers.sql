-- Agrega automaticamente la moneda USD para cada insersion de patrocinio. Toda suma aportada por un patrocinador será en dolares

CREATE TRIGGER TR_Moneda_Patrocinio ON PatrocinadoesTorneos INSTEAD OF INSERT AS
BEGIN
	INSERT INTO PatrocinadoesTorneos (id_torneo, id_patrocinador, id_moneda, monto_aportado)
		SELECT id_torneo, id_patrocinador, 'USD', monto_aportado FROM inserted;
END;

-- Realiza la conversion del premio a la moneda respectiva segun el pais donde se realiza el torneo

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

-- Realiza la conversion del salario del empleado segun el pais donde este viva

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

-- Genera boletos automaticamente cuando un torneo se cree

CREATE TRIGGER TR_Creacion_Boletos ON Torneos AFTER INSERT AS
BEGIN
	WITH NumeroBoletos AS (SELECT 1 AS n UNION ALL SELECT n + 1 FROM NumeroBoletos WHERE n < 20)
	
	INSERT INTO Boletos (id_torneo, precio, nombre_espectador, apellido_espectador, correo_espectador, fecha_compra, asistido)
		SELECT inserted.id_torneo, 20.00, NULL, NULL, NULL, NULL, NULL
			FROM inserted CROSS JOIN NumeroBoletos OPTION (MAXRECURSION 20);
END;

-- Genera la entrada para la tabla de audiencia por cada torneo creado
CREATE TRIGGER TR_Generar_Audiencia ON Torneos AFTER INSERT AS
BEGIN
	INSERT INTO Audiencia (id_torneo, viewers_twitch, viewers_yt, asistencias_presencial)
		SELECT inserted.id_torneo, 0, 0, 0 FROM inserted
END;

-- Suma la cantidad de asistencias presenciales por cada persona que compra va al evento
CREATE OR ALTER TRIGGER TR_Suma_Asistencia ON Boletos AFTER UPDATE AS
BEGIN
    UPDATE Audiencia SET Audiencia.asistencias_presencial = Audiencia.asistencias_presencial + 1
		FROM Audiencia INNER JOIN inserted ON Audiencia.id_torneo = inserted.id_torneo INNER JOIN deleted ON inserted.id_boleto = deleted.id_boleto
			WHERE inserted.asistido = 1 AND (deleted.asistido IS NULL OR deleted.asistido <> 1);
END;