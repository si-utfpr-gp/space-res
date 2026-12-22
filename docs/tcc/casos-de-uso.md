# Casos de uso por perfil

Representa a seção 2 da [especificação](especificacao.md), que continua sendo a fonte de verdade. Cada caso de uso leva o número do requisito funcional correspondente: o UC03 é o RF03, e assim por diante.

```mermaid
flowchart LR
    comum(["Usuário comum"])
    resp(["Responsável"])
    admin(["Administrador"])
    sistema(["Sistema"])

    admin -->|também é| resp
    resp -->|também é| comum

    subgraph casosComum["Casos de uso do usuário comum"]
        UC01["UC01 Autenticar-se"]
        UC02["UC02 Consultar ambientes e disponibilidade"]
        UC03["UC03 Solicitar reserva"]
        UC04["UC04 Acompanhar as próprias solicitações"]
        UC05["UC05 Cancelar solicitação"]
        UC06["UC06 Ver a justificativa do indeferimento"]
    end

    subgraph casosResp["Casos de uso do responsável"]
        UC07["UC07 Ver as solicitações dos ambientes sob sua responsabilidade"]
        UC08["UC08 Deferir ou indeferir solicitação"]
        UC09["UC09 Revisar decisão"]
    end

    subgraph casosAdmin["Casos de uso do administrador"]
        UC10["UC10 Cadastrar, editar, inativar e reativar blocos"]
        UC11["UC11 Cadastrar e editar ambientes e subambientes"]
        UC12["UC12 Registrar e editar o horário institucional"]
        UC13["UC13 Inativar e reativar ambientes e subambientes"]
        UC14["UC14 Excluir ambientes e subambientes"]
        UC15["UC15 Atribuir e revogar perfis"]
        UC16["UC16 Vincular e desvincular responsáveis a ambientes"]
        UC17["UC17 Atuar como responsável em qualquer ambiente"]
        UC18["UC18 Consultar a auditoria"]
        UC19["UC19 Registrar e editar o vínculo institucional dos usuários"]
        UC20["UC20 Registrar e remover ocupações programadas"]
    end

    subgraph acoes["Ações automáticas do sistema"]
        A1["A1 Indeferir as demais solicitações em análise conflitantes"]
        A2["A2 Indeferir a solicitação não deliberada"]
        A3["A3 Indeferir solicitações e reservas não iniciadas e remover ocupações programadas"]
        A4["A4 Indeferir solicitações e reservas conflitantes não iniciadas"]
        A5["A5 Concluir a reserva"]
        A6["A6 Gravar o registro de auditoria"]
    end

    comum --> UC01 & UC02 & UC03 & UC04 & UC05 & UC06
    resp --> UC07 & UC08 & UC09
    admin --> UC10 & UC11 & UC12 & UC13 & UC14 & UC15 & UC16 & UC17 & UC18 & UC19 & UC20
    sistema --> A1 & A2 & A3 & A4 & A5 & A6

    UC08 -.-> A1
    UC09 -.-> A1
    UC17 -.-> A1
    UC13 -.-> A3
    UC20 -.-> A4
```

A seta contínua liga o perfil ao que ele faz. A seta "também é" indica que o perfil acumula tudo o que o perfil apontado faz. A seta tracejada liga um caso de uso à ação que o sistema executa sozinho em consequência dele.

## Casos de uso

| UC | Caso de uso | Requisito | Perfil |
|---|---|---|---|
| UC01 | Autenticar-se | RF01 | Usuário comum |
| UC02 | Consultar ambientes e disponibilidade | RF02 | Usuário comum |
| UC03 | Solicitar reserva | RF03 | Usuário comum |
| UC04 | Acompanhar as próprias solicitações | RF04 | Usuário comum |
| UC05 | Cancelar solicitação | RF05 | Usuário comum |
| UC06 | Ver a justificativa do indeferimento | RF06 | Usuário comum |
| UC07 | Ver as solicitações dos ambientes sob sua responsabilidade | RF07 | Responsável |
| UC08 | Deferir ou indeferir solicitação | RF08 | Responsável |
| UC09 | Revisar decisão | RF09 | Responsável |
| UC10 | Cadastrar, editar, inativar e reativar blocos | RF10 | Administrador |
| UC11 | Cadastrar e editar ambientes e subambientes | RF11 | Administrador |
| UC12 | Registrar e editar o horário institucional | RF12 | Administrador |
| UC13 | Inativar e reativar ambientes e subambientes | RF13 | Administrador |
| UC14 | Excluir ambientes e subambientes | RF14 | Administrador |
| UC15 | Atribuir e revogar perfis | RF15 | Administrador |
| UC16 | Vincular e desvincular responsáveis a ambientes | RF16 | Administrador |
| UC17 | Atuar como responsável em qualquer ambiente | RF17 | Administrador |
| UC18 | Consultar a auditoria | RF18 | Administrador |
| UC19 | Registrar e editar o vínculo institucional dos usuários | RF19 | Administrador |
| UC20 | Registrar e remover ocupações programadas | RF20 | Administrador |

## Ações automáticas do sistema

Nas ações A1 a A5, o próprio sistema figura como autor do registro de auditoria (RNF03). A A6 grava o registro de todos os eventos do Quadro A.1, com o autor de cada um.

| Nº | Ação | Provocada por | Regra |
|---|---|---|---|
| A1 | Indeferir as demais solicitações em análise conflitantes | Deferimento ou redeferimento (UC08, UC09, UC17) | RN12 |
| A2 | Indeferir a solicitação não deliberada | Início do período solicitado | RN14 |
| A3 | Indeferir solicitações e reservas não iniciadas e remover ocupações programadas | Inativação de ambiente ou subambiente (UC13) | RN15 |
| A4 | Indeferir solicitações e reservas conflitantes não iniciadas | Registro de ocupação programada (UC20) | RN21 |
| A5 | Concluir a reserva | Fim do período reservado | RN20 |
| A6 | Gravar o registro de auditoria | Ações do Quadro A.1 | RNF03 |

A A3 alcança o espaço inativado e, se for ambiente, os seus subambientes, que são inativados junto com ele (RN15). No registro de uma ocupação programada (UC20), o sistema também gera as ocorrências datadas dentro do período informado (RN21).

## Perfis cumulativos

Os perfis se acumulam: o responsável faz tudo o que o usuário comum faz, e o administrador faz tudo o que o responsável faz.

- Responsável e administrador solicitam reservas como usuário comum, em qualquer ambiente, e podem deliberar sobre a própria solicitação, dentro da sua competência (RN10).
- O responsável delibera apenas nos ambientes a que está vinculado e nos subambientes deles (RN08).
- O administrador exerce as funcionalidades do responsável em qualquer ambiente (UC17). Quando o ambiente não tem responsável designado ativo, delibera em nome próprio. Quando tem, a deliberação é intervenção excepcional e exige justificativa registrada (RN11).

## Multicampi

O sistema será multicampi, por decisão do orientador, posterior ao texto aprovado. Neste documento, o administrador é lido como o administrador de um campus, leitura ainda a confirmar. O administrador geral, que cria os campi e designa o administrador de cada um, não aparece porque ainda não tem requisito escrito.
