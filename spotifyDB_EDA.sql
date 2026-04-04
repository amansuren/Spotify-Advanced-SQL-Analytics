-- ------------------------------
-- 1. Exploratory Data analysis 
-- ------------------------------
/*
EDA on staging data 
->Understand data quality
->Detect issues before modeling
*/

SELECT * from staging_music_data limit 50;

-- Null check
SELECT COUNT(*) FROM staging_music_data WHERE artist IS NULL;

-- Duplicate check 
SELECT artist, track , count(*) as occur
FROM staging_music_data
GROUP BY artist, track
HAVING COUNT(*) > 1;


-- Distribution check
SELECT MIN(duration_min), MAX(duration_min)
FROM staging_music_data;

-- Removing music which has zero playtime duration
SELECT * from staging_music_data
where duration_min = 0;
DELETE from staging_music_data
where duration_min = 0;

SELECT distinct channel from staging_music_data;
SELECT distinct most_played_on from staging_music_data;


