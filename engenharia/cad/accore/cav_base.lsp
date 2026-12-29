;;; cav_base.lsp - funções AutoLISP do módulo accore do Imperium (accoreconsole e AutoCAD aberto).
;;; O ImperiumAccore embute este arquivo no .scr (UTF-16), então acento e espaço passam nas strings.
;;; Convenção: toda função começa com cav-; resultado para fora sai em linhas "@@..." no log.
;;; Só funções do núcleo (sem vla-/vlax-: o accoreconsole não tem ActiveX).

(defun cav-msg (s) (princ (strcat "\n@@" s)) (princ))

;; ---------- camadas
(defun cav-camada (nome cor tipo esp / )
  ;; cria (ou ajusta) a camada: cor ACI, tipo de linha (nil = Continuous), espessura em mm (nil = padrão)
  (if (and tipo (not (tblsearch "LTYPE" tipo))) (command "_.-LINETYPE" "_L" tipo "acadiso.lin" ""))
  (command "_.-LAYER" "_M" nome "_C" (itoa cor) nome)
  (if (and tipo (tblsearch "LTYPE" tipo)) (command "_LT" tipo nome))
  (if esp (command "_LW" (rtos esp 2 2) nome))
  (command "")
  nome)

(defun cav-corrente (nome) (setvar "CLAYER" nome))

(defun cav-ss-camada (nome) (ssget "_X" (list (cons 8 nome))))

(defun cav-move-camada (de para / ss i e d n)
  ;; passa todas as entidades da camada `de` para `para`, em QUALQUER espaço (entmod no código 8).
  ;; CHPROP não serve: só pega o espaço corrente e, com seleção vazia, desencadeia o resto do script.
  (if (not (tblsearch "LAYER" para)) (command "_.-LAYER" "_M" para ""))
  (setq n 0)
  (if (setq ss (cav-ss-camada de))
    (repeat (setq i (sslength ss))
      (setq e (ssname ss (setq i (1- i))) d (entget e))
      (entmod (subst (cons 8 para) (assoc 8 d) d))
      (setq n (1+ n))))
  n)

;; ---------- geometria
(defun cav-pl (camada pts fechada / d)
  ;; LWPOLYLINE por entmake; pts = lista de (x y)
  (setq d (list '(0 . "LWPOLYLINE") '(100 . "AcDbEntity") (cons 8 camada) '(100 . "AcDbPolyline")
                (cons 90 (length pts)) (cons 70 (if fechada 1 0))))
  (entmake (append d (mapcar '(lambda (p) (cons 10 (list (car p) (cadr p)))) pts))))

(defun cav-linha (camada p1 p2)
  (entmake (list '(0 . "LINE") (cons 8 camada) (cons 10 p1) (cons 11 p2))))

(defun cav-circulo (camada c r)
  (entmake (list '(0 . "CIRCLE") (cons 8 camada) (cons 10 c) (cons 40 r))))

(defun cav-texto (camada p alt s rot estilo / d)
  ;; TEXT alinhado à esquerda; rot em graus; estilo nil = corrente
  (setq d (list '(0 . "TEXT") (cons 8 camada) (cons 10 p) (cons 40 alt) (cons 1 s) (cons 50 (* pi (/ rot 180.0)))))
  (if (and estilo (tblsearch "STYLE" estilo)) (setq d (append d (list (cons 7 estilo)))))
  (entmake d))

(defun cav-mtexto (camada p alt larg s / )
  (entmake (list '(0 . "MTEXT") '(100 . "AcDbEntity") (cons 8 camada) '(100 . "AcDbMText")
                 (cons 10 p) (cons 40 alt) (cons 41 larg) (cons 71 1) (cons 1 s))))

(defun cav-cota (camada estilo p1 p2 plinha / dl)
  ;; cota alinhada p1-p2 com a linha de cota passando por plinha. DIMLAYER do DWG pode desviar a cota
  ;; para outra camada: é salvo e devolvido.
  (setq dl (getvar "DIMLAYER"))
  (setvar "DIMLAYER" ".")
  (setvar "CLAYER" camada)
  (if (and estilo (tblsearch "DIMSTYLE" estilo)) (command "_.-DIMSTYLE" "_R" estilo))
  (command "_.DIMALIGNED" p1 p2 plinha)
  (setvar "DIMLAYER" dl)
  (entlast))

(defun cav-bloco (camada nome p esc rot / )
  ;; insere bloco já definido no desenho (INSERT por entmake; atributos não são criados)
  (if (tblsearch "BLOCK" nome)
    (entmake (list '(0 . "INSERT") (cons 2 nome) (cons 8 camada) (cons 10 p)
                   (cons 41 esc) (cons 42 esc) (cons 43 esc) (cons 50 (* pi (/ rot 180.0)))))
    (progn (cav-msg (strcat "ERRO bloco inexistente: " nome)) nil)))

(defun cav-hachura (camada padrao esc pts / b)
  ;; contorno temporário + -HATCH; padrao "SOLID" ou nome do .pat
  (cav-pl camada pts T) (setq b (entlast))
  (setvar "HPLAYER" camada) (setvar "CLAYER" camada)
  (if (= padrao "SOLID") (command "_.-HATCH" "_P" "SOLID" "_S" b "" "")
                         (command "_.-HATCH" "_P" padrao esc 0 "_S" b "" ""))
  (entdel b)
  (entlast))

;; ---------- edição por handle (o handle vem do ImperiumDwgQuantifica, ImperiumDwgTextos ou ImperiumDwgCompara)
(defun cav-h (h) (handent h))

(defun cav-troca-texto (h novo / e d)
  (if (setq e (handent h))
    (progn (setq d (entget e)) (entmod (subst (cons 1 novo) (assoc 1 d) d)) (entupd e) T)
    (progn (cav-msg (strcat "ERRO handle " h " não existe")) nil)))

(defun cav-apaga (h / e) (if (setq e (handent h)) (progn (entdel e) T) nil))

(defun cav-move-h (hs dx dy / ss e)
  ;; move uma lista de handles por (dx dy). Só entidades do MODEL (setvar TILEMODE 1 antes): no papel o
  ;; MOVE do console diz "1 found" e não desloca - lá, somar dx dy nos códigos 10/11 por entmod.
  (setq ss (ssadd))
  (foreach h hs (if (setq e (handent h)) (ssadd e ss)))
  (if (> (sslength ss) 0) (command "_.MOVE" ss "" (list 0.0 0.0 0.0) (list dx dy 0.0)))
  (sslength ss))

;; ---------- transformações do model inteiro (georreferenciar)
(defun cav-ss-model () (ssget "_X" '((410 . "Model"))))

(defun cav-destrava ( / l e d r)
  ;; destrava as camadas travadas (bit 4 do código 70) e devolve a lista delas para o cav-retrava
  (while (setq l (tblnext "LAYER" (not l)))
    (if (= 4 (logand 4 (cdr (assoc 70 l))))
      (setq r (cons (cdr (assoc 2 l)) r))))
  (foreach n r
    (setq e (tblobjname "LAYER" n) d (entget e))
    (entmod (subst (cons 70 (- (cdr (assoc 70 d)) 4)) (assoc 70 d) d)))
  r)

(defun cav-retrava (nomes / e d)
  (foreach n nomes
    (setq e (tblobjname "LAYER" n) d (entget e))
    (entmod (subst (cons 70 (logior 4 (cdr (assoc 70 d)))) (assoc 70 d) d))))

(defun cav-georref (ang esc tx ty / ss trav)
  ;; p' = esc * R(ang) * p + t, aplicado a TODO o model: gira e escala em torno da origem e move por t.
  ;; ang em graus. Os parâmetros saem do ImperiumGeorref (pontos de controle).
  ;; ROTATE, SCALE e MOVE pulam o que está em camada travada: solta antes e trava de novo no fim.
  (setvar "TILEMODE" 1)
  (command "_.UCS" "_W")
  (if (setq ss (cav-ss-model))
    (progn
      (setq trav (cav-destrava))
      (if (/= ang 0.0) (command "_.ROTATE" ss "" '(0.0 0.0 0.0) ang))
      (if (/= esc 1.0) (command "_.SCALE" ss "" '(0.0 0.0 0.0) esc))
      (command "_.MOVE" ss "" '(0.0 0.0 0.0) (list tx ty 0.0))
      (cav-retrava trav)
      (cav-msg (strcat "GEORREF " (itoa (sslength ss)) " entidades"))
      (sslength ss))
    0))

;; ---------- sobrepor / consolidar outro DWG
(defun cav-xref-sobrepor (caminho p esc / rpt)
  ;; XREF em modo Overlay (não aninha). caminho com / ; acento e espaço passam (scr UTF-16).
  ;; Caminho ABSOLUTO (REFPATHTYPE 2): o relativo seria calculado a partir da pasta de trabalho e quebraria.
  (setvar "TILEMODE" 1)
  (setq rpt (getvar "REFPATHTYPE"))
  (setvar "REFPATHTYPE" 2)
  (command "_.-XREF" "_O" caminho p esc esc 0)
  (setvar "REFPATHTYPE" rpt)
  (cav-msg (strcat "XREF " caminho)))

(defun cav-insere-dwg (caminho p / )
  ;; traz o model do outro DWG explodido ("*") para o desenho; INSUNITS da origem pode escalar 1/1000:
  ;; conferir com dwg_inventario antes (origem "sem unidade" num desenho em metros).
  (setvar "TILEMODE" 1)
  (command "_.UCS" "_W")
  (command "_.-INSERT" (strcat "*" caminho) p "1" "0")
  (cav-msg (strcat "INSERIDO " caminho)))

;; ---------- limpeza
(defun cav-limpa ( / i)
  ;; PURGE de tudo (3 passadas, nomes aninhados), geometria nula, texto vazio, regapps; AUDIT com correção.
  (repeat 3 (command "_.-PURGE" "_A" "*" "_N"))
  (command "_.-PURGE" "_Z")
  (command "_.-PURGE" "_E")
  (command "_.-PURGE" "_R" "*" "_N")
  (command "_.AUDIT" "_Y")
  (cav-msg "LIMPA ok"))

;; ---------- cópia só para plotar em preto (o accoreconsole pode ignorar a CTB)
(defun cav-cor-preta (e / d c)
  (setq d (entget e) c (cdr (assoc 62 d)))
  (if (assoc 420 d) (setq d (vl-remove (assoc 420 d) d)))
  (if (and c (/= c 256) (/= c 0) (not (member c '(8 9 250 251 252 253 254))))
    (setq d (subst (cons 62 7) (assoc 62 d) d)))
  (entmod d))

(defun cav-mono ( / l d e b n)
  ;; camadas -> 7 (preserva cinzas 8, 9, 250-254), entidades com cor própria -> 7, inclusive dentro de blocos.
  ;; SÓ em cópia de plotagem: nunca salvar sobre o DWG de trabalho.
  (setq n 0)
  (while (setq l (tblnext "LAYER" (not l)))
    (setq e (tblobjname "LAYER" (cdr (assoc 2 l))) d (entget e))
    (if (assoc 420 d) (setq d (vl-remove (assoc 420 d) d)))
    (if (not (member (abs (cdr (assoc 62 d))) '(8 9 250 251 252 253 254)))
      (setq d (subst (cons 62 (if (minusp (cdr (assoc 62 d))) -7 7)) (assoc 62 d) d)))
    (entmod d))
  (setq e (entnext))
  (while e (cav-cor-preta e) (setq n (1+ n) e (entnext e)))
  (while (setq b (tblnext "BLOCK" (not b)))
    (setq e (cdr (assoc -2 b)))
    (while e (cav-cor-preta e) (setq e (entnext e))))
  (foreach v '("DIMCLRD" "DIMCLRE" "DIMCLRT") (setvar v 256))
  (cav-msg (strcat "MONO " (itoa n) " entidades")))

;; ---------- consulta
(defun cav-conta-camadas ( / l nome ss)
  ;; @@CAMADA nome|n_entidades
  (while (setq l (tblnext "LAYER" (not l)))
    (setq nome (cdr (assoc 2 l)) ss (ssget "_X" (list (cons 8 nome))))
    (cav-msg (strcat "CAMADA " nome "|" (if ss (itoa (sslength ss)) "0")))))

(defun cav-var (nomes) (foreach v nomes (cav-msg (strcat "VAR " v "=" (vl-princ-to-string (getvar v))))))

(princ)
