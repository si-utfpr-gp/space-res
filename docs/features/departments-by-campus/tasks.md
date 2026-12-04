# Departamentos por campus — Tarefas

Issue: #90 · [spec.md](spec.md) · [plan.md](plan.md)

Legenda: `[ ]` pendente · `[~]` em andamento · `[x]` concluída

As tarefas seguem a ordem em que o código pode mudar com o menor intervalo quebrado. Entre a T1 e a
T2, o cadastro do controller antigo de departamentos falha, porque o departamento passa a exigir o
campus, e os testes dele só voltam a passar quando ele vai para dentro do campus. Os testes de cada
tarefa rodam separados, e a suíte completa roda na T6.

## T1 — Campus do departamento no banco e nos modelos

- [x] Status
- **Objetivo:** todo departamento pertence a um campus, que não muda, e o nome é único dentro do
  campus.
- **Requisitos:** RN2, RN3, RN6, RF12, D1, D3 · CA2, CA4, CA5 · plano, itens 1, 2, 10 e 12, P1, P2,
  P6, P7
- **Passos:** testes de modelo → migration `AddCampusToDepartments` → `Department`
  (`belongs_to :campus`, `attr_readonly`, unicidade no campus, `ordered_by_name`) → `Campus`
  (`has_many :departments`) → factories `:department` e `:space` → `Department.sorted` sai dos
  controllers de espaços e usuários → populate → textos de erro e de modelos → verificação da
  migration num banco com departamentos.
- **Verificação:** `bin/rails test test/models test/lib`
- **Depende de:** —

## T2 — Departamentos dentro do campus

- [x] Status
- **Objetivo:** departamentos são listados, cadastrados, editados e excluídos na página do campus,
  sem o campo Campus, e o menu do campus tem o item Departamentos.
- **Requisitos:** RF1–RF4, RF9, RF10, RN1, RN2, RN5, RN7, D4 · CA1, CA6 · plano, itens 3, 4, 5 e 11
- **Passos:** `git mv` do controller, das views e dos testes para `campi/` → rotas aninhadas e saída
  da rota antiga → controller com `@campus.departments` → views com os subtítulos do campus → item
  do menu e `section_path` → textos em `admin.campi.departments` → `legacy_routes_test.rb` → testes
  de integração e de acesso.
- **Verificação:** `bin/rails test test/components test/controllers/admin`
- **Depende de:** T1

## T3 — Visão geral e cartão do campus

- [x] Status
- **Objetivo:** a visão geral tem o resumo de departamentos, e o cartão da entrada tem a contagem.
- **Requisitos:** RF5, RF6, D5 · CA1 · plano, itens 6 e 7
- **Passos:** testes → `Admin::CampusSummariesQuery` com `departments_count` → `_campus_card` →
  `Admin::CampusOverviewPresenter#departments_summary` → `CampiController#show` e o resumo em
  `show.html.erb` → textos.
- **Verificação:** `bin/rails test test/queries test/presenters test/controllers/admin/home_controller_test.rb
  test/controllers/admin/campi_controller_test.rb`
- **Depende de:** T2

## T4 — Departamento do espaço

- [x] Status
- **Objetivo:** o formulário de espaço lista só os departamentos do campus, e um departamento de outro
  campus é recusado.
- **Requisitos:** RF7, RN4 · CA1, CA3 · plano, itens 2 e 8, P3
- **Passos:** testes → `Space#department_belongs_to_campus` → `set_form_options` com
  `@campus.departments` → dica no campo → textos.
- **Verificação:** `bin/rails test test/models/space test/controllers/admin/campi`
- **Depende de:** T1

## T5 — Departamento do usuário com o campus

- [x] Status
- **Objetivo:** a tela de usuários agrupa os departamentos por campus e mostra o campus na listagem.
- **Requisitos:** RF8, RN8, D2 · plano, item 9, P4, P5
- **Passos:** testes → `Campus.having_departments_ordered_by_name` → `UsersController` → formulário
  com `grouped_collection_select` → `Admin::UserPresenter` e `_user.html.erb` → textos.
- **Verificação:** `bin/rails test test/models/campus test/presenters
  test/controllers/admin/users_controller_test.rb test/controllers/admin/users_controller_access_test.rb`
- **Depende de:** T1

## T6 — Testes de sistema e verificação

- [x] Status
- **Objetivo:** os fluxos funcionam no navegador, em tela grande e em 320 px, e cada critério de
  aceitação tem evidência.
- **Requisitos:** CA1–CA6, checklist de usabilidade
- **Passos:** testes de sistema de departamentos movidos para `test/system/admin/campi/` e os de
  usuários e espaços ajustados → verificação na aplicação em 1400, 390 e 320 px → `bin/rails test`,
  `bin/rails test:system test/system/admin test/system/users`, `bin/rubocop`,
  `bundle exec erb_lint --lint-all`, `bundle exec brakeman --no-pager`, `bin/importmap audit` →
  revisão independente → evidências abaixo.
- **Depende de:** T2–T5

## Evidências

Verificação de 2026-12-04, com Ruby 4.0.10:

- `bin/rails test`: 545 testes, 0 falhas.
- `PARALLEL_WORKERS=4 bin/rails test:system`: 85 testes, 0 falhas. `bin/rails test test/system/sessions`:
  2 testes, 0 falhas. Com 16 processos, a máquina com carga alta (cluster Kubernetes local e
  navegador abertos) fez falhar de 1 a 7 testes por tempo de espera do aviso, a cada rodada em testes
  diferentes, inclusive nos de termos de uso, que esta mudança não toca. Sozinhos ou com 4 processos,
  todos passam.
- `bin/rubocop`: 201 arquivos, nenhuma ofensa. `bundle exec erb_lint --lint-all`: nenhum erro.
- `bundle exec brakeman --no-pager`: nenhum aviso. `bin/bundler-audit`: nenhuma vulnerabilidade.
  `bin/importmap audit`: nenhum pacote vulnerável.
- Migration: no banco local com os 25 departamentos do populate, `db:migrate` parou em
  `NOT NULL constraint failed: departments.campus_id`, e o banco continuou igual (colunas, índice de
  `name` e `schema_migrations`). Depois de `db:reset`, `db:migrate` e `db:populate`, o banco ficou com
  os departamentos em Guarapuava. No banco de teste, `db:rollback` e `db:migrate` funcionaram.
- Verificação visual em 1400, 390 e 320 px da entrada, da visão geral, da listagem de departamentos
  (com nomes longos e vazia), do formulário de departamento (com o erro de nome repetido), do
  formulário de espaço e das telas de usuários: nenhuma página com rolagem horizontal.
- Revisão independente: nada bloqueante. Os ajustes que ela sugeriu estão no [plano](plan.md), em
  "Ajustes durante a implementação".

| Critério | Evidência |
|---|---|
| CA1 | `test/controllers/admin/campi/departments_controller_test.rb` (listagem só do campus, formulário sem Campus, trilha, menu, seletor) · `campi_controller_test.rb` (resumo de departamentos) · `home_controller_test.rb` (contagem no cartão) · `spaces_controller_test.rb` (só os departamentos do campus, com a dica) · `legacy_routes_test.rb` · `test/components/admin/campus_menu_component_test.rb` · sistema: `manage_departments_test.rb`, `manage_departments_on_phone_test.rb` e `manage_spaces_test.rb` ("the form offers only the departments of the campus") |
| CA2 | `test/models/department/department_validations_test.rb` e `department_constraints_test.rb` · `departments_controller_test.rb` ("rejects a name already taken in the same campus", "accepts the name of a department of another campus") · sistema: `manage_departments_test.rb` |
| CA3 | `test/models/space/space_validations_test.rb` ("rejects a department of another campus", "rejects changing to a department of another campus") · `spaces_controller_test.rb` ("rejects a department of another campus sent directly", "rejects moving a space to a department of another campus") |
| CA4 | `test/models/campus/campus_associations_test.rb` (mensagem e ordem blocos, espaços e departamentos) · `department_constraints_test.rb` · `campi_controller_test.rb` ("refuses to delete a campus that has departments…") · sistema: `manage_departments_test.rb` ("explains why a campus with departments cannot be deleted") |
| CA5 | `test/lib/tasks/db/populate/populator_test.rb` (25 departamentos em Guarapuava; usuário de demonstração e Laboratório C3 com departamentos de Guarapuava; campus antigo com departamentos apagado) |
| CA6 | Os testes acima, mais `test/controllers/admin/campi/departments_controller_access_test.rb` (visitante, usuário comum, campus inexistente, `manage_campus?` negado) e `test/models/department/department_campus_readonly_test.rb` |
| D2 | `users_controller_test.rb` (grupos por campus, campus na listagem, departamento de qualquer campus, consultas fixas) · `test/presenters/admin/user_presenter_test.rb` · sistema: `manage_users_test.rb` e `manage_users_on_phone_test.rb` |
