DROP DATABASE IF EXISTS rpg;
CREATE DATABASE rpg;
USE rpg;

CREATE TABLE Arma (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    rareza ENUM('COMUN', 'RARA', 'EPICA') NOT NULL
);

CREATE TABLE Habilidad (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT
);

CREATE TABLE Debilidad (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT
);

-- Tabla única (Single Table) con columna discriminadora 'tipo'
CREATE TABLE Personaje (
    id INT AUTO_INCREMENT PRIMARY KEY,
    tipo ENUM('GUERRERO', 'MAGO') NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    fuerza INT,
    mana INT,
    arma_id INT UNIQUE,
    habilidad_id INT NOT NULL,
    FOREIGN KEY (arma_id) REFERENCES Arma(id) ON DELETE SET NULL,
    FOREIGN KEY (habilidad_id) REFERENCES Habilidad(id)
);

CREATE TABLE Personaje_Debilidad (
    personaje_id INT NOT NULL,
    debilidad_id INT NOT NULL,
    PRIMARY KEY (personaje_id, debilidad_id),
    FOREIGN KEY (personaje_id) REFERENCES Personaje(id) ON DELETE CASCADE,
    FOREIGN KEY (debilidad_id) REFERENCES Debilidad(id) ON DELETE CASCADE
);

-- Datos de prueba: Armas
INSERT INTO Arma (nombre, descripcion, rareza) VALUES
    ('Espada de hierro', 'Una espada sencilla pero resistente.', 'COMUN'),
    ('Bastón arcano', 'Canaliza la energía mágica con gran precisión.', 'RARA'),
    ('Arco élfico', 'Ligero y certero incluso a larga distancia.', 'RARA'),
    ('Hacha del dragón', 'Forjada en fuego volcánico con un filo legendario.', 'EPICA'),
    ('Daga oxidada', 'Pequeña y gastada, ideal para empezar.', 'COMUN');

-- Datos de prueba: Habilidades
INSERT INTO Habilidad (nombre, descripcion) VALUES
    ('Golpe crítico', 'Aumenta drásticamente el daño del ataque físico.'),
    ('Bola de fuego', 'Lanza una esfera ardiente que daña en área.'),
    ('Curación rápida', 'Restaura puntos de vida propios o de un aliado.'),
    ('Sigilo', 'Permite moverse sin ser detectado por enemigos.');

-- Datos de prueba: Debilidades
INSERT INTO Debilidad (nombre, descripcion) VALUES
    ('Fuego', 'Recibe daño adicional de ataques ígneos.'),
    ('Hielo', 'Sus movimientos se ralentizan con el frío.'),
    ('Veneno', 'Pierde vida de forma continua al envenenarse.'),
    ('Magia oscura', 'Vulnerable a hechizos de sombra.'),
    ('Ruido fuerte', 'Pierde la concentración fácilmente.');

-- Datos de prueba: Personajes (Guerreros tienen fuerza, Magos tienen mana)
INSERT INTO Personaje (tipo, nombre, fuerza, mana, arma_id, habilidad_id) VALUES
    ('GUERRERO', 'Arthas', 90, NULL, 1, 1),
    ('MAGO', 'Lyra', NULL, 120, 2, 2),
    ('GUERRERO', 'Kael', 75, NULL, 3, 4),
    ('MAGO', 'Bram', NULL, 100, NULL, 3);

-- Datos de prueba: Relación N:M Personaje - Debilidad
INSERT INTO Personaje_Debilidad (personaje_id, debilidad_id) VALUES
    (1, 2),
    (1, 4),
    (2, 1),
    (2, 3),
    (3, 5),
    (4, 3),
    (4, 4);
