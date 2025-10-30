import os
import psycopg2

DB_HOST = os.getenv("DB_HOST", "localhost")
DB_NAME = os.getenv("DB_NAME", "teste_db")
DB_USER = os.getenv("DB_USER", "admin")
DB_PASS = os.getenv("DB_PASS", "admin")
DB_PORT = os.getenv("DB_PORT", "5432")

conn = psycopg2.connect(
    dbname=DB_NAME,
    user=DB_USER,
    password=DB_PASS,
    host=DB_HOST,
    port=DB_PORT
)
cur = conn.cursor()

try:
    aluno_nome = 'João'

    # 1) procurar aluno pelo nome; se não existir, inserir e pegar o id
    cur.execute("SELECT id FROM alunos WHERE nome = %s;", (aluno_nome,))
    row = cur.fetchone()
    if row:
        aluno_id = row[0]
        print(f'Aluno encontrado: id = {aluno_id}')
    else:
        cur.execute("INSERT INTO alunos (nome) VALUES (%s) RETURNING id;", (aluno_nome,))
        aluno_id = cur.fetchone()[0]
        print(f'Aluno inserido: id = {aluno_id}')

    # 2) garantir que exista uma linha em medias para esse aluno (upsert)
    cur.execute("""
        INSERT INTO medias (aluno_id, media)
        VALUES (%s, %s)
        ON CONFLICT (aluno_id) DO UPDATE
        SET media = EXCLUDED.media;
    """, (aluno_id, 0))

    # 3) inserir notas (estas acionarão o trigger)
    cur.execute("INSERT INTO notas (aluno_id, valor) VALUES (%s, %s);", (aluno_id, 8.5))
    cur.execute("INSERT INTO notas (aluno_id, valor) VALUES (%s, %s);", (aluno_id, 9.5))

    conn.commit()

    # 4) mostrar resultados
    print("\nALUNOS:")
    cur.execute("SELECT * FROM alunos;")
    for r in cur.fetchall():
        print(r)

    print("\nNOTAS:")
    cur.execute("SELECT * FROM notas;")
    for r in cur.fetchall():
        print(r)

    print("\nMEDIAS:")
    cur.execute("SELECT * FROM medias;")
    for r in cur.fetchall():
        print(r)

except Exception as e:
    conn.rollback()
    print("Erro:", e)
finally:
    cur.close()
    conn.close()
PY