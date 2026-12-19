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
