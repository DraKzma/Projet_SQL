/* fonction qui recherche le nombre de modèles disponibles en fonction de certains critères de recherches du client */

DELIMITER $

CREATE FUNCTION IF NOT EXISTS f_proposition_achat(
   in_km_min INT UNSIGNED,
   in_km_max INT UNSIGNED,
   in_prix_min INT UNSIGNED,
   in_prix_max INT UNSIGNED,
   in_etat VARCHAR(255)
)
RETURNS TINYINT UNSIGNED
BEGIN

   DECLARE v_nb_voitures_dispo INT UNSIGNED;

   SELECT COUNT(id)
   INTO v_nb_voitures_dispo
   FROM projet_voiture
   WHERE prix <= in_prix_max
   AND prix >= in_prix_min
   AND kilometrage <= in_km_max
   AND kilometrage >= in_km_min
   AND etat = in_etat;
   
   RETURN v_nb_voitures_dispo;

END;
$
DELIMITER ;

/* procédure qui remplit la table achete lorsqu'un client achete une voiture, remplit la table client si c'est un nouveau client, et vérifie que la voiture existe bien (MANQUE A METTRE LA VOITURE VENDUE) */

DELIMITER $

CREATE PROCEDURE IF NOT EXISTS p_faire_achat(
IN in_nom_client VARCHAR(255),
IN in_prenom_client VARCHAR(255),
IN in_id_voiture INT UNSIGNED
)
BEGIN

DECLARE v_id_client INT UNSIGNED DEFAULT NULL;
DECLARE v_id_voiture_verif INT UNSIGNED;
DECLARE v_etat_voiture_verif VARCHAR(255);

BEGIN

DECLARE EXIT HANDLER
FOR NOT FOUND
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Voiture inexistante';

SELECT id
INTO v_id_voiture_verif
FROM projet_voiture
WHERE in_id_voiture=id;

SELECT etat
INTO v_etat_voiture_verif
FROM projet_voiture
WHERE in_id_voiture=id;

IF (v_etat_voiture_verif='vendue') THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Voiture déjà vendue';
END IF;

IF (v_etat_voiture_verif='hors vente') THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Voiture hors vente pour le moment';
END IF;

END;

SELECT id
INTO v_id_client
FROM projet_client
WHERE nom=in_nom_client AND prenom=in_prenom_client;

IF (v_id_client IS NULL) THEN
INSERT INTO projet_client(id, nom, prenom, date_naissance, rib, nb_achat) VALUES(NULL, in_nom_client, in_prenom_client, NULL, NULL, 1);
SELECT 'Nouveau client, insertion dans la table des clients effectuée avec succès' AS resultat_p_faire_achat;

SELECT id
INTO v_id_client
FROM projet_client
WHERE nom=in_nom_client AND prenom=in_prenom_client;

ELSE
UPDATE projet_client
SET nb_achat=nb_achat+1
WHERE id=v_id_client;
END IF;

INSERT INTO projet_achete(id, id_voiture, id_client, date_achat) VALUES(NULL, in_id_voiture, v_id_client, CURRENT_DATE());

UPDATE projet_voiture SET etat='vendue' WHERE id=in_id_voiture;

SELECT CONCAT('Achat de la voiture ', CAST(in_id_voiture AS CHAR), ' par le client ', CAST(v_id_client AS CHAR), ' réalisé avec succès') AS resultat_p_faire_achat;

END;
$
DELIMITER ;

/* procédure qui calcule la date de fin de réparation en fonction de la date de début et du type de réparation, ainsi que le cout en fonction du type de reparation, et fait l'insertion dans la table reparation */

DELIMITER $

CREATE PROCEDURE IF NOT EXISTS p_faire_reparation(
IN in_id_voiture INT UNSIGNED,
IN in_id_mecanicien TINYINT UNSIGNED,
IN in_date_heure_deb DATETIME,
IN in_nom VARCHAR(255)
)
BEGIN
DECLARE v_verif TINYINT UNSIGNED;
DECLARE v_duree TINYINT UNSIGNED DEFAULT 0;
DECLARE v_date_heure_fin DATETIME;
DECLARE v_cout INT UNSIGNED DEFAULT 0;

BEGIN

DECLARE EXIT HANDLER
FOR NOT FOUND
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT='mecanicien inconnu';

SELECT id
INTO v_verif
FROM projet_personnel
WHERE in_id_mecanicien=id AND type_employe='mecanicien';

END;

IF in_date_heure_deb >= NOW() THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT= 'Date incohérente';
END IF;

IF in_nom = 'pneus' THEN
SET v_duree = 2;
SET v_cout = 100;
END IF;

IF in_nom = 'freins' THEN
SET v_duree = 3;
SET v_cout = 250;
END IF;

IF in_nom = 'moteur' THEN
SET v_duree = v_duree + 10;
SET v_cout = 800;
END IF;

IF in_nom = 'autres' THEN
SET v_duree = v_duree + 5;
SET v_cout = 300;
END IF;

IF v_duree = 0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT='reparation inconnue : insertion impossible';
END IF;

IF v_duree != 0 THEN
SET v_date_heure_fin = in_date_heure_deb + interval v_duree hour;

INSERT INTO projet_reparation(id,id_voiture,id_mecanicien,nom,cout,
date_heure_deb,date_heure_fin) VALUES (NULL, in_id_voiture, in_id_mecanicien,
in_nom,v_cout, in_date_heure_deb, v_date_heure_fin);

SELECT CONCAT('Réparation de type ', in_nom, ' de la voiture ', CAST(in_id_voiture AS CHAR), ' insérée dans la table des réparations. La fin de la réparation est estimée au : ', v_date_heure_fin, ' et le cout de ', CAST(v_cout AS CHAR), ' euros') AS resultat_p_faire_reparation;

END IF;

END;
$
DELIMITER ;

/* déclencheur sur la table achete lors d'une insertion qui vérifie la date du contrôle technique en fonction de l'état de la voiture (neuf ou occasion) si le controle technique n'est plus valide, la date d'achat est repoussée de 1 semaine et la voiture passe le contrôle technique ce jour */

DELIMITER $

CREATE TRIGGER IF NOT EXISTS t_bf_ins_achete
BEFORE INSERT ON projet_achete FOR EACH ROW

BEGIN

DECLARE v_verif_id_voiture INT UNSIGNED;
DECLARE v_verif_etat_voiture VARCHAR(255);
DECLARE v_date_ct DATE DEFAULT NULL;

BEGIN

DECLARE EXIT HANDLER
FOR NOT FOUND
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Voiture inexistante';

SELECT id
INTO v_verif_id_voiture
FROM projet_voiture
WHERE id=NEW.id_voiture;

SELECT etat
INTO v_verif_etat_voiture
FROM projet_voiture
WHERE id=NEW.id_voiture;

IF (v_verif_etat_voiture='vendue') THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Voiture déjà vendue';
END IF;

IF (v_verif_etat_voiture='hors vente') THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Voiture hors vente pour le moment';
END IF;

END;

SELECT date_ct
INTO v_date_ct
FROM projet_voiture
WHERE id=NEW.id_voiture;

IF (v_verif_etat_voiture='occasion' AND v_date_ct<CURRENT_DATE() - interval 6 month) THEN
SET NEW.date_achat = NEW.date_achat + interval 1 week;
UPDATE projet_voiture
SET date_ct=CURRENT_DATE() + interval 1 week
WHERE id=NEW.id_voiture;
END IF;

END;
$
DELIMITER ;

/* Procédure affichant la n-ième voiture la plus chère */

DELIMITER $

CREATE PROCEDURE IF NOT EXISTS p_nieme_plus_chere(
IN in_position INT UNSIGNED
)
BEGIN

DECLARE v_continuer BOOLEAN DEFAULT TRUE;
DECLARE v_id_voiture INT UNSIGNED;
DECLARE v_position_curseur INT UNSIGNED DEFAULT 0;
DECLARE v_verif_not_null INT UNSIGNED;

DECLARE c_voitures CURSOR FOR
SELECT id
FROM projet_voiture
ORDER BY prix DESC;

BEGIN

DECLARE CONTINUE HANDLER
FOR NOT FOUND
SET v_continuer=FALSE;

OPEN c_voitures;

b_voitures: LOOP
FETCH c_voitures
INTO v_id_voiture;

SELECT prix
INTO v_verif_not_null
FROM projet_voiture
WHERE id=v_id_voiture;

IF (v_verif_not_null IS NOT NULL) THEN
SET v_position_curseur=v_position_curseur+1;
END IF;

IF (v_position_curseur=in_position) THEN
LEAVE b_voitures;
END IF;

IF (v_continuer=FALSE) THEN
LEAVE b_voitures;
END IF;

END LOOP b_voitures;
CLOSE c_voitures;

END;

IF (v_continuer=FALSE) THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Paramètre invalide, la position de la voiture est supérieur au nombre de voitures en vente dans la base';
ELSE
SELECT * FROM projet_voiture AS resultat_p_nieme_plus_chere WHERE id=v_id_voiture;
END IF;

END;
$
DELIMITER ;

/* Fonction qui renvoie le prix d'une voiture après réduction. Un client bénéficie d'une réduction de 5% tous les 3 achats qu'il effectue */

DELIMITER $

CREATE FUNCTION IF NOT EXISTS f_prix_achat_reduction(
in_id_client INT UNSIGNED,
in_id_voiture INT UNSIGNED
)
RETURNS INT UNSIGNED
BEGIN

DECLARE v_verif INT UNSIGNED;
DECLARE v_prix_voiture INT UNSIGNED;
DECLARE v_nb_achats_client INT UNSIGNED;

BEGIN

DECLARE EXIT HANDLER
FOR NOT FOUND
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Voiture inexistante';

SELECT id
INTO v_verif
FROM projet_voiture
WHERE id=in_id_voiture;

END;

BEGIN

DECLARE EXIT HANDLER
FOR NOT FOUND
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Client inexistant';

SELECT id
INTO v_verif
FROM projet_client
WHERE id=in_id_client;

END;

SELECT prix
INTO v_prix_voiture
FROM projet_voiture
WHERE id=in_id_voiture;

SELECT nb_achat
INTO v_nb_achats_client
FROM projet_client
WHERE id=in_id_client;

IF (MOD(v_nb_achats_client, 3)=2) THEN
SET v_prix_voiture = (95*v_prix_voiture)/100;
UPDATE projet_voiture
SET prix = v_prix_voiture
WHERE id=in_id_voiture;
END IF;

RETURN v_prix_voiture;

END;
$
DELIMITER ;

/* déclencheur après insertion dans la table des réparations qui change le prix de la voiture en fonction du cout de la réparation */

DELIMITER $

CREATE TRIGGER IF NOT EXISTS t_af_ins_reparation
AFTER INSERT ON projet_reparation FOR EACH ROW

BEGIN

DECLARE v_nv_prix_voiture INT UNSIGNED;
DECLARE v_id_voiture INT UNSIGNED;
DECLARE v_id_reparation INT UNSIGNED;
DECLARE v_cout_reparation INT UNSIGNED;
DECLARE v_etat_voiture VARCHAR(255);
DECLARE v_id_modele INT UNSIGNED;
DECLARE v_prix_modele INT UNSIGNED;
DECLARE v_kilometrage_voiture INT UNSIGNED;

BEGIN

DECLARE EXIT HANDLER
FOR NOT FOUND
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Voiture inexistante';

SELECT id
INTO v_id_voiture
FROM projet_voiture
WHERE id=NEW.id_voiture;

END;

BEGIN

DECLARE EXIT HANDLER
FOR NOT FOUND
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT = 'Réparation inexistante';

SELECT id
INTO v_id_reparation
FROM projet_reparation
WHERE id=NEW.id;

END;

SELECT etat
INTO v_etat_voiture
FROM projet_voiture
WHERE id=v_id_voiture;

IF (v_etat_voiture='hors vente') THEN

SELECT id_modele
INTO v_id_modele
FROM projet_voiture
WHERE id=v_id_voiture;

SELECT kilometrage
INTO v_kilometrage_voiture
FROM projet_voiture
WHERE id=v_id_voiture;

SELECT prix_base
INTO v_prix_modele
FROM projet_modele
WHERE id=v_id_modele;

UPDATE projet_voiture
SET etat='occasion',
prix=v_prix_modele-((v_kilometrage_voiture/2000)*v_prix_modele/100)
WHERE id=v_id_voiture;

END IF;

SELECT prix
INTO v_nv_prix_voiture
FROM projet_voiture
WHERE id=v_id_voiture;

SELECT cout
INTO v_cout_reparation
FROM projet_reparation
WHERE id=v_id_reparation;

SET v_nv_prix_voiture=v_nv_prix_voiture+((50*v_cout_reparation)/100);

UPDATE projet_voiture
SET prix=v_nv_prix_voiture
WHERE id=v_id_voiture;

END;
$
DELIMITER ;

/* procédure de Nico */

DELIMITER $

CREATE PROCEDURE p_augmentation_salaire()

BEGIN
DECLARE v_continuer BOOLEAN DEFAULT TRUE;
DECLARE v_mecanicien_actuel TINYINT UNSIGNED;
DECLARE v_count_id_reparation INT UNSIGNED;
DECLARE v_nombre_modification TINYINT UNSIGNED DEFAULT 0;


DECLARE c_mecanicien CURSOR FOR
SELECT DISTINCT projet_reparation.id_mecanicien
FROM projet_reparation;

BEGIN
    DECLARE CONTINUE HANDLER
    FOR NOT FOUND
    SET v_continuer=FALSE;

    OPEN c_mecanicien;

    boucle_mecanicien: LOOP
    FETCH c_mecanicien
    INTO v_mecanicien_actuel;

    IF v_continuer = FALSE
    THEN LEAVE boucle_mecanicien;
    END IF;

    SELECT COUNT(projet_reparation.id)
    INTO v_count_id_reparation
    FROM projet_reparation
    WHERE projet_reparation.id_mecanicien = v_mecanicien_actuel;

    IF v_count_id_reparation >= 50 THEN
    UPDATE projet_personnel
    SET projet_personnel.salaire = projet_personnel.salaire * 1.1
    WHERE projet_personnel.id = v_mecanicien_actuel;
    SET v_nombre_modification = v_nombre_modification + 1;
    END IF;

    IF v_count_id_reparation > 35 AND v_count_id_reparation < 50 THEN
    UPDATE projet_personnel
    SET projet_personnel.salaire = projet_personnel.salaire * 1.05
    WHERE projet_personnel.id = v_mecanicien_actuel;
    SET v_nombre_modification = v_nombre_modification + 1;
    END IF;

    END LOOP boucle_mecanicien;
    CLOSE c_mecanicien;

END;
    IF v_continuer=FALSE THEN
    SELECT CONCAT(CAST(v_nombre_modification AS CHAR), ' augmentations !') AS resultat_p_augmentation_salaire;
    END IF;
END;
$
DELIMITER ;

/* tests des objets de la base pour vérifier qu'ils fonctionnent */

SELECT f_proposition_achat(20000, 50000, 120000, 140000, 'occasion');
CALL p_faire_achat('Jean', 'Pascal', 8);
CALL p_faire_achat('Jean', 'Pascal', 4);
CALL p_faire_achat('Jean', 'Pascal', 2);
CALL p_faire_reparation(3, 3, '2024-12-09 18:00:00', 'pneus');
INSERT INTO projet_achete(id, id_voiture, id_client, date_achat) VALUES(NULL, 76, 2, '2024-11-02');
CALL p_nieme_plus_chere(14);
CALL p_nieme_plus_chere(2);
CALL p_nieme_plus_chere(4);
SELECT f_prix_achat_reduction(4, 3);
CALL p_faire_achat('Jean', 'Pascal', 3);
INSERT INTO projet_reparation(id, id_voiture, id_mecanicien, nom, cout, date_heure_deb, date_heure_fin) VALUES(NULL, 6, 3, 'pneus', 100, '2024-12-21 18:00:00', '2024-12-21 20:00:00');
CALL p_augmentation_salaire();

/* SELECT pour vérifier les appels des objets */

SELECT * FROM projet_achete;
SELECT * FROM projet_voiture;
SELECT * FROM projet_client;
SELECT * FROM projet_reparation;

