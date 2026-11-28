-- =================================================
-- Volleyball Competition Database Management System
-- =================================================

CREATE TABLE Tournament (
    tournament_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    age_category VARCHAR(30) NOT NULL,
    gender_category VARCHAR(20) NOT NULL
);

CREATE TABLE Venue (
    venue_id INT PRIMARY KEY,
    venue_name VARCHAR(100) NOT NULL,
    address VARCHAR(150) NOT NULL,
    city VARCHAR(100) NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0)
);

CREATE TABLE Referee (
    referee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    certification_level VARCHAR(30) NOT NULL,
    years_experience INT NOT NULL CHECK (years_experience >= 0)
);

CREATE TABLE Coach (
    coach_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    nationality VARCHAR(50) NOT NULL,
    years_experience INT NOT NULL CHECK (years_experience >= 0)
);

CREATE TABLE Sponsor (
    sponsor_id INT PRIMARY KEY,
    sponsor_name VARCHAR(100) NOT NULL,
    industry VARCHAR(50) NOT NULL
);

CREATE TABLE Position (
    position_id INT PRIMARY KEY,
    position_name VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE Team (
    team_id INT PRIMARY KEY,
    team_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    founded_year INT NOT NULL,
    coach_id INT NOT NULL UNIQUE,
    FOREIGN KEY (coach_id) REFERENCES Coach(coach_id)
);

CREATE TABLE Player (
    player_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    birth_date DATE NOT NULL,
    jersey_number INT NOT NULL,
    height_cm INT NOT NULL CHECK (height_cm > 0),
    team_id INT NOT NULL,
    position_id INT NOT NULL,
    FOREIGN KEY (team_id) REFERENCES Team(team_id),
    FOREIGN KEY (position_id) REFERENCES Position(position_id),
    UNIQUE (team_id, jersey_number)
);

CREATE TABLE Match (
    match_id INT PRIMARY KEY,
    tournament_id INT NOT NULL,
    venue_id INT NOT NULL,
    referee_id INT NOT NULL,
    match_date DATE NOT NULL,
    round_name VARCHAR(50) NOT NULL,
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (tournament_id) REFERENCES Tournament(tournament_id),
    FOREIGN KEY (venue_id) REFERENCES Venue(venue_id),
    FOREIGN KEY (referee_id) REFERENCES Referee(referee_id)
);

CREATE TABLE MatchTeam (
    match_id INT NOT NULL,
    team_id INT NOT NULL,
    team_role VARCHAR(10) NOT NULL CHECK (team_role IN ('HOME', 'AWAY')),
    sets_won INT NOT NULL CHECK (sets_won BETWEEN 0 AND 3),
    result VARCHAR(10) NOT NULL CHECK (result IN ('WIN', 'LOSS')),
    PRIMARY KEY (match_id, team_id),
    FOREIGN KEY (match_id) REFERENCES Match(match_id),
    FOREIGN KEY (team_id) REFERENCES Team(team_id),
    UNIQUE (match_id, team_role)
);

CREATE TABLE SetResult (
    set_result_id INT PRIMARY KEY,
    match_id INT NOT NULL,
    set_number INT NOT NULL CHECK (set_number BETWEEN 1 AND 5),
    home_team_points INT NOT NULL CHECK (home_team_points >= 0),
    away_team_points INT NOT NULL CHECK (away_team_points >= 0),
    FOREIGN KEY (match_id) REFERENCES Match(match_id),
    UNIQUE (match_id, set_number)
);

CREATE TABLE TournamentSponsor (
    tournament_id INT NOT NULL,
    sponsor_id INT NOT NULL,
    sponsorship_amount DECIMAL(10,2) NOT NULL CHECK (sponsorship_amount >= 0),
    PRIMARY KEY (tournament_id, sponsor_id),
    FOREIGN KEY (tournament_id) REFERENCES Tournament(tournament_id),
    FOREIGN KEY (sponsor_id) REFERENCES Sponsor(sponsor_id)
);
