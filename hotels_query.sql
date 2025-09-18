--1/إجمالي عدد الفنادق في الداتا
SELECT COUNT(*) AS total_hotels
FROM hotels_data
WHERE Type = 'hotel'
--2/أعلى 10 فنادق من حيث التقييم العام (Overall Rating)
SELECT TOP 10 Name, Overall_Rating
FROM hotels_data
WHERE Type = 'hotel'
ORDER BY Overall_Rating DESC;
--3/ اغلي 10 فنادق
SELECT TOP 10
    Name,
    MAX(CAST(Rate_per_Night_Lowest AS BIGINT)) AS Max_Rate
FROM hotels_data
WHERE Type = 'hotel'
  AND ISNUMERIC(Rate_per_Night_Lowest) = 1
GROUP BY Name
ORDER BY Max_Rate DESC;
--4/ارخص 10 فنادق
SELECT TOP 10
    Name,
    MIN(CAST(Rate_per_Night_Lowest AS BIGINT)) AS Min_Rate
FROM hotels_data
WHERE Type = 'hotel'
  AND ISNUMERIC(Rate_per_Night_Lowest) = 1
GROUP BY Name
ORDER BY Min_Rate ASC;
--5/اكتر 10 فنادق عندها ريفيو
SELECT TOP 10
    Name,
    Type,
    MAX(Reviews) AS Total_Reviews,
    MAX(Overall_Rating) AS Overall_Rating,
    MAX(Rate_per_Night_Lowest) AS Sample_Rate
FROM hotels_data
WHERE Type = 'hotel'
GROUP BY Name, Type
ORDER BY Total_Reviews DESC;
--6/اغلي عشر فنادق فالقاهره
SELECT TOP 10
    Name,
    MAX(CAST(Rate_per_Night_Lowest AS BIGINT)) AS Max_Rate,
    MAX(Overall_Rating) AS Overall_Rating,
    MAX(Reviews) AS Reviews
FROM hotels_data
WHERE Nearby_Places LIKE '%Cairo%'
GROUP BY Name
ORDER BY Max_Rate DESC;
--7/ارخص عشر فنادق في القاهره
SELECT TOP 10
    Name,
    MIN(CAST(NULLIF(LTRIM(RTRIM(Rate_per_Night_Lowest)), '') AS BIGINT)) AS Min_Rate,
    MAX(Overall_Rating) AS Overall_Rating,
    MAX(Reviews) AS Reviews
FROM hotels_data
WHERE Type = 'hotel'
  AND ISNUMERIC(Rate_per_Night_Lowest) = 1
GROUP BY Name
ORDER BY Min_Rate ASC;
--8/اكتر 10 فنادق عندهم ريفيو بوستيف
SELECT TOP 10
    Name,
    SUM(CASE WHEN value LIKE '%Positive:%'
             THEN TRY_CAST(LTRIM(RTRIM(SUBSTRING(value, CHARINDEX(':', value) + 1, LEN(value)))) AS INT)
             ELSE 0 END) AS Total_Positive
FROM hotels_data
CROSS APPLY STRING_SPLIT(Reviews_Breakdown, ',')
WHERE Type = 'hotel'
  AND value LIKE '%Positive:%'
GROUP BY Name
ORDER BY Total_Positive DESC;
--9/اكتر 10 غنادق عندها نيجاتف ريفيو
SELECT TOP 10
    Name,
    SUM(CASE WHEN value LIKE '%Negative:%'
             THEN TRY_CAST(LTRIM(RTRIM(SUBSTRING(value, CHARINDEX(':', value) + 1, LEN(value)))) AS INT)
             ELSE 0 END) AS Total_Negative
FROM hotels_data
CROSS APPLY STRING_SPLIT(Reviews_Breakdown, ',')
WHERE Type = 'hotel'
  AND value LIKE '%Negative:%'
GROUP BY Name
ORDER BY Total_Negative DESC;
--10/الفنادق اللي سعر الليلة فيها أكبر من المتوسط العام
SELECT 
    Name,
    Rate_per_Night_Lowest
FROM hotels_data
WHERE Type = 'hotel'
  AND Rate_per_Night_Lowest IS NOT NULL
  AND Rate_per_Night_Lowest > (
        SELECT AVG(Rate_per_Night_Lowest * 1.0)
        FROM hotels_data
        WHERE Type = 'hotel'
          AND Rate_per_Night_Lowest IS NOT NULL
    )
ORDER BY Rate_per_Night_Lowest DESC;
--11/أكثر 10 فنادق عندها "Amenities" مذكورة
SELECT TOP 10
    Name,
    COUNT(value) AS Amenities_Count
FROM hotels_data
CROSS APPLY STRING_SPLIT(Amenities, ',')
WHERE Type = 'hotel'
  AND Amenities IS NOT NULL
GROUP BY Name
ORDER BY Amenities_Count DESC;
--12/"عدد الفنادق اللي توقيت الدخول أو الخروج فيها مش متحدد."
SELECT COUNT(*) AS Hotels_Missing_CheckTimes
FROM hotels_data
WHERE Type = 'hotel'
  AND (
        Check_In_Time IS NULL OR Check_In_Time = '' OR Check_In_Time = 'NaT'
        OR Check_Out_Time IS NULL OR Check_Out_Time = '' OR Check_Out_Time = 'NaT'
      );
--13/(تصنيف الفنادق حسب السعر (رخيص / متوسط / فاخر)

SELECT 
    CASE 
        WHEN Rate_per_Night_Lowest < 1000 THEN 'Cheap'
        WHEN Rate_per_Night_Lowest BETWEEN 1000 AND 3000 THEN 'Medium'
        ELSE 'Luxury'
    END AS price_category,
    COUNT(*) AS total_hotels
FROM hotels_data
WHERE Rate_per_Night_Lowest IS NOT NULL
GROUP BY 
    CASE 
        WHEN Rate_per_Night_Lowest < 1000 THEN 'Cheap'
        WHEN Rate_per_Night_Lowest BETWEEN 1000 AND 3000 THEN 'Medium'
        ELSE 'Luxury'
    END;





