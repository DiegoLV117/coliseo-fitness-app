-- ============================================================
--  COLISEO FITNESS CLUB · Base de datos MySQL 8
--  Uso: mysql -u root -p < database/schema.sql
--  (Spring Boot también crea/actualiza las tablas solo con
--   spring.jpa.hibernate.ddl-auto=update; este script documenta el
--   modelo y sirve para crear la BD a mano.)
-- ============================================================

CREATE DATABASE IF NOT EXISTS coliseo_gym
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE coliseo_gym;

-- Clientes y administradores. La membresía mensual vive aquí:
-- días restantes = membresia_fin - hoy (se calcula en la API).
CREATE TABLE IF NOT EXISTS usuarios (
  id               BIGINT AUTO_INCREMENT PRIMARY KEY,
  nombre           VARCHAR(100) NOT NULL,
  email            VARCHAR(150) NOT NULL UNIQUE,
  password         VARCHAR(255) NOT NULL,              -- hash BCrypt
  telefono         VARCHAR(20),
  rol              VARCHAR(10)  NOT NULL DEFAULT 'CLIENTE',   -- CLIENTE | ADMIN
  entrenador       VARCHAR(100),
  edad             INT,
  peso             DOUBLE,                             -- kg
  altura           DOUBLE,                             -- cm
  notificaciones   BIT NOT NULL DEFAULT 1,
  membresia_inicio DATE,
  membresia_fin    DATE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pagos (
  id             BIGINT AUTO_INCREMENT PRIMARY KEY,
  usuario_id     BIGINT NOT NULL,
  monto          DOUBLE NOT NULL,
  metodo         VARCHAR(20) NOT NULL,                 -- Efectivo | Tarjeta | Transferencia
  fecha          DATE NOT NULL,
  periodo_inicio DATE,
  periodo_fin    DATE,
  CONSTRAINT fk_pago_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS asistencias (
  id         BIGINT AUTO_INCREMENT PRIMARY KEY,
  usuario_id BIGINT NOT NULL,
  fecha      DATE NOT NULL,
  hora       TIME NOT NULL,
  CONSTRAINT uq_asistencia UNIQUE (usuario_id, fecha),  -- una asistencia por día
  CONSTRAINT fk_asis_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ejercicios (
  id                     BIGINT AUTO_INCREMENT PRIMARY KEY,
  nombre                 VARCHAR(100) NOT NULL UNIQUE,
  grupo_muscular         VARCHAR(50)  NOT NULL,
  descripcion            VARCHAR(1000),
  musculos               VARCHAR(200),
  equipamiento           VARCHAR(80),
  series_sugeridas       INT DEFAULT 4,
  repeticiones_sugeridas INT DEFAULT 10,
  imagen_url             VARCHAR(300)
) ENGINE=InnoDB;

-- Rutina semanal asignada por el administrador a un cliente
CREATE TABLE IF NOT EXISTS rutinas (
  id         BIGINT AUTO_INCREMENT PRIMARY KEY,
  usuario_id BIGINT NOT NULL,
  nombre     VARCHAR(80) NOT NULL,
  CONSTRAINT fk_rutina_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS rutina_ejercicios (
  id           BIGINT AUTO_INCREMENT PRIMARY KEY,
  rutina_id    BIGINT NOT NULL,
  ejercicio_id BIGINT NOT NULL,
  dia          INT NOT NULL,                           -- 1 = lunes ... 7 = domingo
  series       INT DEFAULT 4,
  repeticiones INT DEFAULT 10,
  CONSTRAINT fk_re_rutina    FOREIGN KEY (rutina_id)    REFERENCES rutinas(id)    ON DELETE CASCADE,
  CONSTRAINT fk_re_ejercicio FOREIGN KEY (ejercicio_id) REFERENCES ejercicios(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS entrenamientos (
  id           BIGINT AUTO_INCREMENT PRIMARY KEY,
  usuario_id   BIGINT NOT NULL,
  rutina_id    BIGINT NULL,
  fecha        DATETIME NOT NULL,
  duracion_min INT,
  CONSTRAINT fk_ent_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  CONSTRAINT fk_ent_rutina  FOREIGN KEY (rutina_id)  REFERENCES rutinas(id)  ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS series_registradas (
  id               BIGINT AUTO_INCREMENT PRIMARY KEY,
  entrenamiento_id BIGINT NOT NULL,
  ejercicio_id     BIGINT NOT NULL,
  numero_serie     INT NOT NULL,
  repeticiones     INT NOT NULL,
  peso             DOUBLE NOT NULL,                    -- siempre en kg
  CONSTRAINT fk_sr_ent FOREIGN KEY (entrenamiento_id) REFERENCES entrenamientos(id) ON DELETE CASCADE,
  CONSTRAINT fk_sr_eje FOREIGN KEY (ejercicio_id)     REFERENCES ejercicios(id)     ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS medidas_corporales (
  id               BIGINT AUTO_INCREMENT PRIMARY KEY,
  usuario_id       BIGINT NOT NULL,
  fecha            DATE NOT NULL,
  peso             DOUBLE NOT NULL,
  porcentaje_grasa DOUBLE,
  CONSTRAINT fk_med_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_usuarios_rol         ON usuarios(rol);
CREATE INDEX idx_pagos_fecha          ON pagos(fecha);
CREATE INDEX idx_ent_usuario_fecha    ON entrenamientos(usuario_id, fecha);
CREATE INDEX idx_med_usuario_fecha    ON medidas_corporales(usuario_id, fecha);

-- Los ejercicios y los usuarios de ejemplo (admin@coliseo.com / admin123, carlos@coliseo.com / 123456...)
-- los inserta automáticamente la clase DataInitializer al arrancar la API por primera vez.
