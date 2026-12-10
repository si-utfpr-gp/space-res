# Departamentos por campus — Plano técnico

Issue: #90 · Especificação: [spec.md](spec.md)

Status: aprovado pelo desenvolvedor em 2026-12-04, com as propostas P1 a P7.

## Abordagem técnica

O departamento ganha a coluna `campus_id` e passa a ser cadastrado dentro do campus, como os blocos na
#99. O código de departamentos vai para `Admin::Campi::`, e todas as buscas passam pela associação do
campus do endereço. Assim, o campus fixo (RN1, RN2) e o isolamento entre campi (RN5) funcionam como
nos blocos. As partes novas são a regra do departamento do espaço (RN4), o resumo e a contagem do
campus, e o campo agrupado por campus na tela de usuários (D2). O resto é o código atual de
departamentos (#58) mudado de lugar e sem o campo Campus.

1. **Banco de dados (D1).** Uma migration, `AddCampusToDepartments`:

   ```ruby
   def change
     remove_index :departments, :name, unique: true
     add_reference :departments, :campus, null: false, foreign_key: true, index: false
     add_index :departments, [ :campus_id, :name ], unique: true
   end
   ```

   - O índice único passa a valer dentro do campus (RN3). Ele cobre a busca pelo campus, porque
     `campus_id` é a primeira coluna, como em `buildings`.
   - A migration não leva os departamentos já cadastrados para um campus (D1). Num banco que já tem
     departamentos, ela para na coluna obrigatória e não altera nada. O banco local é recriado com
     `bin/rails db:reset` e `bin/rails db:populate`.
2. **Modelos.**
   - `Department`: `belongs_to :campus`, `attr_readonly :campus_id` (RN2, D3), com o mesmo
     comentário do `Building`, e `normalized_uniqueness: { scope: :campus_id }` (RN3). O escopo
     `sorted` passa a ser `ordered_by_name`, que diz o critério.
   - `Campus`: `has_many :departments, dependent: :restrict_with_error`, declarado depois de
     `buildings` e `spaces`. Os `before_destroy` rodam na ordem em que são declarados, e o primeiro
     que barra a exclusão para os outros. Por isso, a mensagem cita blocos, espaços e departamentos,
     nessa ordem (RN6). Também ganha o escopo `having_departments_ordered_by_name`, os grupos do campo
     da tela de usuários: só os campi com departamentos, com campi e departamentos em ordem
     alfabética. É o mesmo formato de `having_buildings_ordered_by_name` da #88.
   - `Space`: `validate :department_belongs_to_campus, if: -> { department_id_changed? || campus_id_changed? }`,
     ao lado de `building_belongs_to_campus`. Ela recusa um departamento de outro campus com
     `errors.add(:department, :other_campus)` (RN4).
3. **Rotas.** `resources :departments, except: :show` entra em `scope module: :campi`, depois de
   `buildings`, e sai do topo de `admin`. O endereço fica `/admin/campi/:campus_id/departments`. Os
   endereços antigos passam a responder 404, sem redirecionamento (RF10, D4).
4. **`Admin::Campi::DepartmentsController`** (RF1–RF3, RF9). É o `Admin::DepartmentsController`
   atual, movido para `app/controllers/admin/campi/` e herdando de `Admin::Campi::BaseController`,
   como o `BuildingsController`. As views vão para `app/views/admin/campi/departments/`.
   - `index`: `@campus.departments.ordered_by_name`. `set_department`:
     `@campus.departments.find(params.expect(:id))`, que dá 404 para um departamento de outro campus
     em editar, atualizar e excluir (RN5).
   - `create`: `@campus.departments.new(department_params)`. `department_params` continua só com
     `:name`, então um `campus_id` enviado é descartado (RN1, RN2).
   - `campus_section`: `:departments`. Trilha: o campus (da base) › Departamentos › Novo ou Editar.
   - Views: as de blocos com os textos de departamento. `form_with model: [ :admin, campus, department ]`;
     subtítulos com o campus; estado vazio "Nenhum departamento cadastrado neste campus.".
5. **Menu do campus (RF4).** Em `Admin::CampusMenuComponent`, `SECTIONS` ganha
   `departments: :users` depois de `buildings`. É o ícone dos protótipos da #89, o mesmo do estado
   vazio de hoje. `section_path` ganha `admin_campus_departments_path`, então o seletor de campus
   abre a listagem de departamentos do campus escolhido (D4 da #99).
6. **Visão geral (RF5, D5).**
   - `Admin::CampiController#show`: `@departments_count = @campus.departments.count`.
   - `Admin::CampusOverviewPresenter` recebe também `departments_count:` e ganha
     `departments_summary`, que devolve "Nenhum departamento cadastrado." ou "Respondem pelos espaços
     e liberam as reservas.".
   - `show.html.erb`: um terceiro `_summary` (`departments_summary`), depois do de blocos, com
     "Ver todos" e "Cadastrar". A grade continua `sm:grid-cols-2`. O quarto resumo dos protótipos, o
     de termos de uso, vem com a #91.
7. **Cartão do campus na entrada (RF6).** `Admin::CampusSummariesQuery::CampusSummary` ganha
   `departments_count`, de um `Department.group(:campus_id).count`: cinco consultas no total, qualquer
   que seja o número de campi. `_campus_card` mostra a linha Departamentos depois de Blocos.
8. **Formulário de espaço (RF7).** Em `Admin::Campi::SpacesController#set_form_options`,
   `@departments = @campus.departments.ordered_by_name`. O campo ganha a dica "Só aparecem os
   departamentos deste campus.". Como o espaço só é salvo no campus do endereço, a validação do
   modelo cobre o envio direto (RN4).
9. **Usuários (RF8, D2, RN8).**
   - `Admin::UsersController#set_departments`: `@campi = Campus.having_departments_ordered_by_name`.
     O formulário usa
     `f.grouped_collection_select :department_id, campi, :departments, :name, :id, :name, { include_blank: ... }`,
     que o form builder já tem, sem uso desde a #99. Cada campus vira um `<optgroup>`.
   - `index`: `User.includes(department: :campus).ordered_by_name`. O nome vem de
     `Admin::UserPresenter#department_name` (novo, como `Admin::SpacePresenter#department_name`):
     "Biblioteca (Guarapuava)" ou "Sem departamento".
   - `user_params` não muda: o usuário pode ter um departamento de qualquer campus (RN8).
10. **Populate (RF12).** Os departamentos são criados em `campus.departments` de Guarapuava. O usuário
    de demonstração e os espaços de exemplo buscam o departamento por `campus.departments`.
    `reset_records` passa a apagar na ordem `Space, Building, User, Department, Campus, UsageTerm`:
    o campus só pode ser excluído depois dos departamentos dele.
11. **Textos (pt-BR).**
    - As chaves de `admin.departments.*` vão para `admin.campi.departments.*`, com os subtítulos dos
      blocos ("Gerencie os departamentos do campus %{campus}, que respondem pelos espaços e liberam
      as reservas.").
    - Entram:
      - `admin.campi.show.departments_summary.*`;
      - `admin.home.index.departments`;
      - `components.admin.campus_menu.sections.departments`;
      - `admin.campi.spaces.form.department_hint`;
      - `admin.users.department_with_campus` ("%{department} (%{campus})").
    - Erros: `department.name.taken` passa a ser "Já existe um departamento com este nome neste
      campus.". Entram `department.campus.required` ("Selecione o campus.", como no bloco) e
      `space.department.other_campus` ("Selecione um departamento deste campus.").
    - Modelos: `campus.departments: Departamentos`, que o `%{record}` da recusa de exclusão usa, e
      `department.campus` e `campus_id`.
12. **Factories.**
    - `:department` ganha `campus`.
    - Na factory `:space`, o campus passa a ser o do departamento, quando um é informado:
      `department { nil }` e `campus { department&.campus || association(:campus) }`. Assim,
      `create(:space, department:)` continua válido. Os testes que informam o campus e o
      departamento passam a criar o departamento no mesmo campus.

### Fluxo de um cadastro de departamento

1. `GET /admin/campi/1/departments/new` → área administrativa e campus 1 conferidos; formulário só
   com o nome e o subtítulo com o campus.
2. `POST /admin/campi/1/departments` → `@campus.departments.new(department_params).save`. Um
   `campus_id` no corpo é descartado pelos parâmetros permitidos.
3. Válido → redireciona para `/admin/campi/1/departments`, com a mensagem de confirmação. Inválido
   (nome em branco ou repetido no campus) → `422`, com o formulário preenchido e o erro junto ao
   campo.

## Arquivos afetados

| Área | Arquivos |
| --- | --- |
| Banco | `db/migrate/*_add_campus_to_departments.rb` (novo), `db/schema.rb` (gerado) |
| Rotas | `config/routes.rb` |
| Modelos | `department.rb`, `campus.rb`, `space.rb` |
| Controllers | `admin/departments_controller.rb` → `admin/campi/departments_controller.rb`; `admin/campi_controller.rb`, `admin/campi/spaces_controller.rb`, `admin/users_controller.rb` |
| Queries | `app/queries/admin/campus_summaries_query.rb` |
| Presenters | `admin/campus_overview_presenter.rb`; `admin/user_presenter.rb` (novo) |
| Componentes | `app/components/admin/campus_menu_component.rb` |
| Views | `admin/departments/*` → `admin/campi/departments/*`; `admin/campi/show.html.erb`; `admin/home/partials/_campus_card.html.erb`; `admin/campi/spaces/_form.html.erb`; `admin/users/_form.html.erb`, `_user.html.erb`, `edit.html.erb` |
| Populate | `lib/tasks/db/populate/populator.rb` |
| Textos | `config/locales/pt-BR/views.pt-BR.yml`, `errors.pt-BR.yml`, `models.pt-BR.yml` |
| Factories | `test/factories/departments.rb`, `test/factories/spaces.rb` |
| Testes | ver Estratégia de testes |

## Banco de dados e compatibilidade

- `departments.campus_id` fica `NOT NULL`, com chave estrangeira para `campi`. O índice único
  `[campus_id, name]` substitui o de `name`.
- Os bancos locais são recriados e populados de novo (D1): `bin/rails db:reset` e
  `bin/rails db:populate`. `bin/setup --reset` não serve, porque roda `db:prepare` antes, e o
  `db:prepare` tenta a migration. A descrição da PR traz os dois comandos.
- Desfazer a migration recria o índice único de `name`. Isso falha se dois campi tiverem
  departamentos de mesmo nome, o que só acontece em banco local. Aceito.
- O campus fixo fica garantido na aplicação (`attr_readonly`), como nos blocos e espaços (P2 da #99).
- A regra do departamento do espaço (RN4) fica numa validação, como a do bloco. Ver P3.
- Só entram `where`, `group`, `count`, `order` e `eager_load` do Active Record, que também valem no
  PostgreSQL.

## Estratégia de testes

| Arquivo | Tipo | O que verifica | CA |
| --- | --- | --- | --- |
| `test/models/department/department_associations_test.rb` | Modelo | `belong_to(:campus)`; recusas de exclusão com espaços e usuários | CA1 |
| `test/models/department/department_campus_readonly_test.rb` (novo) | Modelo | Trocar o campus de um departamento gravado levanta o erro e não muda nada; o nome continua editável | CA1 |
| `test/models/department/department_validations_test.rb` | Modelo | Nome repetido no mesmo campus recusado com a mensagem nova (maiúsculas, acentos, espaços e pontuação); mesmo nome em outro campus aceito; salvar só trocando maiúsculas é válido | CA2 |
| `test/models/department/department_constraints_test.rb` | Modelo | O banco recusa campus nulo, campus inexistente e nome repetido no mesmo campus; aceita o mesmo nome em outro campus; recusa excluir um campus com departamentos | CA2, CA4 |
| `test/models/department/department_ordered_by_name_test.rb` (no lugar de `department_sorted_test.rb`) | Modelo | Ordem pelo nome | CA1 |
| `test/models/campus/campus_associations_test.rb` | Modelo | `have_many(:departments).dependent(:restrict_with_error)`; a mensagem de departamentos; com blocos e departamentos, a mensagem de blocos | CA4 |
| `test/models/campus/campus_having_departments_ordered_by_name_test.rb` (novo) | Modelo | Só campi com departamentos, campi e departamentos em ordem | — |
| `test/models/space/space_validations_test.rb` | Modelo | Departamento de outro campus recusado com "Selecione um departamento deste campus.", no cadastro e na edição; departamento do campus aceito | CA3 |
| `test/queries/admin/campus_summaries_query_test.rb` | Unidade | `departments_count` por campus, zero no campus vazio; número de consultas fixo | CA1 |
| `test/presenters/admin/campus_overview_presenter_test.rb` | Unidade | Contagem e frase dos departamentos; estado vazio | CA1 |
| `test/presenters/admin/user_presenter_test.rb` (novo) | Unidade | "Biblioteca (Guarapuava)" e "Sem departamento" | — |
| `test/components/admin/campus_menu_component_test.rb` | Componente | Item Departamentos depois de Blocos; destaque; seletor para a listagem de departamentos de outro campus | CA1 |
| `test/controllers/admin/campi/departments_controller_test.rb` (movido) | Integração | Listagem só do campus, em ordem, e o estado vazio; formulário sem o campo Campus; subtítulos e trilha; cadastro no campus do endereço com `campus_id` forjado ignorado; edição com `campus_id` forjado mantém o campus; nome repetido no campus recusado e aceito em outro campus; departamento de outro campus → 404 em editar, atualizar e excluir; exclusões recusadas; menu com a seção marcada | CA1, CA2 |
| `test/controllers/admin/campi/departments_controller_access_test.rb` (movido) | Integração | Visitante → `/login` e usuário comum → 403 em todas as ações, mesmo num campus inexistente, sem alterar dados; administrador → 404 num campus inexistente | CA6 |
| `test/controllers/admin/campi_controller_test.rb` | Integração | Resumo de departamentos (contagem, frase, links, estado vazio); exclusão de campus com departamentos recusada com a mensagem | CA1, CA4 |
| `test/controllers/admin/home_controller_test.rb` | Integração | Contagem de departamentos no cartão, depois da de blocos | CA1 |
| `test/controllers/admin/campi/spaces_controller_test.rb` | Integração | Campo com "Sem departamento", só os departamentos do campus em ordem e a dica; cadastro e edição com departamento de outro campus → 422 com a mensagem | CA1, CA3 |
| `test/controllers/admin/users_controller_test.rb` | Integração | Um `optgroup` por campus, em ordem, com os departamentos em ordem e sem campi vazios; listagem com "Biblioteca (Pato Branco)"; departamento de qualquer campus aceito | — |
| `test/controllers/admin/legacy_routes_test.rb` | Integração | `/admin/departments` e os endereços abaixo dele → 404, sem alterar dados | CA1 |
| `test/lib/tasks/db/populate/populator_test.rb` | Unidade | Os 25 departamentos em Guarapuava; usuário de demonstração e Laboratório C3 com departamentos de Guarapuava; um campus antigo com departamentos é apagado | CA5 |
| `test/system/admin/campi/manage_departments_test.rb` (movido de `admin/departments`) | Sistema | Da visão geral até cadastrar, editar e excluir com confirmação; troca de campus pelo seletor | CA1 |
| `test/system/admin/campi/manage_departments_on_phone_test.rb` (movido) | Sistema | Em 320 × 640: listagem e formulário com nome longo, sem rolagem lateral, com áreas de toque de 44 px | CA1 |
| `test/system/admin/users/manage_users_test.rb`, `manage_users_on_phone_test.rb` | Sistema | Escolher o departamento de Pato Branco no campo agrupado; listagem com o campus; sem rolagem lateral em 320 px | — |

- Os testes que já criam espaços com departamento, ou departamentos para um campus, passam a usar o
  campus certo (factories, item 12).
- As respostas HTML conferem `assert_no_match(/translation missing/i, response.body)`.
- A migration é verificada à mão: num banco com departamentos, para sem alterar nada; depois de
  `db:reset` e `db:populate`, o banco local fica como o do populate. O resultado vai para
  `tasks.md`.
- A verificação de uso (checklist da especificação) é feita na aplicação rodando, em 1400, 390 e
  320 px, e registrada em `tasks.md`.

## Autorização e segurança

- As páginas de departamentos herdam de `Admin::Campi::BaseController`: área administrativa, busca do
  campus e `AdminPolicy#manage_campus?`, nessa ordem e sempre no servidor. O usuário comum recebe 403
  mesmo num campus que não existe, e o administrador, 404.
- O departamento é sempre buscado pela associação do campus do endereço. Um id de outro campus dá
  404 em todas as ações (RN5).
- `campus_id` não entra nos parâmetros permitidos, e `attr_readonly` barra a troca por qualquer
  outro caminho (RN2).
- A tela de usuários continua só do administrador geral (`access_area?`), como hoje.
- As exclusões continuam em `DELETE` com token CSRF (`button_to`).

## Riscos e trade-offs

- **Bancos locais com dados.** Quem atualizar a branch e rodar `db:migrate` vê a migration parar.
  A descrição da PR explica como recriar o banco. O servidor de deploy, que roda `db:prepare` ao
  subir, ainda é o do exemplo e não tem dados (D1).
- **Cadastros simultâneos.** Dois administradores salvando, ao mesmo tempo, nomes iguais no mesmo
  campus passam pela validação. O índice único barra o nome exatamente igual, e a requisição falha com
  erro 500. Nomes que só diferem em maiúsculas ou acentos ficam duplicados. É o mesmo comportamento
  dos blocos e campi. Aceito, pela raridade.
- **Departamento excluído durante o cadastro de um espaço.** A chave estrangeira recusa a gravação, e
  a requisição falha com erro 500, sem dado inconsistente. É o mesmo caso do bloco, aceito na #99.
- **Ordem com acentos.** `order(:name)` no SQLite compara bytes, e o comportamento continua o de hoje.
  Isso muda com o PostgreSQL.
- **#93.** As páginas de departamentos já passam por `manage_campus?` e ficam prontas para o
  administrador do campus. A tela de usuários continua geral até a PR dos vínculos, que substitui o
  campo agrupado (D2).

## Decisões técnicas para aprovar

| # | Decisão | Proposta |
| --- | --- | --- |
| P1 | Migration | Coluna obrigatória com chave estrangeira e índice único `[campus_id, name]`, sem mover dados (D1). Uma coluna opcional preenchida depois deixaria departamentos sem campus no banco. |
| P2 | Campus fixo | `attr_readonly :campus_id`, como em `Building` e `Space`. |
| P3 | Departamento do espaço no campus do espaço | Uma validação no `Space`, como a do bloco. Uma chave estrangeira composta (`spaces[department_id, campus_id]` → `departments[id, campus_id]`) garantiria a regra no banco, mas pediria um índice só para ela, e a regra do bloco não tem. Com o campus do departamento fixo, a validação não tem como ser contornada pela aplicação. |
| P4 | Campo agrupado por campus | `grouped_collection_select` do form builder com `Campus.having_departments_ordered_by_name`, o mesmo formato do campo de blocos da #88. |
| P5 | Departamento com o campus na listagem de usuários | `Admin::UserPresenter#department_name`, como `Admin::SpacePresenter#department_name`. |
| P6 | Factory de espaço | O campus vem do departamento, quando um é informado, para os testes de espaço com departamento continuarem válidos sem repetir o campus. |
| P7 | Nome do escopo | `Department.sorted` passa a ser `ordered_by_name`, como em `Building` e `Campus`. |

## Comandos de verificação

```bash
bin/rails db:migrate
bin/rails test test/models test/queries test/presenters test/components test/lib
bin/rails test test/controllers/admin
bin/rails test
bin/rails test:system test/system/admin/campi test/system/admin/users
bin/rubocop
bundle exec erb_lint --lint-all
bundle exec brakeman --no-pager
bin/importmap audit
```

Como a mudança tem migration e mexe no isolamento entre campi, a implementação passa por uma revisão
independente antes de ser dada como concluída.

## Ajustes durante a implementação

- **Ruby 4.0.10.** A #107 mudou o `.ruby-version`. A versão foi instalada no ambiente local antes
  dos testes.
- **Teste de associação.** O `subject` de `department_associations_test.rb` passou de `create` para
  `build`, como no de blocos: o matcher `belong_to(:campus)` escreve o campus, e o `attr_readonly`
  recusa isso num departamento gravado.
- **Campo agrupado nos testes.** Com dois departamentos "Biblioteca" em campi diferentes, os testes de
  sistema escolhem a opção dentro do grupo do campus, e os de integração conferem as opções por
  `optgroup`.
- **Revisão independente.** Sem bugs. Entraram um teste que fixa o número de consultas da listagem de
  usuários (ele falha se o `includes` do campus sair) e a retirada de uma asserção ambígua no teste
  de sistema de usuários. Ficaram de fora, como no plano: uma mensagem própria na migration para quem
  rodar `db:migrate` num banco com departamentos (a descrição da PR explica como recriar o banco) e a
  corrida entre cadastros simultâneos de nomes que só diferem em maiúsculas ou acentos, que é a mesma
  dos blocos e campi.
- **Testes de sistema em paralelo.** Com 16 processos e a máquina carregada, testes diferentes falham
  a cada rodada por tempo de espera. A verificação usou `PARALLEL_WORKERS=4`.
