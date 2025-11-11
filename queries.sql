INSERT INTO Struka (naziv_struke) VALUES
('programer'), ('fizičar'), ('inženjer'), ('znanstvenik materijala');

INSERT INTO Drzava (ime, populacija, ppp_per_capita) VALUES
('Hrvatska', 4100000, 32000.00),
('Švicarska', 8700000, 92000.00),
('SAD', 331000000, 76000.00),
('Njemačka', 83000000, 58000.00),
('Kina', 1440000000, 20000.00);

INSERT INTO Hotel (naziv, grad, kapacitet) VALUES
('Hotel CERN', 'Ženeva', 150),
('Hostel Meyrin', 'Ženeva', 80),
('Grand Hotel', 'Ženeva', 200),
('Motel Lausanne', 'Lausanne', 50);

INSERT INTO Akcelerator (naziv) VALUES
('LHC'), ('SPS'), ('PS');

INSERT INTO Projekt (naziv) VALUES
('ATLAS'), ('CMS'), ('ALICE'), ('LHCb'), ('Teorijska fizika');

INSERT INTO Projekt_Akcelerator (projekt_id, akcelerator_id) VALUES
(1, 1), (2, 1), (3, 1), (4, 1);

INSERT INTO Znanstvenik (ime, prezime, spol, datum_rodenja, drzava_id, hotel_id, struka_id) VALUES
('Ivan', 'Horvat', 'M', '1985-03-15', 1, 1, 2),
('Ana', 'Anić', 'Z', '1990-07-22', 1, 1, 2),
('Marko', 'Markić', 'M', '1978-11-30', 1, 2, 1),
('Luka', 'Lukić', 'M', '1992-05-10', 2, 1, 2),
('Sophie', 'Müller', 'Z', '1988-09-12', 4, 3, 3),
('Li', 'Wei', 'M', '1995-01-25', 5, 1, 4),
('John', 'Smith', 'M', '1980-06-18', 3, 1, 2),
('Maria', 'Garcia', 'Z', '1993-04-05', 3, 2, 1),
('Petra', 'Pavlović', 'Z', '1987-12-01', 1, 1, 2),
('Tomislav', 'Tomić', 'M', '1991-08-14', 1, 3, 1);

INSERT INTO Rad (naslov, datum_objave, broj_citata, projekt_id) VALUES
('Discovery of Higgs Boson', '2012-07-04', 12000, 1),
('Heavy Ion Collisions in ALICE', '2015-11-20', 850, 3),
('B Meson Decay Analysis', '2016-03-15', 920, 4),
('Quantum Field Theory Review', '2017-09-10', 340, 5),
('Top Quark Mass Measurement', '2018-01-12', 1100, 2),
('Dark Matter Search in CMS', '2019-05-30', 780, 2),
('Neutrino Oscillation Study', '2020-02-28', 620, 5),
('LHC Performance 2016', '2016-12-01', 450, 1),
('Machine Learning in HEP', '2021-07-15', 890, 1),
('Proton Structure Functions', '2014-10-05', 380, 2);

INSERT INTO Znanstvenik_Rad (znanstvenik_id, rad_id) VALUES
(1, 1), (2, 1), (4, 1), -- Higgs
(3, 9), (8, 9), -- ML in HEP
(5, 5), (7, 5), -- Top Quark
(6, 7), -- Neutrino
(9, 2), (10, 2), -- Heavy Ion
(1, 8), (4, 8), -- LHC Performance
(2, 3), (9, 3), -- B Meson
(7, 6), -- Dark Matter
(5, 4), -- QFT Review
(3, 10); -- Proton Structure


DELETE FROM Hotel;
DELETE FROM Projekt;
DELETE FROM Akcelerator;
DELETE FROM Projekt;
DELETE FROM Projekt_Akcelerator;
DELETE FROM Projekt;

SELECT * FROM Znanstvenik_Rad;
SELECT * FROM Projekt_Akcelerator;

--queri upiti ispisiiii


SELECT r.naslov, r.datum_objave, STRING_AGG(CONCAT(z.ime, ' ', z.prezime), '; ') AS imena_znanstvenika
FROM Rad r 
JOIN Znanstvenik_Rad zr ON r.id = zr.rad_id
JOIN Znanstvenik z ON z.id = zr.znanstvenik_id
GROUP BY r.naslov, r.datum_objave
ORDER BY r.datum_objave DESC;

SELECT z.ime, z.prezime, 
CASE 
	WHEN z.spol = 'M' THEN 'Musko'
	WHEN z.spol = 'Z' THEN 'Zensko'
END AS spol,
d.ime as drzava, d.ppp_per_capita
FROM Znanstvenik z 
JOIN Drzava d ON z.drzava_id = d.id

--sve komb projekta i akceleratora
SELECT 
	p.naziv,
	COALESCE(a.naziv, 'NEMA GA') AS akcelerator
FROM Projekt p 
LEFT JOIN Projekt_Akcelerator pa ON p.id = pa.projekt_id
LEFT JOIN Akcelerator a ON a.id = pa.akcelerator_id

--svi projekti sa barem JEDNIM radom iz 2015-2017 BAREM 
SELECT DISTINCT p.naziv, r.datum_objave
FROM Projekt p 
JOIN Rad r ON p.id = r.projekt_id
WHERE EXTRACT (YEAR FROM r.datum_objave) BETWEEN 2015 AND 2017
--da ima milijun radova, a trazim barem 1, nema smisla vrtit sve, mozda bolje onda indeksirat pa select, where exits(select 1...)	   


WITH brojRadova AS (
    SELECT 
        d.ime AS drzava,
        COUNT(r.id) AS broj_radova 
    FROM Drzava d
    JOIN Znanstvenik z ON d.id = z.drzava_id
    JOIN Znanstvenik_Rad zr ON z.id = zr.znanstvenik_id
    JOIN Rad r ON zr.rad_id = r.id
    GROUP BY d.ime
),
najpopularnijiRad AS (
    SELECT 
        d.ime AS drzava,
        r.naslov,
        r.broj_citata,
        ROW_NUMBER() OVER (PARTITION BY d.ime ORDER BY r.broj_citata DESC) AS rnk
    FROM Drzava d
    JOIN Znanstvenik z ON d.id = z.drzava_id
    JOIN Znanstvenik_Rad zr ON z.id = zr.znanstvenik_id
    JOIN Rad r ON zr.rad_id = r.id
)
SELECT 
    b.drzava,
    b.broj_radova,
    n.naslov AS najpopularniji_rad
FROM brojRadova b
JOIN najpopularnijiRad n ON b.drzava = n.drzava AND n.rnk = 1;


--prvi objavljeni rad po zemlji
SELECT DISTINCT ON (d.ime)
    d.ime AS drzava,
    r.naslov,
    r.datum_objave
FROM Drzava d
JOIN Znanstvenik z ON d.id = z.drzava_id
JOIN Znanstvenik_Rad zr ON z.id = zr.znanstvenik_id
JOIN Rad r ON zr.rad_id = r.id
ORDER BY d.ime, r.datum_objave ASC;

--ili
WITH prviPoZemlji AS(
	SELECT d.ime AS Drzava, r.naslov AS NASLOV, r.datum_objave,
	ROW_NUMBER() OVER (PARTITION BY d.ime ORDER BY r.datum_objave ASC) AS RNK
FROM Drzava d 
JOIN Znanstvenik z ON d.id = z.drzava_id
JOIN Znanstvenik_Rad zr ON z.id = zr.znanstvenik_id
JOIN Rad r ON r.id = zr.rad_id
)
SELECT Drzava, Naslov, datum_objave
FROM prviPoZemlji  
WHERE RNK = 1


--gradove po broju znanstvenika koji trenutno u njemu borave
SELECT 
	h.grad,
	COUNT(z.ime) AS broj_znanstvenika
FROM Hotel h 
JOIN Znanstvenik Z ON h.id = z.hotel_id
GROUP BY h.grad 
ORDER BY broj_znanstvenika DESC

--prosjecan broj citata po svakom akceleratoru
SELECT a.naziv, AVG(r.broj_citata)
FROM Akcelerator a 
JOIN Projekt_Akcelerator pa ON a.id = pa.akcelerator_id
JOIN Projekt p ON pa.projekt_id = p.id
JOIN Rad r ON r.projekt_id = p.id
GROUP BY a.naziv

--po struci, desetljecu rodenja i spolu
SELECT s.naziv_struke AS struka,
(EXTRACT(YEAR FROM z.datum_rodenja) / 10)::INT * 10 AS desetljece,
CASE 
	WHEN z.spol = 'M' THEN 'Musko'
	WHEN z.spol = 'Z' THEN 'Zensko'
END AS spol,
COUNT (*) AS broj_znanstvenika
FROM Struka s
JOIN Znanstvenik z ON s.id = z.struka_id
GROUP BY struka, desetljece, spol

SELECT * FROM Struka s
JOIN Znanstvenik z ON s.id = z.struka_id
ORDER BY datum_rodenja


SELECT 
    s.naziv_struke AS struka,
    (EXTRACT(YEAR FROM z.datum_rodenja) / 10)::INT * 10 AS desetljeće,
    CASE z.spol
        WHEN 'M' THEN 'MUŠKI'
        WHEN 'Z' THEN 'ŽENSKI'
    END AS spol,
    COUNT(*) AS broj
FROM Znanstvenik z
JOIN Struka s ON z.struka_id = s.id
WHERE EXTRACT(YEAR FROM z.datum_rodenja) BETWEEN 1980 AND 1989
  AND s.naziv_struke = 'fizičar'
  AND z.spol = 'M'
GROUP BY s.naziv_struke, desetljeće, z.spol
HAVING COUNT(*) >= 20;
