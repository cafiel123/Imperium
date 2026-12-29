"Teste à parte da ligação com um programa já aberto, com um Word próprio e invisível (o único programa barato que se registra na hora):
 (1) Word aberto por esta imagem, na área de trabalho invisível dela; (2) Word aberto na área comum do Windows, onde ficam os programas do usuário.
 Só roda se nenhum Word estiver aberto e a fila do COM estiver livre; fecha o que abriu. Rodar depois do carrega.st. Precisa de -t 110."
| Com Inst lock w achou r marca ate |
Com := Smalltalk at: #ImperiumCom. Inst := Smalltalk at: #ImperiumC3dInstancia.
lock := ((Smalltalk at: #ImperiumWin32) variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_conf\com.lock'.
marca := ((Smalltalk at: #ImperiumWin32) variavel: 'LOCALAPPDATA') , '\imperium_trabalho\imperium_cad\F\word_fim.txt'.
((Com pidsDe: 'WINWORD.EXE') isEmpty and: [lock asFileEntry exists not]) ifFalse: [^'PULADO: há Word aberto ou a fila do COM está ocupada'].
((Smalltalk at: #ImperiumArquivo) em: lock) gravar: 'F ' , DateAndTime now printString.
marca asFileEntry exists ifTrue: [marca asFileEntry delete].
r := OrderedCollection new.
[w := (Smalltalk at: #ImperiumPrograma) abrir: 'Word.Application'.
 [achou := Inst objetoAtivo: 'Word.Application'.
  r add: (achou notNil and: [((achou ler: 'Name') includesSubString: 'Word') and: [(Com pidsDe: 'WINWORD.EXE') size = 1]]).
  r add: ([Inst com: achou. false] on: (Smalltalk at: #ImperiumC3dErro) do: [:e | e messageText beginsWith: 'Civil 3D não está aberto'])]
	ensure: [w fechar].
 r add: (Com pidsDe: 'WINWORD.EXE') isEmpty.
 "área comum: um PowerShell sem janela abre o Word, espera a marca e o fecha (no máximo 60 s)"
 Com naAreaComum: 'Start-Process powershell -WindowStyle Hidden -ArgumentList ''-NoProfile'',''-Command'',''$w=New-Object -ComObject Word.Application; $w.Visible=$false; $n=0; while(-not (Test-Path ' , marca , ') -and $n -lt 60){Start-Sleep 1; $n++}; $w.Quit()''; $saida=1'.
 [ate := Time millisecondClockValue + 25000. achou := nil.
  [achou isNil and: [Time millisecondClockValue < ate]] whileTrue: [
	(Delay forMilliseconds: 1000) wait.
	achou := (Com pidsDe: 'WINWORD.EXE') isEmpty ifTrue: [nil] ifFalse: [Inst objetoAtivo: 'Word.Application']].
  r add: (achou notNil and: [(achou ler: 'Name') includesSubString: 'Word']).
  achou ifNotNil: [achou soltar]]
	ensure: [
		((Smalltalk at: #ImperiumArquivo) em: marca) gravar: 'fim'.
		ate := Time millisecondClockValue + 20000.
		[(Com pidsDe: 'WINWORD.EXE') notEmpty and: [Time millisecondClockValue < ate]] whileTrue: [(Delay forMilliseconds: 500) wait].
		marca asFileEntry delete]]
	ensure: [lock asFileEntry delete].
r add: (Com pidsDe: 'WINWORD.EXE') isEmpty.
'OK ' , (r select: [:x | x]) size printString , ' / FALHA ' , (r reject: [:x | x]) size printString , ' ' , r asArray printString
