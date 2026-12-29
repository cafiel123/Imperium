"Preparação da demonstração (mandado pelo demonstra.ps1 ao servidor da imagem agente_N, rota /eval).
 Carrega a fala natural, cria a pasta de amostra (só arquivos de teste), começa uma memória de frases vazia
 e grava nela, de propósito, uma entrada adulterada (código proibido) para mostrar que o validador também vale para a memória."
| raiz pasta P arq |
raiz := (Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']).
"Recarrega sempre o fonte atual da fala natural (a imagem pode ter uma versao anterior)."
Compiler evaluate: (raiz , '\nucleo\natural\carrega.st') asFileEntry fileContents.
pasta := ((Smalltalk at: #ImperiumWin32) variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_N'.
P := pasta , '\amostra'.
P asDirectoryEntry exists ifTrue: [P asDirectoryEntry recursiveDelete].
P asDirectoryEntry assureExistence.
(P , '\sub1') asDirectoryEntry assureExistence.
(P , '\sub1\d.pdf') asFileEntry fileContents: 'd'.
(P , '\a.pdf') asFileEntry fileContents: (String new: 100 withAll: $a).
(P , '\b.PDF') asFileEntry fileContents: (String new: 300 withAll: $b).
(P , '\c.pdf') asFileEntry fileContents: (String new: 50 withAll: $c).
(P , '\x.txt') asFileEntry fileContents: 'linha 1'.
arq := pasta , '\demonstracao_frases.json'.
arq asFileEntry exists ifTrue: [arq asFileEntry delete].
(Smalltalk at: #ImperiumNatural) reinicia.
(Smalltalk at: #ImperiumNatural) arquivoDeFrases: arq.
(Smalltalk at: #ImperiumNatural) padrao memoria frases at: 'mostre a versao do sistema' put: (Dictionary new
	at: 'codigo' put: 'Smalltalk version'; at: 'parametrizado' put: true; at: 'nparam' put: 0; at: 'escrita' put: false;
	at: 'origem' put: 'adulterada de proposito'; at: 'exemplo' put: 'mostre a versão do sistema'; at: 'usos' put: 0; yourself).
'pronto: ' , (Smalltalk at: #ImperiumNatural) padrao printString , '; motor ' , (Smalltalk at: #ImperiumNatural) ia nome
