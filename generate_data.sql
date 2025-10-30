-- generate_data.sql (exemplo simples)
-- criar muitos alunos
INSERT INTO alunos (nome, idade, curso_id)
SELECT 'Aluno ' || gs, (20 + (gs % 10)), (1 + (gs % 3))
FROM generate_series(1,100000) AS gs;

-- criar matrículas para cada aluno (2 por aluno)
INSERT INTO matriculas (aluno_id, semestre, nota)
SELECT a.id, '2025.1', (5 + random()*5)::numeric(4,2)
FROM alunos a
WHERE a.id > 5;  -- mantém alguns registros pequenos originais
