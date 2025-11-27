CREATE DATABASE IF NOT EXISTS intecap_aulas;
USE intecap_aulas;

DROP TABLE IF EXISTS damages;
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS reservations;
DROP TABLE IF EXISTS resources;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS users;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role VARCHAR(20) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS rooms (
  id INT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  module VARCHAR(100) NOT NULL,
  color VARCHAR(20) DEFAULT '#22c55e',
  is_occupied TINYINT(1) DEFAULT 0,
  occupied_by_user_id INT NULL,
  FOREIGN KEY (occupied_by_user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS resources (
  id INT PRIMARY KEY,
  room_id INT NOT NULL,
  type VARCHAR(100) NOT NULL,
  code TEXT NOT NULL,
  status VARCHAR(50) DEFAULT 'Libre',
  origin_room_id INT NULL,
  FOREIGN KEY (room_id) REFERENCES rooms(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS reservations (
  id INT AUTO_INCREMENT PRIMARY KEY,
  room_id INT NOT NULL,
  user_id INT NOT NULL,
  start DATETIME NOT NULL,
  end DATETIME NOT NULL,
  status VARCHAR(50) DEFAULT 'activa',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (room_id) REFERENCES rooms(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  type VARCHAR(50) NOT NULL,
  payload TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS damages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  resource_id INT NOT NULL,
  description TEXT NOT NULL,
  photo TEXT,
  status VARCHAR(50) DEFAULT 'reportado',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (resource_id) REFERENCES resources(id)
) ENGINE=InnoDB;


-- Datos migrados desde BasedeDatosIntecapSG.sql

INSERT INTO users (id, name, email, password, role) VALUES ('1', 'admin', 'admin', 'admin', 'admin');
INSERT INTO users (id, name, email, password, role) VALUES ('2', 'tecnico', 'tecnico', 'tecnico', 'tecnico');
INSERT INTO users (id, name, email, password, role) VALUES ('3', 'profesor', 'profesor', 'profesor', 'profesor');
INSERT INTO rooms (id, name, module, color, is_occupied, occupied_by_user_id) VALUES ('1', 'Aula 1', 'Módulo 1', '#22c55e', 0, NULL);
INSERT INTO rooms (id, name, module, color, is_occupied, occupied_by_user_id) VALUES ('3', 'Aula 3', 'Módulo 1', '#22c55e', 0, NULL);
INSERT INTO rooms (id, name, module, color, is_occupied, occupied_by_user_id) VALUES ('4', 'Aula 4', 'Módulo 1', '#22c55e', 0, NULL);
INSERT INTO rooms (id, name, module, color, is_occupied, occupied_by_user_id) VALUES ('5', 'Salón Ejecutivo', 'Módulo 1', '#22c55e', 0, NULL);
INSERT INTO rooms (id, name, module, color, is_occupied, occupied_by_user_id) VALUES ('6', 'Salón de Enderezado', 'Módulo 1', '#22c55e', 0, NULL);
INSERT INTO rooms (id, name, module, color, is_occupied, occupied_by_user_id) VALUES ('7', NULL, NULL, '#22c55e', 0, NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('2', '1', 'Escritorio', 'I-304-72879', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('3', '1', 'Escritorio', 'I-304-72933', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('4', '1', 'Escritorio', 'I-304-72927', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('5', '1', 'Escritorio', 'I-304-72548', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('6', '1', 'Escritorio', 'I-304-72902', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('7', '1', 'Escritorio', 'I-304-72952', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('8', '1', 'Escritorio', 'I-304-53757', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('9', '1', 'Escritorio', 'I-304-53069', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('10', '1', 'Escritorio', 'I-304-56425', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('11', '1', 'Escritorio', 'I-304-56421', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('12', '1', 'Escritorio', 'I-304-56416', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('13', '1', 'Escritorio', 'I-304-6434', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('14', '1', 'Escritorio', 'I-304-56417', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('15', '1', 'Escritorio', 'I-304-56420', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('16', '1', 'Escritorio', 'I-304-53047', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('17', '3', 'Escritorio', 'I-304-53752', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('18', '3', 'Escritorio', 'I-304-53755', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('19', '3', 'Escritorio', 'I-304-56438', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('20', '3', 'Escritorio', 'I-304-53753', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('21', '3', 'Escritorio', 'I-304-56436', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('22', '3', 'Escritorio', 'I-304-53754', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('23', '3', 'Escritorio', 'I-304-53756', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('24', '3', 'Escritorio', 'I-304-56437', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('25', '3', 'Escritorio', 'I-304-72908', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('26', '3', 'Escritorio', 'I-304-72907', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('27', '3', 'Escritorio', 'I-304-72920', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('28', '3', 'Escritorio', 'I-304-72953', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('29', '3', 'Escritorio', 'I-304-72909', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('30', '3', 'Escritorio', 'I-304-72905', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('31', '3', 'Escritorio', 'I-304-72917', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('32', '3', 'Escritorio', 'I-304-72910', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('33', '3', 'Escritorio', 'I-304-72904', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('34', '3', 'Escritorio', 'I-304-56444', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('35', '3', 'Escritorio', 'I-304-56441', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('36', '3', 'Escritorio', 'I-304-56439', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('37', '4', 'Escritorio', 'I-304-53759', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('38', '4', 'Escritorio', 'I-304-56453', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('39', '4', 'Escritorio', 'I-304-53758', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('40', '4', 'Escritorio', 'I-304-56451', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('41', '4', 'Escritorio', 'I-304-56443', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('42', '4', 'Escritorio', 'I-304-56442', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('43', '4', 'Escritorio', 'I-304-56446', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('44', '4', 'Escritorio', 'I-304-56447', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('45', '4', 'Escritorio', 'I-304-56440', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('46', '4', 'Escritorio', 'I-304-56455', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('47', '4', 'Escritorio', 'I-304-56450', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('48', '4', 'Escritorio', 'I-304-56449', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('49', '4', 'Escritorio', 'I-304-56448', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('50', '4', 'Escritorio', 'I-304-56452', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('51', '4', 'Escritorio', 'I-304-72926', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('52', '4', 'Escritorio', 'I-304-72919', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('53', '4', 'Escritorio', 'I-304-72913', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('54', '4', 'Escritorio', 'I-304-72925', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('55', '4', 'Escritorio', 'I-304-72900', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('56', '4', 'Escritorio', 'I-304-72893', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('57', '4', 'Escritorio', 'I-304-72930', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('58', '4', 'Escritorio', 'I-304-72901', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('59', '4', 'Escritorio', 'I-304-72935', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('60', '4', 'Escritorio', 'I-304-72923', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('61', '4', 'Escritorio', 'I-304-72928', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('62', '4', 'Escritorio', 'I-304-72906', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('63', '4', 'Escritorio', 'I-304-72929', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('64', '4', 'Escritorio', 'I-304-72896', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('65', '4', 'Escritorio', 'I-304-72940', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('66', '4', 'Escritorio', 'I-304-72916', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('67', '4', 'Escritorio', 'I-304-72921', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('68', '4', 'Escritorio', 'I-304-72941', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('69', '4', 'Escritorio', 'I-304-72903', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('70', '4', 'Escritorio', 'I-304-56456', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('71', '5', 'Escritorio', 'I-304-56429', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('72', '5', 'Escritorio', 'I-304-56445', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('73', '5', 'Escritorio', 'I-304-53751', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('74', '5', 'Escritorio', 'I-304-53750', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('75', '5', 'Escritorio', 'I-304-56427', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('76', '5', 'Escritorio', 'I-304-56433', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('77', '5', 'Escritorio', 'I-304-56426', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('78', '5', 'Escritorio', 'I-304-56435', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('79', '5', 'Escritorio', 'I-304-56428', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('80', '5', 'Escritorio', 'I-304-56434', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('81', '5', 'Escritorio', 'I-304-72938', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('82', '5', 'Escritorio', 'I-304-72931', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('83', '5', 'Escritorio', 'I-304-72914', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('84', '5', 'Escritorio', 'I-304-72911', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('85', '5', 'Escritorio', 'I-304-72898', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('86', '5', 'Escritorio', 'I-304-72922', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('87', '5', 'Escritorio', 'I-304-72915', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('88', '5', 'Escritorio', 'I-304-72894', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('89', '5', 'Escritorio', 'I-304-72912', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('90', '5', 'Escritorio', 'I-304-72924', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('91', '6', 'Escritorio', 'I-304-72945', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('92', '6', 'Escritorio', 'I-304-72934', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('93', '6', 'Escritorio', 'I-304-72918', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('94', '6', 'Escritorio', 'I-304-72948', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('95', '6', 'Escritorio', 'I-304-72950', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('96', '6', 'Escritorio', 'I-304-72939', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('97', '6', 'Escritorio', 'I-304-72954', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('98', '6', 'Escritorio', 'I-304-72946', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('99', '6', 'Escritorio', 'I-304-72944', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('100', '6', 'Escritorio', 'I-304-72899', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('101', '6', 'Escritorio', 'I-304-72936', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('102', '6', 'Escritorio', 'I-304-72956', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('103', '6', 'Escritorio', 'I-304-72957', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('104', '6', 'Escritorio', 'I-304-72947', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('105', '6', 'Escritorio', 'I-304-72949', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('106', '6', 'Escritorio', 'I-304-80523', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('107', '6', 'Escritorio', 'I-304-72943', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('108', '6', 'Escritorio', 'I-304-80435', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('109', '6', 'Escritorio', 'I-304-80526', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('110', '6', 'Escritorio', 'I-304-80522', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('111', '6', 'Escritorio', 'I-304-72955', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('112', '6', 'Escritorio', 'I-304-72937', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('113', '6', 'Escritorio', 'I-304-80529', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('114', '6', 'Escritorio', 'I-304-80436', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('115', '6', 'Escritorio', 'I-304-80520', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('116', '6', 'Escritorio', 'I-304-80527', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('117', '6', 'Escritorio', 'I-304-72958', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('118', '6', 'Escritorio', 'I-304-72959', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('119', '6', 'Escritorio', 'I-304-72960', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('120', '6', 'Escritorio', 'I-304-72961', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('121', '6', 'Escritorio', 'I-304-72962', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('122', '6', 'Escritorio', 'I-304-80530', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('123', '6', 'Escritorio', 'I-304-80533', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('124', '6', 'Escritorio', 'I-304-72963', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('125', '6', 'Escritorio', 'I-304-72964', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('126', '6', 'Escritorio', 'I-304-72965', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('127', '6', 'Escritorio', 'I-304-80518', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('128', '6', 'Escritorio', 'I-304-72966', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('129', '6', 'Escritorio', 'I-304-80528', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('130', '6', 'Escritorio', 'I-304-80521', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('131', '6', 'Escritorio', 'I-304-80532', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('132', '6', 'Escritorio', 'I-304-72932', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('133', '6', 'Escritorio', 'I-304-80525', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('134', '6', 'Escritorio', 'I-304-80524', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('135', '6', 'Escritorio', 'I-304-80434', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('136', '6', 'Escritorio', 'I-304-72942', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('137', '6', 'Escritorio', 'I-304-80531', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('138', '6', 'Escritorio', 'I-304-80519', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('139', '6', 'Escritorio', 'I-304-72951', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('140', '6', 'Escritorio', 'I-304-80433', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('141', '6', 'Mesa', 'I-302-10568', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('142', '6', 'Mesa', 'I-328-136038', 'Activo', NULL);
INSERT INTO resources (id, room_id, type, code, status, origin_room_id) VALUES ('143', '6', 'Mesa', 'I-328-136038', 'Activo', NULL);
