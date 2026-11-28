--JOIN query
--1.List of all players with their respective teams and positions
SELECT p.full_name, t.team_name, pos.position_name
FROM Player p
JOIN Team t ON p.team_id = t.team_id
JOIN Position pos ON p.position_id = pos.position_id
ORDER BY t.team_name, p.full_name;

--2.Tournament matches with venue names and referee details
SELECT m.match_date, tr.name as tournament, v.venue_name, r.full_name as referee
FROM Match m
JOIN Tournament tr ON m.tournament_id = tr.tournament_id
JOIN Venue v ON m.venue_id = v.venue_id
JOIN Referee r ON m.referee_id = r.referee_id;

--3.Sponsors and the specific tournaments they funded
SELECT s.sponsor_name, t.name AS tournament_name, ts.sponsorship_amount
FROM TournamentSponsor ts
JOIN Sponsor s ON ts.sponsor_id = s.sponsor_id
JOIN Tournament t ON ts.tournament_id = t.tournament_id
ORDER BY ts.sponsorship_amount DESC;

--4.This query shows all venues and the matches played in each venue, including venues with no matches.
SELECT v.venue_name, m.match_id, m.match_date
FROM Venue v
LEFT JOIN Match m ON m.venue_id = v.venue_id;

--5.Libero players and their current head coaches
SELECT p.full_name AS player, t.team_name, c.full_name AS coach
FROM Player p
JOIN Team t ON p.team_id = t.team_id
JOIN Coach c ON t.coach_id = c.coach_id
WHERE p.position_id = 5;

--6.Sponsors with high-value contributions per industry
SELECT s.sponsor_name, s.industry, ts.sponsorship_amount
FROM Sponsor s
LEFT JOIN TournamentSponsor ts ON s.sponsor_id = ts.sponsor_id
WHERE ts.sponsorship_amount > 500000 OR ts.sponsorship_amount IS NULL;

--7.Full Roster Audit (Team + Player + Position)
--A deep join to get a technical view of the team structure
SELECT t.team_name, p.full_name, p.jersey_number, pos.position_name
FROM Team t
INNER JOIN Player p ON t.team_id = p.team_id
INNER JOIN Position pos ON p.position_id = pos.position_id
ORDER BY t.team_name, p.jersey_number;

--Aggregation Query
--8.Average total points per match (Home + Away sum per set)
SELECT match_id, AVG(home_team_points + away_team_points) AS avg_points_per_set
FROM SetResult
GROUP BY match_id;

--9.This query counts how many sets were played in each match.
SELECT match_id, COUNT(set_number) AS total_sets
FROM SetResult
GROUP BY match_id;

--10.This query finds the highest sponsorship amount.
SELECT MAX(sponsorship_amount) AS max_contribution
FROM TournamentSponsor;

--11.This query calculates the height range of libero players.
SELECT MAX(height_cm) - MIN(height_cm) AS height_range
FROM Player
WHERE position_id = 5;

-- 12.This query finds the minimum coaching experience.
SELECT MIN(years_experience) AS min_experience
FROM Coach;

-- 13.Number of matches officiated per referee
SELECT r.full_name AS referee, COUNT(m.match_id) AS matches_officiated
FROM Referee r
JOIN Match m ON r.referee_id = m.referee_id
GROUP BY r.full_name
ORDER BY matches_officiated DESC;

-- 14.Average sets played per match (total sets / matches)
SELECT match_id, COUNT(set_number) AS total_sets,
       AVG(home_team_points) AS avg_home_pts,
       AVG(away_team_points) AS avg_away_pts
FROM SetResult
GROUP BY match_id;

--15.This query counts the number of players in each team.
SELECT t.team_name, COUNT(p.player_id) AS total_players
FROM Team t
JOIN Player p ON t.team_id = p.team_id
GROUP BY t.team_name;

--Subquery
--16.Find players whose height is exactly the maximum height in the entire league
SELECT full_name FROM Player
WHERE height_cm = (SELECT MAX(height_cm) FROM Player);

-- 17.Teams that won ALL their matches (result = 'WIN' only)
SELECT team_name
FROM Team
WHERE team_id NOT IN (
    SELECT team_id FROM MatchTeam WHERE result = 'LOSS'
);

-- 18.Players taller than average height of their own position
SELECT p.full_name, p.height_cm, pos.position_name
FROM Player p
JOIN Position pos ON p.position_id = pos.position_id
WHERE p.height_cm > (
    SELECT AVG(p2.height_cm)
    FROM Player p2
    WHERE p2.position_id = p.position_id
);

--19.Match with the most total sets played
SELECT match_id, COUNT(set_number) AS num_sets
FROM SetResult
GROUP BY match_id
HAVING COUNT(set_number) = (
    SELECT MAX(cnt) FROM (
        SELECT COUNT(set_number) AS cnt
        FROM SetResult
        GROUP BY match_id
    ) sub
);

-- 20. JOIN + SUBQUERY: Players from teams that won at least one Final match
SELECT DISTINCT p.full_name, t.team_name
FROM Player p
JOIN Team t ON p.team_id = t.team_id
WHERE t.team_id IN (
    SELECT mt.team_id
    FROM MatchTeam mt
    JOIN Match m ON mt.match_id = m.match_id
    WHERE m.round_name = 'Final' AND mt.result = 'WIN'
);

-- 21. CORRELATED SUBQUERY: Find teams whose total sets won
-- is above the average total sets won across all teams
SELECT t.team_name,
       (SELECT SUM(mt.sets_won) FROM MatchTeam mt
        WHERE mt.team_id = t.team_id) AS team_sets
FROM Team t
WHERE (
    SELECT SUM(mt.sets_won) FROM MatchTeam mt
    WHERE mt.team_id = t.team_id
) > (
    SELECT AVG(total) FROM (
        SELECT SUM(sets_won) AS total
        FROM MatchTeam GROUP BY team_id
    ) sub
);

--22.corr sub This query finds teams that have more than 10 players.
SELECT t.team_name
FROM Team t
WHERE (
    SELECT COUNT(*)
    FROM Player p
    WHERE p.team_id = t.team_id
) > 10;

-- both JOIN and aggregation combined
--23.This query calculates the total sponsorship funding for each industry.
SELECT s.industry, SUM(ts.sponsorship_amount) AS total_industry_funding
FROM Sponsor s
JOIN TournamentSponsor ts ON s.sponsor_id = ts.sponsor_id
GROUP BY s.industry;

--24.Find the team with the most experienced coaching staff on average
SELECT t.team_name, AVG(c.years_experience) AS coach_experience
FROM Team t
JOIN Coach c ON t.coach_id = c.coach_id
GROUP BY t.team_name
ORDER BY coach_experience DESC LIMIT 1;

--25.Average player height per team
SELECT t.team_name, ROUND(AVG(p.height_cm), 1) AS avg_height
FROM Team t
JOIN Player p ON t.team_id = p.team_id
GROUP BY t.team_name
ORDER BY avg_height DESC;

--26.Total sets won by each team across all matches
SELECT t.team_name, SUM(mt.sets_won) AS total_sets_won
FROM Team t
JOIN MatchTeam mt ON t.team_id = mt.team_id
GROUP BY t.team_name
ORDER BY total_sets_won DESC;

-- 27.Number of matches played per tournament
SELECT tr.name AS tournament, COUNT(m.match_id) AS total_matches
FROM Tournament tr
JOIN Match m ON tr.tournament_id = m.tournament_id
GROUP BY tr.name;

--28.Players who scored more than average points in their matches
SELECT p.full_name, sr.home_team_points
FROM Player p
JOIN MatchTeam mt ON p.team_id = mt.team_id
JOIN SetResult sr ON mt.match_id = sr.match_id
WHERE sr.home_team_points > (
    SELECT AVG(sr2.home_team_points)
    FROM SetResult sr2
    WHERE sr2.match_id = sr.match_id
);

--29.Teams with more matches than average
SELECT t.team_name
FROM Team t
WHERE (
    SELECT COUNT(*)
    FROM MatchTeam mt
    WHERE mt.team_id = t.team_id
) > (
    SELECT AVG(match_count)
    FROM (
        SELECT COUNT(*) AS match_count
        FROM MatchTeam
        GROUP BY team_id
    ) sub
);

--30.Players with above-average jersey number in their team
SELECT p.full_name, p.jersey_number, p.team_id
FROM Player p
WHERE p.jersey_number > (
    SELECT AVG(p2.jersey_number)
    FROM Player p2
    WHERE p2.team_id = p.team_id
);