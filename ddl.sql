DROP TABLE IF EXISTS atendimento              CASCADE;
DROP TABLE IF EXISTS historico_status         CASCADE;
DROP TABLE IF EXISTS adocao                  CASCADE;
DROP TABLE IF EXISTS solicitacao_castracao   CASCADE;
DROP TABLE IF EXISTS denuncia                CASCADE;
DROP TABLE IF EXISTS solicitacao_resgate     CASCADE;
DROP TABLE IF EXISTS animal                  CASCADE;
DROP TABLE IF EXISTS especie                 CASCADE;
DROP TABLE IF EXISTS funcionario             CASCADE;
DROP TABLE IF EXISTS cidadao                 CASCADE;
DROP TABLE IF EXISTS endereco                CASCADE;

CREATE TABLE endereco (
    id_endereco   SERIAL        PRIMARY KEY,
    logradouro    VARCHAR(200)  NOT NULL,
    numero        VARCHAR(20),
    complemento   VARCHAR(100),
    bairro        VARCHAR(100)  NOT NULL,
    cidade        VARCHAR(100)  NOT NULL DEFAULT 'Serra',
    estado        CHAR(2)       NOT NULL DEFAULT 'ES',
    cep           CHAR(9),
    referencia    VARCHAR(200),
    latitude      NUMERIC(10,7),
    longitude     NUMERIC(10,7),
    criado_em     TIMESTAMP     NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_endereco_bairro ON endereco(bairro);
CREATE INDEX idx_endereco_cidade ON endereco(cidade);

CREATE TABLE cidadao (
    id_cidadao    SERIAL        PRIMARY KEY,
    nome          VARCHAR(150)  NOT NULL,
    cpf           CHAR(11)      NOT NULL UNIQUE,
    email         VARCHAR(150)  NOT NULL UNIQUE,
    telefone      VARCHAR(20),
    data_nascimento DATE,
    id_endereco   INT           REFERENCES endereco(id_endereco) ON DELETE SET NULL,
    ativo         BOOLEAN       NOT NULL DEFAULT TRUE,
    criado_em     TIMESTAMP     NOT NULL DEFAULT NOW(),
    atualizado_em TIMESTAMP     NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_cidadao_cpf   ON cidadao(cpf);
CREATE INDEX idx_cidadao_email ON cidadao(email);

CREATE TABLE funcionario (
    id_funcionario  SERIAL       PRIMARY KEY,
    nome            VARCHAR(150) NOT NULL,
    matricula       VARCHAR(30)  NOT NULL UNIQUE,
    cpf             CHAR(11)     NOT NULL UNIQUE,
    email           VARCHAR(150) NOT NULL UNIQUE,
    telefone        VARCHAR(20),
    cargo           VARCHAR(100) NOT NULL,
    setor           VARCHAR(100),
    id_endereco     INT          REFERENCES endereco(id_endereco) ON DELETE SET NULL,
    ativo           BOOLEAN      NOT NULL DEFAULT TRUE,
    criado_em       TIMESTAMP    NOT NULL DEFAULT NOW(),
    atualizado_em   TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_funcionario_matricula ON funcionario(matricula);

CREATE TABLE especie (
    id_especie    SERIAL       PRIMARY KEY,
    nome          VARCHAR(50)  NOT NULL UNIQUE,
    descricao     TEXT
);

INSERT INTO especie (nome, descricao) VALUES
    ('Cão',  'Canis lupus familiaris'),
    ('Gato', 'Felis catus');

CREATE TABLE animal (
    id_animal         SERIAL       PRIMARY KEY,
    nome              VARCHAR(100),
    id_especie        INT          NOT NULL REFERENCES especie(id_especie),
    raca              VARCHAR(100),
    sexo              CHAR(1)      CHECK (sexo IN ('M', 'F', 'I')),
    cor               VARCHAR(80),
    porte             VARCHAR(20)  CHECK (porte IN ('Pequeno', 'Médio', 'Grande')),
    data_nascimento   DATE,
    castrado          BOOLEAN      NOT NULL DEFAULT FALSE,
    microchip         VARCHAR(50)  UNIQUE,
    foto_url          TEXT,
    descricao         TEXT,
    status            VARCHAR(30)  NOT NULL DEFAULT 'Disponível'
                                   CHECK (status IN ('Disponível', 'Em tratamento', 'Adotado',
                                                     'Em castração', 'Óbito', 'Devolvido')),
    id_endereco_atual INT          REFERENCES endereco(id_endereco) ON DELETE SET NULL,
    criado_em         TIMESTAMP    NOT NULL DEFAULT NOW(),
    atualizado_em     TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_animal_especie ON animal(id_especie);
CREATE INDEX idx_animal_status  ON animal(status);

CREATE TABLE solicitacao_resgate (
    id_resgate             SERIAL       PRIMARY KEY,
    id_cidadao             INT          NOT NULL REFERENCES cidadao(id_cidadao),
    id_endereco_ocorrencia INT          NOT NULL REFERENCES endereco(id_endereco),
    id_funcionario_resp    INT          REFERENCES funcionario(id_funcionario) ON DELETE SET NULL,
    id_animal              INT          REFERENCES animal(id_animal) ON DELETE SET NULL,
    descricao              TEXT         NOT NULL,
    urgencia               VARCHAR(20)  NOT NULL DEFAULT 'Normal'
                                        CHECK (urgencia IN ('Baixa', 'Normal', 'Alta', 'Crítica')),
    status                 VARCHAR(30)  NOT NULL DEFAULT 'Aberta'
                                        CHECK (status IN ('Aberta', 'Em andamento', 'Concluída',
                                                          'Cancelada', 'Improcedente')),
    data_solicitacao       TIMESTAMP    NOT NULL DEFAULT NOW(),
    data_atendimento       TIMESTAMP,
    observacoes            TEXT
);

CREATE INDEX idx_resgate_cidadao  ON solicitacao_resgate(id_cidadao);
CREATE INDEX idx_resgate_status   ON solicitacao_resgate(status);
CREATE INDEX idx_resgate_data     ON solicitacao_resgate(data_solicitacao);
CREATE INDEX idx_resgate_data_mes ON solicitacao_resgate(DATE_TRUNC('month', data_solicitacao));

CREATE TABLE denuncia (
    id_denuncia            SERIAL       PRIMARY KEY,
    id_cidadao             INT          NOT NULL REFERENCES cidadao(id_cidadao),
    id_endereco_ocorrencia INT          NOT NULL REFERENCES endereco(id_endereco),
    id_funcionario_resp    INT          REFERENCES funcionario(id_funcionario) ON DELETE SET NULL,
    descricao              TEXT         NOT NULL,
    tipo_maus_tratos       VARCHAR(100),
    anonima                BOOLEAN      NOT NULL DEFAULT FALSE,
    status                 VARCHAR(30)  NOT NULL DEFAULT 'Aberta'
                                        CHECK (status IN ('Aberta', 'Em investigação', 'Concluída',
                                                          'Arquivada', 'Improcedente')),
    data_denuncia          TIMESTAMP    NOT NULL DEFAULT NOW(),
    data_resolucao         TIMESTAMP,
    observacoes            TEXT
);

CREATE INDEX idx_denuncia_cidadao ON denuncia(id_cidadao);
CREATE INDEX idx_denuncia_status  ON denuncia(status);
CREATE INDEX idx_denuncia_data    ON denuncia(data_denuncia);

CREATE TABLE solicitacao_castracao (
    id_castracao        SERIAL       PRIMARY KEY,
    id_cidadao          INT          REFERENCES cidadao(id_cidadao) ON DELETE SET NULL,
    id_animal           INT          NOT NULL REFERENCES animal(id_animal),
    id_especie          INT          NOT NULL REFERENCES especie(id_especie),
    id_funcionario_resp INT          REFERENCES funcionario(id_funcionario) ON DELETE SET NULL,
    status              VARCHAR(30)  NOT NULL DEFAULT 'Aguardando'
                                     CHECK (status IN ('Aguardando', 'Agendada', 'Realizada',
                                                       'Cancelada', 'Complicação')),
    data_solicitacao    TIMESTAMP    NOT NULL DEFAULT NOW(),
    data_agendamento    DATE,
    data_realizacao     DATE,
    observacoes         TEXT
);

CREATE INDEX idx_castracao_animal   ON solicitacao_castracao(id_animal);
CREATE INDEX idx_castracao_especie  ON solicitacao_castracao(id_especie);
CREATE INDEX idx_castracao_status   ON solicitacao_castracao(status);
CREATE INDEX idx_castracao_data     ON solicitacao_castracao(data_solicitacao);
CREATE INDEX idx_castracao_data_mes ON solicitacao_castracao(DATE_TRUNC('month', data_solicitacao));

CREATE TABLE adocao (
    id_adocao           SERIAL       PRIMARY KEY,
    id_animal           INT          NOT NULL REFERENCES animal(id_animal),
    id_cidadao          INT          NOT NULL REFERENCES cidadao(id_cidadao),
    id_funcionario_resp INT          REFERENCES funcionario(id_funcionario) ON DELETE SET NULL,
    status              VARCHAR(30)  NOT NULL DEFAULT 'Em análise'
                                     CHECK (status IN ('Em análise', 'Aprovada', 'Concluída',
                                                       'Cancelada', 'Devolvida')),
    data_solicitacao    TIMESTAMP    NOT NULL DEFAULT NOW(),
    data_aprovacao      DATE,
    data_entrega        DATE,
    data_devolucao      DATE,
    termo_url           TEXT,
    observacoes         TEXT,
    CONSTRAINT uq_adocao_ativa UNIQUE (id_animal, id_cidadao, data_solicitacao)
);

CREATE INDEX idx_adocao_animal      ON adocao(id_animal);
CREATE INDEX idx_adocao_cidadao     ON adocao(id_cidadao);
CREATE INDEX idx_adocao_status      ON adocao(status);
CREATE INDEX idx_adocao_data        ON adocao(data_solicitacao);
CREATE INDEX idx_adocao_data_mes    ON adocao(DATE_TRUNC('month', data_solicitacao));
CREATE INDEX idx_adocao_entrega_mes ON adocao(data_entrega);

CREATE TABLE historico_status (
    id_historico    SERIAL       PRIMARY KEY,
    entidade        VARCHAR(40)  NOT NULL
                                 CHECK (entidade IN ('resgate', 'denuncia',
                                                     'castracao', 'adocao', 'animal')),
    id_entidade     INT          NOT NULL,
    status_anterior VARCHAR(50),
    status_novo     VARCHAR(50)  NOT NULL,
    id_funcionario  INT          REFERENCES funcionario(id_funcionario) ON DELETE SET NULL,
    observacao      TEXT,
    alterado_em     TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_historico_entidade    ON historico_status(entidade, id_entidade);
CREATE INDEX idx_historico_alterado_em ON historico_status(alterado_em);

CREATE TABLE atendimento (
    id_atendimento   SERIAL        PRIMARY KEY,
    id_animal        INT           NOT NULL REFERENCES animal(id_animal),
    id_funcionario   INT           REFERENCES funcionario(id_funcionario) ON DELETE SET NULL,
    tipo             VARCHAR(50)   NOT NULL
                                   CHECK (tipo IN ('Consulta', 'Vacinação', 'Cirurgia',
                                                   'Exame', 'Castração', 'Curativo',
                                                   'Vermifugação', 'Outro')),
    descricao        TEXT,
    data_atendimento TIMESTAMP     NOT NULL DEFAULT NOW(),
    custo            NUMERIC(10,2) CHECK (custo >= 0),
    observacoes      TEXT
);

CREATE INDEX idx_atendimento_animal ON atendimento(id_animal);
CREATE INDEX idx_atendimento_data   ON atendimento(data_atendimento);
CREATE INDEX idx_atendimento_tipo   ON atendimento(tipo);
