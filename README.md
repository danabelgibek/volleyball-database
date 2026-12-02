# Volleyball Competition Database

Relational database for managing international volleyball competitions: tournaments, venues, teams, coaches, players, referees, matches, set scores and sponsorships. The schema is normalized to **3NF**.

**DBMS:** PostgreSQL

## Schema

12 tables:

| Table | Description |
|---|---|
| `Tournament` | Competitions (name, city, dates, age and gender category) |
| `Venue` | Arenas with address and capacity |
| `Referee` | Referees, certification level, experience |
| `Coach` | Head coaches (one coach per team) |
| `Sponsor` | Sponsor companies and their industry |
| `Position` | Lookup table of player positions |
| `Team` | National/club teams, each linked to a unique coach |
| `Player` | Players with team, position and jersey number |
| `Match` | Matches: tournament, venue, referee, round, status |
| `MatchTeam` | Match participants (HOME / AWAY), sets won, result |
| `SetResult` | Per-set scores of each match |
| `TournamentSponsor` | Many-to-many: sponsors ↔ tournaments with amount |

ER diagram: [`ERD.pdf`](ERD.pdf)
Normalization analysis (1NF → 3NF): [`3NF_Normalization.pdf`](3NF_Normalization.pdf)

## Project structure

```
volleyball-database/
├── 01_create_tables.sql    # schema: tables, PK/FK, CHECK and UNIQUE constraints
├── 02_insert_data.sql      # sample data (100 rows per table, 20 in Position)
├── 03_queries.sql          # 30 queries: JOINs, aggregation, subqueries
├── ERD.pdf                 # ER diagram
└── 3NF_Normalization.pdf   # normalization analysis
```

## How to run

```bash
createdb volleyball
psql -d volleyball -f 01_create_tables.sql
psql -d volleyball -f 02_insert_data.sql
psql -d volleyball -f 03_queries.sql
```

Scripts must run in this order (data depends on the schema, queries depend on the data).

## Queries

`03_queries.sql` contains 30 queries grouped by type:

- **JOIN** (1–7): rosters, matches with venues and referees, sponsorships
- **Aggregation** (8–15): average points, sets per match, players per team
- **Subqueries** (16–22): correlated and nested subqueries
- **JOIN + aggregation** (23–30): funding per industry, sets won per team, and more

## Team

This was a team project. **My role (Belgibek Dana): designing the relational schema (ER diagram) and normalizing it from 1NF to 3NF.**
