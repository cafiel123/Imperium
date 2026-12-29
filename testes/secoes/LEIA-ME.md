# secoes: os testes independentes, por assunto

Partes do teste que tenta **quebrar** o Imperium. Não rodam sozinhas: quem as chama é o `testes\teste_independente.st`, pelo `testes\roda_T.ps1`. Parte geral.

| Arquivo | Fase | Assunto |
|---|---|---|
| `s1a_servidor.st` | 1 | token, origem do pedido, erros, tempo esgotado, tamanhos e corte |
| `s1b_servidor.st` | 1 | HTTP malformado, pedidos simultâneos, escuta |
| `s2_processo.st` | 1 | ponte de processos |
| `s3_banco.st` | 1 | ponte do banco, só leitura (precisa de um PostgreSQL com usuário de leitura) |
| `s4_sistema.st` | 1 | arquivos, JSON e HTTP |
| `s5_linguagem.st` | 1 | injeção de texto na linguagem |
| `s6_ocioso.st` | 1, por último | saída do servidor por ociosidade |
| `f2.st` | 2 | laço dentro de `ensure:` e testes que podem travar a imagem |
| `f3.st` | 3 | processo em laço deixado por uma avaliação |

Rodar: `powershell -NoProfile -ExecutionPolicy Bypass -File testes\roda_T.ps1` (cerca de 10 min).

**Placar de referência: OK 158 / FALHA 0** sobre a imagem final. O 133/24 do `testes\LEIA-ME.md` é o da primeira rodada, antes das correções.
