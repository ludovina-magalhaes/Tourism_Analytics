SELECT
    a.aldeia_id,
    a.nome_aldeia,
    e.nome_entidade,
    r.nome_rede,
    t.nome_ert

FROM `{project_id}.core.aldeias` AS a

LEFT JOIN `{project_id}.core.entidades_gestoras` AS e
    ON a.entidade_id = e.entidade_id

LEFT JOIN `{project_id}.core.redes_aldeias` AS r
    ON a.rede_id = r.rede_id

LEFT JOIN `{project_id}.core.ert` AS t
    ON a.ert_id = t.ert_id

ORDER BY a.aldeia_id;