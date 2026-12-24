
-- QUESTION 1

SELECT industry,
       SUM(total_laid_off) AS total_despidos,
       COUNT(DISTINCT company) AS empresas_afectadas
FROM layoffs_staging2
WHERE industry IS NOT NULL AND industry <> ''
GROUP BY industry
ORDER BY total_despidos DESC;


-- QUESTION 2

SELECT 
    YEAR(`date`) AS año,
    MONTHNAME(`date`) AS mes,
    SUM(total_laid_off) AS total_despidos
FROM layoffs_staging2
WHERE `date` IS NOT NULL
GROUP BY YEAR(`date`), MONTH(`date`), MONTHNAME(`date`)
ORDER BY año, MONTH(`date`);

-- QUESTION 3

SELECT 
	country,
    SUM(total_laid_off) AS total_despidos
FROM layoffs_staging2
WHERE country IS NOT NULL
GROUP BY country;


-- QUESTION 4


SELECT company,
       MAX(CAST(NULLIF(funds_raised, '') AS DECIMAL(12,2))) AS capital_recaudado,
       SUM(total_laid_off) AS total_despidos
FROM layoffs_staging2
WHERE company <> ''
  AND total_laid_off <> ''
  AND funds_raised <> ''
GROUP BY company
ORDER BY capital_recaudado DESC;


-- question 5



SELECT
	stage,
    company,
    MAX(percentage_laid_off) AS porcentaje
FROM layoffs_staging2
WHERE stage <> 'Unknown'
	AND stage <> ''
  AND company <> ''
  AND percentage_laid_off IS NOT NULL
  AND percentage_laid_off <> ''
GROUP BY stage, company
ORDER BY porcentaje DESC;
