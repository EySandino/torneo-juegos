SELECT DISTINCT pais FROM DireccionesTorneos;
SELECT pais FROM Monedas;
SELECT * FROM Premios;

DROP TABLE Premios;

SELECT * FROM DireccionesTorneos;
SELECT * FROM Premios;
SELECT * FROM Torneos;
SELECT * FROM Conversiones;

SELECT * FROM VW_Paises_Torneos;

SELECT TOP 2 id_moneda, pais FROM Monedas;
SELECT * FROM Monedas;
SELECT * FROM Premios;
SELECT * FROM Torneos;

DELETE FROM Premios;

INSERT INTO Premios (id_torneo, tipo_premio, monto, bienes_ganados) VALUES (1, 'primer lugar', 500, 'un NIGGA');

