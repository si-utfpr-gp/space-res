# AmbientesUTF — especificação aprovada (TCC 1)

Transcrição da especificação do projeto de TCC aprovado pela banca e entregue na versão final corrigida (UTFPR Câmpus Guarapuava, TSI, 2026/2). Esta é a fonte de verdade do comportamento do sistema. Não alterar requisitos nem regras sem decisão registrada do autor com os orientadores.

## 1. Escopo

O AmbientesUTF é uma aplicação web para a solicitação e a deliberação de reservas de ambientes e subambientes do Câmpus Guarapuava da UTFPR. Os objetivos são três: simplificar a solicitação de reservas; permitir que cada solicitação seja deliberada pelo responsável pelo espaço a que se refere; e organizar, pelas funcionalidades de administração, o cadastro dos espaços e a designação de seus responsáveis.

- **Bloco**: agrupa ambientes. Serve de critério de organização e filtragem na consulta, sem efeito sobre permissões.
- **Ambiente**: espaço reservável, classificado por categoria (RN05). Pode ser subdividido em subambientes.
- **Subambiente**: espaço reservável de forma independente dentro de um ambiente (estação de trabalho, bancada). Não pode ser subdividido.
- **Solicitante**: o usuário que registrou uma solicitação, qualquer que seja o seu perfil.
- **Solicitação**: o registro produzido pelo solicitante, em qualquer situação.
- **Reserva**: a solicitação na situação deferida.

### Perfis de acesso (cumulativos)

1. **Usuário comum**: solicita reservas de ambientes ou subambientes, informando a data, os períodos de aula e a justificativa de uso, e acompanha as próprias solicitações.
2. **Responsável**: delibera sobre as solicitações dos ambientes sob sua responsabilidade, inclusive as que ele próprio registrou. Tem as funcionalidades do usuário comum em todos os ambientes.
3. **Administrador**: gerencia a estrutura do sistema, o que inclui:
   - blocos, ambientes e subambientes, com seus parâmetros de reserva;
   - o horário institucional;
   - as ocupações programadas;
   - os perfis;
   - os vínculos entre responsáveis e ambientes.

   Exerce as funcionalidades do responsável em todos os ambientes. Delibera em nome próprio quando o ambiente não tem responsável designado ativo. Nos demais ambientes, delibera apenas com justificativa registrada da intervenção (RN11).

O vínculo institucional do usuário (discente, docente ou técnico-administrativo) é atributo do registro de usuário e viria do serviço de autenticação institucional. **A integração com esse serviço está fora do escopo.** O administrador registra o vínculo quando ele não é fornecido (RF19).

Quais servidores ocupam os perfis de responsável e de administrador, e quais ambientes cabem a cada responsável, é decisão administrativa da instituição. O sistema apenas disponibiliza os perfis, delimita permissões e registra os vínculos de forma auditável.

### Fora do escopo desta versão

- lista de espera;
- reserva recorrente;
- notificação ativa (o acompanhamento é por consulta, RF04);
- edição de solicitação em análise (o solicitante cancela e registra outra);
- VLibras;
- manutenção do texto do termo de uso pelo administrador e termos por espaço;
- parâmetros adicionais de reserva, como duração máxima ou restrição de períodos por espaço;
- integração com a autenticação institucional;
- implantação em produção.

## 2. Requisitos funcionais

### Perfil 1 — Usuário comum (vale para todos os perfis)

- **RF01**: O sistema deve permitir que o usuário se autentique para acessar as funcionalidades disponíveis ao seu perfil.
- **RF02**: O sistema deve permitir que o usuário consulte os ambientes e subambientes ativos, com filtragem por bloco e por categoria. Para a data e o horário selecionados, deve indicar se cada espaço está livre, parcialmente ocupado ou ocupado (RN09). Essa situação é apurada pelas reservas deferidas e pelas ocupações programadas (RN21) do próprio espaço, do ambiente de que seja subambiente e de seus subambientes ativos (RN04).
- **RF03**: O sistema deve permitir que o usuário solicite a reserva de um ambiente ou subambiente, informando a data, os períodos de aula pretendidos (RN16) e a justificativa de uso, que é obrigatória, e aceitando o termo de uso (RN07). A solicitação deve ser em período não ocupado (RN12) e observar os parâmetros de reserva do espaço (RN13).
- **RF04**: O sistema deve permitir que o usuário acompanhe a situação de suas solicitações: em análise, deferida, indeferida, cancelada ou concluída (Quadro 3.3).
- **RF05**: O sistema deve permitir que o usuário cancele suas solicitações em análise ou deferidas, desde que o período solicitado ainda não tenha iniciado.
- **RF06**: O sistema deve permitir que o usuário visualize a justificativa registrada quando sua solicitação for indeferida, inclusive nos indeferimentos efetuados pelo sistema.

### Perfil 2 — Responsável

- **RF07**: O sistema deve permitir que o responsável visualize as solicitações referentes aos ambientes e subambientes sob sua responsabilidade. Para cada uma, deve apresentar:
  - o solicitante e seu vínculo institucional;
  - o espaço, a data, o horário e a justificativa de uso;
  - as demais solicitações conflitantes (RN04);
  - a dependência de preparação prévia ou de acompanhamento técnico (RN18);
  - a exigência de confirmação de supervisão ou de acompanhamento de discente, quando aplicável (RN17 e RN19).
- **RF08**: O sistema deve permitir que o responsável defira ou indefira solicitações em análise. A justificativa é obrigatória no indeferimento. No deferimento, é obrigatório registrar as confirmações de supervisão e de acompanhamento, quando exigidas (RN17 e RN19).
- **RF09**: O sistema deve permitir que o responsável revise decisão já proferida sobre solicitação cujo período ainda não tenha iniciado, convertendo deferimento em indeferimento ou indeferimento em deferimento. Ao redeferimento se aplicam as condições do deferimento e seus efeitos sobre as solicitações concorrentes (RN12). A inversão de decisões entre solicitações conflitantes é feita em duas revisões sucessivas: primeiro o indeferimento da deferida, depois o redeferimento da outra (Quadro 3.3).

### Perfil 3 — Administrador

- **RF10**: O sistema deve permitir que o administrador cadastre, edite, inative e reative blocos (RN06).
- **RF11**: O sistema deve permitir que o administrador cadastre e edite ambientes e subambientes. Cada ambiente é vinculado a um bloco e cada subambiente a um ambiente; o ambiente recebe uma categoria; o cadastro define os parâmetros de reserva do espaço (RN05 e RN13).
- **RF12**: O sistema deve permitir que o administrador registre e edite o horário institucional de funcionamento (RN16).
- **RF13**: O sistema deve permitir que o administrador inative e reative ambientes e subambientes, preservando o histórico de reservas. Antes da inativação, deve apresentar as solicitações em análise, as reservas deferidas e as ocupações programadas que serão atingidas. Confirmada a inativação, as solicitações e reservas são indeferidas pelo sistema com justificativa registrada, e as ocupações programadas são removidas (RN15).
- **RF14**: O sistema deve permitir que o administrador exclua definitivamente ambientes e subambientes sem solicitações de reserva nem ocupações programadas associadas (RN06).
- **RF15**: O sistema deve permitir que o administrador atribua e revogue os perfis de responsável e de administrador dos usuários cadastrados.
- **RF16**: O sistema deve permitir que o administrador vincule e desvincule responsáveis a ambientes, conforme a designação institucional (RN08).
- **RF17**: O sistema deve permitir que o administrador exerça as funcionalidades do responsável (RF07 a RF09) em todos os ambientes. Se o ambiente tiver responsável designado ativo, a deliberação do administrador exige justificativa registrada da intervenção (RN11).
- **RF18**: O sistema deve permitir que o administrador consulte os registros de auditoria (RNF03), com filtragem por autor, período, tipo de ação e objeto afetado.
- **RF19**: O sistema deve permitir que o administrador registre e edite o vínculo institucional dos usuários, quando ele não for fornecido pelo serviço de autenticação institucional.
- **RF20**: O sistema deve permitir que o administrador registre e remova as ocupações programadas de um ambiente ou subambiente, informando o período letivo e os dias da semana e horários correspondentes. Antes do registro, deve apresentar as solicitações e reservas que serão atingidas (RN21).

## 3. Requisitos não funcionais

- **RNF01 — Integridade sob concorrência**: O sistema deve impedir que operações simultâneas sobre a mesma solicitação, ou sobre espaços idênticos ou em relação de contenção (RN04), resultem em situação incompatível com as transições do Quadro 3.3, em especial em reservas deferidas conflitantes entre si.
- **RNF02 — Controle de acesso**: O sistema deve impedir que usuários acessem endereços ou funcionalidades incompatíveis com seu perfil e, quanto à deliberação, com seus vínculos de responsabilidade (RN08). O controle é baseado em papéis (RBAC).
- **RNF03 — Auditoria**: As ações do Quadro A.1 devem gerar registros com autor, data, hora, ação executada, identificação do objeto afetado e, nas intervenções do administrador (RN11), a justificativa registrada. Nos eventos automáticos, o próprio sistema figura como autor. A aplicação apenas insere esses registros e os disponibiliza para consulta (RF18), sem funcionalidade de alteração ou de remoção. A proteção contra acesso direto ao armazenamento é premissa de implantação, externa à aplicação.
- **RNF04 — Responsividade**: A interface deve manter todas as funcionalidades e dispensar rolagem horizontal a partir de 360 px de largura, nas faixas de dispositivos móveis (360–767 px), tablets (768–1023 px) e monitores (1024 px ou mais).
- **RNF05 — Identidade visual**: A marca e as cores devem seguir o Manual de Uso da Marca da UTFPR (2024): cores institucionais, versões da marca e aplicação sobre fundos claros e escuros.
- **RNF06 — Tipografia**: A interface deve usar a fonte institucional Futura MD BT ou, sem licença para uso web, uma tipografia geométrica sem serifa de licença livre, declarada na documentação e usada em todas as telas.
- **RNF07 — Feedback do sistema**: As ações de consulta, criação, edição, exclusão, solicitação e deliberação devem exibir mensagem visual com o resultado. Em caso de insucesso, a mensagem deve identificar o motivo e nomear o campo ou a condição a corrigir.
- **RNF08 — Acessibilidade**: A interface não deve apresentar violações dos critérios de sucesso de níveis A e AA da WCAG 2.2 detectáveis por ferramenta automatizada de avaliação, declarada na documentação do sistema.
- **RNF09 — LGPD**: O sistema deve coletar apenas os dados pessoais necessários: identificação do usuário, vínculo institucional e justificativa de uso. A visualização fica restrita ao próprio solicitante (RF04) e aos perfis competentes para deliberar (RF07 e, para o administrador, RF17), conforme o art. 6º, III, da Lei nº 13.709/2018. Os registros de auditoria consultados (RF18) não contêm a justificativa de uso.

## 4. Regras de negócio

### Ocupação e disponibilidade (RN01–RN04, RN09, RN21)

- **RN01 — Ocupação de subambientes**: A reserva deferida de um subambiente ocupa só o espaço solicitado. Os demais subambientes do mesmo ambiente seguem disponíveis no mesmo período.
- **RN02 — Reserva de ambiente completo**: A solicitação do ambiente inteiro só pode ser deferida se todos os seus subambientes ativos estiverem disponíveis no período. Uma vez deferida, torna todos eles indisponíveis nesse período.
- **RN03 — Disponibilidade parcial**: Se algum subambiente tem reserva deferida no período, o ambiente não pode ser reservado inteiro; ficam disponíveis apenas os demais subambientes ativos.
- **RN04 — Critério de conflito**: Duas solicitações, ou uma solicitação e uma reserva deferida, conflitam quando suas datas e horários se sobrepõem e os espaços são o mesmo ou estão em relação de contenção. Há contenção quando um espaço é ambiente e o outro é subambiente dele. Subambientes distintos do mesmo ambiente não estão em contenção e podem ser reservados ao mesmo tempo.
- **RN09 — Situação de disponibilidade**: Para um período consultado, o espaço está:
  - **livre**, quando não há reserva deferida conflitante (RN04);
  - **ocupado**, quando há reserva deferida para o próprio espaço, para o ambiente de que é subambiente ou, se for ambiente com ao menos um subambiente ativo, para todos os subambientes;
  - **parcialmente ocupado**, quando só parte dos subambientes ativos está reservada.

  Subambientes inativos não entram na apuração. A disponibilidade decorre só das reservas deferidas e das ocupações programadas (RN21). Solicitações em análise não a alteram e podem coexistir para o mesmo período (RN12).
- **RN21 — Ocupação programada**: O administrador pode registrar, para um ambiente ou subambiente, as ocupações da programação acadêmica do período letivo (dias da semana e períodos de aula). O sistema gera as ocorrências datadas dentro do período informado.
  - A ocupação programada equipara-se à reserva deferida na ocupação e na apuração de conflitos (RN02–RN04, RN09), inclusive na relação de contenção.
  - O registro exige apresentar antes ao administrador as solicitações em análise e as reservas deferidas conflitantes ainda não iniciadas. Confirmado o registro, elas são indeferidas pelo sistema com justificativa.
  - A ocupação programada não é solicitação e não passa pelas situações do Quadro 3.3.

### Estrutura e cadastro (RN05, RN06, RN13, RN16, RN18)

- **RN05 — Estrutura e categoria**: Cada ambiente pertence a um único bloco e cada subambiente a um único ambiente; subambiente não se subdivide. O bloco é critério de organização e filtragem, sem efeito sobre permissões. As categorias de ambiente são: sala de aula, laboratório, auditório, sala de reunião e quadra esportiva. O subambiente herda a categoria do ambiente. O cadastro de ambiente exige bloco ativo, e o de subambiente exige ambiente ativo.
- **RN06 — Inativação e exclusão**:
  - A exclusão definitiva de ambiente ou subambiente só é permitida sem solicitação (em qualquer situação) nem ocupação programada associada ao próprio espaço e, se for ambiente, a seus subambientes. A exclusão do ambiente alcança os subambientes. Nos demais casos, aplica-se a inativação.
  - A inativação de bloco só é permitida sem ambiente ativo vinculado. **Não é em cascata.**
  - A reativação de ambiente exige bloco ativo, e a de subambiente exige ambiente ativo.
  - Reativar um ambiente não reativa seus subambientes; cada um é reativado individualmente.
- **RN13 — Parâmetros de reserva**: Cada ambiente ou subambiente tem parâmetros próprios, definidos no cadastro ou na edição (RF11):
  - antecedência mínima, em horas, entre o registro da solicitação e o início do primeiro período solicitado;
  - exigência de supervisão (RN17);
  - condições técnicas (RN18);
  - exigência de acompanhamento (RN19).

  A antecedência é verificada no registro: a solicitação que a descumpre não é aceita. Os demais parâmetros não impedem o registro; supervisão e acompanhamento condicionam a deliberação, e as condições técnicas só a informam. Alterar parâmetros não afeta solicitações em análise nem reservas já deferidas.
- **RN16 — Horário institucional e períodos**: O horário institucional corresponde aos dias da semana e aos períodos de aula com funcionamento regular, registrados pelo administrador.
  - Períodos de aula, identificados por código e horário de início: M1–M6 (matutino), T1–T6 (vespertino) e N1–N5 (noturno).
  - A unidade mínima de reserva é um período de 50 minutos. A solicitação pode abranger períodos consecutivos do mesmo turno; "horário", nas regras, é o conjunto de períodos solicitados.
  - Fica fora do horário institucional o período que não pertence a ele, total ou parcialmente. Sem horário institucional registrado, todo período está fora dele.
- **RN18 — Condições técnicas**: O espaço pode ser marcado como dependente de preparação prévia ou de acompanhamento técnico. Isso é só informado ao responsável na deliberação, sem exigir confirmação.

### Deliberação (RN07, RN08, RN10–RN12, RN17, RN19)

- **RN07 — Justificativa e termo de uso**: Toda solicitação deve ter justificativa de uso e o aceite do termo de uso vigente, cujo texto é previamente carregado no banco. Não se registra solicitação sem eles. O aceite fica registrado com a solicitação (RNF03).
- **RN08 — Designação de responsáveis**: Um ambiente pode ter um ou mais responsáveis, que deliberam sobre as solicitações do ambiente e de seus subambientes. A designação é decisão administrativa externa; o sistema só registra os vínculos informados pelo administrador, de forma rastreável (RNF03).
  - **Responsável designado ativo** é o usuário que tem o perfil de responsável (RF15) e está vinculado ao ambiente (RF16), cumulativamente.
  - Revogar o perfil não remove os vínculos: eles ficam registrados e voltam a valer se o perfil for reatribuído.
  - Com mais de um responsável, a deliberação de qualquer um encerra a análise; quem discordar usa a revisão (RF09).
  - Ambiente sem responsável designado ativo tem suas solicitações deliberadas pelo administrador (RN11).
- **RN10 — Solicitação e deliberação pelo próprio titular**: Responsável e administrador solicitam como usuário comum em qualquer ambiente, inclusive nos que lhes cabe deliberar, e passam pelo mesmo fluxo. Podem deliberar sobre a própria solicitação, dentro da sua competência, mesmo quando ela concorre com outras (RN12). O controle de imparcialidade é institucional: a deliberação e sua autoria ficam registradas (RNF03) e consultáveis (RF18).
- **RN11 — Atuação do administrador**:
  - O responsável designado delibera sobre o seu ambiente.
  - O administrador delibera em nome próprio quando o ambiente não tem responsável designado ativo, hipótese verificável pelo sistema.
  - Se houver responsável designado ativo, a deliberação do administrador é intervenção excepcional e exige justificativa específica registrada (RNF03).
  - Quando delibera, o administrador registra em nome próprio as confirmações de supervisão e de acompanhamento (RN17, RN19), como supervisor ou acompanhante declarado.
- **RN12 — Solicitações concorrentes**:
  - Solicitações conflitantes entre si (RN04) podem ser registradas e ficam todas em análise até a deliberação. O responsável decide qual deferir com base nas justificativas.
  - **O deferimento converte a solicitação em reserva e, na mesma operação, indefere automaticamente todas as demais solicitações em análise conflitantes**, com justificativa gerada pelo sistema indicando o conflito e visível aos solicitantes (RF06). As não conflitantes não mudam.
  - Não se admite registrar solicitação conflitante com reserva deferida ou ocupação programada; esses períodos nem são oferecidos para seleção.
- **RN17 — Exigência de supervisão**: O espaço pode ser marcado como dependente de supervisão do responsável fora do horário institucional. Solicitação nesse espaço com período total ou parcialmente fora do horário institucional aparece ao responsável com essa indicação, e o deferimento exige registrar a confirmação de supervisão; sem ela, o deferimento não se efetiva. A confirmação é declaratória e fica registrada (RNF03).
- **RN19 — Acompanhamento de discente**: O espaço pode ser marcado como dependente de acompanhamento do responsável quando o solicitante tem vínculo discente. A exigência é independente da RN17: a RN17 depende do período, a RN19 do vínculo do solicitante. Se as duas incidirem, ambas as confirmações são exigidas. O tratamento é o mesmo da RN17: sem confirmação não há deferimento, e o registro é declaratório.

### Transições automáticas (RN14, RN15, RN20)

- **RN14 — Prazo de deliberação**: A solicitação não deliberada até o início do período é indeferida automaticamente, com justificativa de ausência de deliberação no prazo.
- **RN15 — Inativação de espaço com reservas futuras**:
  - Antes de inativar um ambiente ou subambiente, o sistema apresenta ao administrador as solicitações em análise, as reservas deferidas ainda não iniciadas e as ocupações programadas do espaço e, se for ambiente, de seus subambientes.
  - Confirmada a inativação, essas solicitações e reservas são indeferidas com justificativa de indisponibilização do espaço (visível pelo RF06), e as ocorrências de ocupação programada ainda não iniciadas são removidas.
  - Reservas encerradas ou em curso não são alcançadas; as em curso seguem até concluída.
  - Inativar um ambiente inativa os seus subambientes.
- **RN20 — Conclusão da reserva**: A reserva deferida cujo período terminou é levada automaticamente à situação concluída, que é final.

## 5. Quadro 3.3 — Transições da solicitação

Toda solicitação nasce **em análise**, qualquer que seja o perfil de quem a registra. As transições do responsável também podem ser feitas pelo administrador (RN11). **Cancelada e concluída são finais.**

| De | Para | Por | Condição |
|---|---|---|---|
| Em análise | Deferida | Responsável | Período não iniciado, espaço ativo, sem conflito com reserva deferida ou ocupação programada (RN04, RN21) e, quando aplicáveis, confirmações de supervisão e acompanhamento (RN17, RN19) |
| Em análise | Indeferida | Responsável | Justificativa obrigatória |
| Em análise | Indeferida | Sistema | Deferimento de solicitação conflitante (RN12) |
| Em análise | Indeferida | Sistema | Início do período sem deliberação (RN14) |
| Em análise | Indeferida | Sistema | Inativação do espaço (RN15) |
| Em análise | Indeferida | Sistema | Registro de ocupação programada conflitante (RN21) |
| Em análise | Cancelada | Solicitante | Solicitação própria, período não iniciado |
| Deferida | Cancelada | Solicitante | Solicitação própria, período não iniciado |
| Deferida | Indeferida | Responsável | Período não iniciado e justificativa obrigatória |
| Deferida | Indeferida | Sistema | Inativação do espaço, período não iniciado (RN15) |
| Deferida | Indeferida | Sistema | Ocupação programada conflitante, período não iniciado (RN21) |
| Indeferida | Deferida | Responsável | Período não iniciado e demais condições do deferimento, com indeferimento automático das conflitantes (RN12) |
| Deferida | Concluída | Sistema | Término do período reservado (RN20) |

O fluxo principal (Figura 1 do TCC) é o seguinte:

1. O solicitante consulta a disponibilidade (RF02) e registra a solicitação (RF03).
2. O sistema verifica se o período está livre, se o termo foi aceito, se a justificativa foi preenchida e se a antecedência mínima foi atendida (RN07, RN12, RN13). Se alguma condição falhar, recusa o registro.
3. Se tudo estiver certo, a solicitação fica **em análise**, com registro em auditoria.
4. Se não for deliberada antes do início do período, é indeferida por decurso de prazo (RN14).
5. O responsável analisa as solicitações concorrentes e decide:
   - **Indeferir**: registra a justificativa e a solicitação passa a indeferida.
   - **Deferir**: se faltarem confirmações exigidas, o deferimento é impedido. Em seguida há uma verificação final de que o espaço está ativo e sem conflito com reserva deferida ou ocupação programada; essa verificação protege contra concorrência (RNF01). Se passar, a solicitação fica deferida e as conflitantes são indeferidas (RN12).
6. Ao término do período, a reserva passa a concluída (RN20).

## 6. Quadro A.1 — Eventos de auditoria (RNF03)

| Evento | Origem |
|---|---|
| Registro de solicitação de reserva | RF03 |
| Deferimento e indeferimento de solicitação | RF08, RF17 |
| Confirmações de supervisão e de acompanhamento de discente no deferimento | RF08, RF17, RN17, RN19 |
| Revisão de decisão | RF09, RF17 |
| Indeferimento automático por conflito | RN12 |
| Indeferimento automático por ausência de deliberação | RN14 |
| Indeferimento automático e remoção de ocupações programadas por inativação de espaço | RF13, RN15 |
| Cancelamento pelo solicitante | RF05 |
| Conclusão automática de reserva | RN20 |
| Cadastro, edição, inativação e reativação de blocos | RF10 |
| Cadastro e edição de ambientes e subambientes, inclusive parâmetros | RF11 |
| Registro e edição do horário institucional | RF12 |
| Inativação e reativação de ambientes e subambientes | RF13 |
| Exclusão definitiva de ambientes e subambientes | RF14 |
| Atribuição e revogação de perfis | RF15 |
| Registro e edição do vínculo institucional | RF19 |
| Deliberação do administrador em ambiente com responsável designado ativo | RF17, RN11 |
| Vinculação e desvinculação de responsáveis | RF16 |
| Consulta aos registros de auditoria | RF18 |
| Registro e remoção de ocupação programada | RF20 |
| Indeferimento automático por ocupação programada | RN21 |

## 7. Quadro 3.4 — Sequência de atividades do TCC 2

Cada atividade depende dos produtos da anterior. Os testes automatizados acompanham as atividades 2 a 6. Os efeitos da inativação e da ocupação programada sobre solicitações e reservas (RN15 e RN21) são concluídos na atividade 5.

| # | Atividade | Produto |
|---|---|---|
| 1 | Modelagem: casos de uso, diagrama de estados e modelo de domínio | Modelos de análise e projeto e esquema do banco de dados |
| 2 | Autenticação, perfis e vínculo institucional (RF01, RF15, RF19) | Controle de acesso por perfil (RNF02) |
| 3 | Cadastro e administração dos espaços (RF10 a RF14, RF16) | Blocos, ambientes, subambientes, parâmetros de reserva e responsáveis |
| 4 | Ocupação e solicitação (RF02 a RF06, RF20) | Consulta de disponibilidade, solicitação, acompanhamento e cancelamento |
| 5 | Deliberação (RF07 a RF09, RF17) | Deferimento, indeferimento, revisão de decisão e transições automáticas |
| 6 | Consulta de auditoria (RF18) e verificação dos RNF | Testes de concorrência e relatório de verificação |
| 7 | Sessões de validação com usuários dos três perfis e ajustes | Registro das tarefas concluídas e dificuldades |
| 8 | Redação da monografia e defesa | Trabalho de conclusão de curso |

## 8. Critérios de verificação (seções 2.5 e 3.4)

- **Testes em três níveis**:
  - modelo: regras isoladas, com prioridade para ocupação e conflito entre ambiente e subambientes;
  - sistema: fluxos pela interface, um perfil por vez;
  - concorrência: deliberações simultâneas sobre espaços em conflito, que não podem gerar mais de uma reserva deferida para o mesmo período.
- Todo RF tem ao menos um teste, **escrito antes da implementação**. Um requisito só conta como atendido quando seu teste roda e passa; o teste existir não basta.
- RNF que não admitem teste automatizado são verificados por ferramenta ou por inspeção: RNF05 e RNF06 por inspeção contra o manual da marca; RNF08 por ferramenta automatizada.
- A verificação acontece em ambiente de desenvolvimento. Usuários, perfis, vínculos e espaços são criados por carga de dados de teste.
- **Stack definida no TCC**: Ruby on Rails, Tailwind CSS, PostgreSQL, framework de testes integrado ao Rails (Minitest), Git com repositório no GitHub.
