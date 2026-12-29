"Carrega a ilha NAVEGADOR/HTML do Imperium (agente W): ImperiumHtml, ImperiumHtmlNo, ImperiumPagina, ImperiumFormulario, ImperiumNavegador.
 Precisa de nucleo\sistema\ (ImperiumTexto, ImperiumArquivo, ImperiumHttp, ImperiumLista, ImperiumErro, ImperiumPowerShell) e de nucleo\linguagem\ (ImperiumTabela);
 os dois carregadores entram aqui só se ainda não estiverem na imagem (eles trazem as pontes de processos e do banco).
 Uso: roda_cuis.ps1 -Script ""G:\Meu Drive\Imperium\nucleo\navegador\carrega.st"" -Imagem <imagem>   (ou fileIn deste arquivo)."
| raiz |
raiz := (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']).
(Smalltalk includesKey: #ImperiumHttp) ifFalse: [
	ChangeSet fileIn: (raiz , '\nucleo\sistema\carrega.st') asFileEntry].
(Smalltalk includesKey: #ImperiumTabela) ifFalse: [
	ChangeSet fileIn: (raiz , '\nucleo\linguagem\carrega.st') asFileEntry].
ChangeSet fileIn: (raiz , '\nucleo\navegador\Imperium-Navegador.st') asFileEntry.
