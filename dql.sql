SELECT
    EXTRACT(YEAR  FROM a.data_entrega)::int  AS ano,
    EXTRACT(MONTH FROM a.data_entrega)::int  AS mes,
    e.nome                                   AS especie,
    COUNT(*)                                 AS quantidade_adocoes
FROM adocao AS a
JOIN animal  AS an ON an.id_animal  = a.id_animal
JOIN especie AS e  ON e.id_especie  = an.id_especie
WHERE a.status      = 'Concluída'
  AND a.data_entrega IS NOT NULL
GROUP BY
    EXTRACT(YEAR  FROM a.data_entrega),
    EXTRACT(MONTH FROM a.data_entrega),
    e.nome
ORDER BY
    ano,
    mes,
    especie;

SELECT
    EXTRACT(YEAR  FROM sc.data_solicitacao)::int AS ano,
    EXTRACT(MONTH FROM sc.data_solicitacao)::int AS mes,
    e.nome                                       AS especie,
    sc.status                                    AS status_solicitacao,
    COUNT(*)                                     AS quantidade_solicitacoes
FROM solicitacao_castracao AS sc
JOIN especie AS e ON e.id_especie = sc.id_especie
WHERE sc.data_solicitacao IS NOT NULL
GROUP BY
    EXTRACT(YEAR  FROM sc.data_solicitacao),
    EXTRACT(MONTH FROM sc.data_solicitacao),
    e.nome,
    sc.status
ORDER BY
    ano,
    mes,
    especie,
    status_solicitacao;

WITH adocoes_por_mes AS (
    SELECT
        e.nome                                  AS especie,
        DATE_TRUNC('month', a.data_entrega)     AS mes_ref,
        COUNT(*)                                AS total_no_mes
    FROM adocao  AS a
    JOIN animal  AS an ON an.id_animal = a.id_animal
    JOIN especie AS e  ON e.id_especie = an.id_especie
    WHERE a.status      = 'Concluída'
      AND a.data_entrega IS NOT NULL
    GROUP BY
        e.nome,
        DATE_TRUNC('month', a.data_entrega)
)
SELECT
    especie,
    ROUND(AVG(total_no_mes), 2) AS media_mensal_adocoes,
    SUM(total_no_mes)           AS total_adocoes,
    COUNT(*)                    AS meses_analisados
FROM adocoes_por_mes
GROUP BY especie
ORDER BY especie;

SELECT
    'endereco'             AS tabela, COUNT(*) AS total FROM endereco
UNION ALL SELECT 'cidadao',              COUNT(*) FROM cidadao
UNION ALL SELECT 'funcionario',          COUNT(*) FROM funcionario
UNION ALL SELECT 'especie',              COUNT(*) FROM especie
UNION ALL SELECT 'animal',               COUNT(*) FROM animal
UNION ALL SELECT 'solicitacao_resgate',  COUNT(*) FROM solicitacao_resgate
UNION ALL SELECT 'denuncia',             COUNT(*) FROM denuncia
UNION ALL SELECT 'solicitacao_castracao',COUNT(*) FROM solicitacao_castracao
UNION ALL SELECT 'adocao',               COUNT(*) FROM adocao
UNION ALL SELECT 'historico_status',     COUNT(*) FROM historico_status
UNION ALL SELECT 'atendimento',          COUNT(*) FROM atendimento
ORDER BY tabela;
