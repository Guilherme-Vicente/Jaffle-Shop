# Projeto 1 — Jaffle Shop com dbt + DuckDB

Projeto de analytics engineering para estudar e praticar na máquina local.
Sem nuvem, sem custo: tudo roda com Python + DuckDB em um arquivo local.

## O que você vai construir

Um mini e-commerce (Jaffle Shop) modelado em camadas:

```
seeds (CSV) → staging (limpeza) → marts (fato e dimensão)
raw_customers / raw_orders / raw_payments
  → stg_customers / stg_orders / stg_payments
    → fct_orders
    → dim_customers
```

Tabelas finais:

- `fct_orders` — um pedido por linha, com valor total pago (só pagamentos `success`)
- `dim_customers` — um cliente por linha, com primeira/última compra, número de pedidos e `lifetime_value`

## O que você vai aprender

- Modelagem dimensional: fato x dimensão
- dbt: `ref()`, seeds, testes (`unique`, `not_null`, `relationships`, `accepted_values`)
- Documentação do dbt e linhagem dos modelos
- Como deixar um repo reproduzível: `requirements.txt`, `profiles.yml`, README com 3 comandos

## Pré-requisitos

- Python 3.11 ou 3.12
- Git
- (Opcional) VS Code com a extensão do dbt

## Como rodar — passo a passo

### 1. Criar o ambiente virtual

```bash
python3 -m venv .venv
source .venv/bin/activate   # no Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

### 2. Configurar o profiles.yml

O dbt precisa saber onde está o banco DuckDB. A forma mais simples aqui é usar o perfil local:

```bash
export DBT_PROFILES_DIR=.
cp profiles.yml.example profiles.yml
```

> `profiles.yml` está no `.gitignore` de propósito: no GitHub, cada pessoa usa o seu.
> Não suba credenciais nem caminhos da sua máquina.

### 3. Carregar as seeds

```bash
dbt seed
```

Isso cria as tabelas `raw_customers`, `raw_orders` e `raw_payments` no arquivo `jaffle_shop.duckdb`.

### 4. Rodar os modelos

```bash
dbt run
```

Saída esperada: 5 modelos criados — 3 de staging (views) + 2 de marts (tabelas).

### 5. Rodar os testes

```bash
dbt test
```

Saída esperada: todos os testes passam. Se algum falhar, o dbt mostra qual modelo/coluna e quantas linhas violaram a regra — é assim que se debuga qualidade de dados.

### 6. Ver o resultado no DuckDB

```bash
python3 -c "
import duckdb
con = duckdb.connect('jaffle_shop.duckdb', read_only=True)
print(con.execute('select * from dim_customers order by lifetime_value desc').fetchdf().to_string())
print(con.execute('select count(*) as pedidos, sum(amount) as total from fct_orders').fetchdf().to_string())
"
```

Ou, se preferir, instale o DuckDB CLI e rode:

```bash
duckdb jaffle_shop.duckdb -c "select * from dim_customers order by lifetime_value desc;"
```

### 7. Gerar a documentação (opcional, mas recomendado)

```bash
dbt docs generate
dbt docs serve
```

Abre no navegador a documentação e o grafo de linhagem dos modelos.

## Atalho

```bash
bash run.sh
```

O `run.sh` faz: instalar dependências, `dbt seed`, `dbt run` e `dbt test` em sequência.

## Estrutura do repo

```
.
├── README.md
├── dbt_project.yml          # nome do projeto, pastas e materialização
├── profiles.yml.example     # exemplo de conexão DuckDB — copie para profiles.yml
├── requirements.txt         # dbt-duckdb
├── run.sh                   # atalho para rodar tudo
├── seeds/
│   ├── raw_customers.csv
│   ├── raw_orders.csv
│   └── raw_payments.csv
└── models/
    ├── staging/
    │   ├── stg_customers.sql
    │   ├── stg_orders.sql
    │   ├── stg_payments.sql
    │   └── schema.yml       # testes das staging
    └── marts/
        ├── fct_orders.sql
        ├── dim_customers.sql
        └── schema.yml       # testes das marts
```

## Checklist de validação

- [ ] `dbt seed` criou 3 tabelas
- [ ] `dbt run` criou 5 modelos sem erro
- [ ] `dbt test` passou em todos os testes
- [ ] `dim_customers` tem 10 linhas, uma por cliente
- [ ] `fct_orders` tem 14 linhas, uma por pedido
- [ ] O pedido 7 (pagamento `fail`) tem `amount = 0` em `fct_orders`
- [ ] `dbt docs generate` gerou a documentação

## Ideias para evoluir (depois que rodar)

1. Adicionar um teste singular em `tests/` — ex.: nenhum cliente com `lifetime_value` negativo
2. Adicionar uma coluna em `dim_customers`: ticket médio (`lifetime_value / number_of_orders`)
3. Trocar as seeds por uma ingestão real: ler um CSV da pasta `data/` com Python
4. Publicar no GitHub com este README, um print do grafo do dbt docs e a arquitetura em diagrama

## Referência

Baseado no projeto clássico Jaffle Shop do dbt Labs, adaptado aqui com dados de exemplo em português e DuckDB local, para rodar sem conta na nuvem.
