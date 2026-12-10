CREATE TABLE Boletos (
	id_boleto INT IDENTITY PRIMARY KEY,
	id_torneo INT NOT NULL,
	precio DECIMAL(18,2),
	
	nombre_espectador VARCHAR(30),
	apellido_espectador VARCHAR(30),
	correo_espectador VARCHAR(100),

	fecha_compra DATETIME2,
	asistido BIT

	CONSTRAINT FK_Boleto_Torneo FOREIGN KEY (id_torneo) REFERENCES Torneos(id_torneo)
);

CREATE TABLE Audiencia (
	id_torneo INT NOT NULL,

	viewers_twitch INT,
	viewers_yt INT,
	asistencias_presencial INT,

	CONSTRAINT FK_Audiencia_Torneo FOREIGN KEY (id_torneo) REFERENCES Torneos(id_torneo)
);

