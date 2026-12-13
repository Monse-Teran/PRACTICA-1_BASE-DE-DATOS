-- ============================================================================
-- LUMINIA - ESQUEMA COMPLETO Y DATOS PARA MYSQL (EJERCICIO 2.3)
-- ============================================================================

DROP DATABASE IF EXISTS db_practica3;
CREATE DATABASE db_practica3
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_practica3;

-- ============================================================================
-- 1. MIGRACIONES (DDL - CREACION DE TABLAS)
-- ============================================================================

-- 1. TIPO DE USUARIO
CREATE TABLE tipo_usuario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    descripcion VARCHAR(150) NOT NULL,
    limite_resenias INT,
    publicidad BOOLEAN NOT NULL DEFAULT TRUE,
    dias INT NOT NULL DEFAULT 30,
    paga BOOLEAN NOT NULL DEFAULT FALSE,
    CHECK (limite_resenias IS NULL OR limite_resenias >= 0),
    CHECK (dias > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. USUARIOS
CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido_paterno VARCHAR(100) NOT NULL,
    apellido_materno VARCHAR(100),
    correo VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    fecha_registro DATE NOT NULL DEFAULT (CURRENT_DATE),
    fk_tipo_usuario INT NOT NULL,
    FOREIGN KEY (fk_tipo_usuario)
        REFERENCES tipo_usuario(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. PAGOS SIMULADOS
CREATE TABLE pagos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fk_usuario INT NOT NULL,
    fecha_pago DATE NOT NULL DEFAULT (CURRENT_DATE),
    monto DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    FOREIGN KEY (fk_usuario)
        REFERENCES usuarios(id),
    CHECK (monto >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. OBRAS ORIGINALES
CREATE TABLE obras (
    id INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    tipo_obra VARCHAR(50) NOT NULL,
    anio_publicacion INT,
    descripcion TEXT,
    CHECK (tipo_obra IN ('Libro', 'Comic', 'Manga', 'Otro'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. AUTORES
CREATE TABLE autores (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    nacionalidad VARCHAR(100),
    fecha_nacimiento DATE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. RELACION OBRAS - AUTORES
CREATE TABLE obra_autor (
    fk_obra INT NOT NULL,
    fk_autor INT NOT NULL,
    PRIMARY KEY (fk_obra, fk_autor),
    FOREIGN KEY (fk_obra)
        REFERENCES obras(id) ON DELETE CASCADE,
    FOREIGN KEY (fk_autor)
        REFERENCES autores(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. PRODUCCIONES AUDIOVISUALES
CREATE TABLE producciones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    tipo_produccion VARCHAR(20) NOT NULL,
    genero VARCHAR(100),
    anio_estreno INT,
    sinopsis TEXT,
    imagen VARCHAR(500),
    duracion_minutos INT,
    temporadas INT,
    fk_obra INT,
    FOREIGN KEY (fk_obra)
        REFERENCES obras(id) ON DELETE SET NULL,
    CHECK (tipo_produccion IN ('Pelicula', 'Serie'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. RESENIAS
CREATE TABLE resenias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fk_usuario INT NOT NULL,
    fk_produccion INT NOT NULL,
    calificacion INT NOT NULL,
    comentario TEXT NOT NULL,
    fecha_resenia DATE NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (fk_usuario)
        REFERENCES usuarios(id) ON DELETE CASCADE,
    FOREIGN KEY (fk_produccion)
        REFERENCES producciones(id) ON DELETE CASCADE,
    CHECK (calificacion BETWEEN 1 AND 5),
    UNIQUE (fk_usuario, fk_produccion)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. PLAYLISTS
CREATE TABLE playlists (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    fk_produccion INT NOT NULL,
    FOREIGN KEY (fk_produccion)
        REFERENCES producciones(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. CANCIONES
CREATE TABLE canciones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    artista VARCHAR(150) NOT NULL,
    duracion_segundos INT,
    enlace VARCHAR(500)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. RELACION PLAYLIST - CANCIONES
CREATE TABLE playlist_cancion (
    fk_playlist INT NOT NULL,
    fk_cancion INT NOT NULL,
    orden INT,
    PRIMARY KEY (fk_playlist, fk_cancion),
    FOREIGN KEY (fk_playlist)
        REFERENCES playlists(id) ON DELETE CASCADE,
    FOREIGN KEY (fk_cancion)
        REFERENCES canciones(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 2. CARGA DE DATOS (DML - INSERTS Y UPDATES)
-- ============================================================================

INSERT INTO tipo_usuario (descripcion, limite_resenias, publicidad, dias, paga) VALUES
('Estandar', 3, TRUE, 30, FALSE),
('Premium', NULL, FALSE, 30, TRUE);

INSERT INTO usuarios (nombre, apellido_paterno, apellido_materno, correo, password, fecha_registro, fk_tipo_usuario) VALUES
('Carlos', 'Ramirez', 'Lopez', 'carlos@example.com', 'PENDIENTE_HASH', '2026-11-01', 1),
('Ana', 'Martinez', 'Garcia', 'ana@example.com', 'PENDIENTE_HASH', '2026-11-02', 2),
('Luis', 'Hernandez', 'Torres', 'luis@example.com', 'PENDIENTE_HASH', '2026-11-03', 1),
('Sofia', 'Gonzalez', 'Perez', 'sofia@example.com', 'PENDIENTE_HASH', '2026-11-04', 2),
('Diego', 'Fernandez', 'Ruiz', 'diego@example.com', 'PENDIENTE_HASH', '2026-11-05', 1),
('Valeria', 'Castillo', 'Morales', 'valeria@example.com', 'PENDIENTE_HASH', '2026-11-06', 2);

INSERT INTO pagos (fk_usuario, fecha_pago, monto) VALUES
(2, '2026-11-02', 149.00),
(4, '2026-11-04', 149.00),
(6, '2026-11-06', 149.00),
(2, '2026-11-20', 149.00);

INSERT INTO obras (titulo, tipo_obra, anio_publicacion, descripcion) VALUES
('Harry Potter y la piedra filosofal', 'Libro', 1997, 'Primera novela de la saga Harry Potter.'),
('Batman', 'Comic', 1939, 'Historietas del superheroe de Gotham City.'),
('The Last of Us', 'Otro', 2013, 'Videojuego de supervivencia y aventura.'),
('The Witcher', 'Libro', 1990, 'Saga de fantasia sobre Geralt de Rivia.'),
('One Piece', 'Manga', 1997, 'Historia de piratas en busca de un gran tesoro.'),
('The Walking Dead', 'Comic', 2003, 'Historieta sobre supervivientes de un apocalipsis zombi.'),
('Dune', 'Libro', 1965, 'Novela de ciencia ficcion ambientada en Arrakis.'),
('The Lord of the Rings', 'Libro', 1954, 'Novela de fantasia ambientada en la Tierra Media.');

INSERT INTO autores (nombre, nacionalidad, fecha_nacimiento) VALUES
('J. K. Rowling', 'Britanica', '1965-07-31'),
('Bob Kane', 'Estadounidense', '1915-10-24'),
('Bill Finger', 'Estadounidense', '1914-02-08'),
('Neil Druckmann', 'Israeli-estadounidense', '1978-12-05'),
('Andrzej Sapkowski', 'Polaca', '1948-06-21'),
('Eiichiro Oda', 'Japonesa', '1975-01-01'),
('Robert Kirkman', 'Estadounidense', '1978-11-30'),
('Tony Moore', 'Estadounidense', '1978-12-24'),
('Frank Herbert', 'Estadounidense', '1920-10-08'),
('J. R. R. Tolkien', 'Britanica', '1892-01-03');

INSERT INTO obra_autor (fk_obra, fk_autor) VALUES
(1, 1), (2, 2), (2, 3), (3, 4), (4, 5),
(5, 6), (6, 7), (6, 8), (7, 9), (8, 10);

INSERT INTO producciones (titulo, tipo_produccion, genero, anio_estreno, sinopsis, duracion_minutos, temporadas, fk_obra) VALUES
('Harry Potter y la piedra filosofal', 'Pelicula', 'Fantasia', 2001, 'Un joven descubre que pertenece al mundo de la magia.', 152, NULL, 1),
('The Batman', 'Pelicula', 'Accion', 2022, 'Batman investiga una serie de crimenes en Gotham.', 176, NULL, 2),
('The Last of Us', 'Serie', 'Drama', 2023, 'Joel y Ellie sobreviven en un mundo postapocaliptico.', NULL, 2, 3),
('The Witcher', 'Serie', 'Fantasia', 2019, 'Un cazador de monstruos enfrenta peligros y conflictos.', NULL, 4, 4),
('One Piece', 'Serie', 'Aventura', 2023, 'Un joven pirata busca un legendario tesoro.', NULL, 1, 5),
('The Walking Dead', 'Serie', 'Terror', 2010, 'Un grupo de personas intenta sobrevivir entre zombis.', NULL, 11, 6),
('Dune', 'Pelicula', 'Ciencia ficcion', 2021, 'Un joven heredero llega al planeta Arrakis.', 155, NULL, 7),
('The Lord of the Rings: The Fellowship of the Ring', 'Pelicula', 'Fantasia', 2001, 'Un grupo emprende una mision para destruir un anillo.', 178, NULL, 8),
('Interstellar', 'Pelicula', 'Ciencia ficcion', 2014, 'Exploradores viajan por el espacio buscando un nuevo hogar.', 169, NULL, NULL),
('Stranger Things', 'Serie', 'Ciencia ficcion', 2016, 'Un grupo de amigos investiga sucesos sobrenaturales.', NULL, 5, NULL);

UPDATE producciones
SET imagen = CASE id
    WHEN 1 THEN 'img/producciones/harry-potter.jpg'
    WHEN 2 THEN 'img/producciones/the-batman.jpg'
    WHEN 3 THEN 'img/producciones/the-last-of-us.jpg'
    WHEN 4 THEN 'img/producciones/the-witcher.jpg'
    WHEN 5 THEN 'img/producciones/one-piece.jpg'
    WHEN 6 THEN 'img/producciones/the-walking-dead.jpg'
    WHEN 7 THEN 'img/producciones/dune.jpg'
    WHEN 8 THEN 'img/producciones/el-senor-de-los-anillos.jpg'
    WHEN 9 THEN 'img/producciones/interstellar.jpg'
    WHEN 10 THEN 'img/producciones/stranger-things.jpg'
END
WHERE id BETWEEN 1 AND 10;

INSERT INTO resenias (fk_usuario, fk_produccion, calificacion, comentario, fecha_resenia) VALUES
(1, 1, 5, 'Excelente pelicula de fantasia.', '2026-11-07'),
(1, 2, 4, 'Muy buena interpretacion de Batman.', '2026-11-08'),
(1, 9, 5, 'Una historia espacial impresionante.', '2026-11-09'),
(2, 3, 5, 'La historia y los personajes son excelentes.', '2026-11-10'),
(2, 4, 4, 'Muy buena serie de fantasia.', '2026-11-11'),
(2, 7, 5, 'Me encanto la ambientacion de Arrakis.', '2026-11-12'),
(3, 5, 5, 'Una aventura muy entretenida.', '2026-11-10'),
(3, 6, 4, 'Tiene momentos de mucha tension.', '2026-11-11'),
(4, 8, 5, 'Una de mis peliculas favoritas.', '2026-11-12'),
(4, 9, 5, 'Los efectos visuales son increibles.', '2026-11-13'),
(4, 10, 4, 'Una serie llena de misterio.', '2026-11-14'),
(5, 2, 5, 'Una excelente pelicula de superheroes.', '2026-11-15'),
(6, 1, 4, 'Muy buena adaptacion del libro.', '2026-11-16'),
(6, 3, 5, 'Una serie emocionante.', '2026-11-17'),
(6, 7, 5, 'Excelente ciencia ficcion.', '2026-11-18');

INSERT INTO playlists (nombre, descripcion, fk_produccion) VALUES
('Magia de Hogwarts', 'Musica relacionada con Harry Potter.', 1),
('Gotham City', 'Musica relacionada con The Batman.', 2),
('The Last of Us Soundtrack', 'Musica de la serie The Last of Us.', 3),
('The Witcher Soundtrack', 'Canciones y temas de The Witcher.', 4),
('One Piece Soundtrack', 'Musica relacionada con One Piece.', 5),
('Dune Soundtrack', 'Musica de la pelicula Dune.', 7),
('Interstellar Soundtrack', 'Musica de la pelicula Interstellar.', 9),
('Stranger Things Soundtrack', 'Musica relacionada con Stranger Things.', 10);

INSERT INTO canciones (titulo, artista, duracion_segundos, enlace) VALUES
('Hedwigs Theme', 'John Williams', 302, NULL),
('Harrys Wondrous World', 'John Williams', 521, NULL),
('The Batman Theme', 'Michael Giacchino', 407, NULL),
('Sonata in Darkness', 'Michael Giacchino', 732, NULL),
('The Last of Us', 'Gustavo Santaolalla', 183, NULL),
('All Gone', 'Gustavo Santaolalla', 189, NULL),
('Toss a Coin to Your Witcher', 'Joey Batey', 190, NULL),
('The Song of the White Wolf', 'Sonya Belousova', 201, NULL),
('We Are!', 'Hiroshi Kitadani', 240, NULL),
('Overtaken', 'Kohei Tanaka', 120, NULL),
('Dream of Arrakis', 'Hans Zimmer', 189, NULL),
('Paul''s Dream', 'Hans Zimmer', 427, NULL),
('Cornfield Chase', 'Hans Zimmer', 126, NULL),
('No Time for Caution', 'Hans Zimmer', 246, NULL),
('Stranger Things', 'Kyle Dixon y Michael Stein', 67, NULL),
('Kids', 'Kyle Dixon y Michael Stein', 158, NULL);

INSERT INTO playlist_cancion (fk_playlist, fk_cancion, orden) VALUES
(1, 1, 1), (1, 2, 2),
(2, 3, 1), (2, 4, 2),
(3, 5, 1), (3, 6, 2),
(4, 7, 1), (4, 8, 2),
(5, 9, 1), (5, 10, 2),
(6, 11, 1), (6, 12, 2),
(7, 13, 1), (7, 14, 2),
(8, 15, 1), (8, 16, 2);

-- ============================================================================
-- 3. VERIFICACION DE CONTEO POR TABLA
-- ============================================================================

SELECT 'tipo_usuario' AS tabla, COUNT(*) AS registros FROM tipo_usuario
UNION ALL SELECT 'usuarios', COUNT(*) FROM usuarios
UNION ALL SELECT 'pagos', COUNT(*) FROM pagos
UNION ALL SELECT 'obras', COUNT(*) FROM obras
UNION ALL SELECT 'autores', COUNT(*) FROM autores
UNION ALL SELECT 'obra_autor', COUNT(*) FROM obra_autor
UNION ALL SELECT 'producciones', COUNT(*) FROM producciones
UNION ALL SELECT 'resenias', COUNT(*) FROM resenias
UNION ALL SELECT 'playlists', COUNT(*) FROM playlists
UNION ALL SELECT 'canciones', COUNT(*) FROM canciones
UNION ALL SELECT 'playlist_cancion', COUNT(*) FROM playlist_cancion;

-- ============================================================================
-- 4. CINCO CONSULTAS EN MYSQL (EJERCICIO 2.3)
-- ============================================================================

-- Consulta 1: Producciones con su obra original y autores agrupados (GROUP_CONCAT en lugar de STRING_AGG)
SELECT
    p.titulo AS produccion,
    p.tipo_produccion,
    COALESCE(o.titulo, 'Historia original') AS obra,
    COALESCE(
        GROUP_CONCAT(a.nombre ORDER BY a.nombre SEPARATOR ', '),
        'Sin autor registrado'
    ) AS autores
FROM producciones p
LEFT JOIN obras o
    ON p.fk_obra = o.id
LEFT JOIN obra_autor oa
    ON o.id = oa.fk_obra
LEFT JOIN autores a
    ON oa.fk_autor = a.id
GROUP BY
    p.id,
    p.titulo,
    p.tipo_produccion,
    o.id,
    o.titulo
ORDER BY p.titulo;

-- Consulta 2: Usuarios con nombre completo concatenado usando CONCAT (en MySQL || es OR logico)
SELECT
    u.id,
    CONCAT(u.nombre, ' ', u.apellido_paterno, COALESCE(CONCAT(' ', u.apellido_materno), '')) AS nombre_completo,
    u.correo,
    tu.descripcion AS plan
FROM usuarios u
JOIN tipo_usuario tu
    ON u.fk_tipo_usuario = tu.id
ORDER BY u.id;

-- Consulta 3: Promedio de calificacion y total de resenias por produccion
SELECT
    pr.titulo AS produccion,
    pr.tipo_produccion,
    COUNT(r.id) AS total_resenias,
    ROUND(AVG(r.calificacion), 2) AS promedio_calificacion
FROM producciones pr
LEFT JOIN resenias r
    ON pr.id = r.fk_produccion
GROUP BY pr.id, pr.titulo, pr.tipo_produccion
ORDER BY promedio_calificacion DESC, total_resenias DESC;

-- Consulta 4: Total pagado por cada usuario con membresia de paga
SELECT
    u.nombre,
    u.apellido_paterno,
    u.correo,
    COUNT(pg.id) AS num_pagos,
    SUM(pg.monto) AS total_pagado
FROM usuarios u
JOIN pagos pg
    ON u.id = pg.fk_usuario
GROUP BY u.id, u.nombre, u.apellido_paterno, u.correo
ORDER BY total_pagado DESC;

-- Consulta 5: Listado ordenado de canciones por playlist y produccion asociada
SELECT
    pr.titulo AS produccion,
    pl.nombre AS playlist,
    pc.orden,
    c.titulo AS cancion,
    c.artista,
    c.duracion_segundos
FROM playlists pl
JOIN producciones pr
    ON pl.fk_produccion = pr.id
JOIN playlist_cancion pc
    ON pl.id = pc.fk_playlist
JOIN canciones c
    ON pc.fk_cancion = c.id
ORDER BY pl.id, pc.orden;
