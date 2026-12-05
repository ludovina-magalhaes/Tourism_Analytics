SELECT
    a.aldeia_id,
    a.nome_aldeia,
    f.nome_freguesia,
    c.nome_concelho,
    d.nome_distrito,
    n3.nome_nuts_iii,
    n2.nome_nuts_ii,
    ag.mapping_method,
    ag.source_url

FROM `{project_id}.core.aldeia_geografia` AS ag

LEFT JOIN `{project_id}.core.aldeias` AS a
    ON ag.aldeia_id = a.aldeia_id

LEFT JOIN `{project_id}.core.freguesias` AS f
    ON ag.freguesia_id = f.freguesia_id

LEFT JOIN `{project_id}.core.concelhos` AS c
    ON f.concelho_id = c.concelho_id

LEFT JOIN `{project_id}.core.distritos` AS d
    ON c.distrito_id = d.distrito_id

LEFT JOIN `{project_id}.core.nuts_iii` AS n3
    ON c.nuts_iii_id = n3.nuts_iii_id

LEFT JOIN `{project_id}.core.nuts_ii` AS n2
    ON n3.nuts_ii_id = n2.nuts_ii_id

ORDER BY
    a.aldeia_id,
    f.nome_freguesia;