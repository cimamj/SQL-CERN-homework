CREATE TABLE Akcelerator(
	id SERIAL PRIMARY KEY,
	naziv VARCHAR(100) UNIQUE	
);

CREATE TABLE Projekt(
	id SERIAL PRIMARY KEY,
	naziv VARCHAR(100) UNIQUE
);

CREATE TABLE Projekt_Akcelerator(
	projekt_id INT,
	akcelerator_id INT,
	PRIMARY KEY (projekt_id, akcelerator_id),
	FOREIGN KEY(projekt_id) REFERENCES Projekt(id) ON DELETE CASCADE,
	FOREIGN KEY (akcelerator_id) REFERENCES Akcelerator(id) ON DELETE CASCADE
);

CREATE TABLE Rad(
	id SERIAL PRIMARY KEY,
	naslov VARCHAR(100),
	datum_objave DATE,
	broj_citata INT DEFAULT 0 CHECK (broj_citata >= 0),
	projekt_id INT,
	FOREIGN KEY(projekt_id) REFERENCES Projekt(id)
);

CREATE TABLE Struka(
	id SERIAL PRIMARY KEY,
	naziv_struke VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE Drzava (
	id SERIAL PRIMARY KEY,
    ime VARCHAR(100),
    populacija BIGINT CHECK (populacija >= 0),
    ppp_per_capita DECIMAL(12,2)  CHECK (ppp_per_capita >= 0)
);

CREATE TABLE Hotel (
    id SERIAL PRIMARY KEY,
    naziv VARCHAR(100) NOT NULL,
    grad VARCHAR(100) NOT NULL,
    kapacitet INT CHECK (kapacitet > 0)
);

CREATE TABLE Znanstvenik(
	id SERIAL PRIMARY KEY,
    ime VARCHAR(50),
    prezime VARCHAR(50),
    spol CHAR(1) CHECK (spol IN ('M', 'Z')),
    datum_rodenja DATE,
    drzava_id INT,
    hotel_id INT,
	struka_id INT,
	FOREIGN KEY(struka_id) REFERENCES Struka(id),
    FOREIGN KEY (drzava_id) REFERENCES Drzava(id),
    FOREIGN KEY (hotel_id) REFERENCES Hotel(id)
);

CREATE TABLE Znanstvenik_Rad (
    znanstvenik_id INT,
    rad_id INT,
    PRIMARY KEY (znanstvenik_id, rad_id),
    FOREIGN KEY (znanstvenik_id) REFERENCES Znanstvenik(id) ON DELETE CASCADE,
    FOREIGN KEY (rad_id) REFERENCES Rad(id) ON DELETE CASCADE
);

ALTER TABLE Drzava ADD CONSTRAINT unique_naziv UNIQUE (ime);