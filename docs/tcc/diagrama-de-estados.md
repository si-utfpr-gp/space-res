# Diagrama de estados da solicitação

Representa o Quadro 3.3 da [especificação](especificacao.md), que continua sendo a fonte de verdade. Os números nas setas correspondem às linhas da tabela de transições.

```mermaid
stateDiagram-v2
    state "Em análise" as EmAnalise
    state "Deferida" as Deferida
    state "Indeferida" as Indeferida
    state "Cancelada" as Cancelada
    state "Concluída" as Concluida

    [*] --> EmAnalise: registro da solicitação
    EmAnalise --> Deferida: 1 responsável
    EmAnalise --> Indeferida: 2 responsável<br/>3, 4, 5, 6 sistema
    EmAnalise --> Cancelada: 7 solicitante
    Deferida --> Cancelada: 8 solicitante
    Deferida --> Indeferida: 9 responsável<br/>10, 11 sistema
    Indeferida --> Deferida: 12 responsável
    Deferida --> Concluida: 13 sistema
    Cancelada --> [*]
    Concluida --> [*]
```

## Transições

| Nº | De | Para | Por | Condição |
|---|---|---|---|---|
| 1 | Em análise | Deferida | Responsável | Período não iniciado, espaço ativo, sem conflito com reserva deferida ou ocupação programada (RN04, RN21) e, quando aplicáveis, confirmações de supervisão e acompanhamento (RN17, RN19) |
| 2 | Em análise | Indeferida | Responsável | Justificativa obrigatória |
| 3 | Em análise | Indeferida | Sistema | Deferimento de solicitação conflitante (RN12) |
| 4 | Em análise | Indeferida | Sistema | Início do período sem deliberação (RN14) |
| 5 | Em análise | Indeferida | Sistema | Inativação do espaço (RN15) |
| 6 | Em análise | Indeferida | Sistema | Registro de ocupação programada conflitante (RN21) |
| 7 | Em análise | Cancelada | Solicitante | Solicitação própria, período não iniciado |
| 8 | Deferida | Cancelada | Solicitante | Solicitação própria, período não iniciado |
| 9 | Deferida | Indeferida | Responsável | Período não iniciado e justificativa obrigatória |
| 10 | Deferida | Indeferida | Sistema | Inativação do espaço, período não iniciado (RN15) |
| 11 | Deferida | Indeferida | Sistema | Ocupação programada conflitante, período não iniciado (RN21) |
| 12 | Indeferida | Deferida | Responsável | Período não iniciado e demais condições do deferimento, com indeferimento automático das conflitantes (RN12) |
| 13 | Deferida | Concluída | Sistema | Término do período reservado (RN20) |

## Leitura do diagrama

- Toda solicitação nasce em análise, qualquer que seja o perfil de quem a registra.
- As transições do responsável também podem ser feitas pelo administrador, nas condições da RN11.
- Cancelada e concluída são finais: nenhuma transição sai delas.
- Indeferida não é final: pode voltar a deferida por revisão, antes do início do período (RF09).
- Qualquer transição fora da tabela é recusada.
