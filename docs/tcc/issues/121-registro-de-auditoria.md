# #121: Registro de auditoria

- **Situação:** desenho e 10 testes aprovados pelo autor em 2026-12-24; implementada e verificada; envio aprovado pelo autor em 2026-12-25.
- **Branch:** `feat/LuizGustavoSantiagoo/121-registro-de-auditoria`, a partir da `ambientesutf`.
- **PR:** ainda não aberto.
- **Requisitos:** RNF03, RNF09.

## Objetivo

Criar a base do histórico de ações: quem fez, quando, o quê e sobre qual registro. As issues seguintes a usam para registrar os seus eventos.

## Critérios de aceitação

- [x] O registro guarda autor, data, hora, ação e objeto afetado, com justificativa de intervenção quando houver.
- [x] O sistema pode figurar como autor.
- [x] O modelo recusa alteração e remoção.

Fora do escopo: consulta aos registros (#146).

## Situação encontrada (2026-12-24)

- A tabela `audit_logs` e o modelo `AuditLog` existem desde a #120, sem regras.
- Nenhuma tela grava auditoria hoje. Cada issue de cadastro já prevê registrar os seus eventos (#123, #125, #126 e outras).
- A carga de exemplo (`db:populate`) apaga os usuários. Com registros de auditoria no banco, ela falharia, porque eles apontam para o autor.

## Desenho

- **Gravação:** um único método, `AuditLog.record!`, recebe a ação, o objeto, o autor e, se houver, a justificativa de intervenção. A data e a hora são as da gravação.
- **Autor sempre informado:** quem chama diz se foi uma pessoa ou o sistema. Assim, um indeferimento automático causado por um deferimento sai em nome do sistema, e não de quem deferiu.
- **Ações conhecidas:** o modelo aceita só os eventos do Quadro A.1 e a edição de termo de uso (decisão do autor de 2026-12-22). Uma ação desconhecida gera erro.
- **Rótulo:** cada modelo auditado diz como é identificado. Nesta issue: usuário, bloco e espaço. O subambiente leva o nome do ambiente, como em "Laboratório C3 / Estação 1".
- **Só inclusão:** o modelo recusa alterar e apagar um registro. A proteção contra acesso direto ao banco é externa à aplicação (RNF03).
- **Tudo ou nada:** a ação e o registro são gravados na mesma transação. Se a auditoria falhar, a ação é desfeita.
- **Privacidade:** o registro não tem campo para a justificativa de uso da solicitação (RNF09).
- **Carga de exemplo:** o `db:populate` passa a limpar a auditoria do banco local antes de apagar os usuários.

## Padrões da equipe aplicados

- `rails-domain-and-queries`: regra local no modelo; valor inválido falha de forma visível.
- `rails-testing-standards`: factories, um arquivo por assunto.

## Testes previstos

1. Grava autor, ação, objeto, rótulo, data e hora.
2. Aceita o sistema como autor.
3. Guarda a justificativa de intervenção.
4. Recusa uma ação fora da lista.
5. Recusa alterar um registro.
6. Recusa apagar um registro.
7. O rótulo continua legível depois que o objeto é excluído.
8. O rótulo do subambiente traz o nome do ambiente.
9. Se a auditoria falha, a ação é desfeita.
10. O `db:populate` roda com registros de auditoria no banco.

## Registro do que foi feito

| Data | O que foi feito | Resultado |
|---|---|---|
| 2026-12-24 | Leitura da issue, do Quadro A.1, dos padrões da equipe e dos controllers administrativos | Situação descrita acima |
| 2026-12-24 | Autor confirmou que cada issue registra os próprios eventos | A #121 entrega só a base |
| 2026-12-24 | 10 testes escritos antes do código | Falharam pelos motivos esperados |
| 2026-12-24 | `AuditLog.record!`, lista de ações, recusa de alteração e remoção, e rótulos de usuário, bloco e espaço | Os 10 testes passaram |
| 2026-12-24 | `db:populate` limpa a auditoria antes de apagar os usuários | A carga roda com registros no banco |

## Testes criados

| Arquivo | Testes | O que verificam |
|---|---|---|
| `test/models/audit_log/audit_log_record_test.rb` | 5 | Dados gravados, sistema como autor, justificativa, ação desconhecida e ação desfeita |
| `test/models/audit_log/audit_log_immutability_test.rb` | 2 | Recusa de alteração e de remoção |
| `test/models/audit_log/audit_log_label_test.rb` | 2 | Rótulo após exclusão e rótulo do subambiente |
| `test/lib/tasks/db/populate/populator_test.rb` | 1 | Carga de exemplo com auditoria no banco |

## Pontos para as próximas issues

- **Eventos sem um registro único.** A tabela exige um objeto afetado, mas a consulta à auditoria (RF18) e a edição do horário institucional (RF12) não têm um registro único. Definir o objeto na #127 e na #146.
- **Limite da recusa.** O modelo recusa alterar e apagar um registro. Comandos em massa do Rails, como o `delete_all` da carga de exemplo, não passam por essa regra; a aplicação não deve usá-los na auditoria.

## Verificação

- `bin/rails test`: 592 testes, 0 falhas (eram 582).
- `bin/rails test:system`: 85 testes, 0 falhas.
- RuboCop, ERB Lint, Brakeman, Bundler Audit e a auditoria do importmap: sem apontamentos.
