# Módulo C (pdf): conferência visual de PDF de prancha

Conversão de `pdf_confere.py` (biblioteca Python de referência, fora deste repositório) para Smalltalk. Gera PNG para olhar, recorta com zoom por fração da folha e compara duas revisões. Não abre visualizador nem janela.

| Arquivo | O que é |
|---|---|
| `Imperium-Cad-Pdf.st` | as classes (categoria `Imperium-Cad`) |
| `carrega.st` | carrega na imagem: `ChangeSet fileIn: 'G:\Meu Drive\Imperium\engenharia\cad\pdf\carrega.st' asFileEntry` |
| `teste.st` | 35 verificações contra o `pdf_confere.py`: `imperium.sh -t 600 -max 0 -bruto -f teste.st` |

Classes: `ImperiumPdfConfere` (o PDF), `ImperiumPdfConfereImagem`, `ImperiumPdfConfereDiff` e `ImperiumPdfConfereDiffPdf` (resultados), `ImperiumPdfConfereMapa` (pixels e PNG), `ImperiumPdfConfereGuarda` (onde não se grava). Nenhuma extensão de classe de outro pacote.

## API (respostas reais; caminhos encurtados)

```smalltalk
p := ImperiumPdfConfere em: 'C:\t\antigo\CASA_ARQ_R00.pdf'.
p paginas.                  "4"
p tamanhoMm: 1.             "#(594 420)";   p papel: 1.   "'A2 paisagem'"
p info.                     "ImperiumTabela: pagina, papel, medidas em mm e em pontos"
p pagina: 1 dpi: 100 em: 'C:\t\p1.png'.
    "OK C:\t\p1.png (p. 1, 2339 x 1655 px a 100 dpi, 633 ms)"
p todasEm: 'C:\t\png' dpi: 100.          "ImperiumLista; 4 páginas por vez; <nome>-p<n>.png"
p paginas: (2 to: 3) dpi: 100 em: 'C:\t\png'.
p recorte: '0.72,0.80,1,1' pagina: 1 dpi: 300 em: 'C:\t\rec.png'.      "caixa em fração da folha, origem no alto à esquerda"
    "OK C:\t\rec.png (p. 1, 1964 x 992 px a 300 dpi, 230 ms)"
d := p diffCom: 'C:\t\imperium\CASA_ARQ_R00.pdf' pagina: 1 dpi: 80 em: 'C:\t\d1.png'.
    "OK C:\t\d1.png (p. 1, 1872 x 1324 px a 80 dpi): 16 regiões diferentes, 90877 px só no ANTES (vermelho),
     89276 px só no DEPOIS (azul); diff-pdf: diferentes -> C:\t\d1.pdf (499 ms); 747 ms"
d regioes. d soAntes. d soDepois. d iguais. d aviso.
d caixas.                   "todas as regiões, da maior para a menor: '0.153,0.089,0.577,0.859'; cada texto serve no recorte:"
d tabela.                   "ImperiumTabela: regiao, caixa, largura px, altura px"
p diffCom: outro pagina: 1 dpi: 80 em: saida diffPdf: false.     "sem o PDF do diff-pdf"
p diffTodasCom: outro dpi: 80 em: 'C:\t\todas'.                  "todas as páginas, sem diff-pdf: <nome>-diff-p<n>.png"
p diffPdfCom: outro em: 'C:\t\dif.pdf'.                          "diff-pdf: diferentes -> C:\t\dif.pdf (507 ms)"
p substituir: true.   p limite: 120.   p permitirAcervo: true.   "libera gravar numa pasta protegida (IMPERIUM_PROTEGIDOS; ImperiumPdfConfereGuarda protegidas: fixa outra lista)"
```

Cores: vermelho = só no ANTES (sumiu), azul = só no DEPOIS (entrou), cinza = igual. Tinta = cinza abaixo de 200. Região = pixels diferentes engrossados em dpi/10 (mínimo 2) e ligados.

Erros em uma linha (`ImperiumErro`): `página 9 não existe (o PDF tem 1): …`, `já existe, nada gravado: …`, `RECUSADO: … está numa pasta protegida`, `RECUSADO: a saída é o próprio arquivo de entrada`, `pdfinfo falhou (código 1): Syntax Error: Couldn't read xref table …`.

## Conferência e tempo

`teste.st`: **OK 35 / FALHA 0** (repetido do zero numa cópia nova da imagem). PDFs das duas entregas da casa, mais PDFs mínimos feitos no teste (A4, A3, página girada, caminho com acento).

- Render (8 pranchas) e recorte do carimbo (8): PNG idêntico byte a byte ao do Python.
- Diff das 4 pranchas a 80 dpi: 16, 7, 15 e 15 regiões; pixels, caixas e contagens iguais aos do Python, 0 pixel divergente. Também a 150 e a 15 dpi e com papel diferente (redução e ampliação).
- PDF contra ele mesmo: 0 regiões, `diff-pdf: iguais`.

| Tarefa (mediana de 5) | Python | Smalltalk |
|---|---|---|
| PNG de 4 pranchas A2 a 100 dpi | 3,67 s | 0,74 s |
| recorte do carimbo a 300 dpi | 0,74 s | 0,29 s |
| antes x depois a 80 dpi, com diff-pdf | 2,76 s | 0,77 s |

Soma no teste (uma rodada): render de 8 páginas 6,5 s contra 1,4 s; 8 recortes 6,8 s contra 2,2 s; 9 diffs 28,1 s contra 4,4 s.
O tempo do Python inclui abrir o interpretador e as bibliotecas; o do Smalltalk é com o servidor no ar. Parte do ganho vem de rodar os programas externos em paralelo.

## Diferenças em relação ao Python

- Saída que já existe é recusada (o Python substitui); trocar exige `substituir: true`.
- A guarda das pastas protegidas vale também para o diff e o render (no Python, o diff não a tinha).
- Todas as regiões são contadas e listadas (o Python imprime só as 12 maiores).
- O PNG do diff tem paleta de 4 cores em 2 bits: mesmos pixels, arquivo menor (53 KB contra 114 KB na prancha 1).
- `diff-pdf` com código diferente de 0 e 1 é erro (o Python diria "diferentes").
- Medidas da página pelo `pdfinfo` (6 algarismos) e não pelo PyMuPDF: em folha com medida quebrada o recorte pode, em tese, variar 1 pixel.

## Limites

- Folha com CropBox diferente da MediaBox não foi testada: como no Python, a fração é medida na CropBox e o `pdftoppm` desenha a MediaBox.
- PDF com senha não tem opção própria: sai o erro do `pdfinfo`.
- O diff ocupa a imagem enquanto calcula os pixels. Tempo total medido numa A2: 0,3 a 0,5 s a 80 dpi sem diff-pdf; 1,2 a 1,3 s a 150 dpi com diff-pdf.
- O `diff-pdf` compara o documento inteiro, mesmo quando o diff é de uma página.

## Programas externos e ilhas

`pdftoppm` e `pdfinfo` (Poppler) e `diff-pdf`, achados no PATH ou nas pastas do winget, sem janela e com tempo limite. Temporários em `%LOCALAPPDATA%\imperium_trabalho\imperium_cad\pdf_tmp`, apagados no fim. **Nenhuma ilha Python**: o Python só aparece no `teste.st`, como gabarito.
