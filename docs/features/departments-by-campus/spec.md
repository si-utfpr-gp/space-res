# Departamentos por campus — Especificação

Issue: #90 — Departamento por campus

Status: aprovada pelo desenvolvedor em 2026-12-04, com as propostas D4 a D6. O professor respondeu as
decisões em aberto da Issue (D1 a D3) em 2026-12-04.

Referências: o fluxo C4 e os protótipos aprovados na #89
([`../admin-area-by-campus/`](../admin-area-by-campus/spec.md)), a página do campus da #99
([`../campus-pages/`](../campus-pages/spec.md)) e o cadastro de departamentos da #58
([`../departments/`](../departments/spec.md)).

## Objetivo

Vincular cada departamento a um campus, porque os responsáveis por um departamento podem ser
diferentes em cada campus. O cadastro de departamentos sai do endereço solto `/admin/departments` e
passa para dentro da página do campus, como os blocos e os espaços na #99.

## Escopo

- Campus de cada departamento, que vem da página em que ele foi cadastrado.
- Departamentos dentro da página do campus: listagem, cadastro, edição e exclusão, sem o campo
  Campus.
- Item Departamentos no menu do campus, resumo na visão geral e contagem no cartão do campus na
  entrada.
- Nome do departamento único dentro do campus, e não mais no sistema todo.
- Departamento responsável por um espaço sempre do campus do espaço. O formulário de espaço lista só
  os departamentos do campus.
- Exclusão de campus recusada enquanto ele tiver departamentos.
- Formulário e listagem de usuários com o campus de cada departamento (D2).
- Departamentos de exemplo do `populate` no campus Guarapuava.

## Atores

- **Visitante:** não autenticado.
- **Usuário comum:** autenticado, sem perfil de administrador.
- **Administrador geral:** autenticado, com o perfil de administrador da #55. Como na #99, é o único
  que acessa a área administrativa, e administra todos os campi. O administrador de campus chega com a
  #93.

## Fluxos

**F1. Cadastrar os departamentos que respondem pelos espaços (C4 da #89)**

- **Quem:** o administrador. Com a #93, também o administrador do campus.
- **Objetivo:** ter os departamentos do campus prontos para escolher como responsáveis pelos espaços.
- **Início:** página do campus › "Cadastrar" no resumo de departamentos, ou menu Departamentos ›
  "Novo departamento".
- **Ações:** informa o nome e salva.
- **Regras:** o campus é o da página e não muda depois (D3). O nome é único dentro do campus.
- **Resultado:** volta para a listagem de departamentos do campus com "Departamento cadastrado com
  sucesso." O departamento passa a aparecer no formulário de espaço daquele campus, e só nele.

**F2. Escolher o departamento responsável por um espaço**

- **Quem:** o administrador.
- **Início:** Espaços › "Novo espaço", ou "Editar" num espaço.
- **Ações:** escolhe o departamento numa lista que traz só os do campus, com a dica "Só aparecem os
  departamentos deste campus."
- **Resultado:** o espaço fica com o departamento. Um departamento de outro campus enviado direto,
  sem passar pela tela, é recusado.

**F3. Definir o departamento de um usuário**

- **Quem:** o administrador.
- **Início:** a tela de usuários, aberta pelo endereço, como depois da #99.
- **Ações:** escolhe o departamento numa lista agrupada por campus (D2).
- **Resultado:** a listagem de usuários mostra o departamento com o campus, para distinguir dois
  departamentos de mesmo nome.

## Histórias de usuário

- Como administrador, quero cadastrar os departamentos dentro da página do campus, sem escolher o
  campus.
- Como administrador, quero cadastrar o mesmo nome de departamento, como "Biblioteca", em campi
  diferentes, porque cada campus tem os seus responsáveis.
- Como administrador, quero que o formulário de espaço mostre só os departamentos do campus, para não
  escolher o de outro campus por engano.
- Como administrador, quero ver na entrada e na visão geral do campus quantos departamentos ele tem.

## Requisitos funcionais

1. **RF1 — Listagem.** `/admin/campi/:id/departments` tem o título "Departamentos", o subtítulo
   "Gerencie os departamentos do campus <nome>, que respondem pelos espaços e liberam as reservas." e
   o botão "Novo departamento". A tabela mostra só os departamentos do campus, em ordem alfabética,
   com a coluna Nome e as ações Editar e Excluir. Sem departamentos, informa "Nenhum departamento
   cadastrado neste campus."
2. **RF2 — Cadastro e edição.** O formulário pede só o nome. O subtítulo diz o campus ("Preencha as
   informações do novo departamento do campus <nome>."). Ao salvar, o administrador volta para a
   listagem de departamentos do campus com a mensagem de confirmação. Com erro, o formulário continua
   preenchido, com a mensagem junto ao campo.
3. **RF3 — Exclusão.** Pede confirmação ("Excluir o departamento <nome>?"). Um departamento com
   espaços ou usuários vinculados continua sem poder ser excluído, com a mensagem atual.
4. **RF4 — Menu do campus.** O item Departamentos entra depois de Blocos, como nos protótipos da #89,
   e fica destacado nas páginas de departamentos. O seletor de campus, a partir delas, abre a listagem
   de departamentos do campus escolhido (D4 da #99).
5. **RF5 — Visão geral.** "Cadastros do campus" ganha o resumo de Departamentos, depois do de Blocos,
   com a quantidade, a frase "Respondem pelos espaços e liberam as reservas." (D5), "Ver todos" e
   "Cadastrar". Sem departamentos, informa "Nenhum departamento cadastrado."
6. **RF6 — Cartão do campus.** O cartão da entrada mostra a quantidade de departamentos, depois da de
   blocos.
7. **RF7 — Formulário de espaço.** O campo "Departamento responsável" lista "Sem departamento" e os
   departamentos do campus, em ordem alfabética, com a dica "Só aparecem os departamentos deste
   campus.", como no protótipo da #89.
8. **RF8 — Usuários (D2).** No formulário do usuário, o campo Departamento agrupa os departamentos
   por campus: um grupo por campus, em ordem alfabética, com os departamentos dele em ordem
   alfabética. A listagem de usuários mostra o departamento seguido do campus, como "Biblioteca
   (Guarapuava)".
9. **RF9 — Hierarquia e navegação.** Toda página tem título, subtítulo e trilha: Dashboard › Área
   administrativa › <campus> › Departamentos › Novo ou Editar.
10. **RF10 — Endereços antigos (D4).** `/admin/departments` e os endereços abaixo dele deixam de
    existir, sem redirecionamento.
11. **RF11 — Celular.** As telas funcionam no celular a partir de 320 px, sem rolagem horizontal,
    mesmo com nomes longos, e as ações continuam fáceis de tocar.
12. **RF12 — Populate.** Popular o banco local cria os 25 departamentos de exemplo no campus
    Guarapuava. Os espaços de exemplo e o usuário de demonstração usam os departamentos de Guarapuava.

## Regras de negócio

- **RN1 — Campus do endereço.** O campus de um departamento novo é o do endereço da página. O
  formulário não tem o campo Campus, e um campus enviado no formulário é ignorado. Trocar o campus no
  endereço só é aceito se o usuário pode administrar aquele campus (D1 da #99).
- **RN2 — Campus fixo (D3).** O campus de um departamento não muda depois do cadastro. Um envio direto
  com outro campus não muda o campus do departamento. Um departamento cadastrado no campus errado é
  excluído e cadastrado de novo no campus certo.
- **RN3 — Nome único no campus.** Dois departamentos do mesmo campus não podem ter o mesmo nome. A
  comparação continua a da #58: ignora maiúsculas e minúsculas, acentos, cedilha, espaços e
  pontuação. O nome repetido é recusado com "Já existe um departamento com este nome neste campus."
  Campi diferentes podem ter departamentos com o mesmo nome.
- **RN4 — Departamento do espaço.** O departamento responsável por um espaço precisa ser do campus do
  espaço. Um envio direto com um departamento de outro campus é recusado com "Selecione um
  departamento deste campus."
- **RN5 — Isolamento.** As páginas de departamentos de um campus mostram e alteram só os
  departamentos dele. Um departamento de outro campus não abre pelo endereço de um campus (HTTP 404),
  em nenhuma ação: editar, atualizar ou excluir.
- **RN6 — Exclusão de campus.** Um campus com departamentos não pode ser excluído, como já acontece com
  blocos e espaços: "Não é possível excluir o campus porque ele tem departamentos cadastrados.
  Exclua-os antes." A mensagem cita o primeiro cadastro que impede a exclusão, na ordem blocos,
  espaços e departamentos.
- **RN7 — Exclusão de departamento.** Continua recusada enquanto o departamento tiver espaços ou
  usuários vinculados, com a mensagem atual.
- **RN8 — Departamento do usuário (D2).** Pode ser de qualquer campus. O usuário continua com um único
  departamento até a PR do vínculo dos usuários (D9 da #99).
- Todo texto de interface é traduzido em português do Brasil.

## Regras de acesso

- Seguem as regras da #55 e da #99: só o administrador geral acessa a área administrativa, incluindo
  as páginas de departamentos do campus e a tela de usuários.
- A permissão é verificada no servidor em todo endereço e ação, inclusive nos envios feitos
  diretamente, sem passar pela tela.
- Um usuário comum recebe HTTP 403 em qualquer endereço de departamentos, mesmo de um campus que não
  existe, e nenhum dado é alterado.
- Um visitante é direcionado para a autenticação, e nenhum dado é alterado.
- Para o administrador, um campus inexistente no endereço responde HTTP 404, assim como um
  departamento inexistente ou de outro campus.

## Critérios de aceitação

| ID | Critério (da Issue) | Requisitos e regras |
| --- | --- | --- |
| CA1 | O cadastro de departamentos fica dentro da página do campus, sem o campo Campus, e o formulário de espaço lista só os departamentos do campus. | RF1–RF7, RF9–RF11, RN1, RN2, RN5, RN7 |
| CA2 | O mesmo nome é aceito em campi diferentes e recusado no mesmo campus. | RN3 |
| CA3 | Um espaço com um departamento de outro campus é recusado. | RN4 |
| CA4 | A exclusão de um campus com departamentos é recusada com mensagem explicando o motivo. | RN6 |
| CA5 | O `populate` cria departamentos vinculados a um campus. | RF12 |
| CA6 | Existem testes automatizados para as validações e o controle de acesso. | Todos |

A decisão D2 não tem critério na Issue. A verificação dela fica nos cenários e nos testes da tela de
usuários.

## Cenários

### Positivos

- Com Guarapuava (25 departamentos) e Pato Branco (sem departamentos), o administrador vê na entrada
  "Departamentos 25" no cartão de Guarapuava e "Departamentos 0" no de Pato Branco.
- Na visão geral de Guarapuava, o resumo de Departamentos mostra 25, a frase do resumo, "Ver todos" e
  "Cadastrar".
- Em Departamentos de Guarapuava, ele vê só os de Guarapuava, em ordem alfabética, com o item
  Departamentos destacado no menu.
- Cadastra "Biblioteca" em Pato Branco, sem escolher o campus, e volta para a listagem de Pato Branco
  com "Departamento cadastrado com sucesso." Guarapuava continua com a sua "Biblioteca".
- No formulário de espaço de Pato Branco, a lista de departamentos traz "Sem departamento" e
  "Biblioteca", e a dica "Só aparecem os departamentos deste campus."
- Na listagem de departamentos de Guarapuava, escolhe Pato Branco no seletor e vê a listagem de
  departamentos de Pato Branco.
- Renomeia um departamento e volta para a listagem com a mensagem de confirmação.
- Exclui um departamento sem espaços nem usuários, depois de confirmar.
- Na edição de um usuário, o campo Departamento mostra os grupos Guarapuava e Pato Branco. Ele escolhe
  "Biblioteca" de Pato Branco, e a listagem de usuários mostra "Biblioteca (Pato Branco)".
- Depois de popular o banco local, Guarapuava tem os 25 departamentos, e o Laboratório de Informática
  C3 tem a Coordenadoria de Tecnologia da Informação de Guarapuava.

### Negativos

- Cadastrar "BIBLIOTECA" em Guarapuava, que já tem "Biblioteca", é recusado com "Já existe um
  departamento com este nome neste campus."
- Um envio direto de espaço de Guarapuava com um departamento de Pato Branco é recusado com
  "Selecione um departamento deste campus."
- Um envio direto de cadastro pelo endereço de Guarapuava, com o campus Pato Branco no formulário,
  cria o departamento em Guarapuava.
- Um envio direto da edição de um departamento de Guarapuava com o campus Pato Branco grava o nome e
  deixa o departamento em Guarapuava.
- Pelo endereço de Guarapuava, editar, atualizar ou excluir um departamento de Pato Branco responde
  HTTP 404 e não altera nada.
- Excluir um departamento com espaços é recusado com "Não é possível excluir o departamento porque
  ele tem espaços vinculados. Troque ou remova o departamento desses espaços antes."
- Excluir Pato Branco, que só tem departamentos, mantém o campus e mostra "Não é possível excluir o
  campus porque ele tem departamentos cadastrados. Exclua-os antes."
- Um usuário comum abre qualquer tela de departamentos ou envia um formulário direto e recebe HTTP
  403, sem alteração nos dados.
- Um visitante é direcionado para a autenticação, sem alteração nos dados.
- `/admin/departments` responde como página não encontrada.

### Limite

- Num campus sem departamentos, a listagem informa "Nenhum departamento cadastrado neste campus.", o
  resumo informa "Nenhum departamento cadastrado.", o cartão mostra 0 e o campo do formulário de
  espaço só oferece "Sem departamento".
- "Biblioteca" em Guarapuava e "BIBLIOTECA" em Pato Branco são aceitos.
- Salvar um departamento só trocando maiúsculas, acentos ou espaços do nome é válido.
- Um nome longo quebra a linha na tabela, no resumo e no formulário, sem rolagem lateral em 320 px.
- Singular e plural: o cartão e o resumo mostram só o número, como os de blocos.

## Decisões

D1 a D3 vieram da Issue e foram respondidas pelo professor em 2026-12-04. D4 a D6 foram propostas
desta especificação, aprovadas pelo desenvolvedor em 2026-12-04.

| # | Pergunta | Decisão |
| --- | --- | --- |
| D1 | Os departamentos já cadastrados passam para qual campus? | Nenhum: não precisam ser levados para um campus. Como o sistema não está em produção, os bancos são recriados e populados de novo depois da mudança. A proposta de levar cada departamento para o campus dos seus espaços foi descartada. |
| D2 | O departamento de um usuário (#59) precisa ser de um campus específico? | Não nesta Issue. O usuário continua com um único departamento, de qualquer campus. Para distinguir departamentos de mesmo nome, o formulário do usuário agrupa os departamentos por campus, e a listagem de usuários mostra o campus ao lado do departamento. O vínculo dos usuários com campi e departamentos, n:n e com datas (D9 da #99), fica para a PR dos vínculos, que substitui este campo. |
| D3 | O campus de um departamento pode ser trocado depois do cadastro? | Não, como os blocos e os espaços (#92 e #99). Um departamento no campus errado é excluído e cadastrado de novo. Trocar o campus deixaria os espaços do departamento com um responsável de outro campus (RN4). |
| D4 | Os endereços antigos de departamentos deixam de existir? | Proposta: sim, sem redirecionamento, como os de blocos e espaços (D3 da #99). |
| D5 | O que o resumo de departamentos da visão geral descreve? | Proposta: a frase dos protótipos da #89, "Respondem pelos espaços e liberam as reservas.", e não os nomes, como no resumo de blocos: com 25 departamentos, a lista de nomes ficaria longa demais. |
| D6 | As telas novas precisam de protótipo? | Proposta: não. O item do menu, o resumo, a contagem no cartão e a dica do formulário de espaço já estão nos protótipos aprovados da #89, e a listagem e o formulário seguem os de blocos, como diz a nota da #89. O agrupamento por campus na tela de usuários é a única mudança fora dos protótipos. |

## Checklist de usabilidade

- [ ] A pessoa entende o que fazer sem ajuda: o resumo de departamentos tem "Ver todos" e
  "Cadastrar", e o menu do campus tem o item Departamentos.
- [ ] A informação aparece no momento certo: o subtítulo diz o campus, e a dica do formulário de espaço
  diz que só aparecem os departamentos dele.
- [ ] Os erros são evitados e as restrições explicadas: o campus vem da página; os departamentos de
  outro campus nem aparecem no formulário de espaço; as exclusões recusadas explicam o motivo e o que
  fazer.
- [ ] Sem passos desnecessários: o formulário de departamento pede só o nome.
- [ ] Consistente com o resto do sistema: mesmo cabeçalho, trilha, menu, botões, mensagens e tabela
  das telas de blocos.

## Fora do escopo

- Administração por campus (#93).
- Termos de uso por campus (#91).
- O vínculo dos usuários com campi e departamentos, n:n e com datas (D9 da #99), que substitui o
  departamento único do usuário.
- Mover departamentos entre campi (D3).
- Levar os departamentos já cadastrados para um campus (D1): os bancos são recriados e populados de
  novo.
- Filtros e paginação da listagem de departamentos.
- Liberação das reservas pelos departamentos.
- Outros campi de exemplo no `populate`.
