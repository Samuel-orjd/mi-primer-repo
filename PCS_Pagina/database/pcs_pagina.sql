CREATE DATABASE IF NOT EXISTS pcs_pagina
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE pcs_pagina;

CREATE TABLE IF NOT EXISTS usuarios (
  id_usuario      INT NOT NULL AUTO_INCREMENT,
  nombre          VARCHAR(80)  NOT NULL,
  apellido        VARCHAR(80)  NOT NULL,
  correo          VARCHAR(120) NOT NULL,
  contrasena_hash VARCHAR(255) NOT NULL,
  telefono        VARCHAR(20)  DEFAULT NULL,
  rol             VARCHAR(20)  NOT NULL DEFAULT 'cliente',
  fecha_registro  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_usuario),
  UNIQUE KEY uq_usuarios_correo (correo),
  CONSTRAINT chk_usuarios_rol CHECK (rol IN ('cliente', 'administrador'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS direcciones (
  id_direccion  INT NOT NULL AUTO_INCREMENT,
  id_usuario    INT NOT NULL,
  direccion     VARCHAR(150) NOT NULL,
  ciudad        VARCHAR(80)  NOT NULL,
  region        VARCHAR(80)  NOT NULL,
  codigo_postal VARCHAR(10)  DEFAULT NULL,
  es_principal  BOOLEAN      NOT NULL DEFAULT 0,
  PRIMARY KEY (id_direccion),
  CONSTRAINT fk_direcciones_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS productos (
  id_producto     INT NOT NULL AUTO_INCREMENT,
  nombre          VARCHAR(120)  NOT NULL,
  marca           VARCHAR(60)   DEFAULT NULL,
  descripcion     TEXT          DEFAULT NULL,
  precio          DECIMAL(12,2) NOT NULL,
  stock           INT           NOT NULL DEFAULT 0,
  procesador      VARCHAR(80)   DEFAULT NULL,
  tarjeta_grafica VARCHAR(80)   DEFAULT NULL,
  memoria_ram_gb  SMALLINT      DEFAULT NULL,
  almacenamiento  VARCHAR(80)   DEFAULT NULL,
  placa_madre     VARCHAR(80)   DEFAULT NULL,
  fuente_poder    VARCHAR(60)   DEFAULT NULL,
  gabinete        VARCHAR(80)   DEFAULT NULL,
  garantia_meses  SMALLINT      DEFAULT NULL,
  destacado       BOOLEAN       NOT NULL DEFAULT 0,
  activo          BOOLEAN       NOT NULL DEFAULT 1,
  fecha_creacion  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_producto),
  KEY idx_productos_precio (precio)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS imagenes_producto (
  id_imagen   INT NOT NULL AUTO_INCREMENT,
  id_producto INT NOT NULL,
  url         VARCHAR(255) NOT NULL,
  orden       SMALLINT     NOT NULL DEFAULT 0,
  PRIMARY KEY (id_imagen),
  CONSTRAINT fk_imagenes_producto
    FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS carritos (
  id_carrito     INT NOT NULL AUTO_INCREMENT,
  id_usuario     INT NOT NULL,
  estado         VARCHAR(20) NOT NULL DEFAULT 'abierto',
  fecha_creacion DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_carrito),
  CONSTRAINT fk_carritos_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS detalle_carrito (
  id_detalle_carrito INT NOT NULL AUTO_INCREMENT,
  id_carrito         INT      NOT NULL,
  id_producto        INT      NOT NULL,
  cantidad           SMALLINT NOT NULL DEFAULT 1,
  PRIMARY KEY (id_detalle_carrito),
  CONSTRAINT fk_detcarrito_carrito
    FOREIGN KEY (id_carrito)  REFERENCES carritos (id_carrito)   ON DELETE CASCADE,
  CONSTRAINT fk_detcarrito_producto
    FOREIGN KEY (id_producto) REFERENCES productos (id_producto) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cupones (
  id_cupon         INT NOT NULL AUTO_INCREMENT,
  codigo           VARCHAR(30)   NOT NULL,
  descripcion      VARCHAR(120)  DEFAULT NULL,
  tipo_descuento   VARCHAR(10)   NOT NULL,
  valor            DECIMAL(10,2) NOT NULL,
  fecha_inicio     DATE          NOT NULL,
  fecha_fin        DATE          NOT NULL,
  usos_maximos     INT           DEFAULT NULL,
  usos_realizados  INT           NOT NULL DEFAULT 0,
  activo           BOOLEAN       NOT NULL DEFAULT 1,
  PRIMARY KEY (id_cupon),
  UNIQUE KEY uq_cupones_codigo (codigo),
  CONSTRAINT chk_cupones_tipo CHECK (tipo_descuento IN ('porcentaje', 'fijo'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS pedidos (
  id_pedido            INT NOT NULL AUTO_INCREMENT,
  id_usuario           INT NOT NULL,
  id_direccion_envio   INT NOT NULL,
  id_cupon             INT DEFAULT NULL,
  fecha_pedido         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado               VARCHAR(20)   NOT NULL DEFAULT 'pendiente',
  subtotal             DECIMAL(12,2) NOT NULL,
  descuento            DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  total                DECIMAL(12,2) NOT NULL,
  metodo_pago_previsto VARCHAR(30)   DEFAULT NULL,
  PRIMARY KEY (id_pedido),
  CONSTRAINT fk_pedidos_usuario
    FOREIGN KEY (id_usuario)         REFERENCES usuarios (id_usuario),
  CONSTRAINT fk_pedidos_direccion
    FOREIGN KEY (id_direccion_envio) REFERENCES direcciones (id_direccion),
  CONSTRAINT fk_pedidos_cupon
    FOREIGN KEY (id_cupon)           REFERENCES cupones (id_cupon)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS detalle_pedido (
  id_detalle_pedido INT NOT NULL AUTO_INCREMENT,
  id_pedido         INT NOT NULL,
  id_producto       INT NOT NULL,
  cantidad          SMALLINT      NOT NULL,
  precio_unitario   DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_detalle_pedido),
  CONSTRAINT fk_detpedido_pedido
    FOREIGN KEY (id_pedido)   REFERENCES pedidos (id_pedido),
  CONSTRAINT fk_detpedido_producto
    FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS pagos (
  id_pago         INT NOT NULL AUTO_INCREMENT,
  id_pedido       INT NOT NULL,
  metodo          VARCHAR(30)   NOT NULL,
  monto           DECIMAL(12,2) NOT NULL,
  estado          VARCHAR(20)   NOT NULL DEFAULT 'pendiente',
  referencia_pago VARCHAR(100)  DEFAULT NULL,
  fecha_pago      DATETIME      DEFAULT NULL,
  PRIMARY KEY (id_pago),
  CONSTRAINT fk_pagos_pedido
    FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS resenas (
  id_resena    INT NOT NULL AUTO_INCREMENT,
  id_producto  INT      NOT NULL,
  id_usuario   INT      NOT NULL,
  calificacion TINYINT  NOT NULL,
  comentario   TEXT     DEFAULT NULL,
  fecha        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_resena),
  CONSTRAINT chk_resenas_calificacion CHECK (calificacion BETWEEN 1 AND 5),
  CONSTRAINT fk_resenas_producto
    FOREIGN KEY (id_producto) REFERENCES productos (id_producto),
  CONSTRAINT fk_resenas_usuario
    FOREIGN KEY (id_usuario)  REFERENCES usuarios (id_usuario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS mensajes_contacto (
  id_mensaje INT NOT NULL AUTO_INCREMENT,
  nombre     VARCHAR(80)  NOT NULL,
  correo     VARCHAR(120) NOT NULL,
  asunto     VARCHAR(120) NOT NULL,
  mensaje    TEXT         NOT NULL,
  fecha      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  atendido   BOOLEAN      NOT NULL DEFAULT 0,
  PRIMARY KEY (id_mensaje)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO usuarios (nombre, apellido, correo, contrasena_hash, telefono, rol) VALUES
('Laura',     'Gomez',    'laura.gomez@example.com',      '$2y$10$o3HyBWUyaYZhxu2R1Hqft.UQvvmI277YBZYb5PkncSz5C.qwdPvIS', '3001234567', 'administrador'),
('Andres',    'Martinez', 'andres.martinez@example.com',  '$2y$10$o3HyBWUyaYZhxu2R1Hqft.UQvvmI277YBZYb5PkncSz5C.qwdPvIS', '3109876543', 'cliente'),
('Valentina', 'Rojas',    'valentina.rojas@example.com',  '$2y$10$o3HyBWUyaYZhxu2R1Hqft.UQvvmI277YBZYb5PkncSz5C.qwdPvIS', NULL,         'cliente');

INSERT INTO productos (nombre, marca, procesador, descripcion, precio, stock, activo)
SELECT 'PC Gamer Ryzen 7 8700', 'PCS', 'AMD Ryzen 7 8700', 'PC gamer de alto rendimiento para juegos y trabajo exigente.', 1599.00, 4, 1
WHERE NOT EXISTS (SELECT 1 FROM productos WHERE nombre = 'PC Gamer Ryzen 7 8700');

INSERT INTO productos (nombre, marca, descripcion, precio, stock, activo)
SELECT 'Chasis Raidmax i800 Infinito Negro', 'Raidmax', 'Chasis gamer con buen flujo de aire y diseño moderno.', 89.00, 12, 1
WHERE NOT EXISTS (SELECT 1 FROM productos WHERE nombre = 'Chasis Raidmax i800 Infinito Negro');

INSERT INTO productos (nombre, marca, descripcion, precio, stock, activo)
SELECT 'Banner Equipo Case', 'PCS', 'Equipo/Case para montaje y exhibición.', 1299.00, 2, 1
WHERE NOT EXISTS (SELECT 1 FROM productos WHERE nombre = 'Banner Equipo Case');

INSERT INTO imagenes_producto (id_producto, url, orden)
SELECT p.id_producto, 'assets/img/Pc_Gamer_Ryzen_7_8700_598911d6-450a-40d3-b7f8-6c2bc2fdb279.webp', 1
FROM productos p
WHERE p.nombre = 'PC Gamer Ryzen 7 8700'
  AND NOT EXISTS (SELECT 1 FROM imagenes_producto i WHERE i.id_producto = p.id_producto AND i.url = 'assets/img/Pc_Gamer_Ryzen_7_8700_598911d6-450a-40d3-b7f8-6c2bc2fdb279.webp');

INSERT INTO imagenes_producto (id_producto, url, orden)
SELECT p.id_producto, 'assets/img/Chasis_Raidmax_i800_Infinito_Negro.webp', 1
FROM productos p
WHERE p.nombre = 'Chasis Raidmax i800 Infinito Negro'
  AND NOT EXISTS (SELECT 1 FROM imagenes_producto i WHERE i.id_producto = p.id_producto AND i.url = 'assets/img/Chasis_Raidmax_i800_Infinito_Negro.webp');

INSERT INTO imagenes_producto (id_producto, url, orden)
SELECT p.id_producto, 'assets/img/BANNER-EQUIPO---CASE.webp', 1
FROM productos p
WHERE p.nombre = 'Banner Equipo Case'
  AND NOT EXISTS (SELECT 1 FROM imagenes_producto i WHERE i.id_producto = p.id_producto AND i.url = 'assets/img/BANNER-EQUIPO---CASE.webp');
