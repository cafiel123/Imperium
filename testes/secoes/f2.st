"Seção do teste independente do agente T: fase 2: ensure: no servidor e testes que podem travar a VM. Avaliada pelo teste_independente.st (não roda sozinha)."
| V anota corta guarda teste confere igual ps achar req pedir st corpo ev toque abertaFecha marca tok porta srvPid base lf crlf tab r s0 s1 isoRes isoCod isoLinhas |
V := Smalltalk at: #ImperiumTV.
anota := V at: #anota. corta := V at: #corta. guarda := V at: #guarda. teste := V at: #teste. confere := V at: #confere.
igual := V at: #igual. ps := V at: #ps. achar := V at: #achar. req := V at: #req. pedir := V at: #pedir. st := V at: #st.
corpo := V at: #corpo. ev := V at: #ev. toque := V at: #toque. abertaFecha := V at: #abertaFecha. marca := V at: #marca.
tok := V at: #tok. porta := V at: #porta. srvPid := V at: #srvPid. base := V at: #base. lf := V at: #lf. crlf := V at: #crlf. tab := V at: #tab.
teste value: 'servidor (fase 2): no ar' value: false value: 15 value: [
	r := ev value: '3+4' value: #() value: 5.
	confere value: (corpo value: r) = '7' value: (abertaFecha value: r)].
teste value: 'servidor: espera dentro de ensure: (2 x 20 s) com X-Timeout 1 responde 504 no prazo' value: false value: 60 value: [
	r := ev value: '[(Delay forSeconds: 20) wait] ensure: [(Delay forSeconds: 20) wait]. 1' value: #('X-Timeout: 1') value: 45.
	confere value: ((st value: r) = 504 and: [(r at: #ms) < 5000]) value: (abertaFecha value: r)].
teste value: 'servidor: laço infinito dentro de ensure: com X-Timeout 2 não congela o servidor' value: false value: 40 value: [
	r := nil.
	[r := ev value: '[[true] whileTrue] ensure: [[true] whileTrue]' value: #('X-Timeout: 2') value: 12] forkAt: 31.
	(Delay forSeconds: 5) wait.
	s0 := pedir value: (req value: 'GET' value: '/ping' value: #() value: nil) value: 6.
	confere value: (corpo value: s0) = 'ok'
		value: 'ping 5 s depois: ' , (abertaFecha value: s0) , ' / a chamada: ' , (r ifNil: ['sem resposta ainda'] ifNotNil: [:x | abertaFecha value: x])].
"Testes que podem travar a VM inteira: numa imagem à parte (<imagem>_iso), com limite de tempo."
isoRes := base , '\resultado_isolado.txt'.
teste value: 'processo: testes de entrada (stdin) grande, em imagem à parte' value: false value: 200 value: [
	r := (ImperiumProcesso preparaPowershell: '& ''G:\Meu Drive\Imperium\montagem\roda_cuis.ps1'' -Script ''G:\Meu Drive\Imperium\testes\teste_isolado.st'' -Imagem ' , (V at: #imagemIso) , ' -Limite 120 ''' , isoRes , '''; exit $LASTEXITCODE') limite: 180; executa.
	isoCod := r codigo.
	'código do roda_cuis: ' , isoCod printString].
isoLinhas := (isoRes asFileEntry exists) ifTrue: [isoRes asFileEntry fileContents lines] ifFalse: [#()].
isoLinhas do: [:l |
	(l beginsWith: 'ok ') ifTrue: [anota value: 'ok isolado: ' , (l copyFrom: 4 to: l size)].
	(l beginsWith: 'FALHA ') ifTrue: [anota value: 'FALHA isolado: ' , (l copyFrom: 7 to: l size)]].
(isoLinhas notEmpty and: [isoLinhas last beginsWith: 'inicio ']) ifTrue: [
	anota value: 'FALHA esperada isolado: ' , (isoLinhas last copyFrom: 8 to: isoLinhas last size) , ': a VM inteira travou (o roda_cuis saiu com ' , isoCod printString , ' por limite de tempo)'].
isoLinhas isEmpty ifTrue: [anota value: 'FALHA isolado: a imagem dos testes isolados não gravou resultado (código ' , isoCod printString , ')'].
