-- ============================================================================
--  BD.sql  -  Base de datos del sistema "Beauty & Spa Manager"
--  Proyecto: Web administrativa en PHP (MM Lab Studio)
--  Motor: MySQL 5.7+ / MariaDB 10.3+   |   Charset: utf8mb4
--
--  Este script crea TODA la estructura que necesita la web en PHP descrita en
--  el prompt "Prompt-Claude-Opus.docx": sucursales, usuarios/roles, empleados,
--  clientes/CRM, servicios, inventario, kardex, consumo interno, proveedores,
--  compras, ventas/POS, facturacion electronica (NCF/e-CF), caja, gastos,
--  cuentas por cobrar/pagar, comisiones, nomina, membresias, puntos, marketing,
--  galeria, agenda/citas, asistente IA y configuracion.
--
--  Incluye datos de ejemplo (mock) coherentes con los archivos HTML modelo.
--  Disenado para importarse sin errores (orden de claves foraneas correcto).
--
--  Como importar:
--    mysql -u root -p < BD.sql
--  o desde phpMyAdmin: Importar -> seleccionar BD.sql
-- ============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE = 'NO_AUTO_VALUE_ON_ZERO';
SET time_zone = '+00:00';



-- ----------------------------------------------------------------------------
--  Limpieza previa (permite reimportar sin errores)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `ia_mensajes`;
DROP TABLE IF EXISTS `ia_conversaciones`;
DROP TABLE IF EXISTS `reportes_programados`;
DROP TABLE IF EXISTS `cupones`;
DROP TABLE IF EXISTS `campana_envios`;
DROP TABLE IF EXISTS `campanas`;
DROP TABLE IF EXISTS `plantillas_mensajes`;
DROP TABLE IF EXISTS `canjes`;
DROP TABLE IF EXISTS `recompensas`;
DROP TABLE IF EXISTS `puntos_movimientos`;
DROP TABLE IF EXISTS `puntos_niveles`;
DROP TABLE IF EXISTS `cliente_membresias`;
DROP TABLE IF EXISTS `membresias`;
DROP TABLE IF EXISTS `cxp_pagos`;
DROP TABLE IF EXISTS `cuentas_pagar`;
DROP TABLE IF EXISTS `cxc_abonos`;
DROP TABLE IF EXISTS `cuentas_cobrar`;
DROP TABLE IF EXISTS `gastos`;
DROP TABLE IF EXISTS `gasto_categorias`;
DROP TABLE IF EXISTS `caja_arqueo_detalle`;
DROP TABLE IF EXISTS `caja_movimientos`;
DROP TABLE IF EXISTS `caja_sesiones`;
DROP TABLE IF EXISTS `ecf_comprobantes`;
DROP TABLE IF EXISTS `venta_pagos`;
DROP TABLE IF EXISTS `venta_detalle`;
DROP TABLE IF EXISTS `ventas`;
DROP TABLE IF EXISTS `metodos_pago`;
DROP TABLE IF EXISTS `ncf_secuencias`;
DROP TABLE IF EXISTS `compra_detalle`;
DROP TABLE IF EXISTS `compras`;
DROP TABLE IF EXISTS `consumo_interno_detalle`;
DROP TABLE IF EXISTS `consumo_interno`;
DROP TABLE IF EXISTS `servicio_insumos`;
DROP TABLE IF EXISTS `inventario_movimientos`;
DROP TABLE IF EXISTS `productos`;
DROP TABLE IF EXISTS `unidades_medida`;
DROP TABLE IF EXISTS `producto_subcategorias`;
DROP TABLE IF EXISTS `producto_categorias`;
DROP TABLE IF EXISTS `marcas`;
DROP TABLE IF EXISTS `proveedores`;
DROP TABLE IF EXISTS `servicios`;
DROP TABLE IF EXISTS `servicio_categorias`;
DROP TABLE IF EXISTS `lista_espera`;
DROP TABLE IF EXISTS `cita_detalle`;
DROP TABLE IF EXISTS `citas`;
DROP TABLE IF EXISTS `cliente_galeria`;
DROP TABLE IF EXISTS `clientes`;
DROP TABLE IF EXISTS `nomina_detalle`;
DROP TABLE IF EXISTS `nomina_periodos`;
DROP TABLE IF EXISTS `comisiones_generadas`;
DROP TABLE IF EXISTS `comision_reglas`;
DROP TABLE IF EXISTS `empleado_vacaciones`;
DROP TABLE IF EXISTS `empleado_asistencia`;
DROP TABLE IF EXISTS `empleado_horarios`;
DROP TABLE IF EXISTS `usuarios`;
DROP TABLE IF EXISTS `empleados`;
DROP TABLE IF EXISTS `cargos`;
DROP TABLE IF EXISTS `rol_permisos`;
DROP TABLE IF EXISTS `roles`;
DROP TABLE IF EXISTS `configuracion`;
DROP TABLE IF EXISTS `sucursales`;

-- ============================================================================
--  1. NUCLEO: SUCURSALES, CONFIGURACION, ROLES, USUARIOS
-- ============================================================================

CREATE TABLE `sucursales` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`        VARCHAR(120) NOT NULL,
  `codigo`        VARCHAR(20) DEFAULT NULL,
  `rnc`           VARCHAR(20) DEFAULT NULL,
  `telefono`      VARCHAR(30) DEFAULT NULL,
  `email`         VARCHAR(120) DEFAULT NULL,
  `direccion`     VARCHAR(255) DEFAULT NULL,
  `ciudad`        VARCHAR(80) DEFAULT NULL,
  `es_principal`  TINYINT(1) NOT NULL DEFAULT 0,
  `activa`        TINYINT(1) NOT NULL DEFAULT 1,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado_en` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_sucursal_activa` (`activa`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `configuracion` (
  `id`         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `clave`      VARCHAR(80) NOT NULL,
  `valor`      TEXT DEFAULT NULL,
  `grupo`      VARCHAR(40) NOT NULL DEFAULT 'general',
  `descripcion` VARCHAR(255) DEFAULT NULL,
  `actualizado_en` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_config_clave` (`clave`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `roles` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`      VARCHAR(60) NOT NULL,
  `descripcion` VARCHAR(255) DEFAULT NULL,
  `es_sistema`  TINYINT(1) NOT NULL DEFAULT 0,
  `activo`      TINYINT(1) NOT NULL DEFAULT 1,
  `creado_en`   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_rol_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `rol_permisos` (
  `id`        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `rol_id`    INT UNSIGNED NOT NULL,
  `modulo`    VARCHAR(60) NOT NULL,
  `ver`       TINYINT(1) NOT NULL DEFAULT 0,
  `crear`     TINYINT(1) NOT NULL DEFAULT 0,
  `editar`    TINYINT(1) NOT NULL DEFAULT 0,
  `eliminar`  TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_rol_modulo` (`rol_id`, `modulo`),
  CONSTRAINT `fk_perm_rol` FOREIGN KEY (`rol_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cargos` (
  `id`        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`    VARCHAR(60) NOT NULL,
  `comision_default` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  `activo`    TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_cargo_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `empleados` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigo`        VARCHAR(20) DEFAULT NULL,
  `nombres`       VARCHAR(80) NOT NULL,
  `apellidos`     VARCHAR(80) NOT NULL,
  `cedula`        VARCHAR(20) DEFAULT NULL,
  `cargo_id`      INT UNSIGNED DEFAULT NULL,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `telefono`      VARCHAR(30) DEFAULT NULL,
  `email`         VARCHAR(120) DEFAULT NULL,
  `direccion`     VARCHAR(255) DEFAULT NULL,
  `fecha_nacimiento` DATE DEFAULT NULL,
  `fecha_ingreso` DATE DEFAULT NULL,
  `salario_base`  DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `tipo_pago`     ENUM('mensual','quincenal','semanal','por_servicio') NOT NULL DEFAULT 'mensual',
  `comision_pct`  DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  `foto`          VARCHAR(255) DEFAULT NULL,
  `color`         VARCHAR(9) DEFAULT '#0DCAA8',
  `estado`        ENUM('activo','permiso','vacaciones','inactivo') NOT NULL DEFAULT 'activo',
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado_en` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_emp_sucursal` (`sucursal_id`),
  KEY `idx_emp_cargo` (`cargo_id`),
  KEY `idx_emp_estado` (`estado`),
  CONSTRAINT `fk_emp_cargo` FOREIGN KEY (`cargo_id`) REFERENCES `cargos` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_emp_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `usuarios` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`        VARCHAR(120) NOT NULL,
  `usuario`       VARCHAR(60) NOT NULL,
  `email`         VARCHAR(120) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `rol_id`        INT UNSIGNED DEFAULT NULL,
  `empleado_id`   INT UNSIGNED DEFAULT NULL,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `avatar`        VARCHAR(255) DEFAULT NULL,
  `ultimo_acceso` DATETIME DEFAULT NULL,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado_en` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_usuario` (`usuario`),
  UNIQUE KEY `uq_usuario_email` (`email`),
  KEY `idx_usuario_rol` (`rol_id`),
  CONSTRAINT `fk_usuario_rol` FOREIGN KEY (`rol_id`) REFERENCES `roles` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_usuario_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_usuario_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  2. PERSONAL: HORARIOS, ASISTENCIA, VACACIONES, COMISIONES, NOMINA
-- ============================================================================

CREATE TABLE `empleado_horarios` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `empleado_id` INT UNSIGNED NOT NULL,
  `dia_semana`  TINYINT NOT NULL COMMENT '0=Domingo ... 6=Sabado',
  `hora_inicio` TIME NOT NULL,
  `hora_fin`    TIME NOT NULL,
  `descanso`    TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_hor_emp` (`empleado_id`),
  CONSTRAINT `fk_hor_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `empleado_asistencia` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `empleado_id` INT UNSIGNED NOT NULL,
  `fecha`       DATE NOT NULL,
  `hora_entrada` TIME DEFAULT NULL,
  `hora_salida` TIME DEFAULT NULL,
  `estado`      ENUM('presente','tarde','ausente','permiso','vacaciones') NOT NULL DEFAULT 'presente',
  `notas`       VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_asis_emp_fecha` (`empleado_id`, `fecha`),
  CONSTRAINT `fk_asis_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `empleado_vacaciones` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `empleado_id` INT UNSIGNED NOT NULL,
  `fecha_inicio` DATE NOT NULL,
  `fecha_fin`   DATE NOT NULL,
  `dias`        SMALLINT NOT NULL DEFAULT 0,
  `tipo`        ENUM('vacaciones','licencia','permiso','enfermedad') NOT NULL DEFAULT 'vacaciones',
  `estado`      ENUM('solicitada','aprobada','rechazada','disfrutada') NOT NULL DEFAULT 'solicitada',
  `notas`       VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vac_emp` (`empleado_id`),
  CONSTRAINT `fk_vac_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `comision_reglas` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`      VARCHAR(120) NOT NULL,
  `aplica_a`    ENUM('servicio','producto','meta','general') NOT NULL DEFAULT 'servicio',
  `empleado_id` INT UNSIGNED DEFAULT NULL,
  `cargo_id`    INT UNSIGNED DEFAULT NULL,
  `tipo`        ENUM('porcentaje','fijo') NOT NULL DEFAULT 'porcentaje',
  `valor`       DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `meta_monto`  DECIMAL(12,2) DEFAULT NULL,
  `activo`      TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `idx_comr_emp` (`empleado_id`),
  KEY `idx_comr_cargo` (`cargo_id`),
  CONSTRAINT `fk_comr_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_comr_cargo` FOREIGN KEY (`cargo_id`) REFERENCES `cargos` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `comisiones_generadas` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `empleado_id` INT UNSIGNED NOT NULL,
  `venta_id`    INT UNSIGNED DEFAULT NULL,
  `concepto`    VARCHAR(160) DEFAULT NULL,
  `base`        DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `porcentaje`  DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  `monto`       DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `fecha`       DATE NOT NULL,
  `estado`      ENUM('pendiente','pagada') NOT NULL DEFAULT 'pendiente',
  PRIMARY KEY (`id`),
  KEY `idx_comg_emp` (`empleado_id`),
  CONSTRAINT `fk_comg_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `nomina_periodos` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `descripcion`   VARCHAR(120) NOT NULL,
  `fecha_inicio`  DATE NOT NULL,
  `fecha_fin`     DATE NOT NULL,
  `fecha_pago`    DATE DEFAULT NULL,
  `tipo`          ENUM('mensual','quincenal','semanal') NOT NULL DEFAULT 'mensual',
  `estado`        ENUM('abierto','procesado','pagado','cerrado') NOT NULL DEFAULT 'abierto',
  `total_bruto`   DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `total_deducciones` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `total_neto`    DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `nomina_detalle` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `periodo_id`    INT UNSIGNED NOT NULL,
  `empleado_id`   INT UNSIGNED NOT NULL,
  `salario_base`  DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `comisiones`    DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `bonos`         DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `horas_extra`   DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `total_ingresos` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `afp`           DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'AFP 2.87% empleado',
  `sfs`           DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'SFS 3.04% empleado',
  `isr`           DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'ISR por escala',
  `otras_deducciones` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `total_deducciones` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `neto_pagar`    DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `idx_nomd_periodo` (`periodo_id`),
  KEY `idx_nomd_emp` (`empleado_id`),
  CONSTRAINT `fk_nomd_periodo` FOREIGN KEY (`periodo_id`) REFERENCES `nomina_periodos` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_nomd_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  3. CLIENTES / CRM, GALERIA
-- ============================================================================

CREATE TABLE `clientes` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigo`        VARCHAR(20) DEFAULT NULL,
  `nombres`       VARCHAR(80) NOT NULL,
  `apellidos`     VARCHAR(80) DEFAULT NULL,
  `tipo_documento` ENUM('cedula','pasaporte','rnc') NOT NULL DEFAULT 'cedula',
  `documento`     VARCHAR(20) DEFAULT NULL,
  `rnc`           VARCHAR(20) DEFAULT NULL,
  `telefono`      VARCHAR(30) DEFAULT NULL,
  `whatsapp`      VARCHAR(30) DEFAULT NULL,
  `email`         VARCHAR(120) DEFAULT NULL,
  `direccion`     VARCHAR(255) DEFAULT NULL,
  `fecha_nacimiento` DATE DEFAULT NULL,
  `genero`        ENUM('F','M','otro') DEFAULT NULL,
  `tipo`          ENUM('nuevo','recurrente','vip','inactivo') NOT NULL DEFAULT 'nuevo',
  `estilista_preferido_id` INT UNSIGNED DEFAULT NULL,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `alergias`      VARCHAR(255) DEFAULT NULL,
  `preferencias`  VARCHAR(255) DEFAULT NULL,
  `notas`         TEXT DEFAULT NULL,
  `foto`          VARCHAR(255) DEFAULT NULL,
  `puntos`        INT NOT NULL DEFAULT 0,
  `nivel_fidelidad` ENUM('bronce','plata','oro','vip') NOT NULL DEFAULT 'bronce',
  `total_gastado` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `visitas`       INT NOT NULL DEFAULT 0,
  `acepta_marketing` TINYINT(1) NOT NULL DEFAULT 1,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado_en` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_cli_tipo` (`tipo`),
  KEY `idx_cli_sucursal` (`sucursal_id`),
  KEY `idx_cli_estilista` (`estilista_preferido_id`),
  CONSTRAINT `fk_cli_estilista` FOREIGN KEY (`estilista_preferido_id`) REFERENCES `empleados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_cli_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cliente_galeria` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cliente_id`  INT UNSIGNED NOT NULL,
  `empleado_id` INT UNSIGNED DEFAULT NULL,
  `titulo`      VARCHAR(160) DEFAULT NULL,
  `servicio`    VARCHAR(160) DEFAULT NULL,
  `foto_antes`  VARCHAR(255) DEFAULT NULL,
  `foto_despues` VARCHAR(255) DEFAULT NULL,
  `consentimiento_publicar` TINYINT(1) NOT NULL DEFAULT 0,
  `fecha`       DATE DEFAULT NULL,
  `creado_en`   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_gal_cliente` (`cliente_id`),
  CONSTRAINT `fk_gal_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_gal_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  4. SERVICIOS
-- ============================================================================

CREATE TABLE `servicio_categorias` (
  `id`        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`    VARCHAR(80) NOT NULL,
  `icono`     VARCHAR(40) DEFAULT NULL,
  `color`     VARCHAR(9) DEFAULT NULL,
  `activo`    TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_servcat_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `servicios` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `categoria_id`  INT UNSIGNED DEFAULT NULL,
  `nombre`        VARCHAR(120) NOT NULL,
  `descripcion`   VARCHAR(255) DEFAULT NULL,
  `precio`        DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `duracion_min`  SMALLINT NOT NULL DEFAULT 30,
  `costo_insumos` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `comision_pct`  DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_serv_cat` (`categoria_id`),
  CONSTRAINT `fk_serv_cat` FOREIGN KEY (`categoria_id`) REFERENCES `servicio_categorias` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  5. INVENTARIO: MARCAS, CATEGORIAS, UNIDADES, PRODUCTOS, KARDEX
-- ============================================================================

CREATE TABLE `marcas` (
  `id`      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`  VARCHAR(80) NOT NULL,
  `activo`  TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_marca_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `producto_categorias` (
  `id`      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`  VARCHAR(80) NOT NULL,
  `icono`   VARCHAR(40) DEFAULT NULL,
  `activo`  TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_prodcat_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `producto_subcategorias` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `categoria_id`  INT UNSIGNED NOT NULL,
  `nombre`        VARCHAR(80) NOT NULL,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `idx_subcat_cat` (`categoria_id`),
  CONSTRAINT `fk_subcat_cat` FOREIGN KEY (`categoria_id`) REFERENCES `producto_categorias` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `unidades_medida` (
  `id`        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`    VARCHAR(40) NOT NULL,
  `abreviatura` VARCHAR(10) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_um_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `productos` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigo`        VARCHAR(40) DEFAULT NULL,
  `codigo_barras` VARCHAR(40) DEFAULT NULL,
  `nombre`        VARCHAR(160) NOT NULL,
  `descripcion`   VARCHAR(255) DEFAULT NULL,
  `categoria_id`  INT UNSIGNED DEFAULT NULL,
  `subcategoria_id` INT UNSIGNED DEFAULT NULL,
  `marca_id`      INT UNSIGNED DEFAULT NULL,
  `unidad_id`     INT UNSIGNED DEFAULT NULL,
  `factor_consumo` DECIMAL(12,3) NOT NULL DEFAULT 1.000 COMMENT 'Ej: 1 envase = 1000 ml',
  `tipo_uso`      ENUM('venta','consumo','ambos') NOT NULL DEFAULT 'venta',
  `costo`         DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `precio_venta`  DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `itbis_pct`     DECIMAL(5,2) NOT NULL DEFAULT 18.00,
  `stock`         DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  `stock_minimo`  DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  `stock_maximo`  DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `imagen`        VARCHAR(255) DEFAULT NULL,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado_en` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_prod_cat` (`categoria_id`),
  KEY `idx_prod_marca` (`marca_id`),
  KEY `idx_prod_tipo` (`tipo_uso`),
  CONSTRAINT `fk_prod_cat` FOREIGN KEY (`categoria_id`) REFERENCES `producto_categorias` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_prod_subcat` FOREIGN KEY (`subcategoria_id`) REFERENCES `producto_subcategorias` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_prod_marca` FOREIGN KEY (`marca_id`) REFERENCES `marcas` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_prod_um` FOREIGN KEY (`unidad_id`) REFERENCES `unidades_medida` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_prod_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `inventario_movimientos` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `producto_id`   INT UNSIGNED NOT NULL,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `tipo`          ENUM('entrada','salida_venta','salida_consumo','ajuste','merma','transferencia') NOT NULL,
  `referencia`    VARCHAR(60) DEFAULT NULL,
  `origen`        VARCHAR(160) DEFAULT NULL,
  `cantidad_entra` DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  `cantidad_sale` DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  `costo_unitario` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `saldo`         DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  `costo_promedio` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `usuario_id`    INT UNSIGNED DEFAULT NULL,
  `fecha`         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_kardex_prod` (`producto_id`),
  KEY `idx_kardex_tipo` (`tipo`),
  CONSTRAINT `fk_kardex_prod` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_kardex_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_kardex_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Recetas / fichas tecnicas: insumos que consume cada servicio (consumo interno)
CREATE TABLE `servicio_insumos` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `servicio_id` INT UNSIGNED NOT NULL,
  `producto_id` INT UNSIGNED NOT NULL,
  `cantidad`    DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  `unidad_id`   INT UNSIGNED DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_serv_prod` (`servicio_id`, `producto_id`),
  CONSTRAINT `fk_si_serv` FOREIGN KEY (`servicio_id`) REFERENCES `servicios` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_si_prod` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_si_um` FOREIGN KEY (`unidad_id`) REFERENCES `unidades_medida` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `consumo_interno` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `servicio_id` INT UNSIGNED DEFAULT NULL,
  `empleado_id` INT UNSIGNED DEFAULT NULL,
  `sucursal_id` INT UNSIGNED DEFAULT NULL,
  `referencia`  VARCHAR(60) DEFAULT NULL,
  `costo_total` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `notas`       VARCHAR(255) DEFAULT NULL,
  `fecha`       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ci_serv` (`servicio_id`),
  CONSTRAINT `fk_ci_serv` FOREIGN KEY (`servicio_id`) REFERENCES `servicios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_ci_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_ci_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `consumo_interno_detalle` (
  `id`           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `consumo_id`   INT UNSIGNED NOT NULL,
  `producto_id`  INT UNSIGNED NOT NULL,
  `cantidad`     DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  `costo_unitario` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `subtotal`     DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `idx_cid_consumo` (`consumo_id`),
  CONSTRAINT `fk_cid_consumo` FOREIGN KEY (`consumo_id`) REFERENCES `consumo_interno` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_cid_prod` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  6. PROVEEDORES Y COMPRAS
-- ============================================================================

CREATE TABLE `proveedores` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`        VARCHAR(160) NOT NULL,
  `rnc`           VARCHAR(20) DEFAULT NULL,
  `contacto`      VARCHAR(120) DEFAULT NULL,
  `telefono`      VARCHAR(30) DEFAULT NULL,
  `email`         VARCHAR(120) DEFAULT NULL,
  `direccion`     VARCHAR(255) DEFAULT NULL,
  `dias_credito`  SMALLINT NOT NULL DEFAULT 0,
  `banco`         VARCHAR(80) DEFAULT NULL,
  `cuenta_bancaria` VARCHAR(40) DEFAULT NULL,
  `saldo`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_prov_activo` (`activo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `compras` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `numero_orden`  VARCHAR(30) DEFAULT NULL,
  `proveedor_id`  INT UNSIGNED DEFAULT NULL,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `usuario_id`    INT UNSIGNED DEFAULT NULL,
  `ncf`           VARCHAR(20) DEFAULT NULL,
  `tipo_ncf`      VARCHAR(10) DEFAULT NULL,
  `fecha_orden`   DATE NOT NULL,
  `fecha_recepcion` DATE DEFAULT NULL,
  `subtotal`      DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `itbis`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `total`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `estado`        ENUM('borrador','pendiente','parcial','recibida','pagada','anulada') NOT NULL DEFAULT 'pendiente',
  `estado_pago`   ENUM('pendiente','parcial','pagada') NOT NULL DEFAULT 'pendiente',
  `notas`         VARCHAR(255) DEFAULT NULL,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_compra_prov` (`proveedor_id`),
  KEY `idx_compra_estado` (`estado`),
  CONSTRAINT `fk_compra_prov` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedores` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_compra_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_compra_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `compra_detalle` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `compra_id`     INT UNSIGNED NOT NULL,
  `producto_id`   INT UNSIGNED DEFAULT NULL,
  `descripcion`   VARCHAR(160) DEFAULT NULL,
  `cantidad`      DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  `cantidad_recibida` DECIMAL(12,3) NOT NULL DEFAULT 0.000,
  `costo_unitario` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `itbis`         DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `subtotal`      DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `idx_cd_compra` (`compra_id`),
  CONSTRAINT `fk_cd_compra` FOREIGN KEY (`compra_id`) REFERENCES `compras` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_cd_prod` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  7. NCF / COMPROBANTES, METODOS DE PAGO, VENTAS / POS
-- ============================================================================

CREATE TABLE `ncf_secuencias` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tipo`          VARCHAR(10) NOT NULL COMMENT 'B01,B02,B11,B14,B15 o e-CF 31,32,33,34',
  `descripcion`   VARCHAR(120) NOT NULL,
  `es_electronico` TINYINT(1) NOT NULL DEFAULT 0,
  `prefijo`       VARCHAR(5) NOT NULL DEFAULT 'B',
  `secuencia_actual` BIGINT UNSIGNED NOT NULL DEFAULT 1,
  `secuencia_hasta` BIGINT UNSIGNED NOT NULL DEFAULT 100000,
  `vencimiento`   DATE DEFAULT NULL,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_ncf_tipo` (`tipo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `metodos_pago` (
  `id`        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`    VARCHAR(60) NOT NULL,
  `tipo`      ENUM('efectivo','tarjeta','transferencia','deposito','cheque','puntos','giftcard','mixto','credito') NOT NULL DEFAULT 'efectivo',
  `afecta_caja` TINYINT(1) NOT NULL DEFAULT 1,
  `activo`    TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_mp_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `ventas` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `numero`        VARCHAR(30) DEFAULT NULL,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `cliente_id`    INT UNSIGNED DEFAULT NULL,
  `empleado_id`   INT UNSIGNED DEFAULT NULL COMMENT 'Cajero/a o vendedor',
  `caja_sesion_id` INT UNSIGNED DEFAULT NULL,
  `tipo_comprobante` VARCHAR(10) DEFAULT NULL COMMENT 'B01,B02, e-CF 31/32...',
  `ncf`           VARCHAR(25) DEFAULT NULL,
  `rnc_cliente`   VARCHAR(20) DEFAULT NULL,
  `fecha`         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `subtotal`      DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `descuento`     DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `itbis`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `propina`       DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `redondeo`      DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  `total`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `pagado`        DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `cambio`        DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `estado`        ENUM('cotizacion','pendiente','pagada','credito','anulada','suspendida') NOT NULL DEFAULT 'pagada',
  `notas`         VARCHAR(255) DEFAULT NULL,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_venta_cliente` (`cliente_id`),
  KEY `idx_venta_fecha` (`fecha`),
  KEY `idx_venta_estado` (`estado`),
  CONSTRAINT `fk_venta_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_venta_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_venta_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `venta_detalle` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `venta_id`      INT UNSIGNED NOT NULL,
  `tipo`          ENUM('servicio','producto','membresia','paquete') NOT NULL DEFAULT 'servicio',
  `producto_id`   INT UNSIGNED DEFAULT NULL,
  `servicio_id`   INT UNSIGNED DEFAULT NULL,
  `empleado_id`   INT UNSIGNED DEFAULT NULL COMMENT 'Quien presta el servicio',
  `descripcion`   VARCHAR(160) NOT NULL,
  `cantidad`      DECIMAL(12,3) NOT NULL DEFAULT 1.000,
  `precio_unitario` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `descuento`     DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `itbis`         DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `subtotal`      DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `idx_vd_venta` (`venta_id`),
  CONSTRAINT `fk_vd_venta` FOREIGN KEY (`venta_id`) REFERENCES `ventas` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_vd_prod` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_vd_serv` FOREIGN KEY (`servicio_id`) REFERENCES `servicios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_vd_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `venta_pagos` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `venta_id`      INT UNSIGNED NOT NULL,
  `metodo_pago_id` INT UNSIGNED DEFAULT NULL,
  `monto`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `referencia`    VARCHAR(60) DEFAULT NULL,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_vp_venta` (`venta_id`),
  CONSTRAINT `fk_vp_venta` FOREIGN KEY (`venta_id`) REFERENCES `ventas` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_vp_mp` FOREIGN KEY (`metodo_pago_id`) REFERENCES `metodos_pago` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `ecf_comprobantes` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `venta_id`      INT UNSIGNED DEFAULT NULL,
  `tipo_ecf`      VARCHAR(5) NOT NULL COMMENT '31,32,33,34,41-47',
  `encf`          VARCHAR(25) DEFAULT NULL COMMENT 'Ej: E310000000001',
  `rnc_emisor`    VARCHAR(20) DEFAULT NULL,
  `rnc_comprador` VARCHAR(20) DEFAULT NULL,
  `monto_total`   DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `track_id`      VARCHAR(60) DEFAULT NULL,
  `codigo_seguridad` VARCHAR(20) DEFAULT NULL,
  `estado_dgii`   ENUM('pendiente','aceptado','rechazado','en_contingencia','anulado') NOT NULL DEFAULT 'pendiente',
  `xml_ruta`      VARCHAR(255) DEFAULT NULL,
  `fecha_emision` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ecf_venta` (`venta_id`),
  KEY `idx_ecf_estado` (`estado_dgii`),
  CONSTRAINT `fk_ecf_venta` FOREIGN KEY (`venta_id`) REFERENCES `ventas` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  8. CAJA Y TESORERIA
-- ============================================================================

CREATE TABLE `caja_sesiones` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `usuario_id`    INT UNSIGNED DEFAULT NULL,
  `fecha_apertura` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_cierre`  DATETIME DEFAULT NULL,
  `monto_apertura` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `total_ingresos` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `total_egresos` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `efectivo_esperado` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `efectivo_contado` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `diferencia`    DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `estado`        ENUM('abierta','cerrada') NOT NULL DEFAULT 'abierta',
  `notas`         VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_caja_estado` (`estado`),
  CONSTRAINT `fk_caja_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_caja_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `caja_movimientos` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `caja_sesion_id` INT UNSIGNED NOT NULL,
  `tipo`          ENUM('ingreso','egreso') NOT NULL,
  `categoria`     VARCHAR(60) DEFAULT NULL,
  `concepto`      VARCHAR(200) NOT NULL,
  `monto`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `metodo_pago_id` INT UNSIGNED DEFAULT NULL,
  `venta_id`      INT UNSIGNED DEFAULT NULL,
  `usuario_id`    INT UNSIGNED DEFAULT NULL,
  `fecha`         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_cm_sesion` (`caja_sesion_id`),
  CONSTRAINT `fk_cm_sesion` FOREIGN KEY (`caja_sesion_id`) REFERENCES `caja_sesiones` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_cm_mp` FOREIGN KEY (`metodo_pago_id`) REFERENCES `metodos_pago` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_cm_venta` FOREIGN KEY (`venta_id`) REFERENCES `ventas` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `caja_arqueo_detalle` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `caja_sesion_id` INT UNSIGNED NOT NULL,
  `denominacion`  DECIMAL(8,2) NOT NULL COMMENT 'Billetes/monedas RD$',
  `tipo`          ENUM('billete','moneda') NOT NULL DEFAULT 'billete',
  `cantidad`      INT NOT NULL DEFAULT 0,
  `subtotal`      DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `idx_arq_sesion` (`caja_sesion_id`),
  CONSTRAINT `fk_arq_sesion` FOREIGN KEY (`caja_sesion_id`) REFERENCES `caja_sesiones` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  9. GASTOS OPERATIVOS
-- ============================================================================

CREATE TABLE `gasto_categorias` (
  `id`        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`    VARCHAR(80) NOT NULL,
  `color`     VARCHAR(9) DEFAULT NULL,
  `activo`    TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_gastocat_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `gastos` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `categoria_id`  INT UNSIGNED DEFAULT NULL,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `proveedor_id`  INT UNSIGNED DEFAULT NULL,
  `usuario_id`    INT UNSIGNED DEFAULT NULL,
  `beneficiario`  VARCHAR(160) DEFAULT NULL,
  `concepto`      VARCHAR(200) NOT NULL,
  `monto`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `itbis`         DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `ncf`           VARCHAR(20) DEFAULT NULL,
  `tipo_ncf`      VARCHAR(10) DEFAULT NULL,
  `rnc`           VARCHAR(20) DEFAULT NULL,
  `metodo_pago_id` INT UNSIGNED DEFAULT NULL,
  `es_recurrente` TINYINT(1) NOT NULL DEFAULT 0,
  `estado`        ENUM('pendiente','pagado') NOT NULL DEFAULT 'pagado',
  `fecha`         DATE NOT NULL,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_gasto_cat` (`categoria_id`),
  KEY `idx_gasto_fecha` (`fecha`),
  CONSTRAINT `fk_gasto_cat` FOREIGN KEY (`categoria_id`) REFERENCES `gasto_categorias` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_gasto_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_gasto_prov` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedores` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_gasto_mp` FOREIGN KEY (`metodo_pago_id`) REFERENCES `metodos_pago` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  10. CUENTAS POR COBRAR Y POR PAGAR
-- ============================================================================

CREATE TABLE `cuentas_cobrar` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cliente_id`    INT UNSIGNED NOT NULL,
  `venta_id`      INT UNSIGNED DEFAULT NULL,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `concepto`      VARCHAR(200) DEFAULT NULL,
  `monto_original` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `saldo`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `fecha_emision` DATE NOT NULL,
  `fecha_vencimiento` DATE DEFAULT NULL,
  `estado`        ENUM('pendiente','parcial','pagada','vencida') NOT NULL DEFAULT 'pendiente',
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_cxc_cliente` (`cliente_id`),
  KEY `idx_cxc_estado` (`estado`),
  CONSTRAINT `fk_cxc_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_cxc_venta` FOREIGN KEY (`venta_id`) REFERENCES `ventas` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_cxc_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cxc_abonos` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cuenta_id`     INT UNSIGNED NOT NULL,
  `metodo_pago_id` INT UNSIGNED DEFAULT NULL,
  `caja_sesion_id` INT UNSIGNED DEFAULT NULL,
  `monto`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `referencia`    VARCHAR(60) DEFAULT NULL,
  `fecha`         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_abono_cuenta` (`cuenta_id`),
  CONSTRAINT `fk_abono_cuenta` FOREIGN KEY (`cuenta_id`) REFERENCES `cuentas_cobrar` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_abono_mp` FOREIGN KEY (`metodo_pago_id`) REFERENCES `metodos_pago` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_abono_caja` FOREIGN KEY (`caja_sesion_id`) REFERENCES `caja_sesiones` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cuentas_pagar` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `proveedor_id`  INT UNSIGNED NOT NULL,
  `compra_id`     INT UNSIGNED DEFAULT NULL,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `concepto`      VARCHAR(200) DEFAULT NULL,
  `ncf`           VARCHAR(20) DEFAULT NULL,
  `monto_original` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `saldo`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `fecha_emision` DATE NOT NULL,
  `fecha_vencimiento` DATE DEFAULT NULL,
  `estado`        ENUM('pendiente','parcial','pagada','vencida') NOT NULL DEFAULT 'pendiente',
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_cxp_prov` (`proveedor_id`),
  KEY `idx_cxp_estado` (`estado`),
  CONSTRAINT `fk_cxp_prov` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedores` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_cxp_compra` FOREIGN KEY (`compra_id`) REFERENCES `compras` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_cxp_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cxp_pagos` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cuenta_id`     INT UNSIGNED NOT NULL,
  `metodo_pago_id` INT UNSIGNED DEFAULT NULL,
  `monto`         DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  `referencia`    VARCHAR(60) DEFAULT NULL,
  `fecha`         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_pago_cuenta` (`cuenta_id`),
  CONSTRAINT `fk_pago_cuenta` FOREIGN KEY (`cuenta_id`) REFERENCES `cuentas_pagar` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pago_mp` FOREIGN KEY (`metodo_pago_id`) REFERENCES `metodos_pago` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  11. MEMBRESIAS, PUNTOS, RECOMPENSAS
-- ============================================================================

CREATE TABLE `membresias` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`        VARCHAR(120) NOT NULL,
  `tipo`          ENUM('membresia','paquete','bono') NOT NULL DEFAULT 'membresia',
  `descripcion`   VARCHAR(255) DEFAULT NULL,
  `precio`        DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `periodicidad`  ENUM('mensual','trimestral','anual','unico') NOT NULL DEFAULT 'mensual',
  `beneficios`    TEXT DEFAULT NULL,
  `sesiones_incluidas` INT NOT NULL DEFAULT 0,
  `descuento_pct` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cliente_membresias` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cliente_id`    INT UNSIGNED NOT NULL,
  `membresia_id`  INT UNSIGNED NOT NULL,
  `fecha_inicio`  DATE NOT NULL,
  `fecha_fin`     DATE DEFAULT NULL,
  `sesiones_usadas` INT NOT NULL DEFAULT 0,
  `estado`        ENUM('activa','vencida','cancelada','suspendida') NOT NULL DEFAULT 'activa',
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_cm_cliente` (`cliente_id`),
  CONSTRAINT `fk_clim_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_clim_memb` FOREIGN KEY (`membresia_id`) REFERENCES `membresias` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `puntos_niveles` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`        VARCHAR(40) NOT NULL,
  `puntos_minimos` INT NOT NULL DEFAULT 0,
  `beneficio`     VARCHAR(160) DEFAULT NULL,
  `color`         VARCHAR(9) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_nivel_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `puntos_movimientos` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cliente_id`    INT UNSIGNED NOT NULL,
  `venta_id`      INT UNSIGNED DEFAULT NULL,
  `tipo`          ENUM('acumula','canje','ajuste','vencimiento') NOT NULL DEFAULT 'acumula',
  `puntos`        INT NOT NULL DEFAULT 0,
  `concepto`      VARCHAR(160) DEFAULT NULL,
  `fecha`         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_pm_cliente` (`cliente_id`),
  CONSTRAINT `fk_pm_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pm_venta` FOREIGN KEY (`venta_id`) REFERENCES `ventas` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `recompensas` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`        VARCHAR(120) NOT NULL,
  `descripcion`   VARCHAR(255) DEFAULT NULL,
  `puntos_requeridos` INT NOT NULL DEFAULT 0,
  `valor`         DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `stock`         INT DEFAULT NULL,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `canjes` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cliente_id`    INT UNSIGNED NOT NULL,
  `recompensa_id` INT UNSIGNED NOT NULL,
  `puntos`        INT NOT NULL DEFAULT 0,
  `fecha`         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_canje_cliente` (`cliente_id`),
  CONSTRAINT `fk_canje_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_canje_recompensa` FOREIGN KEY (`recompensa_id`) REFERENCES `recompensas` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  12. MARKETING: PLANTILLAS, CAMPANAS, CUPONES
-- ============================================================================

CREATE TABLE `plantillas_mensajes` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`        VARCHAR(120) NOT NULL,
  `canal`         ENUM('whatsapp','email','sms') NOT NULL DEFAULT 'whatsapp',
  `asunto`        VARCHAR(160) DEFAULT NULL,
  `contenido`     TEXT NOT NULL,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `campanas` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`        VARCHAR(160) NOT NULL,
  `canal`         ENUM('whatsapp','email','sms','mixto') NOT NULL DEFAULT 'whatsapp',
  `plantilla_id`  INT UNSIGNED DEFAULT NULL,
  `segmento`      VARCHAR(120) DEFAULT NULL,
  `estado`        ENUM('borrador','programada','enviando','enviada','pausada') NOT NULL DEFAULT 'borrador',
  `fecha_programada` DATETIME DEFAULT NULL,
  `enviados`      INT NOT NULL DEFAULT 0,
  `abiertos`      INT NOT NULL DEFAULT 0,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  CONSTRAINT `fk_camp_plantilla` FOREIGN KEY (`plantilla_id`) REFERENCES `plantillas_mensajes` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `campana_envios` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `campana_id`    INT UNSIGNED NOT NULL,
  `cliente_id`    INT UNSIGNED DEFAULT NULL,
  `estado`        ENUM('pendiente','enviado','fallido','abierto') NOT NULL DEFAULT 'pendiente',
  `enviado_en`    DATETIME DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_ce_campana` (`campana_id`),
  CONSTRAINT `fk_ce_campana` FOREIGN KEY (`campana_id`) REFERENCES `campanas` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ce_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cupones` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `codigo`        VARCHAR(40) NOT NULL,
  `descripcion`   VARCHAR(200) DEFAULT NULL,
  `tipo`          ENUM('porcentaje','monto') NOT NULL DEFAULT 'porcentaje',
  `valor`         DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `usos_maximos`  INT DEFAULT NULL,
  `usos_actuales` INT NOT NULL DEFAULT 0,
  `fecha_inicio`  DATE DEFAULT NULL,
  `fecha_fin`     DATE DEFAULT NULL,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_cupon_codigo` (`codigo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  13. AGENDA Y CITAS
-- ============================================================================

CREATE TABLE `citas` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cliente_id`    INT UNSIGNED DEFAULT NULL,
  `empleado_id`   INT UNSIGNED DEFAULT NULL,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `fecha`         DATE NOT NULL,
  `hora_inicio`   TIME NOT NULL,
  `hora_fin`      TIME DEFAULT NULL,
  `estado`        ENUM('pendiente','confirmada','en_proceso','completada','cancelada','no_show') NOT NULL DEFAULT 'pendiente',
  `origen`        ENUM('local','portal','telefono','whatsapp') NOT NULL DEFAULT 'local',
  `total_estimado` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `notas`         VARCHAR(255) DEFAULT NULL,
  `venta_id`      INT UNSIGNED DEFAULT NULL,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_cita_fecha` (`fecha`),
  KEY `idx_cita_emp` (`empleado_id`),
  KEY `idx_cita_estado` (`estado`),
  CONSTRAINT `fk_cita_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_cita_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_cita_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_cita_venta` FOREIGN KEY (`venta_id`) REFERENCES `ventas` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cita_detalle` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cita_id`       INT UNSIGNED NOT NULL,
  `servicio_id`   INT UNSIGNED DEFAULT NULL,
  `empleado_id`   INT UNSIGNED DEFAULT NULL,
  `precio`        DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `duracion_min`  SMALLINT NOT NULL DEFAULT 30,
  PRIMARY KEY (`id`),
  KEY `idx_citd_cita` (`cita_id`),
  CONSTRAINT `fk_citd_cita` FOREIGN KEY (`cita_id`) REFERENCES `citas` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_citd_serv` FOREIGN KEY (`servicio_id`) REFERENCES `servicios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_citd_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `lista_espera` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cliente_id`    INT UNSIGNED DEFAULT NULL,
  `servicio_id`   INT UNSIGNED DEFAULT NULL,
  `empleado_id`   INT UNSIGNED DEFAULT NULL,
  `sucursal_id`   INT UNSIGNED DEFAULT NULL,
  `fecha_deseada` DATE DEFAULT NULL,
  `prioridad`     ENUM('baja','normal','alta') NOT NULL DEFAULT 'normal',
  `estado`        ENUM('en_espera','contactado','agendado','cancelado') NOT NULL DEFAULT 'en_espera',
  `notas`         VARCHAR(255) DEFAULT NULL,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  CONSTRAINT `fk_le_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_le_serv` FOREIGN KEY (`servicio_id`) REFERENCES `servicios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_le_emp` FOREIGN KEY (`empleado_id`) REFERENCES `empleados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_le_sucursal` FOREIGN KEY (`sucursal_id`) REFERENCES `sucursales` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  14. ASISTENTE IA (Groq) Y REPORTES PROGRAMADOS
-- ============================================================================

CREATE TABLE `ia_conversaciones` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `usuario_id`    INT UNSIGNED DEFAULT NULL,
  `titulo`        VARCHAR(160) DEFAULT NULL,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  CONSTRAINT `fk_iaconv_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `ia_mensajes` (
  `id`             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `conversacion_id` INT UNSIGNED NOT NULL,
  `rol`            ENUM('user','assistant','system') NOT NULL DEFAULT 'user',
  `contenido`      TEXT NOT NULL,
  `creado_en`      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_iamsg_conv` (`conversacion_id`),
  CONSTRAINT `fk_iamsg_conv` FOREIGN KEY (`conversacion_id`) REFERENCES `ia_conversaciones` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `reportes_programados` (
  `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre`        VARCHAR(160) NOT NULL,
  `tipo`          VARCHAR(60) DEFAULT NULL,
  `frecuencia`    ENUM('diario','semanal','mensual') NOT NULL DEFAULT 'mensual',
  `destinatarios` VARCHAR(255) DEFAULT NULL,
  `usuario_id`    INT UNSIGNED DEFAULT NULL,
  `activo`        TINYINT(1) NOT NULL DEFAULT 1,
  `creado_en`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  CONSTRAINT `fk_rep_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
--  DATOS DE EJEMPLO (MOCK) - coherentes con los HTML modelo
-- ============================================================================

INSERT INTO `sucursales` (`id`,`nombre`,`codigo`,`rnc`,`telefono`,`ciudad`,`es_principal`,`activa`) VALUES
 (1,'Estetica Central','SUC-001','131000001','809-555-0101','Santo Domingo',1,1),
 (2,'Beauty Spa Naco','SUC-002','131000002','809-555-0202','Santo Domingo',0,1),
 (3,'Sucursal Santiago','SUC-003','131000003','809-555-0303','Santiago',0,1);

INSERT INTO `roles` (`id`,`nombre`,`descripcion`,`es_sistema`) VALUES
 (1,'Administrador','Acceso total al sistema',1),
 (2,'Gerente','Reportes y finanzas, sin configuracion critica',1),
 (3,'Recepcion','Citas, clientes y agenda',1),
 (4,'Cajera','POS y caja',1),
 (5,'Estilista','Ver su agenda y registrar servicios',1);

INSERT INTO `cargos` (`id`,`nombre`,`comision_default`) VALUES
 (1,'Estilista',10.00),(2,'Recepcion',0.00),(3,'Cajera',0.00),
 (4,'Gerente',0.00),(5,'Masajista',12.00),(6,'Manicurista',10.00);

INSERT INTO `configuracion` (`clave`,`valor`,`grupo`,`descripcion`) VALUES
 ('nombre_sistema','Beauty & Spa Manager','negocio','Nombre comercial'),
 ('rnc_empresa','131000001','fiscal','RNC del negocio'),
 ('moneda','RD$','negocio','Simbolo de moneda'),
 ('itbis_pct','18.00','fiscal','Porcentaje de ITBIS'),
 ('puntos_por_monto','100','fidelidad','RD$ por cada punto acumulado'),
 ('valor_punto','0.50','fidelidad','Valor en RD$ de cada punto al canjear'),
 ('afp_pct','2.87','nomina','AFP empleado'),
 ('sfs_pct','3.04','nomina','SFS empleado'),
 ('tema_default','light','apariencia','Tema por defecto'),
 ('copyright','© 2014–2026 Beauty & Spa Manager. Todos los derechos reservados.','negocio','Pie de pagina');

-- Empleados (estilistas del modelo)
INSERT INTO `empleados` (`id`,`codigo`,`nombres`,`apellidos`,`cargo_id`,`sucursal_id`,`telefono`,`fecha_ingreso`,`salario_base`,`comision_pct`,`color`,`estado`) VALUES
 (1,'EMP-001','Carla','Reyes',1,1,'809-555-1001','2021-03-01',28000.00,12.00,'#0DCAA8','activo'),
 (2,'EMP-002','Luisa','Ramirez',1,1,'809-555-1002','2021-06-15',26000.00,10.00,'#3B82F6','activo'),
 (3,'EMP-003','Patricia','Nunez',6,2,'809-555-1003','2022-01-10',24000.00,10.00,'#8B5CF6','activo'),
 (4,'EMP-004','Marta','Castillo',5,1,'809-555-1004','2022-08-20',25000.00,12.00,'#F59E0B','activo'),
 (5,'EMP-005','Wesley','Adrian',4,1,'809-555-1005','2023-02-01',22000.00,0.00,'#10B981','activo');

-- Usuario admin (password de ejemplo: admin123 - cambiar en produccion)
INSERT INTO `usuarios` (`id`,`nombre`,`usuario`,`email`,`password_hash`,`rol_id`,`empleado_id`,`sucursal_id`,`activo`) VALUES
 (1,'Administrador','admin','admin@beautyspa.do','$2b$10$f4RINkhRzr6maf68onUrpeE0pZ3XkA9WEhjLyDM/BJeXBvb.1MnoK','1',NULL,1,1),
 (2,'Wesley Adrian','wesley','cajera@beautyspa.do','$2b$10$f4RINkhRzr6maf68onUrpeE0pZ3XkA9WEhjLyDM/BJeXBvb.1MnoK','4',5,1,1);

INSERT INTO `rol_permisos` (`rol_id`,`modulo`,`ver`,`crear`,`editar`,`eliminar`) VALUES
 (1,'dashboard',1,1,1,1),(1,'ventas',1,1,1,1),(1,'inventario',1,1,1,1),(1,'finanzas',1,1,1,1),(1,'configuracion',1,1,1,1),
 (2,'dashboard',1,0,0,0),(2,'finanzas',1,1,1,0),(2,'reportes',1,1,1,0),
 (3,'agenda',1,1,1,1),(3,'clientes',1,1,1,0),
 (4,'pos',1,1,1,0),(4,'caja',1,1,1,0),
 (5,'agenda',1,0,1,0);

INSERT INTO `servicio_categorias` (`id`,`nombre`,`icono`,`color`) VALUES
 (1,'Unas','bi-hand-index','#0DCAA8'),
 (2,'Cabello','bi-scissors','#3B82F6'),
 (3,'Faciales','bi-emoji-smile','#8B5CF6'),
 (4,'Masajes','bi-flower2','#F59E0B'),
 (5,'Depilacion','bi-stars','#EF4444');

INSERT INTO `servicios` (`id`,`categoria_id`,`nombre`,`precio`,`duracion_min`,`costo_insumos`,`comision_pct`) VALUES
 (1,1,'Manicure Gel',1200.00,45,180.00,10.00),
 (2,1,'Pedicure Spa',1500.00,60,220.00,10.00),
 (3,2,'Botox Capilar',3500.00,90,340.00,12.00),
 (4,2,'Keratina',4200.00,120,520.00,12.00),
 (5,2,'Tinte Completo',2500.00,120,430.00,12.00),
 (6,3,'Facial Hidratante',2200.00,60,260.00,10.00),
 (7,4,'Masaje Relajante',2800.00,60,150.00,12.00);

INSERT INTO `marcas` (`id`,`nombre`) VALUES
 (1,'L\'Oreal'),(2,'Wella'),(3,'Kerastase'),(4,'OPI'),(5,'MAC'),(6,'Moroccanoil'),(7,'Cetaphil'),(8,'Brasil Cacau');

INSERT INTO `producto_categorias` (`id`,`nombre`,`icono`) VALUES
 (1,'Cabello','bi-scissors'),(2,'Unas','bi-hand-index'),(3,'Faciales','bi-emoji-smile'),
 (4,'Corporal','bi-droplet'),(5,'Accesorios','bi-bag');

INSERT INTO `producto_subcategorias` (`id`,`categoria_id`,`nombre`) VALUES
 (1,1,'Shampoo'),(2,1,'Tratamiento'),(3,1,'Tinte'),(4,2,'Esmalte'),(5,3,'Crema');

INSERT INTO `unidades_medida` (`id`,`nombre`,`abreviatura`) VALUES
 (1,'Unidad','und'),(2,'Mililitro','ml'),(3,'Litro','L'),(4,'Gramo','g'),(5,'Onza','oz');

INSERT INTO `productos` (`id`,`codigo`,`nombre`,`categoria_id`,`subcategoria_id`,`marca_id`,`unidad_id`,`factor_consumo`,`tipo_uso`,`costo`,`precio_venta`,`stock`,`stock_minimo`,`sucursal_id`) VALUES
 (1,'PRD-001','Shampoo Profesional L\'Oreal 1L',1,1,1,3,1000.000,'ambos',450.00,950.00,40.000,10.000,1),
 (2,'PRD-002','Botox Capilar Brasil Cacau 1L',1,2,8,3,1000.000,'consumo',1200.00,0.00,5.000,8.000,1),
 (3,'PRD-003','Keratina Moroccanoil 500ml',1,2,6,2,500.000,'consumo',1800.00,0.00,6.000,5.000,1),
 (4,'PRD-004','Esmalte OPI Rojo',2,4,4,1,1.000,'venta',180.00,420.00,60.000,15.000,1),
 (5,'PRD-005','Crema Facial Cetaphil 250ml',3,5,7,2,250.000,'ambos',520.00,1150.00,12.000,6.000,1);

-- Recetas (consumo interno) para servicios
INSERT INTO `servicio_insumos` (`servicio_id`,`producto_id`,`cantidad`,`unidad_id`) VALUES
 (3,2,50.000,2),
 (4,3,80.000,2),
 (6,5,30.000,2);

INSERT INTO `proveedores` (`id`,`nombre`,`rnc`,`contacto`,`telefono`,`dias_credito`,`saldo`) VALUES
 (1,'Distribuidora Belleza RD','101234567','Juan Perez','809-555-2001',30,98300.00),
 (2,'L\'Oreal Republica Dominicana','101234568','Maria Lopez','809-555-2002',45,0.00),
 (3,'Importadora Wella','101234569','Carlos Gomez','809-555-2003',30,42500.00),
 (4,'Cosmeticos del Caribe','101234570','Ana Reyes','809-555-2004',15,0.00);

INSERT INTO `clientes` (`id`,`codigo`,`nombres`,`apellidos`,`tipo_documento`,`documento`,`telefono`,`whatsapp`,`email`,`fecha_nacimiento`,`genero`,`tipo`,`estilista_preferido_id`,`sucursal_id`,`puntos`,`nivel_fidelidad`,`total_gastado`,`visitas`) VALUES
 (1,'CLI-001','Maria','Perez','cedula','001-1234567-8','809-555-3001','809-555-3001','maria.perez@email.com','1990-03-14','F','vip',1,1,148,'vip',35000.00,8),
 (2,'CLI-002','Laura','Gomez','cedula','001-2345678-9','829-555-3002','829-555-3002','laura.gomez@email.com','1988-07-22','F','recurrente',2,1,92,'oro',18400.00,5),
 (3,'CLI-003','Carmen','Diaz','cedula','001-3456789-0','849-555-3003','849-555-3003','carmen.diaz@email.com','1995-11-02','F','recurrente',1,2,60,'plata',9800.00,3),
 (4,'CLI-004','Rosa','Martinez','cedula','001-4567890-1','809-555-3004','809-555-3004','rosa.martinez@email.com','1992-05-18','F','nuevo',NULL,1,15,'bronce',1500.00,1),
 (5,'CLI-005','Ana','Jimenez','cedula','001-5678901-2','829-555-3005','829-555-3005','ana.jimenez@email.com','1985-09-30','F','recurrente',4,1,210,'vip',42000.00,11);

INSERT INTO `cliente_galeria` (`cliente_id`,`empleado_id`,`titulo`,`servicio`,`foto_antes`,`foto_despues`,`consentimiento_publicar`,`fecha`) VALUES
 (1,1,'Keratina + Botox Capilar','Keratina','https://placehold.co/300x300/9CA3AF/ffffff?text=ANTES','https://placehold.co/300x300/0DCAA8/ffffff?text=DESPUES',1,'2026-03-12'),
 (2,2,'Coloracion Balayage','Tinte Completo','https://placehold.co/300x300/9CA3AF/ffffff?text=ANTES','https://placehold.co/300x300/F59E0B/ffffff?text=DESPUES',1,'2026-03-05');

INSERT INTO `ncf_secuencias` (`tipo`,`descripcion`,`es_electronico`,`prefijo`,`secuencia_actual`,`secuencia_hasta`,`vencimiento`) VALUES
 ('B01','Credito Fiscal',0,'B',1,5000,'2026-12-31'),
 ('B02','Consumidor Final',0,'B',1,20000,'2026-12-31'),
 ('B11','Comprobante de Compras',0,'B',1,2000,'2026-12-31'),
 ('B14','Regimen Especial',0,'B',1,1000,'2026-12-31'),
 ('B15','Gubernamental',0,'B',1,1000,'2026-12-31'),
 ('31','e-CF Credito Fiscal Electronico',1,'E',1,1000000,'2027-12-31'),
 ('32','e-CF Consumo Electronico',1,'E',1,1000000,'2027-12-31'),
 ('33','e-CF Nota de Debito',1,'E',1,100000,'2027-12-31'),
 ('34','e-CF Nota de Credito',1,'E',1,100000,'2027-12-31');

INSERT INTO `metodos_pago` (`id`,`nombre`,`tipo`,`afecta_caja`) VALUES
 (1,'Efectivo','efectivo',1),
 (2,'Tarjeta','tarjeta',1),
 (3,'Transferencia','transferencia',1),
 (4,'Deposito','deposito',1),
 (5,'Cheque','cheque',1),
 (6,'Puntos','puntos',0),
 (7,'Gift Card','giftcard',0),
 (8,'Pago Mixto','mixto',1),
 (9,'Credito','credito',0);

INSERT INTO `gasto_categorias` (`id`,`nombre`,`color`) VALUES
 (1,'Alquiler','#3B82F6'),(2,'Nomina','#0DCAA8'),(3,'Electricidad','#F59E0B'),
 (4,'Internet','#8B5CF6'),(5,'Transporte','#10B981'),(6,'Mantenimiento','#EF4444'),
 (7,'Marketing','#EC4899'),(8,'Compras menores','#6B7280');

INSERT INTO `gastos` (`categoria_id`,`sucursal_id`,`beneficiario`,`concepto`,`monto`,`itbis`,`ncf`,`tipo_ncf`,`metodo_pago_id`,`es_recurrente`,`estado`,`fecha`) VALUES
 (1,1,'Inmobiliaria Central','Alquiler del local',45000.00,0.00,'B0100000123','B01',3,1,'pagado','2026-06-01'),
 (3,1,'EDESUR','Factura de electricidad',8300.00,0.00,'B0100000456','B01',3,1,'pagado','2026-06-05'),
 (4,1,'Claro','Internet y telefono',3500.00,0.00,'B0100000789','B01',3,1,'pagado','2026-06-05'),
 (7,1,'Meta Ads','Publicidad en redes',12000.00,0.00,NULL,NULL,2,0,'pendiente','2026-06-10');

INSERT INTO `puntos_niveles` (`id`,`nombre`,`puntos_minimos`,`beneficio`,`color`) VALUES
 (1,'Bronce',0,'Acumulacion basica de puntos','#CD7F32'),
 (2,'Plata',100,'5% de descuento en productos','#9CA3AF'),
 (3,'Oro',300,'10% de descuento y prioridad de citas','#F59E0B'),
 (4,'VIP',600,'15% de descuento y servicios exclusivos','#8B5CF6');

INSERT INTO `membresias` (`id`,`nombre`,`tipo`,`precio`,`periodicidad`,`beneficios`,`sesiones_incluidas`,`descuento_pct`) VALUES
 (1,'Plan Premium','membresia',5000.00,'mensual','Servicios ilimitados de unas + 1 facial al mes',0,15.00),
 (2,'Plan Cabello Total','membresia',7500.00,'mensual','2 tratamientos capilares + lavado y secado ilimitado',0,15.00),
 (3,'Bono Regalo','bono',3000.00,'unico','Bono canjeable por servicios',0,0.00),
 (4,'Paquete Novia','paquete',15000.00,'unico','Prueba + dia del evento: maquillaje, peinado y unas',1,0.00);

INSERT INTO `recompensas` (`id`,`nombre`,`descripcion`,`puntos_requeridos`,`valor`) VALUES
 (1,'Descuento RD$500','Aplicable a cualquier servicio',100,500.00),
 (2,'Manicure Gratis','Manicure tradicional sin costo',250,1200.00),
 (3,'Facial Hidratante','Facial de cortesia',400,2200.00);

INSERT INTO `plantillas_mensajes` (`id`,`nombre`,`canal`,`asunto`,`contenido`) VALUES
 (1,'Recordatorio de cita','whatsapp',NULL,'Hola {nombre}, te recordamos tu cita de {servicio} el {fecha}. Te esperamos en Beauty & Spa.'),
 (2,'Cumpleanos','whatsapp',NULL,'Feliz cumpleanos {nombre}! Tienes un regalo especial esperandote este mes.'),
 (3,'Puntos acumulados','email','Tus puntos Beauty & Spa','Hola {nombre}, tienes {puntos} puntos acumulados. Canjealos en tu proxima visita.');

INSERT INTO `cupones` (`id`,`codigo`,`descripcion`,`tipo`,`valor`,`usos_maximos`,`fecha_inicio`,`fecha_fin`) VALUES
 (1,'BIENVENIDA10','10% en tu primera visita','porcentaje',10.00,500,'2026-01-01','2026-12-31'),
 (2,'VERANO500','RD$500 de descuento en servicios','monto',500.00,200,'2026-06-01','2026-08-31');

-- Caja abierta de ejemplo (estado por defecto del modulo)
INSERT INTO `caja_sesiones` (`id`,`sucursal_id`,`usuario_id`,`monto_apertura`,`total_ingresos`,`total_egresos`,`efectivo_esperado`,`estado`) VALUES
 (1,1,2,5000.00,68400.00,22300.00,38600.00,'abierta');

-- Cita de ejemplo
INSERT INTO `citas` (`id`,`cliente_id`,`empleado_id`,`sucursal_id`,`fecha`,`hora_inicio`,`hora_fin`,`estado`,`origen`,`total_estimado`) VALUES
 (1,1,1,1,'2026-06-20','09:00:00','10:30:00','confirmada','local',3500.00);
INSERT INTO `cita_detalle` (`cita_id`,`servicio_id`,`empleado_id`,`precio`,`duracion_min`) VALUES
 (1,3,1,3500.00,90);

-- Venta de ejemplo (POS)
INSERT INTO `ventas` (`id`,`numero`,`sucursal_id`,`cliente_id`,`empleado_id`,`caja_sesion_id`,`tipo_comprobante`,`ncf`,`fecha`,`subtotal`,`itbis`,`total`,`pagado`,`estado`) VALUES
 (1,'ORD-1042',1,1,5,1,'B02','B0200000001','2026-06-20 09:25:00',3500.00,630.00,4130.00,4130.00,'pagada');
INSERT INTO `venta_detalle` (`venta_id`,`tipo`,`servicio_id`,`empleado_id`,`descripcion`,`cantidad`,`precio_unitario`,`itbis`,`subtotal`) VALUES
 (1,'servicio',3,1,'Botox Capilar',1.000,3500.00,630.00,3500.00);
INSERT INTO `venta_pagos` (`venta_id`,`metodo_pago_id`,`monto`) VALUES
 (1,1,4130.00);
INSERT INTO `puntos_movimientos` (`cliente_id`,`venta_id`,`tipo`,`puntos`,`concepto`) VALUES
 (1,1,'acumula',35,'Compra ORD-1042');

-- ============================================================================
SET FOREIGN_KEY_CHECKS = 1;
-- FIN DEL SCRIPT BD.sql
-- ============================================================================
  