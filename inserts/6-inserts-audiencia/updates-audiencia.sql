-- CORRER ESTO CUANDO LAS ENTRADAS DE LAS AUDIENCIAS ESTEN CREADAS

SELECT * FROM Torneos WHERE estado = 'Finalizado';

SELECT Torneos.id_torneo, Audiencia.viewers_twitch, Audiencia.viewers_yt, Audiencia.asistencias_presencial FROM Audiencia INNER JOIN Torneos ON Audiencia.id_torneo = Torneos.id_torneo WHERE Torneos.estado = 'Finalizado';

UPDATE Audiencia SET viewers_twitch = 4450, viewers_yt = 4763 WHERE id_torneo = 1;
UPDATE Audiencia SET viewers_twitch = 4069, viewers_yt = 4810 WHERE id_torneo = 4;
UPDATE Audiencia SET viewers_twitch = 3260, viewers_yt = 1878 WHERE id_torneo = 7;
UPDATE Audiencia SET viewers_twitch = 1658, viewers_yt = 4686 WHERE id_torneo = 10;
UPDATE Audiencia SET viewers_twitch = 558, viewers_yt = 2811 WHERE id_torneo = 13;
UPDATE Audiencia SET viewers_twitch = 4897, viewers_yt = 3307 WHERE id_torneo = 16;
UPDATE Audiencia SET viewers_twitch = 3256, viewers_yt = 3530 WHERE id_torneo = 19;
UPDATE Audiencia SET viewers_twitch = 1264, viewers_yt = 929 WHERE id_torneo = 22;
UPDATE Audiencia SET viewers_twitch = 4892, viewers_yt = 3241 WHERE id_torneo = 25;
UPDATE Audiencia SET viewers_twitch = 1462, viewers_yt = 3180 WHERE id_torneo = 28;
UPDATE Audiencia SET viewers_twitch = 1372, viewers_yt = 2212 WHERE id_torneo = 31;
UPDATE Audiencia SET viewers_twitch = 1960, viewers_yt = 3864 WHERE id_torneo = 34;
UPDATE Audiencia SET viewers_twitch = 656, viewers_yt = 3016 WHERE id_torneo = 37;
UPDATE Audiencia SET viewers_twitch = 1024, viewers_yt = 2158 WHERE id_torneo = 40;
UPDATE Audiencia SET viewers_twitch = 2506, viewers_yt = 3713 WHERE id_torneo = 43;
UPDATE Audiencia SET viewers_twitch = 2083, viewers_yt = 2285 WHERE id_torneo = 46;
UPDATE Audiencia SET viewers_twitch = 1103, viewers_yt = 4280 WHERE id_torneo = 49;