# Dragoes e criaturas — primeira base

## Direcao confirmada
- O mundo tera varias especies e diferentes niveis de raridade.
- Poderao ser encontrados dragoes jovens e adultos.
- Dragoes jovens poderao crescer junto com o jogador.
- Dragoes adultos exigirao que o jogador conquiste sua confianca.
- Especies, nomes, aparencias, raridades e requisitos desta primeira versao sao prototipos e podem ser alterados.

## Primeiros encontros de teste
| Especie provisoria | Estagio | Raridade de teste | Interacoes para vinculo |
|---|---|---|---:|
| Draco da Nevoa | Jovem | Raro | 2 |
| Dragao Musgoso | Adulto | Incomum | 4 |

O jogador precisa interagir mais de uma vez. Existe um intervalo entre interacoes para impedir que o prompt seja repetido rapidamente. Ao concluir, a criatura aparece na colecao da sessao.

## Arquivos
- src/Roblox/Modules/CreatureCatalog.lua: dados das especies de teste.
- src/Roblox/Systems/DragonEncounter.server.lua: cria os dois encontros e registra a confianca.

## O que ainda falta
- Modelos visuais completos, animacoes, sons e comportamentos.
- Sistema de companheiro que acompanha o jogador.
- Crescimento dos jovens por marcos de progresso, sem depender apenas de tempo desconectado.
- Persistencia da colecao e dos vinculos.
- Regras de encontro, fuga, alimentacao e preferencias especificas por especie.
- Balancear raridades e requisitos com testes.

## Observacao
O script atual e um prototipo de interacao e colecao. Ele nao representa ainda a versao final dos dragoes nem implementa crescimento ou companheirismo.
