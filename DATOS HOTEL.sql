USE tranquidescanso;
SHOW TABLES;
SELECT * FROM categoria_hotel;
SELECT * FROM hotel;
SELECT * FROM habitacion;
SELECT * FROM huesped;
SELECT * FROM reserva;
SELECT * FROM pago;

SELECT 
    h.nombre AS hotel,
    h.ciudad,
    h.numero_estrellas,
    c.nombre AS categoria
FROM hotel h
JOIN categoria_hotel c
    ON h.FK_id_categoria = c.PK_id_categoria;

SELECT
    r.PK_id_reserva,
    SUM(p.monto) AS total_pagado
FROM reserva r
JOIN pago p
    ON r.PK_id_reserva = p.FK_id_reserva
GROUP BY r.PK_id_reserva;



SELECT
    r.PK_id_reserva,
    h.nombre,
    h.apellido,
    r.fecha_entrada,
    r.fecha_salida,
    r.estado
FROM reserva r
JOIN huesped h
    ON r.FK_id_huesped = h.PK_id_huesped;

SELECT
    p.PK_id_pago,
    p.monto,
    p.fecha_pago,
    r.PK_id_reserva
FROM pago p
JOIN reserva r
    ON p.FK_id_reserva = r.PK_id_reserva;

SELECT
    r.PK_id_reserva,
    s.nombre_servicio,
    cs.cantidad,
    cs.valor_total
FROM consumo_servicio cs
JOIN servicio s
    ON cs.FK_id_servicio = s.PK_id_servicio
JOIN reserva r
    ON cs.FK_id_reserva = r.PK_id_reserva;

SELECT
    r.PK_id_reserva,
    SUM(p.monto) AS total_pagado
FROM reserva r
JOIN pago p
    ON r.PK_id_reserva = p.FK_id_reserva
GROUP BY r.PK_id_reserva;


INSERT INTO categoria_hotel (nombre, descripcion) VALUES
('Económico', 'Hotel de bajo costo'),
('Turista', 'Hotel estándar para viajeros'),
('Lujo', 'Hotel de alta gama con servicios premium');

INSERT INTO hotel
(nombre, direccion, telefono, numero_estrellas, FK_id_categoria)
VALUES
('Hotel Tranquidescanso Centro', 'Cra 10 #15-30', '6011234567', 3, 2),
('Hotel Tranquidescanso Premium', 'Av 68 #80-12', '6017654321', 5, 3);


INSERT INTO habitacion 
(FK_id_hotel, numero, tipo, estado, tarifa_diaria, capacidad)
VALUES
(1, '101', 'Sencilla', 'disponible', 120000, 1),
(1, '102', 'Doble', 'disponible', 180000, 2),
(2, '201', 'Suite', 'disponible', 350000, 3),
(2, '202', 'Suite Presidencial', 'disponible', 600000, 4);

INSERT INTO huesped (nombre, apellido, documento_identidad, telefono, email) VALUES
('Juan', 'Camacho', '1010123456', '3105551111', 'juan.camacho@mail.com'),
('Laura', 'Martínez', '1020789456', '3116662222', 'laura.m@mail.com');

INSERT INTO agencia_viaje (nombre, direccion, telefono) VALUES
('Viajes Colombia', 'Cra 7 #45-20', '6014443322'),
('Mundo Travel', 'Calle 93 #12-45', '6018889999');

INSERT INTO reserva
(fecha_reserva, fecha_entrada, fecha_salida, estado, FK_id_huesped, FK_id_agencia)
VALUES
('2025-09-01', '2025-09-10', '2025-09-15', 'confirmada', 1, 1),
('2025-09-05', '2025-09-20', '2025-09-22', 'pendiente', 2, 2);


INSERT INTO reserva_habitacion (FK_id_reserva, FK_id_habitacion) VALUES
(1, 1),
(1, 2),
(2, 3);

INSERT INTO pago (fecha_pago, monto, tipo_pago, FK_id_reserva) VALUES
('2025-09-01', 600000, 'Tarjeta Crédito', 1),
('2025-09-05', 350000, 'Transferencia', 2);


INSERT INTO servicio (nombre_servicio, descripcion, valor_unitario) VALUES
('Desayuno', 'Desayuno buffet', 25000),
('Spa', 'Acceso a zona de spa', 80000),
('Lavandería', 'Servicio de lavandería', 20000);


INSERT INTO consumo_servicio
(FK_id_reserva, FK_id_servicio, fecha_consumo, cantidad, valor_total)
VALUES
(1, 1, '2025-09-11', 2, 50000),
(1, 2, '2025-09-12', 1, 80000),
(2, 1, '2025-09-21', 3, 75000);


INSERT INTO registro_huesped
(fecha_llegada, fecha_salida, FK_id_huesped, FK_id_reserva)
VALUES
('2025-09-10', '2025-09-15', 1, 1),
('2025-09-20', '2025-09-22', 2, 2);
