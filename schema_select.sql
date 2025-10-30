CREATE TABLE cursos (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    departamento VARCHAR(100)
);

CREATE TABLE alunos (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    idade INT,
    curso_id INT REFERENCES cursos(id)
);

CREATE TABLE matriculas (
    id SERIAL PRIMARY KEY,
    aluno_id INT REFERENCES alunos(id),
    semestre VARCHAR(10),
    nota NUMERIC(4,2)
);

INSERT INTO cursos (nome, departamento)
VALUES ('Sistemas para Internet', 'Tecnologia'),
       ('Engenharia', 'Exatas'),
       ('Design', 'Artes');

INSERT INTO alunos (nome, idade, curso_id)
VALUES ('João Silva', 21, 1),
       ('Maria Lima', 22, 1),
       ('Lucas Costa', 23, 2),
       ('Ana Souza', 20, 3),
       ('Pedro Santos', 24, 1);

INSERT INTO matriculas (aluno_id, semestre, nota)
VALUES 
    (1, '2025.1', 8.5),
    (1, '2025.2', 9.0),
    (2, '2025.1', 7.5),
    (3, '2025.1', 6.8),
    (4, '2025.1', 8.0),
    (5, '2025.2', 9.2);

WITH medias AS (
    SELECT aluno_id, AVG(nota) AS media
    FROM matriculas
    GROUP BY aluno_id
)
SELECT a.nome AS "Aluno",
       c.nome AS "Curso",
       m.media AS "Média",
       CASE 
           WHEN m.media >= 9 THEN 'Excelente'
           WHEN m.media >= 7 THEN 'Bom'
           ELSE 'Precisa melhorar'
       END AS "Desempenho"
FROM alunos a
JOIN cursos c ON a.curso_id = c.id
JOIN medias m ON m.aluno_id = a.id
WHERE m.media > 7
ORDER BY m.media DESC;
