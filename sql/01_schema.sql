-- ========================================================
-- Empresa Servicios - Database Schema (MariaDB / MySQL)
-- ========================================================

CREATE DATABASE IF NOT EXISTS `empresa_servicios`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_uca1400_ai_ci;

USE `empresa_servicios`;

-- Table: empresa
CREATE TABLE IF NOT EXISTS `empresa` (
  `NIF` varchar(9) NOT NULL,
  `Nombre` varchar(50) NOT NULL,
  `Telefono` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`NIF`),
  KEY `idx_empresa_nombre` (`Nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Table: personal
CREATE TABLE IF NOT EXISTS `personal` (
  `cod_Asignacion` int(3) NOT NULL,
  `Nombre` varchar(50) NOT NULL,
  `Apellido` varchar(50) NOT NULL,
  `Direccion` varchar(150) DEFAULT NULL,
  `Actividad` varchar(50) DEFAULT NULL,
  `Telefono` varchar(20) DEFAULT NULL,
  `Especialidad` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`cod_Asignacion`),
  KEY `idx_personal_apellido` (`Apellido`),
  KEY `idx_personal_actividad` (`Actividad`),
  KEY `idx_personal_especialidad` (`Especialidad`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Table: directivo
CREATE TABLE IF NOT EXISTS `directivo` (
  `cod_Asignacion` int(3) NOT NULL,
  `cod_Personal` int(3) NOT NULL,
  PRIMARY KEY (`cod_Asignacion`,`cod_Personal`),
  UNIQUE KEY `cod_Personal` (`cod_Personal`),
  CONSTRAINT `directivo_ibfk_1` FOREIGN KEY (`cod_Asignacion`) REFERENCES `personal` (`cod_Asignacion`) ON DELETE CASCADE,
  CONSTRAINT `directivo_ibfk_2` FOREIGN KEY (`cod_Personal`) REFERENCES `personal` (`cod_Asignacion`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Table: proyecto
CREATE TABLE IF NOT EXISTS `proyecto` (
  `Cod_Proyecto` int(3) NOT NULL,
  `Nombre` varchar(50) NOT NULL,
  `Esfuerzo` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`Cod_Proyecto`),
  KEY `idx_proyecto_nombre` (`Nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Table: pro_desarrollo
CREATE TABLE IF NOT EXISTS `pro_desarrollo` (
  `Cod_Proyecto` int(3) NOT NULL,
  `Presupuesto` decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (`Cod_Proyecto`),
  KEY `idx_pro_desarrollo_presupuesto` (`Presupuesto`),
  CONSTRAINT `pro_desarrollo_ibfk_1` FOREIGN KEY (`Cod_Proyecto`) REFERENCES `proyecto` (`Cod_Proyecto`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Table: pro_estrategico
CREATE TABLE IF NOT EXISTS `pro_estrategico` (
  `Cod_Proyecto` int(3) NOT NULL,
  `Plazo_Ejecucion` varchar(50) DEFAULT NULL,
  `cod_Directivo` int(3) DEFAULT NULL,
  PRIMARY KEY (`Cod_Proyecto`),
  KEY `idx_pro_estrategico_directivo` (`cod_Directivo`),
  CONSTRAINT `pro_estrategico_ibfk_1` FOREIGN KEY (`Cod_Proyecto`) REFERENCES `proyecto` (`Cod_Proyecto`) ON UPDATE CASCADE,
  CONSTRAINT `pro_estrategico_ibfk_2` FOREIGN KEY (`cod_Directivo`) REFERENCES `directivo` (`cod_Asignacion`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Table: participa
CREATE TABLE IF NOT EXISTS `participa` (
  `cod_Asignacion_personal` int(3) NOT NULL,
  `Cod_Proyecto` int(3) NOT NULL,
  `Porcentaje_participacion` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`cod_Asignacion_personal`,`Cod_Proyecto`),
  KEY `Cod_Proyecto` (`Cod_Proyecto`),
  CONSTRAINT `participa_ibfk_1` FOREIGN KEY (`cod_Asignacion_personal`) REFERENCES `personal` (`cod_Asignacion`) ON UPDATE CASCADE,
  CONSTRAINT `participa_ibfk_2` FOREIGN KEY (`Cod_Proyecto`) REFERENCES `proyecto` (`Cod_Proyecto`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Table: servicio
CREATE TABLE IF NOT EXISTS `servicio` (
  `Codigo_servicio` int(3) NOT NULL,
  `NIF_empresa` varchar(9) NOT NULL,
  `Precio_mes` decimal(10,2) DEFAULT NULL,
  `Tipo_servicio` enum('Personal','Proyectos') NOT NULL,
  `cod_Asignacion` int(3) DEFAULT NULL,
  `Cod_Proyecto` int(3) DEFAULT NULL,
  PRIMARY KEY (`Codigo_servicio`),
  KEY `cod_Asignacion` (`cod_Asignacion`),
  KEY `Cod_Proyecto` (`Cod_Proyecto`),
  KEY `idx_servicio_tipo` (`Tipo_servicio`),
  KEY `idx_servicio_precio` (`Precio_mes`),
  KEY `idx_servicio_nif_empresa` (`NIF_empresa`),
  CONSTRAINT `servicio_ibfk_1` FOREIGN KEY (`NIF_empresa`) REFERENCES `empresa` (`NIF`) ON UPDATE CASCADE,
  CONSTRAINT `servicio_ibfk_2` FOREIGN KEY (`cod_Asignacion`) REFERENCES `personal` (`cod_Asignacion`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `servicio_ibfk_3` FOREIGN KEY (`Cod_Proyecto`) REFERENCES `proyecto` (`Cod_Proyecto`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

