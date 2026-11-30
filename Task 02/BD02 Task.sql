/* EXERCISE 1

We are going to create some useful tables for a Gym. We will start by creating the
following tables with SQL rent the following information:

• The CLIENT table includes information about people registered at the gym: client
ID, first name, last name, registration date, email, and phone number.

• The EQUIPMENT table includes information about the gym equipment: equipment
identifier (a unique number for each equipment), name, brand, category, availability
(true/false) and quantity.

• The RENT table includes information about who is rent which equipment:
rent identifier, client identifier, equipment identifier, start date and end date.

Consider the following:

a. Choose the most adequate attribute types depending on their content.

b. Establish the following constraints:

1. Set unique identifiers for each table.
2. The client identifier of the RENT must be a reference to the CLIENT table.
3. The equipment identifier of the RENT must be a reference to the EQUIPMENT table.
4. The client email cannot be repeated.
5. The quantity of the EQUIPMENT cannot be zero or a negative number.
6. The category attribute can only take these values: Free Weight, Cardio, Strength.
7. The availability default value is true.
8. The only information that can be empty is the end date. 

*/


CREATE DATABASE Gym;
USE Gym;

CREATE TABLE CLIENT (
	client_id 		    INT NOT NULL,
	first_name		    VARCHAR(30) NOT NULL,
	last_name		    VARCHAR(50) NOT NULL,
	registration_date	DATE NOT NULL,
	email			    VARCHAR(60) UNIQUE NOT NULL,    -- 4. The client email cannot be repeated.
	phone_number		VARCHAR(15) NOT NULL,
	PRIMARY KEY (client_id)     -- 1. Set unique identifiers for each table.
);

CREATE TABLE EQUIPMENT (
	equipment_id	    INT NOT NULL,
	name		        VARCHAR(50) NOT NULL,
	brand		        VARCHAR(50) NOT NULL,
	category	        VARCHAR(20) CHECK (category IN('Free Weight','Cardio','Strength')) NOT NULL,    -- 6. The category attribute can only take these values: Free Weight, Cardio, Strength.
	availability	    BOOLEAN DEFAULT TRUE NOT NULL,              -- 7. The availability default value is true.
	quantity	        SMALLINT CHECK (quantity > 0) NOT NULL,     -- 5. The quantity of the EQUIPMENT cannot be zero or a negative number.
	PRIMARY KEY (equipment_id)                                      -- 1. Set unique identifiers for each table.
);

CREATE TABLE RENT (
	rent_id		        INT NOT NULL,
	client_id	        INT NOT NULL,   
	equipment_id	    INT NOT NULL,
	start_date	        DATE NOT NULL,
	end_date	        DATE,                                       -- 8. The only information that can be empty is the end date.
	PRIMARY KEY (rent_id),                                          -- 1. Set unique identifiers for each table.
	FOREIGN KEY (client_id) REFERENCES CLIENT (client_id),          -- 2. The client identifier of the RENT must be a reference to the CLIENT table.
	FOREIGN KEY (equipment_id) REFERENCES EQUIPMENT (equipment_id)  -- 3. The equipment identifier of the RENT must be a reference to the EQUIPMENT table.
);



/* EXERCISE 2

We are going to modify the tables created in the first exercise.

1. Create a tier field in the EQUIPMENT table. Its domain is Free, Normal and
Premium.

Establish the following constraints:

2. The quantity field must be equal to or greater than 3.
3. The registration date of a member must be later than March 13th, 2026.
4. A rental's start time must be between 6:00 AM and 9:00 PM.
5. Remove the previous constraint quantity field.
6. Delete the phone number column of the CLIENT table.
7. Two equipments cannot have the same name.
8. Change the rent table primary key to the combination of identifier fields.
9. One client can only have one equipment on use at a time. Create a unique index to validate that.
10. Rename CLIENT table to MEMBER.
11. Remove the RENT table.
12. Create a user with your name and a password. Give SELECT and INSERT privileges on the EQUIPMENT table to that user. 
*/


--  1. Create a tier field in the EQUIPMENT table. Its domain is Free, Normal and Premium. 

ALTER TABLE EQUIPMENT ADD COLUMN tier VARCHAR(10) CHECK(tier IN('Free','Normal','Premium'));


--  2. The quantity field must be equal to or greater than 3.

ALTER TABLE EQUIPMENT ADD CHECK(quantity >= 3);


--  3. The registration date of a member must be later than March 13th, 2026.

ALTER TABLE CLIENT ADD CHECK(registration_date > '2026-03-13');


--  4. A rental's start time must be between 6:00 AM and 9:00 PM. 

ALTER TABLE RENT MODIFY start_date DATETIME NOT NULL;
ALTER TABLE RENT ADD CHECK(TIME(start_date) BETWEEN '06:00:00' AND '21:00:00');


--  5. Remove the previous constraint quantity field

/* We use SHOW CREATE TABLE equipment; to see the name assigned to the CHECK (quantity > 0) constraint. */
SHOW CREATE TABLE equipment;
ALTER TABLE EQUIPMENT DROP CHECK equipment_chk_2;


--  6. Delete the phone number column of the CLIENT table. 

ALTER TABLE CLIENT DROP COLUMN phone_number;


--  7. Two equipments cannot have the same name. 

ALTER TABLE EQUIPMENT ADD UNIQUE(name);


--  8. Change the rent table primary key to the combination of identifier fields. 

ALTER TABLE RENT DROP PRIMARY KEY;
ALTER TABLE RENT ADD PRIMARY KEY(rent_id, client_id, equipment_id);


--  9. One client can only have one equipment on use at a time. Create a unique index to validate that. 

CREATE UNIQUE INDEX idx_onlyone ON RENT (client_id, end_date);


--  10. Rename CLIENT table to MEMBER. 

ALTER TABLE CLIENT RENAME TO MEMBER;


--  11. Remove the RENT table. 

DROP TABLE RENT;


-- 12. Create a user with your name and a password. Give SELECT and INSERT privileges on the EQUIPMENT table to that user. 

CREATE USER 'felipe'@'localhost' IDENTIFIED BY '1234';
GRANT SELECT, INSERT ON Gym.EQUIPMENT TO 'felipe'@'localhost';