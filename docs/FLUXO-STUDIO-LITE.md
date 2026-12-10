# Fluxo de trabalho pelo celular

## Objetivo

Usar o GitHub como local principal de planejamento, documentação e preparação de scripts. Usar o Studio Lite para as tarefas de montagem e acabamento que a ferramenta realmente oferecer.

## Limite importante

Não presumir que o Studio Lite consiga clonar um repositório, importar uma pasta inteira ou executar automaticamente uma estrutura de projeto do GitHub. As possibilidades variam conforme as ferramentas disponíveis na experiência.

## Procedimento para cada recurso

1. Preparar o script ou as instruções no GitHub.
2. Identificar onde o recurso deve ser criado no ambiente Roblox.
3. Verificar se o Studio Lite permite criar o objeto, inserir o script ou colar o código necessário.
4. Se permitir, inserir uma parte pequena por vez.
5. Testar imediatamente.
6. Registrar qualquer ferramenta ausente ou erro para adaptar a implementação.

## Prioridade de compatibilidade

- Preferir recursos básicos do Roblox e scripts Luau simples.
- Evitar depender de plugins, comandos de terminal ou ferramentas exclusivas do Studio tradicional.
- Evitar grandes blocos de código difíceis de colar em telas pequenas.
- Dividir scripts por responsabilidade.
- Não inserir segredos, senhas, tokens ou dados pessoais nos scripts.

## Informações que precisamos confirmar no Studio Lite

- É possível criar e editar Scripts?
- É possível criar objetos dentro de Workspace e ServerScriptService?
- Existe uma forma de copiar e colar código Luau?
- É possível salvar/publicar a experiência pela própria ferramenta?
- Quais tipos de objetos e propriedades podem ser editados?

Essas verificações serão feitas antes de escolher uma técnica que dependa delas.


## Scripts e módulos preparados

- src/Roblox/Modules/ClassCatalog.lua — ModuleScript em ServerScriptService/Modules.
- src/Roblox/Modules/CreatureCatalog.lua — ModuleScript em ServerScriptService/Modules.
- src/Roblox/Systems/PlayerProgression.server.lua — Script em ServerScriptService.
- src/Roblox/Systems/WeaponDropService.server.lua — Script em ServerScriptService.
- src/Roblox/Systems/DragonEncounter.server.lua — Script em ServerScriptService.
- src/Roblox/Systems/Matchmaking.server.lua — Script em ServerScriptService; usa MemoryStoreService e TeleportService para códigos e servidores reservados. Não instalar/testar sem confirmar suporte a esses serviços.
- src/Roblox/Systems/BandageRescue.server.lua — Script em ServerScriptService; cria coleta de bandagens e prompt de resgate nos servidores reservados.

Ordem de instalação prevista quando os recursos forem confirmados: (1) ModuleScripts ClassCatalog e CreatureCatalog em ServerScriptService/Modules; (2) PlayerProgression; (3) WeaponDropService; (4) DragonEncounter; (5) Matchmaking; (6) BandageRescue; (7) CombatPrototype; (8) MDFLobbyUI e MDFMobileUI como LocalScripts em StarterPlayer/StarterPlayerScripts. MDFLobbyUI aparece no servidor público/lobby; MDFMobileUI aparece no servidor reservado da partida. O serviço de bandagens cria o RemoteFunction usado pela interface.

Antes de colar os scripts, confirme se a versão atual do Studio Lite permite criar ModuleScripts, Scripts, LocalScripts e pastas nos serviços indicados. Confirme também suporte a MemoryStoreService, ReserveServerAsync e TeleportAsync. Se não permitir, não force uma instalação incompleta: primeiro vamos adaptar o fluxo às ferramentas disponíveis.

## Regras e plano das próximas etapas

- `docs/REGRAS-OFICIAIS-DE-PARTIDA-E-RESGATE.md` — regras aprovadas para lobby, 12 jogadores, códigos de entrada tardia, armas temporárias, Vampiro, bandagens e derrota coletiva.
- `docs/PLANO-TECNICO-IMPLEMENTACAO.md` — auditoria estática do protótipo atual, ordem de implementação e critérios de teste.

A primeira versão do serviço de salas foi preparada em `Matchmaking.server.lua`. Ela gera um código de seis caracteres, registra temporariamente o código no MemoryStore e encaminha o grupo para um servidor reservado; quem digitar o código depois solicita entrada no mesmo servidor. O identificador secreto do servidor fica apenas no servidor.

Antes de instalar, ainda é necessário confirmar no Studio Lite se é possível criar Scripts em ServerScriptService e se a experiência permite MemoryStoreService, ReserveServerAsync e TeleportAsync. Configure também `Max Players = 12` nas configurações do Place. A capacidade não é definida apenas pela constante do script.

A interface inicial do lobby foi criada em `src/Roblox/Client/MDFLobbyUI.client.lua`: seleção/compra de classes, criar sala, iniciar partida e entrar por código. A interface antiga de sobrevivência agora fica oculta no lobby e aparece no servidor reservado. O serviço de matchmaking também prepara um pacote de dados por jogador (classe escolhida, classes desbloqueadas e carteira) e o PlayerProgression o recebe no teleporte inicial. Isso é transferência entre servidores da mesma sessão, não persistência permanente em DataStore. Ainda falta a seleção de classe para quem entra depois por código, além da lista nominal de participantes e controles de anfitrião na interface. O protótipo de bandagens foi adicionado (cura, coleta, prompt de resgate sem prazo e marcador de derrota coletiva), mas ainda não foi testado e a detecção de queda precisa ser substituída por dano centralizado antes de produção. A tela de derrota e o Developer Product continuam pendentes. Os serviços são código preparado, não validados em execução.
