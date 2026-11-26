-- ========================================================
-- Empresa Servicios - Functions, Stored Procedures & Triggers
-- ========================================================

USE `empresa_servicios`;

-- ------------------------
-- Functions
-- ------------------------

DELIMITER //
CREATE FUNCTION `fn_contar_participantes_proyecto`(p_cod_proy INT) RETURNS int(11)
    READS SQL DATA
BEGIN
    DECLARE total INT;
    SELECT COUNT(*) INTO total
    FROM participa
    WHERE Cod_Proyecto = p_cod_proy;
    RETURN IFNULL(total, 0);
END//
DELIMITER ;

DELIMITER //
CREATE FUNCTION `fn_contar_plantilla_directivo`(p_cod_dir INT) RETURNS int(11)
    READS SQL DATA
BEGIN
    DECLARE total INT;
    SELECT COUNT(*) INTO total
    FROM directivo d
    JOIN personal p ON d.cod_Personal = p.cod_Asignacion
    WHERE d.cod_Asignacion = p_cod_dir
      AND p.Actividad = 'Plantilla';
    RETURN IFNULL(total, 0);
END//
DELIMITER ;

DELIMITER //
CREATE FUNCTION `fn_contar_servicios_empresa`(p_nif VARCHAR(9)) RETURNS int(11)
    READS SQL DATA
BEGIN
    DECLARE total INT;
    SELECT COUNT(*) INTO total
    FROM servicio
    WHERE NIF_empresa = p_nif;
    RETURN IFNULL(total, 0);
END//
DELIMITER ;

DELIMITER //
CREATE FUNCTION `fn_coste_mensual_empresa`(p_nif VARCHAR(9)) RETURNS decimal(12,2)
    READS SQL DATA
BEGIN
    DECLARE total DECIMAL(12,2);
    SELECT SUM(Precio_mes) INTO total
    FROM servicio
    WHERE NIF_empresa = p_nif;
    RETURN IFNULL(total, 0.00);
END//
DELIMITER ;

DELIMITER //
CREATE FUNCTION `fn_dedicacion_total_empleado`(p_cod_asig INT) RETURNS decimal(6,2)
    READS SQL DATA
BEGIN
    DECLARE total DECIMAL(6,2);
    SELECT SUM(Porcentaje_participacion) INTO total
    FROM participa
    WHERE cod_Asignacion_personal = p_cod_asig;
    RETURN IFNULL(total, 0.00);
END//
DELIMITER ;

DELIMITER //
CREATE FUNCTION `fn_es_proyecto_desarrollo`(p_cod_proy INT) RETURNS tinyint(1)
    READS SQL DATA
BEGIN
    DECLARE existe TINYINT(1);
    SELECT COUNT(*) INTO existe
    FROM pro_desarrollo
    WHERE Cod_Proyecto = p_cod_proy;
    RETURN IF(existe > 0, 1, 0);
END//
DELIMITER ;

DELIMITER //
CREATE FUNCTION `fn_nombre_jefe_directo`(p_cod_asig INT) RETURNS varchar(101) CHARSET utf8mb4 COLLATE utf8mb4_uca1400_ai_ci
    READS SQL DATA
BEGIN
    DECLARE v_cod_jefe INT;
    DECLARE v_nombre   VARCHAR(101);

    SELECT cod_Asignacion INTO v_cod_jefe
    FROM directivo
    WHERE cod_Personal = p_cod_asig
    LIMIT 1;

    SELECT CONCAT(Nombre, ' ', Apellido) INTO v_nombre
    FROM personal
    WHERE cod_Asignacion = v_cod_jefe
    LIMIT 1;

    RETURN IFNULL(v_nombre, 'Sin jefe asignado');
END//
DELIMITER ;

DELIMITER //
CREATE FUNCTION `fn_plazo_proyecto_estrategico`(p_cod_proy INT) RETURNS varchar(50) CHARSET utf8mb4 COLLATE utf8mb4_uca1400_ai_ci
    READS SQL DATA
BEGIN
    DECLARE v_plazo VARCHAR(50);
    SELECT Plazo_Ejecucion INTO v_plazo
    FROM pro_estrategico
    WHERE Cod_Proyecto = p_cod_proy
    LIMIT 1;
    RETURN IFNULL(v_plazo, 'No es estratégico');
END//
DELIMITER ;

DELIMITER //
CREATE FUNCTION `fn_precio_medio_personal`() RETURNS decimal(10,2)
    READS SQL DATA
BEGIN
    DECLARE media DECIMAL(10,2);
    SELECT AVG(Precio_mes) INTO media
    FROM servicio
    WHERE Tipo_servicio = 'Personal';
    RETURN IFNULL(media, 0.00);
END//
DELIMITER ;

DELIMITER //
CREATE FUNCTION `fn_presupuesto_maximo`() RETURNS decimal(12,2)
    READS SQL DATA
BEGIN
    DECLARE maximo DECIMAL(12,2);
    SELECT MAX(Presupuesto) INTO maximo
    FROM pro_desarrollo;
    RETURN IFNULL(maximo, 0.00);
END//
DELIMITER ;

-- ------------------------
-- Stored Procedures
-- ------------------------

DELIMITER //
CREATE PROCEDURE `sp_actualizar_precio_servicio`(
    IN  p_cod_serv  INT,
    IN  p_nuevo_precio DECIMAL(10,2),
    OUT p_error     INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION, SQLWARNING
    BEGIN
        ROLLBACK;
        SET p_error = 1;
    END;

    SET p_error = 0;
    START TRANSACTION;
        UPDATE servicio
        SET Precio_mes = p_nuevo_precio
        WHERE Codigo_servicio = p_cod_serv;

        IF ROW_COUNT() = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: Código de servicio no encontrado';
        END IF;
    COMMIT;
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE `sp_crear_proyecto_desarrollo`(
    IN  p_cod_proy    INT,
    IN  p_nombre      VARCHAR(50),
    IN  p_esfuerzo    DECIMAL(5,2),
    IN  p_presupuesto DECIMAL(12,2),
    OUT p_error       INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_error = 1;
    END;

    SET p_error = 0;
    START TRANSACTION;
        INSERT INTO proyecto (Cod_Proyecto, Nombre, Esfuerzo)
        VALUES (p_cod_proy, p_nombre, p_esfuerzo);

        INSERT INTO pro_desarrollo (Cod_Proyecto, Presupuesto)
        VALUES (p_cod_proy, p_presupuesto);
    COMMIT;
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE `sp_insertar_empresa`(
    IN  p_nif      VARCHAR(9),
    IN  p_nombre   VARCHAR(50),
    IN  p_telefono VARCHAR(20),
    OUT p_error    INT
)
BEGIN
    DECLARE CONTINUE HANDLER FOR 1062 SET p_error = 1;
    SET p_error = 0;
    INSERT INTO empresa (NIF, Nombre, Telefono)
    VALUES (p_nif, p_nombre, p_telefono);
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE `sp_insertar_personal`(
    IN  p_cod         INT,
    IN  p_nombre      VARCHAR(50),
    IN  p_apellido    VARCHAR(50),
    IN  p_direccion   VARCHAR(150),
    IN  p_actividad   VARCHAR(50),
    IN  p_telefono    VARCHAR(20),
    IN  p_especialidad VARCHAR(50),
    OUT p_error       INT
)
BEGIN
    DECLARE CONTINUE HANDLER FOR 1062 SET p_error = 1;
    SET p_error = 0;
    INSERT INTO personal
        (cod_Asignacion, Nombre, Apellido, Direccion, Actividad, Telefono, Especialidad)
    VALUES
        (p_cod, p_nombre, p_apellido, p_direccion, p_actividad, p_telefono, p_especialidad);
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE `sp_listar_estrategicos_con_gestor`()
BEGIN
    SELECT
        pr.Cod_Proyecto,
        pr.Nombre          AS nombre_proyecto,
        pr.Esfuerzo,
        pe.Plazo_Ejecucion,
        p.Nombre           AS nombre_directivo,
        p.Apellido         AS apellido_directivo
    FROM pro_estrategico pe
    JOIN proyecto pr ON pe.Cod_Proyecto = pr.Cod_Proyecto
    JOIN personal p  ON pe.cod_Directivo = p.cod_Asignacion
    ORDER BY pr.Cod_Proyecto;
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE `sp_listar_personal_directivo`(IN p_cod_dir INT)
BEGIN
    SELECT
        p.cod_Asignacion,
        p.Nombre,
        p.Apellido,
        p.Actividad,
        p.Especialidad,
        p.Telefono
    FROM personal p
    JOIN directivo d ON p.cod_Asignacion = d.cod_Personal
    WHERE d.cod_Asignacion = p_cod_dir
    ORDER BY p.Apellido;
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE `sp_listar_proyectos_empleado`(IN p_cod_asig INT)
BEGIN
    SELECT
        pr.Cod_Proyecto,
        pr.Nombre             AS nombre_proyecto,
        pr.Esfuerzo,
        pa.Porcentaje_participacion
    FROM proyecto pr
    JOIN participa pa ON pr.Cod_Proyecto = pa.Cod_Proyecto
    WHERE pa.cod_Asignacion_personal = p_cod_asig
    ORDER BY pa.Porcentaje_participacion DESC;
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE `sp_listar_servicios_personal_empresa`(IN p_nif VARCHAR(9))
BEGIN
    SELECT
        s.Codigo_servicio,
        s.Precio_mes,
        p.Nombre,
        p.Apellido,
        p.Especialidad
    FROM servicio s
    JOIN personal p ON s.cod_Asignacion = p.cod_Asignacion
    WHERE s.NIF_empresa = p_nif
      AND s.Tipo_servicio = 'Personal'
    ORDER BY s.Precio_mes DESC;
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE `sp_registrar_servicio_personal`(
    IN  p_cod_serv  INT,
    IN  p_nif       VARCHAR(9),
    IN  p_precio    DECIMAL(10,2),
    IN  p_cod_asig  INT,
    OUT p_error     INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_error = 1;
        ROLLBACK;
    END;

    SET p_error = 0;
    START TRANSACTION;
        INSERT INTO servicio 
            (Codigo_servicio, NIF_empresa, Precio_mes, Tipo_servicio, cod_Asignacion, Cod_Proyecto)
        VALUES 
            (p_cod_serv, p_nif, p_precio, 'Personal', p_cod_asig, NULL);
    COMMIT;
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE `sp_resumen_servicios_empresa`(
    IN  p_nif           VARCHAR(9),
    OUT p_num_personal  INT,
    OUT p_num_proyectos INT,
    OUT p_coste_total   DECIMAL(12,2)
)
BEGIN
    SELECT
        SUM(CASE WHEN Tipo_servicio = 'Personal'  THEN 1 ELSE 0 END),
        SUM(CASE WHEN Tipo_servicio = 'Proyectos' THEN 1 ELSE 0 END)
    INTO p_num_personal, p_num_proyectos
    FROM servicio
    WHERE NIF_empresa = p_nif;

    -- Reutiliza la función fn_coste_mensual_empresa
    SET p_coste_total = fn_coste_mensual_empresa(p_nif);
END//
DELIMITER ;

-- ------------------------
-- Integrity Triggers
-- ------------------------

DELIMITER //
CREATE TRIGGER TR_SERVICIO_INSERT_INTEGRITY
BEFORE INSERT ON servicio
FOR EACH ROW
BEGIN
    -- -> Validación para tipo Personal 
    IF NEW.Tipo_servicio = 'Personal' AND (NEW.cod_Asignacion IS NULL OR NEW.Cod_Proyecto IS NOT NULL) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Error: Tipo Personal requiere cod_Asignacion y Cod_Proyecto en NULL';
    END IF;

    -- -> Validación para tipo Proyectos
    IF NEW.Tipo_servicio = 'Proyectos' AND (NEW.Cod_Proyecto IS NULL OR NEW.cod_Asignacion IS NOT NULL) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Error: Tipo Proyectos requiere Cod_Proyecto y cod_Asignacion en NULL';
    END IF;
END//
DELIMITER ;

DELIMITER //
CREATE TRIGGER TR_SERVICIO_UPDATE_INTEGRITY
BEFORE UPDATE ON servicio
FOR EACH ROW
BEGIN
    IF NEW.Tipo_servicio = 'Personal' AND (NEW.cod_Asignacion IS NULL OR NEW.Cod_Proyecto IS NOT NULL) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Error: Actualización inválida para servicio de Personal';
    END IF;

    IF NEW.Tipo_servicio = 'Proyectos' AND (NEW.Cod_Proyecto IS NULL OR NEW.cod_Asignacion IS NOT NULL) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Error: Actualización inválida para servicio de Proyectos';
    END IF;
END//
DELIMITER ;

