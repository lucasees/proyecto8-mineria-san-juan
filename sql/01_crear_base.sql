-- Proyecto 8: empleo en San Juan
-- 01: creación de la base y de la tabla, y carga de datos

IF DB_ID('empleo_sanjuan') IS NULL
    CREATE DATABASE empleo_sanjuan;
GO
USE empleo_sanjuan;
GO

-- Tabla de empleo: una fila por provincia, sector, año y trimestre
DROP TABLE IF EXISTS dbo.empleo;
CREATE TABLE dbo.empleo (
    provincia    nvarchar(30) NOT NULL,
    letra        char(1)      NOT NULL,
    sector_corto nvarchar(40) NOT NULL,
    anio         int          NOT NULL,
    [trim]       int          NOT NULL,
    puestos      int          NULL,
    CONSTRAINT pk_empleo PRIMARY KEY (provincia, letra, anio, [trim])
);
GO

-- Carga del CSV (viene de la Mac: UTF-8 y saltos de línea LF)
BULK INSERT dbo.empleo
FROM 'C:\proyecto8\sql_empleo.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, CODEPAGE = '65001', ROWTERMINATOR = '0x0a');
GO
