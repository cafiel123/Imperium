"Carrega os pacotes externos do Cuis na imagem do Imperium (29/12/2026).
 Os fontes ficam na instalação local do Cuis, em %LOCALAPPDATA%\Programs\Cuis\Packages\Externos (refazer com baixa_pacotes.sh, que fixa cada repositório no commit testado).
 O Locales vem com o Cuis 7.8 (Packages\Features).
 Ordem: Network-Kernel, WebClient e Identities-UUID primeiro (o Mail usa SocketStream, SecureSocketStream e UUID); Aconcagua antes do Chalten.
 Testes dos pacotes (BaseImageTests, Tests-*) não entram na imagem oficial: rodam em imagem de rascunho (testa_pacotes.st).
 Uso: ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\pacotes_externos\carrega.st') asFileEntry"
| externos |
externos := DirectoryEntry packagesDirectory / 'Externos'.
externos exists ifFalse: [Error signal: 'nucleo\pacotes_externos: falta a pasta ' , externos pathName , ' (rodar nucleo\pacotes_externos\baixa_pacotes.sh)'].
#('Network-Kernel' 'WebClient' 'Identities-UUID'
  'Locales'
  'Aconcagua' 'Chalten'
  'LinearAlgebra' 'NumericalMethods' 'ProbabilityDistributions' 'Math3D'
  'ExtraRefactorings'
  'Mail-MailAttachment' 'Mail-ImapClient' 'Mail-SmtpClient') do: [:f | Feature require: f].
#(#Locale #Aconcagua #GregorianDate #FloatMatrix #ExtractToMethodObject #ImapClient #SmtpClient #MailAttachment) do: [:c |
	(Smalltalk includesKey: c) ifFalse: [Error signal: 'nucleo\pacotes_externos: a classe ' , c , ' não carregou']].
ChangeSet fileIn: ((Smalltalk at: #ImperiumRaiz ifAbsent: ['G:\Meu Drive\Imperium']) , '\nucleo\pacotes_externos\Imperium-PacotesExternos.st') asFileEntry.
(Smalltalk at: #ImperiumPacotesExternos) esquece.
#carregado
