-- DDL - Modelo relacional TRANQUIDESCANSO S.A.
CREATE DATABASE IF NOT EXISTS tranquidescanso;
USE tranquidescanso;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS registro_huesped;
DROP TABLE IF EXISTS registro_llegada;
DROP TABLE IF EXISTS reserva_habitacion;
DROP TABLE IF EXISTS consumo_servicio;
DROP TABLE IF EXISTS pago;
DROP TABLE IF EXISTS reserva;
DROP TABLE IF EXISTS servicio;
DROP TABLE IF EXISTS habitacion;
DROP TABLE IF EXISTS hotel;
DROP TABLE IF EXISTS categoria_hotel;
DROP TABLE IF EXISTS agencia_viaje;
DROP TABLE IF EXISTS huesped;


SET FOREIGN_KEY_CHECKS = 1;

-- 1) CATEGORIA_HOTEL (tabla maestra)
CREATE TABLE categoria_hotel (
  PK_id_categoria INT NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(100) NOT NULL,
  descripcion TEXT,
  PRIMARY KEY (PK_id_categoria),
  UNIQUE KEY uq_categoria_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2) HOTEL (tabla maestra)
CREATE TABLE hotel (
  PK_id_hotel INT NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(150) NOT NULL,
  direccion VARCHAR(250),
  telefono VARCHAR(30),
  email VARCHAR(120),
  ciudad VARCHAR(80),
  numero_estrellas TINYINT, -- 1..5
  FK_id_categoria INT NOT NULL,
  PRIMARY KEY (PK_id_hotel),
  INDEX idx_hotel_categoria (FK_id_categoria),
  CONSTRAINT chk_hotel_estrellas CHECK (numero_estrellas BETWEEN 1 AND 5),
  CONSTRAINT fk_hotel_categoria FOREIGN KEY (FK_id_categoria)
    REFERENCES categoria_hotel (PK_id_categoria)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3) HUESPED (tabla maestra)
CREATE TABLE huesped (
  PK_id_huesped INT NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(80) NOT NULL,
  apellido VARCHAR(80),
  tipo_doc VARCHAR(10),
  documento_identidad VARCHAR(50) NOT NULL,
  telefono VARCHAR(30),
  direccion VARCHAR(200),
  email VARCHAR(120),
  fecha_nacimiento DATE,
  PRIMARY KEY (PK_id_huesped),
  UNIQUE KEY uq_huesped_documento (documento_identidad)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4) AGENCIA_VIAJE (tabla maestra)
CREATE TABLE agencia_viaje (
  PK_id_agencia INT NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(150) NOT NULL,
  direccion VARCHAR(250),
  telefono VARCHAR(30),
  email VARCHAR(120),
  identificacion VARCHAR(50),
  PRIMARY KEY (PK_id_agencia),
  UNIQUE KEY uq_agencia_identificacion (identificacion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5) HABITACION (tabla maestra)
CREATE TABLE habitacion (
  PK_id_habitacion INT NOT NULL AUTO_INCREMENT,
  FK_id_hotel INT NOT NULL,
  numero VARCHAR(20) NOT NULL,
  tipo VARCHAR(60),
  estado VARCHAR(30) DEFAULT 'disponible',
  tarifa_diaria DECIMAL(10,2) DEFAULT 0.00,
  capacidad TINYINT DEFAULT 1,
  PRIMARY KEY (PK_id_habitacion),
  INDEX idx_habitacion_hotel (FK_id_hotel),
  UNIQUE KEY uq_habitacion_numero_hotel (FK_id_hotel, numero),
  CONSTRAINT fk_habitacion_hotel FOREIGN KEY (FK_id_hotel)
    REFERENCES hotel (PK_id_hotel)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6) SERVICIO (tabla maestra)
CREATE TABLE servicio (
  PK_id_servicio INT NOT NULL AUTO_INCREMENT,
  nombre_servicio VARCHAR(150) NOT NULL,
  descripcion TEXT,
  valor_unitario DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  FK_id_hotel INT NULL,
  PRIMARY KEY (PK_id_servicio),
  INDEX idx_servicio_hotel (FK_id_hotel),
  CONSTRAINT fk_servicio_hotel FOREIGN KEY (FK_id_hotel)
    REFERENCES hotel (PK_id_hotel)
    ON UPDATE CASCADE
    ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7) RESERVA (tabla transaccional)
CREATE TABLE reserva (
  PK_id_reserva INT NOT NULL AUTO_INCREMENT,
  fecha_reserva DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fecha_entrada DATE NOT NULL,
  fecha_salida DATE NOT NULL,
  valor_total DECIMAL(12,2) DEFAULT 0.00,
  estado ENUM('pendiente','confirmada','cancelada','no_show','finalizada') NOT NULL DEFAULT 'pendiente',
  numero_personas SMALLINT DEFAULT 1,
  medio_reserva VARCHAR(60), -- 'directa','agencia','online', etc.
  FK_id_huesped INT NOT NULL,
  FK_id_agencia INT NULL,
  FK_id_hotel INT NULL,
  PRIMARY KEY (PK_id_reserva),
  INDEX idx_reserva_huesped (FK_id_huesped),
  INDEX idx_reserva_agencia (FK_id_agencia),
  INDEX idx_reserva_hotel (FK_id_hotel),
  CONSTRAINT fk_reserva_huesped FOREIGN KEY (FK_id_huesped)
    REFERENCES huesped (PK_id_huesped)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_reserva_agencia FOREIGN KEY (FK_id_agencia)
    REFERENCES agencia_viaje (PK_id_agencia)
    ON UPDATE CASCADE
    ON DELETE SET NULL,
  CONSTRAINT fk_reserva_hotel FOREIGN KEY (FK_id_hotel)
    REFERENCES hotel (PK_id_hotel)
    ON UPDATE CASCADE
    ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8) RESERVA_HABITACION (tabla asociativa N:M)
CREATE TABLE reserva_habitacion (
  PK_id_reserva_habitacion INT NOT NULL AUTO_INCREMENT,
  FK_id_reserva INT NOT NULL,
  FK_id_habitacion INT NOT NULL,
  precio_noche DECIMAL(10,2) DEFAULT NULL,
  PRIMARY KEY (PK_id_reserva_habitacion),
  UNIQUE KEY uq_reserva_habitacion (FK_id_reserva, FK_id_habitacion),
  INDEX idx_reservahab_reserva (FK_id_reserva),
  INDEX idx_reservahab_habitacion (FK_id_habitacion),
  CONSTRAINT fk_reservahab_reserva FOREIGN KEY (FK_id_reserva)
    REFERENCES reserva (PK_id_reserva)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_reservahab_habitacion FOREIGN KEY (FK_id_habitacion)
    REFERENCES habitacion (PK_id_habitacion)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9) REGISTRO_LLEGADA (registro de checkin / checkout)
CREATE TABLE registro_llegada (
  PK_id_registro INT NOT NULL AUTO_INCREMENT,
  FK_id_reserva INT NOT NULL,
  FK_id_habitacion INT NOT NULL,
  fecha_hora_checkin DATETIME,
  fecha_hora_checkout DATETIME,
  observaciones TEXT,
  monto_pagado_checkout DECIMAL(12,2) DEFAULT 0.00,
  saldo_pagado BOOLEAN DEFAULT FALSE,
  PRIMARY KEY (PK_id_registro),
  INDEX idx_registro_reserva (FK_id_reserva),
  INDEX idx_registro_habitacion (FK_id_habitacion),
  CONSTRAINT fk_registro_reserva FOREIGN KEY (FK_id_reserva)
    REFERENCES reserva (PK_id_reserva)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_registro_habitacion FOREIGN KEY (FK_id_habitacion)
    REFERENCES habitacion (PK_id_habitacion)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10) REGISTRO_HUESPED (asociativa entre registro_llegada y huesped)
CREATE TABLE registro_huesped (
  PK_id_registro_huesped INT NOT NULL AUTO_INCREMENT,
  FK_id_registro INT NOT NULL,
  FK_id_huesped INT NOT NULL,
  rol VARCHAR(50), -- 'titular','acompanante','menor', etc.
  PRIMARY KEY (PK_id_registro_huesped),
  UNIQUE KEY uq_registro_huesped (FK_id_registro, FK_id_huesped),
  INDEX idx_registrohuesped_registro (FK_id_registro),
  INDEX idx_registrohuesped_huesped (FK_id_huesped),
  CONSTRAINT fk_registrohuesped_registro FOREIGN KEY (FK_id_registro)
    REFERENCES registro_llegada (PK_id_registro)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_registrohuesped_huesped FOREIGN KEY (FK_id_huesped)
    REFERENCES huesped (PK_id_huesped)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11) CONSUMO_SERVICIO (asociativa entre reserva y servicio)
CREATE TABLE consumo_servicio (
  PK_id_consumo INT NOT NULL AUTO_INCREMENT,
  FK_id_reserva INT NOT NULL,
  FK_id_servicio INT NOT NULL,
  fecha_consumo DATETIME NOT NULL,
  cantidad INT DEFAULT 1,
  valor_total DECIMAL(12,2) NOT NULL,
  pagado_sn BOOLEAN DEFAULT FALSE,
  PRIMARY KEY (PK_id_consumo),
  INDEX idx_consumo_reserva (FK_id_reserva),
  INDEX idx_consumo_servicio (FK_id_servicio),
  CONSTRAINT fk_consumo_reserva FOREIGN KEY (FK_id_reserva)
    REFERENCES reserva (PK_id_reserva)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_consumo_servicio FOREIGN KEY (FK_id_servicio)
    REFERENCES servicio (PK_id_servicio)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12) PAGO (movimientos de pago)
CREATE TABLE pago (
  PK_id_pago INT NOT NULL AUTO_INCREMENT,
  FK_id_reserva INT NOT NULL,
  fecha_pago DATETIME NOT NULL,
  monto DECIMAL(12,2) NOT NULL,
  tipo_pago VARCHAR(60), -- 'tarjeta','efectivo','transferencia', etc.
  referencia VARCHAR(120),
  estado_pago ENUM('pendiente','confirmado','reembolsado') DEFAULT 'confirmado',
  PRIMARY KEY (PK_id_pago),
  INDEX idx_pago_reserva (FK_id_reserva),
  CONSTRAINT fk_pago_reserva FOREIGN KEY (FK_id_reserva)
    REFERENCES reserva (PK_id_reserva)
    ON UPDATE CASCADE
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- INDICES ADICIONALES SUGERIDOS (mejoran rendimiento de consultas típicas)
CREATE INDEX ix_reserva_fechas ON reserva (fecha_entrada, fecha_salida);
CREATE INDEX ix_pago_fecha ON pago (fecha_pago);
CREATE INDEX ix_consumo_fecha ON consumo_servicio (fecha_consumo);

-- FIN DEL DDL
