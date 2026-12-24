# Modelo de domínio

Este documento define como os conceitos da [especificação](especificacao.md) são representados no AmbientesUTF: quais entidades existem, que dados guardam e como se relacionam. A especificação continua sendo a fonte de verdade. O modelo cobre **um campus**, como o TCC aprovado; o multicampi é tratado na última seção.

Os nomes de tabelas, colunas e valores seguem o padrão em inglês do repositório. Os tipos do diagrama são indicativos: tipos exatos, tamanhos e índices são definidos na #120, junto com as migrations.

## Diagrama

```mermaid
erDiagram
    CAMPUS ||--o{ BUILDING : "agrupa"
    CAMPUS ||--o{ SPACE : "agrupa"
    CAMPUS ||--o{ DEPARTMENT : "agrupa"
    BUILDING |o--o{ SPACE : "contém ambientes"
    SPACE |o--o{ SPACE : "contém subambientes"
    USAGE_TERM |o--o{ SPACE : "vale para"
    USAGE_TERM ||--o{ USAGE_TERM_VERSION : "guarda versões"
    USER ||--o{ SESSION : "abre"
    USER ||--o{ SPACE_RESPONSIBILITY : "é responsável"
    SPACE ||--o{ SPACE_RESPONSIBILITY : "tem responsáveis"
    SPACE ||--o{ RESERVATION_REQUEST : "recebe"
    USER ||--o{ RESERVATION_REQUEST : "solicita"
    USER |o--o{ RESERVATION_REQUEST : "decide"
    USAGE_TERM_VERSION ||--o{ RESERVATION_REQUEST : "aceita em"
    SPACE ||--o{ SCHEDULED_OCCUPATION : "tem"
    SCHEDULED_OCCUPATION ||--o{ SCHEDULED_OCCUPATION_OCCURRENCE : "gera"
    USER |o--o{ AUDIT_LOG : "é autor de"

    CAMPUS {
        bigint id PK
        string name
    }
    DEPARTMENT {
        bigint id PK
        bigint campus_id FK
        string name "sem uso nas regras"
    }
    USER {
        bigint id PK
        string name
        string email_address
        string password_digest
        string role "user, responsible, admin"
        string institutional_link "student, faculty, staff ou vazio"
        bigint department_id FK "sem uso nas regras"
    }
    SESSION {
        bigint id PK
        bigint user_id FK
        string token
        string ip_address
        string user_agent
    }
    BUILDING {
        bigint id PK
        bigint campus_id FK
        string name
        string status "active, inactive"
    }
    SPACE {
        bigint id PK
        bigint campus_id FK
        bigint parent_id FK "vazio no ambiente"
        bigint building_id FK "obrigatório no ambiente"
        bigint usage_term_id FK "obrigatório no ambiente"
        bigint department_id FK "sem uso nas regras"
        string name
        text description
        string category "só no ambiente"
        integer min_advance_hours
        boolean requires_supervision
        boolean requires_accompaniment
        boolean requires_technical_preparation
        string status "active, inactive"
    }
    SPACE_RESPONSIBILITY {
        bigint id PK
        bigint user_id FK
        bigint space_id FK "só ambiente"
    }
    USAGE_TERM {
        bigint id PK
        string title
        string content "texto rico, em action_text_rich_texts"
    }
    USAGE_TERM_VERSION {
        bigint id PK
        bigint usage_term_id FK
        string title
        text content
        datetime created_at
    }
    INSTITUTIONAL_SCHEDULE_SLOT {
        bigint id PK
        integer weekday
        string period "M1 a N5"
    }
    RESERVATION_REQUEST {
        bigint id PK
        bigint space_id FK
        bigint requester_id FK
        bigint usage_term_version_id FK
        date date
        string first_period
        string last_period
        text justification
        string status "under_review, approved, denied, cancelled, completed"
        bigint decided_by_id FK "vazio quando é o sistema"
        datetime decided_at
        text denial_reason
        text intervention_justification
        boolean supervision_confirmed
        boolean accompaniment_confirmed
        datetime created_at
    }
    SCHEDULED_OCCUPATION {
        bigint id PK
        bigint space_id FK
        date starts_on
        date ends_on
        integer weekday
        string first_period
        string last_period
    }
    SCHEDULED_OCCUPATION_OCCURRENCE {
        bigint id PK
        bigint scheduled_occupation_id FK
        date date
    }
    AUDIT_LOG {
        bigint id PK
        bigint user_id FK "vazio quando é o sistema"
        string action
        string auditable_type
        bigint auditable_id
        string auditable_label
        text intervention_justification
        datetime created_at
    }
```

## Entidades

### Usuário

Tabela `users`. Uma conta por pessoa.

| Campo | Significado | Origem |
|---|---|---|
| `name`, `email_address`, `password_digest` | Identificação e login, como já existem. A falha de login mostra sempre a mesma mensagem genérica (decisão do autor). | RF01 |
| `role` | Perfil de acesso. Ver "Perfil". | RF15 |
| `institutional_link` | Vínculo institucional. Ver "Vínculo institucional". | RF19 |
| `department_id` | Fica na base, sem efeito nas regras. | Decisão do autor |

Os usuários não são criados por autocadastro: a integração com os logins da UTFPR está fora do escopo do TCC e caberá à universidade.

### Perfil

Coluna `users.role`, com um valor por usuário: `user` (usuário comum), `responsible` (responsável) ou `admin` (administrador). Os perfis são cumulativos: o responsável tem tudo o que o usuário comum tem, e o administrador tudo o que o responsável tem (seção 1 da especificação, "Perfis de acesso"). Por isso basta um campo, e não há combinação ambígua de marcas. A marca `admin` atual deixa de existir.

### Vínculo institucional

Coluna `users.institutional_link`: `student` (discente), `faculty` (docente), `staff` (técnico-administrativo) ou vazio, enquanto não informado (RF19). O vínculo discente é o que aciona a exigência de acompanhamento (RN19).

### Bloco

Tabela `buildings`. Agrupa ambientes e serve de filtro na consulta, sem efeito sobre permissões (RN05).

| Campo | Significado | Origem |
|---|---|---|
| `name` | Nome; hoje único no campus. | RF10 |
| `status` | `active` ou `inactive`. Só se inativa um bloco sem ambiente ativo; a inativação não é em cascata. | RN06 |
| `campus_id` | Estrutura da equipe, mantida com um campus só. | Ver "Multicampi" |

### Ambiente e subambiente

Tabela `spaces`, uma só para os dois. O que distingue um do outro é `parent_id`.

| Campo | Significado | Origem |
|---|---|---|
| `parent_id` | Vazio no ambiente; no subambiente, aponta para o ambiente. Subambiente não tem subambiente. | RN05 |
| `building_id` | Obrigatório no ambiente, que só se cadastra em bloco ativo. Vazio no subambiente, que usa o bloco do ambiente e só se cadastra em ambiente ativo. | RN05 |
| `category` | No ambiente: `classroom`, `laboratory`, `auditorium`, `meeting_room` ou `sports_court`. O subambiente herda a do ambiente. | RN05 |
| `usage_term_id` | Obrigatório no ambiente: não se cria nem se salva ambiente sem termo. Vazio no subambiente, que usa o termo do ambiente. | RN07, decisão do autor |
| `name`, `description` | Nome único dentro do bloco (ambiente) ou do ambiente (subambiente), e descrição. | RF11 |
| Parâmetros de reserva | Ver "Parâmetros de reserva". | RN13 |
| `status` | `active` ou `inactive`. Hoje os valores são `available`, `unavailable` e `deactivated`: `available` vira `active`, `deactivated` vira `inactive`, e `unavailable` deixa de existir. | RN06, RN15 |
| `campus_id`, `department_id` | Estrutura da equipe, mantida; o departamento fica sem uso. | Ver "Multicampi" |

Saem `requires_approval` (aprovação opcional, fora do TCC) e `unavailability_reason` (situação "indisponível", fora do TCC). A exclusão definitiva só vale para espaço sem solicitação, em qualquer situação, nem ocupação programada, contando também, no ambiente, as dos subambientes; a exclusão do ambiente alcança os subambientes, e nos demais casos inativa-se. A reativação de ambiente exige bloco ativo, e a de subambiente, ambiente ativo (RN06). Inativar um ambiente alcança os subambientes e aciona os indeferimentos da RN15; reativá-lo não reativa os subambientes (RN06).

### Responsável

Tabela `space_responsibilities`: liga um usuário a um ambiente (nunca a um subambiente), e um ambiente pode ter vários responsáveis (RN08, RF16). O responsável delibera sobre o ambiente e os subambientes dele.

**Responsável designado ativo** é o usuário ligado ao ambiente cujo perfil é `responsible` ou `admin`. Quem desce para `user` mantém as ligações gravadas, mas elas deixam de valer até o perfil voltar (RN08). O administrador ligado a um ambiente delibera ali como responsável, sem justificativa de intervenção; nos demais ambientes com responsável designado ativo, a deliberação dele exige essa justificativa (RN11).

### Parâmetros de reserva

Colunas próprias de cada ambiente e de cada subambiente (RN13):

| Campo | Significado | Origem |
|---|---|---|
| `min_advance_hours` | Antecedência mínima, em horas, entre o registro e o início do primeiro período. Verificada no registro. | RN13 |
| `requires_supervision` | Exige confirmação de supervisão para período fora do horário institucional. | RN17 |
| `requires_technical_preparation` | Depende de preparação prévia ou acompanhamento técnico; só informa o responsável. | RN18 |
| `requires_accompaniment` | Exige confirmação de acompanhamento quando o solicitante é discente. | RN19 |

**Desvio da RN13:** a solicitação não guarda cópia dos parâmetros. Editar um espaço passa a valer também para as solicitações em análise e as reservas deferidas ainda não iniciadas; antes de salvar, o sistema mostra as que serão atingidas, e a alteração fica na auditoria. O tratamento das reservas deferidas atingidas é definido na issue do aviso.

### Horário institucional

Tabela `institutional_schedule_slots`: cada linha é um par dia da semana (`weekday`) e período de aula (`period`) com funcionamento regular (RN16, RF12). Sem linhas, todo período está fora do horário institucional.

Os períodos de aula (M1 a M6, T1 a T6, N1 a N5) e os horários de início são uma lista fixa no código, como o repositório já faz em `app/forms/reservations/schedule_form.rb`, e não uma tabela.

### Solicitação

Tabela `reservation_requests`. A reserva é a solicitação na situação deferida; não há tabela separada.

| Campo | Significado | Origem |
|---|---|---|
| `space_id`, `requester_id` | Espaço e solicitante. | RF03 |
| `date`, `first_period`, `last_period` | Data e períodos consecutivos do mesmo turno. | RN16 |
| `justification` | Justificativa de uso, obrigatória. Não aparece na auditoria. | RN07, RNF09 |
| `usage_term_version_id` | Versão do termo aceita no registro. | RN07 |
| `status` | `under_review`, `approved`, `denied`, `cancelled` ou `completed`, conforme o Quadro 3.3. | Quadro 3.3 |
| `decided_by_id`, `decided_at` | Quem tomou a decisão vigente e quando; `decided_by_id` vazio quando foi o sistema. | RF08, RN14 |
| `denial_reason` | Justificativa do indeferimento, do responsável ou gerada pelo sistema. | RF08, RN12, RN14, RN15, RN21 |
| `intervention_justification` | Justificativa da intervenção do administrador. | RN11 |
| `supervision_confirmed`, `accompaniment_confirmed` | Confirmações declaratórias no deferimento. | RN17, RN19 |

O conflito entre solicitações não é guardado: é apurado pelas regras da RN04 a partir do espaço, da data e dos períodos.

Só a decisão vigente fica na solicitação. A cada nova decisão, inclusive por revisão (RF09), `denial_reason`, `intervention_justification` e as confirmações são regravados, e as confirmações voltam a ser exigidas no redeferimento. Das decisões anteriores, a auditoria guarda o evento (autor, ação, data e hora) e as confirmações registradas, que são eventos próprios do Quadro A.1; o texto de uma justificativa de indeferimento substituída não é guardado.

### Termo de uso

Tabela `usage_terms`, com o título; o texto fica no texto rico do Rails (`action_text_rich_texts`), como já é hoje. Pode haver vários termos, e cada ambiente aponta para um. Ambientes do mesmo bloco podem ter termos diferentes.

A tabela `usage_term_versions` recebe uma cópia do título e do texto a cada cadastro ou edição de um termo. As versões não mudam nem são apagadas, e servem à auditoria: a solicitação aponta para a versão aceita, de modo que se sabe o texto que o solicitante aceitou mesmo depois de o termo ser editado (RN07).

### Ocupação programada

Tabela `scheduled_occupations`: espaço, período letivo (`starts_on`, `ends_on`), dia da semana e períodos de aula (RN21, RF20). Cada linha tem um dia da semana; um registro que abrange vários dias gera uma linha por dia. A tabela `scheduled_occupation_occurrences` guarda cada data gerada dentro do período letivo.

A ocupação programada não é solicitação e não passa pelas situações do Quadro 3.3. Na apuração de conflitos, cada ocorrência vale como reserva deferida (RN21). A inativação do espaço remove as ocorrências ainda não iniciadas (RN15).

### Auditoria

Tabela `audit_logs` (RNF03), uma linha por evento do Quadro A.1, mais a edição de termos de uso (decisão do autor).

| Campo | Significado | Origem |
|---|---|---|
| `user_id` | Autor; vazio quando a ação é do sistema. | RNF03 |
| `action` | Evento do Quadro A.1. | Quadro A.1 |
| `auditable_type`, `auditable_id` | Objeto afetado. | RNF03 |
| `auditable_label` | Rótulo legível do objeto, que permanece depois de uma exclusão definitiva. | RF14, RNF03 |
| `intervention_justification` | Justificativa nas intervenções do administrador. | RN11 |
| `created_at` | Data e hora. | RNF03 |

Os registros só são inseridos: não há alteração nem remoção. A justificativa de uso da solicitação não é copiada para a auditoria (RNF09).

## Regras que atravessam o modelo

- Responsável designado ativo é o usuário de perfil `responsible` ou `admin` ligado ao ambiente; quem desce para `user` mantém as ligações, que deixam de valer (RN08).
- O administrador ligado a um ambiente delibera ali sem justificativa de intervenção; nos demais ambientes com responsável designado ativo, a justificativa é exigida (RN11).
- O acesso é por login direto. A falha de login mostra sempre a mesma mensagem genérica.
- Nenhuma tabela nova tem coluna de campus.

## Comparação com o banco atual

| Tabela ou coluna | Decisão | Motivo |
|---|---|---|
| `campi.name` | manter | Estrutura da equipe, com um campus só cadastrado. |
| `buildings.name` | manter | Nome do bloco. |
| `buildings.campus_id` | manter | Estrutura da equipe. |
| `buildings.status` | nova coluna | Ativo ou inativo (RN06). |
| `departments.name` | manter | Fica na base, sem uso nas regras. |
| `departments.campus_id` | manter | Estrutura da equipe. |
| `sessions.user_id` | manter | Sessão de login. |
| `sessions.token` | manter | Sessão de login. |
| `sessions.ip_address` | manter | Sessão de login. |
| `sessions.user_agent` | manter | Sessão de login. |
| `spaces.campus_id` | manter | Estrutura da equipe. |
| `spaces.building_id` | alterar | Obrigatório no ambiente; vazio no subambiente. |
| `spaces.department_id` | manter | Sem uso nas regras; sai a liberação por departamento. |
| `spaces.usage_term_id` | alterar | Obrigatório no ambiente; vazio no subambiente. |
| `spaces.name` | manter | Unicidade passa a valer dentro do bloco ou do ambiente. O índice atual de nomes sem bloco por campus precisa mudar na #120, ou os subambientes teriam nome único no campus inteiro. |
| `spaces.description` | manter | Descrição do espaço. |
| `spaces.requires_approval` | remover | Aprovação opcional fora do TCC; toda solicitação nasce em análise. |
| `spaces.status` | alterar | Só `active` e `inactive`. |
| `spaces.unavailability_reason` | remover | Situação "indisponível" fora do TCC. |
| `spaces.parent_id`, `spaces.category` e os quatro parâmetros | novas colunas | Subambiente, categoria e parâmetros de reserva (RN05, RN13). |
| `usage_terms.title` | manter | Título do termo. |
| `users.name` | manter | Identificação. |
| `users.email_address` | manter | Login. |
| `users.password_digest` | manter | Login. |
| `users.admin` | remover | Substituída por `role`. |
| `users.department_id` | manter | Sem uso nas regras. |
| `users.role`, `users.institutional_link` | novas colunas | Perfil e vínculo institucional (RF15, RF19). |
| `action_text_rich_texts` | manter | Infraestrutura do Rails; guarda o texto do termo. |
| `active_storage_attachments` | manter | Infraestrutura do Rails para anexos (foto do usuário). |
| `active_storage_blobs` | manter | Infraestrutura do Rails para anexos. |
| `active_storage_variant_records` | manter | Infraestrutura do Rails para anexos. |
| `space_responsibilities` | nova | Responsáveis por ambiente. |
| `usage_term_versions` | nova | Versões do termo, para auditoria. |
| `institutional_schedule_slots` | nova | Horário institucional. |
| `reservation_requests` | nova | Solicitações. |
| `scheduled_occupations` | nova | Ocupações programadas. |
| `scheduled_occupation_occurrences` | nova | Ocorrências das ocupações programadas. |
| `audit_logs` | nova | Auditoria. |

As colunas `created_at` e `updated_at` seguem o padrão do Rails e não estão listadas.

## Desvios do TCC refletidos no modelo

Os motivos estão em [registro-desenvolvimento.md](registro-desenvolvimento.md).

- Editar os parâmetros de um espaço vale para as solicitações em análise, com aviso antes de salvar (RN13 diz o contrário).
- Há vários termos de uso, e cada ambiente tem o seu, obrigatório (o TCC prevê um termo vigente).
- As versões do termo são guardadas para a auditoria, e a edição de termo é auditada.
- O departamento fica na base, sem uso.
- A estrutura por campus da equipe é mantida, com um campus só.

## Multicampi

O modelo é de um campus só. Sobre o pedido de levar o sistema a outros campi, o autor ainda vai confirmar se o orientador quer que isso seja feito. Por isso o multicampi fica para uma fase no final. As tabelas novas não têm coluna de campus para poderem ir sem mudança para o banco de cada campus, se essa fase acontecer.
