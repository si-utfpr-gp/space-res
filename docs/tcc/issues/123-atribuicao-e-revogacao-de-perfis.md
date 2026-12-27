# #123: Atribuição e revogação de perfis

- **Situação:** concluída em 2026-12-27; aprovada pelo autor, mergeada e fechada.
- **Branch:** `feat/LuizGustavoSantiagoo/123-atribuicao-e-revogacao-de-perfis`, a partir da `ambientesutf`.
- **PR:** [#165](https://github.com/si-utfpr-gp/space-res/pull/165), mergeado na `ambientesutf`.
- **Requisitos:** RF15; RN08; RNF03.

## Objetivo

Permitir que o administrador atribua e revogue, na gestão de usuários, os perfis de responsável e de administrador.

## Critérios de aceitação

- [x] O administrador atribui e revoga cada perfil.
- [x] A revogação preserva os vínculos com ambientes.
- [x] As duas ações geram auditoria.

Fora do escopo: deliberação.

## Situação encontrada (2026-12-26)

- O perfil é um campo só (`users.role`), com três níveis cumulativos: usuário comum, responsável e administrador.
- A edição de usuário altera só o departamento e ignora o perfil. Dois testes garantem isso e precisarão mudar.
- A lista de usuários identifica só o administrador.
- `AuditLog` já aceita `role_assigned` e `role_revoked`, mas não guarda qual perfil mudou.
- Os vínculos com ambientes ficam em `space_responsibilities`, tabela separada do perfil.
- Nada impede o sistema de ficar sem administrador.

## Desenho

- **Tela:** campo "Perfil" na edição do usuário, junto do departamento. Não há tela nova. A lista passa a identificar também o responsável.
- **Perfil após a revogação:** o administrador escolhe o perfil de destino no próprio campo.
- **Último administrador:** o sistema recusa a mudança e explica o motivo no campo. A verificação trava os registros dos administradores, para que duas revogações simultâneas não deixem o sistema sem nenhum.
- **Próprio perfil:** um administrador pode revogar o seu, se restar outro. Ele perde a área administrativa na hora e volta ao Dashboard.
- **Auditoria:** as ações `role_assigned` e `role_revoked`, ainda sem uso, dão lugar a quatro: atribuição e revogação do perfil de responsável, e as mesmas do perfil de administrador. Como os perfis são cumulativos, ir de usuário comum para administrador grava as duas atribuições, e a volta grava as duas revogações. Não muda o banco.
- **Tudo ou nada:** a mudança e a auditoria são gravadas na mesma transação. Salvar sem mudar o perfil não gera registro.
- **Vínculos:** nada é apagado em `space_responsibilities`.

### Alternativas

- **Campo na edição (escolhida):** reaproveita a tela que existe e resolve o perfil de destino.
- **Botões na lista, como "Tornar responsável":** um clique a menos, mas enchem a tabela no celular e facilitam o engano.

### Protótipo

[Perfis de usuários (#123)](https://claude.ai/artifact/8jjjdTtthbmPxFUWHaTQNV): lista, edição e recusa do último administrador, em computador e celular.

## Testes previstos

1. O administrador atribui o perfil de responsável.
2. O administrador atribui o perfil de administrador.
3. O administrador revoga o perfil de responsável.
4. O administrador revoga o perfil de administrador, passando a pessoa para responsável ou para usuário comum.
5. A revogação preserva os vínculos com ambientes.
6. Cada atribuição e cada revogação grava a auditoria, com o autor e o perfil.
7. Salvar sem mudar o perfil não grava auditoria.
8. Se a auditoria falha, o perfil não muda.
9. O último administrador não pode ser revogado, e a tela mostra o motivo.
10. Duas revogações simultâneas não deixam o sistema sem administrador.
11. O administrador que revoga o próprio perfil volta ao Dashboard e perde a área administrativa.
12. Um perfil inexistente é recusado.
13. A lista identifica o responsável e o administrador.
14. No navegador, o administrador muda o perfil de uma pessoa e vê o resultado na lista, também no celular.

Mudam dois testes atuais, que garantiam que a edição ignorava o perfil. O que recusa o usuário comum tentando mudar o próprio perfil continua.

## Registro do que foi feito

| Data | O que foi feito | Resultado |
|---|---|---|
| 2026-12-26 | Leitura da issue, dos padrões da equipe e do código de usuários e auditoria | Situação descrita acima |
| 2026-12-26 | Autor decidiu impedir a revogação do último administrador | O sistema recusa e explica o motivo |
| 2026-12-26 | Protótipo no Claude Design, com base no aprovado na #122 | Aguardando a aprovação do autor |
| 2026-12-26 | Autor autorizou criar, para ver o resultado depois | Início do código |
| 2026-12-26 | Testes escritos antes do código | Falharam pelos motivos esperados |
| 2026-12-26 | Campo "Perfil", recusa do último administrador, auditoria e identificação na lista | Suítes completas sem falhas |
| 2026-12-26 | O teste de concorrência passava mesmo sem a trava: quando um administrador revoga o outro, a própria auditoria já bloqueia | Trocado pelo caso em que cada um revoga o próprio perfil; sem a trava, ele falha |
| 2026-12-27 | Na avaliação, o autor apontou que o administrador entrava na tela geral, e não direto no campus | Corrigido: o login leva à área administrativa, que abre direto no campus quando só existe um |
| 2026-12-27 | O autor pediu que, depois de entrar, o sistema seja só o de Guarapuava, sem sinal de outros campi | Menu único, sem nome de campus nas telas e sem a camada "Área administrativa" |
| 2026-12-27 | O autor aprovou o resultado e pediu o envio ao GitHub e o merge | Um commit para os perfis, testado sozinho, um para o menu único e um para a documentação |

## O que foi implementado

- **`User#update_audited`:** grava a mudança e a auditoria na mesma transação, com os administradores travados.
- **Validação no modelo:** o último administrador não perde o perfil por nenhum caminho que passe pelas validações.
- **`AuditLog`:** quatro ações no lugar das duas genéricas.
- **Tela de edição:** campo "Perfil", com explicação. Quem revoga o próprio perfil de administrador volta ao Dashboard.
- **Lista:** identifica responsável e administrador.
- **Entrada do administrador:** o login leva à área administrativa. Com um só campus, ela abre direto nele; com nenhum ou vários, mostra a lista de campi.
- **Menu único:** o menu separado do campus e o seletor saíram. O menu principal ganhou a seção "Administração", com Visão geral, Espaços, Blocos, Departamentos, Usuários e Termos de uso.
- **Campus fora das telas:** o nome saiu de títulos, trilhas, textos e formulários, e os botões de editar e excluir campus saíram da visão geral. As telas, as rotas e os endereços por campus continuam, para a fase de multicampi.
- **Departamento do usuário:** lista simples, sem agrupar por campus.

## Testes

- Novos: `user_update_audited_test.rb` (7), `user_concurrent_revocation_test.rb` (1), `users_roles_test.rb` (11) e um em `manage_users_test.rb`.
- Adaptados: textos e o teste de dados ignorados em `users_controller_test.rb`; perfil no teste de celular. Removido o que impedia mudar o perfil de um administrador.
- Entrada do administrador: seis testes novos, no login, na área administrativa e no navegador. Os testes da lista de campi passaram a criar dois campi.
- Menu único: três testes novos em `main_menu_test.rb`, um deles percorre 17 telas e confere que nenhuma cita o campus. Saíram os testes do seletor, do menu do campus, dos botões de campus e do agrupamento de departamentos.

## Verificação

- `bin/rails test`: 609 testes, 0 falhas (eram 604).
- Testes de sistema: 87, 0 falhas (eram 92).
- RuboCop, ERB Lint, Brakeman, Bundler Audit e a auditoria do importmap: sem apontamentos.
