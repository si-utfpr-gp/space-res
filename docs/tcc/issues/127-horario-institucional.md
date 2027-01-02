# #127: Horário institucional e períodos de aula

- **Situação:** código pronto em 2027-01-01, só na máquina do autor; aguarda a avaliação dele.
- **Branch:** `feat/LuizGustavoSantiagoo/127-horario-institucional`, a partir da `ambientesutf`.
- **PR:** para a `ambientesutf`.
- **Requisitos:** RF12; RN16; RNF03.

## Objetivo

Permitir que o administrador marque os períodos de aula com funcionamento regular em cada dia da semana, para o sistema saber se um período está dentro ou fora do horário institucional.

## Critérios de aceitação

- [x] O administrador registra e edita os períodos de cada dia da semana.
- [x] O sistema classifica um período como dentro ou fora do horário institucional.
- [x] Sem horário registrado, todo período está fora.
- [x] O registro e a edição geram auditoria.

Fora do escopo: exigência de supervisão (#140) e cadastro dos próprios períodos (se sobrar tempo).

## Situação encontrada (2026-12-28)

- A tabela `institutional_schedule_slots` existe desde a #120, com dia (0 a 6) e período, sem repetição. O modelo está vazio e nenhuma tela o usa.
- `AuditLog` já aceita `institutional_schedule_registered` e `institutional_schedule_updated`.
- Os 17 períodos e seus horários estão em `Reservations::ScheduleForm::TIME_SLOTS`.

## Desenho proposto

- **Tela:** item "Horário institucional" no menu da administração, com uma grade de períodos por dia e um único Salvar. Atalhos marcam um turno inteiro do dia. No celular, um dia por vez.
- **Dias:** de segunda a domingo.
- **Classificação:** uma consulta no modelo responde se o período de uma data está dentro do horário; sem nada marcado, está fora.
- **Auditoria:** um registro por gravação com mudança, tendo o campus como objeto. Partindo do vazio é registro; depois, edição.

- **Protótipo:** https://claude.ai/artifact/YUiQ9QSe7i4h934TedfuJM (computador, tablet e celular).

## Decisões do autor (2026-12-29)

- Os períodos são as aulas de 50 minutos da grade oficial da UTFPR, com os nomes de M1 a N5 e os dias numerados de segunda [2] a sábado [7].
- A grade inclui sábado e domingo.
- Protótipo aprovado. A tela é editável à mão e o código deve permitir, no futuro, uma integração que busque os horários automaticamente. Ainda não se sabe por onde ela será feita.

## Preparo para a integração futura

- **Uma única porta de entrada:** um método do modelo recebe a grade inteira (dia e período), valida, substitui a anterior e registra a auditoria, tudo junto. A tela usa esse método; a integração usará o mesmo.
- **Autor:** na tela, o administrador; na integração, o sistema (o `AuditLog` já aceita autor vazio).
- **Períodos em um só lugar:** a lista de M1 a N5 com os horários sai do formulário de reserva para um arquivo próprio, usado pelas duas telas.
- **Fora desta issue:** a conexão, a agenda de busca e a regra de quem prevalece quando a busca e a edição à mão divergirem.

## Corrigido no código

- O N3 estava de 20:20 a 21:10; o oficial é de 20:30 a 21:20. A lista agora fica em `ClassPeriod`. Os outros 16 períodos conferem.

## Registro do que foi feito

| Data | O que foi feito | Resultado |
|---|---|---|
| 2026-12-28 | Leitura da issue, da especificação e do código | Situação e desenho acima |
| 2026-12-29 | Conferência dos horários com a grade oficial e protótipo no Claude Design | Um horário a corrigir (N3); aguarda aprovação |
| 2026-12-29 | Protótipo aprovado; desenho preparado para uma integração futura | Aguarda a aprovação da lista de testes |
| 2027-01-01 | Código: `ClassPeriod`, `InstitutionalScheduleSlot.replace_all` e `.covers?`, tela, menu e testes | Aguarda a avaliação do autor |
| 2027-01-01 | Pedido do autor: notificações de todo o sistema no canto superior direito, com botão de fechar | Feito, com testes |
| 2027-01-01 | Pedido do autor: forma melhor de escolher dias e horários no celular. Protótipo refeito: dias em botões com a contagem, períodos em blocos de duas colunas, repetir de segunda a sexta e Salvar fixo embaixo | Protótipo aprovado e código pronto; aguarda a avaliação do autor |
| 2027-01-01 | Pedido do autor: card branco atrás de cada grupo de botões, no celular e no computador | Feito |
| 2027-01-01 | Pedido do autor: fundo branco no cabeçalho da página (caminho, título e descrição). Feito no componente comum, vale para todas as páginas | Aguarda a avaliação do autor |
| 2027-01-01 | Pedido do autor: um único card por página, com o cabeçalho e o conteúdo, em vez de vários. Feito no layout, vale para todas as páginas; as partes são separadas por linhas | Aguarda a avaliação do autor |

## Diferenças em relação ao protótipo

- A página inteira fica em um só card branco.
- A grade se adapta à largura que tem, não ao aparelho: num tablet com o menu aberto, mostra um dia por vez; com o menu recolhido, os sete dias.
- Depois de salvar no celular, o dia escolhido continua aberto.

## Limites conhecidos

- O horário é um só para o sistema todo, como os dados atuais; a separação por campus fica com o multicampi.
- Dois administradores salvando ao mesmo tempo: vale a última gravação, e as duas ficam na auditoria.
