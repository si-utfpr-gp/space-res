# #124: Vínculo institucional dos usuários

- **Situação:** implementada, verificada e aprovada pelo autor em 2026-12-27.
- **Branch:** `feat/LuizGustavoSantiagoo/124-vinculo-institucional-dos-usuarios`, a partir da `ambientesutf`.
- **PR:** para a `ambientesutf`.
- **Requisitos:** RF19; RNF03, RNF09.

## Objetivo

Permitir que o administrador informe se cada usuário é discente, docente ou técnico-administrativo.

## Critérios de aceitação

- [x] Os vínculos aceitos são discente, docente e técnico-administrativo.
- [x] O registro e a edição geram auditoria.

Fora do escopo: efeito na deliberação (#140).

## Situação encontrada (2026-12-27)

- A coluna `users.institutional_link` existe desde a #120, aceita os três valores ou vazio, e o banco recusa os demais.
- `AuditLog` já aceita `institutional_link_registered` e `institutional_link_updated`.
- Nenhuma tela mostra nem altera o vínculo.
- `User#update_audited`, da #123, já grava a mudança e a auditoria juntas.

## Desenho

- **Edição do usuário:** campo "Vínculo institucional" depois do perfil, com "Não informado" e os três vínculos.
- **Auditoria:** informar pela primeira vez grava o registro; qualquer mudança posterior, inclusive apagar, grava a edição. Salvar sem mudar não grava.
- **Opcional:** a conta nova entra como usuário comum e sem vínculo; ninguém é obrigado a preencher.
- **Depois de salvar uma edição:** a pessoa continua na mesma tela, com os dados salvos e a mensagem de sucesso. Vale para as sete edições da administração: usuário, espaço, bloco, departamento, termo de uso, campus e motivo da indisponibilidade. Cadastro novo continua levando à lista ou à página do item. Quem revoga o próprio perfil de administrador vai ao Dashboard, porque perde o acesso à tela.
- **Privacidade (RNF09):** só o administrador vê e altera.

## Registro do que foi feito

| Data | O que foi feito | Resultado |
|---|---|---|
| 2026-12-27 | Leitura da issue, da especificação e do código | Situação e desenho acima |
| 2026-12-27 | O autor questionou a necessidade da issue, já que toda conta entra como usuário comum | Mantida só com o campo opcional, para cumprir o RF19 e a RN19; a lista de usuários não mostra o vínculo |
| 2026-12-27 | Testes escritos antes do código; depois, campo na edição e auditoria | Falharam pelos motivos esperados; suítes completas sem falhas no fim |
| 2026-12-27 | Na avaliação, o autor pediu que salvar uma edição não volte para a tela anterior | As sete edições da administração continuam na mesma tela |

## Testes

- Novos: cinco em `user_update_audited_test.rb`, quatro em `users_institutional_link_test.rb` e um em `manage_users_test.rb`.
- Adaptados: o texto da edição em `users_controller_test.rb` e o teste de celular, que também informa o vínculo.
- Adaptados à permanência na tela: os testes de edição dos sete controllers e os de navegador correspondentes. Nenhum teste novo.

## Verificação

- `bin/rails test`: 618 testes, 0 falhas (eram 609).
- Testes de sistema: 88, 0 falhas (eram 87).
- RuboCop, ERB Lint e Brakeman: sem apontamentos.

## Em aberto

- Como tratar, na deliberação, o solicitante sem vínculo informado: decidir na #140.
