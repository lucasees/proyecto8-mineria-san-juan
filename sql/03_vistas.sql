-- Proyecto 8: empleo en San Juan
-- 03: vistas para Power BI

USE empleo_sanjuan;
GO

-- Promedio anual por provincia y sector (hasta 2025, el último año completo)
CREATE OR ALTER VIEW dbo.vw_empleo_anual AS
SELECT provincia, letra, sector_corto, anio, AVG(1.0 * puestos) AS puestos
FROM dbo.empleo
WHERE anio <= 2025
GROUP BY provincia, letra, sector_corto, anio;
GO

-- La escala: construcción registrada contra el pico de obra de Vicuña
CREATE OR ALTER VIEW dbo.vw_escala AS
SELECT 1 AS orden, N'Construcción registrada, 1° trim. 2026' AS concepto, puestos AS trabajadores, N'Ministerio de Trabajo' AS fuente
FROM dbo.empleo
WHERE provincia = N'San Juan' AND letra = 'F' AND anio = 2026 AND [trim] = 1
UNION ALL
SELECT 2, N'Pico de obra de Vicuña, proyección más baja', 10000, N'Forbes Argentina, 09/12/2026'
UNION ALL
SELECT 3, N'Pico de obra de Vicuña, proyección más alta', 12000, N'iProfesional, 23/02/2026'
UNION ALL
SELECT 4, N'Máximo de la construcción, 2° trim. 2013', puestos, N'Ministerio de Trabajo'
FROM dbo.empleo
WHERE provincia = N'San Juan' AND letra = 'F' AND anio = 2013 AND [trim] = 2;
GO

-- Control
SELECT COUNT(*) AS filas, SUM(CASE WHEN puestos IS NULL THEN 1 ELSE 0 END) AS sin_dato
FROM dbo.vw_empleo_anual;

SELECT * FROM dbo.vw_escala ORDER BY orden;
