# #122: Autenticação e menu por perfil

- **Situação:** desenho, protótipo no Claude Design, fonte Inter e 19 testes aprovados pelo autor em 2026-12-25; implementada e verificada; envio aprovado pelo autor em 2026-12-25.
- **Branch:** `feat/LuizGustavoSantiagoo/122-autenticacao-e-menu-por-perfil`, a partir da `ambientesutf`.
- **PR:** ainda não aberto.
- **Requisitos:** RF01; RNF02.

## Objetivo

Adequar o login existente aos três perfis: cada pessoa vê no menu só o que o seu perfil permite, e o servidor também recusa o acesso.

## Critérios de aceitação

- [x] O login válido leva ao menu do perfil; o inválido mostra uma mensagem de erro.
- [x] Uma página interna sem login redireciona para a autenticação.
- [x] O servidor recusa o acesso de um perfil não autorizado.

Fora do escopo: autenticação institucional e cadastro de usuários pela tela.

## Situação encontrada (2026-12-25)

- O login, a mensagem de erro e o redirecionamento de quem não entrou já existem e têm testes.
- A área administrativa já recusa quem não é administrador e só aparece no menu do administrador.
- O responsável tem hoje o mesmo menu do usuário comum. Nenhuma página é própria dele; a lista de solicitações vem na #137.
- O aviso de excesso de tentativas de login não chega à tela: o controller do login não declara o tipo de mensagem `warning`.

## Desenho

- **Menu:** "Dashboard" e "Minhas reservas" para todos; "Solicitações recebidas" para responsável e administrador; "Área administrativa" só para administrador. Os nomes que já existem no sistema são mantidos.
- **Página "Solicitações recebidas":** provisória, informa que a lista ainda não está disponível. A #137 a substitui.
- **Servidor:** a página recusa o usuário comum com a tela de acesso negado que já existe.
- **Aviso de excesso de tentativas:** passa a aparecer.

## Testes previstos

1. O menu do usuário comum não mostra "Solicitações recebidas" nem "Área administrativa".
2. O menu do responsável mostra "Solicitações recebidas" e não mostra "Área administrativa".
3. O menu do administrador mostra as duas opções.
4. Sem login, todas as páginas do sistema redirecionam para a autenticação, exceto a de login (ampliado a pedido do autor em 2026-12-25).
5. O usuário comum é recusado em "Solicitações recebidas".
6. O responsável abre "Solicitações recebidas".
7. O administrador abre "Solicitações recebidas".
8. O responsável é recusado na área administrativa.
9. O excesso de tentativas de login mostra o aviso.
10. No navegador, o responsável faz login e chega à página pelo menu.

Acrescentados com o menu que encolhe:

11. O botão recolhe o menu, que passa a mostrar só os ícones.
12. O botão expande o menu de volta.
13. O menu continua recolhido ao mudar de página.
14. O logo leva ao Dashboard.

Acrescentados com o botão do usuário, depois do código:

15. O botão abre o menu, e Esc fecha e volta para o botão.
16. Clicar fora fecha o menu.
17. "Sair" encerra a sessão e volta para o login.

Acrescentados ao conferir as rotas do Rails:

18. Só quem entrou no sistema envia arquivos.
19. Só quem entrou no sistema abre arquivos, mesmo tendo o link.

## Pontos da revisão para o código

- Lembrar entre as páginas se o menu está recolhido, sem salto ao carregar.
- Manter o menu e o cabeçalho visíveis ao rolar a página.
- Mostrar o nome do ícone também com o foco do teclado, e não só com o mouse.
- Manter o foco no botão ao recolher e expandir; no celular, fechar com Esc e com toque fora.
- Conferir em 320 px de largura.

## Registro do que foi feito

| Data | O que foi feito | Resultado |
|---|---|---|
| 2026-12-25 | Leitura da issue, dos padrões de tela e do código de login, menu e acesso | Situação descrita acima |
| 2026-12-25 | Autor aprovou o menu, a página provisória, a correção do aviso e os 10 testes | Protótipo antes do código |
| 2026-12-25 | Protótipo no Claude Design: menu dos três perfis, página nova e menu no celular | Aguardando a aprovação do autor |
| 2026-12-25 | Autor pediu que as telas sigam o Design System da UTFPR | Fontes oficiais localizadas no portal da universidade |
| 2026-12-25 | Protótipo refeito com o Design System: faixa amarela, logo colorido, menu na horizontal e fonte Inter | Aguardando a aprovação do autor |
| 2026-12-25 | Autor recusou o menu horizontal e pediu menu lateral, com as opções de cada perfil, em todos os tamanhos | Protótipo refeito: três perfis e página nova em computador, tablet e celular; aguardando a aprovação do autor |
| 2026-12-25 | Autor pediu o logo no topo à esquerda, com link para o início, e um botão para expandir e recolher o menu, deixando só os ícones | Protótipo refeito, com os botões funcionando; aguardando a aprovação do autor |
| 2026-12-25 | Autor pediu topo todo amarelo, letras dos botões sempre pretas e revisão por um agente no papel de frontend sênior | 13 achados, corrigidos no protótipo; aguardando a aprovação do autor |
| 2026-12-25 | Autor pediu fundo cinza com cards brancos e um botão do usuário com "Meu perfil" e "Sair" | Feito no protótipo |
| 2026-12-25 | Autor aprovou o protótipo, a fonte Inter e os testes 11 a 14 | Início do código |
| 2026-12-25 | Segunda revisão do protótipo pelo agente | 13 achados anteriores resolvidos; 7 detalhes do menu do usuário e do card em 320 px tratados no código |
| 2026-12-25 | Testes escritos antes do código | Falharam pelos motivos esperados |
| 2026-12-25 | Menu por perfil, cabeçalho, fonte Inter, página provisória e aviso de tentativas | Suítes completas sem falhas |
| 2026-12-25 | Testes 15 a 17, aprovados pelo autor | Passaram; com o comportamento de fechar retirado de propósito, o 15 e o 16 falharam |
| 2026-12-25 | Autor pediu que o teste 4 valha para todas as páginas | Teste percorre todas as rotas; com uma página aberta de propósito, ele falhou |
| 2026-12-25 | Autor decidiu que só o login abre sem autenticação | Os Termos de uso, antes públicos, passaram a exigir login; o link saiu da tela de login |
| 2026-12-25 | Um teste de campus falhou conforme a ordem de execução | O teste do menu recolhido deixava o cookie no processo; corrigido e repetido nas ordens que falhavam |
| 2026-12-25 | Conferência das rotas do Rails: era possível enviar e abrir arquivos sem login | Fechadas, com os testes 18 e 19 escritos antes; `/up` continua aberta, para o servidor verificar se o sistema está no ar |

## O que foi implementado

- **Perfis:** `User#reviews_requests?` diz quem analisa solicitações (responsável e administrador). O menu e a página usam a mesma regra.
- **Página "Solicitações recebidas":** `/users/received_requests`, provisória até a #137. O usuário comum recebe a tela de acesso negado.
- **Menu lateral:** recolhe e expande em todos os tamanhos. No computador e no tablet, um cookie guarda a escolha, e a página já vem do servidor no estado certo. No celular, começa recolhido e abre sobre a página.
- **Ícones recolhidos:** o nome aparece ao lado com o mouse e com o foco do teclado.
- **Cabeçalho:** faixa amarela, logo com link para o Dashboard e botão do usuário com "Meu perfil" e "Sair".
- **Fonte Inter:** servida pelo próprio sistema, sem pedir nada a terceiros (licença OFL junto do arquivo).
- **Aviso de excesso de tentativas de login:** passou a aparecer.
- **Telas de campus:** o menu próprio delas também recolhe. Os itens usam o mesmo estilo.
- **Ajustes para 320 px:** tabelas de blocos e departamentos e botões da confirmação da reserva, porque a coluna de ícones ocupa 73 px.

## Testes

- Novos: `main_menu_test.rb` (3), `received_requests_controller_access_test.rb` (3), `authentication_required_test.rb` (1, percorre todas as rotas do sistema), `file_access_test.rb` (2), `sessions_controller_rate_limit_test.rb` (1), `responsible_user_menu_test.rb` (1), `collapsible_sidebar_test.rb` (3), `user_menu_test.rb` (3) e um em cada um de `home_controller_access_test.rb` (admin) e `home_controller_test.rb` (usuários).
- Adaptados ao menu novo: `sidebar_menu_on_phone_test.rb` (6), `hello_test.rb`, o teste do botão em `home_controller_test.rb` e quatro testes de campus no celular.

## Pontos em aberto

- **"Meu perfil"** não leva a lugar nenhum: a página não existe e nenhuma issue a prevê. O link já estava assim.
- **Termos de uso (`/termos-de-uso`):** a página exige login, mas nenhum link leva a ela depois de entrar.
- **Ícones do menu de campus:** "Visão geral" e "Departamentos" continuam preenchidos; padronizar na #150.

## Verificação

- `bin/rails test`: 604 testes, 0 falhas (eram 592).
- Testes de sistema: 92, 0 falhas (eram 85).
- RuboCop, ERB Lint, Brakeman, Bundler Audit e a auditoria do importmap: sem apontamentos.
