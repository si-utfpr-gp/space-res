# #128: Vínculo de responsáveis a ambientes

- **Situação:** código pronto em 2027-01-02; em revisão no PR.
- **Branch:** `feat/LuizGustavoSantiagoo/128-vinculo-de-responsaveis-a-ambientes`, a partir da `ambientesutf`.
- **PR:** para a `ambientesutf`.
- **Requisitos:** RF16; RN08; RNF02, RNF03.

## Objetivo

Permitir que o administrador indique quem responde por cada ambiente e, com ele, pelos seus subambientes.

## Critérios de aceitação

- [x] Um ambiente aceita um ou mais responsáveis.
- [x] É responsável designado ativo quem tem o perfil e o vínculo.
- [x] A responsabilidade alcança os subambientes.
- [x] A vinculação e a desvinculação geram auditoria.

Fora do escopo: telas de deliberação.

## Situação encontrada (2027-01-02)

- A tabela `space_responsibilities` e o modelo `SpaceResponsibility` existem desde a #120, com índice que impede repetir a mesma pessoa no mesmo ambiente.
- `AuditLog` já aceita `responsible_linked` e `responsible_unlinked`; a exclusão de bloco já registra a desvinculação.
- Nenhuma tela cria ou remove vínculos, e o modelo não impede ligar alguém a um subambiente.
- Não há consulta que diga quem é responsável ativo.

## Desenho proposto

- **Tela:** seção "Responsáveis" na página do ambiente, com a lista, "Vincular responsável" e "Desvincular". Na página do subambiente, a mesma lista, só para leitura.
- **Quem pode ser vinculado:** quem tem o perfil de responsável ou de administrador, conforme o modelo de domínio.
- **Perfil revogado:** o vínculo continua na lista, marcado como sem efeito, e volta a valer se o perfil for devolvido (RN08).
- **Sem responsável ativo:** a página avisa que os administradores decidem (RN11).
- **Protótipo:** https://claude.ai/artifact/CW5DpuQCTSpBybLWpkx6gi (computador, tablet, celular e subambiente).

## Decisões do autor (2027-01-02)

- Página aprovada, com o botão Editar em amarelo e o Desativar em cinza.

## Como ficou no código

- `SpaceResponsibility#link` e `#unlink` gravam o vínculo e a auditoria juntos. O modelo recusa pessoa repetida, pessoa sem o perfil e subambiente.
- `Space#active_responsibles` diz quem é responsável ativo, também para um subambiente. A deliberação (#138, #142) usará esse método.
- A confirmação de desvincular é a do navegador, como nas outras ações da página; no protótipo era uma janela própria.
- Excluir um ambiente agora desfaz antes os vínculos dele, com auditoria. Sem isso, a exclusão daria erro. A auditoria da própria exclusão fica na #130.

## Registro do que foi feito

| Data | O que foi feito | Resultado |
|---|---|---|
| 2027-01-02 | Leitura da issue, da especificação e do código; protótipo no Claude Design | Aguarda aprovação |
| 2027-01-02 | Página aprovada com dois ajustes de cor; código e testes | 738 testes unitários e 104 de sistema sem falhas; aguarda a avaliação do autor |
