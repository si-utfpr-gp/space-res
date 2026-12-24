# #119: PostgreSQL e fuso horário

- **Situação:** implementada e verificada localmente; aguardando a aprovação do autor para o envio ao GitHub.
- **Branch:** `feat/LuizGustavoSantiagoo/119-postgresql-e-fuso-horario`, a partir da `ambientesutf`.
- **PR:** ainda não aberto.
- **Requisitos:** RNF01; stack da seção 8 da especificação.

## Objetivo

Trocar o SQLite pelo PostgreSQL em desenvolvimento, teste e CI, e usar o fuso `America/Sao_Paulo` na aplicação.

## Critérios de aceitação

- [ ] Desenvolvimento, teste e CI rodam em PostgreSQL (falta a primeira execução do CI, que depende do envio).
- [x] A suíte existente passa no novo banco.
- [x] O fuso da aplicação é `America/Sao_Paulo`.

Fora do escopo: tabelas novas e implantação em produção.

## Situação encontrada (2026-12-24)

- O SQLite está no `Gemfile`, no `config/database.yml`, no `Dockerfile` e no Docker local. Os jobs de teste do CI não têm serviço de banco.
- O fuso não está definido em `config/application.rb`; a aplicação roda em UTC.
- Pontos de risco na troca:
  - a ordenação por nome pode mudar com acentos e maiúsculas;
  - o `LOWER()`, usado em três índices únicos, pode passar a tratar letras acentuadas;
  - as chaves estrangeiras no `db/schema.rb` podem passar de `integer` para `bigint`;
  - `app/value_objects/comparable_name.rb` e `test/models/usage_term/usage_term_validations_test.rb` têm comentários sobre limites do SQLite, a rever.

## Decisões

| Data | Decisão | Situação |
|---|---|---|
| 2026-12-24 | Usar só o PostgreSQL 18, sem manter o SQLite em paralelo | confirmada pelo autor |
| 2026-12-24 | Não migrar os dados locais; recriar com `db:populate` e manter os arquivos SQLite em `storage/` | confirmada pelo autor |
| 2026-12-24 | Em produção, ajustar só a configuração (`database.yml` e `Dockerfile`), sem implantar | confirmada pelo autor |

## Passos

- [x] 1. Confirmar o desenho com o autor.
- [x] 2. Criar a branch, com o `db/seeds.rb` alterado do autor fora dos commits.
- [x] 3. Rodar a suíte no SQLite, como referência (em 2026-12-22: 545 testes e 85 de sistema, 0 falhas).
- [x] 4. Escrever o teste do fuso, vê-lo falhar e configurar.
- [x] 5. Trocar a gem `sqlite3` por `pg`, ajustar o `database.yml` e adicionar o PostgreSQL ao Docker local.
- [x] 6. Recriar o banco pelas migrations, rodar a suíte e corrigir o que quebrar.
- [x] 7. Adicionar o PostgreSQL aos dois jobs de teste do CI.
- [ ] 8. Mostrar o resultado ao autor e, com a aprovação, enviar e abrir o PR para a `ambientesutf`.

## Registro do que foi feito

| Data | O que foi feito | Resultado |
|---|---|---|
| 2026-12-24 | Leitura da issue, da configuração de banco, do CI, do Docker e do esquema | Situação e riscos descritos acima |
| 2026-12-24 | Fora do escopo: extensão RuboCop do VS Code não achava o `bundle` | Corrigido em `.vscode/settings.json`, só nesta máquina |
| 2026-12-24 | Suíte de referência no SQLite | 545 testes e 85 de sistema, 0 falhas |
| 2026-12-24 | Teste do fuso escrito em `test/integration/time_zone_test.rb`, antes de a lista de testes ser mostrada ao autor | 2 testes, 2 falhas esperadas: a aplicação ainda usa UTC |
| 2026-12-24 | Fuso configurado em `config/application.rb` | Os 2 testes passaram; suíte no SQLite com 547 testes, 0 falhas |
| 2026-12-24 | Gem `sqlite3` trocada por `pg`; `config/database.yml`, `Dockerfile` e Docker local ajustados | A conexão usa as variáveis `PGHOST`, `PGUSER` e `PGPASSWORD`, sem senha no repositório |
| 2026-12-24 | Banco recriado pelas migrations | `db/schema.rb` com chaves estrangeiras `bigint` e as expressões no formato do PostgreSQL |
| 2026-12-24 | Serviço PostgreSQL 18 nos dois jobs de teste do CI | Ainda não executado no GitHub |
| 2026-12-24 | Dados de exemplo recriados com `db:populate` | 2 usuários e 7 espaços |

## Problemas encontrados

1. **Testes de restrição de espaços.** No PostgreSQL, um erro impede os comandos seguintes da mesma transação. Um teste de `space_constraints_test.rb` quebrou, e outro passaria sem verificar nada depois do primeiro erro. Cada tentativa agora roda em um ponto de salvamento e exige o erro específico da restrição (`CheckViolation`).
2. **Alterações simultâneas (em aberto).** O SQLite atendia uma escrita de cada vez; o PostgreSQL atende várias ao mesmo tempo. Dois administradores agindo no mesmo instante podem receber um erro 500, por exemplo ao vincular um usuário a um departamento que está sendo excluído; nesse caso a chave estrangeira impede o dado inválido. Trocar o campus de um bloco enquanto outro cadastra um espaço nele não tem essa proteção no banco e pode deixar bloco e espaço em campi diferentes. O mesmo vale para nomes de departamentos, blocos e campi que só diferem em acento ou maiúsculas, comparados apenas no Ruby. Os planos da equipe já previam parte desse risco. Nada foi alterado nesta issue.

## Diferenças de comportamento

- A ordem alfabética passa a respeitar acentos e minúsculas: Ana, Ângela, bruno, Zeca.
- "Área" e "área" passam a contar como nomes iguais em espaços e termos de uso.

## Testes e verificação

| Verificação | SQLite (referência) | PostgreSQL 18 |
|---|---|---|
| Suíte comum | 545 testes, 0 falhas | 547 testes, 0 falhas |
| Testes de sistema | 85 testes, 0 falhas | 85 testes, 0 falhas |

Testes criados na issue, em `test/integration/time_zone_test.rb`: leitura de um horário sem fuso e dia correto de um registro salvo tarde da noite.

RuboCop, ERB Lint, Brakeman, Bundler Audit e a auditoria do importmap passaram sem apontamentos.
