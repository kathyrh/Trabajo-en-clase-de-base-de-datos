USE master;
GO

IF DB_ID('TIENDA_TEC') IS NOT NULL
BEGIN
    ALTER DATABASE TIENDA_TEC SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE TIENDA_TEC;
END
GO

CREATE DATABASE TIENDA_TEC;
GO

USE TIENDA_TEC;
GO

-- Crear tablas
CREATE TABLE PRODUCTOS (
    IdProducto INT IDENTITY(1,1) PRIMARY KEY,
    Descripcion VARCHAR(100),
    Precio FLOAT,
    Stock INT
);

CREATE TABLE VENTAS (
    IdVenta INT IDENTITY(1,1) PRIMARY KEY,
    IdProducto INT,
    Cantidad INT,
    Fecha DATETIME,
    FOREIGN KEY (IdProducto) REFERENCES PRODUCTOS(IdProducto)
);

-- Insertar datos
INSERT INTO PRODUCTOS (Descripcion, Precio, Stock) VALUES
('Laptop HP', 500000, 10),
('Mouse Logitech', 15000, 25),
('Teclado Mecánico', 35000, 15),
('Monitor Samsung', 120000, 8),
('Disco Duro 1TB', 60000, 5);

SELECT * FROM PRODUCTOS;

USE TIENDA_TEC;
GO

-- 🔹 Rango de precios
SELECT * 
FROM PRODUCTOS
WHERE Precio BETWEEN 100 AND 1000;

-- 🔹 Búsqueda por texto
SELECT * 
FROM PRODUCTOS
WHERE Descripcion LIKE '%Pro%';

-- 🔹 Valor total del inventario
SELECT SUM(Precio * Stock) AS TotalInventario
FROM PRODUCTOS;

-- 🔹 Precio promedio
SELECT AVG(Precio) AS Promedio
FROM PRODUCTOS;

USE TIENDA_TEC;
GO

-- 🔹 Catálogo ordenado
CREATE PROCEDURE sp_CatalogoOrdenado
AS
BEGIN
    SELECT * 
    FROM PRODUCTOS
    ORDER BY Precio DESC;
END;
GO

-- 🔹 Alerta de existencias
CREATE PROCEDURE sp_AlertaExistencias
    @Limite INT
AS
BEGIN
    SELECT * 
    FROM PRODUCTOS
    WHERE Stock < @Limite;
END;
GO

-- 🔹 Registrar venta
CREATE PROCEDURE sp_RegistrarTransaccion
    @IdProducto INT,
    @Cantidad INT
AS
BEGIN
    INSERT INTO VENTAS (IdProducto, Cantidad, Fecha)
    VALUES (@IdProducto, @Cantidad, GETDATE());
END;
GO

-- 🔹 Cambiar precio
CREATE PROCEDURE sp_CambiarCosto
    @IdProducto INT,
    @NuevoPrecio FLOAT
AS
BEGIN
    UPDATE PRODUCTOS
    SET Precio = @NuevoPrecio
    WHERE IdProducto = @IdProducto;
END;
GO
EXEC sp_CatalogoOrdenado;
EXEC sp_AlertaExistencias 10;
EXEC sp_RegistrarTransaccion 1, 1;
EXEC sp_CambiarCosto 1, 99999;

SELECT 
    P.Descripcion,
    SUM(V.Cantidad) AS TotalVendido
FROM VENTAS V
INNER JOIN PRODUCTOS P ON V.IdProducto = P.IdProducto
GROUP BY P.Descripcion;

