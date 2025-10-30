import psycopg2

conn = psycopg2.connect(
    dbname="teste_db",
    user="admin",
    password="admin",
    host="localhost",
    port="5432"
)
cur = conn.cursor()

# Inserindo dados iniciais
cur.execute("INSERT INTO alunos (nome) VALUES ('João');")
cur.execute("INSERT INTO medias (aluno_id, media) VALUES (1, 0);")

# Inserindo notas (isso deve acionar o gatilho!)
cur.execute("INSERT INTO notas (aluno_id, valor) VALUES (1, 8.5);")
cur.execute("INSERT INTO notas (aluno_id, valor) VALUES (1, 9.5);")

conn.commit()

# Verificando o resultado do gatilho
cur.execute("SELECT * FROM medias;")
print(cur.fetchall())

cur.close()
conn.close()
