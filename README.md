<img width="1983" height="793" alt="Panoramico GitHub" src="https://github.com/user-attachments/assets/d26d80ab-5163-441f-bdb4-0d83c2e34dff" />

# Tech Layoffs Analysis 2020–2026

## 1. Project Overview

This project analyzes global tech layoffs reported between 2020 and 2026 to understand how workforce reductions varied across companies, industries, countries and time periods. It uses **MySQL** for cleaning and analysis and **Power BI** for visualization.

---

## 2. Business Problem

Organizations need to understand how layoffs have evolved across industries and markets in order to benchmark companies and support HR strategic planning. This project answers five questions:

1. Which industries had the most layoffs, and how many companies were affected in each?
2. How did layoffs evolve by year and month, and when did they peak?
3. Which countries had the most layoffs?
4. Is there a relationship between the funds a company raised and the number of people it laid off?
5. Which companies laid off the highest percentage of their staff, and what funding stage were they in?

---

## 3. Dataset

Source: [Layoffs dataset on Kaggle](https://www.kaggle.com/datasets/swaptr/layoffs-2022)

| Column | Description |
|---|---|
| `company` | Company that carried out the layoffs |
| `location` | City or area of the office |
| `industry` | Company sector |
| `total_laid_off` | Number of employees laid off in that report |
| `percentage_laid_off` | Share of the workforce laid off (0.15 = 15%) |
| `date` | Date the layoff was reported |
| `stage` | Funding stage (Seed, Series A, Post-IPO, etc.) |
| `country` | Country where the layoff took place |
| `funds_raised` | Total capital raised, in millions of USD |

---

## 4. Data Cleaning

Duplicates were removed, company names trimmed and dates converted to `DATE`. Rows with neither a layoff count nor a percentage were deleted because their magnitude cannot be measured.

```sql
-- 1. Staging table (keeps the raw data untouched)
CREATE TABLE layoffs_staging LIKE layoffs;
INSERT INTO layoffs_staging SELECT * FROM layoffs;

-- 2. Second staging table with a row number to find duplicates
CREATE TABLE layoffs_staging2 (
  company TEXT, location TEXT, total_laid_off TEXT, `date` TEXT,
  percentage_laid_off TEXT, industry TEXT, stage TEXT,
  funds_raised TEXT, country TEXT, row_num INT
);

INSERT INTO layoffs_staging2
SELECT *, ROW_NUMBER() OVER (
  PARTITION BY company, location, total_laid_off, `date`,
  percentage_laid_off, industry, stage, funds_raised, country
) AS row_num
FROM layoffs_staging;

DELETE FROM layoffs_staging2 WHERE row_num > 1;

-- 3. Standardize text and dates
UPDATE layoffs_staging2 SET company = TRIM(company);

UPDATE layoffs_staging2 SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');
ALTER TABLE layoffs_staging2 MODIFY COLUMN `date` DATE;

-- 4. Remove rows with neither a layoff count nor a percentage
DELETE FROM layoffs_staging2
WHERE total_laid_off = '' AND percentage_laid_off = '';

ALTER TABLE layoffs_staging2 DROP COLUMN row_num;
```

---

## 5. Exploratory Data Analysis

### Which industries had the most layoffs, and how many companies were affected in each?

```sql
SELECT industry,
       SUM(total_laid_off) AS total_layoffs,
       COUNT(DISTINCT company) AS companies_affected
FROM layoffs_staging2
WHERE industry IS NOT NULL AND industry <> ''
GROUP BY industry
ORDER BY total_layoffs DESC;
```

| Industry | Total layoffs | Companies affected |
|---|---|---|
| Other | 117,095 | 174 |
| Retail | 110,158 | 208 |
| Hardware | 107,032 | 39 |
| Consumer | 100,625 | 153 |
| Finance | 69,531 | 337 |

Excluding the catch-all category *Other* (117,095 layoffs, 174 companies), **Retail** had the most layoffs, followed by Hardware and Consumer. **Finance** had the most companies affected (337). Hardware stands out: a high total concentrated in only 39 companies.

### How did layoffs evolve by year and month, and when did they peak?

```sql
-- By year
SELECT YEAR(`date`) AS year, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE `date` IS NOT NULL
GROUP BY YEAR(`date`)
ORDER BY year;

-- Peak months
SELECT YEAR(`date`) AS year, MONTHNAME(`date`) AS month,
       SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE `date` IS NOT NULL
GROUP BY YEAR(`date`), MONTH(`date`), MONTHNAME(`date`)
ORDER BY total_layoffs DESC;
```

| Month | Total layoffs |
|---|---|
| January 2023 | 89,709 |
| November 2022 | 53,594 |
| February 2023 | 40,002 |
| March 2023 | 37,963 |
| January 2024 | 34,137 |

The highest peak was **January 2023**. The four largest months fall between November 2022 and March 2023.

### Which countries had the most layoffs?

```sql
SELECT country, SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE country IS NOT NULL AND country <> ''
GROUP BY country
ORDER BY total_layoffs DESC;
```

| Country | Total layoffs |
|---|---|
| United States | 669,839 |
| India | 69,939 |
| Germany | 32,343 |
| United Kingdom | 23,944 |
| Netherlands | 22,375 |

The **United States** leads by a wide margin, with about 71% of all reported layoffs, followed by India and Germany.

### Is there a relationship between the funds a company raised and the number of people it laid off?

```sql
SELECT company,
       MAX(CAST(NULLIF(funds_raised, '') AS DECIMAL(12,2))) AS funds_raised_musd,
       SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging2
WHERE company <> ''
  AND total_laid_off <> ''
  AND funds_raised <> ''
GROUP BY company
ORDER BY funds_raised_musd DESC;
```

The scatter plot (logarithmic scale on both axes) shows a **positive relationship**: companies that raised more money tend to report more layoffs. The spread is wide, so funding alone does not explain the size of a layoff, and this does not imply causation.

### Which companies laid off the highest percentage of their staff, and what funding stage were they in?

```sql
SELECT stage, company, MAX(percentage_laid_off) AS percentage
FROM layoffs_staging2
WHERE stage NOT IN ('', 'Unknown')
  AND company <> ''
  AND percentage_laid_off <> ''
GROUP BY stage, company
ORDER BY percentage DESC;
```

Several companies laid off **100%** of their staff, meaning their whole workforce. Examples include Dark, Pesto and Satvacart (all Seed stage), but the list also includes later stages such as Series C and Post-IPO.

---

## 6. Dashboard

The dashboard summarizes **946K layoffs** across **2,620 companies**, with a year filter.

<img width="971" height="536" alt="image" src="https://github.com/user-attachments/assets/2bf1e1ba-43cf-4184-935e-ae771dd95707" />

---

## 7. Recommendations

- Track layoffs by industry every month to spot sharp increases early and adjust hiring plans.
- Benchmark using both total layoffs and number of companies, since a few large companies can drive an industry’s total.
- Analyze the United States separately so it does not hide patterns in other markets.
- Do not treat a well-funded company as a guarantee of job stability.

---

## 8. Conclusion

Tech layoffs varied considerably across industries, countries and periods between 2020 and 2026, with the sharpest peak around the start of 2023. Combining SQL and Power BI made it possible to clean, analyze and visualize the data in a structured way that can support HR benchmarking and planning.



