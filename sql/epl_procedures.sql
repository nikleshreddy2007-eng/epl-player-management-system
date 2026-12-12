-- ============================================================
-- EPL FOOTBALL MANAGEMENT SYSTEM - ORACLE PL/SQL PROCEDURES
-- Run while connected as the schema that owns the EPL tables:
--     sqlplus epl/epl123@localhost/XEPDB1
--     @epl_procedures.sql
-- Needs the tables CLUB, MANAGER, PLAYER, MATCHES (season_id 2026).
-- ============================================================

SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 150
SET DEFINE OFF

PROMPT Creating EPL procedures ...

-- ------------------------------------------------------------
-- 1. display_points_table : league table for a season
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE display_points_table (
    p_season_id IN NUMBER DEFAULT 2026
) AS
    v_pos NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('================ EPL POINTS TABLE ================');
    DBMS_OUTPUT.PUT_LINE(
        RPAD('POS', 5) || RPAD('CLUB', 31) ||
        LPAD('MP', 3) || LPAD('W', 3) || LPAD('D', 3) || LPAD('L', 3) ||
        LPAD('GF', 4) || LPAD('GA', 4) || LPAD('GD', 4) || LPAD('PTS', 5));
    DBMS_OUTPUT.PUT_LINE(RPAD('-', 70, '-'));

    FOR r IN (
        SELECT c.club_name,
               COUNT(m.match_id) AS mp,
               NVL(SUM(CASE WHEN
                   (m.home_club_id = c.club_id AND m.home_goals > m.away_goals) OR
                   (m.away_club_id = c.club_id AND m.away_goals > m.home_goals)
                   THEN 1 ELSE 0 END), 0) AS w,
               NVL(SUM(CASE WHEN m.home_goals = m.away_goals THEN 1 ELSE 0 END), 0) AS d,
               NVL(SUM(CASE WHEN
                   (m.home_club_id = c.club_id AND m.home_goals < m.away_goals) OR
                   (m.away_club_id = c.club_id AND m.away_goals < m.home_goals)
                   THEN 1 ELSE 0 END), 0) AS l,
               NVL(SUM(CASE WHEN m.home_club_id = c.club_id THEN m.home_goals
                            WHEN m.away_club_id = c.club_id THEN m.away_goals END), 0) AS gf,
               NVL(SUM(CASE WHEN m.home_club_id = c.club_id THEN m.away_goals
                            WHEN m.away_club_id = c.club_id THEN m.home_goals END), 0) AS ga,
               NVL(SUM(CASE WHEN m.home_club_id = c.club_id THEN m.home_goals - m.away_goals
                            WHEN m.away_club_id = c.club_id THEN m.away_goals - m.home_goals END), 0) AS gd,
               NVL(SUM(CASE WHEN
                   (m.home_club_id = c.club_id AND m.home_goals > m.away_goals) OR
                   (m.away_club_id = c.club_id AND m.away_goals > m.home_goals)
                   THEN 3 WHEN m.home_goals = m.away_goals THEN 1 ELSE 0 END), 0) AS pts
        FROM club c
        LEFT JOIN matches m
          ON m.season_id = p_season_id
         AND m.status = 'PLAYED'
         AND m.home_goals IS NOT NULL
         AND m.away_goals IS NOT NULL
         AND (m.home_club_id = c.club_id OR m.away_club_id = c.club_id)
        GROUP BY c.club_id, c.club_name
        ORDER BY pts DESC, gd DESC, gf DESC, c.club_name
    ) LOOP
        v_pos := v_pos + 1;
        DBMS_OUTPUT.PUT_LINE(
            RPAD(TO_CHAR(v_pos), 5) ||
            RPAD(SUBSTR(r.club_name, 1, 30), 31) ||
            LPAD(TO_CHAR(r.mp), 3) || LPAD(TO_CHAR(r.w), 3) ||
            LPAD(TO_CHAR(r.d), 3) || LPAD(TO_CHAR(r.l), 3) ||
            LPAD(TO_CHAR(r.gf), 4) || LPAD(TO_CHAR(r.ga), 4) ||
            LPAD(TO_CHAR(r.gd), 4) || LPAD(TO_CHAR(r.pts), 5)
        );
    END LOOP;
    DBMS_OUTPUT.PUT_LINE(RPAD('=', 70, '='));
END;
/

-- ------------------------------------------------------------
-- 2. display_match_result : result of one match, or its status
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE display_match_result (
    p_match_id IN NUMBER
) AS
    v_home   CLUB.CLUB_NAME%TYPE;
    v_away   CLUB.CLUB_NAME%TYPE;
    v_hg     MATCHES.HOME_GOALS%TYPE;
    v_ag     MATCHES.AWAY_GOALS%TYPE;
    v_date   MATCHES.MATCH_DATE%TYPE;
    v_status MATCHES.STATUS%TYPE;
BEGIN
    SELECT h.club_name, a.club_name, m.home_goals, m.away_goals, m.match_date, m.status
      INTO v_home, v_away, v_hg, v_ag, v_date, v_status
      FROM matches m
      JOIN club h ON h.club_id = m.home_club_id
      JOIN club a ON a.club_id = m.away_club_id
     WHERE m.match_id = p_match_id;

    DBMS_OUTPUT.PUT_LINE('Match ID : ' || p_match_id);
    DBMS_OUTPUT.PUT_LINE('Date     : ' || TO_CHAR(v_date, 'DD-MON-YYYY'));
    DBMS_OUTPUT.PUT_LINE('Fixture  : ' || v_home || ' vs ' || v_away);
    IF v_status = 'PLAYED' AND v_hg IS NOT NULL AND v_ag IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('Result   : ' || v_home || ' ' || v_hg || ' - ' || v_ag || ' ' || v_away);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Status   : ' || v_status || ' (result not available)');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Match ID not found: ' || p_match_id);
END;
/

-- ------------------------------------------------------------
-- 3. update_fixture : save a score and mark the match PLAYED
--    (does not COMMIT - run COMMIT; yourself when happy)
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE update_fixture (
    p_match_id   IN NUMBER,
    p_home_goals IN NUMBER,
    p_away_goals IN NUMBER
) AS
BEGIN
    IF p_home_goals IS NULL OR p_away_goals IS NULL THEN
        RAISE_APPLICATION_ERROR(-20002, 'Goals cannot be empty.');
    END IF;
    IF p_home_goals < 0 OR p_away_goals < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Goals cannot be negative.');
    END IF;

    UPDATE matches
       SET home_goals = p_home_goals,
           away_goals = p_away_goals,
           status     = 'PLAYED'
     WHERE match_id = p_match_id;

    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Match ID not found: ' || p_match_id);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Fixture ' || p_match_id || ' updated: ' ||
                             p_home_goals || ' - ' || p_away_goals || '.');
        DBMS_OUTPUT.PUT_LINE('Run COMMIT; to save the change.');
    END IF;
END;
/

-- ------------------------------------------------------------
-- 4. display_club_squad : manager and squad of a club
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE display_club_squad (
    p_club_id IN NUMBER
) AS
    v_club_name    CLUB.CLUB_NAME%TYPE;
    v_manager_name MANAGER.MANAGER_NAME%TYPE;
    v_count        NUMBER := 0;
BEGIN
    SELECT c.club_name, m.manager_name
      INTO v_club_name, v_manager_name
      FROM club c
      LEFT JOIN manager m ON m.club_id = c.club_id
     WHERE c.club_id = p_club_id;

    DBMS_OUTPUT.PUT_LINE('Club    : ' || v_club_name);
    DBMS_OUTPUT.PUT_LINE('Manager : ' || NVL(v_manager_name, 'Not Assigned'));
    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE(RPAD('ID', 7) || RPAD('PLAYER NAME', 27) ||
                         RPAD('POSITION', 12) || RPAD('NATIONALITY', 15) || 'BIRTH YEAR');
    DBMS_OUTPUT.PUT_LINE(RPAD('-', 70, '-'));

    FOR p IN (
        SELECT player_id, first_name, last_name, playing_position, nationality, birth_year
          FROM player
         WHERE club_id = p_club_id
         ORDER BY last_name, first_name
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            RPAD(TO_CHAR(p.player_id), 7) ||
            RPAD(SUBSTR(TRIM(NVL(p.first_name || ' ', '') || p.last_name), 1, 26), 27) ||
            RPAD(NVL(p.playing_position, '-'), 12) ||
            RPAD(SUBSTR(NVL(p.nationality, '-'), 1, 14), 15) ||
            NVL(TO_CHAR(p.birth_year), '-')
        );
        v_count := v_count + 1;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE(RPAD('-', 70, '-'));
    DBMS_OUTPUT.PUT_LINE('Total Players: ' || v_count);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Invalid Club ID: ' || p_club_id);
END;
/

-- ------------------------------------------------------------
-- 5. head_to_head : completed matches between two clubs
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE head_to_head (
    p_club1_id IN NUMBER,
    p_club2_id IN NUMBER
) AS
    v_name1   CLUB.CLUB_NAME%TYPE;
    v_name2   CLUB.CLUB_NAME%TYPE;
    v_matches NUMBER := 0;
    v_wins1   NUMBER := 0;
    v_wins2   NUMBER := 0;
    v_draws   NUMBER := 0;
    v_goals1  NUMBER := 0;
    v_goals2  NUMBER := 0;
BEGIN
    IF p_club1_id = p_club2_id THEN
        DBMS_OUTPUT.PUT_LINE('Please enter two different club IDs.');
        RETURN;
    END IF;

    SELECT club_name INTO v_name1 FROM club WHERE club_id = p_club1_id;
    SELECT club_name INTO v_name2 FROM club WHERE club_id = p_club2_id;

    DBMS_OUTPUT.PUT_LINE('========== HEAD-TO-HEAD ==========');
    DBMS_OUTPUT.PUT_LINE(v_name1 || ' vs ' || v_name2);
    DBMS_OUTPUT.PUT_LINE('----------------------------------');

    FOR m IN (
        SELECT match_id, match_date, home_club_id, away_club_id, home_goals, away_goals
          FROM matches
         WHERE status = 'PLAYED'
           AND home_goals IS NOT NULL AND away_goals IS NOT NULL
           AND ((home_club_id = p_club1_id AND away_club_id = p_club2_id)
             OR (home_club_id = p_club2_id AND away_club_id = p_club1_id))
         ORDER BY match_date, match_id
    ) LOOP
        v_matches := v_matches + 1;
        IF m.home_club_id = p_club1_id THEN
            v_goals1 := v_goals1 + m.home_goals;
            v_goals2 := v_goals2 + m.away_goals;
            IF m.home_goals > m.away_goals THEN
                v_wins1 := v_wins1 + 1;
            ELSIF m.home_goals < m.away_goals THEN
                v_wins2 := v_wins2 + 1;
            ELSE
                v_draws := v_draws + 1;
            END IF;
            DBMS_OUTPUT.PUT_LINE(TO_CHAR(m.match_date, 'DD-MON-YYYY') || '  ' ||
                v_name1 || ' ' || m.home_goals || ' - ' || m.away_goals || ' ' || v_name2);
        ELSE
            v_goals1 := v_goals1 + m.away_goals;
            v_goals2 := v_goals2 + m.home_goals;
            IF m.away_goals > m.home_goals THEN
                v_wins1 := v_wins1 + 1;
            ELSIF m.away_goals < m.home_goals THEN
                v_wins2 := v_wins2 + 1;
            ELSE
                v_draws := v_draws + 1;
            END IF;
            DBMS_OUTPUT.PUT_LINE(TO_CHAR(m.match_date, 'DD-MON-YYYY') || '  ' ||
                v_name2 || ' ' || m.home_goals || ' - ' || m.away_goals || ' ' || v_name1);
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('----------------------------------');
    DBMS_OUTPUT.PUT_LINE('Matches: ' || v_matches);
    DBMS_OUTPUT.PUT_LINE(v_name1 || ' wins: ' || v_wins1);
    DBMS_OUTPUT.PUT_LINE(v_name2 || ' wins: ' || v_wins2);
    DBMS_OUTPUT.PUT_LINE('Draws: ' || v_draws);
    DBMS_OUTPUT.PUT_LINE('Goals: ' || v_name1 || ' ' || v_goals1 || ' - ' || v_goals2 || ' ' || v_name2);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Invalid club ID. Check the club IDs and try again.');
END;
/

-- ------------------------------------------------------------
-- 6. display_upcoming_fixtures : scheduled matches for a club
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE display_upcoming_fixtures (
    p_club_id IN NUMBER
) AS
    v_club_name CLUB.CLUB_NAME%TYPE;
    v_count     NUMBER := 0;
BEGIN
    SELECT club_name INTO v_club_name FROM club WHERE club_id = p_club_id;

    DBMS_OUTPUT.PUT_LINE('================ UPCOMING FIXTURES ================');
    DBMS_OUTPUT.PUT_LINE('Club: ' || v_club_name);
    DBMS_OUTPUT.PUT_LINE(RPAD('MATCH ID', 10) || RPAD('DATE', 15) ||
                         RPAD('WEEK', 8) || 'FIXTURE');
    DBMS_OUTPUT.PUT_LINE(RPAD('-', 75, '-'));

    FOR m IN (
        SELECT ma.match_id, ma.match_date, ma.matchweek,
               h.club_name AS home_team, a.club_name AS away_team
          FROM matches ma
          JOIN club h ON h.club_id = ma.home_club_id
          JOIN club a ON a.club_id = ma.away_club_id
         WHERE (ma.home_club_id = p_club_id OR ma.away_club_id = p_club_id)
           AND ma.status = 'SCHEDULED'
         ORDER BY ma.match_date, ma.match_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(RPAD(TO_CHAR(m.match_id), 10) ||
            RPAD(TO_CHAR(m.match_date, 'DD-MON-YYYY'), 15) ||
            RPAD(TO_CHAR(m.matchweek), 8) || m.home_team || ' vs ' || m.away_team);
        v_count := v_count + 1;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE(RPAD('-', 75, '-'));
    DBMS_OUTPUT.PUT_LINE('Total Upcoming Fixtures: ' || v_count);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Invalid Club ID: ' || p_club_id);
END;
/

-- ------------------------------------------------------------
-- 7. display_club_form : last five completed matches + W/D/L summary
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE display_club_form (
    p_club_id IN NUMBER
) AS
    v_club_name club.club_name%TYPE;
    v_count     NUMBER := 0;
    v_wins      NUMBER := 0;
    v_draws     NUMBER := 0;
    v_losses    NUMBER := 0;
    v_gf        NUMBER := 0;
    v_ga        NUMBER := 0;
    v_points    NUMBER := 0;
    v_form      VARCHAR2(20) := '';
BEGIN
    SELECT club_name INTO v_club_name FROM club WHERE club_id = p_club_id;

    DBMS_OUTPUT.PUT_LINE('Recent Form: ' || v_club_name);
    DBMS_OUTPUT.PUT_LINE('DATE         VENUE  OPPONENT                   SCORE  RESULT');
    DBMS_OUTPUT.PUT_LINE(RPAD('-', 75, '-'));

    FOR r IN (
        SELECT *
          FROM (
            SELECT m.match_date,
                   CASE WHEN m.home_club_id = p_club_id THEN 'H' ELSE 'A' END venue,
                   CASE WHEN m.home_club_id = p_club_id THEN a.club_name ELSE h.club_name END opponent,
                   CASE WHEN m.home_club_id = p_club_id THEN m.home_goals ELSE m.away_goals END gf,
                   CASE WHEN m.home_club_id = p_club_id THEN m.away_goals ELSE m.home_goals END ga
              FROM matches m
              JOIN club h ON h.club_id = m.home_club_id
              JOIN club a ON a.club_id = m.away_club_id
             WHERE (m.home_club_id = p_club_id OR m.away_club_id = p_club_id)
               AND m.status = 'PLAYED'
               AND m.home_goals IS NOT NULL
               AND m.away_goals IS NOT NULL
             ORDER BY m.match_date DESC, m.match_id DESC
          )
         WHERE ROWNUM <= 5
         ORDER BY match_date DESC
    ) LOOP
        DECLARE
            v_result CHAR(1);
        BEGIN
            IF r.gf > r.ga THEN
                v_result := 'W';
                v_wins   := v_wins + 1;
                v_points := v_points + 3;
            ELSIF r.gf = r.ga THEN
                v_result := 'D';
                v_draws  := v_draws + 1;
                v_points := v_points + 1;
            ELSE
                v_result := 'L';
                v_losses := v_losses + 1;
            END IF;

            v_gf    := v_gf + r.gf;
            v_ga    := v_ga + r.ga;
            v_count := v_count + 1;
            v_form  := v_result || ' ' || v_form;

            DBMS_OUTPUT.PUT_LINE(
                RPAD(TO_CHAR(r.match_date, 'DD-MON-YYYY'), 13) ||
                RPAD(r.venue, 7) || RPAD(r.opponent, 27) ||
                RPAD(r.gf || '-' || r.ga, 7) || v_result
            );
        END;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(RPAD('-', 75, '-'));
    DBMS_OUTPUT.PUT_LINE('Matches shown: ' || v_count);
    DBMS_OUTPUT.PUT_LINE('Form (oldest to latest): ' || TRIM(v_form));
    DBMS_OUTPUT.PUT_LINE('W' || v_wins || ' D' || v_draws || ' L' || v_losses ||
                         ' | Goals ' || v_gf || '-' || v_ga ||
                         ' | Points ' || v_points);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Invalid Club ID: ' || p_club_id);
END;
/

-- ------------------------------------------------------------
-- Check that everything compiled (no output = no errors)
-- ------------------------------------------------------------
SHOW ERRORS PROCEDURE display_points_table
SHOW ERRORS PROCEDURE display_match_result
SHOW ERRORS PROCEDURE update_fixture
SHOW ERRORS PROCEDURE display_club_squad
SHOW ERRORS PROCEDURE head_to_head
SHOW ERRORS PROCEDURE display_upcoming_fixtures
SHOW ERRORS PROCEDURE display_club_form

SELECT object_name, status FROM user_objects
WHERE  object_type = 'PROCEDURE' ORDER BY object_name;

PROMPT All 7 procedures created. Try these (read-only):
PROMPT   EXEC display_points_table(2026);
PROMPT   EXEC display_match_result(1);
PROMPT   EXEC display_club_squad(16);
PROMPT   EXEC head_to_head(16, 1);
PROMPT   EXEC display_upcoming_fixtures(16);
PROMPT   EXEC display_club_form(9);
PROMPT This one CHANGES data, so only use it with a real result, then COMMIT:
PROMPT   EXEC update_fixture(match_id, home_goals, away_goals);
