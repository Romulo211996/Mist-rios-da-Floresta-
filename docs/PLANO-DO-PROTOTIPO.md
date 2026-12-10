# Plano do primeiro protótipo

## Objetivo

Construir uma fatia pequena do jogo que prove o ciclo principal: entrar na floresta, explorar, encontrar algo incomum e registrar a descoberta.

## Região 01 — Clareira do Primeiro Encontro

Elementos planejados:
- Área inicial segura e fácil de reconhecer.
- Clareira central como ponto de orientação.
- Caminho principal que conduz a uma pequena área de observação.
- Árvores, pedras, vegetação e desníveis leves como referências visuais.
- Um local reservado para o primeiro encontro com uma criatura.

## Sequência de teste

1. Jogador aparece na área inicial.
2. Consegue identificar o caminho principal.
3. Explora a clareira e encontra um ponto de interesse.
4. Interage com o ponto de interesse.
5. Recebe uma mensagem ou registro de descoberta.
6. Pode continuar explorando sem ficar preso em uma sequência obrigatória.

## Sistemas planejados após validar a exploração

### Moedas, diamantes e classes
- Definir atividades que concedem moedas comuns.
- Reservar diamantes para objetivos e descobertas especiais, sem exigir pagamento.
- Criar uma tela que mostre classes, especialidades, vantagens e custo.
- Permitir desbloqueio com a moeda correspondente.
- Testar se as classes são equilibradas e se nenhuma é necessária para concluir o jogo.
- Definir mais tarde se o jogador poderá trocar de classe e em quais condições.

### Fome e alimentos
- Criar um indicador de fome simples.
- Fazer a fome diminuir em ritmo lento e previsível.
- Adicionar alguns alimentos coletáveis na região.
- Permitir guardar e consumir alimentos pelo inventário.
- Testar consequências leves, como redução de energia para correr quando a fome estiver muito baixa.
- Evitar punições severas, perda de itens ou perda de progresso por fome.

## Requisitos para celular

- Evitar excesso de peças pequenas e efeitos simultâneos.
- Manter caminhos e objetos importantes visualmente claros.
- Não depender de precisão extrema de toque.
- Interface com botões grandes e texto curto.
- Testar com qualidade gráfica baixa e aparelho de recursos limitados.

## Critérios de conclusão do protótipo

- A região pode ser percorrida sem bloqueios.
- O ponto inicial é identificável.
- O caminho e o ponto de interesse são reconhecíveis.
- A interação funciona mais de uma vez sem duplicar estados indevidamente.
- O desempenho permanece aceitável em um celular de entrada/intermediário.

## Próxima expansão

Depois de validar a região inicial:
- Adicionar um segundo caminho opcional.
- Criar o primeiro encontro com um dragão jovem.
- Registrar a criatura no diário do jogador.
- Expandir os sistemas de classes e fome em módulos separados, com testes próprios.


## Progresso de desenvolvimento

- [x] Estrutura inicial da clareira de teste.
- [x] Catálogo inicial de classes e atributos das armas.
- [x] Base de moedas, diamantes, compra e equipamento de classes (dados temporários).
- [x] Base de fome, coleta e consumo de alimentos.
- [x] Capacidade de alimentos carregados varia conforme a classe.
- [x] Serviço de soltar e recolher armas de classe.
- [x] Primeiros encontros de teste com dragão jovem e adulto.
- [x] Primeira interface móvel de loja, fome, inventário e seleção de classe (protótipo).
- [x] Combate básico de teste com criaturas, recompensas e carne (protótipo).
- [ ] Carne cozida pela Espada de Fogo ao derrotar criaturas.
- [ ] Crescimento dos dragões jovens e sistema de companheiros.
- [ ] Persistência segura dos dados.
- [ ] Testes reais no Studio Lite com dois jogadores.

A marcação indica código preparado no repositório, não que os sistemas já tenham sido executados e aprovados dentro do Roblox.
