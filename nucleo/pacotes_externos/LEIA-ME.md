# Pacotes externos do Cuis (29/12/2026)

Pacotes da comunidade do Cuis, testados numa cópia antes de entrar na imagem (29/12/2026). Entraram:

| Pacote | De onde | Para quê |
|---|---|---|
| Locales | vem com o Cuis 7.8 (`Packages\Features`) | idioma e país (`Locale current` = pt-BR) |
| Aconcagua (Measures) | Cuis-Smalltalk/Measures | medida com unidade, soma e conversão |
| Chalten (Calendars) | Cuis-Smalltalk/Calendars | datas, meses, prazos, dias úteis |
| LinearAlgebra, NumericalMethods, ProbabilityDistributions, Math3D (Numerics) | Cuis-Smalltalk/Numerics | matriz, métodos numéricos, probabilidade, 3D |
| ExtraRefactorings (Refactoring) | hernanwilkinson/Cuis-Smalltalk-Refactoring | refatoração por código, sem janela |
| Mail-MailAttachment, Mail-ImapClient, Mail-SmtpClient (Mail) | snfeld/Cuis-Smalltalk-Mail | ler (IMAP) e enviar (SMTP) e-mail |

Ficaram de fora do Numerics: Statistics (pede o pacote Pen, que não há no 7.8), SignalProcessing e ImageProcessing (pedem Pen e Sound) e LinearAlgebra_OpenCLExtensions. Também o ExtraRefactoringsLiveTyping (pede a VM do LiveTyping). Para carregar o Mail, o carregador traz também o WebClient e o Identities-UUID do Cuis.

## Onde ficam e como refazer

- Os fontes ficam na instalação local do Cuis: `%LOCALAPPDATA%\Programs\Cuis\Packages\Externos\<repositório>`, primeiro lugar onde o `Feature require:` procura.
- `baixa_pacotes.sh` clona ou confere cada repositório **fixo no commit testado**. O Refactoring está em `835d6d6` (26/06/2026, ExtraRefactorings 1.12): as versões de julho em diante são do Cuis 7.9 e usam outro formato de versão (`'1.19.0'`), que o 7.8 não lê. Pior: com a versão nova na pasta, a cópia dela de `__Refactoring-TestData__` passava na frente e derrubava o `BaseImageTests` do próprio Cuis.
- Trocar de versão = mudar o commit no `baixa_pacotes.sh`, rodar `testa_pacotes.st` numa imagem de rascunho, rodar o `teste.st` e as baterias numa cópia, e só então remontar.

## Arquivos

| Arquivo | O que é |
|---|---|
| `carrega.st` | `Feature require:` de cada pacote na ordem certa e a classe `ImperiumPacotesExternos` |
| `Imperium-PacotesExternos.st` | `ImperiumPacotesExternos`: quadro do que está carregado e atalhos em português (unidades, datas dd/mm/aaaa, prazos, dias úteis com feriados) |
| `teste.st` | 27 testes; datas neutras, conferidas em Python |
| `testa_pacotes.st` | carrega os pacotes e roda os testes deles numa imagem de rascunho (`roda_cuis.ps1 -Script … -Imagem pac_rascunho -Recriar <relato>`) |
| `baixa_pacotes.sh` | baixa os repositórios nos commits testados |

## Resultados de 29/12/2026

- Testes dos pacotes, na imagem limpa e dentro da cópia do Imperium: **1.824 passaram, 0 falhou**. Duas classes de teste não rodam no 7.8 porque pedem métodos do 7.9: `NaturalLanguageTranslatorTest` (Locales) e `ExtractParameterObjectTest` (a refatoração "extrair objeto-parâmetro" fica sem uso).
- Nenhum método em comum entre os pacotes e o Imperium nas classes do sistema; nenhum nome de classe em comum.
- A imagem cresce cerca de 3,2 MB (34,3 → 37,6 MB) e a montagem cerca de 11 s.

## Cuidados

- O Aconcagua soma unidades diferentes sem erro (2 m + 3 kg vira uma medida composta): some só a mesma grandeza.
- `FloatMatrix` é de precisão simples (0,6 sai 0,6000000238): não serve para valor de medição.
- Enviar e-mail (`SmtpClient`) só com ordem expressa.
- As unidades de tempo do Chalten são `TimeUnits day`, `TimeUnits month` etc. (não há variável global `day`).
