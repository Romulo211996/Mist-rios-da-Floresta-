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

Antes de colar os scripts, confirme se a versão atual do Studio Lite permite criar ModuleScripts, Scripts e pastas nos serviços indicados. Se não permitir, não force uma instalação incompleta: primeiro vamos adaptar o fluxo às ferramentas disponíveis.

## Regras e plano das próximas etapas

- `docs/REGRAS-OFICIAIS-DE-PARTIDA-E-RESGATE.md` — regras aprovadas para lobby, 12 jogadores, códigos de entrada tardia, armas temporárias, Vampiro, bandagens e derrota coletiva.
- `docs/PLANO-TECNICO-IMPLEMENTACAO.md` — auditoria estática do protótipo atual, ordem de implementação e critérios de teste.

A próxima implementação deve começar pela base de estado de partida e pelo lobby. Não instalar os sistemas antigos como se já fossem o fluxo final: a progressão atual ainda equipa classes diretamente no personagem e precisa ser adaptada para seleção no lobby.
