-- ========================================================
-- Empresa Servicios - Analytical & Business Views
-- ========================================================

USE `empresa_servicios`;

CREATE OR REPLACE VIEW `vista_empresas_alto_valor` AS SELECT 
    e.NIF,
    e.Nombre AS Empresa,
    s.Codigo_servicio,
    s.Precio_mes,
    s.Tipo_servicio,
    pr.Nombre AS Proyecto
FROM servicio s
JOIN empresa e ON s.NIF_empresa = e.NIF
LEFT JOIN proyecto pr ON s.Cod_Proyecto = pr.Cod_Proyecto
WHERE s.Precio_mes > 50000
ORDER BY s.Precio_mes DESC;

CREATE OR REPLACE VIEW `vista_empresas_num_servicios` AS SELECT 
    e.NIF,
    e.Nombre AS Empresa,
    e.Telefono,
    COUNT(s.Codigo_servicio) AS Num_servicios
FROM empresa e
LEFT JOIN servicio s ON e.NIF = s.NIF_empresa
GROUP BY e.NIF, e.Nombre, e.Telefono;

CREATE OR REPLACE VIEW `vista_empresas_sin_servicios` AS SELECT 
    e.NIF,
    e.Nombre,
    e.Telefono
FROM empresa e
LEFT JOIN servicio s ON e.NIF = s.NIF_empresa
WHERE s.NIF_empresa IS NULL;

CREATE OR REPLACE VIEW `vista_jerarquia_directivos` AS SELECT 
    jefe.cod_Asignacion AS Cod_Directivo,
    jefe.Nombre AS Nombre_Directivo,
    jefe.Apellido AS Apellido_Directivo,
    empleado.cod_Asignacion AS Cod_Empleado,
    empleado.Nombre AS Nombre_Empleado,
    empleado.Apellido AS Apellido_Empleado,
    empleado.Especialidad
FROM directivo d
JOIN personal jefe ON d.cod_Asignacion = jefe.cod_Asignacion
JOIN personal empleado ON d.cod_Personal = empleado.cod_Asignacion;

CREATE OR REPLACE VIEW `vista_participacion_proyectos` AS SELECT 
    p.cod_Asignacion,
    p.Nombre,
    p.Apellido,
    p.Especialidad,
    pr.Nombre AS Nombre_Proyecto,
    pr.Esfuerzo,
    pa.Porcentaje_participacion
FROM participa pa
JOIN personal p ON pa.cod_Asignacion_personal = p.cod_Asignacion
JOIN proyecto pr ON pa.Cod_Proyecto = pr.Cod_Proyecto
ORDER BY pa.Porcentaje_participacion DESC;

CREATE OR REPLACE VIEW `vista_participantes_por_proyecto` AS SELECT 
    pr.Cod_Proyecto,
    pr.Nombre AS Nombre_proyecto,
    COUNT(pa.cod_Asignacion_personal) AS Num_participantes
FROM proyecto pr
LEFT JOIN participa pa ON pr.Cod_Proyecto = pa.Cod_Proyecto
GROUP BY pr.Cod_Proyecto, pr.Nombre;

CREATE OR REPLACE VIEW `vista_precio_medio_servicios` AS SELECT 
    Tipo_servicio,
    COUNT(*) AS Num_servicios,
    ROUND(AVG(Precio_mes), 2) AS Precio_medio,
    MIN(Precio_mes) AS Precio_minimo,
    MAX(Precio_mes) AS Precio_maximo
FROM servicio
GROUP BY Tipo_servicio;

CREATE OR REPLACE VIEW `vista_proyectos_desarrollo` AS SELECT 
    pr.Cod_Proyecto,
    pr.Nombre AS Nombre_Proyecto,
    pr.Esfuerzo,
    pd.Presupuesto
FROM pro_desarrollo pd
JOIN proyecto pr ON pd.Cod_Proyecto = pr.Cod_Proyecto
ORDER BY pd.Presupuesto DESC;

CREATE OR REPLACE VIEW `vista_proyectos_estrategicos` AS SELECT 
    pr.Cod_Proyecto,
    pr.Nombre AS Nombre_Proyecto,
    pr.Esfuerzo,
    pe.Plazo_Ejecucion,
    p.Nombre AS Nombre_Directivo,
    p.Apellido AS Apellido_Directivo,
    p.Telefono AS Telefono_Directivo
FROM pro_estrategico pe
JOIN proyecto pr ON pe.Cod_Proyecto = pr.Cod_Proyecto
LEFT JOIN directivo d ON pe.cod_Directivo = d.cod_Asignacion
LEFT JOIN personal p ON d.cod_Asignacion = p.cod_Asignacion;

CREATE OR REPLACE VIEW `vista_resumen_general` AS SELECT
    (SELECT COUNT(*) FROM empresa)         AS Total_empresas,
    (SELECT COUNT(*) FROM personal)        AS Total_personal,
    (SELECT COUNT(*) FROM personal
     WHERE Actividad = 'Directivo')        AS Total_directivos,
    (SELECT COUNT(*) FROM personal
     WHERE Actividad = 'Plantilla')        AS Total_plantilla,
    (SELECT COUNT(*) FROM proyecto)        AS Total_proyectos,
    (SELECT COUNT(*) FROM pro_desarrollo)  AS Proyectos_desarrollo,
    (SELECT COUNT(*) FROM pro_estrategico) AS Proyectos_estrategicos,
    (SELECT COUNT(*) FROM servicio)        AS Total_servicios,
    (SELECT SUM(Precio_mes) FROM servicio) AS Facturacion_total;


