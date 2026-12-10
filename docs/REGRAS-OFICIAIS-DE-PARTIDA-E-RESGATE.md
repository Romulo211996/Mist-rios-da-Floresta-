# Regras oficiais de partida — Mistérios da Floresta

Este documento consolida as decisões de design aprovadas. Os valores de balanceamento ainda são provisórios; as regras abaixo são a referência para as próximas implementações.

## 1. Estrutura de salas e partidas

- O fluxo começa no lobby. A seleção, compra e equipamento de classes acontecem no lobby, antes da entrada na floresta.
- Cada partida comporta até 12 jogadores.
- O anfitrião pode iniciar a partida quando o grupo estiver pronto.
- Cada sala/partida terá um código compartilhável.
- Um jogador poderá usar o código para entrar na partida correspondente mesmo depois do início, desde que ainda haja vaga e a partida continue ativa.
- Quem entrar com a partida em andamento deve passar por uma etapa de escolha/equipamento de classe antes de aparecer na área de jogo.
- A entrada tardia não deve reiniciar o mapa nem apagar o progresso da equipe.
- O código público da sala não deve revelar o identificador secreto de acesso ao servidor reservado. A validação e o encaminhamento são feitos no servidor.
- A capacidade máxima de 12 é uma decisão de design do projeto; deve ser configurada e validada nas configurações da experiência Roblox.

## 2. Classes e armas

- Classes são compradas/desbloqueadas no lobby com moedas e/ou diamantes.
- A classe equipada concede suas características e vantagens especiais.
- Armas especiais também podem ser encontradas no mapa durante uma partida, sem exigir a compra da classe correspondente.
- Armas encontradas no mapa são empréstimos temporários daquela partida: não desbloqueiam a classe e não são permanentes.
- Uma arma encontrada pode ser solta e recolhida por outro jogador, respeitando validações do servidor e impedindo duplicação.
- Ao terminar ou encerrar a partida, armas temporárias encontradas são descartadas.
- Para começar partidas futuras com os benefícios e a arma da classe, o jogador precisa desbloquear e selecionar a classe no lobby.

### Armas especiais que podem ser encontradas

- Adaga Vampírica.
- Espada de Fogo.
- Canhão/arma do Ciborgue.
- Disparador Alienígena.

### Vampiro

- A velocidade bônus funciona durante o dia e durante a noite.
- O Vampiro mantém a recuperação pequena de vida ao acertar criaturas.
- A fraqueza ao sol pode ter um segredo intencional e equilibrado que neutralize apenas o dano causado pela luz solar; isso não concede invulnerabilidade a outros danos.
- O segredo é uma mecânica autorizada do jogo, nunca uma falha explorável que comprometa a segurança.

## 3. Bandagens e resgate

- Bandagens são itens encontrados no mapa, por exemplo em baús, construções abandonadas e pontos de exploração. Receitas de fabricação podem ser consideradas futuramente.
- Bandagem simples pode recuperar parte da vida do próprio jogador.
- Uma bandagem adequada também pode ser usada para reviver um companheiro caído.
- Ao chegar à condição de derrota individual, o jogador fica caído no local e não é eliminado por um cronômetro.
- Não existe prazo para encontrar a bandagem e realizar o resgate. O jogador permanece na partida até ser revivido ou até a partida ser encerrada por derrota coletiva.
- O resgate exige que outro jogador encontre e consuma uma bandagem e interaja com o companheiro caído.
- O jogador revivido retorna com vida parcial.
- Enquanto houver ao menos um jogador ativo, os demais podem continuar tentando encontrar bandagens e resgatar os companheiros.

## 4. Derrota coletiva e continuação opcional

- Se todos os jogadores da equipe ficarem caídos, a equipe chega à condição de derrota coletiva.
- A partida é encerrada normalmente e todos retornam ao lobby.
- Como alternativa opcional, o grupo pode comprar uma continuação por Robux para reviver todos e continuar a mesma partida.
- A compra não é obrigatória. O preço e o efeito devem ser mostrados claramente antes da confirmação.
- A continuação deve preservar o mapa e o progresso da partida, restaurando todos os participantes com vida parcial.
- A quantidade de usos por partida ainda será definida; a proposta inicial é um uso por partida.
- A compra deve ser implementada com Developer Product e confirmação exclusivamente pelo fluxo de recibo no servidor (ProcessReceipt). Nunca conceder o benefício apenas porque o cliente informou que comprou.
- O ProductId ainda precisa ser criado/configurado no painel do Roblox. Nenhum ID fictício deve ser colocado no código.

## 5. Regras de segurança e consistência

- O servidor é a autoridade para estado de vida, bandagens, resgates, armas temporárias, códigos de sala, capacidade e compras.
- Clientes podem solicitar ações, mas não podem escolher valores de cura, dano, saldo, número de jogadores ou resultado de compra.
- Um jogador não pode consumir a mesma bandagem duas vezes, reviver repetidamente sem itens, ou duplicar armas por chamadas repetidas.
- A partida deve ter estados explícitos (Lobby, Preparando, Em andamento, Derrota coletiva, Continuação comprada, Encerrada) para evitar transições contraditórias.
- Dados de progresso persistentes e desbloqueios de classe devem ser separados do inventário temporário da partida.

## 6. Pontos ainda a validar antes da implementação final

- Ferramentas reais disponíveis na versão do Studio Lite usada pelo projeto para criar Scripts, ModuleScripts, RemoteEvents, ProximityPrompts e editar serviços.
- Fluxo de servidores reservados e teleporte para entrada tardia.
- Armazenamento temporário e expiração dos códigos de sala.
- Comportamento de jogadores que desconectam enquanto estão caídos.
- Preço do Developer Product e ProductId criado no painel.
- Testes com dois ou mais jogadores e testes de compra em ambiente de teste, antes de publicar.
