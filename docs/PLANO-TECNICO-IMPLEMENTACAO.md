# Plano técnico de implementação — Mistérios da Floresta

## Estado verificado do protótipo

Os scripts existentes na branch `desenvolvimento` foram lidos para planejar a integração. Isso foi uma inspeção estática; eles ainda não foram executados dentro do Roblox.

### O que já existe

- Catálogo de classes com Explorador, Alien, Ciborgue, Soldado Infernal e Vampiro.
- Compra/equipamento de classes e estatísticas de fome/alimentos em memória.
- Criação de uma ferramenta simples para a arma da classe.
- Serviço inicial para soltar e recolher ferramentas.
- Criaturas de teste e combate básico.
- Interface móvel de protótipo para ações da partida.
- Encontros experimentais com dragões.

### Lacunas identificadas

- A progressão atual equipa uma classe no personagem e não separa claramente lobby e partida.
- Foi adicionado um primeiro serviço de salas em `src/Roblox/Systems/Matchmaking.server.lua`: anfitrião, código de seis caracteres, servidor reservado, registro temporário no MemoryStore e tentativa de entrada tardia pelo mesmo código. É um protótipo estático ainda não executado no Roblox.
- O serviço depende de configurar `Max Players = 12` no Place. A capacidade real do servidor reservado deve ser validada em teste; o script não consegue alterar sozinho essa configuração.
- A seleção visual de classes no lobby ainda não foi implementada. A interface móvel atual ainda mostra a loja durante a partida.
- A posse de classes e moedas ainda é somente em memória no protótipo antigo. Como o teleporte muda de servidor, a transferência/persistência segura desses dados precisa ser implementada antes de bloquear a troca de classe no jogo ou considerar o fluxo pronto.
- A entrada tardia ainda não possui tela de seleção de classe antes de liberar o jogador no mapa.
- O combate atual não possui estado de jogador caído e a morte normal do Humanoid ainda não foi substituída por um sistema de resgate.
- Foi adicionado `BandageRescue.server.lua` com coleta de bandagens em pontos de teste, cura própria, prompt para reviver companheiro sem prazo e marcador de derrota coletiva. É protótipo estático; a detecção de vida baixa precisa de testes e centralização de dano antes de produção.
- As armas são geradas como armas da classe, mas ainda não há catálogo de armas temporárias encontradas no mapa nem limpeza vinculada ao fim da partida.
- O sistema de bandagens marca derrota coletiva, mas ainda não existe tela de derrota, encerramento/retorno ao lobby nem Developer Product de continuação.
- Não existe Developer Product configurado; a integração de Robux depende de um ProductId real criado no painel e de ProcessReceipt no servidor.
- O catálogo atual dá bônus de velocidade ao Vampiro, mas não implementa explicitamente a regra de velocidade igual durante dia e noite nem o segredo que neutraliza somente o dano solar.

## Ordem de implementação

### Etapa 1 — Base de estado de partida
1. Criar um módulo único de estados e transições de partida.
2. Implementar persistência/transferência validada de dados permanentes do jogador (classes desbloqueadas/moedas) e separar dos dados temporários da partida (armas encontradas, bandagens e estado de resgate).
3. Definir capacidade de 12 e validar toda entrada no servidor.
4. Criar testes de transição: lobby → preparação → partida → derrota/encerramento.

### Etapa 2 — Lobby e salas
1. Criar seleção de classe no lobby, não na interface de exploração.
2. Criar interface de anfitrião e participantes, com pronto/não pronto.
3. Integrar a interface aos remotes `MDF_CriarSala`, `MDF_IniciarPartida`, `MDF_EntrarPorCodigo` e `MDF_ConsultarSala` já preparados.
4. Persistir/transferir classes desbloqueadas e moedas de forma segura entre servidores.
5. Validar código, servidor reservado, capacidade configurada em 12 e entrada tardia.
6. Ao entrar tarde, apresentar seleção de classe antes de liberar o personagem no mapa.
7. Testar limite, código inválido, sala cheia, partida encerrada e desconexões.

### Etapa 3 — Bandagens e estado caído
1. Protótipo criado em `src/Roblox/Systems/BandageRescue.server.lua`: cinco pontos fixos de coleta, limite de cinco bandagens, cura própria de 25 pontos e reviver outro jogador com 35% da vida.
2. O prompt de resgate não tem temporizador de expiração; a bandagem é consumida no servidor.
3. A detecção de jogador caído usa HealthChanged como protótipo. Antes de produção, substituir por dano centralizado para impedir que Humanoid.Died/respawn automático concorram com o estado caído.
4. O serviço marca derrota coletiva quando todos os participantes observados estão caídos, mas ainda não encerra a partida nem exibe tela de compra.
5. Testar com dois ou mais jogadores: dano fatal, resgate, bandagem insuficiente, duas tentativas simultâneas, saída de jogador e ausência de cronômetro.

### Etapa 4 — Derrota coletiva e continuação
1. Detectar quando todos os participantes da partida estão caídos.
2. Bloquear novas ações de combate e apresentar a tela de derrota.
3. Permitir encerramento normal ou oferta opcional de continuação.
4. Criar e configurar Developer Product real no painel Roblox.
5. Implementar ProcessReceipt no servidor, idempotente e vinculado à partida correta.
6. Restaurar o grupo e continuar o mesmo mapa somente após recibo validado.
7. Testar compra cancelada, recibo repetido, recibo atrasado e partida já encerrada.

### Etapa 5 — Armas temporárias e Vampiro
1. Criar catálogo de armas especiais encontráveis.
2. Criar pontos de exploração e desafios que concedem armas temporárias.
3. Permitir soltar/recolher sem duplicação.
4. Remover armas temporárias ao encerrar a partida, sem alterar classes desbloqueadas.
5. Aplicar velocidade do Vampiro em qualquer período do ciclo dia/noite.
6. Implementar segredo intencional que remove apenas o dano solar; outros danos continuam normais.

### Etapa 6 — Integração e testes
1. Adaptar a interface móvel para lobby, sala, código, inventário e resgate.
2. Testar em servidor privado com múltiplos jogadores.
3. Testar entrada tardia e partidas de 12 participantes.
4. Fazer revisão de segurança de todos os RemoteEvents/RemoteFunctions.
5. Validar compatibilidade com Studio Lite antes de orientar a montagem pelo celular.

## Critérios para considerar pronto

- Nenhuma classe é selecionada no meio da exploração como fluxo principal; a seleção acontece no lobby.
- Até 12 jogadores entram na mesma partida, inclusive por código após o início, se houver vaga.
- Jogadores caídos permanecem resgatáveis sem prazo enquanto a partida existir.
- A derrota coletiva encerra a partida, exceto se a compra opcional for confirmada no servidor.
- Armas encontradas são temporárias e desaparecem ao fim da partida.
- Armas encontradas não desbloqueiam classes nem habilidades permanentes.
- Todos os efeitos de jogo e compras são validados no servidor.

## Observação sobre o ambiente de desenvolvimento

A estrutura de código pode ser preparada no GitHub, mas não se deve presumir que Studio Lite importe automaticamente pastas ou projetos. Antes da montagem, confirmar quais objetos e serviços a versão disponível permite criar e editar. Nenhum script é considerado testado até ser executado e validado dentro do Roblox.
