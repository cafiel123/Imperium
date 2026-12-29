# Cascata: propagar a revisão de uma fonte aos documentos que dependem dela (família W25)

Categoria `Imperium-Cascata`, 6 classes. Lê mapas em JSON (de que fontes depende cada documento, quem o gera e como se confere) e guarda um
`estado.json` no mesmo formato da linha de comando `cascata.py` (externa, opcional): dá para planejar aqui e executar lá, ou o contrário.

- **Carregar**: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\nucleo\cascata\carrega.st' asFileEntry` (carrega `nucleo\fila` e `nucleo\caixa` se faltarem, e o
  pacote `Compression` do Cuis; usar na chamada seguinte).
- **Testar**: `imperium.sh -bruto -max 0 -t 400 -f teste.st` numa cópia da imagem (7 casos: expressão regular, curinga, execução com falha,
  caminho protegido, termos em texto grande, linha de comando).
- **Caminho sempre completo** (`C:\…`) em estado, rodada, saída e relatório.
- **Pastas**: mapas por nome em `<IMPERIUM_SCRIPTS>\mapas` (sem a variável, `%LOCALAPPDATA%\imperium_trabalho\cascata\mapas`); estado e rodadas em
  `%LOCALAPPDATA%\imperium_trabalho\cascata\<mapa>`.

## Comandos

`c := (ImperiumCascata mapa: 'exemplo') var: 'REV' valor: '03'` (nome do mapa, ou o caminho de um `.json`).

| `cascata.py` | Imperium |
|---|---|
| `mapas` / `validar` | `ImperiumCascata mapas` / `c valida` |
| `plano` / (não havia) | `c plano` / `c resumo` (poucas linhas: fontes, o que regerar, o que está travado) |
| `executar --simular` / `executar` | `c simula` / `c executa` |
| `registrar-base` | `c registraBase` |
| `--var N=v` · `--so a,b` · `--todos` | `var: 'N=v'` ou `var:valor:` · `so: 'a,b'` · `todos` |
| `--estado` · `--rodada` · `--saida-em` · `--relatorio` | `estado:` · `rodada:` · `saidaEm:` · `relatorio:` |
| `--permitir-acervo` | `permiteAcervo` (libera o passo de agente, que grava em pasta protegida; use com cuidado) |
| a linha de sempre | `ImperiumCascata cmd: 'plano --mapa exemplo --var REV=03'` |

Toda resposta é o texto que o `cascata.py` imprime. Erro é `ImperiumErro` com a mesma mensagem.

## API, com expressão e resposta

```
(ImperiumCascata mapa: 'exemplo')            → ImperiumCascata exemplo (2 fontes, 4 derivados)
(ImperiumCascata mapa: 'exemplo') resumo     → 'exemplo: planilha NOVA, desenho NOVA
                                            regerar (4): relatorio [agente], resumo_pdf [agente], …'
(ImperiumCascata mapa: 'exemplo') calcula    → ImperiumCascataPlano exemplo: 4 a regerar de 4        (fontes derivados ordem regerar motivo: situacaoDe: aVerificar)
((ImperiumCascata mapa: 'exemplo') calcula) motivo: 'relatorio'   → #('fonte planilha sem registro')
(ImperiumCascata mapa: 'exemplo') valida     → 'MAPA exemplo: 2 fontes, 4 derivados ⏎ ordem: relatorio -> resumo_pdf -> … ⏎ VÁLIDO'
| c | c := (ImperiumCascata mapa: 'exemplo') so: 'relatorio'. c simula. c resultados first at: 'resultado'
                                        → 'SIMULADO: rodaria 1 passo(s); depois 1 passo(s) à mão (passo de agente grava no acervo: só com --permitir-acervo, …)'
```

Peças de apoio que servem a outras famílias:

- `ImperiumCuringa caminhos: 'C:\exemplo\*\RELAT*.pdf'`: curinga em qualquer parte do caminho, como o `glob` do Python.
- `(ImperiumCascataRegex com: 'REV ?(\d+)') grupos: 'Projeto A REV04.xlsx'` → `#('04')`: expressão regular pequena, sem diferença de caixa. Não tem `(?=…)`,
  `\1` nem repetição dupla: dá erro claro.
- `ImperiumCascataConteudo abre: arquivo`, `texto:`, `paginas:`, `termos:em:`: conferência de arquivo do Office (com o CRC de cada parte), PDF, JSON e texto.

## Comportamento

1. **Caminho protegido vale através de junção**: mapa que protege uma pasta protege também o destino real dela.
2. Programa que escreve em ANSI: a saída aparece com os acentos certos no log e no relatório.
3. Texto do erro dentro de uma conferência ou de um passo (`erro …`) é o do Imperium; o resultado (OK ou FALHOU) é o mesmo do `cascata.py`.
4. Erro no meio da execução (placeholder sem valor) devolve só o erro.
5. `referencia` escrita como texto num derivado sem passos vale como um caminho só.
6. Fonte com curinga: a maior revisão pela `chave_regex` ou, sem ela, o arquivo mais recente; pastas `SUPERADO` ficam fora (troque com `excluir` no mapa).

## Ilhas

- Os **geradores que o mapa chama** (Python, PowerShell, agentes).
- **PyMuPDF** (Python): texto e contagem de páginas de PDF.

## Limites

- **Uma chamada prende enquanto o gerador roda**: gerador curto, com `-t` maior; gerador longo e agente (horas) ficam melhor pelo `cascata.py`, fora do servidor.
- `abre` e `sem_termos` em planilha grande são lentos (planilha de 21 MB: `abre` + `sem_termos` em 11 s; a memória da imagem chega a 240 MB).
- Fonte em disco de nuvem que está só na nuvem é baixada para calcular a SHA-256.
- Não conferido: execução com `permiteAcervo` de agentes.
