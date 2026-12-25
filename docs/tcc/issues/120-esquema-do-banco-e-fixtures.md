# #120: Esquema do banco e fixtures do cenário de testes

- **Situação:** desenho e os 36 testes aprovados pelo autor em 2026-12-24; concluída em 2026-12-24, com o merge do PR #162 na `ambientesutf`. Todos os jobs do CI passaram.
- **Branch:** `feat/LuizGustavoSantiagoo/120-esquema-do-banco-e-fixtures`, a partir da `ambientesutf`.
- **PR:** #162.
- **Requisitos:** RN05, RN08, RN16, RN21; RNF01, RNF03.

## Objetivo

Criar no banco as tabelas do [modelo de domínio](../modelo-de-dominio.md), com restrições que impeçam dados inválidos mesmo fora das telas, e um cenário de dados comum para os testes das próximas issues.

## Critérios de aceitação

- [x] As migrations criam tabelas, chaves estrangeiras, restrições e índices do modelo.
- [x] As fixtures do cenário comum carregam sem erro.
- [x] Os testes do cenário fixam o relógio com `travel_to`.

Fora do escopo: regras de negócio e telas.

## Situação encontrada (2026-12-24)

- O modelo cria 7 tabelas e altera `users`, `buildings` e `spaces`.
- Ele também remove dados que as telas da equipe usam: a aprovação opcional, a situação "indisponível" e o espaço sem bloco. Só a situação "indisponível" aparece em 18 arquivos do sistema e 25 de teste.
- As telas estão fora do escopo da issue; remover essas colunas agora quebraria telas em uso.
- A marca `admin` do usuário é pouco usada no código: o modelo, a política de acesso, a lista de usuários e a carga de exemplo.
- Os testes da equipe usam factories; não há fixtures no repositório.
- Os períodos M1 a N5 estão fixos em `app/forms/reservations/schedule_form.rb`.

## Abordagens

| Abordagem | Vantagem | Desvantagem | Situação |
|---|---|---|---|
| Acrescentar agora e remover o antigo junto com cada tela (#122, #126, #129) | As telas atuais seguem funcionando; issue menor | Algumas restrições de `spaces` só ficam completas na #126 | **escolhida pelo autor em 2026-12-24** |
| Fazer tudo agora | O banco já fica igual ao modelo | Reescreve telas fora do escopo, que a #126 e a #129 vão refazer | descartada |

## Desenho

### Tabelas que já existem

| Tabela | O que muda agora | O que fica para depois |
|---|---|---|
| `users` | Entra `role` (`user`, `responsible`, `admin`; padrão `user`) e `institutional_link` (`student`, `faculty`, `staff` ou vazio). Quem é `admin` hoje recebe o perfil `admin`, e a marca antiga sai | Telas de perfil e vínculo: #123 e #124 |
| `buildings` | Entra `status` (`active`, `inactive`; padrão `active`) | Inativação: #125 |
| `spaces` | Entram `parent_id`, `category` e os quatro parâmetros de reserva. O subambiente não pode ter bloco, termo nem categoria próprios, e o nome dele é único dentro do ambiente. O índice de nomes sem bloco deixa de valer para subambientes | Categoria, bloco e termo obrigatórios e a saída da aprovação opcional: #126. Situação só `active` e `inactive`: #129 |

### Tabelas novas

| Tabela | Restrições no banco |
|---|---|
| `space_responsibilities` | Um usuário só uma vez por espaço |
| `usage_term_versions` | Termo, título e texto obrigatórios |
| `institutional_schedule_slots` | Dia de 0 a 6, período de M1 a N5, sem repetição |
| `reservation_requests` | Períodos do mesmo turno e em ordem; situação do Quadro 3.3; justificativa obrigatória; indeferida só com justificativa; **duas deferidas não se sobrepõem no mesmo espaço** |
| `scheduled_occupations` | Início até o fim; dia de 0 a 6; períodos do mesmo turno e em ordem |
| `scheduled_occupation_occurrences` | Uma data por ocupação; some junto com a ocupação |
| `audit_logs` | Ação, objeto e rótulo obrigatórios; autor vazio quando é o sistema |

A trava contra reserva dupla é uma restrição de exclusão do PostgreSQL e usa a extensão `btree_gist`, que acompanha o banco. Foi testada em 2026-12-24 em uma transação desfeita.

### O que o banco não garante sozinho

- Conflito entre ambiente e subambiente, e entre reserva e ocupação programada: #138, #139 e #145.
- Subambiente sem subambiente, e responsável ligado só a ambiente: #126 e #128.

### Modelos e dados

- Um modelo por tabela nova, só com as ligações e os valores possíveis. As regras de negócio ficam nas issues seguintes.
- A carga de exemplo (`db:populate`) passa a criar também um responsável, para haver um usuário de cada perfil.
- **Cenário de testes:** um campus; dois blocos; um laboratório com três estações e uma sala; um termo de uso com versão; horário institucional de segunda a sexta, de M1 a N5; um administrador, um responsável pelo laboratório, um docente e um discente. Relógio fixo em segunda-feira, 2027-03-01, às 08:00.
- **Fixtures e factories:** o Rails grava as fixtures antes da transação do teste, e elas ficariam no banco para os testes da equipe, que contam registros. O cenário será carregado dentro da transação, só nos testes que o pedirem, e desfeito no final.

## Padrões da equipe aplicados

- **Modelos** (`rails-domain-and-queries`): só ligações, valores possíveis e regras locais; valor inválido falha de forma visível.
- **Testes** (`rails-testing-standards`): um arquivo por assunto, na pasta do modelo, com factories e só os registros necessários. As fixtures ficam restritas ao cenário comum, exigido pelo TCC.
- **Estilo:** RuboCop (Rails Omakase), nomes e comentários em inglês.

## Testes previstos

Cenário:

1. O cenário carrega com blocos, laboratório com estações, sala, horário institucional e usuários dos três perfis.
2. O relógio do cenário fica fixo em 2027-03-01, às 08:00.

O banco recusa:

3. Usuário com perfil ou vínculo desconhecido.
4. Bloco com situação desconhecida.
5. Subambiente com bloco, termo ou categoria próprios.
6. Nome repetido no mesmo ambiente; o mesmo nome em ambientes diferentes é aceito.
7. Categoria desconhecida e antecedência negativa.
8. O mesmo responsável duas vezes no mesmo espaço.
9. Horário institucional repetido, com dia inválido ou com período inexistente.
10. Solicitação com períodos de turnos diferentes ou fora de ordem.
11. Solicitação com situação desconhecida, e indeferida sem justificativa.
12. Duas reservas deferidas sobrepostas no mesmo espaço.
13. Exclusão de espaço com solicitação.
14. Ocupação que termina antes de começar ou com períodos inválidos, e data repetida na mesma ocupação.

O banco aceita:

15. Vários pedidos em análise para o mesmo horário, e reservas deferidas em horários, datas ou espaços diferentes.

A suíte da equipe continua rodando inteira. Os testes dela que citam a marca `admin` são adaptados ao perfil. A conversão dos administradores atuais é conferida rodando a migration sobre os dados de exemplo.

## Registro do que foi feito

| Data | O que foi feito | Resultado |
|---|---|---|
| 2026-12-24 | Leitura do modelo, do código e dos testes que usam as colunas alteradas | Situação descrita acima |
| 2026-12-24 | Autor escolheu acrescentar agora e remover o antigo junto com cada tela | Abordagem A |
| 2026-12-24 | Trava contra reserva dupla testada no PostgreSQL, em transação desfeita | Recusou a sobreposição e aceitou os casos válidos |
| 2026-12-24 | Padrões da equipe lidos; o fluxo SDD (`development-workflow`) não é seguido, por decisão do autor | Vale este documento |
| 2026-12-24 | Os 15 itens de teste foram detalhados em 36 testes, aprovados pelo autor | Lista em "Testes criados" |
| 2026-12-24 | Testes escritos antes do código | Falharam por falta das tabelas, colunas e modelos |
| 2026-12-24 | 9 migrations e 7 modelos novos; `User`, `Building` e `Space` ajustados | 7 tabelas novas |
| 2026-12-24 | Migrations desfeitas e refeitas sobre os dados de exemplo | O administrador manteve o perfil nos dois sentidos |

## Testes criados

| Arquivo | Testes | O que verificam |
|---|---|---|
| `test/integration/reservation_scenario_test.rb` | 4 | Carga do cenário e relógio fixo |
| `test/models/user/` | 4 | Perfil inicial; perfil e vínculo desconhecidos; usuário sem vínculo |
| `test/models/building/` | 2 | Situação inicial e situação desconhecida |
| `test/models/space/space_constraints_test.rb` | 7 | Dados próprios do subambiente, nomes, categoria e antecedência |
| `test/models/space_responsibility/` | 1 | Responsável repetido |
| `test/models/usage_term_version/` | 1 | Dados obrigatórios da versão |
| `test/models/institutional_schedule_slot/` | 3 | Repetição, dia e período |
| `test/models/reservation_request/` | 9 | Períodos, situação, justificativas, reserva dupla e exclusão do espaço |
| `test/models/scheduled_occupation/` | 4 | Datas, períodos, repetição e exclusão |
| `test/models/audit_log/` | 1 | Dados obrigatórios e autor vazio |

Testes da equipe ajustados: os que citavam a marca `admin` passaram a usar o perfil, e a carga de exemplo passou de 2 para 3 usuários. O teste da marca vazia virou o do perfil vazio.

## Problemas encontrados

1. **Fixtures no banco de testes.** O Rails as gravaria fora da transação do teste. O módulo `test/support/reservation_scenario.rb` as carrega dentro dela. Depois da suíte, os bancos de teste ficaram sem nenhum registro do cenário.
2. **Validação do nome no modelo `Space`.** Ela também tratava o subambiente como espaço sem bloco, com nome único no campus. Foi ajustada junto com o índice do banco.

## Verificação

- `bin/rails test`: 582 testes, 0 falhas (eram 547).
- `bin/rails test:system`: 85 testes, 0 falhas.
- RuboCop, ERB Lint, Brakeman, Bundler Audit e a auditoria do importmap: sem apontamentos.
