'Servidor HTTP de teste do agente O, em Smalltalk (substitui o servidor_teste.py, 25/12/2026). WebServer do pacote WebClient, só em 127.0.0.1, num processo próprio da imagem. Rotas: / /texto /json /lento /grande /404 /eco (POST). Requer o Imperium-Sistema carregado.'!

Object subclass: #ImperiumServidorTeste
	instanceVariableNames: 'servidor porta'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Imperium-Sistema-Teste'!

!ImperiumServidorTeste commentStamp: 'agO 25/Dec/2026' prior: 0!
Servidor HTTP de teste dos objetos do sistema. s := ImperiumServidorTeste naPorta: 47341. ... s parar. Só escuta em 127.0.0.1; o WebServer atende cada conexão num processo à parte, então a imagem segue livre para o cliente (ImperiumHttp).!

!ImperiumServidorTeste class methodsFor: 'criacao'!
naPorta: umNumero
	^self new iniciaNaPorta: umNumero! !

!ImperiumServidorTeste methodsFor: 'servidor'!
iniciaNaPorta: umNumero
	| lf |
	lf := String with: Character lf.
	porta := umNumero.
	servidor := (Smalltalk at: #WebServer) new.
	servidor addService: '/' action: [:req | self responde: req codigo: 200 texto: 'raiz' tipo: 'text/plain'].
	servidor addService: '/texto' action: [:req |
		self responde: req codigo: 200 texto: 'olá, ação, 漢字 🙂' , lf , 'segunda linha' tipo: 'text/plain; charset=utf-8'].
	servidor addService: '/json' action: [:req |
		self responde: req codigo: 200 texto: (ImperiumJson escrever: self dadoJson) tipo: 'application/json'].
	servidor addService: '/lento' action: [:req |
		(Delay forSeconds: 10) wait.
		self responde: req codigo: 200 texto: 'tarde' tipo: 'text/plain'].
	servidor addService: '/grande' action: [:req |
		self responde: req codigo: 200 texto: self textoGrande tipo: 'text/plain'].
	servidor addService: '/404' action: [:req |
		self responde: req codigo: 404 texto: 'não achei' tipo: 'text/plain; charset=utf-8'].
	servidor addService: '/eco' action: [:req |
		self responde: req codigo: 200 texto: (ImperiumJson escrever: (OrderedDictionary new
			at: 'metodo' put: req method;
			at: 'tipo' put: (req headerAt: 'content-type' ifAbsent: [nil]);
			at: 'corpo' put: (ImperiumTexto deBytes: (req content ifNil: ['']) asByteArray);
			yourself)) tipo: 'application/json; charset=utf-8'].
	servidor listenOn: porta interface: #[127 0 0 1]! !

!ImperiumServidorTeste methodsFor: 'servidor'!
parar
	"Fecha o socket de escuta e as conexões; a porta volta a recusar conexão."
	servidor ifNotNil: [servidor destroy].
	servidor := nil! !

!ImperiumServidorTeste methodsFor: 'servidor'!
porta
	^porta! !

!ImperiumServidorTeste methodsFor: 'servidor'!
ativo
	^servidor notNil! !

!ImperiumServidorTeste methodsFor: 'rotas'!
responde: req codigo: c texto: t tipo: umTipo
	"O corpo vai em bytes UTF-8 (String de bytes), então o Content-Length é o número de bytes."
	req sendResponseCode: c content: (ImperiumTexto bytesDe: t) asString type: umTipo close: true! !

!ImperiumServidorTeste methodsFor: 'rotas'!
dadoJson
	^OrderedDictionary new
		at: 'nome' put: 'ação';
		at: 'itens' put: {
			OrderedDictionary new at: 'id' put: 1; at: 'v' put: 'um'; yourself.
			OrderedDictionary new at: 'id' put: 2; at: 'v' put: 'dois 漢'; yourself};
		at: 'ok' put: true;
		at: 'nada' put: nil;
		yourself! !

!ImperiumServidorTeste methodsFor: 'rotas'!
textoGrande
	"30.000 linhas de 100 bytes (3 MB)"
	| ws linha |
	linha := (String new: 99 withAll: $x) , (String with: Character lf).
	ws := WriteStream on: (String new: 3000000).
	30000 timesRepeat: [ws nextPutAll: linha].
	^ws contents! !

!ImperiumServidorTeste methodsFor: 'printing'!
printOn: aStream
	aStream nextPutAll: 'ImperiumServidorTeste 127.0.0.1:'; print: porta; nextPutAll: (servidor ifNil: [' (parado)'] ifNotNil: [' (no ar)'])! !
