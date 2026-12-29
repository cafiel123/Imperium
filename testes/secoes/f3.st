"Seção do teste independente do agente T: fase 3: processo em laço deixado por uma avaliação. Avaliada pelo teste_independente.st (não roda sozinha)."
| V anota corta guarda teste confere igual ps achar req pedir st corpo ev toque abertaFecha marca tok porta srvPid base lf crlf tab r s0 s1 |
V := Smalltalk at: #ImperiumTV.
anota := V at: #anota. corta := V at: #corta. guarda := V at: #guarda. teste := V at: #teste. confere := V at: #confere.
igual := V at: #igual. ps := V at: #ps. achar := V at: #achar. req := V at: #req. pedir := V at: #pedir. st := V at: #st.
corpo := V at: #corpo. ev := V at: #ev. toque := V at: #toque. abertaFecha := V at: #abertaFecha. marca := V at: #marca.
tok := V at: #tok. porta := V at: #porta. srvPid := V at: #srvPid. base := V at: #base. lf := V at: #lf. crlf := V at: #crlf. tab := V at: #tab.
teste value: 'servidor (fase 3): no ar' value: false value: 15 value: [
	r := ev value: '3+4' value: #() value: 5.
	confere value: (corpo value: r) = '7' value: (abertaFecha value: r)].
teste value: 'servidor: processo em laço deixado por uma avaliação (forkAt:) não impede as próximas' value: false value: 40 value: [
	r := ev value: '[[true] whileTrue] forkAt: Processor userSchedulingPriority. 1' value: #('X-Timeout: 5') value: 10.
	s0 := ev value: '3+4' value: #('X-Timeout: 4') value: 10.
	s1 := pedir value: (req value: 'GET' value: '/ping' value: #() value: nil) value: 5.
	confere value: (corpo value: s0) = '7'
		value: 'a que deixa o laço: ' , (abertaFecha value: r) , ' / a seguinte (3+4): ' , (abertaFecha value: s0) , ' / ping: ' , (corpo value: s1)].
