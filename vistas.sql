CREATE VIEW VW_Pais_Equivalencia AS
	SELECT Monedas.id_moneda,pais, equivalencia_usd FROM Monedas INNER JOIN Conversiones ON Monedas.id_moneda = Conversiones.id_moneda;

CREATE VIEW VW_Direcciones_Paises_General AS
	SELECT Torneos.id_torneo, pais FROM Torneos LEFT JOIN DireccionesTorneos ON Torneos.id_torneo = DireccionesTorneos.id_torneo;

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