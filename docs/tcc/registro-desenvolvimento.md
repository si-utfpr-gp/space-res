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
