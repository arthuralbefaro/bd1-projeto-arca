INSERT INTO especie (nome, descricao) VALUES
    ('Cão',  'Canis lupus familiaris'),
    ('Gato', 'Felis catus')
ON CONFLICT (nome) DO NOTHING;

INSERT INTO endereco (logradouro, numero, bairro, cidade, estado, cep, latitude, longitude, criado_em)
SELECT
    (ARRAY[
        'Rua das Acácias','Avenida Central','Rua dos Ipês','Travessa São João','Alameda dos Anjos',
        'Rua Santa Rita','Avenida Brasil','Rua Guarapari','Rua Colatina','Rua Domingos Martins',
        'Avenida Serafim Derenzi','Rua Anchieta','Rua Pedro Palácios','Avenida Marechal Campos',
        'Rua Cachoeiro de Itapemirim','Rua Aracruz','Avenida Norte','Rua Linhares',
        'Rua Alfredo Chaves','Travessa das Palmeiras'
    ])[((i - 1) % 20) + 1],
    ((i % 999) + 1)::text,
    (ARRAY[
        'Jacaraípe','Carapina','Serra Sede','Novo Horizonte','Laranjeiras',
        'Bairro República','Colina de Laranjeiras','Portal de Jacaraípe','Vila Nova de Colares',
        'São Marcos','Pitanga','Jardim Tropical','Rosário de Fátima','Barcelona',
        'Vista da Serra','Civit I','Civit II','José de Anchieta','Parque Residencial Aquarius',
        'Campinho da Serra'
    ])[((i - 1) % 20) + 1],
    CASE
        WHEN i % 20 = 0 THEN 'Vitória'
        WHEN i % 25 = 0 THEN 'Vila Velha'
        WHEN i % 35 = 0 THEN 'Cariacica'
        ELSE 'Serra'
    END,
    'ES',
    '29' || LPAD(((i % 900) + 100)::text, 3, '0') || '-' || LPAD((i % 999)::text, 3, '0'),
    -20.1594 + ((i % 100) - 50) * 0.0006,
    -40.3086 + ((i % 100) - 50) * 0.0006,
    TIMESTAMP '2025-01-01' + ((i % 365) || ' days')::interval
FROM generate_series(1, 15000) AS i;

INSERT INTO cidadao (nome, cpf, email, telefone, data_nascimento, id_endereco, ativo, criado_em, atualizado_em)
SELECT
    (ARRAY[
        'Ana','Carlos','Maria','João','Paulo','Fernanda','Lucas','Juliana','Marcos','Beatriz',
        'Pedro','Amanda','Rafael','Camila','Bruno','Larissa','Diego','Priscila','Rodrigo','Vanessa'
    ])[((i - 1) % 20) + 1]
    || ' ' ||
    (ARRAY[
        'Silva','Santos','Oliveira','Souza','Lima','Pereira','Costa','Ferreira','Rodrigues','Almeida',
        'Nascimento','Carvalho','Gomes','Martins','Araújo','Melo','Barbosa','Ribeiro','Cardoso','Nunes'
    ])[((i - 1) % 20) + 1],
    LPAD(i::text, 11, '0'),
    'cidadao' || i || '@arca.es.gov.br',
    '27' || LPAD((99000000 + i)::text, 9, '0'),
    DATE '1960-01-01' + ((i % 18000) || ' days')::interval,
    (i % 15000) + 1,
    i % 20 != 0,
    TIMESTAMP '2025-01-01' + ((i % 730) || ' days')::interval,
    TIMESTAMP '2025-06-01' + ((i % 365) || ' days')::interval
FROM generate_series(1, 10000) AS i;

INSERT INTO funcionario (nome, matricula, cpf, email, telefone, cargo, setor, id_endereco, ativo, criado_em, atualizado_em)
SELECT
    (ARRAY[
        'Carla','Felipe','Mônica','André','Patricia','Sérgio','Renata','Gustavo','Simone','Leandro',
        'Denise','Fábio','Sandra','Erick','Vera','Henrique','Elaine','Roberto','Tânia','Alessandro'
    ])[((i - 1) % 20) + 1]
    || ' ' ||
    (ARRAY[
        'Souza','Lima','Martins','Rocha','Teixeira','Batista','Mendes','Freitas','Andrade','Correia',
        'Vieira','Moreira','Cunha','Lopes','Cavalcanti','Pires','Moura','Borges','Nogueira','Xavier'
    ])[((i - 1) % 20) + 1],
    'MAT' || LPAD(i::text, 5, '0'),
    LPAD((90000 + i)::text, 11, '0'),
    'func' || i || '@prefeituradaserra.es.gov.br',
    '2733' || LPAD((1000 + i * 7 % 9000)::text, 4, '0'),
    (ARRAY[
        'Veterinário','Técnico de Campo','Assistente Social','Controlador de Zoonoses',
        'Coordenador','Agente de Resgate','Enfermeiro Veterinário','Auxiliar Administrativo',
        'Motorista','Inspetor de Bem-Estar Animal'
    ])[((i - 1) % 10) + 1],
    (ARRAY['Saúde Animal','Campo','Social','Zoonoses','Administração'])[((i - 1) % 5) + 1],
    (i % 15000) + 1,
    TRUE,
    TIMESTAMP '2024-01-01' + ((i % 365) || ' days')::interval,
    TIMESTAMP '2025-01-01' + ((i % 365) || ' days')::interval
FROM generate_series(1, 100) AS i;

INSERT INTO animal (nome, id_especie, raca, sexo, cor, porte, data_nascimento, castrado, microchip, status, id_endereco_atual, criado_em, atualizado_em)
SELECT
    CASE WHEN ((i - 1) % 2) = 0
        THEN (ARRAY[
            'Rex','Thor','Max','Bob','Fred','Bolt','Duke','Buddy','Zeus','Bruno',
            'Caramelo','Pipoca','Toby','Lucky','Jack','Nego','Mel','Fifi','Toto','Brutus'
        ])[((i - 1) % 20) + 1]
        ELSE (ARRAY[
            'Mimi','Luna','Mel','Nina','Lola','Gatinha','Bolinha','Frajola','Tom','Garfield',
            'Whiskers','Bela','Lua','Cleo','Sombra','Bibi','Pretinha','Marrom','Fofa','Docinho'
        ])[((i - 1) % 20) + 1]
    END,
    CASE WHEN ((i - 1) % 2) = 0 THEN 1 ELSE 2 END,
    CASE WHEN ((i - 1) % 2) = 0
        THEN (ARRAY[
            'SRD','Labrador','Pit Bull','Poodle','Pastor Alemão',
            'Shih Tzu','Beagle','Vira-lata','Rottweiler','Golden Retriever'
        ])[((i - 1) % 10) + 1]
        ELSE (ARRAY[
            'SRD','Siamês','Persa','Maine Coon','Angorá',
            'Bengal','Ragdoll','Sphynx','Birmanês','Exótico'
        ])[((i - 1) % 10) + 1]
    END,
    (ARRAY['M','F','I'])[((i - 1) % 3) + 1],
    (ARRAY[
        'Caramelo','Preto','Branco','Malhado','Tricolor',
        'Amarelo','Cinza','Marrom','Rajado','Laranja'
    ])[((i - 1) % 10) + 1],
    CASE WHEN ((i - 1) % 2) = 0
        THEN (ARRAY['Pequeno','Médio','Grande'])[((i - 1) % 3) + 1]
        ELSE 'Pequeno'
    END,
    DATE '2020-01-01' + ((i % 2190) || ' days')::interval,
    i % 3 = 0,
    'MC' || LPAD(i::text, 8, '0'),
    (ARRAY[
        'Disponível','Em tratamento','Adotado','Em castração','Disponível','Disponível'
    ])[((i - 1) % 6) + 1],
    (i % 15000) + 1,
    TIMESTAMP '2025-01-01' + ((i % 730) || ' days')::interval,
    TIMESTAMP '2025-06-01' + ((i % 365) || ' days')::interval
FROM generate_series(1, 8000) AS i;

INSERT INTO solicitacao_resgate (
    id_cidadao, id_endereco_ocorrencia, id_funcionario_resp, id_animal,
    descricao, urgencia, status, data_solicitacao, data_atendimento
)
SELECT
    (i % 10000) + 1,
    (i % 15000) + 1,
    (i % 100) + 1,
    CASE WHEN i % 3 = 0 THEN (i % 8000) + 1 ELSE NULL END,
    (ARRAY[
        'Animal ferido encontrado na rua sem condições de locomoção',
        'Cachorro preso em terreno baldio há mais de dois dias',
        'Gato com ferimentos graves próximo ao viaduto',
        'Animal em situação de abandono no bairro',
        'Cão atropelado na rodovia necessitando resgate urgente',
        'Animal preso em bueiro no centro do bairro',
        'Gato em área de risco com sinais de desnutrição',
        'Cachorro agressivo solto assustando moradores',
        'Animal com sinais evidentes de maus-tratos',
        'Filhotes abandonados dentro de sacola plástica'
    ])[((i - 1) % 10) + 1],
    (ARRAY['Baixa','Normal','Normal','Alta','Crítica','Normal','Baixa','Alta','Normal','Crítica'])[((i - 1) % 10) + 1],
    (ARRAY[
        'Aberta','Em andamento','Concluída','Concluída','Cancelada',
        'Concluída','Em andamento','Concluída','Improcedente','Concluída'
    ])[((i - 1) % 10) + 1],
    TIMESTAMP '2025-01-01' + ((i % 700) || ' days')::interval,
    CASE WHEN i % 5 != 0
        THEN TIMESTAMP '2025-01-01' + ((i % 700) || ' days')::interval + ((i % 14 + 2) || ' days')::interval
        ELSE NULL
    END
FROM generate_series(1, 5000) AS i;

INSERT INTO denuncia (
    id_cidadao, id_endereco_ocorrencia, id_funcionario_resp,
    descricao, tipo_maus_tratos, anonima, status, data_denuncia, data_resolucao
)
SELECT
    (i % 10000) + 1,
    (i % 15000) + 1,
    CASE WHEN i % 5 != 0 THEN (i % 100) + 1 ELSE NULL END,
    (ARRAY[
        'Animal acorrentado sem acesso a água ou comida há dias',
        'Cão espancado pelo responsável na via pública',
        'Gatos em situação de maus-tratos em residência fechada',
        'Animal mantido preso sem abrigo adequado contra intempéries',
        'Cachorro sendo agredido fisicamente por morador',
        'Animal com ferimentos sem receber qualquer atendimento veterinário',
        'Filhotes em situação de abandono total sem cuidados',
        'Animal explorado para trabalho excessivo sem descanso',
        'Cão em situação de desnutrição grave visível',
        'Gato com ferimentos causados por objeto cortante'
    ])[((i - 1) % 10) + 1],
    (ARRAY[
        'Abandono','Agressão física','Privação de água e alimento',
        'Confinamento inadequado','Negação de cuidados veterinários',
        'Exploração','Negligência'
    ])[((i - 1) % 7) + 1],
    i % 4 = 0,
    (ARRAY[
        'Aberta','Em investigação','Concluída','Arquivada',
        'Improcedente','Concluída','Em investigação','Concluída'
    ])[((i - 1) % 8) + 1],
    TIMESTAMP '2025-01-01' + ((i % 660) || ' days')::interval,
    CASE WHEN i % 3 = 0
        THEN TIMESTAMP '2025-01-01' + ((i % 660) || ' days')::interval + ((i % 60 + 10) || ' days')::interval
        ELSE NULL
    END
FROM generate_series(1, 3000) AS i;

WITH animais_castracao AS (
    SELECT id_animal, id_especie, ROW_NUMBER() OVER (ORDER BY id_animal) AS rn
    FROM animal
    LIMIT 5000
)
INSERT INTO solicitacao_castracao (
    id_cidadao, id_animal, id_especie, id_funcionario_resp,
    status, data_solicitacao, data_agendamento, data_realizacao
)
SELECT
    (gs.i % 10000) + 1,
    a.id_animal,
    a.id_especie,
    CASE WHEN gs.i % 4 != 0 THEN (gs.i % 100) + 1 ELSE NULL END,
    (ARRAY['Aguardando','Agendada','Realizada','Realizada','Cancelada'])[((gs.i - 1) % 5) + 1],
    TIMESTAMP '2025-01-01' + ((gs.i % 680) || ' days')::interval,
    CASE WHEN (gs.i - 1) % 5 IN (1, 2, 3)
        THEN DATE '2025-01-01' + ((gs.i % 680) || ' days')::interval + ((gs.i % 14 + 7) || ' days')::interval
        ELSE NULL
    END,
    CASE WHEN (gs.i - 1) % 5 IN (2, 3)
        THEN DATE '2025-01-01' + ((gs.i % 680) || ' days')::interval + ((gs.i % 14 + 21) || ' days')::interval
        ELSE NULL
    END
FROM generate_series(1, 5000) AS gs(i)
JOIN animais_castracao a ON a.rn = gs.i;

WITH animais_adocao AS (
    SELECT id_animal, ROW_NUMBER() OVER (ORDER BY id_animal DESC) AS rn
    FROM animal
    LIMIT 3000
)
INSERT INTO adocao (
    id_animal, id_cidadao, id_funcionario_resp,
    status, data_solicitacao, data_aprovacao, data_entrega
)
SELECT
    a.id_animal,
    (gs.i % 10000) + 1,
    (gs.i % 100) + 1,
    (ARRAY['Em análise','Aprovada','Concluída','Concluída','Cancelada'])[((gs.i - 1) % 5) + 1],
    TIMESTAMP '2025-01-01' + (((gs.i - 1) % 655) * interval '1 day') + ((gs.i % 24) * interval '1 hour'),
    CASE WHEN (gs.i - 1) % 5 IN (1, 2, 3)
        THEN DATE '2025-01-01' + (((gs.i - 1) % 655) || ' days')::interval + ((gs.i % 15 + 5) || ' days')::interval
        ELSE NULL
    END,
    CASE WHEN (gs.i - 1) % 5 IN (2, 3)
        THEN DATE '2025-01-01' + (((gs.i - 1) % 655) || ' days')::interval + ((gs.i % 15 + 30) || ' days')::interval
        ELSE NULL
    END
FROM generate_series(1, 3000) AS gs(i)
JOIN animais_adocao a ON a.rn = gs.i;

INSERT INTO historico_status (entidade, id_entidade, status_anterior, status_novo, id_funcionario, alterado_em)
SELECT
    (ARRAY['resgate','denuncia','castracao','adocao','animal'])[((i - 1) % 5) + 1],
    CASE ((i - 1) % 5)
        WHEN 0 THEN (i % 5000) + 1
        WHEN 1 THEN (i % 3000) + 1
        WHEN 2 THEN (i % 5000) + 1
        WHEN 3 THEN (i % 3000) + 1
        ELSE      (i % 8000) + 1
    END,
    (ARRAY['Aberta','Aberta','Aguardando','Em análise',NULL])[((i - 1) % 5) + 1],
    (ARRAY['Em andamento','Em investigação','Agendada','Aprovada','Em tratamento'])[((i - 1) % 5) + 1],
    (i % 100) + 1,
    TIMESTAMP '2025-01-01' + ((i % 730) || ' days')::interval
FROM generate_series(1, 8000) AS i;

UPDATE animal
SET status = 'Adotado', atualizado_em = NOW()
WHERE id_animal IN (
    SELECT DISTINCT id_animal FROM adocao WHERE status = 'Concluída'
);

INSERT INTO atendimento (id_animal, id_funcionario, tipo, descricao, data_atendimento, custo)
SELECT
    (i % 8000) + 1,
    (i % 100) + 1,
    (ARRAY[
        'Consulta','Vacinação','Cirurgia','Exame',
        'Castração','Curativo','Vermifugação','Outro'
    ])[((i - 1) % 8) + 1],
    (ARRAY[
        'Consulta clínica de rotina','Vacinação antirrábica e V10',
        'Cirurgia de emergência','Hemograma e exame bioquímico',
        'Orquiectomia ou ovariosalpingohisterectomia','Curativo em ferimento traumático',
        'Vermifugação com antiparasitário amplo espectro','Procedimento complementar'
    ])[((i - 1) % 8) + 1],
    TIMESTAMP '2025-01-01' + ((i % 730) || ' days')::interval,
    ((i % 450) + 50)::numeric
FROM generate_series(1, 8000) AS i;
