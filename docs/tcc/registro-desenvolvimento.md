# Registro de desenvolvimento

Registro das issues concluídas, usado como base para o texto do TCC 2.

## #116 — Documentação do TCC e diagrama de estados da solicitação

**O que foi implementado:** a especificação aprovada foi incluída no repositório, e o Quadro 3.3 foi representado em um diagrama de estados em Mermaid, acompanhado da tabela das 13 transições.

**Decisões técnicas**

- O diagrama foi escrito em Mermaid porque o GitHub o exibe diretamente a partir do texto, o que permite versioná-lo e revisá-lo junto com o código.
- As transições entre as mesmas duas situações foram agrupadas em uma única seta, numerada conforme a tabela, para manter o diagrama legível.
- O trabalho passou a ser integrado na branch `feat/LuizGustavoSantiagoo/ambientesutf`, da qual saem as branches das issues.

**Desvios em relação ao plano:** nenhum.

**Verificação:** a issue continha apenas documentação e não teve testes automatizados. As 13 transições foram comparadas com o Quadro 3.3, e a renderização do diagrama foi conferida.

## #117 — Casos de uso por perfil

**O que foi implementado:** os 20 requisitos funcionais foram representados como casos de uso em um diagrama em Mermaid, agrupados pelos três perfis de acesso, com o sistema como quarto ator. O documento traz ainda a tabela dos casos de uso, a tabela das seis ações automáticas do sistema e a descrição do caráter cumulativo dos perfis.

**Decisões técnicas**

- O diagrama foi escrito em Mermaid, como o de estados, para ser exibido pelo GitHub e versionado como texto. O Mermaid não tem a notação UML de casos de uso, por isso foi usado um fluxograma; o PlantUML foi descartado por exigir a geração e o versionamento de uma imagem.
- Cada caso de uso recebeu o número do requisito funcional correspondente, o que torna direta a conferência da cobertura.
- O caráter cumulativo dos perfis foi representado por setas entre os atores: o administrador também é responsável, e o responsável também é usuário comum.
- As ações automáticas foram ligadas por setas tracejadas aos casos de uso que as provocam. As que dependem apenas do tempo e a gravação da auditoria partem somente do ator Sistema, para manter o diagrama legível.
- O administrador geral do sistema multicampi não foi representado, por ainda não ter requisito escrito; o documento registra essa lacuna.

**Desvios em relação ao plano:** nenhum.

**Verificação:** a issue continha apenas documentação e não teve testes automatizados. Um comando conferiu a presença dos requisitos RF01 a RF20 no documento, as tabelas foram comparadas com a seção 2, as regras de negócio e o Quadro 3.3 da especificação, a sintaxe do diagrama foi validada, e uma revisão independente conferiu o documento contra a especificação.

## #118 — Modelo de domínio

**O que foi implementado:** o documento `modelo-de-dominio.md` define as entidades de um campus, os dados de cada uma e as relações entre elas, em um diagrama de entidades em Mermaid e em uma seção por conceito. Uma tabela compara o modelo com o banco atual e dá a cada tabela e coluna a decisão de manter, alterar ou remover. Nenhuma migration foi feita; o esquema é a #120.

**Decisões técnicas**

- O modelo cobre um campus só, como o TCC aprovado. O orientador sugeriu levar o sistema a vários campi; como ainda não está confirmado que isso deve ser feito, o autor decidiu, em 2026-12-24, deixar o multicampi para o final. As tabelas novas não têm coluna de campus, para não fechar essa possibilidade.
- A estrutura por campus que a equipe já tinha (tabela de campi e coluna do campus em blocos, espaços e departamentos) foi mantida, com um campus cadastrado, para não reescrever as telas administrativas existentes.
- O perfil é um campo só, com três níveis cumulativos. Duas marcas separadas criariam combinações ambíguas, e uma tabela de tipos seria desnecessária para três níveis fixos.
- Ambiente e subambiente ficam na mesma tabela; o subambiente aponta para o ambiente.
- Os períodos de aula são uma lista fixa no código, como o repositório já fazia; só o horário institucional é tabela.
- A solicitação guarda o primeiro e o último período, já que os períodos são consecutivos do mesmo turno, e a decisão vigente; o histórico de decisões fica na auditoria.

**Desvios em relação ao TCC, decididos pelo autor entre 2026-12-22 e 2026-12-24**

- Editar os parâmetros de um espaço vale para as solicitações em análise, com um aviso antes de salvar. A RN13 diz o contrário; guardar uma cópia dos parâmetros e do termo em cada solicitação foi considerado pesado demais.
- Há vários termos de uso, e cada ambiente tem o seu, obrigatório. O subambiente usa o do ambiente.
- Cada edição de termo gera uma versão imutável, usada só para a auditoria, e a solicitação aponta para a versão aceita.
- O departamento fica na base, sem efeito nas regras.

**Ajustes do código da equipe ao TCC:** saem a liberação por departamento, a aprovação opcional e a situação "indisponível"; o espaço fica só ativo ou inativo.

**Desvios em relação ao plano:** nenhum.

**Verificação:** a issue continha apenas documentação e não teve testes automatizados. Um script conferiu que o documento tem uma seção para cada conceito do primeiro critério de aceitação, que todas as colunas e tabelas do `db/schema.rb` aparecem na comparação, que os requisitos da issue são citados e que nenhuma tabela nova tem coluna de campus. O diagrama foi renderizado com a ferramenta oficial do Mermaid, e uma revisão independente conferiu o documento contra a especificação e as decisões do autor.

## #119 — PostgreSQL e fuso horário

**O que foi implementado:** o SQLite foi substituído pelo PostgreSQL 18 em desenvolvimento, teste e integração contínua, e a aplicação passou a usar o fuso `America/Sao_Paulo`. A configuração de produção foi ajustada, sem implantação. O detalhamento está em `issues/119-postgresql-e-fuso-horario.md`.

**Decisões técnicas**

- O SQLite não foi mantido em paralelo, para que desenvolvimento, teste e produção usem o mesmo banco.
- O endereço, o usuário e a senha do banco vêm de variáveis de ambiente, sem senha de produção no repositório.
- O esquema foi gerado de novo pelas migrations existentes; nenhuma tabela foi criada.

**Desvios em relação ao plano:** nenhum.

**Verificação:** dois testes novos conferem o fuso. A suíte que já existia no repositório foi executada antes e depois da troca, sem falhas: 545 testes comuns e 85 de sistema. Dois testes de restrição do banco precisaram de ajuste, porque o PostgreSQL recusa novos comandos depois de um erro na mesma transação.

## #120 — Esquema do banco e fixtures do cenário de testes

**O que foi implementado:** o banco recebeu as 7 tabelas novas do modelo de domínio e as colunas de perfil, vínculo, situação do bloco, subambiente e parâmetros de reserva. Um cenário comum, com laboratório, estações, sala, horário institucional e usuários de cada perfil, serve de base aos testes das próximas issues. O detalhamento está em `issues/120-esquema-do-banco-e-fixtures.md`.

**Decisões técnicas**

- As tabelas e colunas novas entraram agora; o que as telas atuais ainda usam (aprovação opcional, situação "indisponível" e espaço sem bloco) sai nas issues que refazem essas telas.
- Uma restrição de exclusão do PostgreSQL impede duas reservas deferidas sobrepostas no mesmo espaço, mesmo se a aplicação falhar. O conflito entre ambiente e subambiente é tratado pela aplicação, na #138 e na #139.
- O cenário é carregado dentro da transação de cada teste que o usa, para não interferir nos testes que já existiam.

**Desvios em relação ao plano:** nenhum.

**Verificação:** 36 testes novos, escritos antes do código, conferem as restrições do banco e o cenário. As suítes completas passaram, com 582 testes comuns e 85 de sistema.

## #121 — Registro de auditoria

**O que foi implementado:** a base do histórico de ações. Um único método grava a ação, o objeto afetado, o autor, a data e a hora e, quando houver, a justificativa de intervenção. Nenhuma tela grava auditoria ainda: cada issue seguinte registra os próprios eventos. O detalhamento está em `issues/121-registro-de-auditoria.md`.

**Decisões técnicas**

- O autor é sempre informado por quem chama, e o autor vazio representa o sistema. Assim, um efeito automático não é atribuído à pessoa que o provocou.
- As ações formam uma lista fechada, com os eventos do Quadro A.1 e a edição de termo de uso.
- O nome do objeto é copiado para o registro e continua legível depois de uma exclusão definitiva.
- O modelo recusa alterar e apagar registros. A proteção contra acesso direto ao banco é premissa de implantação (RNF03).

**Desvios em relação ao plano:** nenhum.

**Verificação:** 10 testes novos, escritos antes do código. As suítes completas passaram, com 592 testes comuns e 85 de sistema.

## #122 — Autenticação e menu por perfil

**O que foi implementado:** cada perfil vê no menu só as opções que pode usar, e o servidor recusa o acesso às demais. O responsável ganhou a página "Solicitações recebidas", provisória até a issue #137. O cabeçalho e o menu lateral seguem o Design System da UTFPR, e o menu recolhe até ficar só com os ícones. O detalhamento está em `issues/122-autenticacao-e-menu-por-perfil.md`.

**Decisões técnicas**

- A mesma regra decide o que aparece no menu e o que o servidor permite.
- Só a tela de login abre sem autenticação, inclusive para os termos de uso e para o envio e a abertura de arquivos, que o Rails deixa públicos. Um teste percorre todas as rotas e acusa qualquer página nova sem proteção.
- A escolha de recolher o menu fica em um cookie, lido no servidor, para a página não mudar de largura ao carregar.
- A fonte é servida pelo próprio sistema, sem envio de dados dos usuários a terceiros.

**Desvios em relação ao plano:** a fonte adotada foi a Inter, padrão do Design System da UTFPR para telas, no lugar da Futura MD BT ou de uma geométrica livre, previstas no RNF06. O cabeçalho e a fonte, previstos para a #150, foram antecipados. O menu é lateral por decisão do autor; o Design System prevê menu horizontal.

**Verificação:** 19 testes novos, 16 deles escritos antes do código. As suítes completas passaram, com 604 testes comuns e 92 de sistema.
