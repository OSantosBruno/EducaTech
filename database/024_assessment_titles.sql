-- Nomes das avaliações do banco de questões (decisão do responsável): "Banco de questões — Parte N"
-- passa a "Avaliação N - AN". Só as 15 avaliações criadas pela 023 e só se o título não foi editado pela
-- equipe; questões, tentativas e notas não mudam. A trilha de auditoria registra cada alteração.
BEGIN;
SET LOCAL search_path = saai, public;

UPDATE assessments a
SET title = format('Avaliação %s - A%s', p.part, p.part)
FROM (VALUES ('1'), ('2'), ('3')) AS p(part)
WHERE a.id::text LIKE '40000000-0000-0000-0023-%'
  AND a.title = format('Banco de questões — Parte %s', p.part);

INSERT INTO schema_versions(version) VALUES (24);
COMMIT;
