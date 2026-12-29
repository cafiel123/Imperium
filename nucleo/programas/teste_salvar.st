"Ciclo real de salvar com programa aberto (1 de 2): abre um Excel próprio e salva a imagem saindo. O shutDown: do ImperiumCom tem de fechar o Excel ANTES de gravar.
 Rodar em seguida o teste_salvar_confere.st na mesma imagem (sem -Recriar). Resultado em %LOCALAPPDATA%\imperium_trabalho\imperium_C\resultado_salvar.txt.
 roda_cuis.ps1 -Script nucleo\programas\teste_salvar.st -Imagem agente_C -Recriar -Limite 120
 roda_cuis.ps1 -Script nucleo\programas\teste_salvar_confere.st -Imagem agente_C -Limite 60"
| arq xl |
"Na imagem final o pacote já está carregado: testa o código que está nela (só carrega numa imagem limpa)."
(Smalltalk includesKey: #ImperiumCom) ifFalse: [Compiler evaluate: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\programas\carrega.st') asFileEntry fileContents].
arq := (((Smalltalk at: #ImperiumWin32) variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_C') asDirectoryEntry // 'resultado_salvar.txt'.
xl := (Smalltalk at: #ImperiumPrograma) abrir: 'Excel.Application'.
(xl Workbooks Add Worksheets: 1) Name.
arq forceWriteStreamDo: [:s | s nextPutAll: 'antes de salvar: Excel pid ' , xl pid printString , ', ' , (Smalltalk at: #ImperiumCom) estado printString; newLine].
Smalltalk at: #ImperiumTestePidSalvo put: xl pid.
Smalltalk at: #ImperiumTesteExcelsAntes put: ((Smalltalk at: #ImperiumCom) pidsDe: 'EXCEL.EXE') size - 1.
Smalltalk snapshot: true andQuit: true embedded: false clearAllClassState: false
