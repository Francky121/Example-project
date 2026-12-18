-- DATA CLEANING

SELECT*
FROM layoffs;

-- 1. Remove Duplicates if any
-- 2. Standardize the Data
-- 3. Look at the Null values or Blank values and see if we can populate that ( probably outliers)
-- 4. Remove Any Columns

-- We change create a fictionnal data so that we can manipulate safely
Create table layoffs_staging 
Like layoffs;

select*
from layoffs_staging;

insert layoffs_staging
select*
from layoffs;


-- 1. identifying duplicates

select*,
row_number() over(
partition by company, industry, total_laid_off, percentage_laid_off, `date`) as row_num
from layoffs_staging;

With duplicate_Cte as 
(
select*,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) as row_num
from layoffs_staging)
Select *
from duplicate_Cte
where row_num >1;

-- Double checking for Casper for example: 
select*
from layoffs_staging
where company = 'Casper'; 

-- Let delete Duplicates
CREATE Table `layoffs_staging2` (
`company` text, 
`location` text, 
`industry` text ,
`total_laid_off` int DEFAULT NULL,
`percentage_laid_off` text ,
`date` text ,
`stage` text ,
`country` text ,
`funds_raised_millions` int DEFAULT NULL,
`row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 collate=utf8mb4_0900_ai_ci;

select*
from layoffs_staging2;

insert into layoffs_staging2
select*,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) as row_num
from layoffs_staging
; 

select*
from layoffs_staging2
where row_num >1;

DELETE
from layoffs_staging2
where row_num >1;


select*
from layoffs_staging2;

-- 2. Standardizing data
-- check company
Select company, trim(company)
from layoffs_staging2;

Update layoffs_staging2
set company = trim(company); # recall that TRIM gets rid of the white space close to the names

-- check industry
Select distinct industry
from layoffs_staging2
order by 1;

Select*
From layoffs_staging2
where industry like 'Crypto%';

update layoffs_staging2
set industry = 'Crypto'
where industry like 'Crypto%';

-- check Location 

Select distinct location
from layoffs_staging2
order by 1;

select*
from layoffs_staging2;


-- check Country 

Select distinct country
from layoffs_staging2
order by 1;

Select*
From layoffs_staging2
where country like 'United States%';

Select distinct country, trim(trailing '.' from country)
from layoffs_staging2
order by 1;

update layoffs_staging2
set country = trim(trailing '.' from country)
where country like 'United States%';


-- Check date # because we want to work with time series data, so we must change dates from text to dates
select `date`,
str_to_date(`date`, '%m/%d/%Y') # the formating is important, lowercase and uppercase are different
from layoffs_staging2;


UPDATE layoffs_staging2
set `date` = str_to_date(`date`, '%m/%d/%Y');

select `date`
from layoffs_staging2;

alter table layoffs_staging2 # only do it on a staging table, we will alter a table
modify column `date` DATE;

select *
from layoffs_staging2;

-- 3. CHECK NULL VALUES
select *
from layoffs_staging2
WHERE total_laid_off is null 
and percentage_laid_off is null;

select *
from layoffs_staging2
WHERE industry is null 
or industry = '';

select *
from layoffs_staging2
WHERE company = 'Airbnb';

update layoffs_staging2
set industry = NULL
where industry = '';

Select t1.industry, t2.industry
from layoffs_staging2 t1
join layoffs_staging2 t2
	on t1.company=t2.company
    and t1.location = t2.location
where t1.industry is null 
and t2.industry is not null;

update layoffs_staging2 t1
join layoffs_staging2 t2
	on t1.company=t2.company
set t1.industry = t2.industry
where t1.industry is null 
and t2.industry is not null;

-- double check if everything is good

select *
from layoffs_staging2
WHERE industry is null 
or industry = ''; # Bally has a NULL


select *
from layoffs_staging2
WHERE company like 'Bally%'; # we will leave it for now because there is only one layoff


-- REMOVE BLANK ROWS OR COLUMNS
select *
from layoffs_staging2
WHERE total_laid_off is null 
and percentage_laid_off is null; # BECAUSE l believe that we will be using a lot of the total_laid_off ans percentage_laid_off, deleting the columns/values might be justify

DELETE
from layoffs_staging2
WHERE total_laid_off is null 
and percentage_laid_off is null; # deleting rows that will not be used

select*
from layoffs_staging2;

ALTER table layoffs_staging2
DROP COLUMN row_num; # different syntax for deleting column
