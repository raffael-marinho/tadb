-- ===============================================
-- Otimização de Consultas no PostgreSQL
-- Foco: boas práticas, análise de desempenho, exemplos de consultas ruins e melhorias
-- ===============================================

-- ===============================================
-- 1) Índices
-- Índices aceleram buscas e joins. Sempre analise quais colunas são filtradas e usadas em ORDER BY.
-- ===============================================

-- Índice simples
CREATE INDEX IF NOT EXISTS idx_alunos_nome ON alunos (nome);

-- Índice para busca case-insensitive (função lower)
CREATE INDEX IF NOT EXISTS idx_alunos_nome_lower ON alunos (lower(nome));

-- Índice composto para consultas filtrando por curso e idade
CREATE INDEX IF NOT EXISTS idx_alunos_curso_id_idade ON alunos (curso_id, idade);

-- Índice GIN para busca textual (full-text search)
CREATE INDEX IF NOT EXISTS idx_cursos_nome_gin ON cursos USING gin (to_tsvector('portuguese', nome));

-- Índice BRIN, útil para grandes tabelas quando os dados têm ordem física próxima
CREATE INDEX IF NOT EXISTS brin_matriculas_id ON matriculas USING brin (aluno_id);

-- ===============================================
-- 2) Exemplo de consulta RUIM
-- Consulta sem índices e agregação direta em tabela grande
-- ===============================================
EXPLAIN (ANALYZE, BUFFERS)
SELECT a.nome, c.nome, AVG(m.nota) AS media
FROM alunos a
JOIN cursos c ON a.curso_id = c.id
JOIN matriculas m ON m.aluno_id = a.id
WHERE m.nota > 7
GROUP BY a.nome, c.nome
ORDER BY media DESC;

-- Observações:
-- - Scan completo de matriculas (seq scan)
-- - Demorado se tabela grande
-- - Uso de AVG na tabela bruta

-- ===============================================
-- 3) Consulta MELHORADA usando CTE + materialized view
-- Pré-cálculo de médias em uma view materializada
-- ===============================================
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_medias_aluno AS
SELECT aluno_id, AVG(nota) AS media
FROM matriculas
GROUP BY aluno_id;

-- Índice na materialized view
CREATE INDEX IF NOT EXISTS idx_mv_medias_aluno_media ON mv_medias_aluno (media);

-- Consulta usando a view materializada (muito mais rápida)
EXPLAIN (ANALYZE, BUFFERS)
SELECT a.nome, c.nome, m.media
FROM alunos a
JOIN cursos c ON a.curso_id = c.id
JOIN mv_medias_aluno m ON m.aluno_id = a.id
WHERE m.media > 7
ORDER BY m.media DESC;

-- Observações:
-- - Scan na view materializada (muito menor)
-- - AVG já pré-calculado
-- - Evita cálculos repetidos em cada execução

-- ===============================================
-- 4) Particionamento de tabelas (para tabelas muito grandes)
-- ===============================================
-- Renomear tabela original
ALTER TABLE matriculas RENAME TO matriculas_old;

-- Criar tabela particionada
CREATE TABLE matriculas (
  id SERIAL PRIMARY KEY,
  aluno_id INT REFERENCES alunos(id),
  semestre TEXT,
  nota NUMERIC(4,2)
) PARTITION BY LIST (semestre);

-- Criar partições
CREATE TABLE matriculas_2025_1 PARTITION OF matriculas FOR VALUES IN ('2025.1');
CREATE TABLE matriculas_2025_2 PARTITION OF matriculas FOR VALUES IN ('2025.2');

-- Migrar dados
INSERT INTO matriculas (aluno_id, semestre, nota)
SELECT aluno_id, semestre, nota FROM matriculas_old;

-- Atualizar estatísticas após bulk load
VACUUM (VERBOSE, ANALYZE) matriculas;
ANALYZE alunos;

-- ===============================================
-- 5) Ajustes temporários para sessões pesadas
-- work_mem define memória para ordenação/joins em memória
-- ===============================================
SET LOCAL work_mem = '64MB';

-- ===============================================
-- 6) Habilitar extensão para monitoramento de queries
-- ===============================================
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

-- Consultar queries mais custosas
SELECT query, calls, total_time, mean_time
FROM pg_stat_statements
ORDER BY total_time DESC
LIMIT 20;

-- ===============================================
-- Resumo de boas práticas mostradas:
-- 1. Use índices nas colunas de filtro e join.
-- 2. Use índices GIN para texto e BRIN para grandes tabelas ordenadas.
-- 3. Pré-calcule agregações em materialized views quando aceitável resultado não em tempo real.
-- 4. Particione tabelas muito grandes para reduzir scan de dados irrelevantes.
-- 5. Ajuste work_mem e analise planos com EXPLAIN (ANALYZE, BUFFERS).
-- 6. Monitore queries custosas com pg_stat_statements.
-- ===============================================
