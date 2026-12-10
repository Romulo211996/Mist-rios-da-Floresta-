# Sistemas de classes, sobrevivencia e equipamentos

## Objetivo
Criar uma base testavel para economia, classes, fome, coleta de alimentos e identidade das armas. Os numeros sao valores de prototipo, nao valores finais.

## Moedas e diamantes
- Moedas e diamantes devem ser conquistados jogando.
- A loja mostrara custo, descricao e vantagens antes da compra.
- Explorador e a classe inicial.
- O saldo inicial de teste e 2.000 moedas e 10 diamantes; nao e o saldo definitivo.
- A progressao basica nao dependera de Robux.
- A economia definitiva sera balanceada depois dos testes.

## Classes planejadas
| Classe | Identidade | Vantagem principal |
|---|---|---|
| Explorador | Classe inicial | Equilibrio e exploracao |
| Alien | Disparador de energia | Municao infinita, alta cadencia e dano menor |
| Ciborgue | Canhao tecnologico | Dano alto, cadencia menor e municao infinita |
| Soldado Infernal | Espada flamejante | Carne obtida em derrotas com a espada ja vem cozida; mochila ampliada |
| Vampiro | Adaga vampirica | Velocidade e recuperacao limitada de vida ao acertar |

Custos e atributos estao em src/Roblox/Modules/ClassCatalog.lua e sao provisorios.

## Experimentacao e armas compartilhaveis
- Todas as armas de classe devem poder ser soltas no mundo.
- Outro jogador podera recolher uma arma solta e experimenta-la.
- A arma mantem identidade e atributos especiais.
- Usar arma emprestada nao desbloqueia a classe correspondente.
- A classe desbloqueada oferece acesso permanente ao equipamento e as demais vantagens.
- A implementacao deve impedir duplicacao, recolha simultanea e pedidos falsificados.
- A interface de soltar/recolher e a logica final de combate serao implementadas em etapas separadas.

## Fome e alimentacao
- A fome comeca cheia e diminui lentamente.
- Alimentos aparecem como itens coletaveis no cenario.
- A coleta adiciona alimentos ao inventario e concede 5 moedas no prototipo.\n- O limite de alimentos carregados respeita a capacidade definida para a classe; a mochila do Soldado Infernal comporta mais.
- Consumir um alimento recupera parte da barra de fome.
- Fome muito baixa causa apenas penalidade moderada de movimento nesta proposta.
- Nao havera morte automatica, perda de progresso ou destruicao de itens por fome.

## Soldado Infernal e carne cozida
A espada de fogo e a origem da vantagem culinaria: quando o jogador derrota uma criatura usando essa arma, a carne obtida deve ser entregue ja cozida. Nao havera saco de fogo separado. A mochila e normal, porem tem capacidade maior e continua limitada.

## Falhas Favoraveis
O jogo podera ter segredos e interacoes inesperadas intencionais que deem pequenas vantagens, como atalhos, descobertas de recursos ou interacoes curiosas com objetos. Devem ser divertidas, nao destrutivas e nao permitir duplicacao abusiva, travamento de outros jogadores ou quebra da economia.

## Limites tecnicos
- O script mantem dados apenas durante a sessao; ainda nao usa DataStore.\n- Um evento interno do servidor foi preparado para recompensas futuras de atividades validadas.
- Loja e inventario precisam de interface.
- O codigo cria atributos e ferramentas de teste, mas ainda nao implementa combate completo.
- A carne cozida sera conectada ao sistema de criaturas e recompensas quando ele existir.
- Soltura e recolha de armas precisam ser implementadas e testadas com dois jogadores.
- Dano, cadencia, alcance, custos e ritmo da fome serao ajustados apos testes reais.


## Arquivos desta etapa

- src/Roblox/Modules/ClassCatalog.lua: catálogo de classes, custos e atributos iniciais das armas.
- src/Roblox/Systems/PlayerProgression.server.lua: saldo de teste, compra/equipamento de classes, fome, coleta e consumo de alimentos.
- src/Roblox/Systems/WeaponDropService.server.lua: soltar e recolher a mesma ferramenta no mundo, sem criar cópia.

### Instalação do protótipo no Roblox

1. Em ServerScriptService, criar uma pasta chamada Modules.
2. Criar um ModuleScript chamado ClassCatalog dentro de Modules e copiar o conteúdo do arquivo correspondente.
3. Criar um Script chamado PlayerProgression e copiar o conteúdo do arquivo correspondente.
4. Criar outro Script chamado WeaponDropService e copiar o conteúdo do arquivo correspondente.
5. Executar primeiro em ambiente de teste privado.

A interface ainda precisa chamar as funções remotas ComprarClasse, EquiparClasse e ConsumirAlimento. Para soltar uma arma, um LocalScript da interface deve chamar MDF_Remotes.SoltarArma:FireServer(ferramentaSelecionada). Não aceite valores de moeda ou dano enviados pelo cliente: a validação deve permanecer no servidor.


## Recompensas e capacidade no prototipo

- O saldo inicial de teste foi definido em 2.000 moedas e 10 diamantes para permitir experimentar a loja; esses valores nao sao definitivos.
- Coletar um alimento concede 5 moedas no prototipo.
- O limite de alimentos carregados respeita a capacidade da classe: o Soldado Infernal tem capacidade maior.
- Um BindableEvent interno do servidor permite que futuros sistemas concedam moedas e diamantes por atividades validadas.
