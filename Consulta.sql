USE MonedasExamen4;
GO

WITH
PaisPorMoneda AS (
    SELECT 
        m.Id AS IdMoneda,
        COUNT(p.Id) AS TotalPaises
    FROM Moneda m
    LEFT JOIN Pais p ON p.IdMoneda = m.Id
    GROUP BY m.Id
),
UltimoCambio AS (
    SELECT 
        IdMoneda,
        MAX(Fecha) AS UltimaFecha
    FROM CambioMoneda
    GROUP BY IdMoneda
),
ValorUltimoCambio AS (
    SELECT 
        c.IdMoneda,
        c.Cambio AS UltimoCambio
    FROM CambioMoneda c
    INNER JOIN UltimoCambio u
        ON u.IdMoneda = c.IdMoneda
       AND u.UltimaFecha = c.Fecha
),
Promedio30Dias AS (
    SELECT 
        IdMoneda,
        AVG(Cambio) AS Promedio30Dias
    FROM CambioMoneda
    WHERE Fecha >= DATEADD(DAY, -30, GETDATE())
    GROUP BY IdMoneda
),
Volatilidad AS (
    SELECT
        IdMoneda,
        STDEV(Cambio) AS DesvStd,
        CASE 
            WHEN STDEV(Cambio) IS NULL THEN 'Estable'
            WHEN STDEV(Cambio) < 0.05 THEN 'Estable'
            WHEN STDEV(Cambio) < 0.15 THEN 'Media'
            ELSE 'Alta'
        END AS Volatilidad
    FROM CambioMoneda
    GROUP BY IdMoneda
)

SELECT
    m.Id,
    m.Moneda,
    m.Sigla,
    ISNULL(ppm.TotalPaises, 0) AS TotalPaises,
    uc.UltimaFecha,
    vuc.UltimoCambio,
    p30.Promedio30Dias,
    vol.Volatilidad,
    RANK() OVER (ORDER BY ppm.TotalPaises DESC) AS RankingUso
FROM Moneda m
LEFT JOIN PaisPorMoneda ppm ON ppm.IdMoneda = m.Id
LEFT JOIN UltimoCambio uc ON uc.IdMoneda = m.Id
LEFT JOIN ValorUltimoCambio vuc ON vuc.IdMoneda = m.Id
LEFT JOIN Promedio30Dias p30 ON p30.IdMoneda = m.Id
LEFT JOIN Volatilidad vol ON vol.IdMoneda = m.Id
ORDER BY ppm.TotalPaises DESC, m.Moneda;