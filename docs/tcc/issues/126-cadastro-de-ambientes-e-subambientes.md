# #126: Cadastro de ambientes e subambientes

- **Situação:** concluída em 2026-12-28; PR #168 na `ambientesutf`.
- **Branch:** `feat/LuizGustavoSantiagoo/126-cadastro-de-ambientes-e-subambientes`, a partir da `ambientesutf`.
- **PR:** para a `ambientesutf`.
- **Requisitos:** RF11; RN05, RN13, RN17 a RN19; RNF03.

## Objetivo

Permitir que o administrador cadastre e edite ambientes, com bloco, categoria e parâmetros de reserva, e os divida em subambientes.

## Critérios de aceitação

- [x] O ambiente exige bloco ativo e uma das cinco categorias.
- [x] O subambiente exige ambiente ativo, herda a categoria e não se subdivide.
- [x] Cada espaço tem antecedência mínima, supervisão, condições técnicas e acompanhamento próprios.
- [x] O cadastro e a edição geram auditoria.

Fora do escopo: efeito dos parâmetros na solicitação e na deliberação.

## Situação encontrada (2026-12-27)

- As colunas de categoria, ambiente pai e parâmetros existem desde a #120, e `AuditLog` já aceita `space_created` e `space_updated`. Nenhuma tela as usa.
- O formulário aceita espaço sem bloco, sem termo e em bloco inativo, e ainda tem departamento e "precisa de aprovação".
- Não há tela de subambiente. A lista de espaços mostraria os subambientes misturados e "Sem bloco".

## Já decidido antes

- Subambiente com modelo próprio do TCC, sem a tabela da #62 (2026-12-22).
- Bloco e termo de uso obrigatórios no ambiente; o subambiente usa os do ambiente (2026-12-22).
- Aprovação opcional e departamento ficam fora do TCC (2026-12-22).

## Desenho proposto

- **Subambientes (decisão do autor em 2026-12-27):** cadastrados dentro da página do ambiente, por quantidade. "Estação" e 4 criam da Estação 1 à Estação 4; se já houver quatro, continua da Estação 5. Quantidade 1 com nome novo usa o nome como foi escrito. Limite de 50 por vez.
- **Parâmetros e descrição:** iguais para todos os criados juntos, começando com os valores do ambiente; cada subambiente pode ser editado depois.
- **Edição independente (autor, 2026-12-27):** cada subambiente tem página e formulário próprios; editar um não altera os outros.
- **Ambiente:** bloco ativo, categoria e termo obrigatórios. Saem do formulário o departamento, "precisa de aprovação" e "Sem bloco".
- **Lista:** só ambientes, com a quantidade de subambientes e filtro por categoria.
- **Tamanhos (autor, 2026-12-28):** nome com até 50 caracteres e descrição com até 255.
- **Botões da página (autor, 2026-12-28):** preenchidos, azuis e o Excluir vermelho, sem borda.
- **Nome na tela:** "Ambientes" no lugar de "Espaços", como no TCC.

## Protótipo

[Ambientes e subambientes (#126)](https://claude.ai/artifact/U9267rnCuxr7DtyTgEb7d8): lista, formulário, página do ambiente, janela de adicionar, página e edição do subambiente, em computador e celular.

## Plano

1. **Modelo:** categoria, termo e bloco ativo exigidos ao cadastrar e editar pelas telas (`save_audited`, contexto `:registration`); subambiente só em ambiente não desativado e nunca dentro de outro subambiente; antecedência de 0 a 8760 horas; auditoria de cadastro e edição.
2. **Criação por quantidade:** `Space#next_subspace_names` numera, e `Admin::SubspacesForm` valida e grava tudo numa transação: ou todos, ou nenhum.
3. **Telas:** lista só de ambientes, formulários de ambiente e de subambiente, página com a seção de subambientes e janela de adicionar com prévia.
4. **Textos:** "Ambiente" no lugar de "Espaço" na administração.

As exigências valem no cadastro e na edição, e não em toda gravação, porque os espaços antigos sem categoria ainda precisam poder ser desativados. Por isso, também, a restrição no banco fica para quando não houver mais dados incompletos.

## Testes previstos

- **Modelo:** exigências do ambiente; bloco inativo recusado, mas mantido na edição de quem já está nele; subambiente em ambiente desativado e dentro de subambiente recusados; limites da antecedência; auditoria com autor; numeração (começo, continuação, nome único, maiúsculas).
- **Criação por quantidade:** 1, 20 e limites 0, 51 e texto; nome repetido; nada gravado quando um falha.
- **Controllers:** formulários, criação, edição independente de um subambiente, campos proibidos ignorados, acesso e campus, lista e filtro por categoria, exclusão de ambiente com subambientes recusada.
- **Navegador:** cadastrar ambiente, adicionar 20 com prévia, editar só um, erro na janela, celular de 320 px.

## Verificação (2026-12-28)

- `bin/rails test`: 700 testes, sem falhas. `bin/rails test:system`: 95 testes, sem falhas.
- RuboCop, ERB Lint e Brakeman sem avisos.
- Telas conferidas em imagens, em computador e em celular.

## Limites conhecidos

- Os espaços antigos sem categoria, termo ou bloco continuam funcionando; os dados que faltam são pedidos na próxima edição.
- Excluir um ambiente com subambientes é recusado, com aviso. A exclusão completa e a proteção do histórico são da #130.
- Desativar um ambiente ainda não altera a situação dos subambientes (#129).

## Registro do que foi feito

| Data | O que foi feito | Resultado |
|---|---|---|
| 2026-12-27 | Leitura da issue, da #62, da especificação e do código | Situação acima |
| 2026-12-27 | O autor escolheu criar por quantidade, dentro do ambiente | Desenho e protótipo acima, aguardando a aprovação |
| 2026-12-27 | O autor aprovou a criação por quantidade, pediu edição independente e autorizou o código direto | Página do subambiente incluída no protótipo; plano acima |
| 2026-12-27 | Implementação do plano, com testes | Critérios atendidos |
| 2026-12-27 | Conferência visual | Mensagens próprias para o subambiente; "espaços" trocado por "ambientes" também em termos de uso e usuários |
| 2026-12-27 | O autor avaliou e aprovou | Commit e PR para a `ambientesutf` |
| 2026-12-28 | Ajustes pedidos pelo autor: botões da página, nome com até 50 e descrição com até 255 caracteres | Testes dos limites no modelo, nos formulários e no navegador |
