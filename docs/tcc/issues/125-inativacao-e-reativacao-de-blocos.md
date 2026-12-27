# #125: Inativação e reativação de blocos

- **Situação:** implementada, verificada e aprovada pelo autor em 2026-12-27.
- **Branch:** `feat/LuizGustavoSantiagoo/125-inativacao-e-reativacao-de-blocos`, a partir da `ambientesutf`.
- **PR:** para a `ambientesutf`.
- **Requisitos:** RF10; RN05, RN06; RNF03.

## Objetivo

Permitir que o administrador inative e reative blocos, sem perder o cadastro.

## Critérios de aceitação

- [x] O administrador cadastra, edita, inativa e reativa blocos.
- [x] A inativação de um bloco com ambiente ativo é recusada com o motivo.
- [x] As quatro ações geram auditoria.

Fora do escopo: inativação em cascata.

## Situação encontrada (2026-12-27)

- A coluna `buildings.status` existe desde a #120, com ativo e inativo, e o banco recusa os demais valores.
- `AuditLog` já aceita as ações de cadastro, edição, inativação e reativação de bloco, mas nenhuma é gravada.
- A tela cadastra, edita e exclui blocos; não mostra a situação nem permite inativar.
- A exclusão de bloco com espaços já é recusada, mas só depois do clique.

## Desenho

- **Lista:** etiqueta "Inativo" e botão Inativar ou Reativar em cada bloco. Inativar pede confirmação.
- **Inativação:** recusada, com o motivo, se houver espaço que não esteja desativado; "indisponível" conta como ativo.
- **Exclusão (não está no TCC: decisão do autor):**
  - permitida sempre que nenhum ambiente ou subambiente tenha histórico, estejam eles ativos ou não;
  - bloqueada só com solicitação em qualquer situação ou ocupação programada em algum ambiente ou subambiente (mesma regra da RN06 para excluir ambientes);
  - bloqueada, mostra o motivo abaixo do botão, e o servidor também recusa;
  - permitida e com ambientes, a confirmação lista os ambientes e subambientes que serão excluídos junto.
- **Auditoria:** as quatro ações da issue; a exclusão do bloco, que precisa de uma ação nova; a de cada ambiente e subambiente excluído junto; e a desvinculação de cada responsável.
- **Depois:** o cadastro de ambiente em bloco inativo é barrado na #126, e a reativação de ambiente, na #129.

## Protótipo

[Situação dos blocos (#125)](https://claude.ai/artifact/XcUCzu77aybRQubmbnFFtB): lista em computador e celular.

## Plano de implementação

**Abordagem:** as regras ficam no `Building`, com a auditoria na mesma transação. As confirmações abrem num `<dialog>` nativo, carregado pelo servidor num `turbo_frame_tag :modal` do layout (padrão da equipe em `rails-frontend-standards`, 6.4), para a lista de ambientes vir sempre atualizada.

**Alternativas descartadas:** uma janela pronta por linha da lista (mostraria dados velhos e pesa a página); uma página inteira de confirmação (foge do protótipo).

**Limites:** sem migração e sem gem nova; textos só em `config/locales/pt-BR/`; TDD; nenhum commit sem pedido do autor. "Ambiente ativo" é todo espaço do bloco que não esteja `deactivated`; o subambiente segue o seu ambiente.

### Tarefa 1: inativação, reativação e auditoria no modelo

Arquivos: `app/models/building.rb`, `app/models/space.rb` (escopo `active`), `config/locales/pt-BR/errors.pt-BR.yml`; testes em `test/models/building/building_deactivation_test.rb` e `building_save_audited_test.rb`.

Interfaces:

- `Space.active`: espaços com situação diferente de `deactivated`.
- `Building#save_audited(author:) -> Boolean`: grava `building_created` ou `building_updated`; edição sem mudança não grava auditoria.
- `Building#deactivate(author:) -> Boolean`: com o bloco travado (`with_lock`); com ambiente ativo devolve `false` e o erro `:active_spaces` em `base`; já inativo devolve `true` sem gravar nada.
- `Building#reactivate(author:) -> true`: já ativo não grava nada.

Texto do erro: "Não é possível inativar o bloco porque ele tem ambientes ativos. Inative os ambientes ou mova-os para outro bloco antes."

- [x] Testes, vistos falhar primeiro:
  - inativa sem espaços e só com espaços desativados: `building.reload.inactive?` e uma auditoria `building_deactivated` com o autor;
  - recusa com espaço `available` e com `unavailable`: continua `active?`, com o texto acima e sem auditoria;
  - reativa: `active?` e uma auditoria `building_reactivated`;
  - repetir a inativação ou a reativação: `assert_no_difference("AuditLog.count")`;
  - `save_audited`: cadastro, edição, edição sem mudança e nome em branco (`false`, sem auditoria).
- [x] Implementar e ver passar: `docker compose run --rm web bin/rails test test/models/building`.

### Tarefa 2: exclusão com ambientes inativos sem histórico

Arquivos: `app/models/building.rb`, `app/models/space.rb` (escopo `with_history`), `app/models/audit_log.rb` (ação `building_deleted`), `errors.pt-BR.yml`; teste em `test/models/building/building_deletion_test.rb`.

Interfaces:

- `Space.with_history`: espaços com alguma `ReservationRequest`, em qualquer situação, ou `ScheduledOccupation`. A #130 reaproveita.
- `Building.deletion_blocks(buildings) -> Hash{id => [:active_spaces, quantidade] | [:history, nil]}`: só os blocos bloqueados, em duas consultas, qualquer que seja o número de blocos. Ambiente ativo tem precedência sobre histórico.
- `Building#deletion_block`: o valor do próprio bloco, ou `nil`.
- `Building#spaces_and_subspaces -> Relation` de `Space`.
- `Building#delete_audited(expected_space_ids:, author:) -> Boolean`: trava o bloco e depois os espaços, por `id`; recusa se houver bloqueio ou se os ids não forem os esperados (`:spaces_changed`). Apaga vínculos de responsáveis, subambientes, ambientes e bloco, com `space_deleted` para cada espaço e `building_deleted`, tudo na mesma transação.

Textos dos erros:

- `active_spaces`: "Não é possível excluir o bloco porque ele tem ambientes ativos."
- `history`: "Não é possível excluir o bloco porque ele tem ambientes com histórico de solicitações ou ocupações."
- `spaces_changed`: "Os ambientes do bloco mudaram. Confira a lista e tente excluir de novo."

- [x] Testes, vistos falhar primeiro:
  - exclui sem ambientes;
  - exclui com um ambiente inativo, dois subambientes e um responsável: nenhum deles resta, e há quatro auditorias (três `space_deleted`, uma `building_deleted`), com os nomes preservados;
  - recusa com ambiente `available` e `unavailable`;
  - recusa com solicitação em cada situação de `ReservationRequest.statuses`, no ambiente, e com uma no subambiente;
  - recusa com ocupação programada, no ambiente e no subambiente;
  - recusa quando `expected_space_ids` não confere, inclusive vazio com ambientes no bloco;
  - toda recusa: `assert_no_difference(["Building.count", "Space.count", "SpaceResponsibility.count", "AuditLog.count"])`;
  - `deletion_blocks` faz duas consultas com um ou com três blocos.
- [x] Implementar e ver passar: `docker compose run --rm web bin/rails test test/models`.

### Tarefa 3: rotas, telas e janela

Arquivos:

- `config/routes.rb`: em `buildings`, com `scope module: :buildings`, `resource :deactivation, only: [:new, :create, :destroy]` e `resource :deletion, only: :new`. O `DELETE` do bloco continua onde está.
- `app/controllers/admin/campi/buildings_controller.rb`: usa `save_audited` e `delete_audited` com `Current.user`; `destroy` recebe `space_ids[]`; `index` carrega `Building.deletion_blocks`.
- `app/controllers/admin/campi/buildings/{base,deactivations,deletions}_controller.rb`: as ações `new` respondem sem layout; fora do frame, redirecionam para a lista.
- `app/views/admin/campi/buildings/`: `_building` e `_table` como no protótipo (em telas estreitas, os botões abaixo do nome), `_status_badge`, `deactivations/new`, `deletions/new`.
- `app/javascript/controllers/ui/dialog_controller.js`: `connect()` chama `showModal()`; `close()` fecha; no evento `close`, remove o conteúdo e o `src` do frame. O `<dialog>` leva `data-turbo-temporary`, e os formulários, `data-turbo-frame="_top"`.
- `app/views/layouts/users/application.html.erb`: `turbo_frame_tag :modal`.
- `views.pt-BR.yml` e `models.pt-BR.yml`.

Textos, além dos do protótipo:

- sucesso: "Bloco inativado com sucesso.", "Bloco reativado com sucesso." e "Bloco excluído com sucesso, com 2 ambientes e 3 subambientes.", com singular e plural;
- motivos: "Não pode ser excluído: tem 2 ambientes ativos." e "Não pode ser excluído: tem ambientes com histórico de solicitações ou ocupações."

- [x] Testes de controller, vistos falhar primeiro (`buildings_controller_test.rb`, `buildings/deactivations_controller_test.rb`, `buildings/deletions_controller_test.rb`):
  - a lista mostra "Inativo" e Inativar ou Reativar conforme a situação;
  - o Excluir com bloqueio é `button[disabled][aria-describedby]`, com o motivo no elemento apontado;
  - `deletion/new` lista os ambientes, cada um com os subambientes, e envia os `space_ids[]`; se o bloco ficou bloqueado, mostra o motivo e só o botão Fechar;
  - inativar, reativar, excluir e as recusas redirecionam para a lista com a mensagem;
  - bloco de outro campus responde 404;
  - cadastro e edição gravam auditoria com o autor.
- [x] Incluir as rotas novas em `buildings_controller_access_test.rb`: visitante vai ao login e usuário comum recebe 403.
- [x] Adaptar os testes atuais que esperam `data-turbo-confirm` ou a recusa por espaços cadastrados.
- [x] Implementar e ver passar: `docker compose run --rm web bin/rails test`.

### Tarefa 4: navegador, verificação e registro

- [x] `manage_buildings_test.rb`: trocar `accept_confirm` pela janela; excluir com ambientes; cancelar e abrir de novo a mesma janela; fechar com Esc devolve o foco ao botão.
- [x] `manage_buildings_on_phone_test.rb`, em 320 px: abrir a janela, cancelar e excluir; inativar, ver a recusa e reativar; sem rolagem horizontal.
- [x] Rodar tudo: `bin/rails test`, `bin/rails test:system`, `bin/rubocop`, `bundle exec erb_lint --lint-all`, `bin/brakeman`. Esperado: nenhuma falha nem apontamento.
- [x] Comparar as telas reais com o protótipo, em computador e celular, e atualizar este documento.

### Riscos cobertos por teste

1. Ambientes mudam com a janela aberta: recusa e pede nova conferência (Tarefa 2).
2. A mesma janela é aberta de novo depois de cancelar (Tarefa 4).
3. O bloco fica bloqueado depois de a lista carregar: a janela mostra o motivo (Tarefa 3).
4. Solicitação só no subambiente: bloqueia (Tarefa 2).
5. Clique repetido em Inativar: não duplica a auditoria (Tarefa 1).

### Limitações até as próximas issues

- Até a #126, o formulário de espaço ainda aceita um bloco inativo; até a #129, um espaço pode ser reativado nele.

## Registro do que foi feito

| Data | O que foi feito | Resultado |
|---|---|---|
| 2026-12-27 | Leitura da issue, da especificação e do código | Situação acima |
| 2026-12-27 | Protótipo com duas opções: com e sem o botão Excluir | O autor manteve a exclusão, bloqueada e com o motivo quando houver vínculo |
| 2026-12-27 | Protótipo refeito com o botão bloqueado | O autor pediu para permitir também quando só há ambientes inativos sem histórico, com a lista do que será excluído |
| 2026-12-27 | Protótipo refeito com a nova regra e a lista na confirmação | Aprovado pelo autor, com a regra e a lista de testes |
| 2026-12-27 | Plano de implementação | Aprovado pelo autor |
| 2026-12-27 | Implementação das quatro tarefas, com os testes antes do código | Suítes completas sem falhas; telas reais comparadas com o protótipo |
| 2026-12-27 | Revisão independente | Um problema importante corrigido: sem acesso, a janela não mostrava nada; agora aparece "Acesso negado" |
| 2026-12-27 | O autor pediu que ambiente ativo não impeça a exclusão, só o histórico | Regra, telas e testes ajustados; suítes sem falhas |
| 2026-12-27 | O autor testou com uma solicitação no Bloco C e pediu o motivo só ao passar o mouse ou clicar | Texto fixo trocado por aviso no botão |
| 2026-12-27 | O autor pediu ícones na lista da janela: porta para ambientes, mesa para subambientes | Aprovado pelo autor |

## Diferenças em relação ao plano

- **Ambiente ativo não impede mais a exclusão** (autor, 2026-12-27, depois da implementação): só o histórico impede. Por isso, `Building.ids_with_history` e `Building#history?` substituem `deletion_blocks` e `deletion_block`, e o erro `active_spaces` da exclusão saiu. O plano acima e o protótipo ainda mostram a regra anterior.

- As chaves dos erros são `deactivation_active_spaces` e `deletion_*`, porque inativação e exclusão têm textos diferentes.
- **Motivo do bloqueio** (autor, 2026-12-27, ao testar): em vez de texto fixo abaixo do botão, aparece ao passar o mouse, clicar, tocar ou focar o Excluir bloqueado.
- **Lista da janela** (autor, 2026-12-27, ao testar): ícone com o nome embaixo, em flexbox. Porta para o ambiente e mesa para o subambiente, que fica dentro do quadro do seu ambiente.
- A lista do que será excluído fica em `Admin::BuildingDeletionPresenter`, e a janela, em `shared/_modal`, para as próximas telas reaproveitarem.
- `application.js` mostra a página inteira quando a resposta não é a da janela, como o login depois de a sessão terminar.

## Verificação

- `bin/rails test`: 652 testes, 0 falhas (eram 618).
- Testes de sistema: 94, 0 falhas (eram 88).
- RuboCop, ERB Lint e Brakeman: sem apontamentos.

## Em aberto

- Apontamentos menores da revisão, não corrigidos: `space_ids` malformado, só possível em requisição feita à mão, responde erro 500 sem apagar nada; o teste de 320 px não mede a janela com nomes longos; as travas contra ações simultâneas não têm teste.
