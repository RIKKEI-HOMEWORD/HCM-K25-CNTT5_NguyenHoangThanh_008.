-- PHẦN 1 
-- tạo và dung database 
CREATE DATABASE final_db;

USE final_db;

-- tạo bảng teams 
CREATE TABLE teams (
	team_id INT PRIMARY KEY AUTO_INCREMENT,
    team_name VARCHAR(100) NOT NULL,
    founded_year YEAR NOT NULL,
    stadium VARCHAR(100) NOT NULL,
    ranking_position INT DEFAULT 0
);

-- tạo bảng coaches 
CREATE TABLE coaches(
	coach_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    nationality VARCHAR(50) NOT NULL,
    experience_years INT DEFAULT 0,
    team_id INT,
    
    CONSTRAINT fk_coaches_teams FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

-- tạo bảng players 
CREATE TABLE players (
	player_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    jersey_number INT NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(12,2) NOT NULL,
    team_id INT,
    
    CONSTRAINT fk_players_teams FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

-- tạo bảng mathces 
CREATE TABLE mathces (
	match_id INT PRIMARY KEY AUTO_INCREMENT,
    home_team_id INT,
    away_team_id INT,
    math_date DATETIME NOT NULL,
    stadium VARCHAR(100) NOT NULL,
    match_status VARCHAR(30) DEFAULT 'Scheduled',
    
    CONSTRAINT fk_mathces_home_team FOREIGN KEY (home_team_id) REFERENCES teams(team_id),
    CONSTRAINT fk_mathces_away_teamm FOREIGN KEY (away_team_id) REFERENCES teams(team_id)
);

-- thêm cột mới để phù hợp với yêu cầu đề câu 2 phần 6 
ALTER TABLE mathces
ADD COLUMN win_team_id INT;

ALTER TABLE mathces
ADD CONSTRAINT ck_win_team_id CHECK (win_team_id = home_team_id OR win_team_id = away_team_id);

-- tạo bảng player_statistics
CREATE TABLE player_statistics (
	stat_id INT PRIMARY KEY AUTO_INCREMENT,
    player_id INT, 
    match_id INT, 
    goals INT DEFAULT 0,
    assists INT DEFAULT 0,
    yellow_cards INT DEFAULT 0,
    rating_score DECIMAL(3,1) DEFAULT 0,
    
    CONSTRAINT fk_player_statistics_players FOREIGN KEY (player_id) REFERENCES players(player_id),
    CONSTRAINT fk_player_statistics_mathces FOREIGN KEY (player_id) REFERENCES mathces(match_id)
);

-- PHẦN 2 
-- câu 1 
INSERT INTO teams(team_name, founded_year, stadium, ranking_position)
VALUES ('Machester City', 1880, 'Etihad Stadium', 1),
	   ('Real Madrid', 1902, 'Santiago Bernabeu', 2),
       ('Hanoi FC', 2006, 'Hang Day Stadium', 3),
       ('Saigon United', 2015, 'Thong Nhat Stadium', 5),
       ('Thép xanh Nam Định City', 1979, 'Thiên Trường Stadium', 10);
       
INSERT INTO coaches(full_name, nationality, experience_years, team_id)
VALUES ('Pep Guardiola', 'Spanish', 15, 1),
	   ('Carlo Ancelotti', 'Italian', 25, 2),
       ('Chu Đình Nghiêm', 'Vietnamese', 12, 3),
       ('Alexandre Polking', 'German-Brazilian', 10, 4),
       ('Park Hang-seo', 'Korean', 30, 5);

INSERT INTO players(full_name, jersey_number, position, salary, team_id)
VALUES ('Erling Haaland', 9, 'Forward', 450000000, 1),
	   ('Kevin De Bruyne', 17, 'Midfielder', 400000000, 1),
       ('Nguyễn Quang Hải', 19, 'Midfielder', 60000000, 3),
       ('Kylian Mblappe', 7, 'Forward', 500000000, 2),
       ('Nguyễn Văn Quyết', 10, 'Forward', 55000000, 3);
       
INSERT INTO mathces(home_team_id, away_team_id, math_date, stadium, match_status)
VALUES (1,2,'2026-05-10 19:00', 'Etihad Stadium', 'Finished'),
	   (3,4,'2026-05-12 18:03', 'Hang Day Stadium', 'Finished'),
       (5,1,'2026-05-15 20:00', 'Thiên Trường Stadium', 'Scheduled'),
       (2,3,'2026-05-20 21:00', 'Santiago Bernabeu', 'Scheduled'),
       (4,5,'2026-05-27 17:00', 'Thong Nhat Stadium', 'Scheduled');
       
INSERT INTO player_statistics(player_id, match_id, goals, assists, yellow_cards,rating_score)
VALUES (1, 1, 2, 1, 0, 9.5),
	   (4, 1, 1, 0, 1, 8.2),
       (3, 2, 0, 2, 0, 8.5),
       (5, 2, 3, 0, 0, 9.0),
       (1, 4, 0, 0, 3, 5.0);

-- câu 2 
SET SQL_SAFE_UPDATES = 0;
       
UPDATE players P
JOIN player_statistics PS
ON P.player_id = PS.player_id
SET salary = salary * 1.15
WHERE position = 'Forward' AND rating_score > 8.0;

SET SQL_SAFE_UPDATES = 1;

SET SQL_SAFE_UPDATES = 0;

DELETE FROM player_statistics
WHERE yellow_cards > 2;

SET SQL_SAFE_UPDATES = 1;

-- PHẦN 3 
-- câu 1 
SELECT full_name, jersey_number, position
FROM players
WHERE salary > 50000000 OR position = 'Midfielder';

-- câu 2 
SELECT team_name, stadium 
FROM teams
WHERE stadium LIKE'S%' AND ranking_position BETWEEN 1 AND 5;

-- câu 3 
SELECT match_id, stadium, math_date
FROM mathces
ORDER BY math_date DESC
LIMIT 3
OFFSET 3;

-- PHẦN 4 
-- câu 1 
SELECT full_name, team_name, goals, assists
FROM players P
JOIN teams T 
ON P.team_id = T.team_id
JOIN player_statistics PS
ON P.player_id = PS.player_id;

-- câu 2 
SELECT team_name, SUM(goals) sum_goals
FROM teams T
JOIN players P
ON T.team_id = P.team_id
JOIN player_statistics PS
ON P.player_id = PS.player_id
GROUP BY team_name
HAVING sum_goals > 10;

-- câu 3 
SELECT player_id, full_name, salary
FROM players
WHERE salary = (SELECT MAX(salary) max_salary FROM players);

-- PHẦN 5 
-- 	câu 1 
CREATE INDEX idx_players
ON players(position,salary);

-- câu 2 
CREATE VIEW salary_team_view AS
SELECT team_name, COUNT(player_id) sum_player, SUM(salary) sum_salary
FROM teams T
JOIN players P 
ON T.team_id = P.team_id
WHERE salary > 0
GROUP BY team_name;

SELECT * FROM salary_team_view;

-- PHẦN 6 
-- câu 1 
DELIMITER $$

CREATE TRIGGER insert_player_statistics
BEFORE INSERT ON player_statistics
FOR EACH ROW
BEGIN
	IF goals > 10 
    THEN UPDATE players SET salary = salary * 1.05 WHERE player_id = NEW.player_id;
    END IF;
END $$

DELIMITER ;

-- câu 2 
DELIMITER $$

CREATE TRIGGER update_mathces_status
AFTER UPDATE ON mathces
FOR EACH ROW
BEGIN
	IF NEW.match_status = 'Finished' AND OLD.match_status <> NEW.match_status
    THEN UPDATE teams SET ranking_position = ranking_position + 1
    WHERE team_id = NEW.win_team_id;
    END IF;
END $$

DELIMITER ;

