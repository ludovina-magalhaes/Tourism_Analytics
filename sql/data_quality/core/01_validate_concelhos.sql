SELECT
    c.nome_concelho,
    d.nome_distrito,
    n3.nome_nuts_iii,
    n2.nome_nuts_ii

FROM `{project_id}.core.concelhos` AS c

LEFT JOIN `{project_id}.core.distritos` AS d
    ON c.distrito_id = d.distrito_id

LEFT JOIN `{project_id}.core.nuts_iii` AS n3
    ON c.nuts_iii_id = n3.nuts_iii_id

LEFT JOIN `{project_id}.core.nuts_ii` AS n2
    ON n3.nuts_ii_id = n2.nuts_ii_id

ORDER BY c.nome_concelho;