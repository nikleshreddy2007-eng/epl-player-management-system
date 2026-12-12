-- ============================================================
-- EPL 2026/27 player management database (Oracle / SQL*Plus)
-- Run with:  @epl_schema_and_data.sql
-- Data: Premier League / Wikipedia pages (clubs, managers, matches) and an FBref CSV export (players), as of ~20 Sep 2026.
-- Names are plain ASCII (no accents) to avoid SQL*Plus charset problems.
-- ============================================================

-- Needed because club name Brighton and Hove Albion contains an ampersand character:
SET DEFINE OFF
SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100

-- ---------- 1. DROP (errors on first run are harmless: ORA-00942) ----------
DROP TABLE matches CASCADE CONSTRAINTS PURGE;
DROP TABLE player CASCADE CONSTRAINTS PURGE;
DROP TABLE manager CASCADE CONSTRAINTS PURGE;
DROP TABLE club CASCADE CONSTRAINTS PURGE;
DROP TABLE season CASCADE CONSTRAINTS PURGE;

-- ---------- 2. CREATE TABLES ----------
CREATE TABLE season (
  season_id    NUMBER(4)     CONSTRAINT pk_season PRIMARY KEY,
  label        VARCHAR2(9)   NOT NULL CONSTRAINT uq_season_label UNIQUE,
  start_date   DATE          NOT NULL,
  end_date     DATE          NOT NULL,
  CONSTRAINT ck_season_dates CHECK (end_date > start_date)
);

CREATE TABLE club (
  club_id           NUMBER(4)      CONSTRAINT pk_club PRIMARY KEY,
  club_name         VARCHAR2(60)   NOT NULL CONSTRAINT uq_club_name UNIQUE,
  city              VARCHAR2(60),
  stadium_name      VARCHAR2(80),
  stadium_capacity  NUMBER(6)
);

CREATE TABLE manager (
  manager_id    NUMBER(5)      CONSTRAINT pk_manager PRIMARY KEY,
  manager_name  VARCHAR2(80)   NOT NULL,
  nationality   VARCHAR2(40),
  appointed_on  DATE,
  club_id       NUMBER(4)      NOT NULL CONSTRAINT uq_manager_club UNIQUE
                               CONSTRAINT fk_manager_club REFERENCES club(club_id)
);

CREATE TABLE player (
  player_id         NUMBER(6)     CONSTRAINT pk_player PRIMARY KEY,
  first_name        VARCHAR2(50),
  last_name         VARCHAR2(60)  NOT NULL,
  playing_position  VARCHAR2(2)   CONSTRAINT ck_player_pos CHECK (playing_position IN ('GK','DF','MF','FW')),
  nationality       VARCHAR2(40),
  birth_year        NUMBER(4),
  shirt_number      NUMBER(2),
  club_id           NUMBER(4)     CONSTRAINT fk_player_club REFERENCES club(club_id)
);

CREATE TABLE matches (
  match_id      NUMBER(5)     CONSTRAINT pk_matches PRIMARY KEY,
  season_id     NUMBER(4)     NOT NULL CONSTRAINT fk_match_season REFERENCES season(season_id),
  matchweek     NUMBER(2),
  match_date    DATE          NOT NULL,
  home_club_id  NUMBER(4)     NOT NULL CONSTRAINT fk_match_home REFERENCES club(club_id),
  away_club_id  NUMBER(4)     NOT NULL CONSTRAINT fk_match_away REFERENCES club(club_id),
  home_goals    NUMBER(2),
  away_goals    NUMBER(2),
  attendance    NUMBER(6),
  status        VARCHAR2(10)  DEFAULT 'SCHEDULED' NOT NULL
                CONSTRAINT ck_match_status CHECK (status IN ('SCHEDULED','PLAYED','POSTPONED')),
  CONSTRAINT ck_match_clubs CHECK (home_club_id <> away_club_id)
);

CREATE INDEX ix_player_club   ON player(club_id);
CREATE INDEX ix_match_home    ON matches(home_club_id);
CREATE INDEX ix_match_away    ON matches(away_club_id);

-- ---------- 3. SEASON ----------
INSERT INTO season VALUES (2026, '2026/27', DATE '2026-08-21', DATE '2027-05-30');

-- ---------- 4. CLUBS (20) ----------
INSERT INTO club VALUES (1,  'Arsenal',                 'London',            'Emirates Stadium',                  60704);
INSERT INTO club VALUES (2,  'Aston Villa',             'Birmingham',        'Villa Park',                        36887);
INSERT INTO club VALUES (3,  'Bournemouth',             'Bournemouth',       'Dean Court',                        12357);
INSERT INTO club VALUES (4,  'Brentford',               'London',            'Brentford Community Stadium',       17250);
INSERT INTO club VALUES (5,  'Brighton & Hove Albion',  'Brighton and Hove', 'Falmer Stadium',                    32176);
INSERT INTO club VALUES (6,  'Chelsea',                 'London',            'Stamford Bridge',                   40044);
INSERT INTO club VALUES (7,  'Coventry City',           'Coventry',          'Coventry Building Society Arena',   32609);
INSERT INTO club VALUES (8,  'Crystal Palace',          'London',            'Selhurst Park',                     25194);
INSERT INTO club VALUES (9,  'Everton',                 'Liverpool',         'Hill Dickinson Stadium',            52769);
INSERT INTO club VALUES (10, 'Fulham',                  'London',            'Craven Cottage',                    28107);
INSERT INTO club VALUES (11, 'Hull City',               'Kingston upon Hull','MKM Stadium',                       24983);
INSERT INTO club VALUES (12, 'Ipswich Town',            'Ipswich',           'Portman Road',                      30056);
INSERT INTO club VALUES (13, 'Leeds United',            'Leeds',             'Elland Road',                       37633);
INSERT INTO club VALUES (14, 'Liverpool',               'Liverpool',         'Anfield',                           61276);
INSERT INTO club VALUES (15, 'Manchester City',         'Manchester',        'City of Manchester Stadium',        61038);
INSERT INTO club VALUES (16, 'Manchester United',       'Manchester',        'Old Trafford',                      74158);
INSERT INTO club VALUES (17, 'Newcastle United',        'Newcastle upon Tyne','St James'' Park',                  52729);
INSERT INTO club VALUES (18, 'Nottingham Forest',       'West Bridgford',    'City Ground',                       31212);
INSERT INTO club VALUES (19, 'Sunderland',              'Sunderland',        'Stadium of Light',                  48095);
INSERT INTO club VALUES (20, 'Tottenham Hotspur',       'London',            'Tottenham Hotspur Stadium',         62850);

-- ---------- 5. MANAGERS (20) ----------
-- appointed_on is only filled for managers appointed in 2026; others left NULL.
INSERT INTO manager VALUES (1,  'Mikel Arteta',        'Spain',       NULL,                1);
INSERT INTO manager VALUES (2,  'Unai Emery',          'Spain',       NULL,                2);
INSERT INTO manager VALUES (3,  'Marco Rose',          'Germany',     DATE '2026-06-01',   3);
INSERT INTO manager VALUES (4,  'Keith Andrews',       'Ireland',     NULL,                4);
INSERT INTO manager VALUES (5,  'Fabian Hurzeler',     'Germany',     NULL,                5);
INSERT INTO manager VALUES (6,  'Xabi Alonso',         'Spain',       DATE '2026-07-01',   6);
INSERT INTO manager VALUES (7,  'Frank Lampard',       'England',     NULL,                7);
INSERT INTO manager VALUES (8,  'Pierre Sage',         'France',      DATE '2026-06-15',   8);
INSERT INTO manager VALUES (9,  'David Moyes',         'Scotland',    NULL,                9);
INSERT INTO manager VALUES (10, 'Alvaro Arbeloa',      'Spain',       DATE '2026-07-07',   10);
INSERT INTO manager VALUES (11, 'Sergej Jakirovic',    'Bosnia',      NULL,                11);
INSERT INTO manager VALUES (12, 'Gary O''Neil',        'England',     DATE '2026-06-23',   12);
INSERT INTO manager VALUES (13, 'Daniel Farke',        'Germany',     NULL,                13);
INSERT INTO manager VALUES (14, 'Andoni Iraola',       'Spain',       DATE '2026-06-04',   14);
INSERT INTO manager VALUES (15, 'Enzo Maresca',        'Italy',       DATE '2026-06-29',   15);
INSERT INTO manager VALUES (16, 'Michael Carrick',     'England',     NULL,                16);
INSERT INTO manager VALUES (17, 'Matthias Jaissle',    'Germany',     DATE '2026-08-05',   17);
INSERT INTO manager VALUES (18, 'Oliver Glasner',      'Austria',     DATE '2026-07-06',   18);
INSERT INTO manager VALUES (19, 'Regis Le Bris',       'France',      NULL,                19);
INSERT INTO manager VALUES (20, 'Roberto De Zerbi',    'Italy',       NULL,                20);

-- ---------- 6. PLAYERS (425: every player with a Premier League appearance so far, from FBref export) ----------
-- Source: FBref 'Player Standard Stats' CSV. Nationality = FBref 3-letter code. Position = first listed FBref position.
-- Players who have not played yet are not in the export, except a few added by hand (Burn, Yates, Cairney, Gustavo Sa).
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (1, 'Brenden', 'Aaronson', 'MF', 'USA', 2000, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (2, 'Tammy', 'Abraham', 'FW', 'ENG', 1997, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (3, 'Joshua', 'Acheampong', 'DF', 'ENG', 2006, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (4, 'Tyler', 'Adams', 'MF', 'USA', 1999, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (5, 'Tosin', 'Adarabioyo', 'DF', 'ENG', 1997, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (6, 'David', 'Affengruber', 'DF', 'AUT', 2001, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (7, 'Honest', 'Ahanor', 'DF', 'ITA', 2008, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (8, 'Ola', 'Aina', 'MF', 'NGA', 1996, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (9, 'Semi', 'Ajayi', 'DF', 'NGA', 1993, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (10, 'Kristoffer', 'Ajer', 'DF', 'NOR', 1998, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (11, 'Chuba', 'Akpom', 'FW', 'ENG', 1995, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (12, 'Carlos', 'Alcaraz', 'MF', 'ARG', 2002, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (13, 'Omar', 'Alderete', 'DF', 'PAR', 1996, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (14, 'Mohamed', 'Ali Cho', 'FW', 'FRA', 2004, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (15, NULL, 'Alisson', 'GK', 'BRA', 1992, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (16, NULL, 'Alysson', 'MF', 'BRA', 2006, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (17, 'Aurele', 'Amenda', 'DF', 'SUI', 2003, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (18, 'Ethan', 'Ampadu', 'MF', 'WAL', 2000, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (19, 'Joachim', 'Andersen', 'DF', 'DEN', 1996, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (20, 'Elliot', 'Anderson', 'MF', 'ENG', 2002, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (21, 'Nilson', 'Angulo', 'MF', 'ECU', 2003, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (22, 'Jaidon', 'Anthony', 'MF', 'ENG', 1999, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (23, 'Ronald', 'Araujo', 'DF', 'URU', 1999, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (24, 'Harrison', 'Armstrong', 'MF', 'ENG', 2007, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (25, 'Taiwo', 'Awoniyi', 'FW', 'NGA', 1997, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (26, 'Yasin', 'Ayari', 'MF', 'SWE', 2003, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (27, 'Daniel', 'Ballard', 'DF', 'NIR', 1999, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (28, 'Aladji', 'Bamba', 'MF', 'FRA', 2006, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (29, 'Valentin', 'Barco', 'MF', 'ARG', 2004, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (30, 'Bradley', 'Barcola', 'MF', 'FRA', 2002, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (31, 'Melvin', 'Bard', 'DF', 'FRA', 2000, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (32, 'Ross', 'Barkley', 'MF', 'ENG', 1993, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (33, 'Harvey', 'Barnes', 'MF', 'ENG', 1997, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (34, 'Thierno', 'Barry', 'FW', 'FRA', 2002, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (35, 'Calvin', 'Bassey', 'DF', 'NGA', 1999, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (36, 'Bachir', 'Belloumi', 'MF', 'ALG', 2002, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (37, 'Walter', 'Benitez', 'GK', 'ARG', 1993, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (38, 'Rodrigo', 'Bentancur', 'MF', 'URU', 1997, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (39, 'Sander', 'Berge', 'MF', 'NOR', 1998, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (40, 'Lucas', 'Bergvall', 'MF', 'SWE', 2006, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (41, NULL, 'Beto', 'FW', 'GNB', 1998, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (42, 'Jaka', 'Bijol', 'DF', 'SVN', 1999, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (43, 'Marco', 'Bizot', 'GK', 'NED', 1991, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (44, 'Oscar', 'Bobb', 'MF', 'NOR', 2003, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (45, 'Lamare', 'Bogarde', 'DF', 'NED', 2004, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (46, 'Jayden', 'Bogle', 'MF', 'ENG', 2000, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (47, 'Olivier', 'Boscagli', 'DF', 'FRA', 1997, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (48, 'Sven', 'Botman', 'DF', 'NED', 2000, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (49, 'Ayyoub', 'Bouaddi', 'MF', 'MAR', 2007, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (50, 'Kaden', 'Braithwaite', 'DF', 'ENG', 2008, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (51, 'Jarrad', 'Branthwaite', 'DF', 'ENG', 2002, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (52, 'Brian', 'Brobbey', 'FW', 'NED', 2002, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (53, 'David', 'Brooks', 'FW', 'WAL', 1997, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (54, 'Emi', 'Buendia', 'MF', 'ARG', 1996, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (55, 'Moises', 'Caicedo', 'MF', 'ECU', 2001, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (56, 'Riccardo', 'Calafiori', 'DF', 'ITA', 2002, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (57, 'Dominic', 'Calvert-Lewin', 'FW', 'ENG', 1997, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (58, 'Jaydee', 'Canvot', 'DF', 'FRA', 2006, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (59, 'Fabio', 'Carvalho', 'FW', 'POR', 2002, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (60, 'Matty', 'Cash', 'DF', 'POL', 1997, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (61, 'Timothy', 'Castagne', 'DF', 'BEL', 1995, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (62, 'Shea', 'Charles', 'MF', 'NIR', 2003, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (63, 'Pep', 'Chavarria', 'MF', 'ESP', 1998, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (64, NULL, 'Chema', 'MF', 'ESP', 2005, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (65, 'Sidiki', 'Cherif', 'FW', 'FRA', 2006, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (66, 'Rayan', 'Cherki', 'MF', 'FRA', 2003, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (67, 'Ben', 'Chilwell', 'DF', 'ENG', 1996, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (68, 'Ryan', 'Christie', 'MF', 'SCO', 1995, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (69, 'Jack', 'Clarke', 'MF', 'ENG', 2000, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (70, 'Nathan', 'Collins', 'DF', 'IRL', 2001, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (71, 'Levi', 'Colwill', 'DF', 'ENG', 2003, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (72, 'Lewis', 'Cook', 'MF', 'ENG', 1997, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (73, NULL, 'Costinha', 'DF', 'POR', 2000, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (74, 'Lewie', 'Coyle', 'DF', 'ENG', 1995, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (75, 'Matt', 'Crooks', 'MF', 'ENG', 1994, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (76, 'Jorge', 'Cuenca', 'DF', 'ESP', 1999, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (77, 'Matheus', 'Cunha', 'FW', 'BRA', 1999, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (78, 'Diogo', 'Dalot', 'DF', 'POR', 1999, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (79, 'Mikkel', 'Damsgaard', 'MF', 'DEN', 2000, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (80, 'Kevin', 'Danso', 'DF', 'AUT', 1998, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (81, 'Jay', 'Dasilva', 'MF', 'WAL', 1998, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (82, 'Promise', 'David', 'FW', 'CAN', 2001, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (83, 'Leif', 'Davis', 'DF', 'ENG', 1999, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (84, 'Maxim', 'De Cuyper', 'MF', 'BEL', 2000, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (85, 'Amar', 'Dedic', 'DF', 'BIH', 2002, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (86, 'Liam', 'Delap', 'FW', 'ENG', 2003, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (87, 'Kiernan', 'Dewsbury-Hall', 'MF', 'ENG', 1998, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (88, 'Habib', 'Diarra', 'MF', 'SEN', 2004, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (89, 'Ruben', 'Dias', 'DF', 'POR', 1997, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (90, 'Tyler', 'Dibling', 'MF', 'ENG', 2006, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (91, 'Ousmane', 'Diomande', 'DF', 'CIV', 2003, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (92, 'Issa', 'Diop', 'DF', 'MAR', 1997, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (93, 'El', 'Hadji Malick Diouf', 'DF', 'SEN', 2004, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (94, 'Axel', 'Disasi', 'DF', 'FRA', 1998, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (95, 'Jeremy', 'Doku', 'FW', 'BEL', 2002, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (96, 'Nicolas', 'Dominguez', 'MF', 'ARG', 1998, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (97, 'Gianluigi', 'Donnarumma', 'GK', 'ITA', 1999, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (98, 'Patrick', 'Dorgu', 'MF', 'DEN', 2004, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (99, 'Max', 'Dowman', 'MF', 'ENG', 2009, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (100, 'Cody', 'Drameh', 'DF', 'ENG', 2001, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (101, 'Lewis', 'Dunk', 'DF', 'ENG', 1991, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (102, 'John', 'Egan', 'DF', 'IRL', 1992, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (103, 'Sindre', 'Egeli', 'FW', 'NOR', 2006, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (104, 'Anthony', 'Elanga', 'MF', 'SWE', 2002, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (105, 'Nico', 'Elvedi', 'DF', 'SUI', 1996, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (106, NULL, 'Emersonn', 'FW', 'BRA', 2004, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (107, 'Julio', 'Enciso', 'MF', 'PAR', 2004, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (108, NULL, 'Evanilson', 'FW', 'BRA', 1999, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (109, 'Milan', 'van Ewijk', 'MF', 'NED', 2000, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (110, 'Eberechi', 'Eze', 'FW', 'ENG', 1998, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (111, 'Abdul', 'Fatawu Issahaku', 'MF', 'GHA', 2004, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (112, 'Bruno', 'Fernandes', 'MF', 'POR', 1994, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (113, 'Mateus', 'Fernandes', 'MF', 'POR', 2004, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (114, 'Enzo', 'Fernandez', 'MF', 'ARG', 2001, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (115, 'Matias', 'Fernandez-Pardo', 'MF', 'BEL', 2005, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (116, 'Zian', 'Flemming', 'FW', 'NED', 1998, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (117, 'Phil', 'Foden', 'MF', 'ENG', 2000, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (118, 'Malick', 'Fofana', 'FW', 'BEL', 2005, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (119, 'Wesley', 'Fofana', 'DF', 'FRA', 2000, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (120, 'Jeremie', 'Frimpong', 'DF', 'NED', 2000, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (121, 'Darnell', 'Furlong', 'DF', 'ENG', 1995, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (122, 'Cody', 'Gakpo', 'MF', 'NED', 1999, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (123, 'Conor', 'Gallagher', 'MF', 'ENG', 2000, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (124, 'Ben', 'Gannon-Doak', 'MF', 'SCO', 2005, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (125, 'Gonzalo', 'Garcia', 'FW', 'ESP', 2004, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (126, 'Alejandro', 'Garnacho', 'MF', 'ARG', 2004, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (127, 'James', 'Garner', 'MF', 'ENG', 2001, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (128, 'Joe', 'Gelhardt', 'FW', 'ENG', 2002, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (129, 'Tyrique', 'George', 'MF', 'ENG', 2006, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (130, 'Morgan', 'Gibbs-White', 'MF', 'ENG', 2000, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (131, 'Ryan', 'Giles', 'DF', 'ENG', 2000, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (132, 'Joao', 'Gomes', 'MF', 'BRA', 2001, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (133, 'Diego', 'Gomez', 'MF', 'PAR', 2003, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (134, 'Nicolas', 'Gonzalez', 'MF', 'ESP', 2002, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (135, 'Lucas', 'Gourna-Douath', 'MF', 'FRA', 2003, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (136, 'Zavier', 'Gozo', 'MF', 'USA', 2007, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (137, 'Ryan', 'Gravenberch', 'MF', 'NED', 2002, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (138, 'Archie', 'Gray', 'DF', 'ENG', 2006, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (139, 'Jack', 'Grealish', 'MF', 'ENG', 1995, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (140, 'Jacob', 'Greaves', 'DF', 'ENG', 2000, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (141, 'Matt', 'Grimes', 'MF', 'ENG', 1995, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (142, 'Pascal', 'Gross', 'MF', 'GER', 1991, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (143, 'Gabriel', 'Gudmundsson', 'MF', 'SWE', 1999, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (144, 'Marc', 'Guehi', 'DF', 'ENG', 2000, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (145, 'Evann', 'Guessand', 'FW', 'CIV', 2001, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (146, 'Bruno', 'Guimaraes', 'MF', 'BRA', 1997, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (147, 'Malo', 'Gusto', 'MF', 'FRA', 2003, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (148, 'Josko', 'Gvardiol', 'DF', 'CRO', 2002, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (149, 'Viktor', 'Gyokeres', 'FW', 'SWE', 1998, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (150, 'Erling', 'Haaland', 'FW', 'NOR', 2000, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (151, 'Hayden', 'Hackney', 'MF', 'ENG', 2002, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (152, 'Lewis', 'Hall', 'DF', 'ENG', 2004, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (153, 'Gustavo', 'Hamer', 'MF', 'NED', 1997, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (154, 'Jorrel', 'Hato', 'MF', 'NED', 2006, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (155, 'Kai', 'Havertz', 'FW', 'GER', 1999, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (156, 'Ayden', 'Heaven', 'DF', 'ENG', 2006, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (157, 'Jan', 'Paul van Hecke', 'DF', 'NED', 2000, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (158, 'George', 'Hemmings', 'MF', 'ENG', 2007, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (159, 'Dean', 'Henderson', 'GK', 'ENG', 1997, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (160, 'Jordan', 'Henderson', 'MF', 'ENG', 1990, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (161, 'Rico', 'Henry', 'DF', 'JAM', 1997, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (162, 'Lucas', 'Herrington', 'DF', 'AUS', 2007, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (163, 'Aaron', 'Hickey', 'DF', 'SCO', 2002, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (164, 'James', 'Hill', 'DF', 'ENG', 2002, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (165, 'Piero', 'Hincapie', 'DF', 'ECU', 2002, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (166, 'Jack', 'Hinshelwood', 'MF', 'ENG', 2005, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (167, 'Jens', 'Hjerto-Dahl', 'MF', 'NOR', 2005, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (168, 'Lukas', 'Hornicek', 'GK', 'CZE', 2002, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (169, 'Callum', 'Hudson-Odoi', 'FW', 'ENG', 2000, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (170, 'Will', 'Hughes', 'MF', 'ENG', 1995, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (171, 'Trai', 'Hume', 'MF', 'NIR', 2002, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (172, 'Tim', 'Iroegbunam', 'MF', 'ENG', 2003, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (173, 'Alexander', 'Isak', 'FW', 'SWE', 1999, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (174, 'Wilson', 'Isidor', 'FW', 'HAI', 2000, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (175, 'Alex', 'Iwobi', 'MF', 'NGA', 1996, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (176, 'Nicolas', 'Jackson', 'FW', 'SEN', 2001, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (177, 'Jeremy', 'Jacquet', 'DF', 'FRA', 2005, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (178, NULL, 'Jair', 'DF', 'BRA', 2005, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (179, 'Daniel', 'James', 'FW', 'WAL', 1997, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (180, 'Reece', 'James', 'MF', 'ENG', 1999, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (181, 'Vitaly', 'Janelt', 'MF', 'GER', 1998, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (182, 'Mahdi', 'Jazuli', 'MF', 'ENG', 2010, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (183, 'Daniel', 'Jebbison', 'FW', 'CAN', 2003, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (184, 'Mathias', 'Jensen', 'MF', 'DEN', 1996, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (185, 'Igor', 'Jesus', 'FW', 'BRA', 2001, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (186, 'Joao', 'Pedro', 'FW', 'BRA', 2001, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (187, 'Brennan', 'Johnson', 'MF', 'WAL', 2001, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (188, 'James', 'Justin', 'DF', 'ENG', 1998, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (189, 'Ferdi', 'Kadioglu', 'DF', 'TUR', 1999, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (190, 'Arnaud', 'Kalimuendo', 'FW', 'FRA', 2002, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (191, 'Daichi', 'Kamada', 'MF', 'JPN', 1996, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (192, 'Boubacar', 'Kamara', 'MF', 'FRA', 1999, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (193, 'Michael', 'Kayode', 'DF', 'ITA', 2004, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (194, 'Caoimhin', 'Kelleher', 'GK', 'IRL', 1998, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (195, 'Milos', 'Kerkez', 'DF', 'HUN', 2003, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (196, NULL, 'Kevin', 'MF', 'BRA', 2003, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (197, 'Anan', 'Khalaili', 'MF', 'ISR', 2004, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (198, 'Abdukodir', 'Khusanov', 'DF', 'UZB', 2004, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (199, 'Joshua', 'King', 'MF', 'ENG', 2007, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (200, 'Antonin', 'Kinsky', 'GK', 'CZE', 2003, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (201, 'Justin', 'Kluivert', 'MF', 'NED', 1999, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (202, 'Ezri', 'Konsa', 'DF', 'ENG', 1997, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (203, 'Charalampos', 'Kostoulas', 'FW', 'GRE', 2007, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (204, 'Lewis', 'Koumas', 'FW', 'WAL', 2005, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (205, 'Mateo', 'Kovacic', 'MF', 'CRO', 1994, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (206, 'Mohammed', 'Kudus', 'FW', 'GHA', 2000, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (207, 'Shea', 'Lacey', 'FW', 'ENG', 2007, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (208, 'Maxence', 'Lacroix', 'DF', 'FRA', 2000, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (209, 'Senne', 'Lammens', 'GK', 'BEL', 2002, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (210, 'Hugo', 'Larsson', 'MF', 'SWE', 2004, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (211, 'Joel', 'Latibeaudiere', 'DF', 'JAM', 2000, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (212, 'Romeo', 'Lavia', 'MF', 'BEL', 2004, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (213, 'Enzo', 'Le Fee', 'MF', 'FRA', 2000, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (214, 'Bernd', 'Leno', 'GK', 'GER', 1992, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (215, 'Jefferson', 'Lerma', 'DF', 'COL', 1994, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (216, 'Rico', 'Lewis', 'DF', 'ENG', 2004, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (217, 'Keane', 'Lewis-Potter', 'DF', 'ENG', 2001, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (218, 'Myles', 'Lewis-Skelly', 'MF', 'ENG', 2006, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (219, 'Victor', 'Lindelof', 'DF', 'SWE', 1994, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (220, 'Tino', 'Livramento', 'DF', 'ENG', 2002, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (221, 'Sean', 'Longstaff', 'MF', 'ENG', 1997, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (222, 'Florentino', 'Luis', 'MF', 'POR', 1999, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (223, 'Sasa', 'Lukic', 'MF', 'SRB', 1996, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (224, 'Ian', 'Maatsen', 'DF', 'NED', 2002, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (225, 'Alexis', 'Mac Allister', 'MF', 'ARG', 1998, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (226, 'James', 'Maddison', 'FW', 'ENG', 1996, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (227, 'Noni', 'Madueke', 'FW', 'ENG', 2002, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (228, 'Daizen', 'Maeda', 'MF', 'JPN', 1997, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (229, 'Gabriel', 'Magalhaes', 'DF', 'BRA', 1997, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (230, 'Harry', 'Maguire', 'DF', 'ENG', 1993, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (231, 'Kobbie', 'Mainoo', 'MF', 'ENG', 2005, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (232, 'Ainsley', 'Maitland-Niles', 'DF', 'ENG', 1997, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (233, 'Reinildo', 'Mandava', 'DF', 'MOZ', 1994, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (234, 'Johan', 'Manzambi', 'MF', 'SUI', 2005, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (235, 'Omar', 'Marmoush', 'MF', 'EGY', 1999, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (236, 'Emiliano', 'Martinez', 'GK', 'ARG', 1992, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (237, 'Lisandro', 'Martinez', 'DF', 'ARG', 1998, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (238, 'Ephron', 'Mason-Clark', 'MF', 'JAM', 1999, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (239, 'Jean-Philippe', 'Mateta', 'FW', 'FRA', 1997, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (240, 'Jean', 'Matteo Bahoya', 'MF', 'FRA', 2005, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (241, 'Noussair', 'Mazraoui', 'DF', 'MAR', 1997, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (242, 'Ibrahim', 'Mbaye', 'FW', 'SEN', 2008, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (243, 'Bryan', 'Mbeumo', 'MF', 'CMR', 1999, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (244, 'Ryan', 'Mcaidoo', 'FW', 'ENG', 2008, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (245, 'James', 'Mcatee', 'MF', 'ENG', 2002, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (246, 'Kasey', 'McAteer', 'MF', 'IRL', 2001, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (247, 'Oliver', 'McBurnie', 'FW', 'SCO', 1996, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (248, 'John', 'McGinn', 'MF', 'SCO', 1994, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (249, 'Paddy', 'McNair', 'DF', 'NIR', 1995, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (250, 'Dwight', 'McNeil', 'MF', 'ENG', 1999, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (251, 'Nobel', 'Mendy', 'DF', 'SEN', 2004, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (252, 'Mikel', 'Merino', 'MF', 'ESP', 1996, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (253, 'Dayann', 'Methalie', 'DF', 'FRA', 2006, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (254, 'Thomas', 'Meunier', 'MF', 'BEL', 1991, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (255, 'Stephen', 'Mfuni', 'DF', 'ENG', 2008, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (256, 'Nikola', 'Milenkovic', 'DF', 'SRB', 1997, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (257, 'Lewis', 'Miley', 'MF', 'ENG', 2006, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (258, 'Liam', 'Millar', 'FW', 'CAN', 1999, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (259, 'Tyrone', 'Mings', 'DF', 'ENG', 1993, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (260, 'Oscar', 'Mingueza', 'DF', 'ESP', 1999, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (261, 'Tyrick', 'Mitchell', 'MF', 'ENG', 1999, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (262, 'Mikey', 'Moore', 'MF', 'ENG', 2007, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (263, 'Hidemasa', 'Morita', 'MF', 'JPN', 1995, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (264, 'Cristhian', 'Mosquera', 'DF', 'ESP', 2004, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (265, 'Mason', 'Mount', 'MF', 'ENG', 1999, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (266, 'Mykhailo', 'Mudryk', 'MF', 'UKR', 2001, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (267, 'Tarik', 'Muharemovic', 'DF', 'BIH', 2003, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (268, 'Nordi', 'Mukiele', 'DF', 'FRA', 1997, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (269, 'Romaine', 'Mundle', 'MF', 'ENG', 2003, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (270, 'Rodrigo', 'Muniz', 'FW', 'BRA', 2001, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (271, 'Daniel', 'Munoz', 'MF', 'COL', 1996, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (272, 'Victor', 'Munoz', 'MF', 'ESP', 2003, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (273, NULL, 'Murillo', 'DF', 'BRA', 2002, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (274, 'Jacob', 'Murphy', 'MF', 'ENG', 1995, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (275, 'Vitaliy', 'Mykolenko', 'DF', 'UKR', 1999, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (276, 'Iliman', 'Ndiaye', 'MF', 'SEN', 2000, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (277, 'Dan', 'Ndoye', 'MF', 'SUI', 2000, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (278, 'Pedro', 'Neto', 'MF', 'POR', 2000, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (279, 'Luca', 'Netz', 'DF', 'GER', 2003, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (280, 'Rio', 'Ngumoha', 'MF', 'ENG', 2008, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (281, 'Eddie', 'Nketiah', 'MF', 'ENG', 1999, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (282, 'Lukas', 'Nmecha', 'FW', 'GER', 1998, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (283, 'Brooke', 'Norton-Cuffy', 'DF', 'ENG', 2004, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (284, 'Matheus', 'Nunes', 'DF', 'POR', 1998, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (285, 'Marcelino', 'Nunez', 'MF', 'CHI', 2000, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (286, 'Trey', 'Nyoni', 'MF', 'ENG', 2007, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (287, 'Jake', 'O''Brien', 'DF', 'IRL', 2001, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (288, 'Luke', 'O''Nien', 'DF', 'ENG', 1994, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (289, 'Nico', 'O''Reilly', 'MF', 'ENG', 2005, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (290, 'Matt', 'O''Riley', 'MF', 'DEN', 2000, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (291, 'Dara', 'O''Shea', 'DF', 'IRL', 1999, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (292, 'Noah', 'Okafor', 'MF', 'SUI', 2000, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (293, 'Frank', 'Onyeka', 'MF', 'NGA', 1998, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (294, 'Ibrahim', 'Osman', 'FW', 'GHA', 2004, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (295, 'Dario', 'Osorio', 'FW', 'CHI', 2004, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (296, 'William', 'Osula', 'FW', 'DEN', 2003, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (297, 'Abdoul', 'Ouattara', 'DF', 'FRA', 2005, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (298, 'Dango', 'Ouattara', 'MF', 'BFA', 2002, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (299, 'Cesar', 'Palacios', 'MF', 'ESP', 2004, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (300, 'Exequiel', 'Palacios', 'MF', 'ARG', 1998, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (301, 'Cole', 'Palmer', 'MF', 'ENG', 2002, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (302, 'Dorde', 'Petrovic', 'GK', 'SRB', 1999, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (303, 'Jaden', 'Philogene Bidace', 'FW', 'ENG', 2002, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (304, 'Jordan', 'Pickford', 'GK', 'ENG', 1994, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (305, 'Ethan', 'Pinnock', 'DF', 'JAM', 1993, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (306, 'Yeremy', 'Pino', 'MF', 'ESP', 2002, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (307, 'Pedro', 'Porro', 'DF', 'ESP', 1999, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (308, 'Geovany', 'Quenda', 'MF', 'POR', 2007, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (309, 'Jacob', 'Ramsey', 'MF', 'ENG', 2001, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (310, 'Marcus', 'Rashford', 'MF', 'ENG', 1997, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (311, 'David', 'Raya', 'GK', 'ESP', 1995, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (312, NULL, 'Rayan', 'MF', 'BRA', 2006, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (313, 'Vitor', 'Reis', 'DF', 'BRA', 2006, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (314, 'Chadi', 'Riad', 'DF', 'MAR', 2003, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (315, 'Declan', 'Rice', 'MF', 'ENG', 1999, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (316, 'Chris', 'Richards', 'DF', 'USA', 2000, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (317, NULL, 'Richarlison', 'FW', 'BRA', 1997, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (318, 'Chris', 'Rigg', 'MF', 'ENG', 2007, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (319, 'Andy', 'Robertson', 'DF', 'SCO', 1994, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (320, 'Antonee', 'Robinson', 'DF', 'USA', 1997, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (321, 'Joe', 'Rodon', 'DF', 'WAL', 1997, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (322, 'Alvaro', 'Rodriguez', 'FW', 'URU', 2004, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (323, 'Robin', 'Roefs', 'GK', 'NED', 2003, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (324, 'Morgan', 'Rogers', 'MF', 'ENG', 2002, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (325, 'Merlin', 'Rohl', 'DF', 'GER', 2002, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (326, 'Jack', 'Rudoni', 'MF', 'ENG', 2000, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (327, 'Matteo', 'Ruggeri', 'DF', 'ITA', 2002, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (328, 'Carl', 'Rushworth', 'GK', 'ENG', 2001, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (329, 'Georginio', 'Rutter', 'FW', 'FRA', 2002, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (330, 'Noah', 'Sadiki', 'MF', 'COD', 2004, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (331, 'Bukayo', 'Saka', 'MF', 'ENG', 2001, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (332, 'Tatsuhiro', 'Sakamoto', 'FW', 'JPN', 1996, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (333, 'Robert', 'Sanchez', 'GK', 'ESP', 1997, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (334, 'Ibrahim', 'Sangare', 'MF', 'CIV', 1997, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (335, 'Mamadou', 'Sangare', 'MF', 'MLI', 2002, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (336, 'Andrey', 'Santos', 'MF', 'BRA', 2004, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (337, 'Ismaila', 'Sarr', 'FW', 'SEN', 1998, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (338, NULL, 'Savio', 'MF', 'BRA', 2004, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (339, 'Kevin', 'Schade', 'MF', 'GER', 2001, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (340, 'Fabian', 'Schar', 'DF', 'SUI', 1991, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (341, 'Kjell', 'Scherpen', 'GK', 'NED', 2000, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (342, 'Xaver', 'Schlager', 'MF', 'AUT', 1997, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (343, 'Jannik', 'Schuster', 'DF', 'AUT', 2006, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (344, 'Alex', 'Scott', 'MF', 'ENG', 2003, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (345, 'Matz', 'Sels', 'GK', 'BEL', 1992, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (346, 'Antoine', 'Semenyo', 'MF', 'GHA', 2000, 15);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (347, 'Marcos', 'Senesi', 'DF', 'ARG', 1997, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (348, 'Benjamin', 'Sesko', 'FW', 'SVN', 2003, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (349, 'Ryan', 'Sessegnon', 'DF', 'ENG', 2000, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (350, 'Luke', 'Shaw', 'DF', 'ENG', 1995, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (351, 'Antonio', 'Silva', 'DF', 'POR', 2003, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (352, 'Ellis', 'Simms', 'FW', 'ENG', 2001, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (353, 'Regan', 'Slater', 'MF', 'ENG', 1999, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (354, 'Adam', 'Smith', 'DF', 'ENG', 1991, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (355, 'Emile', 'Smith Rowe', 'MF', 'ENG', 2000, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (356, 'Dominic', 'Solanke', 'FW', 'ENG', 1997, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (357, 'Anton', 'Stach', 'MF', 'GER', 1998, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (358, 'Sean', 'Steur', 'MF', 'NED', 2008, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (359, 'Jorgen', 'Strand Larsen', 'FW', 'NOR', 2000, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (360, 'Elliot', 'Stroud', 'MF', 'SWE', 2002, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (361, 'Pascal', 'Struijk', 'DF', 'NED', 1999, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (362, 'Zion', 'Suzuki', 'GK', 'JPN', 2002, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (363, 'Michael', 'Svoboda', 'DF', 'AUT', 1998, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (364, 'Dominik', 'Szoboszlai', 'MF', 'HUN', 2000, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (365, 'Chemsdine', 'Talbi', 'MF', 'MAR', 2005, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (366, 'Ao', 'Tanaka', 'MF', 'JPN', 1998, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (367, 'Matt', 'Targett', 'DF', 'ENG', 1995, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (368, 'James', 'Tarkowski', 'DF', 'ENG', 1992, 9);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (369, 'Marcus', 'Tavernier', 'MF', 'ENG', 1999, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (370, 'Loum', 'Tchaouna', 'MF', 'FRA', 2003, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (371, 'Mathys', 'Tel', 'MF', 'FRA', 2005, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (372, 'Kenny', 'Tete', 'DF', 'NED', 1995, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (373, 'Igor', 'Thiago', 'FW', 'BRA', 2001, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (374, 'Malick', 'Thiaw', 'DF', 'GER', 2001, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (375, 'Bobby', 'Thomas', 'DF', 'ENG', 2001, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (376, 'Sorba', 'Thomas', 'MF', 'WAL', 1999, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (377, 'Brandon', 'Thomas-Asante', 'MF', 'GHA', 1998, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (378, 'Youri', 'Tielemans', 'MF', 'BEL', 1997, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (379, 'Jurrien', 'Timber', 'DF', 'NED', 2001, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (380, 'Quinten', 'Timber', 'MF', 'NED', 2001, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (381, 'Takehiro', 'Tomiyasu', 'DF', 'JPN', 1998, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (382, 'Sandro', 'Tonali', 'MF', 'ITA', 2000, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (383, 'Victor', 'Torp', 'MF', 'DEN', 1999, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (384, 'Pau', 'Torres', 'DF', 'ESP', 1997, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (385, 'Alex', 'Toth', 'MF', 'HUN', 2005, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (386, 'Bazoumana', 'Toure', 'MF', 'CIV', 2006, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (387, 'James', 'Trafford', 'GK', 'ENG', 2002, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (388, 'Adrien', 'Truffert', 'DF', 'FRA', 2001, 3);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (389, 'Kostas', 'Tsimikas', 'DF', 'GRE', 1996, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (390, 'Kostas', 'Tzolakis', 'GK', 'GRE', 2002, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (391, 'Christos', 'Tzolis', 'MF', 'GRE', 2002, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (392, 'Destiny', 'Udogie', 'DF', 'ITA', 2002, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (393, 'Virgil', 'van Dijk', 'DF', 'NED', 1991, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (394, 'Robinio', 'Vaz', 'FW', 'FRA', 2007, 11);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (395, 'Micky', 'van de Ven', 'DF', 'NED', 2001, 20);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (396, 'Bart', 'Verbruggen', 'GK', 'NED', 2002, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (397, 'Luka', 'Vuskovic', 'DF', 'CRO', 2007, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (398, 'Christian', 'Walton', 'GK', 'ENG', 1995, 12);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (399, 'Aaron', 'Wan-Bissaka', 'DF', 'COD', 1997, 2);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (400, 'Danny', 'Welbeck', 'FW', 'ENG', 1990, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (401, 'Adam', 'Wharton', 'MF', 'ENG', 2004, 8);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (402, 'Ben', 'White', 'DF', 'ENG', 1997, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (403, 'Mats', 'Wieffer', 'DF', 'NED', 1999, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (404, 'Neco', 'Williams', 'MF', 'WAL', 2001, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (405, 'Estevao', 'Willian', 'MF', 'BRA', 2007, 6);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (406, 'Joe', 'Willock', 'MF', 'ENG', 1999, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (407, 'Callum', 'Wilson', 'FW', 'ENG', 1992, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (408, 'Harry', 'Wilson', 'MF', 'WAL', 1997, 13);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (409, 'Florian', 'Wirtz', 'MF', 'GER', 2003, 14);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (410, 'Yoane', 'Wissa', 'FW', 'COD', 1996, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (411, 'Nick', 'Woltemade', 'FW', 'GER', 2002, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (412, 'Chris', 'Wood', 'FW', 'NZL', 1991, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (413, 'Granit', 'Xhaka', 'MF', 'SUI', 1992, 19);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (414, 'Malick', 'Yalcouye', 'MF', 'CIV', 2005, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (415, 'Yehor', 'Yarmoliuk', 'MF', 'UKR', 2004, 4);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (416, 'Caleb', 'Yirenkyi', 'MF', 'GHA', 2006, 7);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (417, 'Zadok', 'Yohanna', 'FW', 'NGA', 2007, 5);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (418, 'Leny', 'Yoro', 'DF', 'FRA', 2005, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (419, 'Joshua', 'Zirkzee', 'FW', 'NED', 2001, 16);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (420, 'Martin', 'Zubimendi', 'MF', 'ESP', 1999, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (421, 'Martin', 'Odegaard', 'MF', 'NOR', 1998, 1);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (422, 'Dan', 'Burn', 'DF', NULL, NULL, 17);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (423, 'Ryan', 'Yates', 'MF', NULL, NULL, 18);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (424, 'Tom', 'Cairney', 'MF', NULL, NULL, 10);
INSERT INTO player (player_id, first_name, last_name, playing_position, nationality, birth_year, club_id) VALUES (425, 'Gustavo', 'Sa', 'MF', NULL, NULL, 18);

-- ---------- 7. MATCHES (full 380-match 2026/27 schedule) ----------
-- Source: FBref 'Scores and Fixtures' export (cross-checked against the Premier League fixture release).
-- match_id runs in date order. 58 matches (matchweeks 1-5 plus 8 of matchweek 6) are PLAYED with scores;
-- the rest are SCHEDULED with NULL goals/attendance. Later results can be added with update_fixture.
INSERT INTO matches VALUES (1, 2026, 1, DATE '2026-08-21', 1, 7, 3, 0, 60098, 'PLAYED');
INSERT INTO matches VALUES (2, 2026, 1, DATE '2026-08-22', 11, 16, 2, 0, 24470, 'PLAYED');
INSERT INTO matches VALUES (3, 2026, 1, DATE '2026-08-22', 9, 8, 2, 0, 51820, 'PLAYED');
INSERT INTO matches VALUES (4, 2026, 1, DATE '2026-08-22', 12, 19, 2, 1, 29669, 'PLAYED');
INSERT INTO matches VALUES (5, 2026, 1, DATE '2026-08-22', 18, 13, 0, 1, 30739, 'PLAYED');
INSERT INTO matches VALUES (6, 2026, 1, DATE '2026-08-22', 4, 20, 3, 0, 17180, 'PLAYED');
INSERT INTO matches VALUES (7, 2026, 1, DATE '2026-08-23', 5, 2, 4, 0, 31746, 'PLAYED');
INSERT INTO matches VALUES (8, 2026, 1, DATE '2026-08-23', 15, 3, 2, 1, 60645, 'PLAYED');
INSERT INTO matches VALUES (9, 2026, 1, DATE '2026-08-23', 17, 14, 2, 2, 52630, 'PLAYED');
INSERT INTO matches VALUES (10, 2026, 1, DATE '2026-08-24', 10, 6, 2, 3, 27461, 'PLAYED');
INSERT INTO matches VALUES (11, 2026, 2, DATE '2026-08-28', 8, 15, 1, 4, 24874, 'PLAYED');
INSERT INTO matches VALUES (12, 2026, 2, DATE '2026-08-29', 14, 18, 2, 2, 60415, 'PLAYED');
INSERT INTO matches VALUES (13, 2026, 2, DATE '2026-08-29', 3, 9, 1, 1, 11135, 'PLAYED');
INSERT INTO matches VALUES (14, 2026, 2, DATE '2026-08-29', 7, 11, 0, 1, 31239, 'PLAYED');
INSERT INTO matches VALUES (15, 2026, 2, DATE '2026-08-29', 20, 17, 0, 2, 61025, 'PLAYED');
INSERT INTO matches VALUES (16, 2026, 2, DATE '2026-08-30', 6, 5, 4, 3, 39497, 'PLAYED');
INSERT INTO matches VALUES (17, 2026, 2, DATE '2026-08-30', 13, 4, 1, 1, 35974, 'PLAYED');
INSERT INTO matches VALUES (18, 2026, 2, DATE '2026-08-30', 19, 10, 1, 0, 46781, 'PLAYED');
INSERT INTO matches VALUES (19, 2026, 2, DATE '2026-08-30', 16, 12, 5, 2, 74148, 'PLAYED');
INSERT INTO matches VALUES (20, 2026, 2, DATE '2026-08-31', 2, 1, 0, 1, 36804, 'PLAYED');
INSERT INTO matches VALUES (21, 2026, 3, DATE '2026-09-04', 12, 14, 0, 2, 30019, 'PLAYED');
INSERT INTO matches VALUES (22, 2026, 3, DATE '2026-09-05', 17, 3, 2, 2, 52643, 'PLAYED');
INSERT INTO matches VALUES (23, 2026, 3, DATE '2026-09-05', 4, 19, 1, 1, 17131, 'PLAYED');
INSERT INTO matches VALUES (24, 2026, 3, DATE '2026-09-05', 5, 13, 1, 1, 31661, 'PLAYED');
INSERT INTO matches VALUES (25, 2026, 3, DATE '2026-09-05', 10, 8, 2, 3, 27014, 'PLAYED');
INSERT INTO matches VALUES (26, 2026, 3, DATE '2026-09-05', 15, 7, 1, 0, 60765, 'PLAYED');
INSERT INTO matches VALUES (27, 2026, 3, DATE '2026-09-05', 18, 20, 0, 0, 30686, 'PLAYED');
INSERT INTO matches VALUES (28, 2026, 3, DATE '2026-09-05', 11, 2, 0, 0, 24425, 'PLAYED');
INSERT INTO matches VALUES (29, 2026, 3, DATE '2026-09-06', 9, 16, 2, 2, 52302, 'PLAYED');
INSERT INTO matches VALUES (30, 2026, 3, DATE '2026-09-06', 1, 6, 2, 1, 60240, 'PLAYED');
INSERT INTO matches VALUES (31, 2026, 4, DATE '2026-09-12', 3, 4, 2, 2, 11258, 'PLAYED');
INSERT INTO matches VALUES (32, 2026, 4, DATE '2026-09-12', 2, 18, 1, 2, 36714, 'PLAYED');
INSERT INTO matches VALUES (33, 2026, 4, DATE '2026-09-12', 6, 11, 2, 2, 39352, 'PLAYED');
INSERT INTO matches VALUES (34, 2026, 4, DATE '2026-09-12', 8, 12, 2, 3, 25122, 'PLAYED');
INSERT INTO matches VALUES (35, 2026, 4, DATE '2026-09-12', 14, 10, 0, 0, 60127, 'PLAYED');
INSERT INTO matches VALUES (36, 2026, 4, DATE '2026-09-12', 20, 9, 0, 0, 60477, 'PLAYED');
INSERT INTO matches VALUES (37, 2026, 4, DATE '2026-09-12', 19, 1, 0, 2, 46861, 'PLAYED');
INSERT INTO matches VALUES (38, 2026, 4, DATE '2026-09-13', 7, 5, 0, 5, 31492, 'PLAYED');
INSERT INTO matches VALUES (39, 2026, 4, DATE '2026-09-13', 16, 15, 0, 1, 74161, 'PLAYED');
INSERT INTO matches VALUES (40, 2026, 4, DATE '2026-09-14', 13, 17, 4, 1, 36693, 'PLAYED');
INSERT INTO matches VALUES (41, 2026, 5, DATE '2026-09-18', 4, 6, 3, 0, 17193, 'PLAYED');
INSERT INTO matches VALUES (42, 2026, 5, DATE '2026-09-19', 20, 2, 2, 3, 60920, 'PLAYED');
INSERT INTO matches VALUES (43, 2026, 5, DATE '2026-09-19', 5, 1, 3, 0, 31944, 'PLAYED');
INSERT INTO matches VALUES (44, 2026, 5, DATE '2026-09-19', 9, 12, 1, 0, 52008, 'PLAYED');
INSERT INTO matches VALUES (45, 2026, 5, DATE '2026-09-19', 17, 11, 2, 1, 52647, 'PLAYED');
INSERT INTO matches VALUES (46, 2026, 5, DATE '2026-09-19', 18, 7, 0, 1, 30666, 'PLAYED');
INSERT INTO matches VALUES (47, 2026, 5, DATE '2026-09-20', 3, 14, 0, 1, 11316, 'PLAYED');
INSERT INTO matches VALUES (48, 2026, 5, DATE '2026-09-20', 13, 8, 0, 0, 36462, 'PLAYED');
INSERT INTO matches VALUES (49, 2026, 5, DATE '2026-09-20', 15, 19, 5, 3, 60312, 'PLAYED');
INSERT INTO matches VALUES (50, 2026, 5, DATE '2026-09-20', 10, 16, 1, 1, 27288, 'PLAYED');
INSERT INTO matches VALUES (51, 2026, 6, DATE '2026-10-10', 1, 13, 2, 1, NULL, 'PLAYED');
INSERT INTO matches VALUES (52, 2026, 6, DATE '2026-10-10', 2, 4, 2, 2, NULL, 'PLAYED');
INSERT INTO matches VALUES (53, 2026, 6, DATE '2026-10-10', 6, 3, 5, 1, NULL, 'PLAYED');
INSERT INTO matches VALUES (54, 2026, 6, DATE '2026-10-10', 12, 10, 2, 1, NULL, 'PLAYED');
INSERT INTO matches VALUES (55, 2026, 6, DATE '2026-10-10', 19, 5, 0, 2, NULL, 'PLAYED');
INSERT INTO matches VALUES (56, 2026, 6, DATE '2026-10-10', 16, 20, 1, 1, NULL, 'PLAYED');
INSERT INTO matches VALUES (57, 2026, 6, DATE '2026-10-11', 8, 18, 3, 1, NULL, 'PLAYED');
INSERT INTO matches VALUES (58, 2026, 6, DATE '2026-10-11', 11, 9, 2, 2, NULL, 'PLAYED');
INSERT INTO matches VALUES (59, 2026, 6, DATE '2026-10-11', 14, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (60, 2026, 6, DATE '2026-10-12', 7, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (61, 2026, 7, DATE '2026-10-17', 9, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (62, 2026, 7, DATE '2026-10-17', 4, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (63, 2026, 7, DATE '2026-10-17', 10, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (64, 2026, 7, DATE '2026-10-17', 15, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (65, 2026, 7, DATE '2026-10-17', 17, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (66, 2026, 7, DATE '2026-10-18', 3, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (67, 2026, 7, DATE '2026-10-18', 5, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (68, 2026, 7, DATE '2026-10-18', 13, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (69, 2026, 7, DATE '2026-10-18', 18, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (70, 2026, 7, DATE '2026-10-19', 20, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (71, 2026, 8, DATE '2026-10-23', 12, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (72, 2026, 8, DATE '2026-10-24', 2, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (73, 2026, 8, DATE '2026-10-24', 1, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (74, 2026, 8, DATE '2026-10-24', 7, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (75, 2026, 8, DATE '2026-10-24', 6, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (76, 2026, 8, DATE '2026-10-25', 14, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (77, 2026, 8, DATE '2026-10-25', 8, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (78, 2026, 8, DATE '2026-10-25', 11, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (79, 2026, 8, DATE '2026-10-25', 16, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (80, 2026, 8, DATE '2026-10-25', 19, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (81, 2026, 9, DATE '2026-10-31', 6, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (82, 2026, 9, DATE '2026-10-31', 3, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (83, 2026, 9, DATE '2026-10-31', 4, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (84, 2026, 9, DATE '2026-10-31', 7, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (85, 2026, 9, DATE '2026-10-31', 11, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (86, 2026, 9, DATE '2026-10-31', 15, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (87, 2026, 9, DATE '2026-10-31', 20, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (88, 2026, 9, DATE '2026-10-31', 2, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (89, 2026, 9, DATE '2026-11-01', 14, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (90, 2026, 9, DATE '2026-11-02', 17, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (91, 2026, 10, DATE '2026-11-06', 9, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (92, 2026, 10, DATE '2026-11-07', 13, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (93, 2026, 10, DATE '2026-11-07', 1, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (94, 2026, 10, DATE '2026-11-07', 10, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (95, 2026, 10, DATE '2026-11-07', 18, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (96, 2026, 10, DATE '2026-11-08', 5, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (97, 2026, 10, DATE '2026-11-08', 8, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (98, 2026, 10, DATE '2026-11-08', 12, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (99, 2026, 10, DATE '2026-11-08', 19, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (100, 2026, 10, DATE '2026-11-08', 16, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (101, 2026, 11, DATE '2026-11-21', 15, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (102, 2026, 11, DATE '2026-11-21', 3, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (103, 2026, 11, DATE '2026-11-21', 2, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (104, 2026, 11, DATE '2026-11-21', 6, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (105, 2026, 11, DATE '2026-11-21', 7, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (106, 2026, 11, DATE '2026-11-21', 20, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (107, 2026, 11, DATE '2026-11-21', 17, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (108, 2026, 11, DATE '2026-11-22', 11, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (109, 2026, 11, DATE '2026-11-22', 14, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (110, 2026, 11, DATE '2026-11-23', 4, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (111, 2026, 12, DATE '2026-11-27', 18, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (112, 2026, 12, DATE '2026-11-28', 13, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (113, 2026, 12, DATE '2026-11-28', 16, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (114, 2026, 12, DATE '2026-11-28', 12, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (115, 2026, 12, DATE '2026-11-29', 9, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (116, 2026, 12, DATE '2026-11-29', 5, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (117, 2026, 12, DATE '2026-11-29', 8, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (118, 2026, 12, DATE '2026-11-29', 10, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (119, 2026, 12, DATE '2026-11-29', 19, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (120, 2026, 12, DATE '2026-11-29', 1, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (121, 2026, 13, DATE '2026-12-02', 3, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (122, 2026, 13, DATE '2026-12-02', 2, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (123, 2026, 13, DATE '2026-12-02', 4, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (124, 2026, 13, DATE '2026-12-02', 6, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (125, 2026, 13, DATE '2026-12-02', 7, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (126, 2026, 13, DATE '2026-12-02', 11, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (127, 2026, 13, DATE '2026-12-02', 14, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (128, 2026, 13, DATE '2026-12-02', 15, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (129, 2026, 13, DATE '2026-12-02', 17, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (130, 2026, 13, DATE '2026-12-02', 20, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (131, 2026, 14, DATE '2026-12-05', 3, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (132, 2026, 14, DATE '2026-12-05', 2, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (133, 2026, 14, DATE '2026-12-05', 4, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (134, 2026, 14, DATE '2026-12-05', 6, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (135, 2026, 14, DATE '2026-12-05', 9, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (136, 2026, 14, DATE '2026-12-05', 13, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (137, 2026, 14, DATE '2026-12-05', 16, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (138, 2026, 14, DATE '2026-12-05', 17, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (139, 2026, 14, DATE '2026-12-05', 18, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (140, 2026, 14, DATE '2026-12-05', 20, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (141, 2026, 15, DATE '2026-12-12', 1, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (142, 2026, 15, DATE '2026-12-12', 5, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (143, 2026, 15, DATE '2026-12-12', 7, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (144, 2026, 15, DATE '2026-12-12', 8, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (145, 2026, 15, DATE '2026-12-12', 10, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (146, 2026, 15, DATE '2026-12-12', 11, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (147, 2026, 15, DATE '2026-12-12', 12, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (148, 2026, 15, DATE '2026-12-12', 14, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (149, 2026, 15, DATE '2026-12-12', 15, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (150, 2026, 15, DATE '2026-12-12', 19, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (151, 2026, 16, DATE '2026-12-19', 3, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (152, 2026, 16, DATE '2026-12-19', 1, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (153, 2026, 16, DATE '2026-12-19', 4, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (154, 2026, 16, DATE '2026-12-19', 5, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (155, 2026, 16, DATE '2026-12-19', 6, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (156, 2026, 16, DATE '2026-12-19', 13, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (157, 2026, 16, DATE '2026-12-19', 14, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (158, 2026, 16, DATE '2026-12-19', 15, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (159, 2026, 16, DATE '2026-12-19', 18, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (160, 2026, 16, DATE '2026-12-19', 19, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (161, 2026, 17, DATE '2026-12-26', 2, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (162, 2026, 17, DATE '2026-12-26', 9, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (163, 2026, 17, DATE '2026-12-26', 10, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (164, 2026, 17, DATE '2026-12-26', 12, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (165, 2026, 17, DATE '2026-12-26', 20, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (166, 2026, 17, DATE '2026-12-26', 11, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (167, 2026, 17, DATE '2026-12-26', 17, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (168, 2026, 17, DATE '2026-12-27', 7, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (169, 2026, 17, DATE '2026-12-27', 16, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (170, 2026, 17, DATE '2026-12-27', 8, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (171, 2026, 18, DATE '2026-12-29', 11, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (172, 2026, 18, DATE '2026-12-29', 20, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (173, 2026, 18, DATE '2026-12-29', 9, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (174, 2026, 18, DATE '2026-12-30', 7, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (175, 2026, 18, DATE '2026-12-30', 8, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (176, 2026, 18, DATE '2026-12-30', 10, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (177, 2026, 18, DATE '2026-12-30', 16, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (178, 2026, 18, DATE '2026-12-30', 17, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (179, 2026, 18, DATE '2026-12-30', 2, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (180, 2026, 18, DATE '2026-12-30', 12, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (181, 2026, 19, DATE '2027-01-01', 13, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (182, 2026, 19, DATE '2027-01-02', 5, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (183, 2026, 19, DATE '2027-01-02', 1, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (184, 2026, 19, DATE '2027-01-02', 4, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (185, 2026, 19, DATE '2027-01-02', 14, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (186, 2026, 19, DATE '2027-01-02', 18, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (187, 2026, 19, DATE '2027-01-02', 19, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (188, 2026, 19, DATE '2027-01-02', 3, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (189, 2026, 19, DATE '2027-01-03', 6, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (190, 2026, 19, DATE '2027-01-03', 15, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (191, 2026, 20, DATE '2027-01-05', 1, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (192, 2026, 20, DATE '2027-01-05', 5, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (193, 2026, 20, DATE '2027-01-05', 9, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (194, 2026, 20, DATE '2027-01-05', 18, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (195, 2026, 20, DATE '2027-01-05', 19, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (196, 2026, 20, DATE '2027-01-06', 8, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (197, 2026, 20, DATE '2027-01-06', 10, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (198, 2026, 20, DATE '2027-01-06', 12, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (199, 2026, 20, DATE '2027-01-06', 13, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (200, 2026, 20, DATE '2027-01-07', 16, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (201, 2026, 21, DATE '2027-01-16', 3, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (202, 2026, 21, DATE '2027-01-16', 2, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (203, 2026, 21, DATE '2027-01-16', 4, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (204, 2026, 21, DATE '2027-01-16', 6, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (205, 2026, 21, DATE '2027-01-16', 7, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (206, 2026, 21, DATE '2027-01-16', 11, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (207, 2026, 21, DATE '2027-01-16', 14, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (208, 2026, 21, DATE '2027-01-16', 15, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (209, 2026, 21, DATE '2027-01-16', 17, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (210, 2026, 21, DATE '2027-01-16', 20, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (211, 2026, 22, DATE '2027-01-23', 1, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (212, 2026, 22, DATE '2027-01-23', 5, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (213, 2026, 22, DATE '2027-01-23', 8, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (214, 2026, 22, DATE '2027-01-23', 9, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (215, 2026, 22, DATE '2027-01-23', 10, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (216, 2026, 22, DATE '2027-01-23', 12, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (217, 2026, 22, DATE '2027-01-23', 13, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (218, 2026, 22, DATE '2027-01-23', 16, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (219, 2026, 22, DATE '2027-01-23', 18, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (220, 2026, 22, DATE '2027-01-23', 19, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (221, 2026, 23, DATE '2027-01-30', 3, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (222, 2026, 23, DATE '2027-01-30', 2, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (223, 2026, 23, DATE '2027-01-30', 4, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (224, 2026, 23, DATE '2027-01-30', 6, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (225, 2026, 23, DATE '2027-01-30', 7, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (226, 2026, 23, DATE '2027-01-30', 11, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (227, 2026, 23, DATE '2027-01-30', 14, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (228, 2026, 23, DATE '2027-01-30', 15, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (229, 2026, 23, DATE '2027-01-30', 17, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (230, 2026, 23, DATE '2027-01-30', 20, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (231, 2026, 24, DATE '2027-02-06', 1, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (232, 2026, 24, DATE '2027-02-06', 5, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (233, 2026, 24, DATE '2027-02-06', 8, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (234, 2026, 24, DATE '2027-02-06', 9, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (235, 2026, 24, DATE '2027-02-06', 10, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (236, 2026, 24, DATE '2027-02-06', 12, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (237, 2026, 24, DATE '2027-02-06', 13, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (238, 2026, 24, DATE '2027-02-06', 16, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (239, 2026, 24, DATE '2027-02-06', 18, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (240, 2026, 24, DATE '2027-02-06', 19, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (241, 2026, 25, DATE '2027-02-10', 2, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (242, 2026, 25, DATE '2027-02-10', 7, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (243, 2026, 25, DATE '2027-02-10', 8, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (244, 2026, 25, DATE '2027-02-10', 9, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (245, 2026, 25, DATE '2027-02-10', 10, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (246, 2026, 25, DATE '2027-02-10', 11, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (247, 2026, 25, DATE '2027-02-10', 12, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (248, 2026, 25, DATE '2027-02-10', 16, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (249, 2026, 25, DATE '2027-02-10', 17, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (250, 2026, 25, DATE '2027-02-10', 20, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (251, 2026, 26, DATE '2027-02-20', 3, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (252, 2026, 26, DATE '2027-02-20', 1, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (253, 2026, 26, DATE '2027-02-20', 4, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (254, 2026, 26, DATE '2027-02-20', 5, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (255, 2026, 26, DATE '2027-02-20', 6, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (256, 2026, 26, DATE '2027-02-20', 13, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (257, 2026, 26, DATE '2027-02-20', 14, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (258, 2026, 26, DATE '2027-02-20', 15, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (259, 2026, 26, DATE '2027-02-20', 18, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (260, 2026, 26, DATE '2027-02-20', 19, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (261, 2026, 27, DATE '2027-02-27', 2, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (262, 2026, 27, DATE '2027-02-27', 7, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (263, 2026, 27, DATE '2027-02-27', 8, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (264, 2026, 27, DATE '2027-02-27', 9, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (265, 2026, 27, DATE '2027-02-27', 10, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (266, 2026, 27, DATE '2027-02-27', 11, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (267, 2026, 27, DATE '2027-02-27', 12, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (268, 2026, 27, DATE '2027-02-27', 16, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (269, 2026, 27, DATE '2027-02-27', 17, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (270, 2026, 27, DATE '2027-02-27', 20, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (271, 2026, 28, DATE '2027-03-03', 3, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (272, 2026, 28, DATE '2027-03-03', 1, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (273, 2026, 28, DATE '2027-03-03', 4, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (274, 2026, 28, DATE '2027-03-03', 5, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (275, 2026, 28, DATE '2027-03-03', 6, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (276, 2026, 28, DATE '2027-03-03', 13, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (277, 2026, 28, DATE '2027-03-03', 14, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (278, 2026, 28, DATE '2027-03-03', 15, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (279, 2026, 28, DATE '2027-03-03', 18, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (280, 2026, 28, DATE '2027-03-03', 19, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (281, 2026, 29, DATE '2027-03-13', 3, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (282, 2026, 29, DATE '2027-03-13', 2, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (283, 2026, 29, DATE '2027-03-13', 6, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (284, 2026, 29, DATE '2027-03-13', 7, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (285, 2026, 29, DATE '2027-03-13', 8, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (286, 2026, 29, DATE '2027-03-13', 13, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (287, 2026, 29, DATE '2027-03-13', 14, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (288, 2026, 29, DATE '2027-03-13', 16, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (289, 2026, 29, DATE '2027-03-13', 19, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (290, 2026, 29, DATE '2027-03-13', 20, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (291, 2026, 30, DATE '2027-03-20', 1, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (292, 2026, 30, DATE '2027-03-20', 4, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (293, 2026, 30, DATE '2027-03-20', 5, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (294, 2026, 30, DATE '2027-03-20', 9, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (295, 2026, 30, DATE '2027-03-20', 10, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (296, 2026, 30, DATE '2027-03-20', 11, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (297, 2026, 30, DATE '2027-03-20', 12, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (298, 2026, 30, DATE '2027-03-20', 15, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (299, 2026, 30, DATE '2027-03-20', 17, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (300, 2026, 30, DATE '2027-03-20', 18, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (301, 2026, 31, DATE '2027-04-10', 3, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (302, 2026, 31, DATE '2027-04-10', 2, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (303, 2026, 31, DATE '2027-04-10', 6, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (304, 2026, 31, DATE '2027-04-10', 7, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (305, 2026, 31, DATE '2027-04-10', 8, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (306, 2026, 31, DATE '2027-04-10', 13, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (307, 2026, 31, DATE '2027-04-10', 14, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (308, 2026, 31, DATE '2027-04-10', 16, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (309, 2026, 31, DATE '2027-04-10', 19, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (310, 2026, 31, DATE '2027-04-10', 20, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (311, 2026, 32, DATE '2027-04-17', 1, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (312, 2026, 32, DATE '2027-04-17', 4, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (313, 2026, 32, DATE '2027-04-17', 5, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (314, 2026, 32, DATE '2027-04-17', 9, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (315, 2026, 32, DATE '2027-04-17', 10, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (316, 2026, 32, DATE '2027-04-17', 11, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (317, 2026, 32, DATE '2027-04-17', 12, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (318, 2026, 32, DATE '2027-04-17', 15, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (319, 2026, 32, DATE '2027-04-17', 17, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (320, 2026, 32, DATE '2027-04-17', 18, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (321, 2026, 33, DATE '2027-04-24', 3, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (322, 2026, 33, DATE '2027-04-24', 2, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (323, 2026, 33, DATE '2027-04-24', 4, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (324, 2026, 33, DATE '2027-04-24', 6, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (325, 2026, 33, DATE '2027-04-24', 9, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (326, 2026, 33, DATE '2027-04-24', 13, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (327, 2026, 33, DATE '2027-04-24', 16, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (328, 2026, 33, DATE '2027-04-24', 17, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (329, 2026, 33, DATE '2027-04-24', 18, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (330, 2026, 33, DATE '2027-04-24', 20, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (331, 2026, 34, DATE '2027-05-01', 1, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (332, 2026, 34, DATE '2027-05-01', 5, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (333, 2026, 34, DATE '2027-05-01', 7, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (334, 2026, 34, DATE '2027-05-01', 8, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (335, 2026, 34, DATE '2027-05-01', 10, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (336, 2026, 34, DATE '2027-05-01', 11, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (337, 2026, 34, DATE '2027-05-01', 12, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (338, 2026, 34, DATE '2027-05-01', 14, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (339, 2026, 34, DATE '2027-05-01', 15, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (340, 2026, 34, DATE '2027-05-01', 19, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (341, 2026, 35, DATE '2027-05-08', 3, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (342, 2026, 35, DATE '2027-05-08', 4, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (343, 2026, 35, DATE '2027-05-08', 5, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (344, 2026, 35, DATE '2027-05-08', 9, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (345, 2026, 35, DATE '2027-05-08', 10, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (346, 2026, 35, DATE '2027-05-08', 13, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (347, 2026, 35, DATE '2027-05-08', 15, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (348, 2026, 35, DATE '2027-05-08', 17, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (349, 2026, 35, DATE '2027-05-08', 18, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (350, 2026, 35, DATE '2027-05-08', 20, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (351, 2026, 36, DATE '2027-05-15', 1, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (352, 2026, 36, DATE '2027-05-15', 2, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (353, 2026, 36, DATE '2027-05-15', 6, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (354, 2026, 36, DATE '2027-05-15', 7, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (355, 2026, 36, DATE '2027-05-15', 8, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (356, 2026, 36, DATE '2027-05-15', 11, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (357, 2026, 36, DATE '2027-05-15', 12, 15, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (358, 2026, 36, DATE '2027-05-15', 14, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (359, 2026, 36, DATE '2027-05-15', 16, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (360, 2026, 36, DATE '2027-05-15', 19, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (361, 2026, 37, DATE '2027-05-23', 3, 6, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (362, 2026, 37, DATE '2027-05-23', 4, 11, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (363, 2026, 37, DATE '2027-05-23', 5, 14, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (364, 2026, 37, DATE '2027-05-23', 9, 1, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (365, 2026, 37, DATE '2027-05-23', 10, 7, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (366, 2026, 37, DATE '2027-05-23', 13, 19, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (367, 2026, 37, DATE '2027-05-23', 15, 2, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (368, 2026, 37, DATE '2027-05-23', 17, 8, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (369, 2026, 37, DATE '2027-05-23', 18, 12, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (370, 2026, 37, DATE '2027-05-23', 20, 16, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (371, 2026, 38, DATE '2027-05-30', 1, 5, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (372, 2026, 38, DATE '2027-05-30', 2, 20, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (373, 2026, 38, DATE '2027-05-30', 6, 4, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (374, 2026, 38, DATE '2027-05-30', 7, 18, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (375, 2026, 38, DATE '2027-05-30', 8, 13, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (376, 2026, 38, DATE '2027-05-30', 11, 17, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (377, 2026, 38, DATE '2027-05-30', 12, 9, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (378, 2026, 38, DATE '2027-05-30', 14, 3, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (379, 2026, 38, DATE '2027-05-30', 16, 10, NULL, NULL, NULL, 'SCHEDULED');
INSERT INTO matches VALUES (380, 2026, 38, DATE '2027-05-30', 19, 15, NULL, NULL, NULL, 'SCHEDULED');

COMMIT;

-- ---------- 8. SAMPLE QUERIES ----------
COLUMN club_name FORMAT A25
COLUMN manager_name FORMAT A20
COLUMN home FORMAT A25
COLUMN away FORMAT A25
COLUMN player_name FORMAT A28

-- Clubs with their managers
SELECT c.club_name, m.manager_name, m.nationality
FROM   club c JOIN manager m ON m.club_id = c.club_id
ORDER  BY c.club_name;

-- Players per club
SELECT c.club_name, p.first_name || ' ' || p.last_name AS player_name, p.playing_position
FROM   player p JOIN club c ON c.club_id = p.club_id
ORDER  BY c.club_name, p.playing_position, p.last_name;

-- Match results with club names
SELECT TO_CHAR(m.match_date,'DD-MON-YYYY') AS match_date,
       h.club_name AS home,
       CASE WHEN m.home_goals IS NULL THEN 'v' ELSE m.home_goals || ' - ' || m.away_goals END AS score,
       a.club_name AS away
FROM   matches m
JOIN   club h ON h.club_id = m.home_club_id
JOIN   club a ON a.club_id = m.away_club_id
ORDER  BY m.match_date, m.match_id;

-- League table built from the matches loaded so far
SELECT c.club_name,
       COUNT(*) AS played,
       SUM(CASE WHEN gf > ga THEN 1 ELSE 0 END) AS won,
       SUM(CASE WHEN gf = ga THEN 1 ELSE 0 END) AS drawn,
       SUM(CASE WHEN gf < ga THEN 1 ELSE 0 END) AS lost,
       SUM(gf) AS goals_for, SUM(ga) AS goals_against,
       SUM(CASE WHEN gf > ga THEN 3 WHEN gf = ga THEN 1 ELSE 0 END) AS points
FROM (
  SELECT home_club_id AS club_id, home_goals AS gf, away_goals AS ga FROM matches WHERE status = 'PLAYED' AND home_goals IS NOT NULL
  UNION ALL
  SELECT away_club_id, away_goals, home_goals FROM matches WHERE status = 'PLAYED' AND home_goals IS NOT NULL AND home_goals IS NOT NULL
) r JOIN club c ON c.club_id = r.club_id
GROUP  BY c.club_name
ORDER  BY points DESC, (SUM(gf) - SUM(ga)) DESC;
