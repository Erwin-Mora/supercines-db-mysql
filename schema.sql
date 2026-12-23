-- Creación e inicialización de la base de datos
DROP DATABASE IF EXISTS supercines_db;
CREATE DATABASE supercines_db;
USE supercines_db;

-- 1. Tabla COMPLEJO
CREATE TABLE COMPLEJO (
    ID_Complejo INT AUTO_INCREMENT,
    Nombre VARCHAR(100) NOT NULL,
    Direccion VARCHAR(200) NOT NULL,
    Ciudad VARCHAR(50) DEFAULT 'Guayaquil',
    
    CONSTRAINT PK_Complejo PRIMARY KEY (ID_Complejo)
);

-- 2. Tabla SALA
CREATE TABLE SALA (
    ID_Sala INT AUTO_INCREMENT,
    Num_Sala INT NOT NULL,
    Capacidad_Maxima INT NOT NULL,
    Tipo_Sala VARCHAR(30) DEFAULT 'Normal',
    ID_Complejo INT NOT NULL,
    
    CONSTRAINT PK_Sala PRIMARY KEY (ID_Sala),
    CONSTRAINT FK_Sala_Complejo FOREIGN KEY (ID_Complejo) 
        REFERENCES COMPLEJO(ID_Complejo) ON DELETE CASCADE,
    CONSTRAINT CHK_Capacidad CHECK (Capacidad_Maxima > 0),
    CONSTRAINT CHK_TipoSala CHECK (Tipo_Sala IN ('Normal', 'VIP', 'IMAX', '3D', '4DX'))
);

-- 3. Tabla ASIENTO
CREATE TABLE ASIENTO (
    ID_Asiento INT AUTO_INCREMENT,
    Codigo_Asiento VARCHAR(10) NOT NULL,
    Fila CHAR(2) NOT NULL,
    ID_Sala INT NOT NULL,
    
    CONSTRAINT PK_Asiento PRIMARY KEY (ID_Asiento),
    CONSTRAINT FK_Asiento_Sala FOREIGN KEY (ID_Sala) 
        REFERENCES SALA(ID_Sala) ON DELETE CASCADE
);

-- 4. Tabla PELICULA
CREATE TABLE PELICULA (
    Codigo_Pelicula INT AUTO_INCREMENT,
    Titulo VARCHAR(150) NOT NULL,
    Categoria VARCHAR(50) NOT NULL,
    Director VARCHAR(100) NOT NULL,
    Actores_Principales TEXT,
    Clasificacion_Edad VARCHAR(10) DEFAULT 'ATP',
    Duracion INT NOT NULL,
    
    CONSTRAINT PK_Pelicula PRIMARY KEY (Codigo_Pelicula),
    CONSTRAINT CHK_Duracion CHECK (Duracion > 0)
);

-- 5. Tabla FUNCION
CREATE TABLE FUNCION (
    Codigo_Funcion INT AUTO_INCREMENT,
    Idioma_Formato VARCHAR(50) DEFAULT 'Español 2D',
    Hora TIME NOT NULL,
    Fecha DATE NOT NULL,
    ID_Sala INT NOT NULL,
    Codigo_Pelicula INT NOT NULL,
    
    CONSTRAINT PK_Funcion PRIMARY KEY (Codigo_Funcion),
    CONSTRAINT FK_Funcion_Sala FOREIGN KEY (ID_Sala) 
        REFERENCES SALA(ID_Sala) ON DELETE CASCADE,
    CONSTRAINT FK_Funcion_Pelicula FOREIGN KEY (Codigo_Pelicula) 
        REFERENCES PELICULA(Codigo_Pelicula) ON DELETE CASCADE
);

-- 6. Tabla CLIENTE
CREATE TABLE CLIENTE (
    Cedula VARCHAR(10) NOT NULL,
    Nombres VARCHAR(100) NOT NULL,
    Apellidos VARCHAR(100) NOT NULL,
    Edad INT NOT NULL,
    Telefono VARCHAR(15),
    Ciudad VARCHAR(50) DEFAULT 'Guayaquil',
    Direccion VARCHAR(200),
    Email VARCHAR(100) NOT NULL UNIQUE,
    Contraseña VARCHAR(255) NOT NULL,
    
    CONSTRAINT PK_Cliente PRIMARY KEY (Cedula),
    CONSTRAINT CHK_Edad CHECK (Edad >= 13)
);

-- 7. Tabla BOLETO
CREATE TABLE BOLETO (
    ID_Boleto INT AUTO_INCREMENT,
    Estado_Reserva VARCHAR(20) DEFAULT 'Emitido',
    Fecha_Transaccion DATETIME DEFAULT CURRENT_TIMESTAMP,
    Precio_Total DECIMAL(8,2) NOT NULL,
    Codigo_Funcion INT NOT NULL,
    Cedula VARCHAR(10) NOT NULL,
    
    CONSTRAINT PK_Boleto PRIMARY KEY (ID_Boleto),
    CONSTRAINT FK_Boleto_Funcion FOREIGN KEY (Codigo_Funcion) 
        REFERENCES FUNCION(Codigo_Funcion) ON DELETE CASCADE,
    CONSTRAINT FK_Boleto_Cliente FOREIGN KEY (Cedula) 
        REFERENCES CLIENTE(Cedula) ON DELETE CASCADE,
    CONSTRAINT CHK_Precio CHECK (Precio_Total >= 0.00),
    CONSTRAINT CHK_Estado CHECK (Estado_Reserva IN ('Emitido', 'Reservado', 'Cancelado'))
);

-- 8. Tabla RESERVACUMPLEAÑOS
CREATE TABLE RESERVACUMPLEAÑOS (
    ID_Reserva INT AUTO_INCREMENT,
    Tipo_Paquete VARCHAR(50) DEFAULT 'Básico',
    Num_Invitados INT NOT NULL,
    Fecha_Evento DATE NOT NULL,
    Cedula VARCHAR(10) NOT NULL,
    
    CONSTRAINT PK_Reserva PRIMARY KEY (ID_Reserva),
    CONSTRAINT FK_Reserva_Cliente FOREIGN KEY (Cedula) 
        REFERENCES CLIENTE(Cedula) ON DELETE CASCADE,
    CONSTRAINT CHK_Invitados CHECK (Num_Invitados > 0)
);

-- INGRESAMOS LOS REGISTROS PARA LAS RESPECTIVAS TABLAS

INSERT INTO COMPLEJO (Nombre, Direccion, Ciudad) VALUES
('Supercines San Marino', 'Av. Francisco de Orellana y Plaza Dañín', 'Guayaquil'),
('Supercines Riocentro Los Ceibos', 'Av. del Bombero Km 6.5', 'Guayaquil'),
('Supercines Riocentro Norte', 'Av. Francisco de Orellana y Benjamín Carrión', 'Guayaquil'),
('Supercines Riocentro Sur', 'Av. 25 de Julio y Ernesto Albán', 'Guayaquil'),
('Supercines 9 de Octubre', 'Av. 9 de Octubre y Lorenzo de Garaycoa', 'Guayaquil'),
('Supercines Riocentro Entre Ríos', 'Av. Samborondón Km 1.5', 'Samborondón'),
('Supercines Riocentro El Dorado', 'Av. León Febres Cordero Km 10.5', 'Daule'),
('Supercines Paseo Shopping Daule', 'Km 1.5 Vía a Daule', 'Daule'),
('Supercines Paseo Shopping Durán', 'Av. Nicolás Lapentti', 'Durán'),
('Supercines Paseo Shopping Milagro', 'Av. 17 de Septiembre y Colón', 'Milagro'),
('Supercines Riocentro Quito', 'Av. 6 de Diciembre y Tomás de Berlanga', 'Quito'),
('Supercines San Luis Shopping', 'Autopista General Rumiñahui e Isla San Cristóbal', 'Quito');

INSERT INTO SALA (Num_Sala, Capacidad_Maxima, Tipo_Sala, ID_Complejo) VALUES
(1, 150, 'Normal', 1),   -- San Marino
(2, 80, 'VIP', 1),       -- San Marino
(3, 250, 'IMAX', 1),      -- San Marino
(1, 120, 'Normal', 2),   -- Los Ceibos
(2, 60, 'VIP', 2),       -- Los Ceibos
(1, 130, 'Normal', 3),   -- Riocentro Norte
(1, 140, 'Normal', 4),   -- Riocentro Sur
(1, 160, '3D', 5),       -- 9 de Octubre
(1, 90, 'VIP', 6),       -- Entre Ríos
(1, 180, 'Normal', 7),   -- El Dorado
(2, 75, 'VIP', 7),       -- El Dorado
(1, 110, 'Normal', 8),   -- Paseo Shopping Daule
(1, 120, 'Normal', 9),   -- Paseo Shopping Durán
(1, 100, 'Normal', 10),  -- Paseo Shopping Milagro
(1, 200, 'IMAX', 11);    -- Riocentro Quito

INSERT INTO ASIENTO (Codigo_Asiento, Fila, ID_Sala) VALUES
('A1', 'A', 1),
('A2', 'A', 1),
('B1', 'B', 1),
('B2', 'B', 1),
('C1', 'C', 1),
('A1', 'A', 2),
('A2', 'A', 2),
('VIP-1', 'V', 2),
('IMAX-1', 'I', 3),
('IMAX-2', 'I', 3),
('A1', 'A', 4),
('B1', 'B', 4),
('VIP-1', 'V', 5),
('3D-1', 'D', 8),
('IMAX-1', 'I', 15);

INSERT INTO PELICULA (Titulo, Categoria, Director, Actores_Principales, Clasificacion_Edad, Duracion) VALUES
('Inception', 'Ciencia Ficción', 'Christopher Nolan', 'Leonardo DiCaprio, Joseph Gordon-Levitt', '+13', 148),
('Interstellar', 'Ciencia Ficción', 'Christopher Nolan', 'Matthew McConaughey, Anne Hathaway', '+13', 169),
('The Batman', 'Acción', 'Matt Reeves', 'Robert Pattinson, Zoë Kravitz', '+16', 176),
('Spider-Man: Across the Spider-Verse', 'Animación', 'Joaquim Dos Santos', 'Shameik Moore, Hailee Steinfeld', 'ATP', 140),
('Dune: Part Two', 'Ciencia Ficción', 'Denis Villeneuve', 'Timothée Chalamet, Zendaya', '+13', 166),
('Oppenheimer', 'Drama', 'Christopher Nolan', 'Cillian Murphy, Emily Blunt', '+16', 180),
('Super Mario Bros. La Película', 'Animación', 'Aaron Horvath', 'Chris Pratt, Anya Taylor-Joy', 'ATP', 92),
('Gladiator II', 'Acción', 'Ridley Scott', 'Paul Mescal, Pedro Pascal', '+16', 148),
('Toy Story 4', 'Animación', 'Josh Cooley', 'Tom Hanks, Tim Allen', 'ATP', 100),
('Joker: Folie à Deux', 'Drama', 'Todd Phillips', 'Joaquin Phoenix, Lady Gaga', '+16', 138),
('Avatar: The Way of Water', 'Ciencia Ficción', 'James Cameron', 'Sam Worthington, Zoe Saldaña', '+13', 192),
('Top Gun: Maverick', 'Acción', 'Joseph Kosinski', 'Tom Cruise, Miles Teller', '+13', 130),
('Coco', 'Animación', 'Lee Unkrich', 'Anthony Gonzalez, Gael García Bernal', 'ATP', 105),
('The Whale', 'Drama', 'Darren Aronofsky', 'Brendan Fraser, Sadie Sink', '+16', 117),
('John Wick: Chapter 4', 'Acción', 'Chad Stahelski', 'Keanu Reeves, Donnie Yen', '+16', 169);

INSERT INTO FUNCION (Idioma_Formato, Hora, Fecha, ID_Sala, Codigo_Pelicula) VALUES
('Inglés 2D', '18:00:00', '2026-09-01', 1, 1),
('Español 2D', '21:00:00', '2026-09-01', 1, 2),
('Inglés IMAX', '19:30:00', '2026-09-02', 3, 3),
('Español 3D', '16:00:00', '2026-09-02', 8, 4),
('Inglés VIP', '20:00:00', '2026-09-03', 2, 5),
('Inglés 2D', '21:30:00', '2026-09-03', 4, 6),
('Español 2D', '15:00:00', '2026-09-04', 10, 7),
('Español 2D', '18:45:00', '2026-09-04', 7, 8),
('Español 2D', '14:30:00', '2026-09-05', 12, 9),
('Inglés VIP', '22:00:00', '2026-09-05', 9, 10),
('Inglés 2D', '17:00:00', '2026-09-06', 6, 11),
('Español 2D', '19:15:00', '2026-09-06', 13, 12),
('Español 2D', '13:00:00', '2026-09-07', 14, 13),
('Inglés VIP', '20:30:00', '2026-09-07', 5, 14),
('Inglés IMAX', '21:45:00', '2026-09-08', 15, 15);

INSERT INTO CLIENTE (Cedula, Nombres, Apellidos, Edad, Telefono, Ciudad, Direccion, Email, Contraseña) VALUES
('0912345678', 'Carlos', 'Mendoza', 24, '0991122334', 'Guayaquil', 'Alborada 12va Etapa', 'carlos.mendoza@email.com', 'carlos.123'),
('0923456789', 'Andrea', 'Suárez', 28, '0982233445', 'Guayaquil', 'Urdesa Central', 'andrea.suarez@email.com', 'andrea_2026'),
('0934567890', 'Mateo', 'Villavicencio', 19, '0973344556', 'Daule', 'La Joya Mz 4', 'mateo.villa@email.com', 'mateo-1234'),
('0945678901', 'Valeria', 'Paredes', 22, '0964455667', 'Samborondón', 'Isla Mocolí', 'valeria.paredes@email.com', 'valeria.99'),
('0956789012', 'Diego', 'Castillo', 31, '0955566778', 'Guayaquil', 'Ceibos Norte', 'diego.castillo@email.com', 'diego_2026'),
('0967890123', 'Lucía', 'Gómez', 18, '0946677889', 'Guayaquil', 'Puerto Azul', 'lucia.gomez@email.com', 'lucia.123'),
('0978901234', 'Fernando', 'Torres', 35, '0937788990', 'Guayaquil', 'Centenario', 'fernando.torres@email.com', 'fernando-35'),
('0989012345', 'Camila', 'Morán', 26, '0928899001', 'Daule', 'Villa del Rey', 'camila.moran@email.com', 'camila_26'),
('0990123456', 'Sebastián', 'Ríos', 29, '0919900112', 'Samborondón', 'Entre Ríos Mz B', 'sebastian.rios@email.com', 'sebas.2026'),
('0911223344', 'Elena', 'Vera', 21, '0998877665', 'Guayaquil', 'Sauces 8', 'elena.vera@email.com', 'elena-123'),
('0913579246', 'Gabriel', 'Ortega', 27, '0987654321', 'Guayaquil', 'Kennedy Norte', 'gabriel.ortega@email.com', 'gabo_27'),
('0924681357', 'Paola', 'Navarrete', 23, '0976543210', 'Daule', 'Matices Mz 10', 'paola.navarrete@email.com', 'paola.1234'),
('0935792468', 'Jorge', 'Cevallos', 33, '0965432109', 'Samborondón', 'La Puntilla', 'jorge.cevallos@email.com', 'jorge-33'),
('0946801357', 'Daniela', 'Reyes', 20, '0954321098', 'Guayaquil', 'Via a la Costa', 'daniela.reyes@email.com', 'dani_2026'),
('0957913579', 'Ricardo', 'Salazar', 30, '0943210987', 'Durán', 'Recreo 2da Etapa', 'ricardo.salazar@email.com', 'ricardo.30');

INSERT INTO BOLETO (Estado_Reserva, Precio_Total, Codigo_Funcion, Cedula) VALUES
('Emitido', 8.50, 1, '0912345678'),
('Emitido', 6.00, 2, '0923456789'),
('Emitido', 15.00, 3, '0934567890'),
('Reservado', 9.50, 4, '0945678901'),
('Emitido', 12.00, 5, '0956789012'),
('Reservado', 6.00, 6, '0967890123'),
('Emitido', 5.50, 7, '0978901234'),
('Cancelado', 14.00, 8, '0989012345'),
('Emitido', 5.50, 9, '0990123456'),
('Cancelado', 12.00, 10, '0911223344'),
('Emitido', 10.50, 11, '0913579246'),
('Emitido', 6.50, 12, '0924681357'),
('Reservado', 5.50, 13, '0935792468'),
('Cancelado', 12.50, 14, '0946801357'),
('Emitido', 13.00, 15, '0957913579');

INSERT INTO RESERVACUMPLEAÑOS (Tipo_Paquete, Num_Invitados, Fecha_Evento, Cedula) VALUES
('Premium', 25, '2026-09-10', '0912345678'),
('Básico', 12, '2026-09-12', '0923456789'),
('Mega VIP', 40, '2026-09-15', '0934567890'),
('Básico', 15, '2026-09-18', '0945678901'),
('Premium', 20, '2026-09-20', '0956789012'),
('Básico', 10, '2026-09-22', '0967890123'),
('Mega VIP', 50, '2026-09-25', '0978901234'),
('Premium', 30, '2026-09-27', '0989012345'),
('Básico', 15, '2026-09-29', '0990123456'),
('Mega VIP', 35, '2026-10-02', '0911223344'),
('Básico', 18, '2026-10-05', '0913579246'),
('Premium', 22, '2026-10-08', '0924681357'),
('Mega VIP', 45, '2026-10-12', '0935792468'),
('Básico', 12, '2026-10-15', '0946801357'),
('Premium', 28, '2026-10-20', '0957913579');
