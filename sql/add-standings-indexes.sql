/*
  Add indexes for setting scores and rebuilding standings

  Problem
    Setting a game's score runs SetGameExtras, then SetStandings for the
    game's week and every later week in the season (each week includes
    season-to-date totals). Every table has only its primary key, so:
    - SetWeeklyStanding / SetOverallStanding count each player's weekly wins
      with a subquery per player on WeekStanding, which has no index on
      PlayerId, so each one scans the table (about 70% of the reads);
    - Pick is clustered on (PlayerId, GameID), so finding the picks for a
      game or week scans all of Pick;
    - Game has no index on WeekID, and Week none on SeasonID.

    Measured on a copy of the database, rebuilding the 2022 season (21 weeks,
    55 players): 88 s and 24.0M logical reads before; 48 s and 6.6M reads
    with these indexes (one week: about 4 s / 1.2M reads -> 2.4 s / 0.4M).
    The rebuilt WeekStanding and SeasonStanding rows were identical.

  Change
    Adds four nonclustered indexes. No procedure, table or data changes.
    Safe to run more than once (each index is skipped if it exists).

  Apply
    Run this script against the sfl database, outside a busy time: each
    index build briefly locks its table (they are small; seconds each).
*/

if not exists (select 1 from sys.indexes where name = 'IX_WeekStanding_PlayerId_League' and object_id = object_id('dbo.WeekStanding'))
  create nonclustered index IX_WeekStanding_PlayerId_League on dbo.WeekStanding (PlayerId, League)
    include (WeekID, TotalGames, Ranking, GamesBehind, GOW);

if not exists (select 1 from sys.indexes where name = 'IX_Pick_GameID' and object_id = object_id('dbo.Pick'))
  create nonclustered index IX_Pick_GameID on dbo.Pick (GameID)
    include (Pick, GOW);

if not exists (select 1 from sys.indexes where name = 'IX_Game_WeekID' and object_id = object_id('dbo.Game'))
  create nonclustered index IX_Game_WeekID on dbo.Game (WeekID)
    include (Official, WinnerID, FavoriteID, UnderdogID, QualityPoints, DifficultyPoints);

if not exists (select 1 from sys.indexes where name = 'IX_Week_SeasonID_Sort' and object_id = object_id('dbo.Week'))
  create nonclustered index IX_Week_SeasonID_Sort on dbo.Week (SeasonID, Sort);
