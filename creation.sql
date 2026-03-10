/* création de toutes les tables de la base avec les contraintes qu'il faut (fichier creation.sql) */

CREATE TABLE IF NOT EXISTS projet_marque(
    id TINYINT UNSIGNED AUTO_INCREMENT,
    nom VARCHAR(255) NOT NULL,
    annee_creation YEAR NOT NULL,
    pays VARCHAR(255) NOT NULL,
    CONSTRAINT pk_marque PRIMARY KEY (id)
);


CREATE TABLE IF NOT EXISTS projet_modele (
    id INT UNSIGNED AUTO_INCREMENT NOT NULL,
    id_marque TINYINT UNSIGNED,
    nom VARCHAR(255) NOT NULL,
    longueur DECIMAL(4,3) NOT NULL,
    largeur DECIMAL(4,3) NOT NULL,
    motorisation ENUM ('essence', 'diesel', 'hybride', 'hybride_recharchable', 'electrique'),
    prix_base INT UNSIGNED NOT NULL,
    CONSTRAINT pk_modele PRIMARY KEY (id),
    CONSTRAINT fk_modele_id_marque FOREIGN KEY (id_marque) REFERENCES projet_marque(id)
);


CREATE TABLE projet_voiture(
       id INT UNSIGNED AUTO_INCREMENT,
       id_modele INT UNSIGNED NOT NULL,
       prix INT UNSIGNED,
       couleur VARCHAR(255) NOT NULL,
       kilometrage INT UNSIGNED NOT NULL,
       etat ENUM('neuf','occasion', 'hors vente', 'vendue') NOT NULL,
       date_ct DATE,
       CONSTRAINT pk_voiture PRIMARY KEY (id),
       CONSTRAINT fk_voiture_id_modele FOREIGN KEY (id_modele) REFERENCES projet_modele(id),
       INDEX idx_voiture_date_ct (date_ct)  
);


CREATE TABLE projet_personnel(
       id TINYINT UNSIGNED AUTO_INCREMENT,
       nom VARCHAR(255) NOT NULL,
       prenom VARCHAR(255) NOT NULL,
       date_naissance DATE NOT NULL,
       salaire INT UNSIGNED NOT NULL,
       num_tel VARCHAR(255) NOT NULL,
       type_employe ENUM('mecanicien', 'commercial', 'chef_atelier'),
       CONSTRAINT pk_personnel PRIMARY KEY (id),
       CONSTRAINT unq_personnel UNIQUE idx_unq_personnel (nom, prenom, date_naissance)
);


CREATE TABLE projet_reparation(
       id INT UNSIGNED NOT NULL AUTO_INCREMENT,
       id_voiture INT UNSIGNED,
       id_mecanicien TINYINT UNSIGNED,
       nom ENUM('pneus', 'freins', 'moteur', 'autres') NOT NULL,
       cout INT UNSIGNED DEFAULT 0,
       date_heure_deb DATETIME NOT NULL,
       date_heure_fin DATETIME NOT NULL,
       CONSTRAINT pk_reparation PRIMARY KEY (id),
       CONSTRAINT fk_reparation_id_voiture FOREIGN KEY (id_voiture) REFERENCES projet_voiture(id),
       CONSTRAINT fk_reparation_id_mecanicien FOREIGN KEY (id_mecanicien) REFERENCES projet_personnel(id),
       INDEX idx_reparation_date_heure_deb (date_heure_deb),
       INDEX idx_reparation_date_heure_fin (date_heure_fin),
       CONSTRAINT chk_reparation_date_heure_deb_date_heure_fin CHECK (date_heure_deb <= date_heure_fin)   
);


CREATE TABLE projet_client(
       id INT UNSIGNED AUTO_INCREMENT,
       nom VARCHAR(255) NOT NULL,
       prenom VARCHAR(255) NOT NULL,
       date_naissance DATE,
       rib VARCHAR(255),
       nb_achat TINYINT DEFAULT 1,
       CONSTRAINT pk_client PRIMARY KEY (id),
       CONSTRAINT unq_client UNIQUE idx_unq_client (nom, prenom, date_naissance)
);


CREATE TABLE projet_achete(
       id INT UNSIGNED AUTO_INCREMENT,
       id_voiture INT UNSIGNED,
       id_client INT UNSIGNED,
       date_achat DATE NOT NULL,
       CONSTRAINT pk_achete PRIMARY KEY (id),
       CONSTRAINT fk_achete_id_voiture FOREIGN KEY (id_voiture) REFERENCES projet_voiture(id),
       CONSTRAINT fk_achete_id_client FOREIGN KEY (id_client) REFERENCES projet_client(id) 
);

/* remplissage des tables de la base */

INSERT INTO projet_marque(id, nom, annee_creation, pays) VALUES(NULL, 'BMW', '1917', 'Allemagne'), (NULL, 'Audi', '1909', 'Allemagne'), (NULL, 'Ferrari', '1947', 'Italie'), (NULL, 'Porsche', '1948', 'Autriche'), (NULL, 'Lamborghini', '1963', 'Italie');

INSERT INTO projet_modele(id, id_marque, nom, longueur, largeur, motorisation, prix_base) VALUES(NULL, 1, 'iX1', 4.500, 1.845, 'electrique', 46950), (NULL, 2, 'R8 coupé V10', 4.426, 1.940, 'essence', 215000), (NULL, 2, 'Q5 Sportback', 4.663, 1.893, 'hybride', 68000), (NULL, 4, '911 Carrera GTS', 4.553, 1.852, 'essence', 137800), (NULL, 5, 'Aventador SVJ', 4.780, 2.030, 'essence', 500000), (NULL, 3, 'SF90 Stradale', 4.710, 1.972, 'hybride', 599341);

INSERT INTO projet_voiture(id, id_modele, prix, couleur, kilometrage, etat, date_ct) VALUES(NULL, 1, 46950, 'gris sombre', 0, 'neuf', NULL), (NULL, 4, 129900, 'noir', 46000, 'occasion', '2023-11-23'), (NULL, 4, 135000, 'gris clair', 24500, 'occasion', '2024-08-21'), (NULL, 2, 234000, 'bleu métallique', 0, 'neuf', NULL), (NULL, 3, 64800, 'blanc', 0, 'vendue', NULL), (NULL, 5, NULL, 'vert clair', 72000, 'hors vente', NULL), (NULL, 6, 596300, 'rouge vif', 0, 'vendue', NULL);

INSERT INTO projet_personnel(id, nom, prenom, date_naissance, salaire, num_tel, type_employe) VALUES(NULL, 'GIRAUD', 'Nicolas', '2005-06-22', 2500, '06 40 53 76 89', 'commercial'), (NULL, 'COURT', 'Anthony', '2005-01-18', 2100,  '07 89 51 63 71', 'chef_atelier'), (NULL, 'REVOL', 'Ethan', '2004-10-02', 2300, '06 32 51 68 95', 'mecanicien'), (NULL, 'PEYRARD', 'Gaultier', '2003-03-19', 1900, '07 88 99 42 43', 'mecanicien'), (NULL, 'IODICE', 'Alexandre', '2006-01-01', 2250, '07 17 65 87 61', 'commercial');

INSERT INTO projet_reparation(id, id_voiture, id_mecanicien, nom, cout, date_heure_deb, date_heure_fin) VALUES(NULL, 2, 3, 'autres', 100, '2024-09-12 17:15:00', '2024-09-12 19:30:00'), (NULL, 3, 4, 'moteur', 800, '2023-12-02 13:30:00', '2023-12-09 11:00:00');

INSERT INTO projet_client(id, nom, prenom, date_naissance, rib, nb_achat) VALUES(NULL, 'CARRIER', 'Laura', NULL, NULL, 3), (NULL, 'DUPONT', 'Carl', '1994-02-23', NULL, NULL), (NULL, 'FAURE', 'Romain', NULL, NULL, NULL);

INSERT INTO projet_achete(id, id_voiture, id_client, date_achat) VALUES(NULL, 7, 1, '2024-08-02'), (NULL, 5, 1, '2024-10-23');













