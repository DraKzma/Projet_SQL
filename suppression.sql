/* Suppression des tables du projet */

DROP TABLE IF EXISTS projet_achete;
DROP TABLE IF EXISTS projet_client;
DROP TABLE IF EXISTS projet_reparation;
DROP TABLE IF EXISTS projet_personnel;
DROP TABLE IF EXISTS projet_voiture;
DROP TABLE IF EXISTS projet_modele;
DROP TABLE IF EXISTS projet_marque;

/* suppression des objets du projet */

DROP PROCEDURE IF EXISTS p_augmentation_salaire;
DROP TRIGGER IF EXISTS t_af_ins_reparation;
DROP FUNCTION IF EXISTS f_prix_achat_reduction;
DROP PROCEDURE IF EXISTS p_nieme_plus_chere;
DROP TRIGGER IF EXISTS t_bf_ins_achete;
DROP PROCEDURE IF EXISTS p_faire_reparation;
DROP PROCEDURE IF EXISTS p_faire_achat;
DROP FUNCTION IF EXISTS f_proposition_achat;



