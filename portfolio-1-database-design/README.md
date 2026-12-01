# Portfolio 1: Database Design and Modelling

## What's in this folder
- Afuwape_Idris_CaseStudy.md: the TunMerce case study (requirements analysis)
- Afuwape_Idris_ERD.drawio.png: ER diagram (conceptual design)
- Afuwape_Idris_DataDictionary.md: tables, columns and relationships
- Afuwape_Idris_Schema.sql: MySQL script that creates all 13 tables (logical design)
- Afuwape_Idris_Normalisation.md: normalisation from unnormalised data to 3NF/BCNF
- Afuwape_Idris_schema.png: screenshot showing the tables created
- test/ - Contains screenshots of all test results of schema violations

## How it was implemented
The implementation was done with Sequel Ace, Sequel Ace is a mysql application. 
The mysql version used was 8.4.6, I got the exact version by running 

```sql 
SELECT VERSION();
```

## How it was tested
I tested quite a number of constraints especially the checks for negative price values, unique constraints and enum values for the user types. I have also attached the test result screenshots in the tests folder
