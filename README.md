# EPL Player Management System

Oracle SQL and PL/SQL database for the English Premier League 2026/27 season.
It stores clubs, managers, players and the 380-match schedule, with procedures
for the points table, results, squads, head-to-head records, fixtures and form.

## How to run
Connect as your schema user, then run the scripts in this order:

    @sql/epl_schema_and_data.sql
    @sql/epl_procedures.sql

## Procedures
display_points_table, display_match_result, update_fixture, display_club_squad,
head_to_head, display_upcoming_fixtures, display_club_form

Example: EXEC display_points_table(2026);
