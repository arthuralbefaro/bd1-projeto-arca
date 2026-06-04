# Validação SQL — Projeto ARCA

**Instituição:** Universidade de Vila Velha - UVV
**Curso:** Ciência da Computação | Turma: CC1Ma | Grupo: 8
**Disciplina:** Banco de Dados | Professor: Renato Sousa Botacim
**Integrantes:** Arthur Nascimento Albefaro Penna (Líder), Cauã Robson Candeias Altino, Mitre Minassa Neto
**Data de validação:** 2026-06-04

---

## 1. Arquivos Revisados

| Arquivo | Caminho |
|---------|---------|
| DDL | `entregas_banco_arca/sql/ddl.sql` |
| DML | `entregas_banco_arca/sql/dml.sql` |
| DQL | `entregas_banco_arca/sql/dql.sql` |

---

## 2. Ambiente de Validação

Ambiente: Docker (PostgreSQL 16 Alpine), banco limpo criado exclusivamente para este teste.

Comandos utilizados:

```bash
docker run -d --name arca_test_pg \
  -e POSTGRES_PASSWORD=arca123 -e POSTGRES_DB=arca -e POSTGRES_USER=arca \
  -p 5440:5432 postgres:16-alpine

docker exec arca_test_pg sh -c "psql -U arca -d arca -f /tmp/ddl.sql"
docker exec arca_test_pg sh -c "psql -U arca -d arca -f /tmp/dml.sql"
docker exec arca_test_pg sh -c "psql -U arca -d arca -f /tmp/dql.sql"

docker stop arca_test_pg && docker rm arca_test_pg
```

---

## 3. Resultado da Execução do DDL

**Status: PASSOU (sem erros)**

Todas as tabelas e índices foram criados sem erros após correção descrita na seção de correções.

Tabelas criadas: `endereco`, `cidadao`, `funcionario`, `especie`, `animal`, `solicitacao_resgate`, `denuncia`, `solicitacao_castracao`, `adocao`, `historico_status`, `atendimento`

---

## 4. Resultado da Execução do DML

**Status: PASSOU (sem erros)**

```
INSERT 0 0       -- especie (ON CONFLICT DO NOTHING, DDL já inseriu os 2 registros)
INSERT 0 15000   -- endereco
INSERT 0 10000   -- cidadao
INSERT 0 100     -- funcionario
INSERT 0 8000    -- animal
INSERT 0 5000    -- solicitacao_resgate
INSERT 0 3000    -- denuncia
INSERT 0 5000    -- solicitacao_castracao
INSERT 0 3000    -- adocao
INSERT 0 8000    -- historico_status
UPDATE 1200      -- animal.status -> 'Adotado' para adoções concluídas
INSERT 0 8000    -- atendimento
```

---

## 5. Resultado da Execução do DQL

**Status: PASSOU — todas as 3 queries obrigatórias retornaram dados**

---

## 6. Registros por Tabela

| Tabela | Total |
|--------|------:|
| adocao | 3.000 |
| animal | 8.000 |
| atendimento | 8.000 |
| cidadao | 10.000 |
| denuncia | 3.000 |
| endereco | 15.000 |
| especie | 2 |
| funcionario | 100 |
| historico_status | 8.000 |
| solicitacao_castracao | 5.000 |
| solicitacao_resgate | 5.000 |

---

## 7. Total Geral de Registros

**65.102 registros**

---

## 8. Confirmação de Volume Mínimo

**65.102 ≥ 50.000 — CONFIRMADO**

---

## 9. Query 1 — Adoções por Mês

Retornou **44 linhas** (22 combinações mês/ano × 2 espécies).
Cobertura: fev/2025 a nov/2026, com Cão e Gato em todos os meses.
Exemplo de resultado:

| ano | mes | especie | quantidade_adocoes |
|-----|-----|---------|-------------------:|
| 2025 | 2 | Cão | 20 |
| 2025 | 2 | Gato | 20 |
| 2025 | 12 | Cão | 30 |
| 2026 | 11 | Cão | 20 |
| 2026 | 11 | Gato | 20 |

---

## 10. Query 2 — Demanda de Castração

Retornou **184 linhas** (meses × espécies × status).
Cobre jan/2025 a nov/2026, Cão e Gato em todos os meses, 4 status: Aguardando, Agendada, Realizada, Cancelada.
Exemplo de resultado:

| ano | mes | especie | status_solicitacao | quantidade_solicitacoes |
|-----|-----|---------|-------------------|------------------------:|
| 2025 | 1 | Cão | Realizada | 48 |
| 2025 | 1 | Gato | Realizada | 48 |
| 2026 | 11 | Cão | Realizada | 21 |

---

## 11. Query 3 — Média Mensal de Adoções

Retornou **2 linhas** (uma por espécie).

| especie | media_mensal_adocoes | total_adocoes | meses_analisados |
|---------|---------------------:|--------------:|-----------------:|
| Cão | 27,27 | 600 | 22 |
| Gato | 27,27 | 600 | 22 |

---

## 12. Correções Realizadas

| Arquivo | Correção |
|---------|----------|
| `ddl.sql` | Índice `idx_adocao_entrega_mes`: removido `DATE_TRUNC('month', data_entrega)` — coluna `data_entrega` é `DATE` e o cast implícito para `TIMESTAMP` não é `IMMUTABLE`, impedindo criação do índice no PostgreSQL 16. Substituído por `adocao(data_entrega)`. |
| `dml.sql` | Adoção: `data_aprovacao` e `data_entrega` usavam base `%650` desacoplada de `data_solicitacao` (base `%700`), podendo gerar datas de entrega/aprovação anteriores à solicitação. Corrigido para usar mesma base `%655` em todas as três colunas. |
| `dml.sql` | Guard de espécie com `ON CONFLICT (nome) DO NOTHING` adicionado ao topo para garantir que `especie` (Cão/Gato) exista antes de inserir `animal`. |

---

## 13. Verificações de Integridade Referencial

| Verificação | Violações |
|-------------|----------:|
| FK adocao → animal | 0 |
| FK adocao → cidadao | 0 |
| FK solicitacao_castracao → animal | 0 |
| FK solicitacao_castracao → especie | 0 |
| especie animal id match | 0 |
| data_entrega < data_solicitacao | 0 |
| data_entrega máxima | 2026-11-29 |
| data_entrega mínima | 2025-02-05 |

---

## 14. Pendências Reais

Nenhuma. Os três arquivos SQL estão funcionais, íntegros e prontos.

---

## 15. Confirmação Final

**Os arquivos DDL, DML e DQL estão prontos para a próxima etapa do trabalho.**

- DDL: sem erros, compatível com PostgreSQL 16
- DML: sem erros, 65.102 registros, integridade referencial íntegra
- DQL: 3 queries obrigatórias retornando dados corretos
- Distribuição: Cão e Gato em todos os meses de 2025 a 2026
- Datas: todas dentro do intervalo 2025-2026 sem inversões
