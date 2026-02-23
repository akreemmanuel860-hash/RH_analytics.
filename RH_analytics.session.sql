creation des table 
-- creation de la table departements
CREATE TABLE departements (
id_departement INT PRIMARY KEY,
nom_departement VARCHAR (100),
manager VARCHAR (100),
budget NUMERIC 
);

--creation de la table employes
CREATE TABLE employes (
id_employe INT PRIMARY KEY,
nom VARCHAR (50),
prenom VARCHAR(50),
poste VARCHAR (50),
id_departement INT,
date_embauche DATE,
date_depart DATE,
salaire NUMERIC,
FOREIGN KEY (id_departement)
        REFERENCES departements(id_departement)
);
--creation de la table performances
CREATE TABLE performances (
id_performance INT PRIMARY KEY,
Id_employe INT,
date_evaluation DATE,
score INT,
objectifs_atteints BOOLEAN,
FOREIGN KEY (id_employe)
        REFERENCES employes(id_employe)
);

CREATE TABLE turnover (
id_depart INT PRIMARY KEY,
id_employe INT,
date_depart DATE,
type_depart VARCHAR(50),
anciennete INT,
FOREIGN KEY (id_employe)
        REFERENCES employes(id_employe)
);

SELECT COUNT(*) AS Deparrt_an
FROM  turnover
WHERE date_depart >= CURRENT_DATE - INTERVAL '12 months' ;

SELECT COUNT(*)
FROM turnover 
WHERE date_depart 

-- 1. Combien d’employés sont actuellement actifs ?
SELECT COUNT(*) AS Employes_actifs
FROM employes
WHERE date_depart IS NULL;

-- 2. Combien de départs avons-nous eu sur les 12 derniers mois ?
SELECT COUNT(*) AS Departements_12_mois
FROM turnover
WHERE date_depart >= CURRENT_DATE - INTERVAL '12 months' ;

-- 3. Quels départements ont le turnover le plus élevé ?
SELECT d.nom_departement, COUNT(*) AS nombre_departements
FROM turnover t 
JOIN departements d ON t.id_depart = d.id_departement
WHERE t.date_depart >= CURRENT_DATE - INTERVAL '12 months'
GROUP BY d.nom_departement
ORDER BY nombre_departements DESC;


-- 4. Quel est le salaire moyen par département ?
SELECT d.nom_departement, ROUND(AVG(e.salaire), 2) AS salaire_moyen
FROM employes e
JOIN departements d ON e.id_departement = d.id_departement
WHERE e.date_depart IS NULL
GROUP BY d.nom_departement;


-- 5. Quels employés ont plus de 5 ans d’ancienneté ?
SELECT nom, prenom, poste, date_embauche
FROM employes
WHERE date_embauche <= CURRENT_DATE - INTERVAL '5 years'    
    AND date_depart IS NULL;

-- 6. Classez les départements par performance moyenne trimestrielle.
SELECT d.nom_departement, 
       EXTRACT(QUARTER FROM p.date_evaluation) AS trimestre,
       ROUND(AVG(p.score), 2) AS performance_moyenne    
FROM performances p
JOIN employes e ON p.id_employe = e.id_employe
JOIN departements d ON e.id_departement = d.id_departement
GROUP BY d.nom_departement, trimestre
ORDER BY performance_moyenne DESC;

-- 7. Identifier les 10 meilleurs employés sur 3 trimestres.
SELECT e.nom, e.prenom, d.nom_departement, 
       ROUND(AVG(p.score), 2) AS performance_moyenne    
FROM performances p
JOIN employes e ON p.id_employe = e.id_employe
JOIN departements d ON e.id_departement = d.id_departement
WHERE p.date_evaluation >= CURRENT_DATE - INTERVAL '9 months'
GROUP BY e.id_employe, d.nom_departement
ORDER BY performance_moyenne DESC
LIMIT 10;

-- 8. Identifier les employés les moins performants et leur département.
SELECT e.nom, e.prenom, d.nom_departement, 
       ROUND(AVG(p.score), 2) AS performance_moyenne    
FROM performances p
JOIN employes e ON p.id_employe = e.id_employe  
JOIN departements d ON e.id_departement = d.id_departement
WHERE p.date_evaluation >= CURRENT_DATE - INTERVAL '9 months'
GROUP BY e.id_employe, d.nom_departement
ORDER BY performance_moyenne ASC
LIMIT 10;

-- 9. Calculer la rétention moyenne par cohorte d’embauche.
SELECT EXTRACT(YEAR FROM date_embauche) AS annee_embauche,
       ROUND(AVG(CASE WHEN date_depart IS NULL THEN 1 ELSE 0 END) * 100, 2) AS retention_moyenne
FROM employes
GROUP BY annee_embauche 
ORDER BY annee_embauche;

-- 10. Quels départements recrutent le plus souvent ?
SELECT d.nom_departement, COUNT(*) AS nombre_recrutements
FROM employes e
JOIN departements d ON e.id_departement = d.id_departement
WHERE e.date_embauche >= CURRENT_DATE - INTERVAL '12 months'
GROUP BY d.nom_departement
ORDER BY nombre_recrutements DESC;

-- 11. Quelle proportion des départs est volontaire vs involontaire ?
SELECT type_depart, COUNT(*) AS nombre_departements
FROM turnover
WHERE date_depart >= CURRENT_DATE - INTERVAL '12 months'        
GROUP BY type_depart
ORDER BY nombre_departements DESC;

-- 12. Quelle est la distribution des postes par ancienneté ?
SELECT poste, 
       CASE 
           WHEN anciennete < 2 THEN '0-2 ans'
           WHEN anciennete >= 2 AND anciennete < 5 THEN '2-5 ans'
           WHEN anciennete >= 5 AND anciennete < 10 THEN '5-10 ans'
           ELSE '10+ ans'
       END AS tranche_anciennete,
       COUNT(*) AS nombre_employes
FROM turnover t
JOIN employes e ON t.id_employe = e.id_employe
WHERE t.date_depart >= CURRENT_DATE - INTERVAL '12 months'
GROUP BY poste, tranche_anciennete
ORDER BY nombre_employes DESC;

-- 13. Quels employés n’ont pas encore reçu de feedback cette année ?
SELECT e.nom, e.prenom, d.nom_departement
FROM employes e 
JOIN departements d ON e.id_departement = d.id_departement
LEFT JOIN performances p ON e.id_employe = p.id_employe 
    AND p.date_evaluation >= CURRENT_DATE - INTERVAL '12 months'
WHERE p.id_performance IS NULL;

-- 14. Segmentez les employés par niveau de performance : faible / moyen / élevé.
SELECT e.nom, e.prenom, d.nom_departement,
       CASE 
           WHEN AVG(p.score) < 3 THEN 'Faible'
           WHEN AVG(p.score) >= 3 AND AVG(p.score) < 4 THEN 'Moyen'
           ELSE 'Élevé'
       END AS niveau_performance
FROM performances p
JOIN employes e ON p.id_employe = e.id_employe  
JOIN departements d ON e.id_departement = d.id_departement
WHERE p.date_evaluation >= CURRENT_DATE - INTERVAL '12 months'
GROUP BY e.id_employe, d.nom_departement
ORDER BY niveau_performance DESC;

-- 15. Générer un tableau résumé avec KPIs par département et par cohorte.
SELECT d.nom_departement, 
       EXTRACT(YEAR FROM e.date_embauche) AS annee_embauche,
       COUNT(DISTINCT e.id_employe) AS nombre_employes,
       ROUND(AVG(e.salaire), 2) AS salaire_moyen,
       ROUND(AVG(p.score), 2) AS performance_moyenne,
       ROUND(AVG(CASE WHEN e.date_depart IS NULL THEN 1 ELSE 0 END) * 100, 2) AS retention_moyenne
FROM employes e
JOIN departements d ON e.id_departement = d.id_departement      
LEFT JOIN performances p ON e.id_employe = p.id_employe 
    AND p.date_evaluation >= CURRENT_DATE - INTERVAL '12 months'
GROUP BY d.nom_departement, annee_embauche
ORDER BY d.nom_departement, annee_embauche;     
