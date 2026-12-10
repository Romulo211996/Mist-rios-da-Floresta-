# Interface e combate — etapa de prototipo

## Interface mobile
O LocalScript MDFMobileUI.client.lua cria um painel simples com:
- classe atual, fome, moedas, diamantes e alimentos;
- botoes de compra/equipamento de classe;
- consumir alimento;
- soltar arma equipada;
- ataque de teste.

## Combate
CombatPrototype.server.lua cria duas criaturas de teste e recebe pedidos de ataque. O servidor valida se a ferramenta esta equipada, identifica a classe pelo catalogo, aplica o intervalo entre ataques, verifica alcance e aplica dano. O jogador nao escolhe o dano nem o alvo enviando valores do cliente.

A Espada de Fogo marca a recompensa como carne cozida quando o golpe final e dado com ela. As outras armas geram carne crua. A carne pode ser coletada como alimento.

## Instalar
- MDFMobileUI.client.lua: LocalScript em StarterPlayer/StarterPlayerScripts.
- CombatPrototype.server.lua: Script em ServerScriptService.
- Os scripts anteriores de progressao, soltura de armas e encontros continuam necessarios.

## Limites conhecidos desta rodada
- A interface e uma primeira versao funcional, nao o visual final.
- As criaturas sao alvos estaticos de teste, sem IA de perseguicao.
- O sistema de carne usa um limite provisorio de inventario e ainda sera integrado ao inventario completo por tipo de alimento.
- O combate a distancia seleciona a criatura valida mais proxima dentro do alcance; ainda nao usa mira por toque nem projeteis visuais.
- Dados e desbloqueios continuam temporarios durante a sessao.
- Soltar armas permite compartilhar equipamento; possuir a classe continua sendo necessario para desbloquear permanentemente a classe.
- Testar em servidor privado com pelo menos dois jogadores antes de considerar a troca de armas aprovada.
