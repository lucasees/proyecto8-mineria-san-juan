-- Proyecto 8: empleo en San Juan
-- 02: control de carga y consultas

USE empleo_sanjuan;
GO

-- Control de carga
SELECT COUNT(*) AS filas,
       SUM(puestos) AS suma,
       SUM(CASE WHEN puestos IS NULL THEN 1 ELSE 0 END) AS sin_dato
FROM dbo.empleo;

-- Mirar los valores: San Juan, 1° trimestre de 2026
SELECT TOP 14 provincia, letra, sector_corto, anio, [trim], puestos
FROM dbo.empleo
WHERE provincia = N'San Juan' AND anio = 2026 AND [trim] = 1
ORDER BY letra;

-- Paso 6: promedio anual, sin agro, pesca ni minería (letras A, B y C afuera)
WITH por_trimestre AS (
    SELECT provincia, anio, [trim], SUM(puestos) AS puestos
    FROM dbo.empleo
    WHERE provincia IN (N'San Juan', N'La Rioja', N'San Luis')
      AND letra NOT IN ('A', 'B', 'C')
      AND anio <= 2025
    GROUP BY provincia, anio, [trim]
)
SELECT provincia, anio, ROUND(AVG(1.0 * puestos), 0) AS puestos
FROM por_trimestre
WHERE anio IN (2003, 2013, 2025)
GROUP BY provincia, anio
ORDER BY provincia, anio;

-- Paso 7: índice 2003 = 100, sin agro, pesca ni minería
WITH por_trimestre AS (
    SELECT provincia, anio, [trim], SUM(puestos) AS puestos
    FROM dbo.empleo
    WHERE provincia IN (N'San Juan', N'La Rioja', N'San Luis')
      AND letra NOT IN ('A', 'B', 'C')
      AND anio <= 2025
    GROUP BY provincia, anio, [trim]
),
anual AS (
    SELECT provincia, anio, AVG(1.0 * puestos) AS puestos
    FROM por_trimestre
    GROUP BY provincia, anio
)
SELECT a.provincia, a.anio, ROUND(100.0 * a.puestos / b.puestos, 0) AS indice
FROM anual AS a
JOIN anual AS b ON b.provincia = a.provincia AND b.anio = 2003
WHERE a.anio IN (2003, 2013, 2025)
ORDER BY a.provincia, a.anio;

-- Paso 8: San Juan, promedio anual por sector y cambio desde 2013 (el máximo)
SELECT letra, sector_corto,
       ROUND(AVG(CASE WHEN anio = 2003 THEN 1.0 * puestos END), 0) AS p2003,
       ROUND(AVG(CASE WHEN anio = 2013 THEN 1.0 * puestos END), 0) AS p2013,
       ROUND(AVG(CASE WHEN anio = 2025 THEN 1.0 * puestos END), 0) AS p2025,
       ROUND(AVG(CASE WHEN anio = 2025 THEN 1.0 * puestos END)
           - AVG(CASE WHEN anio = 2013 THEN 1.0 * puestos END), 0) AS cambio_desde_2013
FROM dbo.empleo
WHERE provincia = N'San Juan'
GROUP BY letra, sector_corto
ORDER BY cambio_desde_2013;

-- Paso 9: total de San Juan con los 14 sectores (promedio anual)
WITH por_trimestre AS (
    SELECT anio, [trim], SUM(puestos) AS puestos
    FROM dbo.empleo
    WHERE provincia = N'San Juan'
      AND anio <= 2025
    GROUP BY anio, [trim]
)
SELECT anio, ROUND(AVG(1.0 * puestos), 0) AS puestos
FROM por_trimestre
WHERE anio IN (2003, 2013, 2025)
GROUP BY anio
ORDER BY anio;

-- Paso 10a: índice 2003 = 100 CON agro (solo pesca y minería afuera)
WITH por_trimestre AS (
    SELECT provincia, anio, [trim], SUM(puestos) AS puestos
    FROM dbo.empleo
    WHERE provincia IN (N'San Juan', N'La Rioja', N'San Luis')
      AND letra NOT IN ('B', 'C')
      AND anio <= 2025
    GROUP BY provincia, anio, [trim]
),
anual AS (
    SELECT provincia, anio, AVG(1.0 * puestos) AS puestos
    FROM por_trimestre
    GROUP BY provincia, anio
)
SELECT a.provincia, a.anio, ROUND(100.0 * a.puestos / b.puestos, 0) AS indice
FROM anual AS a
JOIN anual AS b ON b.provincia = a.provincia AND b.anio = 2003
WHERE a.anio IN (2013, 2025)
ORDER BY a.provincia, a.anio;

-- Paso 10b: minería (letra C) en 2025, promedio anual
SELECT provincia, ROUND(AVG(1.0 * puestos), 0) AS mineria_2025
FROM dbo.empleo
WHERE provincia IN (N'San Juan', N'La Rioja', N'San Luis')
  AND letra = 'C'
  AND anio = 2025
GROUP BY provincia
ORDER BY provincia;