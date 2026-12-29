# Imperium Helper (`nucleo\helper`)

Um personagem dentro da imagem, o **Imperium Helper**, que **só orienta a sessão** até o objeto de que ela precisa; e
**cada objeto da imagem diz o que é e para que serve**.

## O que tem

- `ImperiumHelper` (categoria `Imperium-Helper`), só lado da classe. Não roda o pedido, não abre programa, não grava: devolve texto (`ImperiumCru`).
  - `ImperiumHelper oi`: quem é e os pedidos que entende.
  - `ImperiumHelper preciso: 'ler uma planilha do excel'` (ou `preciso:ate:`): os objetos que servem, cada um com a família, a primeira frase do
    comentário (o que é) e "chegar:" (o exemplo do comentário que começa pelo nome da classe; senão as mensagens de criação). No fim, a ficha e o cartão.
  - `ImperiumHelper oQueE: #ImperiumPlanilha` (classe, nome ou objeto): família, superclasse, o comentário inteiro (o que é e para que serve), como chegar,
    mensagens públicas da classe e do objeto, onde ver a fonte e o cartão de receitas.
  - `ImperiumHelper familias` (mapa: família, quantos objetos, a porta) e `ImperiumHelper familia: 'pdf'` (os objetos, um por linha).
  - `ImperiumHelper semDescricao`: objetos que não dizem o que são (tem de ser vazio). `ImperiumHelper esquece` refaz o índice.
- `quemSou` em todo objeto e toda classe (`Object class>>quemSou` e `Object>>quemSou`, extensão `*Imperium-Helper`): `ImperiumPlanilha quemSou`,
  `(ImperiumPasta em: 'C:\x') quemSou`.
- `Imperium-Helper-Descricoes.st`: a descrição das **36 classes que vieram só com o comentário-modelo do Cuis** ("Main comment stating…"), escrita a partir da
  anatomia de cada uma (variáveis, mensagens, quem usa). Só troca o comentário-modelo; comentário de verdade nunca é tocado. Se a classe ganhar
  comentário no próprio fonte, apague a linha dela daqui.

## Como ele escolhe

Pedido em português → palavras sem acento, no singular, sem as vazias ("de", "preciso", "numa"…), mais os sinônimos (excel → planilha, xlsx).
Pontos por classe: nome 6, família 4, primeira frase 3, nome de mensagem 2, comentário 1 por ocorrência (até 3), mais 3 por termo achado; termo do
pedido vale o dobro do sinônimo. Classe citada nos cartões de receitas (`mcp\cartoes`) ganha 12 (é porta de entrada); a porta principal de cada
assunto (`portaDoAssunto`: excel → `ImperiumPlanilha`, banco → `ImperiumPontePg`, juntar → `Imperium`…) ganha 15 por termo. Pedido de leitura afasta as classes
que gravam (nova, gerador, escritor) e pedido de gravação as aproxima. Só entram as classes `Imperium…` das famílias `Imperium-…` (classes do próprio Cuis,
como `ImplicitLiteralFinder`, ficam fora). Índice feito na primeira pergunta e refeito quando a imagem ganha ou perde classe.

## Carregar e testar

- Carregar: `Compiler evaluate: 'G:\Meu Drive\Imperium\nucleo\helper\carrega.st' asFileEntry fileContents` (no `montagem\pacotes.txt`, depois de todas
  as famílias e antes do índice do `imperium_ajuda`).
- Testar, numa cópia da imagem: `imperium.sh -bruto -max 0 -f 'G:\Meu Drive\Imperium\nucleo\helper\teste.st'` → esperado **OK 30 / FALHA 0** (14 pedidos
  de todo dia com a porta certa em 1º, em menos de 3 s; ficha; `quemSou`; mapa; nenhum objeto sem descrição; só orienta).
- Cartão: `mcp\cartoes\helper.txt` (`imperium_ajuda('helper')`), conferido por `mcp\testa_cartoes.sh helper`.

## Como ampliar

- Pedido que cai errado: acrescente o sinônimo em `sinonimos` ou a porta em `portaDoAssunto` e um caso em `teste.st` (seção dos pedidos de todo dia).
- Classe nova: o comentário dela, no próprio fonte, diz o que é, para que serve e, de preferência, um exemplo que começa pelo nome da classe
  (`ImperiumX em: 'C:\x'`): é dele que sai o "chegar:". O teste 14 recusa classe sem descrição.
