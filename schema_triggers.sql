CREATE TABLE alunos (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

CREATE TABLE notas (
    id SERIAL PRIMARY KEY,
    aluno_id INT REFERENCES alunos(id),
    valor NUMERIC(4,2)
);

CREATE TABLE medias (
    aluno_id INT PRIMARY KEY REFERENCES alunos(id),
    media NUMERIC(4,2)
);

CREATE OR REPLACE FUNCTION atualizar_media()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE medias
    SET media = (
        SELECT AVG(valor)
        FROM notas
        WHERE aluno_id = NEW.aluno_id
    )
    WHERE aluno_id = NEW.aluno_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_atualizar_media
AFTER INSERT ON notas
FOR EACH ROW
EXECUTE FUNCTION atualizar_media();
