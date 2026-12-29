; ==========================================================================
; EMILIO BUTRAGUENO FUTBOL - MSX (Topo Soft) - el partido
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x01000


; ======================================================================
; CODIGO 0x1000..0x11ae  (430 bytes)
; ======================================================================


arranque:		; La pila, el video, las interrupciones y los sprites
	di			;1000   ; sin interrupciones mientras: debajo del programa: la pila baja hacia
	ld sp,00fffh		;1001   ; debajo del programa: la pila baja hacia 0x0000
	call prepara_el_video		;1004   ; registros, casillas y colores
	call 08adbh		;1007   ; IM 1, el reloj a 15
	call 08400h		;100a   ; los dibujos del balon y del marco del radar
programa:		; Menu, tablero, desfile y saque; y vuelta al menu al acabar
	di			;100d   ; sin interrupciones mientras: A una partitura vacia
	call 0aad1h		;100e   ; A una partitura vacia
	call 09788h		;1011   ; borra y lo dibuja entero
	call 08adbh		;1014   ; IM 1, el reloj a 15
	call 08b8ah		;1017   ; registro 1, en la interrupcion siguiente
	call 08442h		;101a   ; el marcador, el reloj y el campo pequenio, a la derecha
	call 08b82h		;101d   ; registro 1, en la interrupcion siguiente
	call 085d6h		;1020   ; el tablero de la derecha
	call colores_del_campo		;1023   ; verde con lineas negras, 24 columnas
	ld a,001h		;1026   ; 1, para si estan las luces de quien la lleva
	ld (011b1h),a		;1028   ; guarda si estan las luces de quien la lleva
	xor a			;102b   ; A a cero, para lo que queda de celebracion
	ld (01caeh),a		;102c   ; guarda lo que queda de celebracion
	ld (01cadh),a		;102f   ; guarda si ha sido gol
	call sitios_del_saque_inicial		;1032   ; Y enciende las 26 fichas
	xor a			;1035   ; A a cero, para lo que falta para seguir jugando
	ld (01c97h),a		;1036   ; guarda lo que falta para seguir jugando
	ld (03cf0h),a		;1039   ; guarda si se espera a que saque
	ld (03ce2h),a		;103c   ; guarda si la camara corre
	call el_desfile		;103f   ; los equipos salen, forman y van a su sitio
	xor a			;1042   ; A a cero, para lo que falta para seguir jugando
	ld (01c97h),a		;1043   ; guarda lo que falta para seguir jugando
	ld (03cf0h),a		;1046   ; guarda si se espera a que saque
	ld (03ce2h),a		;1049   ; guarda si la camara corre
	ld (096cah),a		;104c   ; guarda el primer mando
	ld (09767h),a		;104f   ; guarda el segundo mando
	ld a,001h		;1052   ; 1, para si corre el reloj
	ld (011b0h),a		;1054   ; guarda si corre el reloj
	ld d,080h		;1057
	exx			;1059   ; cambia al otro juego de registros
	ld d,007h		;105a
	ld e,002h		;105c
	ld l,005h		;105e
	ld c,007h		;1060
	ld h,007h		;1062
	exx			;1064   ; vuelve a los de antes: la ficha del 9 del primer equipo
	ld e,04ch		;1065
	ld iy,01dach		;1067   ; la ficha del 9 del primer equipo
	ld a,002h		;106b
	call para_el_juego		;106d   ; lo mismo, con el tipo en A
	ld a,001h		;1070   ; 1, para lo que falta para seguir jugando
	ld (01c97h),a		;1072   ; guarda lo que falta para seguir jugando
	ld hl,0341ah		;1075
	ld (011b9h),hl		;1078   ; guarda la columna de la camara
	ld h,080h		;107b
	ld l,050h		;107d
	ld (01f40h),hl		;107f   ; guarda la columna del balon
	ld hl,0208fh		;1082
	ld (01f49h),hl		;1085   ; guarda por donde va la trayectoria
	xor a			;1088   ; A a cero, para como va el balon
	ld (01f47h),a		;1089   ; guarda como va el balon
	ld (01ca5h),a		;108c   ; guarda si el gol es del 9
	inc a			;108f
	ld (01cb1h),a		;1090   ; guarda si es el primer saque
una_vuelta:		; La vuelta entera del partido
	ei			;1093   ; aqui empieza cada vuelta: unas cuatro por segundo
	ld a,(01c96h)		;1094   ; si el balon esta en la red
	ld d,a			;1097   ; si el balon esta en la red, a D
	xor a			;1098   ; A a cero, para si el balon esta en la red
	ld (01c96h),a		;1099   ; guarda si el balon esta en la red
	ld hl,01c97h		;109c   ; lo que falta para seguir jugando
	ld a,(hl)			;109f   ; lee lo que falta para seguir jugando
	and a			;10a0   ; mira si A es cero
	jr z,juego_en_marcha		;10a1   ; si: no hay nada parado
	dec (hl)			;10a3   ; lo que falta para seguir jugando - 1
	jr nz,mueve_y_pinta		;10a4   ; no: mando, los dos equipos, decorado, figuras, radar y a la pantalla
	xor a			;10a6   ; A a cero, para una variable que nadie lee
	ld (02aadh),a		;10a7   ; una variable que nadie lee: la que usa la camara es 0x2AAC
	ld (03769h),a		;10aa   ; guarda la cuenta para volver a mirar el mapa
	ld a,(01cadh)		;10ad   ; si ha sido gol
	and a			;10b0   ; es cero? (si ha sido gol)
	jr z,coloca_y_saca		;10b1   ; si: acaba la espera
	ld hl,01caeh		;10b3   ; lo que queda de celebracion
	ld (hl),03ch		;10b6   ; 0x3C, en lo que queda de celebracion
	ld a,(01cafh)		;10b8   ; que equipo ha marcado
	ld ix,(01c9eh)		;10bb   ; la ficha del primero que lleva la flecha
	cp 001h		;10bf   ; que equipo ha marcado: 1?
	jr z,celebra_el_tanto		;10c1   ; si: se queda con la linea del que ha marcado, hacia donde corren todos
	ld ix,(01ca0h)		;10c3   ; la ficha del segundo que lleva la flecha
celebra_el_tanto:		; Se queda con la linea del que ha marcado, hacia donde corren todos
	ld a,(ix+005h)		;10c7   ; su linea
	ld (01cb0h),a		;10ca   ; guarda la linea del que ha marcado
	jr mueve_y_pinta		;10cd   ; mando, los dos equipos, decorado, figuras, radar y a la pantalla
coloca_y_saca:		; Acaba la espera: cada uno a su sitio
	call saque_preparado		;10cf   ; pita, coloca a los 26 y espera el disparo
	jr mueve_y_pinta		;10d2   ; mando, los dos equipos, decorado, figuras, radar y a la pantalla
juego_en_marcha:		; No hay nada parado
	xor a			;10d4   ; A a cero, para el tipo de saque
	ld (03ce5h),a		;10d5   ; guarda el tipo de saque
mueve_y_pinta:		; Mando, los dos equipos, decorado, figuras, radar y a la pantalla
	call quien_lleva_la_flecha		;10d8   ; el mas cercano al balon de cada equipo, y quien lo tiene
	call mueve_al_primer_equipo		;10db   ; la flecha obedece al mando y los demas van solos
	call mueve_al_segundo_equipo		;10de   ; igual, con el otro mando o con el ordenador
	ld hl,096cah		;10e1   ; el primer mando
	ld a,(hl)			;10e4   ; lee el primer mando
	ld (096cch),a		;10e5   ; guarda el primer mando de la vuelta pasada
	ld (hl),000h		;10e8   ; 0, en el primer mando
	ld hl,09767h		;10ea   ; el segundo mando
	ld a,(hl)			;10ed   ; lee el segundo mando
	ld (09769h),a		;10ee   ; guarda el segundo mando de la vuelta pasada
	ld (hl),000h		;10f1   ; 0, en el segundo mando
	call pinta_al_juez_que_pita		;10f3   ; arbitro o linea, mientras dura la espera
	call celebraciones		;10f6   ; el reloj corre, salvo mientras se celebra un gol
	call mueve_a_todos		;10f9   ; las 26 fichas, cada una con la rutina de su clase
	call pinta_el_campo		;10fc   ; el trozo de campo que se ve, en la copia de la pantalla
	call pinta_las_figuras		;10ff   ; las 27 fichas y, si se ven, las porterias
	call 0845ch		;1102   ; un sprite que parpadea donde mira la camara
	call 084c0h		;1105   ; los dos que llevan la flecha
	call a_la_pantalla		;1108   ; pide a la interrupcion que mande la escena y espera a que lo haga
	call 08b9bh		;110b   ; con C, U y P pulsadas a la vez escribe quien hizo el juego
	ld a,(01ca5h)		;110e   ; si el gol es del 9
	and a			;1111   ; es cero? (si el gol es del 9)
	jr z,mira_la_tecla_de_parar		;1112   ; si: STOP para el partido
	ld hl,008e8h		;1114   ; en la VRAM, sobre el campo
	ld de,011cdh		;1117   ; GOL DE BUTRAGUE%O!!
	di			;111a   ; sin interrupciones mientras: escribe el texto DE una vuelta si y otra no
	call letrero_que_parpadea		;111b   ; escribe el texto DE una vuelta si y otra no
	ei			;111e   ; vuelven las interrupciones, y con ellas la musica
mira_la_tecla_de_parar:		; STOP para el partido
	ld a,(01c96h)		;111f   ; mientras el balon esta en la red no se borra la marca
	and a			;1122   ; es cero? (mientras el balon esta en la red no se borra)
	jr nz,mira_la_tecla_de_parar_1		;1123   ; no: adelante, a 0x1129: fila 7 del teclado
	xor a			;1125   ; A a cero, para si ya ha dado en la red
	ld (03cech),a		;1126   ; guarda si ya ha dado en la red
mira_la_tecla_de_parar_1:
	ld a,007h		;1129   ; fila 7 del teclado
	call lee_una_fila		;112b   ; las teclas de la fila A
	and 010h		;112e   ; el bit 4, STOP
	jp z,pausa_o_abandono		;1130   ; si: STOP con CTRL acaba el partido
	ld hl,(08b92h)		;1133   ; minutos y segundos a la vez
	ld a,h			;1136   ; HL es cero? (minutos y segundos a la vez)
	or l			;1137   ; cero si los dos bytes de HL lo son
	jr z,se_acabo_el_partido		;1138   ; si: pita, apaga el marcador y vuelve al menu
	jp una_vuelta		;113a   ; la vuelta entera del partido
pausa_o_abandono:		; STOP con CTRL acaba el partido; STOP a secas lo para
	ld a,006h		;113d   ; fila 6 del teclado
	call lee_una_fila		;113f   ; las teclas de la fila A
	and 002h		;1142   ; el bit 1, CTRL
	jr nz,pausa		;1144   ; no: hasta que se suelte y se vuelva a pulsar algo
	ld hl,00000h		;1146   ; el reloj, a cero: es la manera de acabar
	ld (08b92h),hl		;1149   ; guarda los minutos
se_acabo_el_partido:		; Pita, apaga el marcador y vuelve al menu
	xor a			;114c   ; A a cero, para borra la ficha de la voz A y le apunta
	ld de,0aa36h		;114d   ; el silbato del final, voz A
	call 0a421h		;1150   ; borra la ficha de la voz A y le apunta la partitura DE
	inc a			;1153
	ld de,0aa7ah		;1154   ; el publico, voz B
	call 0a421h		;1157   ; borra la ficha de la voz A y le apunta la partitura DE
	inc a			;115a
	ld de,0aa8bh		;115b   ; el publico, voz C
	call 0a421h		;115e   ; borra la ficha de la voz A y le apunta la partitura DE
	call 08a4fh		;1161   ; el reloj, hacia atras
	ld b,008h		;1164   ; 8 vueltas
espera_del_final:		; Ocho esperas largas
	push bc			;1166   ; guarda BC: hace falta para otra cosa (65.536 vueltas)
	ld bc,00000h		;1167   ; 65.536 vueltas
	call 09d55h		;116a   ; BC vueltas
	pop bc			;116d   ; BC otra vez: de claro a oscuro
	djnz espera_del_final		;116e   ; repite desde 0x1166, 8 vueltas: 65.536 vueltas
	call 0862bh		;1170   ; de claro a oscuro
	ld a,(085c9h)		;1173   ; si estan los puntos del radar
	and a			;1176   ; es cero? (si estan los puntos del radar)
	jr z,espera_del_final_1		;1177   ; si: adelante, a 0x117C: si se ve el marco del radar
	call 084c0h		;1179   ; los dos que llevan la flecha
espera_del_final_1:
	ld a,(011b5h)		;117c   ; si se ve el marco del radar
	and a			;117f   ; es cero? (si se ve el marco del radar)
	jr z,espera_del_final_2		;1180   ; si: adelante, a 0x1188: si estan las luces de quien la lleva
	ld (02c17h),a		;1182   ; guarda la cuenta del marco del radar
	call 0845ch		;1185   ; un sprite que parpadea donde mira la camara
espera_del_final_2:
	xor a			;1188   ; A a cero, para si estan las luces de quien la lleva
	ld (011b1h),a		;1189   ; guarda si estan las luces de quien la lleva
	ld a,0d0h		;118c   ; 0xD0, para la tabla de sprites que se manda a la VRAM
	ld (0c8bah),a		;118e   ; guarda la tabla de sprites que se manda a la VRAM
	call a_la_pantalla		;1191   ; pide a la interrupcion que mande la escena y espera a que lo haga
	call 09929h		;1194   ; puntos y colores
	di			;1197   ; sin interrupciones: va a usar la pila o el VDP
	jp programa		;1198   ; menu, tablero, desfile y saque
pausa:		; Hasta que se suelte y se vuelva a pulsar algo
	ld bc,00000h		;119b
pausa_1:
	dec bc			;119e   ; BC, una vuelta menos
	ld a,b			;119f   ; queda algo en BC?
	or c			;11a0   ; cero si los dos bytes de BC lo son
	jr nz,pausa_1		;11a1   ; no: atras, a 0x119E
	di			;11a3   ; sin interrupciones mientras: todas
	call 09fach		;11a4   ; todas
	call 09fa6h		;11a7   ; cualquier tecla
	ei			;11aa   ; vuelven las interrupciones, y con ellas la musica
	jp una_vuelta		;11ab   ; la vuelta entera del partido

; ----------------------------------------------------------------------
; DATOS marcas_del_partido: Reloj, luces, camara y variables del dibujado
;   0x11ae..0x11cd  (31 bytes)
DATA_marcas_del_partido:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01ch,036h,000h,000h,000h	; 11ae  ............6...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 11be  ...............

; ----------------------------------------------------------------------
; DATOS texto_del_gol: GOL DE BUTRAGUE%O!!; el signo de % es la letra ENIE del
;   juego de letras
;   0x11cd..0x11e0  (19 bytes)
DATA_texto_del_gol:
	defb 047h,04fh,04ch,020h,044h,045h,020h,042h,055h,054h,052h,041h,047h,055h,045h,025h	; 11cd  GOL DE BUTRAGUE%
	defb 04fh,021h,0a1h	; 11dd

; ======================================================================
; CODIGO 0x11e0..0x11ed  (13 bytes)
; ======================================================================


letrero_que_parpadea:		; Escribe el texto DE una vuelta si y otra no
	ld a,(011edh)		;11e0   ; la vez del letrero
	inc a			;11e3   ; la vez del letrero + 1
	ld (011edh),a		;11e4   ; guarda la vez del letrero
	and 001h		;11e7   ; la vez del letrero: solo los bits de 1
	call z,0999ch		;11e9   ; hasta la letra con el bit 7
	ret			;11ec   ; fin de letrero_que_parpadea

; ----------------------------------------------------------------------
; DATOS vez_del_letrero: Una si y otra no
;   0x11ed..0x11ee  (1 bytes)
DATA_vez_del_letrero:
	defb 000h	; 11ed

; ======================================================================
; CODIGO 0x11ee..0x13de  (496 bytes)
; ======================================================================


lee_una_fila:		; Las teclas de la fila A
	ld c,a			;11ee
	di			;11ef   ; sin interrupciones mientras: la fila del teclado
	in a,(0aah)		;11f0   ; la fila del teclado
	and 0f0h		;11f2   ; A: solo los bits de 0xF0
	add a,c			;11f4
	out (0aah),a		;11f5   ; la fila del teclado
	in a,(0a9h)		;11f7   ; las teclas de la fila
	ei			;11f9   ; vuelven las interrupciones, y con ellas la musica
	ret			;11fa   ; fin de lee_una_fila
pinta_el_campo:		; El trozo de campo que se ve, en la copia de la pantalla
	ld hl,(011b9h)		;11fb   ; la columna de la camara
	ld (011c8h),hl		;11fe   ; guarda la camara con que se ha pintado
	push hl			;1201   ; guarda HL, que saldra en DE
	ld a,h			;1202   ; la columna de la camara, byte alto, a A
	and 0fch		;1203   ; la linea de la camara, de cuatro en cuatro
	ex de,hl			;1205   ; HL pasa a DE: la columna de la camara
	ld l,a			;1206   ; la columna de la camara, byte alto, a L
	ld h,000h		;1207   ; H a cero, para multiplicar solo L
	ld c,l			;1209   ; la columna de la camara, byte alto, a C
	ld b,h			;120a   ; H a cero, para multiplicar solo L, a B
	add hl,hl			;120b   ; x 4: la linea de la camara, de cuatro en cuatro
	add hl,hl			;120c   ; HL x 2, y ya esta
	add hl,bc			;120d   ; HL + BC
	ld a,e			;120e   ; la columna de la camara, byte bajo, a A
	and 0fch		;120f   ; la columna de la camara, byte bajo: solo los bits de 0xFC
	rrca			;1211   ; la columna de la camara, byte bajo: gira a la derecha
	rrca			;1212   ; la columna de la camara, byte bajo: gira a la derecha
	ld c,a			;1213   ; la columna de la camara, byte bajo, a C
	ld b,000h		;1214   ; 0 vueltas
	add hl,bc			;1216   ; HL + BC
	ld bc,08edah		;1217   ; el mapa del campo
	add hl,bc			;121a   ; la casilla de arriba a la izquierda de lo que se ve
	push hl			;121b   ; guarda HL: hace falta para otra cosa
	exx			;121c   ; cambia al otro juego de registros
	pop hl			;121d   ; HL otra vez, como en 0x121B
	pop de			;121e   ; DE, con lo que habia en HL
	push hl			;121f   ; guarda HL: se saca mas adelante, en otra parte
	exx			;1220   ; vuelve a los de antes
	ex de,hl			;1221   ; HL pasa a DE, y al reves
	ld a,h			;1222
	cpl			;1223
	and 003h		;1224   ; A: solo los bits de 3
	inc a			;1226
	ld c,a			;1227
	ld a,h			;1228
	and 003h		;1229   ; A: solo los bits de 3
	add a,a			;122b   ; las lineas que se comen de la pieza de arriba
	add a,a			;122c   ; por 32
	add a,a			;122d   ; por 32
	add a,a			;122e   ; por 32
	add a,a			;122f   ; cada casilla de la camara son ocho lineas de cuatro bytes: 32
	ld b,a			;1230
	ld de,0e500h		;1231   ; la copia de la pantalla
	call nz,ultima_fila_de_piezas		;1234   ; la que solo cabe en parte
	ld iy,pieza_puesta		;1237   ; la rutina: la siguiente de la fila, o la fila de abajo
	exx			;123b   ; cambia al otro juego de registros
	push de			;123c   ; guarda DE, que saldra en HL
	exx			;123d   ; vuelve a los de antes: 6 vueltas
	pop hl			;123e   ; HL, con lo que habia en DE
	ld a,h			;123f
	and 003h		;1240   ; A: solo los bits de 3
	ld b,006h		;1242   ; 6 vueltas
	jr z,columnas_del_trozo		;1244   ; si: seis piezas, o siete si la camara no cae justa
	dec b			;1246   ; 6 vueltas - 1
columnas_del_trozo:		; Seis piezas, o siete si la camara no cae justa
	ld a,l			;1247
	and 003h		;1248   ; A: solo los bits de 3
	ld c,006h		;124a
	jr z,una_fila_de_piezas		;124c   ; si: de izquierda a derecha
	inc c			;124e
una_fila_de_piezas:		; De izquierda a derecha
	push bc			;124f   ; guarda BC mientras llama a que_pieza_es
	exx			;1250   ; cambia al otro juego de registros
	push hl			;1251   ; guarda HL mientras llama a que_pieza_es
	exx			;1252   ; vuelve a los de antes: direccion del dibujo
	push de			;1253   ; guarda DE, que saldra en HL
	ld b,c			;1254
una_pieza:		; Mira cual es y salta a quien la copia
	push bc			;1255   ; guarda BC mientras llama a que_pieza_es
	call que_pieza_es		;1256   ; direccion del dibujo, y en IX la rutina que lo copia
	ld bc,0001ch		;1259
	ld a,004h		;125c
	jp (ix)		;125e
pieza_puesta:		; La siguiente de la fila, o la fila de abajo
	exx			;1260   ; cambia al otro juego de registros
	inc hl			;1261   ; HL al byte siguiente, para la proxima
	exx			;1262   ; vuelve a los de antes
	pop bc			;1263   ; BC otra vez, como en 0x1255
	djnz una_pieza		;1264   ; repite desde 0x1255, B vueltas: direccion del dibujo
	pop hl			;1266   ; HL, con lo que habia en DE
	ld bc,00380h		;1267   ; 896: para sumarlo
	add hl,bc			;126a   ; HL + 896: para sumarlo
	ex de,hl			;126b   ; HL pasa a DE, y al reves
	exx			;126c   ; cambia al otro juego de registros
	pop hl			;126d   ; HL otra vez, como en 0x1251
	ld bc,00014h		;126e   ; 20: para sumarlo
	add hl,bc			;1271   ; HL + 20: para sumarlo
	exx			;1272   ; vuelve a los de antes
	pop bc			;1273   ; BC otra vez, como en 0x124F
	djnz una_fila_de_piezas		;1274   ; repite desde 0x124F, B vueltas
	exx			;1276   ; cambia al otro juego de registros
	ld a,d			;1277   ; 896: para sumarlo, byte alto, a A
	exx			;1278   ; vuelve a los de antes: la que solo cabe en parte
	and 003h		;1279   ; 896: para sumarlo, byte alto: solo los bits de 3
	ld c,a			;127b   ; 896: para sumarlo, byte alto, a C
	ld b,000h		;127c
	call nz,ultima_fila_de_piezas		;127e   ; la que solo cabe en parte
	jp campo_pintado		;1281   ; devuelve la pila
ultima_fila_de_piezas:		; La que solo cabe en parte
	ld iy,pieza_recortada_puesta		;1284   ; la rutina: la siguiente
	push de			;1288   ; guarda DE mientras llama a que_pieza_es
	ld a,007h		;1289
una_pieza_recortada:		; Con menos lineas
	push af			;128b   ; guarda A y banderas mientras llama a que_pieza_es
	push bc			;128c   ; guarda BC mientras llama a que_pieza_es
	call que_pieza_es		;128d   ; direccion del dibujo, y en IX la rutina que lo copia
	ld a,c			;1290
	jp (ix)		;1291
pieza_recortada_puesta:		; La siguiente
	exx			;1293   ; cambia al otro juego de registros
	inc hl			;1294   ; HL al byte siguiente, para la proxima
	exx			;1295   ; vuelve a los de antes
	pop bc			;1296   ; BC otra vez, como en 0x128C
	pop af			;1297   ; A y banderas otra vez, como en 0x128B
	dec a			;1298
	jp nz,una_pieza_recortada		;1299   ; no: con menos lineas
	pop de			;129c   ; DE otra vez: las lineas que se han pintado, por 4
	ld a,c			;129d
	add a,a			;129e   ; las lineas que se han pintado, por 4
	add a,a			;129f   ; por 4
	ld c,a			;12a0
	add a,a			;12a1   ; por 8
	ld b,a			;12a2
	add a,a			;12a3   ; por 16; con las sumas de detras, 28 por linea
	add a,b			;12a4
	add a,c			;12a5
	ld l,a			;12a6
	ld h,000h		;12a7   ; H a cero, para multiplicar solo L
	add hl,hl			;12a9   ; por 2
	add hl,hl			;12aa   ; por 4
	add hl,hl			;12ab   ; x 8: por 4
	add hl,de			;12ac   ; HL + DE
	ex de,hl			;12ad   ; HL pasa a DE, y al reves
	exx			;12ae   ; cambia al otro juego de registros
	ld bc,0000dh		;12af   ; 13: para sumarlo
	add hl,bc			;12b2   ; HL + 13: para sumarlo
	exx			;12b3   ; vuelve a los de antes
	ret			;12b4   ; fin de pieza_recortada_puesta
copia_la_pieza:		; 32 lineas de cuatro bytes
	push de			;12b5   ; guarda DE: hace falta para otra cosa
	ex af,af'			;12b6   ; guarda A en el otro juego
	ld a,l			;12b7
	add a,b			;12b8
	ld l,a			;12b9
	ld a,h			;12ba
	adc a,000h		;12bb   ; A + 0, con el acarreo
	ld h,a			;12bd
	ex af,af'			;12be   ; recupera el A guardado
	ld bc,00018h		;12bf
ocho_lineas_de_la_pieza:		; Ocho lineas por vuelta, con los LDI seguidos
	ex af,af'			;12c2   ; guarda A en el otro juego
	ld a,c			;12c3
	ldi		;12c4   ; copia un byte
	ldi		;12c6   ; copia un byte
	ldi		;12c8   ; copia un byte
	ldi		;12ca   ; copia un byte
	ld c,a			;12cc
	ex de,hl			;12cd   ; HL pasa a DE, y al reves
	add hl,bc			;12ce   ; HL + BC
	ex de,hl			;12cf   ; HL pasa a DE, y al reves
	ldi		;12d0   ; copia un byte
	ldi		;12d2   ; copia un byte
	ldi		;12d4   ; copia un byte
	ldi		;12d6   ; copia un byte
	ld c,a			;12d8
	ex de,hl			;12d9   ; HL pasa a DE, y al reves
	add hl,bc			;12da   ; HL + BC
	ex de,hl			;12db   ; HL pasa a DE, y al reves
	ldi		;12dc   ; copia un byte
	ldi		;12de   ; copia un byte
	ldi		;12e0   ; copia un byte
	ldi		;12e2   ; copia un byte
	ld c,a			;12e4
	ex de,hl			;12e5   ; HL pasa a DE, y al reves
	add hl,bc			;12e6   ; HL + BC
	ex de,hl			;12e7   ; HL pasa a DE, y al reves
	ldi		;12e8   ; copia un byte
	ldi		;12ea   ; copia un byte
	ldi		;12ec   ; copia un byte
	ldi		;12ee   ; copia un byte
	ld c,a			;12f0
	ex de,hl			;12f1   ; HL pasa a DE, y al reves
	add hl,bc			;12f2   ; HL + BC
	ex de,hl			;12f3   ; HL pasa a DE, y al reves
	ldi		;12f4   ; copia un byte
	ldi		;12f6   ; copia un byte
	ldi		;12f8   ; copia un byte
	ldi		;12fa   ; copia un byte
	ld c,a			;12fc
	ex de,hl			;12fd   ; HL pasa a DE, y al reves
	add hl,bc			;12fe   ; HL + BC
	ex de,hl			;12ff   ; HL pasa a DE, y al reves
	ldi		;1300   ; copia un byte
	ldi		;1302   ; copia un byte
	ldi		;1304   ; copia un byte
	ldi		;1306   ; copia un byte
	ld c,a			;1308
	ex de,hl			;1309   ; HL pasa a DE, y al reves
	add hl,bc			;130a   ; HL + BC
	ex de,hl			;130b   ; HL pasa a DE, y al reves
	ldi		;130c   ; copia un byte
	ldi		;130e   ; copia un byte
	ldi		;1310   ; copia un byte
	ldi		;1312   ; copia un byte
	ld c,a			;1314
	ex de,hl			;1315   ; HL pasa a DE, y al reves
	add hl,bc			;1316   ; HL + BC
	ex de,hl			;1317   ; HL pasa a DE, y al reves
	ldi		;1318   ; copia un byte
	ldi		;131a   ; copia un byte
	ldi		;131c   ; copia un byte
	ldi		;131e   ; copia un byte
	ld c,a			;1320
	ex de,hl			;1321   ; HL pasa a DE, y al reves
	add hl,bc			;1322   ; HL + BC
	ex de,hl			;1323   ; HL pasa a DE, y al reves
	ex af,af'			;1324   ; recupera el A guardado
	dec a			;1325
	jr nz,ocho_lineas_de_la_pieza		;1326   ; no: ocho lineas por vuelta, con los LDI seguidos
	pop de			;1328   ; DE otra vez, como en 0x12B5
	inc de			;1329   ; DE al byte siguiente, para la proxima
	inc de			;132a   ; DE al byte siguiente, para la proxima
	inc de			;132b   ; DE al byte siguiente, para la proxima
	inc de			;132c   ; DE al byte siguiente, para la proxima
	jp (iy)		;132d
copia_la_pieza_del_reves:		; La misma pieza, de abajo arriba
	dec hl			;132f   ; HL, al byte de antes
	inc de			;1330   ; DE al byte siguiente, para la proxima
	inc de			;1331   ; DE al byte siguiente, para la proxima
	inc de			;1332   ; DE al byte siguiente, para la proxima
	push de			;1333   ; guarda DE: hace falta para otra cosa
	ex af,af'			;1334   ; guarda A en el otro juego
	ld a,l			;1335
	and a			;1336   ; mira si A es cero
	sbc a,b			;1337
	ld l,a			;1338
	ld a,h			;1339
	sbc a,000h		;133a   ; A - 0, con el acarreo
	ld h,a			;133c
	ex af,af'			;133d   ; recupera el A guardado
	ld bc,00020h		;133e
ocho_lineas_del_reves:		; Con LDD
	ex af,af'			;1341   ; guarda A en el otro juego
	ld a,c			;1342
	ldd		;1343
	ldd		;1345
	ldd		;1347
	ldd		;1349
	ld c,a			;134b
	ex de,hl			;134c   ; HL pasa a DE, y al reves
	add hl,bc			;134d   ; HL + BC
	ex de,hl			;134e   ; HL pasa a DE, y al reves
	ldd		;134f
	ldd		;1351
	ldd		;1353
	ldd		;1355
	ld c,a			;1357
	ex de,hl			;1358   ; HL pasa a DE, y al reves
	add hl,bc			;1359   ; HL + BC
	ex de,hl			;135a   ; HL pasa a DE, y al reves
	ldd		;135b
	ldd		;135d
	ldd		;135f
	ldd		;1361
	ld c,a			;1363
	ex de,hl			;1364   ; HL pasa a DE, y al reves
	add hl,bc			;1365   ; HL + BC
	ex de,hl			;1366   ; HL pasa a DE, y al reves
	ldd		;1367
	ldd		;1369
	ldd		;136b
	ldd		;136d
	ld c,a			;136f
	ex de,hl			;1370   ; HL pasa a DE, y al reves
	add hl,bc			;1371   ; HL + BC
	ex de,hl			;1372   ; HL pasa a DE, y al reves
	ldd		;1373
	ldd		;1375
	ldd		;1377
	ldd		;1379
	ld c,a			;137b
	ex de,hl			;137c   ; HL pasa a DE, y al reves
	add hl,bc			;137d   ; HL + BC
	ex de,hl			;137e   ; HL pasa a DE, y al reves
	ldd		;137f
	ldd		;1381
	ldd		;1383
	ldd		;1385
	ld c,a			;1387
	ex de,hl			;1388   ; HL pasa a DE, y al reves
	add hl,bc			;1389   ; HL + BC
	ex de,hl			;138a   ; HL pasa a DE, y al reves
	ldd		;138b
	ldd		;138d
	ldd		;138f
	ldd		;1391
	ld c,a			;1393
	ex de,hl			;1394   ; HL pasa a DE, y al reves
	add hl,bc			;1395   ; HL + BC
	ex de,hl			;1396   ; HL pasa a DE, y al reves
	ldd		;1397
	ldd		;1399
	ldd		;139b
	ldd		;139d
	ld c,a			;139f
	ex de,hl			;13a0   ; HL pasa a DE, y al reves
	add hl,bc			;13a1   ; HL + BC
	ex de,hl			;13a2   ; HL pasa a DE, y al reves
	ex af,af'			;13a3   ; recupera el A guardado
	dec a			;13a4
	jp nz,ocho_lineas_del_reves		;13a5   ; no: con LDD
	pop de			;13a8   ; DE otra vez, como en 0x1333
	inc de			;13a9   ; DE al byte siguiente, para la proxima
	jp (iy)		;13aa
que_pieza_es:		; Direccion del dibujo, y en IX la rutina que lo copia: del derecho o del reves
	push bc			;13ac   ; guarda BC: hace falta para otra cosa
	exx			;13ad   ; cambia al otro juego de registros
	push hl			;13ae   ; guarda HL: hace falta para otra cosa
	exx			;13af   ; vuelve a los de antes
	pop hl			;13b0   ; HL otra vez: la rutina: 32 lineas de cuatro bytes
	ld a,(hl)			;13b1   ; lee el byte que toca
	and 01fh		;13b2   ; A: solo los bits de 0x1F
	bit 7,(hl)		;13b4   ; bit 7 de lo que hay en HL?
	ld ix,copia_la_pieza		;13b6   ; la rutina: 32 lineas de cuatro bytes
	jr z,que_pieza_es_1		;13ba   ; si: adelante, a 0x13C1: las piezas del campo
	inc a			;13bc
	ld ix,copia_la_pieza_del_reves		;13bd   ; la rutina: la misma pieza, de abajo arriba
que_pieza_es_1:
	ld l,000h		;13c1
	rra			;13c3   ; A: a la derecha: el bit 0 sale al acarreo
	rr l		;13c4   ; L: a la derecha, con el acarreo
	ld h,a			;13c6
	ld bc,0acb7h		;13c7   ; las piezas del campo
	add hl,bc			;13ca   ; la direccion de esa pieza
	pop bc			;13cb   ; BC otra vez, como en 0x13AC
	ret			;13cc   ; fin de que_pieza_es
campo_pintado:		; Devuelve la pila
	exx			;13cd   ; cambia al otro juego de registros
	pop hl			;13ce   ; saca HL, que se guardo antes de llegar aqui
	exx			;13cf   ; vuelve a los de antes
	ret			;13d0   ; fin de campo_pintado
a_la_pantalla:		; Pide a la interrupcion que mande la escena y espera a que lo haga
	ei			;13d1   ; vuelven las interrupciones, y con ellas la musica
	ld a,001h		;13d2   ; 1, para si hay escena que mandar
	ld (013deh),a		;13d4   ; guarda si hay escena que mandar
espera_a_que_la_mande:		; La interrupcion pone un cero
	ld a,(013deh)		;13d7   ; si hay escena que mandar
	and a			;13da   ; es cero? (si hay escena que mandar)
	jr nz,espera_a_que_la_mande		;13db   ; no: la interrupcion pone un cero
	ret			;13dd   ; fin de espera_a_que_la_mande

; ----------------------------------------------------------------------
; DATOS hay_escena_que_mandar: La pone una_vuelta y la quita la interrupcion
;   0x13de..0x13df  (1 bytes)
DATA_hay_escena_que_mandar:
	defb 000h	; 13de

; ======================================================================
; CODIGO 0x13df..0x1498  (185 bytes)
; ======================================================================


manda_la_escena:		; Los sprites y las 24 columnas del campo, a la VRAM
	di			;13df   ; sin interrupciones mientras: la tabla de sprites que se manda a la VRAM
	ld hl,0c8bah		;13e0   ; la tabla de sprites que se manda a la VRAM
	ld de,01b00h		;13e3
	ld bc,00080h		;13e6
	call 06a3fh		;13e9   ; BC bytes de HL en DE
	ld hl,0c8bah		;13ec   ; la tabla de sprites que se manda a la VRAM
	ld (hl),0d0h		;13ef   ; 0xD0, en la tabla de sprites que se manda a la VRAM
	ld (08c58h),hl		;13f1   ; guarda donde va el sprite siguiente
	di			;13f4   ; sin interrupciones mientras: la camara con que se ha pintado
	ld hl,(011c8h)		;13f5   ; la camara con que se ha pintado
	ld a,l			;13f8   ; la camara con que se ha pintado, byte bajo, a A
	and 003h		;13f9   ; la camara con que se ha pintado, byte bajo: solo los bits de 3
	ld b,a			;13fb   ; la camara con que se ha pintado, byte bajo, a B
	ld a,h			;13fc   ; la camara con que se ha pintado, byte alto, a A
	and 003h		;13fd   ; la camara con que se ha pintado, byte alto: solo los bits de 3
	add a,a			;13ff   ; la camara con que se ha pintado + la camara con que se ha pintado
	add a,a			;1400   ; la camara con que se ha + la camara con + la camara con que se ha + la camara con
	ld c,a			;1401   ; la camara con que se ha + la + la camara con que, a C
	add a,a			;1402   ; la camara con que se ha + la + la + la camara con que se ha + la + la
	ld e,a			;1403   ; la camara con que se ha + la + la camara con que, a E
	add a,a			;1404   ; la camara con que se ha + la + la + la camara con que se ha + la + la
	add a,c			;1405   ; la camara con que se ha + la + la + la camara con que se ha + la + la
	add a,e			;1406   ; la camara con que se ha + la + la + la camara con que se ha + la + la
	add a,b			;1407   ; la camara con que se ha + la + la + la camara con que se ha pintado
	exx			;1408   ; cambia al otro juego de registros
	ld hl,0fa00h		;1409
	add a,l			;140c   ; la camara con que se ha + la + la + L
	ld l,a			;140d
	ld a,h			;140e
	adc a,000h		;140f   ; A + 0, con el acarreo
	ld h,a			;1411
	ld bc,00240h		;1412
	exx			;1415   ; vuelve a los de antes: la copia de la pantalla
	ld a,b			;1416
	ld hl,0e500h		;1417   ; la copia de la pantalla
	add a,l			;141a   ; A + la copia de la pantalla, byte bajo
	ld l,a			;141b
	push hl			;141c   ; guarda HL mientras llama a un_tercio_de_la_pantalla
	ld de,00000h		;141d
	call un_tercio_de_la_pantalla		;1420   ; 64 lineas
	pop hl			;1423   ; HL otra vez, como en 0x141C
	ld de,00700h		;1424   ; 1792: para sumarlo
	add hl,de			;1427   ; HL + 1792: para sumarlo
	push hl			;1428   ; guarda HL mientras llama a un_tercio_de_la_pantalla
	ld de,00800h		;1429
	call un_tercio_de_la_pantalla		;142c   ; 64 lineas
	pop hl			;142f   ; HL otra vez: los dibujos del ultimo tercio de la pantalla
	ld de,00700h		;1430   ; 1792: para sumarlo
	add hl,de			;1433   ; HL + 1792: para sumarlo
	ld de,01000h		;1434   ; los dibujos del ultimo tercio de la pantalla
un_tercio_de_la_pantalla:		; 64 lineas
	call 06a5dh		;1437   ; DE, para escribir
	ld c,018h		;143a
una_columna_de_la_pantalla:		; 64 bytes, saltando de linea en linea
	ld b,040h		;143c   ; 64 vueltas
	push bc			;143e   ; guarda BC: el bucle lo gasta
	push hl			;143f   ; guarda HL: el bucle lo gasta
	ld de,0001ch		;1440   ; 28: para sumarlo
	ld c,098h		;1443
una_columna_de_la_pantalla_1:
	ld a,(hl)			;1445   ; lee el byte que toca
	out (c),a		;1446
	add hl,de			;1448   ; HL + 28: para sumarlo
	djnz una_columna_de_la_pantalla_1		;1449   ; repite desde 0x1445, 64 vueltas
	pop hl			;144b   ; HL otra vez, como en 0x143F
	inc hl			;144c   ; HL al byte siguiente, para la proxima
	pop bc			;144d   ; BC otra vez, como en 0x143E
	dec c			;144e
	jr nz,una_columna_de_la_pantalla		;144f   ; no: 64 bytes, saltando de linea en linea
	ret			;1451   ; fin de una_columna_de_la_pantalla
colores_del_campo:		; Verde con lineas negras, 24 columnas
	ld hl,02000h		;1452
	ld bc,00600h		;1455
	ld a,012h		;1458
	call 06a2ah		;145a   ; BC bytes de A en HL
	ld hl,02800h		;145d
	ld bc,00600h		;1460
	ld a,012h		;1463
	call 06a2ah		;1465   ; BC bytes de A en HL
	ld hl,03000h		;1468   ; los colores del ultimo tercio
	ld bc,00600h		;146b
	ld a,012h		;146e
	call 06a2ah		;1470   ; BC bytes de A en HL
	ret			;1473   ; fin de colores_del_campo
prepara_el_video:		; Registros, VRAM borrada, casillas en orden y pantalla encendida
	call registros_del_video		;1474   ; los ocho, de la tabla
	call borra_la_vram		;1477   ; los 16 KB
	call casillas_en_orden		;147a   ; 256 casillas seguidas en cada tercio
	ld b,0f1h		;147d
	call colores_de_salida		;147f   ; blanco sobre negro
	jp enciende_la_pantalla		;1482   ; registro 1
registros_del_video:		; Los ocho, de la tabla
	ld c,099h		;1485
	ld hl,01498h		;1487   ; los registros 7 a 0
	ld b,008h		;148a
registros_del_video_1:
	outi		;148c
	ld a,b			;148e
	or 080h		;148f   ; A, con los bits de 0x80 puestos
	out (c),a		;1491
	and 07fh		;1493   ; A: solo los bits de 0x7F
	jr nz,registros_del_video_1		;1495   ; no: atras, a 0x148C
	ret			;1497   ; fin de registros_del_video

; ----------------------------------------------------------------------
; DATOS valores_del_video: Los registros 7 a 0
;   0x1498..0x14a0  (8 bytes)
DATA_valores_del_video:
	defb 001h,007h,036h,003h,0ffh,006h,080h,002h	; 1498  ..6.....

; ======================================================================
; CODIGO 0x14a0..0x18ca  (1066 bytes)
; ======================================================================


borra_la_vram:		; Los 16 KB
	ld hl,00000h		;14a0
	ld de,04000h		;14a3   ; jugadores, balon, jueces, flechas y red
	ld b,000h		;14a6   ; 0 vueltas
	jr llena_la_vram		;14a8   ; con el valor de B
colores_de_salida:		; Blanco sobre negro
	ld hl,02000h		;14aa
	ld de,01800h		;14ad
llena_la_vram:		; Con el valor de B
	call 06a50h		;14b0   ; HL, para escribir
	ld c,098h		;14b3
llena_la_vram_1:
	out (c),b		;14b5
	dec de			;14b7   ; DE, una vuelta menos
	ld a,d			;14b8   ; queda algo en DE?
	or e			;14b9   ; cero si los dos bytes de DE lo son
	jr nz,llena_la_vram_1		;14ba   ; no: atras, a 0x14B5
	ret			;14bc   ; fin de llena_la_vram
casillas_en_orden:		; 256 casillas seguidas en cada tercio: cada una con su dibujo
	ld hl,01800h		;14bd
	call 06a50h		;14c0   ; HL, para escribir
	ld a,098h		;14c3
	ld b,003h		;14c5   ; 3 vueltas
casillas_en_orden_1:
	xor a			;14c7   ; A a cero, y sin acarreo
casillas_en_orden_2:
	out (c),a		;14c8
	add a,008h		;14ca   ; A + 8
	jr nc,casillas_en_orden_2		;14cc   ; no: atras, a 0x14C8
	inc a			;14ce
	cp 008h		;14cf   ; 8?
	jr nz,casillas_en_orden_2		;14d1   ; no: atras, a 0x14C8
	djnz casillas_en_orden_1		;14d3   ; repite desde 0x14C7, 3 vueltas
	ret			;14d5   ; fin de casillas_en_orden
enciende_la_pantalla:		; Registro 1
	ld c,099h		;14d6
	ld b,0e2h		;14d8
	out (c),b		;14da
	ld b,081h		;14dc
	out (c),b		;14de
	ret			;14e0   ; fin de enciende_la_pantalla
pinta_una_figura:		; La figura A en la columna C y la linea B; con el bit 7, del reves
	push af			;14e1   ; guarda A y banderas mientras llama a dibujo_y_mascara
	push af			;14e2   ; guarda A y banderas: hace falta para otra cosa (si la linea es impar)
	ld a,b			;14e3
	and 001h		;14e4   ; A: solo los bits de 1
	ld (011c4h),a		;14e6   ; guarda si la linea es impar
	srl b		;14e9   ; B: entre 2
	ld a,c			;14eb
	and 001h		;14ec   ; A: solo los bits de 1
	ld (011c3h),a		;14ee   ; guarda si la columna es impar
	srl c		;14f1   ; entre 2: si la columna es impar
	pop af			;14f3   ; A y banderas otra vez: de la figura A saca su dibujo
	push bc			;14f4   ; guarda BC mientras llama a dibujo_y_mascara
	call dibujo_y_mascara		;14f5   ; de la figura A saca su dibujo, su mascara y sus medidas
	pop bc			;14f8   ; BC otra vez: las lineas de la figura
	pop af			;14f9   ; A y banderas otra vez: las lineas de la figura
	ex af,af'			;14fa   ; guarda A en el otro juego: las lineas de la figura
	ld a,d			;14fb
	ld (011bfh),a		;14fc   ; guarda las lineas de la figura
	ld a,e			;14ff
	ld (011c0h),a		;1500   ; guarda los bytes de ancho de la figura
	ld (018cah),hl		;1503   ; guarda el dibujo de la figura
	exx			;1506   ; cambia al otro juego de registros: la mascara de la figura
	ld (018cch),hl		;1507   ; guarda la mascara de la figura
	exx			;150a   ; vuelve a los de antes: pasa del campo a la pantalla
	call cabe_en_la_pantalla		;150b   ; pasa del campo a la pantalla
	call donde_se_pinta		;150e   ; direccion en la copia de la pantalla
	ex af,af'			;1511   ; recupera el A guardado: si la linea es impar
	bit 7,a		;1512   ; bit 7 de A?
	jp nz,figura_del_reves		;1514   ; si: empieza por la ultima linea del dibujo
	ld a,(011c4h)		;1517   ; si la linea es impar
	and a			;151a   ; es cero? (si la linea es impar)
	jr z,figura_del_derecho		;151b   ; si: columna par o impar
	ld a,(011c6h)		;151d   ; la linea de la pantalla
	cp 0c0h		;1520   ; la linea de la pantalla: 0xC0?
	jr nc,cuatro_lineas_mas_abajo		;1522   ; no: las posiciones van de dos en dos
	ld de,00070h		;1524   ; cuatro lineas de 28 bytes
	add hl,de			;1527   ; HL + cuatro lineas de 28 bytes
cuatro_lineas_mas_abajo:		; Las posiciones van de dos en dos
	add a,004h		;1528   ; la linea de la pantalla + 4
	ld (011c6h),a		;152a   ; guarda la linea de la pantalla
figura_del_derecho:		; Columna par o impar
	ld a,(011c3h)		;152d   ; si la columna es impar
	and a			;1530   ; es cero? (si la columna es impar)
	jp z,figura_en_columna_par		;1531   ; si: sin correr
	ld a,(011bfh)		;1534   ; las lineas de la figura
	ld b,a			;1537   ; las lineas de la figura, a B
	ld a,(011c0h)		;1538   ; los bytes de ancho de la figura
	ld c,a			;153b   ; los bytes de ancho de la figura, a C
linea_corrida_cuatro_puntos:		; Corre la linea medio byte con RRD
	push bc			;153c   ; guarda BC: el bucle lo gasta
	push hl			;153d   ; guarda HL: el bucle lo gasta
	ld a,(011c6h)		;153e   ; la linea de la pantalla
	cp 0c0h		;1541   ; la linea de la pantalla: 0xC0?
	jr nc,linea_corrida_fuera		;1543   ; no: se salta la que no cabe por abajo
	push hl			;1545   ; guarda HL: el bucle lo gasta
	ld a,c			;1546
	ld hl,(018cah)		;1547   ; el dibujo de la figura
	ld de,018ceh		;154a   ; la linea corrida del dibujo
	ld b,000h		;154d
	ldir		;154f   ; copia el dibujo de la figura en: la linea corrida del dibujo
	ld (018cah),hl		;1551   ; guarda el dibujo de la figura
	ld c,a			;1554
	ld hl,(018cch)		;1555   ; la mascara de la figura
	ld de,018d2h		;1558   ; la linea corrida de la mascara
	ldir		;155b   ; copia la mascara de la figura en: la linea corrida de la mascara
	ld (018cch),hl		;155d   ; guarda la mascara de la figura
	ld c,a			;1560
	push bc			;1561   ; guarda BC: hace falta para otra cosa (la linea corrida de la mascara)
	ld hl,018d2h		;1562   ; la linea corrida de la mascara
	ld a,0ffh		;1565
linea_corrida_cuatro_puntos_1:
	rrd		;1567   ; los cuatro bits bajos de A entran por la izquierda
	inc hl			;1569   ; HL al byte siguiente de la linea corrida de la mascara
	dec c			;156a
	jp nz,linea_corrida_cuatro_puntos_1		;156b   ; no: atras, a 0x1567: los cuatro bits bajos de A entran
	ld (hl),0ffh		;156e   ; 0xFF, en la linea corrida de la mascara
	rrd		;1570
	pop bc			;1572   ; BC otra vez: la linea corrida del dibujo
	ld hl,018ceh		;1573   ; la linea corrida del dibujo
	xor a			;1576   ; A a cero, y sin acarreo
linea_corrida_cuatro_puntos_2:
	rrd		;1577   ; lo mismo con el dibujo, pero entran ceros
	inc hl			;1579   ; HL al byte siguiente de la linea corrida del dibujo
	dec c			;157a
	jp nz,linea_corrida_cuatro_puntos_2		;157b   ; no: atras, a 0x1577: lo mismo con el dibujo, pero entran ceros
	ld (hl),b			;157e   ; guarda B en la linea corrida del dibujo
	rrd		;157f
	pop hl			;1581   ; HL otra vez: la linea corrida de la mascara
	ld de,018d2h		;1582   ; la linea corrida de la mascara
	ld bc,018ceh		;1585   ; la linea corrida del dibujo
	ld a,(011c0h)		;1588   ; los bytes de ancho de la figura
	inc a			;158b   ; los bytes de ancho de la figura + 1
junta_la_linea_corrida:		; Hueco con la mascara y encima el dibujo
	ex af,af'			;158c   ; guarda A en el otro juego
	ld a,(de)			;158d   ; lee la linea corrida de la mascara
	and (hl)			;158e
	ld (hl),a			;158f   ; lo guarda donde apunta HL
	ld a,(bc)			;1590
	or (hl)			;1591
	ld (hl),a			;1592   ; lo guarda donde apunta HL
	inc hl			;1593   ; HL al byte siguiente, para la proxima
	inc de			;1594   ; DE al byte siguiente de la linea corrida de la mascara
	inc bc			;1595   ; BC, uno mas
	ex af,af'			;1596   ; recupera el A guardado
	dec a			;1597
	jp nz,junta_la_linea_corrida		;1598   ; no: hueco con la mascara y encima el dibujo
	pop hl			;159b   ; HL otra vez: la linea de la pantalla
	ld de,0001ch		;159c   ; 28: para sumarlo
	add hl,de			;159f   ; HL + 28: para sumarlo
siguiente_linea_corrida:		; Una linea mas abajo
	ld a,(011c6h)		;15a0   ; la linea de la pantalla
	inc a			;15a3   ; la linea de la pantalla + 1
	ld (011c6h),a		;15a4   ; guarda la linea de la pantalla
	pop bc			;15a7   ; BC otra vez, como en 0x153C
	djnz linea_corrida_cuatro_puntos		;15a8   ; repite desde 0x153C, B vueltas: la linea de la pantalla
	ret			;15aa   ; fin de siguiente_linea_corrida
linea_corrida_fuera:		; Se salta la que no cabe por abajo
	ld a,(011c0h)		;15ab   ; los bytes de ancho de la figura
	ld e,a			;15ae   ; los bytes de ancho de la figura, a E
	ld d,000h		;15af   ; D a cero: solo cuenta E
	ld hl,(018cah)		;15b1   ; el dibujo de la figura
	add hl,de			;15b4   ; el dibujo de la figura + DE
	ld (018cah),hl		;15b5   ; guarda el dibujo de la figura
	ld hl,(018cch)		;15b8   ; la mascara de la figura
	add hl,de			;15bb   ; la mascara de la figura + DE
	ld (018cch),hl		;15bc   ; guarda la mascara de la figura
	pop hl			;15bf   ; saca HL, que se guardo antes de llegar aqui
	jr siguiente_linea_corrida		;15c0   ; una linea mas abajo
figura_en_columna_par:		; Sin correr
	ld a,(011bfh)		;15c2   ; las lineas de la figura
	ld b,a			;15c5   ; las lineas de la figura, a B
	ld a,(011c0h)		;15c6   ; los bytes de ancho de la figura
	ld c,a			;15c9   ; los bytes de ancho de la figura, a C
linea_sin_correr:		; Una linea
	push bc			;15ca   ; guarda BC: hace falta para otra cosa (la linea de la pantalla)
	push hl			;15cb   ; guarda HL: hace falta para otra cosa (la linea de la pantalla)
	ld a,(011c6h)		;15cc   ; la linea de la pantalla
	cp 0c0h		;15cf   ; la linea de la pantalla: 0xC0?
	jr nc,linea_fuera		;15d1   ; no: se la salta
	push hl			;15d3   ; guarda HL: hace falta para otra cosa (la mascara de la figura)
	ld a,c			;15d4
	ex af,af'			;15d5   ; guarda A en el otro juego: la mascara de la figura
	ld de,(018cch)		;15d6   ; la mascara de la figura
hueco_de_la_linea:		; AND con la mascara
	ld a,(de)			;15da   ; lee la mascara de la figura
	and (hl)			;15db
	ld (hl),a			;15dc   ; lo guarda donde apunta HL
	inc hl			;15dd   ; HL al byte siguiente, para la proxima
	inc de			;15de   ; DE al byte siguiente de la mascara de la figura
	dec c			;15df
	jp nz,hueco_de_la_linea		;15e0   ; no: AND con la mascara
	ld (018cch),de		;15e3   ; guarda la mascara de la figura
	ex af,af'			;15e7   ; guarda A en el otro juego: el dibujo de la figura
	ld c,a			;15e8
	pop hl			;15e9   ; HL otra vez: el dibujo de la figura
	ld de,(018cah)		;15ea   ; el dibujo de la figura
dibujo_de_la_linea:		; OR con el dibujo
	ld a,(de)			;15ee   ; lee el dibujo de la figura
	or (hl)			;15ef
	ld (hl),a			;15f0   ; lo guarda donde apunta HL
	inc hl			;15f1   ; HL al byte siguiente, para la proxima
	inc de			;15f2   ; DE al byte siguiente de el dibujo de la figura
	dec c			;15f3
	jp nz,dibujo_de_la_linea		;15f4   ; no: OR con el dibujo
	ld (018cah),de		;15f7   ; guarda el dibujo de la figura
	pop hl			;15fb   ; HL otra vez: la linea de la pantalla
	ld bc,0001ch		;15fc   ; 28: para sumarlo
	add hl,bc			;15ff   ; HL + 28: para sumarlo
siguiente_linea:		; Una linea mas abajo
	ld a,(011c6h)		;1600   ; la linea de la pantalla
	inc a			;1603   ; la linea de la pantalla + 1
	ld (011c6h),a		;1604   ; guarda la linea de la pantalla
	pop bc			;1607   ; BC otra vez, como en 0x15CA
	djnz linea_sin_correr		;1608   ; repite desde 0x15CA, B vueltas: la linea de la pantalla
	ret			;160a   ; fin de siguiente_linea
linea_fuera:		; Se la salta
	ld a,(011c0h)		;160b   ; los bytes de ancho de la figura
	ld e,a			;160e   ; los bytes de ancho de la figura, a E
	ld d,000h		;160f   ; D a cero: solo cuenta E
	ld hl,(018cah)		;1611   ; el dibujo de la figura
	add hl,de			;1614   ; el dibujo de la figura + DE
	ld (018cah),hl		;1615   ; guarda el dibujo de la figura
	ld hl,(018cch)		;1618   ; la mascara de la figura
	add hl,de			;161b   ; la mascara de la figura + DE
	ld (018cch),hl		;161c   ; guarda la mascara de la figura
	pop hl			;161f   ; saca HL, que se guardo antes de llegar aqui
	jr siguiente_linea		;1620   ; una linea mas abajo
figura_del_reves:		; Empieza por la ultima linea del dibujo
	ld a,(011c0h)		;1622   ; los bytes de ancho de la figura
	push hl			;1625   ; guarda HL: hace falta para otra cosa (el dibujo de la figura)
	ld hl,(018cah)		;1626   ; el dibujo de la figura
	ld e,a			;1629   ; los bytes de ancho de la figura, a E
	ld d,000h		;162a   ; D a cero: solo cuenta E
	ld a,(011bfh)		;162c   ; las lineas de la figura
	dec a			;162f   ; las lineas de la figura - 1
figura_del_reves_1:
	add hl,de			;1630   ; el dibujo de la figura + DE
	dec a			;1631   ; las lineas de la figura - 1
	jr nz,figura_del_reves_1		;1632   ; no: atras, a 0x1630: el dibujo de la figura
	ld (018cah),hl		;1634   ; guarda el dibujo de la figura
	ld hl,(018cch)		;1637   ; la mascara de la figura
	ld a,(011bfh)		;163a   ; las lineas de la figura
	dec a			;163d   ; las lineas de la figura - 1
figura_del_reves_2:
	add hl,de			;163e   ; la mascara de la figura + DE
	dec a			;163f   ; las lineas de la figura - 1
	jr nz,figura_del_reves_2		;1640   ; no: atras, a 0x163E: la mascara de la figura
	ld (018cch),hl		;1642   ; guarda la mascara de la figura
	pop hl			;1645   ; HL otra vez: si la linea es impar
	ld a,(011c4h)		;1646   ; si la linea es impar
	and a			;1649   ; es cero? (si la linea es impar)
	jr z,reves_columna_par_o_impar		;164a   ; si: igual que la otra
	ld a,(011c6h)		;164c   ; la linea de la pantalla
	cp 0c0h		;164f   ; la linea de la pantalla: 0xC0?
	jr nc,figura_del_reves_3		;1651   ; no: adelante, a 0x1657: la linea de la pantalla
	ld de,00070h		;1653   ; 112: para sumarlo
	add hl,de			;1656   ; HL + 112: para sumarlo
figura_del_reves_3:
	add a,004h		;1657   ; la linea de la pantalla + 4
	ld (011c6h),a		;1659   ; guarda la linea de la pantalla
reves_columna_par_o_impar:		; Igual que la otra
	ld a,(011c3h)		;165c   ; si la columna es impar
	and a			;165f   ; es cero? (si la columna es impar)
	jp z,reves_en_columna_par		;1660   ; si: sin correr
	ld a,(011bfh)		;1663   ; las lineas de la figura
	ld b,a			;1666   ; las lineas de la figura, a B
	ld a,(011c0h)		;1667   ; los bytes de ancho de la figura
	ld c,a			;166a   ; los bytes de ancho de la figura, a C
linea_del_reves_corrida:		; Medio byte a la derecha
	push bc			;166b   ; guarda BC: el bucle lo gasta
	push hl			;166c   ; guarda HL: el bucle lo gasta
	ld a,(011c6h)		;166d   ; la linea de la pantalla
	cp 0c0h		;1670   ; la linea de la pantalla: 0xC0?
	jr nc,reves_corrida_fuera		;1672   ; no: se la salta
	push hl			;1674   ; guarda HL: el bucle lo gasta
	ld a,c			;1675
	ld hl,(018cch)		;1676   ; la mascara de la figura
	ld de,018d2h		;1679   ; la linea corrida de la mascara
	ld b,000h		;167c
	ldir		;167e   ; copia la mascara de la figura en: la linea corrida de la mascara
	ld (018cch),hl		;1680   ; guarda la mascara de la figura
	ld c,a			;1683
	ld hl,(018cah)		;1684   ; el dibujo de la figura
	ld de,018ceh		;1687   ; la linea corrida del dibujo
	ldir		;168a   ; copia el dibujo de la figura en: la linea corrida del dibujo
	ld c,a			;168c
	ld (018cah),hl		;168d   ; guarda el dibujo de la figura
	push bc			;1690   ; guarda BC: hace falta para otra cosa (el dibujo de la figura)
	ld hl,(018cah)		;1691   ; el dibujo de la figura
	add a,a			;1694   ; dos veces el ancho: vuelve a la linea anterior del dibujo
	ld e,a			;1695
	ld d,b			;1696
	sbc hl,de		;1697   ; el dibujo de la figura - DE
	ld (018cah),hl		;1699   ; guarda el dibujo de la figura
	ld hl,(018cch)		;169c   ; la mascara de la figura
	sbc hl,de		;169f   ; la mascara de la figura - DE
	ld (018cch),hl		;16a1   ; guarda la mascara de la figura
	ld hl,018d2h		;16a4   ; la linea corrida de la mascara
	ld a,0ffh		;16a7
linea_del_reves_corrida_1:
	rrd		;16a9
	inc hl			;16ab   ; HL al byte siguiente de la linea corrida de la mascara
	dec c			;16ac
	jr nz,linea_del_reves_corrida_1		;16ad   ; no: atras, a 0x16A9
	ld (hl),0ffh		;16af   ; 0xFF, en la linea corrida de la mascara
	rrd		;16b1
	pop bc			;16b3   ; BC otra vez: la linea corrida del dibujo
	ld hl,018ceh		;16b4   ; la linea corrida del dibujo
	xor a			;16b7   ; A a cero, y sin acarreo
linea_del_reves_corrida_2:
	rrd		;16b8
	inc hl			;16ba   ; HL al byte siguiente de la linea corrida del dibujo
	dec c			;16bb
	jr nz,linea_del_reves_corrida_2		;16bc   ; no: atras, a 0x16B8
	ld (hl),000h		;16be   ; 0, en la linea corrida del dibujo
	rrd		;16c0
	pop hl			;16c2   ; HL otra vez: la linea corrida de la mascara
	ld de,018d2h		;16c3   ; la linea corrida de la mascara
	ld bc,018ceh		;16c6   ; la linea corrida del dibujo
	ld a,(011c0h)		;16c9   ; los bytes de ancho de la figura
	inc a			;16cc   ; los bytes de ancho de la figura + 1
junta_la_linea_del_reves:		; Mascara y dibujo
	ex af,af'			;16cd   ; guarda A en el otro juego
	ld a,(de)			;16ce   ; lee la linea corrida de la mascara
	and (hl)			;16cf
	ld (hl),a			;16d0   ; lo guarda donde apunta HL
	ld a,(bc)			;16d1
	or (hl)			;16d2
	ld (hl),a			;16d3   ; lo guarda donde apunta HL
	inc hl			;16d4   ; HL al byte siguiente, para la proxima
	inc bc			;16d5   ; BC, uno mas
	inc de			;16d6   ; DE al byte siguiente de la linea corrida de la mascara
	ex af,af'			;16d7   ; recupera el A guardado
	dec a			;16d8
	jr nz,junta_la_linea_del_reves		;16d9   ; no: mascara y dibujo
	pop hl			;16db   ; HL otra vez: la linea de la pantalla
	ld de,0001ch		;16dc   ; 28: para sumarlo
	add hl,de			;16df   ; HL + 28: para sumarlo
siguiente_del_reves_corrida:		; Una linea mas
	ld a,(011c6h)		;16e0   ; la linea de la pantalla
	inc a			;16e3   ; la linea de la pantalla + 1
	ld (011c6h),a		;16e4   ; guarda la linea de la pantalla
	pop bc			;16e7   ; BC otra vez, como en 0x166B
	djnz linea_del_reves_corrida		;16e8   ; repite desde 0x166B, B vueltas: la linea de la pantalla
	ret			;16ea   ; fin de siguiente_del_reves_corrida
reves_corrida_fuera:		; Se la salta
	ld a,(011c0h)		;16eb   ; los bytes de ancho de la figura
	ld e,a			;16ee   ; los bytes de ancho de la figura, a E
	ld d,000h		;16ef
	ld hl,(018cah)		;16f1   ; el dibujo de la figura
	sbc hl,de		;16f4   ; el dibujo de la figura - DE
	ld (018cah),hl		;16f6   ; guarda el dibujo de la figura
	ld hl,(018cch)		;16f9   ; la mascara de la figura
	sbc hl,de		;16fc   ; la mascara de la figura - DE
	ld (018cch),hl		;16fe   ; guarda la mascara de la figura
	pop hl			;1701   ; saca HL, que se guardo antes de llegar aqui
	jr siguiente_del_reves_corrida		;1702   ; una linea mas
reves_en_columna_par:		; Sin correr
	ld a,(011bfh)		;1704   ; las lineas de la figura
	ld b,a			;1707   ; las lineas de la figura, a B
	ld a,(011c0h)		;1708   ; los bytes de ancho de la figura
	ld c,a			;170b   ; los bytes de ancho de la figura, a C
linea_del_reves:		; Una linea
	push bc			;170c   ; guarda BC: hace falta para otra cosa (la linea de la pantalla)
	push hl			;170d   ; guarda HL: hace falta para otra cosa (la linea de la pantalla)
	ld a,(011c6h)		;170e   ; la linea de la pantalla
	cp 0c0h		;1711   ; la linea de la pantalla: 0xC0?
	jr nc,reves_fuera		;1713   ; no: se la salta
	push hl			;1715   ; guarda HL: hace falta para otra cosa (la mascara de la figura)
	ld a,c			;1716
	ex af,af'			;1717   ; guarda A en el otro juego: la mascara de la figura
	ld de,(018cch)		;1718   ; la mascara de la figura
hueco_del_reves:		; AND con la mascara
	ld a,(de)			;171c   ; lee la mascara de la figura
	and (hl)			;171d
	ld (hl),a			;171e   ; lo guarda donde apunta HL
	inc hl			;171f   ; HL al byte siguiente, para la proxima
	inc de			;1720   ; DE al byte siguiente de la mascara de la figura
	dec c			;1721
	jp nz,hueco_del_reves		;1722   ; no: AND con la mascara
	ld (018cch),de		;1725   ; guarda la mascara de la figura
	ex af,af'			;1729   ; guarda A en el otro juego: el dibujo de la figura
	ld c,a			;172a
	pop hl			;172b   ; HL otra vez: el dibujo de la figura
	ld de,(018cah)		;172c   ; el dibujo de la figura
dibujo_del_reves:		; OR con el dibujo
	ld a,(de)			;1730   ; lee el dibujo de la figura
	or (hl)			;1731
	ld (hl),a			;1732   ; lo guarda donde apunta HL
	inc hl			;1733   ; HL al byte siguiente, para la proxima
	inc de			;1734   ; DE al byte siguiente de el dibujo de la figura
	dec c			;1735
	jp nz,dibujo_del_reves		;1736   ; no: OR con el dibujo
	pop hl			;1739   ; HL otra vez: los bytes de ancho de la figura
	ld bc,0001ch		;173a   ; 28: para sumarlo
	add hl,bc			;173d   ; HL + 28: para sumarlo
	ld a,(011c0h)		;173e   ; los bytes de ancho de la figura
	add a,a			;1741   ; x 2: los bytes de ancho de la figura
	ld c,a			;1742   ; los bytes de ancho de la + los bytes de ancho de, a C
	ld b,000h		;1743
	ex de,hl			;1745   ; HL pasa a DE, y al reves
	sbc hl,bc		;1746   ; HL - BC
	ld (018cah),hl		;1748   ; guarda el dibujo de la figura
	ld hl,(018cch)		;174b   ; la mascara de la figura
	sbc hl,bc		;174e   ; la mascara de la figura - BC
	ld (018cch),hl		;1750   ; guarda la mascara de la figura
	ex de,hl			;1753   ; HL pasa a DE: la mascara de la figura
siguiente_del_reves:		; Una linea mas
	ld a,(011c6h)		;1754   ; la linea de la pantalla
	inc a			;1757   ; la linea de la pantalla + 1
	ld (011c6h),a		;1758   ; guarda la linea de la pantalla
	pop bc			;175b   ; BC otra vez, como en 0x170C
	djnz linea_del_reves		;175c   ; repite desde 0x170C, B vueltas: la linea de la pantalla
	ret			;175e   ; fin de siguiente_del_reves
reves_fuera:		; Se la salta
	ld a,(011c0h)		;175f   ; los bytes de ancho de la figura
	ld e,a			;1762   ; los bytes de ancho de la figura, a E
	ld d,000h		;1763
	ld hl,(018cah)		;1765   ; el dibujo de la figura
	sbc hl,de		;1768   ; el dibujo de la figura - DE
	ld (018cah),hl		;176a   ; guarda el dibujo de la figura
	ld hl,(018cch)		;176d   ; la mascara de la figura
	sbc hl,de		;1770   ; la mascara de la figura - DE
	ld (018cch),hl		;1772   ; guarda la mascara de la figura
	pop hl			;1775   ; saca HL, que se guardo antes de llegar aqui
	jr siguiente_del_reves		;1776   ; una linea mas
cabe_en_la_pantalla:		; Pasa del campo a la pantalla; si no se ve, no vuelve a quien la pinta
	ld a,(011bah)		;1778   ; la linea de la camara
	ld e,a			;177b   ; la linea de la camara, a E
	ld a,b			;177c
	sub e			;177d   ; A - la linea de la camara
	jr nc,esta_debajo_del_borde		;177e   ; no: dentro de las 24 filas
	ld e,a			;1780
	add a,003h		;1781   ; A + 3
	jr nc,figura_fuera		;1783   ; no: quita la direccion de vuelta
	ld a,e			;1785
	sla a		;1786   ; A: x 2
	sla a		;1788   ; A: x 2
	sla a		;178a   ; A: x 2
	ld (011c6h),a		;178c   ; guarda la linea de la pantalla
	ld b,000h		;178f
	jr cabe_en_las_columnas		;1791   ; lo mismo con las columnas
esta_debajo_del_borde:		; Dentro de las 24 filas
	cp 018h		;1793   ; 0x18?
	jr nc,figura_fuera		;1795   ; no: quita la direccion de vuelta
	ld b,a			;1797
	sla a		;1798   ; A: x 2
	sla a		;179a   ; A: x 2
	sla a		;179c   ; A: x 2
	ld (011c6h),a		;179e   ; guarda la linea de la pantalla
cabe_en_las_columnas:		; Lo mismo con las columnas
	xor a			;17a1   ; A a cero, para lo que se sale por la izquierda
	ld (011c7h),a		;17a2   ; guarda lo que se sale por la izquierda
	ld a,(011b9h)		;17a5   ; la columna de la camara
	ld e,a			;17a8   ; la columna de la camara, a E
	ld a,c			;17a9
	sub e			;17aa   ; A - la columna de la camara
	jr nc,columna_dentro		;17ab   ; no: de 0 a 23
	ld (011c7h),a		;17ad   ; guarda lo que se sale por la izquierda
	ld e,a			;17b0
	ld a,(011c0h)		;17b1   ; los bytes de ancho de la figura
	add a,e			;17b4   ; los bytes de ancho de la figura + E
	jr nc,figura_fuera		;17b5   ; no: quita la direccion de vuelta
	ld c,000h		;17b7
	ret			;17b9   ; fin de cabe_en_las_columnas
columna_dentro:		; De 0 a 23
	cp 018h		;17ba   ; 0x18?
	jr nc,figura_fuera		;17bc   ; no: quita la direccion de vuelta
	ld c,a			;17be
	ret			;17bf   ; fin de columna_dentro
figura_fuera:		; Quita la direccion de vuelta: no hay nada que pintar
	pop af			;17c0   ; saca A y banderas, que se guardo antes de llegar aqui
	ret			;17c1   ; fin de figura_fuera
donde_cae_el_sprite:		; Lo mismo para un sprite, con precision de dos puntos; con acarreo, no se ve
	push bc			;17c2   ; guarda BC: hace falta para otra cosa
	exx			;17c3   ; cambia al otro juego de registros
	pop bc			;17c4   ; BC otra vez, como en 0x17C2
	exx			;17c5   ; vuelve a los de antes: la linea de la camara
	srl b		;17c6   ; B: entre 2
	srl c		;17c8   ; C: entre 2
	and a			;17ca   ; mira si A es cero
	ld a,(011bah)		;17cb   ; la linea de la camara
	ld e,a			;17ce   ; la linea de la camara, a E
	ld a,b			;17cf
	sub e			;17d0   ; A - la linea de la camara
	jr nc,donde_cae_el_sprite_1		;17d1   ; no: adelante, a 0x17E5
	ld e,a			;17d3
	add a,003h		;17d4   ; A + 3
	jr nc,sprite_fuera		;17d6   ; no: con acarreo
	ld b,e			;17d8
	ld a,e			;17d9
	sla a		;17da   ; A: x 2
	sla a		;17dc   ; A: x 2
	sla a		;17de   ; A: x 2
	ld (011c6h),a		;17e0   ; guarda la linea de la pantalla
	jr donde_cae_el_sprite_2		;17e3   ; adelante, a 0x17F3: lo que se sale por la izquierda
donde_cae_el_sprite_1:
	cp 018h		;17e5   ; 0x18?
	jr nc,sprite_fuera		;17e7   ; no: con acarreo
	ld b,a			;17e9
	sla a		;17ea   ; A: x 2
	sla a		;17ec   ; A: x 2
	sla a		;17ee   ; A: x 2
	ld (011c6h),a		;17f0   ; guarda la linea de la pantalla
donde_cae_el_sprite_2:
	xor a			;17f3   ; A a cero, para lo que se sale por la izquierda
	ld (011c7h),a		;17f4   ; guarda lo que se sale por la izquierda
	ld a,(011b9h)		;17f7   ; la columna de la camara
	ld e,a			;17fa   ; la columna de la camara, a E
	ld a,c			;17fb
	sub e			;17fc   ; A - la columna de la camara
	jr nc,donde_cae_el_sprite_3		;17fd   ; no: adelante, a 0x180B: la fila en casillas, por 8
	ld (011c7h),a		;17ff   ; guarda lo que se sale por la izquierda
	ld c,a			;1802
	ld e,a			;1803
	ld a,003h		;1804
	add a,e			;1806
	jr nc,sprite_fuera		;1807   ; no: con acarreo
	jr donde_cae_el_sprite_4		;1809   ; adelante, a 0x1810: la fila en casillas, por 8
donde_cae_el_sprite_3:
	cp 018h		;180b   ; 0x18?
	jr nc,sprite_fuera		;180d   ; no: con acarreo
	ld c,a			;180f
donde_cae_el_sprite_4:
	ld a,b			;1810
	add a,a			;1811   ; la fila en casillas, por 8
	exx			;1812   ; cambia al otro juego de registros: con el bit que faltaba
	rrc b		;1813   ; B: gira a la derecha
	adc a,a			;1815
	exx			;1816   ; vuelve a los de antes: con el bit que faltaba
	add a,a			;1817   ; con el bit que faltaba, dos puntos de precision
	dec a			;1818
	ld b,a			;1819
	ld a,c			;181a
	cp 017h		;181b   ; 0x17?
	jr nc,sprite_fuera		;181d   ; no: con acarreo
	add a,a			;181f   ; la columna en casillas, por 8
	exx			;1820   ; cambia al otro juego de registros: con el bit que faltaba
	rrc c		;1821   ; C: gira a la derecha
	exx			;1823   ; vuelve a los de antes: con el bit que faltaba
	adc a,a			;1824
	add a,a			;1825   ; con el bit que faltaba, dos puntos de precision
	add a,006h		;1826   ; A + 6
	ld c,a			;1828
	xor a			;1829   ; A a cero y Z
	ret			;182a   ; sale con A a cero y Z de donde_cae_el_sprite
sprite_fuera:		; Con acarreo
	scf			;182b   ; acarreo: sprite_fuera dice que no
	ret			;182c   ; sale con acarreo de sprite_fuera
dibujo_y_mascara:		; De la figura A saca su dibujo, su mascara y sus medidas
	ex af,af'			;182d   ; guarda A en el otro juego: si juegan dos
	ld l,a			;182e
	ld a,(09776h)		;182f   ; si juegan dos
	and a			;1832   ; es cero? (si juegan dos)
	jr nz,camisa_de_siempre		;1833   ; no: la que le toca
	ld a,(09777h)		;1835   ; de que color juega el que va solo
	and a			;1838   ; es cero? (de que color juega el que va solo)
	jr z,camisa_de_siempre		;1839   ; si: la que le toca
	ld a,l			;183b
	and a			;183c   ; mira si A es cero
	jr z,camisa_de_siempre		;183d   ; si: la que le toca
	cp 003h		;183f   ; 3?
	jr c,camisa_cambiada		;1841   ; si: la del otro equipo
	cp 005h		;1843   ; 5?
	jr c,camisa_de_siempre		;1845   ; si: la que le toca
	cp 007h		;1847   ; 7?
	jr nc,camisa_de_siempre		;1849   ; no: la que le toca
	sub 004h		;184b   ; A - 4
	jr elige_la_tabla		;184d   ; las primeras 42 son de jugador y van en otra tabla
camisa_cambiada:		; La del otro equipo
	add a,004h		;184f   ; A + 4
	jr elige_la_tabla		;1851   ; las primeras 42 son de jugador y van en otra tabla
camisa_de_siempre:		; La que le toca
	ld a,l			;1853
elige_la_tabla:		; Las primeras 42 son de jugador y van en otra tabla
	ex af,af'			;1854   ; guarda A en el otro juego
	res 7,a		;1855   ; quita el bit 7 de A
	cp 02ah		;1857   ; 0x2A?
	jr c,figura_de_un_jugador		;1859   ; si: tres bytes por veinticuatro lineas, y dibujo segun el equipo
	ld hl,01a26h		;185b   ; 32 figuras
	sub 02ah		;185e   ; A - 0x2A
	add a,a			;1860   ; cada figura son seis bytes: por 2
	ld e,a			;1861
	add a,a			;1862   ; y por 4, que con lo anterior hacen seis
	add a,e			;1863
	ld e,a			;1864
	ld d,000h		;1865   ; D a cero: solo cuenta E
	add hl,de			;1867   ; 32 figuras + DE
	ld de,00004h		;1868   ; 4: para sumarlo
	add hl,de			;186b   ; 32 figuras + 4: para sumarlo
	ld d,(hl)			;186c   ; D, de 32 figuras
	inc hl			;186d   ; HL al byte siguiente de 32 figuras
	ld e,(hl)			;186e   ; E, de 32 figuras
	ld bc,0fffbh		;186f   ; HL vuelve atras, a las direcciones
	add hl,bc			;1872   ; al principio de su linea de la tabla
lee_dibujo_y_mascara:		; Las dos direcciones
	ld c,(hl)			;1873   ; C, byte bajo de 32 figuras
	inc hl			;1874   ; HL al byte siguiente de 32 figuras
	ld b,(hl)			;1875   ; B, byte alto de 32 figuras
	inc hl			;1876   ; HL al byte siguiente de 32 figuras
	push hl			;1877   ; guarda HL: hace falta para otra cosa
	exx			;1878   ; cambia al otro juego de registros
	pop hl			;1879   ; HL otra vez, como en 0x1877
	ld a,(hl)			;187a   ; lee el byte que toca
	inc hl			;187b   ; HL al byte siguiente, que es el que toca
	ld h,(hl)			;187c
	ld l,a			;187d
	exx			;187e   ; vuelve a los de antes
	ld h,b			;187f
	ld l,c			;1880
	ret			;1881   ; fin de lee_dibujo_y_mascara
figura_de_un_jugador:		; Tres bytes por veinticuatro lineas, y dibujo segun el equipo
	ld l,a			;1882
	ld h,000h		;1883   ; H a cero, para multiplicar solo L
	add hl,hl			;1885   ; HL x 2, y quedan 2
	add hl,hl			;1886   ; HL x 2, y quedan 1
	add hl,hl			;1887   ; HL x 2, y ya esta
	ld de,018d6h		;1888   ; 42 figuras
	add hl,de			;188b   ; HL + 42 figuras
	ex af,af'			;188c   ; guarda A en el otro juego
	cp 005h		;188d   ; 5?
	jr c,figura_de_24_por_24		;188f   ; si: siempre ese tamanio
	ld de,00004h		;1891   ; 4: para sumarlo
	add hl,de			;1894   ; 42 figuras + 4: para sumarlo
figura_de_24_por_24:		; Siempre ese tamanio
	ld d,018h		;1895
	ld e,003h		;1897
	jr lee_dibujo_y_mascara		;1899   ; las dos direcciones
donde_se_pinta:		; Direccion en la copia de la pantalla
	sla b		;189b   ; B: x 2
	sla b		;189d   ; B: x 2
	sla b		;189f   ; B: x 2
	ld l,b			;18a1
	ld h,000h		;18a2   ; H a cero, para multiplicar solo L
	add hl,hl			;18a4   ; HL x 2, y ya esta
	ld e,l			;18a5
	ld d,h			;18a6   ; H a cero, para multiplicar solo L, a D
	add hl,hl			;18a7   ; HL x 2, y ya esta
	add hl,de			;18a8   ; HL + DE
	add hl,hl			;18a9   ; HL x 2, y ya esta
	add hl,de			;18aa   ; HL + DE
	add hl,hl			;18ab   ; HL x 2, y ya esta
	ld b,000h		;18ac   ; B a cero: solo cuenta C
	add hl,bc			;18ae   ; HL + BC
	ld bc,0e500h		;18af   ; la copia de la pantalla
	add hl,bc			;18b2   ; HL + la copia de la pantalla
	ld a,(011b9h)		;18b3   ; la columna de la camara
	and 003h		;18b6   ; la columna de la camara: solo los bits de 3
	ld c,a			;18b8   ; la columna de la camara, a C
	ld b,000h		;18b9   ; B a cero: solo cuenta C
	add hl,bc			;18bb   ; la copia de la pantalla + BC
	push af			;18bc   ; guarda A y banderas: hace falta para otra cosa (lo que se sale por la izquierda)
	ld a,(011c7h)		;18bd   ; lo que se sale por la izquierda
	neg		;18c0   ; lo que se sale por la izquierda, con el signo cambiado
	ld c,a			;18c2   ; lo que se sale por la izquierda, a C
	xor a			;18c3   ; A a cero, y sin acarreo
	ld b,a			;18c4
	xor a			;18c5   ; A a cero, y sin acarreo
	sbc hl,bc		;18c6   ; la copia de la pantalla - BC
	pop af			;18c8   ; A y banderas otra vez, como en 0x18BC
	ret			;18c9   ; fin de donde_se_pinta

; ----------------------------------------------------------------------
; DATOS linea_corrida: Dibujo y mascara de una linea, para correrla medio byte
;   0x18ca..0x18d6  (12 bytes)
DATA_linea_corrida:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,08ah,03fh,042h	; 18ca  ..........?B

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_jugadores: 42 figuras: dibujo y mascara de cada equipo
;   0x18d6..0x1a26  (336 bytes)
DATA_dibujos_de_los_jugadores:
	defb 082h,03fh,03ah,03fh,0cah,03fh,03ah,03fh,05ah,040h,012h,040h,0a2h,040h,012h,040h	; 18d6  .?:?.?:?Z@.@.@.@
	defb 032h,041h,0eah,040h,07ah,041h,0eah,040h,00ah,042h,0c2h,041h,052h,042h,0c2h,041h	; 18e6  2A.@zA.@.B.ARB.A
	defb 0e2h,042h,09ah,042h,02ah,043h,09ah,042h,0bah,043h,072h,043h,002h,044h,072h,043h	; 18f6  .B.B*C.B.CrC.DrC
	defb 092h,044h,04ah,044h,0dah,044h,04ah,044h,06ah,045h,022h,045h,0b2h,045h,022h,045h	; 1906  .DJD.DJDjE"E.E"E
	defb 042h,046h,0fah,045h,08ah,046h,0fah,045h,01ah,047h,0d2h,046h,062h,047h,0d2h,046h	; 1916  BF.E.F.E.G.FbG.F
	defb 0f2h,047h,0aah,047h,03ah,048h,0aah,047h,0cah,048h,082h,048h,012h,049h,082h,048h	; 1926  .G.G:H.G.H.H.I.H
	defb 0a2h,049h,05ah,049h,0eah,049h,05ah,049h,07ah,04ah,032h,04ah,0c2h,04ah,032h,04ah	; 1936  .IZI.IZIzJ2J.J2J
	defb 052h,04bh,00ah,04bh,09ah,04bh,00ah,04bh,02ah,04ch,0e2h,04bh,072h,04ch,0e2h,04bh	; 1946  RK.K.K.K*L.KrL.K
	defb 002h,04dh,0bah,04ch,04ah,04dh,0bah,04ch,0dah,04dh,092h,04dh,022h,04eh,092h,04dh	; 1956  .M.LJM.L.M.M"N.M
	defb 0b2h,04eh,06ah,04eh,0fah,04eh,06ah,04eh,08ah,04fh,042h,04fh,0d2h,04fh,042h,04fh	; 1966  .NjN.NjN.OBO.OBO
	defb 062h,050h,01ah,050h,0aah,050h,01ah,050h,03ah,051h,0f2h,050h,082h,051h,0f2h,050h	; 1976  bP.P.P.P:Q.P.Q.P
	defb 012h,052h,0cah,051h,05ah,052h,0cah,051h,0eah,052h,0a2h,052h,032h,053h,0a2h,052h	; 1986  .R.QZR.Q.R.R2S.R
	defb 0c2h,053h,07ah,053h,00ah,054h,07ah,053h,09ah,054h,052h,054h,0e2h,054h,052h,054h	; 1996  .SzS.TzS.TRT.TRT
	defb 072h,055h,02ah,055h,0bah,055h,02ah,055h,04ah,056h,002h,056h,092h,056h,002h,056h	; 19a6  rU*U.U*UJV.V.V.V
	defb 022h,057h,0dah,056h,06ah,057h,0dah,056h,0fah,057h,0b2h,057h,042h,058h,0b2h,057h	; 19b6  "W.VjW.V.W.WBX.W
	defb 0d2h,058h,08ah,058h,01ah,059h,08ah,058h,0aah,059h,062h,059h,0f2h,059h,062h,059h	; 19c6  .X.X.Y.X.YbY.YbY
	defb 082h,05ah,03ah,05ah,0cah,05ah,03ah,05ah,012h,05bh,03ah,03fh,05ah,05bh,03ah,03fh	; 19d6  .Z:Z.Z:Z.[:?Z[:?
	defb 0a2h,05bh,012h,040h,0eah,05bh,012h,040h,032h,05ch,0eah,040h,07ah,05ch,0eah,040h	; 19e6  .[.@.[.@2\.@z\.@
	defb 0c2h,05ch,0c2h,041h,00ah,05dh,0c2h,041h,052h,05dh,09ah,042h,09ah,05dh,09ah,042h	; 19f6  .\.A.].AR].B.].B
	defb 0e2h,05dh,072h,043h,02ah,05eh,072h,043h,072h,05eh,04ah,044h,0bah,05eh,04ah,044h	; 1a06  .]rC*^rCr^JD.^JD
	defb 002h,05fh,022h,045h,04ah,05fh,022h,045h,092h,05fh,0fah,045h,0dah,05fh,0fah,045h	; 1a16  ._"EJ_"E._.E._.E

; ----------------------------------------------------------------------
; DATOS otras_figuras: 32 figuras: dibujo, mascara, lineas y bytes; tres estan
;   vacias
;   0x1a26..0x1ae6  (192 bytes)
DATA_otras_figuras:
	defb 0d2h,064h,0a2h,064h,010h,003h,002h,065h,0a2h,064h,010h,003h,032h,065h,0a2h,064h	; 1a26  .d.d...e.d..2e.d
	defb 010h,003h,092h,065h,062h,065h,010h,003h,0c2h,065h,062h,065h,010h,003h,0f2h,065h	; 1a36  ...ebe...ebe...e
	defb 062h,065h,010h,003h,052h,066h,022h,066h,010h,003h,082h,066h,022h,066h,010h,003h	; 1a46  be..Rf"f...f"f..
	defb 0b2h,066h,022h,066h,010h,003h,012h,067h,0e2h,066h,010h,003h,042h,067h,0e2h,066h	; 1a56  .f"f...g.f..Bg.f
	defb 010h,003h,072h,067h,0e2h,066h,010h,003h,000h,000h,000h,000h,000h,000h,000h,000h	; 1a66  ..rg.f..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0d2h,067h,0a2h,067h,010h,003h	; 1a76  ...........g.g..
	defb 032h,068h,002h,068h,010h,003h,092h,068h,062h,068h,010h,003h,0f2h,068h,0c2h,068h	; 1a86  2h.h...hbh...h.h
	defb 010h,003h,0cah,069h,06ah,069h,020h,003h,052h,069h,022h,069h,008h,003h,03ah,069h	; 1a96  ...iji .Ri"i..:i
	defb 022h,069h,008h,003h,022h,060h,0c2h,041h,018h,003h,06ah,060h,09ah,042h,018h,003h	; 1aa6  "i.."`.A..j`.B..
	defb 0b2h,060h,072h,043h,018h,003h,042h,061h,0fah,060h,018h,003h,0d2h,061h,08ah,061h	; 1ab6  .`rC..Ba.`...a.a
	defb 018h,003h,01ah,062h,08ah,061h,018h,003h,0aah,062h,062h,062h,018h,003h,03ah,063h	; 1ac6  ...b.a...bbb..:c
	defb 0f2h,062h,018h,003h,0cah,063h,082h,063h,018h,003h,05ah,064h,012h,064h,018h,003h	; 1ad6  .b...c.c..Zd.d..

; ----------------------------------------------------------------------
; DATOS colores_del_marcador: Cinco pasos de 64 bytes, de encendido a apagado
;   0x1ae6..0x1c26  (320 bytes)
DATA_colores_del_marcador:
	defb 0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h,0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h	; 1ae6  ................
	defb 0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h,0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h	; 1af6  ................
	defb 0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h,0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h	; 1b06  ................
	defb 0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h,0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h	; 1b16  ................
	defb 0a1h,0a1h,091h,091h,081h,081h,061h,061h,0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h	; 1b26  ......aa........
	defb 0a1h,0a1h,091h,091h,081h,081h,061h,061h,0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h	; 1b36  ......aa........
	defb 0a1h,0a1h,091h,091h,081h,081h,061h,061h,0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h	; 1b46  ......aa........
	defb 0a1h,0a1h,091h,091h,081h,081h,061h,061h,0a1h,0a1h,0a1h,0a1h,091h,091h,081h,081h	; 1b56  ......aa........
	defb 0a1h,0a1h,081h,081h,061h,061h,061h,061h,0a1h,0a1h,091h,091h,081h,081h,061h,061h	; 1b66  ....aaaa......aa
	defb 0a1h,0a1h,081h,081h,061h,061h,061h,061h,0a1h,0a1h,091h,091h,081h,081h,061h,061h	; 1b76  ....aaaa......aa
	defb 0a1h,0a1h,081h,081h,061h,061h,061h,061h,0a1h,0a1h,091h,091h,081h,081h,061h,061h	; 1b86  ....aaaa......aa
	defb 0a1h,0a1h,081h,081h,061h,061h,061h,061h,0a1h,0a1h,091h,091h,081h,081h,061h,061h	; 1b96  ....aaaa......aa
	defb 0a1h,0a1h,061h,061h,061h,061h,061h,061h,0a1h,0a1h,081h,081h,061h,061h,061h,061h	; 1ba6  ..aaaaaa....aaaa
	defb 0a1h,0a1h,061h,061h,061h,061h,061h,061h,0a1h,0a1h,081h,081h,061h,061h,061h,061h	; 1bb6  ..aaaaaa....aaaa
	defb 0a1h,0a1h,061h,061h,061h,061h,061h,061h,0a1h,0a1h,081h,081h,061h,061h,061h,061h	; 1bc6  ..aaaaaa....aaaa
	defb 0a1h,0a1h,061h,061h,061h,061h,061h,061h,0a1h,0a1h,081h,081h,061h,061h,061h,061h	; 1bd6  ..aaaaaa....aaaa
	defb 0a1h,0a1h,061h,061h,061h,061h,061h,061h,0a1h,0a1h,061h,061h,061h,061h,061h,061h	; 1be6  ..aaaaaa..aaaaaa
	defb 0a1h,0a1h,061h,061h,061h,061h,061h,061h,0a1h,0a1h,061h,061h,061h,061h,061h,061h	; 1bf6  ..aaaaaa..aaaaaa
	defb 0a1h,0a1h,061h,061h,061h,061h,061h,061h,0a1h,0a1h,061h,061h,061h,061h,061h,061h	; 1c06  ..aaaaaa..aaaaaa
	defb 0a1h,0a1h,061h,061h,061h,061h,061h,061h,0a1h,0a1h,061h,061h,061h,061h,061h,061h	; 1c16  ..aaaaaa..aaaaaa

; ----------------------------------------------------------------------
; DATOS colores_de_las_flechas_azules: Del menu
;   0x1c26..0x1c46  (32 bytes)
DATA_colores_de_las_flechas_azules:
	defb 071h,071h,071h,071h,071h,071h,051h,051h,051h,071h,071h,0f1h,0f1h,051h,071h,071h	; 1c26  qqqqqqQQQqq..Qqq
	defb 071h,071h,071h,0f1h,0f1h,071h,071h,051h,051h,051h,071h,071h,071h,071h,071h,071h	; 1c36  qqq..qqQQQqqqqqq

; ----------------------------------------------------------------------
; DATOS colores_de_las_flechas_rojas: Del menu
;   0x1c46..0x1c66  (32 bytes)
DATA_colores_de_las_flechas_rojas:
	defb 091h,091h,091h,091h,091h,091h,061h,061h,061h,081h,081h,091h,091h,091h,091h,091h	; 1c46  ......aaa.......
	defb 091h,091h,091h,091h,091h,081h,081h,061h,061h,061h,091h,091h,091h,091h,091h,091h	; 1c56  .......aaa......

; ----------------------------------------------------------------------
; DATOS puntos_de_la_flecha: Del menu
;   0x1c66..0x1c76  (16 bytes)
DATA_puntos_de_la_flecha:
	defb 000h,000h,080h,001h,0c0h,003h,0e0h,007h,0e0h,007h,0e0h,007h,03fh,0ffh,0ffh,0ffh	; 1c66  ............?...

; ----------------------------------------------------------------------
; DATOS luz_azul: Colores de la luz del primer equipo
;   0x1c76..0x1c86  (16 bytes)
DATA_luz_azul:
	defb 0f1h,051h,0ffh,05fh,0ffh,05fh,0f7h,057h,0f7h,057h,0f7h,057h,05fh,057h,05fh,057h	; 1c76  .Q._._.W.W.W_W_W

; ----------------------------------------------------------------------
; DATOS luz_roja: Colores de la luz del segundo equipo
;   0x1c86..0x1c96  (16 bytes)
DATA_luz_roja:
	defb 061h,061h,099h,069h,099h,069h,098h,068h,098h,068h,098h,068h,069h,06ah,069h,06ah	; 1c86  aa.i.i.h.h.hijij

; ----------------------------------------------------------------------
; DATOS marcha_del_partido: Espera, sentido del balon, quien lo lleva, goles
;   0x1c96..0x1cb2  (28 bytes)
DATA_marcha_del_partido:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ach,01dh,0bfh,01eh,000h,0ffh,000h,000h	; 1c96  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ca6  ............

; ----------------------------------------------------------------------
; DATOS ficha_de_la_sombra: 25 bytes
;   0x1cb2..0x1ccb  (25 bytes)
DATA_ficha_de_la_sombra:
	defb 000h,00eh,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1cb2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1cc2  .........

; ----------------------------------------------------------------------
; DATOS primer_equipo: Once fichas de 25 bytes
;   0x1ccb..0x1dde  (275 bytes)
DATA_primer_equipo:
	defb 001h,001h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ccb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,002h,002h,002h,000h,000h,000h	; 1cdb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ceb  ................
	defb 000h,000h,002h,003h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1cfb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,004h,002h,002h,000h	; 1d0b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1d1b  ................
	defb 000h,000h,000h,000h,002h,005h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h	; 1d2b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,005h,002h	; 1d3b  ................
	defb 002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1d4b  ................
	defb 000h,000h,000h,000h,000h,000h,002h,006h,002h,002h,000h,000h,000h,000h,000h,000h	; 1d5b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h	; 1d6b  ................
	defb 007h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1d7b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,002h,008h,002h,002h,000h,000h,000h,000h	; 1d8b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1d9b  ................
	defb 000h,002h,009h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1dab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,00ah,002h,002h,000h,000h	; 1dbb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1dcb  ................
	defb 000h,000h,000h	; 1ddb

; ----------------------------------------------------------------------
; DATOS segundo_equipo: Once fichas de 25 bytes
;   0x1dde..0x1ef1  (275 bytes)
DATA_segundo_equipo:
	defb 005h,081h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1dde  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,082h,002h,002h,000h,000h,000h	; 1dee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1dfe  ................
	defb 000h,000h,006h,083h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1e0e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,084h,002h,002h,000h	; 1e1e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1e2e  ................
	defb 000h,000h,000h,000h,006h,085h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h	; 1e3e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,085h,002h	; 1e4e  ................
	defb 002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1e5e  ................
	defb 000h,000h,000h,000h,000h,000h,006h,086h,002h,002h,000h,000h,000h,000h,000h,000h	; 1e6e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h	; 1e7e  ................
	defb 087h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1e8e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,006h,088h,002h,002h,000h,000h,000h,000h	; 1e9e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1eae  ................
	defb 000h,006h,089h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ebe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,08ah,002h,002h,000h,000h	; 1ece  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ede  ................
	defb 000h,000h,000h	; 1eee

; ----------------------------------------------------------------------
; DATOS ficha_de_un_linea: 25 bytes
;   0x1ef1..0x1f0a  (25 bytes)
DATA_ficha_de_un_linea:
	defb 000h,00bh,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1ef1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1f01  .........

; ----------------------------------------------------------------------
; DATOS ficha_del_otro_linea: 25 bytes
;   0x1f0a..0x1f23  (25 bytes)
DATA_ficha_del_otro_linea:
	defb 000h,00ch,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1f0a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1f1a  .........

; ----------------------------------------------------------------------
; DATOS ficha_del_arbitro: 25 bytes
;   0x1f23..0x1f3c  (25 bytes)
DATA_ficha_del_arbitro:
	defb 003h,00dh,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1f23  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1f33  .........

; ----------------------------------------------------------------------
; DATOS ficha_del_balon: Solo usa los primeros bytes
;   0x1f3c..0x1f4f  (19 bytes)
DATA_ficha_del_balon:
	defb 000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1f3c  ................
	defb 000h,000h,000h	; 1f4c

; ----------------------------------------------------------------------
; DATOS lado_de_cada_rumbo: 16 rumbos
;   0x1f4f..0x1f5f  (16 bytes)
DATA_lado_de_cada_rumbo:
	defb 000h,001h,002h,001h,003h,003h,003h,003h,004h,004h,004h,004h,004h,001h,002h,000h	; 1f4f  ................

; ----------------------------------------------------------------------
; DATOS chute_de_cada_rumbo: Que trayectoria toca
;   0x1f5f..0x1f6f  (16 bytes)
DATA_chute_de_cada_rumbo:
	defb 000h,001h,003h,000h,002h,005h,006h,002h,004h,008h,007h,004h,000h,001h,003h,000h	; 1f5f  ................

; ----------------------------------------------------------------------
; DATOS listas_de_rumbos_sin_uso: Nueve direcciones y nueve listas de tres
;   rumbos; no se ha visto quien las lea
;   0x1f6f..0x1fa5  (54 bytes)
DATA_listas_de_rumbos_sin_uso:
	defb 0a1h,01fh,081h,01fh,08dh,01fh,085h,01fh,089h,01fh,091h,01fh,095h,01fh,099h,01fh	; 1f6f  ................
	defb 09dh,01fh,002h,002h,006h,0ffh,001h,001h,009h,0ffh,004h,004h,005h,0ffh,008h,008h	; 1f7f  ................
	defb 00ah,0ffh,002h,002h,00ah,0ffh,009h,009h,008h,0ffh,005h,005h,004h,0ffh,006h,006h	; 1f8f  ................
	defb 002h,0ffh,000h,000h,008h,0ffh	; 1f9f

; ----------------------------------------------------------------------
; DATOS carreras: Cuatro tablas de cuatro: arriba, abajo, casi quieto y quieto
;   0x1fa5..0x1fc5  (32 bytes)
DATA_carreras:
	defb 0c5h,01fh,0ceh,01fh,0d3h,01fh,0c5h,01fh,0d8h,01fh,0e1h,01fh,0e6h,01fh,0d8h,01fh	; 1fa5  ................
	defb 0ebh,01fh,0f0h,01fh,0ebh,01fh,0ebh,01fh,0f4h,01fh,0f4h,01fh,0f4h,01fh,0f4h,01fh	; 1fb5  ................

; ----------------------------------------------------------------------
; DATOS rumbos_de_las_carreras: Hasta un 255
;   0x1fc5..0x1ff6  (49 bytes)
DATA_rumbos_de_las_carreras:
	defb 008h,008h,008h,008h,008h,008h,008h,008h,0ffh,009h,009h,009h,009h,0ffh,00ah,00ah	; 1fc5  ................
	defb 00ah,00ah,0ffh,004h,004h,004h,004h,004h,004h,004h,004h,0ffh,005h,005h,005h,005h	; 1fd5  ................
	defb 0ffh,006h,006h,006h,006h,0ffh,000h,000h,000h,000h,0ffh,008h,008h,008h,0ffh,000h	; 1fe5  ................
	defb 0ffh	; 1ff5

; ----------------------------------------------------------------------
; DATOS trayectorias_del_chute: Espejos y direccion, para nueve chutes
;   0x1ff6..0x2011  (27 bytes)
DATA_trayectorias_del_chute:
	defb 000h,08fh,020h,000h,011h,020h,002h,019h,021h,001h,011h,020h,000h,019h,021h,002h	; 1ff6  .. .. ..!.. ..!.
	defb 095h,020h,003h,095h,020h,001h,095h,020h,000h,095h,020h	; 2006  . .. .. .. 

; ----------------------------------------------------------------------
; DATOS trayectoria_de_lado: 22 pasos de seis bytes: balon y sombra
;   0x2011..0x2095  (132 bytes)
DATA_trayectoria_de_lado:
	defb 004h,000h,02eh,002h,002h,03ah,004h,000h,02fh,003h,003h,03ah,004h,000h,02dh,004h	; 2011  .....:../..:..-.
	defb 004h,03ah,004h,000h,02eh,005h,005h,03ah,003h,000h,02fh,005h,006h,03ah,003h,000h	; 2021  .:.....:../..:..
	defb 030h,006h,006h,03bh,003h,000h,031h,006h,006h,03bh,003h,000h,032h,006h,006h,03bh	; 2031  0..;..1..;..2..;
	defb 003h,000h,030h,006h,006h,03bh,002h,000h,031h,005h,005h,03bh,002h,000h,02fh,005h	; 2041  ..0..;..1..;../.
	defb 005h,03ah,002h,000h,02dh,004h,004h,03ah,002h,000h,02eh,003h,003h,03ah,002h,000h	; 2051  .:..-..:.....:..
	defb 02fh,001h,001h,03ah,001h,000h,02ah,000h,000h,039h,001h,000h,02dh,000h,001h,039h	; 2061  /..:..*..9..-..9
	defb 001h,000h,02eh,000h,001h,03ah,001h,000h,02fh,000h,001h,03ah,001h,000h,02ah,000h	; 2071  .....:../..:..*.
	defb 000h,039h,001h,000h,02bh,000h,000h,039h,001h,000h,02ch,000h,000h,039h,000h,000h	; 2081  .9..+..9..,..9..
	defb 06ch,000h,000h,039h	; 2091

; ----------------------------------------------------------------------
; DATOS trayectoria_en_diagonal: 22 pasos
;   0x2095..0x2119  (132 bytes)
DATA_trayectoria_en_diagonal:
	defb 004h,0fch,02eh,000h,003h,03ah,004h,0fch,02fh,001h,005h,03ah,004h,0fch,02dh,004h	; 2095  .....:../..:..-.
	defb 006h,03ah,004h,0fch,02eh,005h,007h,03ah,003h,0fdh,02fh,006h,006h,03ah,003h,0fdh	; 20a5  .:.....:../..:..
	defb 030h,006h,006h,03bh,003h,0fdh,031h,006h,006h,03bh,003h,0fdh,032h,005h,006h,03bh	; 20b5  0..;..1..;..2..;
	defb 003h,0fdh,030h,004h,006h,03bh,002h,0feh,031h,004h,005h,03bh,002h,0feh,02fh,004h	; 20c5  ..0..;..1..;../.
	defb 004h,03ah,002h,0feh,02dh,003h,003h,03ah,002h,0feh,02eh,002h,002h,03ah,002h,0feh	; 20d5  .:..-..:.....:..
	defb 02fh,001h,001h,03ah,001h,0ffh,02ah,000h,000h,039h,001h,0ffh,02dh,000h,001h,039h	; 20e5  /..:..*..9..-..9
	defb 001h,0ffh,02eh,001h,001h,03ah,001h,0ffh,02fh,001h,000h,03ah,001h,0ffh,02ah,000h	; 20f5  .....:../..:..*.
	defb 000h,039h,001h,0ffh,02bh,000h,000h,039h,001h,0ffh,02ch,000h,000h,039h,000h,000h	; 2105  .9..+..9..,..9..
	defb 06ch,000h,000h,039h	; 2115

; ----------------------------------------------------------------------
; DATOS trayectoria_recta: 30 pasos; del quinto al undecimo va por encima del
;   larguero
;   0x2119..0x21cd  (180 bytes)
DATA_trayectoria_recta:
	defb 000h,0f8h,02eh,003h,003h,03ah,000h,0f8h,02fh,006h,006h,03ah,000h,0f8h,030h,008h	; 2119  .....:../..:..0.
	defb 008h,03bh,000h,0f8h,0b1h,009h,009h,03bh,000h,0fah,032h,00ah,00ah,03bh,000h,0fah	; 2129  .;.....;..2..;..
	defb 033h,00bh,00bh,03ch,000h,0fah,034h,00bh,00bh,03ch,000h,0fah,035h,00ah,00ah,03ch	; 2139  3..<..4..<..5..<
	defb 000h,0fch,030h,009h,009h,03bh,000h,0fch,031h,008h,008h,03bh,000h,0fch,0b2h,007h	; 2149  ..0..;..1..;....
	defb 007h,03bh,000h,0fch,030h,005h,005h,03bh,000h,0feh,02eh,004h,004h,03ah,000h,0feh	; 2159  .;..0..;.....:..
	defb 02fh,003h,003h,03ah,000h,0feh,02dh,002h,002h,03ah,000h,0feh,02bh,000h,000h,039h	; 2169  /..:..-..:..+..9
	defb 000h,0feh,02fh,001h,001h,03ah,000h,0feh,02dh,002h,002h,03ah,000h,0feh,031h,002h	; 2179  ../..:..-..:..1.
	defb 002h,03bh,000h,0ffh,02fh,001h,002h,03ah,000h,0ffh,02ah,000h,000h,039h,000h,0ffh	; 2189  .;../..:..*..9..
	defb 02dh,001h,000h,03ah,000h,0ffh,02eh,001h,000h,03ah,000h,0ffh,02fh,001h,000h,03ah	; 2199  -..:.....:../..:
	defb 000h,0ffh,02ah,000h,000h,039h,000h,0ffh,02eh,000h,000h,03ah,000h,0ffh,02ch,000h	; 21a9  ..*..9.....:..,.
	defb 000h,039h,000h,0ffh,02ah,000h,000h,039h,000h,0ffh,02bh,000h,000h,039h,000h,000h	; 21b9  .9..*..9..+..9..
	defb 06bh,000h,000h,039h	; 21c9

; ----------------------------------------------------------------------
; DATOS trayectoria_en_la_red: 12 pasos
;   0x21cd..0x2215  (72 bytes)
DATA_trayectoria_en_la_red:
	defb 000h,000h,030h,002h,000h,03bh,000h,0ffh,02bh,000h,000h,039h,000h,002h,02fh,001h	; 21cd  ..0..;..+..9../.
	defb 000h,03ah,000h,002h,02dh,001h,000h,03ah,000h,001h,02eh,001h,000h,03ah,000h,001h	; 21dd  .:..-..:.....:..
	defb 02ch,000h,000h,039h,000h,001h,02dh,000h,000h,03ah,000h,001h,02bh,000h,000h,039h	; 21ed  ,..9..-..:..+..9
	defb 000h,001h,02ch,000h,000h,039h,000h,001h,02ah,000h,000h,039h,000h,001h,02bh,000h	; 21fd  ..,..9..*..9..+.
	defb 000h,039h,000h,000h,06bh,000h,000h,039h	; 220d  .9..k..9

; ----------------------------------------------------------------------
; DATOS balon_en_el_pie_derecho: Columna, linea y dibujo del balon para cada
;   figura
;   0x2215..0x2278  (99 bytes)
DATA_balon_en_el_pie_derecho:
	defb 0fah,001h,02ah,0fbh,001h,02bh,0fdh,001h,02ch,000h,007h,02ah,000h,006h,02bh,000h	; 2215  ..*..+..,..*..+.
	defb 004h,02ch,006h,002h,02ah,005h,002h,02bh,003h,002h,02ch,0fbh,001h,02ah,000h,004h	; 2225  .,..*..+..,..*..
	defb 02ch,005h,002h,02ah,0fch,001h,02ch,000h,005h,02ch,004h,002h,02ah,0fch,001h,02ah	; 2235  ,..*..,..,..*..*
	defb 000h,005h,02ah,005h,001h,02ah,004h,001h,02ah,004h,001h,02bh,004h,001h,02ch,003h	; 2245  ..*..*..*..+..,.
	defb 001h,02ah,0fch,001h,02bh,0fdh,001h,02ch,004h,001h,02ah,000h,005h,02bh,0fch,000h	; 2255  .*..+..,..*..+..
	defb 02ch,0feh,000h,02ah,0feh,000h,02ch,000h,003h,02ah,002h,000h,02ch,002h,0ffh,02ah	; 2265  ,..*..,..*..,..*
	defb 004h,000h,02ah	; 2275

; ----------------------------------------------------------------------
; DATOS balon_en_el_pie_del_reves: Lo mismo con las figuras del reves
;   0x2278..0x22d2  (90 bytes)
DATA_balon_en_el_pie_del_reves:
	defb 000h,0fch,02ah,000h,0fdh,02bh,000h,0ffh,02ch,000h,000h,000h,000h,000h,000h,000h	; 2278  ..*..+..,.......
	defb 000h,000h,000h,000h,000h,000h,0feh,02bh,000h,000h,000h,000h,000h,000h,000h,0fdh	; 2288  .......+........
	defb 02ch,000h,000h,02ah,000h,000h,02ah,000h,0fdh,02ah,000h,000h,02ah,000h,000h,02ah	; 2298  ,..*..*..*..*..*
	defb 000h,000h,02ah,000h,000h,02ah,000h,000h,02ah,000h,000h,02ah,000h,000h,02ah,000h	; 22a8  ..*..*..*..*..*.
	defb 000h,02ah,000h,0fdh,02ch,0fch,002h,02ah,0feh,003h,02ah,0ffh,000h,02ah,000h,000h	; 22b8  .*..,..*..*..*..
	defb 02ah,000h,000h,02ah,002h,002h,02ah,004h,002h,02ah	; 22c8  *..*..*..*

; ----------------------------------------------------------------------
; DATOS lado_al_girar: Rumbo de antes por rumbo de ahora
;   0x22d2..0x22fa  (40 bytes)
DATA_lado_al_girar:
	defb 0ffh,001h,002h,003h,004h,000h,000h,000h,001h,001h,004h,001h,001h,001h,001h,001h	; 22d2  ................
	defb 002h,003h,002h,002h,002h,002h,002h,002h,003h,003h,003h,003h,001h,003h,003h,003h	; 22e2  ................
	defb 004h,004h,004h,002h,004h,004h,004h,004h	; 22f2  ........

; ----------------------------------------------------------------------
; DATOS animaciones_de_los_jugadores: Siete jugadas de cada equipo, cuatro
;   lados y ocho dibujos
;   0x22fa..0x24ba  (448 bytes)
DATA_animaciones_de_los_jugadores:
	defb 006h,007h,008h,007h,006h,007h,008h,007h,000h,001h,002h,001h,000h,001h,002h,001h	; 22fa  ................
	defb 003h,004h,005h,004h,003h,004h,005h,004h,083h,084h,085h,084h,083h,084h,085h,084h	; 230a  ................
	defb 006h,007h,008h,007h,006h,007h,008h,007h,000h,001h,002h,001h,000h,001h,002h,001h	; 231a  ................
	defb 003h,004h,005h,004h,003h,004h,005h,004h,083h,084h,085h,084h,083h,084h,085h,084h	; 232a  ................
	defb 00eh,00eh,00eh,00eh,00eh,0ffh,000h,000h,00ch,00ch,00ch,00ch,00ch,0ffh,000h,000h	; 233a  ................
	defb 00dh,00dh,00dh,00dh,00dh,0ffh,000h,000h,08dh,08dh,08dh,08dh,08dh,0ffh,000h,000h	; 234a  ................
	defb 00eh,00eh,00eh,00eh,00eh,0ffh,000h,000h,00ch,00ch,00ch,00ch,00ch,0ffh,000h,000h	; 235a  ................
	defb 00dh,00dh,00dh,00dh,00dh,0ffh,000h,000h,08dh,08dh,08dh,08dh,08dh,0ffh,000h,000h	; 236a  ................
	defb 00bh,00bh,00bh,00bh,00bh,00bh,0ffh,000h,009h,009h,009h,009h,009h,009h,0ffh,000h	; 237a  ................
	defb 00ah,00ah,00ah,00ah,00ah,00ah,0ffh,000h,08ah,08ah,08ah,08ah,08ah,08ah,0ffh,000h	; 238a  ................
	defb 00bh,00bh,00bh,00bh,00bh,00bh,0ffh,000h,009h,009h,009h,009h,009h,009h,0ffh,000h	; 239a  ................
	defb 00ah,00ah,019h,019h,019h,019h,0ffh,000h,08ah,08ah,099h,099h,099h,099h,0ffh,000h	; 23aa  ................
	defb 007h,018h,013h,011h,011h,011h,011h,0ffh,001h,016h,016h,00fh,00fh,00fh,00fh,0ffh	; 23ba  ................
	defb 004h,010h,010h,010h,010h,010h,010h,0ffh,084h,090h,090h,090h,090h,090h,090h,0ffh	; 23ca  ................
	defb 007h,018h,013h,011h,011h,011h,011h,0ffh,001h,016h,016h,00fh,00fh,00fh,00fh,0ffh	; 23da  ................
	defb 004h,010h,010h,010h,010h,010h,010h,0ffh,084h,090h,090h,090h,090h,090h,090h,0ffh	; 23ea  ................
	defb 015h,016h,016h,016h,0ffh,000h,000h,000h,015h,016h,016h,016h,0ffh,000h,000h,000h	; 23fa  ................
	defb 015h,016h,016h,016h,0ffh,000h,000h,000h,015h,016h,016h,016h,0ffh,000h,000h,000h	; 240a  ................
	defb 016h,016h,016h,0ffh,000h,000h,000h,000h,016h,016h,016h,0ffh,000h,000h,000h,000h	; 241a  ................
	defb 016h,016h,016h,0ffh,000h,000h,000h,000h,016h,016h,016h,0ffh,000h,000h,000h,000h	; 242a  ................
	defb 018h,018h,018h,0ffh,000h,000h,000h,000h,018h,018h,018h,0ffh,000h,000h,000h,000h	; 243a  ................
	defb 018h,018h,018h,0ffh,000h,000h,000h,000h,018h,018h,018h,0ffh,000h,000h,000h,000h	; 244a  ................
	defb 018h,018h,018h,0ffh,000h,000h,000h,000h,018h,018h,018h,0ffh,000h,000h,000h,000h	; 245a  ................
	defb 018h,018h,018h,0ffh,000h,000h,000h,000h,018h,018h,018h,0ffh,000h,000h,000h,000h	; 246a  ................
	defb 012h,013h,014h,013h,012h,013h,014h,013h,012h,013h,014h,013h,012h,013h,014h,013h	; 247a  ................
	defb 012h,013h,014h,013h,012h,013h,014h,013h,012h,013h,014h,013h,012h,013h,014h,013h	; 248a  ................
	defb 012h,013h,014h,013h,012h,013h,014h,013h,012h,013h,014h,013h,012h,013h,014h,013h	; 249a  ................
	defb 012h,013h,014h,013h,012h,013h,014h,013h,012h,013h,014h,013h,012h,013h,014h,013h	; 24aa  ................

; ----------------------------------------------------------------------
; DATOS rutina_de_cada_clase: Quince
;   0x24ba..0x24d8  (30 bytes)
DATA_rutina_de_cada_clase:
	defb 055h,027h,012h,02bh,0fch,025h,0fch,025h,0fch,025h,0fch,025h,0fch,025h,0fch,025h	; 24ba  U'.+.%.%.%.%.%.%
	defb 0fch,025h,0fch,025h,0fch,025h,0ffh,026h,005h,027h,0a6h,026h,00bh,027h	; 24ca  .%.%.%.&.'.&.'

; ======================================================================
; CODIGO 0x24d8..0x26fd  (549 bytes)
; ======================================================================


mueve_a_todos:		; Las 26 fichas, cada una con la rutina de su clase
	ld hl,02c15h		;24d8   ; un 255, que quiere decir sin flecha
	ld (02c11h),hl		;24db   ; guarda la ficha con la primera flecha
	ld (02c13h),hl		;24de   ; guarda la ficha con la segunda flecha
	ld ix,01ccbh		;24e1   ; la ficha del primer portero
	ld b,01ah		;24e5   ; 26 vueltas
una_ficha:		; Salta por la tabla de clases
	push bc			;24e7   ; guarda BC: hace falta para otra cosa (sus tarjetas, o si se ve)
	ld a,(ix+009h)		;24e8   ; sus tarjetas, o si se ve
	cp 0ffh		;24eb   ; es 0xFF? (sus tarjetas, o si se ve)
	jr z,ficha_apagada		;24ed   ; si: un expulsado se queda en la esquina del campo
	ld a,(ix+001h)		;24ef   ; su clase
	and 00fh		;24f2   ; la clase, sin el bit del equipo
	add a,a			;24f4   ; x 2: la clase, sin el bit del equipo
	ld hl,024bah		;24f5   ; quince
	add a,l			;24f8   ; su clase + su clase + quince, byte bajo
	ld l,a			;24f9   ; su clase + su clase + quince, byte bajo, a L
	ld a,h			;24fa
	adc a,000h		;24fb   ; A + 0, con el acarreo
	ld h,a			;24fd
	ld e,(hl)			;24fe   ; E, byte bajo: a donde vuelve la rutina de la clase
	inc hl			;24ff   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;2500   ; D, byte alto: a donde vuelve la rutina de la clase
	ex de,hl			;2501   ; HL pasa a DE, y al reves
	ld iy,guarda_la_ficha		;2502   ; a donde vuelve la rutina de la clase
	jp (hl)			;2506   ; salta a donde diga HL
guarda_la_ficha:		; Dibujo, columna y linea nuevos
	ld (ix+011h),a		;2507   ; guarda su dibujo
	ld (ix+004h),c		;250a   ; guarda su columna
	ld (ix+005h),b		;250d   ; guarda su linea
ficha_siguiente:		; 25 bytes mas alla
	ld bc,00019h		;2510   ; 25: para sumarlo
	add ix,bc		;2513   ; IX, 25 mas: a lo que sigue
	pop bc			;2515   ; BC otra vez, como en 0x24E7
	djnz una_ficha		;2516   ; repite desde 0x24E7, 26 vueltas: sus tarjetas, o si se ve
	ret			;2518   ; fin de ficha_siguiente
ficha_apagada:		; Un expulsado se queda en la esquina del campo
	ld a,(ix+001h)		;2519   ; su clase
	res 7,a		;251c   ; quita el bit 7 de su clase
	cp 00bh		;251e   ; su clase: 0x0B?
	jr nc,ficha_siguiente		;2520   ; no: 25 bytes mas alla
	ld (ix+004h),000h		;2522   ; su columna, a cero
	ld (ix+005h),000h		;2526   ; su linea, a cero
	jr ficha_siguiente		;252a   ; 25 bytes mas alla
anda:		; Suma el paso si no choca con nadie
	ld e,(ix+006h)		;252c   ; su rumbo
	ld a,(01caeh)		;252f   ; lo que queda de celebracion
	and a			;2532   ; es cero? (lo que queda de celebracion)
	jr nz,paso_a_los_lados		;2533   ; no: columna nueva
	ld a,(03cf0h)		;2535   ; si se espera a que saque
	and a			;2538   ; es cero? (si se espera a que saque)
	jr z,mira_si_esta_en_el_suelo		;2539   ; si: quien se tira resbala el doble
	ld (ix+006h),000h		;253b   ; su rumbo, a cero
mira_si_esta_en_el_suelo:		; Quien se tira resbala el doble
	ld d,(ix+006h)		;253f   ; su rumbo
	ld a,(ix+008h)		;2542   ; su jugada
	and a			;2545   ; es cero? (su jugada)
	ld e,d			;2546   ; su rumbo, a E
	jr z,paso_a_los_lados		;2547   ; si: columna nueva
	ld a,(ix+00ch)		;2549   ; el rumbo de la jugada
	and 00fh		;254c   ; el rumbo de la jugada: solo los bits de 0x0F
	ld e,a			;254e   ; el rumbo de la jugada, a E
	jr z,paso_a_los_lados		;254f   ; si: columna nueva
	ld d,a			;2551   ; el rumbo de la jugada, a D
	ld a,(ix+008h)		;2552   ; su jugada
	cp 001h		;2555   ; su jugada: 1?
	jr nz,rumbo_que_lleva		;2557   ; no: el de la palanca o el de la jugada
	ld a,(ix+00ah)		;2559   ; el paso del dibujo
	cp 002h		;255c   ; el paso del dibujo: 2?
	jr nc,rumbo_que_lleva		;255e   ; los dos primeros dibujos de la entrada van al doble
	ld (ix+002h),004h		;2560   ; cuatro puntos por vuelta en vez de dos
	ld (ix+003h),004h		;2564   ; lo que anda de largo: 4
rumbo_que_lleva:		; El de la palanca o el de la jugada
	ld a,(ix+008h)		;2568   ; su jugada
	cp 001h		;256b   ; su jugada: 1?
	ld a,d			;256d   ; el rumbo de la jugada, a A
	jr z,rumbo_que_lleva_1		;256e   ; si: adelante, a 0x2571: su columna
	xor a			;2570   ; A a cero, y sin acarreo
rumbo_que_lleva_1:
	ld e,a			;2571
paso_a_los_lados:		; Columna nueva
	ld a,(ix+004h)		;2572   ; su columna
	ld c,(ix+002h)		;2575   ; lo que anda de lado
	rrc e		;2578   ; su rumbo: gira a la derecha
	jr nc,paso_a_los_lados_1		;257a   ; no: adelante, a 0x257D: su linea
	add a,c			;257c   ; su columna + lo que anda de lado
paso_a_los_lados_1:
	rrc e		;257d   ; su rumbo: gira a la derecha
	jr nc,paso_a_los_lados_2		;257f   ; no: adelante, a 0x2582: su linea
	sub c			;2581   ; su columna + lo que anda de lado - lo que anda de lado
paso_a_los_lados_2:
	ld b,(ix+005h)		;2582   ; su linea
	ld c,a			;2585   ; su columna + lo que anda de - lo que anda de lado, a C
	call choca_con_alguien		;2586   ; con acarreo, el sitio esta ocupado
	jr nc,paso_arriba_o_abajo		;2589   ; no: linea nueva
	ld a,d			;258b
	and 01ch		;258c   ; el sitio esta ocupado: no se mueve de lado
	ld d,a			;258e
	ld c,(ix+004h)		;258f   ; su columna
paso_arriba_o_abajo:		; Linea nueva
	ld a,b			;2592
	ld b,(ix+003h)		;2593   ; lo que anda de largo
	rrc e		;2596   ; E: gira a la derecha
	jr nc,paso_arriba_o_abajo_1		;2598   ; no: adelante, a 0x259B: con acarreo, el sitio esta ocupado
	add a,b			;259a   ; A + lo que anda de largo
paso_arriba_o_abajo_1:
	rrc e		;259b   ; E: gira a la derecha
	jr nc,paso_arriba_o_abajo_2		;259d   ; no: adelante, a 0x25A0: con acarreo, el sitio esta ocupado
	sub b			;259f   ; A - lo que anda de largo
paso_arriba_o_abajo_2:
	ld b,a			;25a0
	call choca_con_alguien		;25a1   ; con acarreo, el sitio esta ocupado
	jr nc,guarda_el_paso		;25a4   ; no: el sitio y el rumbo que quedan
	ld a,d			;25a6
	and 013h		;25a7   ; A: solo los bits de 0x13
	ld d,a			;25a9
	ld b,(ix+005h)		;25aa   ; ocupado: no se mueve de largo
guarda_el_paso:		; El sitio y el rumbo que quedan
	ld (ix+002h),002h		;25ad   ; lo que anda de lado: 2
	ld (ix+003h),002h		;25b1   ; lo que anda de largo: 2
	ld (ix+004h),c		;25b5   ; guarda su columna
	ld (ix+005h),b		;25b8   ; guarda su linea
	ld (ix+006h),d		;25bb   ; guarda su rumbo
	ret			;25be   ; fin de guarda_el_paso
hacia_donde_mira:		; Uno de cuatro lados, segun el rumbo de antes y el de ahora
	push hl			;25bf   ; guarda HL mientras llama a lado_del_rumbo
	ld a,(ix+006h)		;25c0   ; su rumbo
	call lado_del_rumbo		;25c3   ; de la tabla
	add a,a			;25c6   ; x 8: de la tabla
	add a,a			;25c7   ; x 8: de la tabla
	add a,a			;25c8   ; x 8: de la tabla
	ld e,a			;25c9
	ld a,(ix+007h)		;25ca   ; hacia donde miraba
	call lado_del_rumbo		;25cd   ; de la tabla
	add a,e			;25d0
	ld hl,022d2h		;25d1   ; rumbo de antes por rumbo de ahora
	add a,l			;25d4   ; A + rumbo de antes por rumbo de ahora
	ld l,a			;25d5
	ld a,h			;25d6
	adc a,000h		;25d7   ; A + 0, con el acarreo
	ld h,a			;25d9
	ld a,(hl)			;25da   ; lee el byte que toca
	and a			;25db   ; mira si A es cero
	jr nz,hacia_donde_mira_1		;25dc   ; no: adelante, a 0x25DF
	ld a,d			;25de
hacia_donde_mira_1:
	dec a			;25df
	pop hl			;25e0   ; HL otra vez, como en 0x25BF
	ret			;25e1   ; fin de hacia_donde_mira
lado_del_rumbo:		; De la tabla
	and 00fh		;25e2   ; A: solo los bits de 0x0F
	ld hl,01f4fh		;25e4   ; 16 rumbos
	bit 7,(ix+001h)		;25e7   ; es del segundo equipo?
	ld d,004h		;25eb
	jr z,lado_del_rumbo_1		;25ed   ; si: adelante, a 0x25F1
	ld d,003h		;25ef
lado_del_rumbo_1:
	add a,l			;25f1   ; A + 16 rumbos, byte bajo
	ld l,a			;25f2
	ld a,h			;25f3
	adc a,000h		;25f4   ; A + 0, con el acarreo
	ld h,a			;25f6
	ld a,(hl)			;25f7   ; lee el byte que toca
	and a			;25f8   ; mira si A es cero
	ret nz			;25f9   ; sale de lado_del_rumbo si no es cero
	ld a,d			;25fa
	ret			;25fb   ; fin de lado_del_rumbo
un_jugador:		; La clase 2 a 10: andar, chutar, tirarse, caerse o celebrar
	call anda		;25fc   ; suma el paso si no choca con nadie
	push bc			;25ff   ; guarda BC mientras llama a hacia_donde_mira
anima_al_jugador:		; Que dibujo toca
	call hacia_donde_mira		;2600   ; uno de cuatro lados, segun el rumbo de antes y el de ahora
	add a,a			;2603   ; x 8: uno de cuatro lados
	add a,a			;2604   ; x 8: uno de cuatro lados
	add a,a			;2605   ; x 8: uno de cuatro lados
	ld d,a			;2606
	ld a,(ix+00ah)		;2607   ; el paso del dibujo
	and a			;260a   ; es cero? (el paso del dibujo)
	jr z,anima_al_jugador_2		;260b   ; si: adelante, a 0x261C: su jugada
	push af			;260d   ; guarda A y banderas: hace falta para otra cosa (su rumbo)
	ld a,(ix+006h)		;260e   ; su rumbo
	and 00fh		;2611   ; su rumbo: solo los bits de 0x0F
	jr nz,anima_al_jugador_1		;2613   ; no: adelante, a 0x2618: el rumbo de la jugada
	ld a,(ix+007h)		;2615   ; hacia donde miraba
anima_al_jugador_1:
	ld (ix+00ch),a		;2618   ; guarda el rumbo de la jugada
	pop af			;261b   ; A y banderas otra vez: su jugada
anima_al_jugador_2:
	ld c,a			;261c
	ld a,(ix+008h)		;261d   ; su jugada
	and a			;2620   ; es cero? (su jugada)
	jr z,anima_al_jugador_3		;2621   ; si: adelante, a 0x262B: su rumbo
	ld a,(ix+00ch)		;2623   ; el rumbo de la jugada
	and 00fh		;2626   ; el rumbo de la jugada: solo los bits de 0x0F
	ld (ix+006h),a		;2628   ; guarda su rumbo
anima_al_jugador_3:
	ld a,(ix+006h)		;262b   ; su rumbo
	and a			;262e   ; es cero? (su rumbo)
	ld a,c			;262f
	jr z,anima_al_jugador_4		;2630   ; si: adelante, a 0x2638: su jugada
	inc a			;2632
	and 007h		;2633   ; A: solo los bits de 7
	ld (ix+00ah),a		;2635   ; guarda el paso del dibujo
anima_al_jugador_4:
	ld c,a			;2638
	or d			;2639
	ld d,a			;263a
	ld a,(ix+008h)		;263b   ; su jugada
	and a			;263e   ; es cero? (su jugada)
	ld b,a			;263f
	ld a,(ix+001h)		;2640   ; su clase
	rlca			;2643   ; los bits altos, abajo: su clase
	ld a,b			;2644
	adc a,a			;2645
	ld l,a			;2646
	ld h,000h		;2647   ; H a cero, para multiplicar solo L
	ld c,d			;2649
	ld b,h			;264a   ; H a cero, para multiplicar solo L, a B
	add hl,hl			;264b   ; HL x 2, y quedan 4
	add hl,hl			;264c   ; HL x 2, y quedan 3
	add hl,hl			;264d   ; HL x 2, y quedan 2
	add hl,hl			;264e   ; HL x 2, y quedan 1
	add hl,hl			;264f   ; HL x 2, y ya esta
	add hl,bc			;2650   ; HL + BC
	ld bc,022fah		;2651
	add hl,bc			;2654   ; HL + siete jugadas de cada equipo
	ld a,(ix+006h)		;2655   ; su rumbo
	and 00fh		;2658   ; su rumbo: solo los bits de 0x0F
	jr z,el_que_lleva_la_flecha		;265a   ; si: se apunta para pintarsela
	ld (ix+007h),a		;265c   ; guarda hacia donde miraba
el_que_lleva_la_flecha:		; Se apunta para pintarsela
	ld a,(ix+00bh)		;265f   ; si lleva la flecha
	and a			;2662   ; es cero? (si lleva la flecha)
	jr z,parado_o_en_marcha		;2663   ; si: quieto se queda con el dibujo que tenia
	bit 7,(ix+001h)		;2665   ; es del segundo equipo?
	jr z,el_que_lleva_la_flecha_1		;2669   ; no: adelante, a 0x2671: la ficha con la segunda flecha
	ld (02c11h),ix		;266b   ; guarda la ficha con la primera flecha
	jr parado_o_en_marcha		;266f   ; quieto se queda con el dibujo que tenia
el_que_lleva_la_flecha_1:
	ld (02c13h),ix		;2671   ; guarda la ficha con la segunda flecha
parado_o_en_marcha:		; Quieto se queda con el dibujo que tenia
	ld a,(ix+006h)		;2675   ; su rumbo
	and 01fh		;2678   ; su rumbo: solo los bits de 0x1F
	jr nz,acaba_la_jugada		;267a   ; no: con un 255 vuelve a andar
	ld a,(ix+00bh)		;267c   ; si lleva la flecha
	and a			;267f   ; es cero? (si lleva la flecha)
	ld a,(ix+011h)		;2680   ; su dibujo
	pop bc			;2683   ; BC otra vez, como en 0x25FF
	jp guarda_la_ficha		;2684   ; dibujo, columna y linea nuevos
acaba_la_jugada:		; Con un 255 vuelve a andar
	ld a,(hl)			;2687   ; lee el byte que toca
	cp 0ffh		;2688   ; es 0xFF?
	jr nz,deja_el_dibujo_puesto		;268a   ; no: A la ficha
	ld (ix+00ah),000h		;268c   ; el paso del dibujo, a cero
	ld (ix+008h),000h		;2690   ; su jugada, a cero
	ld a,(ix+00ch)		;2694   ; el rumbo de la jugada
	and 00fh		;2697   ; el rumbo de la jugada: solo los bits de 0x0F
	ld (ix+006h),a		;2699   ; guarda su rumbo
	ld (ix+00ch),a		;269c   ; guarda el rumbo de la jugada
	jp anima_al_jugador		;269f   ; que dibujo toca
deja_el_dibujo_puesto:		; A la ficha
	pop bc			;26a2   ; saca BC, que se guardo antes de llegar aqui
	jp guarda_la_ficha		;26a3   ; dibujo, columna y linea nuevos
el_arbitro:		; Sus dibujos, en 0x3CFA
	ld hl,03cfah		;26a6   ; andar, aviso, roja y amarilla
anima_a_los_jueces:		; El arbitro y los dos lineas
	ld (026fdh),hl		;26a9   ; guarda los dibujos del juez
	ld (ix+00ch),000h		;26ac   ; el rumbo de la jugada, a cero
	call anda		;26b0   ; suma el paso si no choca con nadie
	push bc			;26b3   ; guarda BC mientras llama a hacia_donde_mira
anima_al_juez:		; Que dibujo toca
	call hacia_donde_mira		;26b4   ; uno de cuatro lados, segun el rumbo de antes y el de ahora
	add a,a			;26b7   ; x 8: uno de cuatro lados
	add a,a			;26b8   ; x 8: uno de cuatro lados
	add a,a			;26b9   ; x 8: uno de cuatro lados
	ld d,a			;26ba
	ld a,(ix+00ah)		;26bb   ; el paso del dibujo
	ld c,a			;26be   ; el paso del dibujo, a C
	ld a,(ix+008h)		;26bf   ; su jugada
	and a			;26c2   ; es cero? (su jugada)
	jr z,anima_al_juez_1		;26c3   ; si: adelante, a 0x26C9: su rumbo
	ld (ix+006h),000h		;26c5   ; su rumbo, a cero
anima_al_juez_1:
	ld a,(ix+006h)		;26c9   ; su rumbo
	ld a,c			;26cc   ; el paso del dibujo, a A
	inc a			;26cd   ; el paso del dibujo + 1
	and 007h		;26ce   ; el paso del dibujo: solo los bits de 7
	ld (ix+00ah),a		;26d0   ; guarda el paso del dibujo
	ld c,a			;26d3   ; el paso del dibujo, a C
	or d			;26d4   ; el paso del dibujo, junto con D
	ld d,a			;26d5   ; el paso del dibujo, a D
	ld a,(ix+008h)		;26d6   ; su jugada
	and a			;26d9   ; es cero? (su jugada)
	ld l,a			;26da
	ld h,000h		;26db   ; H a cero, para multiplicar solo L
	ld c,d			;26dd   ; el paso del dibujo, a C
	ld b,h			;26de   ; H a cero, para multiplicar solo L, a B
	add hl,hl			;26df   ; x 32: su jugada
	add hl,hl			;26e0   ; HL x 2, y quedan 3
	add hl,hl			;26e1   ; HL x 2, y quedan 2
	add hl,hl			;26e2   ; HL x 2, y quedan 1
	add hl,hl			;26e3   ; HL x 2, y ya esta
	add hl,bc			;26e4   ; HL + BC
	ld bc,(026fdh)		;26e5   ; los dibujos del juez
	add hl,bc			;26e9   ; HL + los dibujos del juez
	ld a,(hl)			;26ea   ; lee el byte que toca
	cp 0ffh		;26eb   ; es 0xFF?
	jr nz,anima_al_juez_2		;26ed   ; no: adelante, a 0x26F9
	ld (ix+00ah),000h		;26ef   ; el paso del dibujo, a cero
	ld (ix+008h),000h		;26f3   ; su jugada, a cero
	jr anima_al_juez		;26f7   ; que dibujo toca
anima_al_juez_2:
	pop bc			;26f9   ; BC otra vez, como en 0x26B3
	jp guarda_la_ficha		;26fa   ; dibujo, columna y linea nuevos

; ----------------------------------------------------------------------
; DATOS animacion_del_juez: La que toca
;   0x26fd..0x26ff  (2 bytes)
DATA_animacion_del_juez:
	defb 000h,000h	; 26fd

; ======================================================================
; CODIGO 0x26ff..0x2a8b  (908 bytes)
; ======================================================================


un_linea:		; El de la izquierda, con los dibujos de 0x3D7A
	ld hl,03d7ah		;26ff   ; andar y dos gestos con la bandera
	jp anima_a_los_jueces		;2702   ; el arbitro y los dos lineas
el_otro_linea:		; El de la derecha, con los de 0x3DDA
	ld hl,03ddah		;2705   ; andar y dos gestos con la bandera
	jp anima_a_los_jueces		;2708   ; el arbitro y los dos lineas
la_sombra_del_balon:		; Solo si el balon va suelto
	ld iy,01f3ch		;270b   ; la ficha del balon
	ld a,(iy+00bh)		;270f   ; como va el balon
	and a			;2712   ; es cero? (como va el balon)
	jr z,mueve_la_sombra		;2713   ; si: con los otros tres bytes de cada paso
	cp 003h		;2715   ; 3?
	jr z,mueve_la_sombra		;2717   ; si: con los otros tres bytes de cada paso
	ld (ix+009h),0ffh		;2719   ; sus tarjetas, o si se ve: 0xFF
	jp guarda_la_ficha		;271d   ; dibujo, columna y linea nuevos
mueve_la_sombra:		; Con los otros tres bytes de cada paso
	ld (ix+009h),000h		;2720   ; sus tarjetas, o si se ve, a cero
	ld a,(01c98h)		;2724   ; el sentido del balon
	ld d,a			;2727   ; el sentido del balon, a D
	ld l,(iy+00dh)		;2728   ; por donde va la trayectoria
	ld h,(iy+00eh)		;272b   ; por donde va la trayectoria, byte alto
	inc hl			;272e   ; HL al byte siguiente de andar y dos gestos con la bandera
	inc hl			;272f   ; HL al byte siguiente de andar y dos gestos con la bandera
	inc hl			;2730   ; HL al byte siguiente de andar y dos gestos con la bandera
	ld c,(ix+004h)		;2731   ; su columna
	ld a,(hl)			;2734   ; lee andar y dos gestos con la bandera
	bit 0,d		;2735   ; bit 0 del sentido del balon?
	jr z,mueve_la_sombra_1		;2737   ; no: adelante, a 0x273B: su columna
	neg		;2739   ; A, con el signo cambiado
mueve_la_sombra_1:
	add a,c			;273b   ; A + su columna
	ld (ix+004h),a		;273c   ; guarda su columna
	ld c,a			;273f
	inc hl			;2740   ; HL al byte siguiente de andar y dos gestos con la bandera
	ld b,(ix+005h)		;2741   ; su linea
	ld a,(hl)			;2744   ; lee andar y dos gestos con la bandera
	bit 1,d		;2745   ; bit 1 del sentido del balon?
	jr z,mueve_la_sombra_2		;2747   ; no: adelante, a 0x274B: su linea
	neg		;2749   ; A, con el signo cambiado
mueve_la_sombra_2:
	add a,b			;274b   ; A + su linea
	ld (ix+005h),a		;274c   ; guarda su linea
	ld b,a			;274f
	inc hl			;2750   ; HL al byte siguiente de andar y dos gestos con la bandera
	ld a,(hl)			;2751   ; lee andar y dos gestos con la bandera
	jp guarda_la_ficha		;2752   ; dibujo, columna y linea nuevos
el_balon:		; Suelto sigue su trayectoria; si lo lleva alguien, va en su pie
	ld a,(ix+00bh)		;2755   ; como va el balon
	and a			;2758   ; es cero? (como va el balon)
	jr z,balon_suelto		;2759   ; si: el paso siguiente de la trayectoria
	cp 003h		;275b   ; 3?
	jp c,balon_en_el_pie		;275d   ; si: donde queda segun el dibujo del jugador que lo lleva
balon_suelto:		; El paso siguiente de la trayectoria
	ld l,(ix+00dh)		;2760   ; por donde va la trayectoria
	ld h,(ix+00eh)		;2763   ; por donde va la trayectoria, byte alto
	ld a,(01c98h)		;2766   ; el sentido del balon
	ld d,a			;2769   ; el sentido del balon, a D
	exx			;276a   ; cambia al otro juego de registros: su columna
	ld d,a			;276b   ; el sentido del balon, a D
	exx			;276c   ; vuelve a los de antes: su columna
	ld c,(ix+004h)		;276d   ; su columna
	ld b,(ix+005h)		;2770   ; su linea
suma_el_paso:		; Con el lado cambiado si va hacia la izquierda o hacia abajo
	ld a,(hl)			;2773   ; lee el byte que toca
	bit 0,d		;2774   ; bit 0 de D?
	jr z,suma_el_paso_1		;2776   ; no: adelante, a 0x277A: las vueltas en que no se miran las bandas
	neg		;2778   ; A, con el signo cambiado
suma_el_paso_1:
	add a,c			;277a
	ld c,a			;277b
	ld a,(03ce4h)		;277c   ; las vueltas en que no se miran las bandas
	and a			;277f   ; es cero? (las vueltas en que no se miran las bandas)
	jr z,mira_las_bandas		;2780   ; si: fuera por la izquierda o por la derecha
	dec a			;2782
	ld (03ce4h),a		;2783   ; guarda las vueltas en que no se miran las bandas
	ld a,c			;2786
	jr rebota_en_las_vallas		;2787   ; no pasa de la columna 0x0A ni de la 0x98
mira_las_bandas:		; Fuera por la izquierda o por la derecha: saque de banda
	ld a,c			;2789
	cp 011h		;278a   ; la banda izquierda
	jr nc,mira_la_banda_derecha		;278c   ; no: columna 0x92
	ld e,00eh		;278e   ; el saque se hace desde aqui
	exx			;2790   ; cambia al otro juego de registros: el dibujo del que saca
	ld d,017h		;2791   ; el dibujo del que saca, con el balon en las manos
	ld e,005h		;2793   ; la jugada 5: saca de banda
	ld l,001h		;2795   ; obligado hacia la derecha
	ld c,00ch		;2797   ; y ademas, arriba o abajo
	ld h,001h		;2799   ; el gesto del linea
	exx			;279b   ; vuelve a los de antes
	jr saca_el_otro_equipo		;279c   ; el que no la ha tocado el ultimo
mira_la_banda_derecha:		; Columna 0x92
	cp 092h		;279e   ; la banda derecha
	jr c,rebota_en_las_vallas		;27a0   ; si: no pasa de la columna 0x0A ni de la 0x98
	ld e,094h		;27a2   ; el saque se hace desde aqui
	exx			;27a4   ; cambia al otro juego de registros: y ademas, arriba, abajo o a la izquierda
	ld d,015h		;27a5
	ld e,004h		;27a7
	ld l,002h		;27a9
	ld c,00eh		;27ab   ; y ademas, arriba, abajo o a la izquierda
	ld h,003h		;27ad
	exx			;27af   ; vuelve a los de antes: su linea
saca_el_otro_equipo:		; El que no la ha tocado el ultimo
	push de			;27b0   ; guarda DE mientras llama a pide_un_saque
	ld d,(ix+005h)		;27b1   ; su linea
	ld iy,(01c9eh)		;27b4   ; la ficha del primero que lleva la flecha
	ld a,(iy+001h)		;27b8   ; su clase
	cp 001h		;27bb   ; su clase: 1?
	jr nz,saca_el_otro_equipo_1		;27bd   ; no: adelante, a 0x27C3: que equipo la toco el ultimo
	ld iy,01dach		;27bf   ; el portero no saca de banda: lo hace el 9
saca_el_otro_equipo_1:
	ld a,(01ca9h)		;27c3   ; que equipo la toco el ultimo
	cp 001h		;27c6   ; que equipo la toco el ultimo: 1?
	jr nz,saca_el_otro_equipo_3		;27c8   ; no: adelante, a 0x27DC: para el juego
	ld iy,(01ca0h)		;27ca   ; la ficha del segundo que lleva la flecha
	ld a,(iy+001h)		;27ce   ; su clase
	cp 081h		;27d1   ; su clase: 0x81?
	jr nz,saca_el_otro_equipo_2		;27d3   ; no: adelante, a 0x27D9: para el juego
	ld iy,01ebfh		;27d5   ; el portero no saca de banda: lo hace el 9
saca_el_otro_equipo_2:
	exx			;27d9   ; cambia al otro juego de registros: para el juego
	dec h			;27da   ; el gesto del linea - 1
	exx			;27db   ; vuelve a los de antes: para el juego
saca_el_otro_equipo_3:
	call pide_un_saque		;27dc   ; para el juego
	pop de			;27df   ; DE otra vez: cambia el sentido de la columna
rebota_en_las_vallas:		; No pasa de la columna 0x0A ni de la 0x98
	ld a,c			;27e0
	cp 00ah		;27e1   ; 0x0A?
	jr nc,rebota_en_las_vallas_1		;27e3   ; no: adelante, a 0x27EA: cambia el sentido de la columna
	call rebota_a_los_lados		;27e5   ; cambia el sentido de la columna
	ld a,00ah		;27e8
rebota_en_las_vallas_1:
	cp 098h		;27ea   ; 0x98?
	jr c,paso_a_lo_largo		;27ec   ; si: la linea nueva
	call rebota_a_los_lados		;27ee   ; cambia el sentido de la columna
	ld a,098h		;27f1   ; 0x98, para su columna
paso_a_lo_largo:		; La linea nueva
	ld (ix+004h),a		;27f3   ; guarda su columna
	ld c,a			;27f6
	inc hl			;27f7   ; HL al byte siguiente, que es el que toca
	bit 1,d		;27f8   ; bit 1 de D?
	ld a,(hl)			;27fa   ; lee el byte que toca: lo que ha avanzado el balon
	ld (02aach),a		;27fb   ; guarda lo que ha avanzado el balon
	jr z,paso_a_lo_largo_1		;27fe   ; si: adelante, a 0x2802: si la camara corre
	neg		;2800   ; A, con el signo cambiado
paso_a_lo_largo_1:
	add a,b			;2802
	ld b,a			;2803
	jr nc,mira_las_porterias		;2804   ; no: por encima de la linea 0x0F o por debajo de la 0xF4
	ld a,(03ce2h)		;2806   ; si la camara corre
	and a			;2809   ; es cero? (si la camara corre)
	jr nz,mira_las_porterias		;280a   ; no: por encima de la linea 0x0F o por debajo de la 0xF4
	ld a,(01f41h)		;280c   ; la linea del balon
	bit 7,a		;280f   ; bit 7 de la linea del balon?
	ld a,0e8h		;2811   ; 0xE8, para hacia donde corre la camara
	jr nz,paso_a_lo_largo_2		;2813   ; no: adelante, a 0x2817: hacia donde corre la camara
	ld a,018h		;2815   ; 0x18, para hacia donde corre la camara
paso_a_lo_largo_2:
	ld (03ce3h),a		;2817   ; guarda hacia donde corre la camara
	ld a,000h		;281a   ; 0, para si la camara corre
	ld (03ce2h),a		;281c   ; guarda si la camara corre
mira_las_porterias:		; Por encima de la linea 0x0F o por debajo de la 0xF4
	ld a,b			;281f
	push hl			;2820   ; guarda HL: se saca mas adelante, en otra parte
	ld hl,01c97h		;2821   ; lo que falta para seguir jugando
	ld a,(hl)			;2824   ; lee lo que falta para seguir jugando
	and a			;2825   ; mira si A es cero
	jr nz,dentro_de_la_porteria		;2826   ; no: la red para el balon
	ld a,b			;2828
	cp 00fh		;2829   ; 0x0F?
	jr nc,mira_las_porterias_1		;282b   ; no: adelante, a 0x2833
	ld a,004h		;282d
	ld d,012h		;282f
	jr mira_las_porterias_2		;2831   ; adelante, a 0x283B: gol, poste, corner o saque de puerta
mira_las_porterias_1:
	cp 0f4h		;2833   ; 0xF4?
	jr c,dentro_de_la_porteria		;2835   ; si: la red para el balon
	ld a,008h		;2837
	ld d,0ech		;2839
mira_las_porterias_2:
	exx			;283b   ; cambia al otro juego de registros: gol, poste, corner o saque de puerta
	ld c,a			;283c
	exx			;283d   ; vuelve a los de antes: gol, poste, corner o saque de puerta
	call balon_por_la_linea_de_fondo		;283e   ; gol, poste, corner o saque de puerta
dentro_de_la_porteria:		; La red para el balon
	ld a,(03cedh)		;2841   ; si el balon iba por alto al pararse
	and a			;2844   ; es cero? (si el balon iba por alto al pararse)
	jr nz,guarda_el_balon		;2845   ; no: Y mueve la camara detras
	ld a,(01c97h)		;2847   ; lo que falta para seguir jugando
	and a			;284a   ; es cero? (lo que falta para seguir jugando)
	jr z,guarda_el_balon		;284b   ; si: Y mueve la camara detras
	ld a,c			;284d
	cp 044h		;284e   ; esta comparacion no sirve: la siguiente la pisa
	cp 05eh		;2850   ; y esta tampoco: el LD y el CP de detras la pisan
	ld a,(03ce5h)		;2852   ; el tipo de saque
	cp 001h		;2855   ; el tipo de saque: 1?
	jr z,guarda_el_balon		;2857   ; si: Y mueve la camara detras
	ld a,001h		;2859   ; 1, para si el balon esta en la red
	ld (01c96h),a		;285b   ; guarda si el balon esta en la red
	ld a,045h		;285e
	cp c			;2860
	jr z,fondo_de_la_red		;2861   ; si: no pasa de la linea 0x0C ni de la 0xF6
	jr nc,dentro_de_la_porteria_1		;2863   ; no: adelante, a 0x286A: su columna
	ld a,05dh		;2865
	cp c			;2867
	jr nc,fondo_de_la_red		;2868   ; no: no pasa de la linea 0x0C ni de la 0xF6
dentro_de_la_porteria_1:
	ld c,a			;286a
	ld b,00ch		;286b
	ld (ix+004h),a		;286d   ; guarda su columna
	jr fondo_de_la_red_2		;2870   ; adelante, a 0x2881: cambia el sentido de la linea
fondo_de_la_red:		; No pasa de la linea 0x0C ni de la 0xF6
	ld a,b			;2872
	cp 00ch		;2873   ; 0x0C?
	jr nc,fondo_de_la_red_1		;2875   ; no: adelante, a 0x287B: cambia el sentido de la linea
	ld b,00ch		;2877
	jr fondo_de_la_red_2		;2879   ; adelante, a 0x2881: cambia el sentido de la linea
fondo_de_la_red_1:
	cp 0f6h		;287b   ; 0xF6?
	jr c,guarda_el_balon		;287d   ; si: Y mueve la camara detras
	ld b,0f6h		;287f
fondo_de_la_red_2:
	call rebota_a_lo_largo		;2881   ; cambia el sentido de la linea
guarda_el_balon:		; Y mueve la camara detras
	ld (ix+005h),b		;2884   ; guarda su linea
	push bc			;2887   ; guarda BC mientras llama a mueve_la_camara
	push ix		;2888   ; guarda IX mientras llama a mueve_la_camara
	ld a,(02aach)		;288a   ; lo que ha avanzado el balon
	and a			;288d   ; es cero? (lo que ha avanzado el balon)
	jp p,velocidad_de_la_camara		;288e   ; salta: la mitad de lo que anda el balon
	neg		;2891   ; A, con el signo cambiado
velocidad_de_la_camara:		; La mitad de lo que anda el balon
	and a			;2893   ; mira si A es cero
	rra			;2894   ; A: a la derecha: el bit 0 sale al acarreo
	and a			;2895   ; mira si A es cero
	ld e,a			;2896
	jr nz,velocidad_de_la_camara_1		;2897   ; no: adelante, a 0x289A: si lleva la flecha
	inc e			;2899
velocidad_de_la_camara_1:
	ld a,(ix+00bh)		;289a   ; si lleva la flecha
	and a			;289d   ; es cero? (si lleva la flecha)
	jr z,mueve_la_camara_y_sigue		;289e   ; si: el dibujo del balon
	cp 003h		;28a0   ; 3?
	jr nc,mueve_la_camara_y_sigue		;28a2   ; no: el dibujo del balon
	ld ix,(01c99h)		;28a4   ; la ficha del que tiene el balon
	ld c,(ix+004h)		;28a8   ; su columna
	ld b,(ix+005h)		;28ab   ; su linea
	ld e,001h		;28ae
mueve_la_camara_y_sigue:		; El dibujo del balon
	call mueve_la_camara		;28b0   ; sigue al balon, una casilla por vuelta a los lados
	pop ix		;28b3   ; IX otra vez, como en 0x2888
	pop bc			;28b5   ; BC otra vez, como en 0x2887
	pop hl			;28b6   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;28b7   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;28b8   ; lee el byte que toca
	bit 7,a		;28b9   ; bit 7 de A?
	jr z,avanza_la_trayectoria		;28bb   ; no: seis bytes mas alla, salvo en el ultimo paso
	ld a,(01c97h)		;28bd   ; lo que falta para seguir jugando
	and a			;28c0   ; es cero? (lo que falta para seguir jugando)
	ld a,(hl)			;28c1   ; lee el byte que toca
	jr nz,avanza_la_trayectoria		;28c2   ; no: seis bytes mas alla, salvo en el ultimo paso
	push hl			;28c4   ; guarda HL: hace falta para otra cosa (si el balon va por alto)
	ld hl,01cach		;28c5   ; si el balon va por alto
	and 080h		;28c8   ; A: solo los bits de 0x80
	xor (hl)			;28ca   ; A, comparado, bit a bit, con si el balon va por alto
	ld (hl),a			;28cb   ; lo guarda en si el balon va por alto
	pop hl			;28cc   ; HL otra vez, como en 0x28C4
	ld a,(hl)			;28cd   ; lee el byte que toca
avanza_la_trayectoria:		; Seis bytes mas alla, salvo en el ultimo paso
	bit 6,a		;28ce   ; bit 6 de A?
	jr nz,trayectoria_acabada		;28d0   ; si: el balon se queda quieto
	push hl			;28d2   ; guarda HL: hace falta para otra cosa (por donde va la trayectoria)
	ld l,(ix+00dh)		;28d3   ; por donde va la trayectoria
	ld h,(ix+00eh)		;28d6   ; por donde va la trayectoria, byte alto
	ld de,00006h		;28d9   ; 6: para sumarlo
	add hl,de			;28dc   ; HL + 6: para sumarlo
	ld (ix+00dh),l		;28dd   ; guarda por donde va la trayectoria
	ld (ix+00eh),h		;28e0   ; guarda por donde va la trayectoria, byte alto
	pop hl			;28e3   ; HL otra vez: si lleva la flecha
pon_la_sombra:		; La mancha del suelo
	and 03fh		;28e4   ; A: solo los bits de 0x3F
	push af			;28e6   ; guarda A y banderas: hace falta para otra cosa (si lleva la flecha)
	push bc			;28e7   ; guarda BC: hace falta para otra cosa (si lleva la flecha)
	ld a,(ix+00bh)		;28e8   ; si lleva la flecha
	and a			;28eb   ; es cero? (si lleva la flecha)
	jr z,sombra_del_balon_suelto		;28ec   ; si: separada de el
	cp 003h		;28ee   ; 3?
	jr z,sombra_del_balon_suelto		;28f0   ; si: separada de el
	ld a,0ffh		;28f2   ; 0xFF, para si se ve la sombra
	ld (01cbbh),a		;28f4   ; guarda si se ve la sombra
pon_la_sombra_1:
	pop bc			;28f7   ; BC otra vez, como en 0x28E7
	pop af			;28f8   ; A y banderas otra vez, como en 0x28E6
	jp guarda_la_ficha		;28f9   ; dibujo, columna y linea nuevos
sombra_del_balon_suelto:		; Separada de el
	ld a,000h		;28fc   ; 0, para si se ve la sombra
	ld (01cbbh),a		;28fe   ; guarda si se ve la sombra
	exx			;2901   ; cambia al otro juego de registros
	ld a,d			;2902
	exx			;2903   ; vuelve a los de antes
	ld d,a			;2904
	inc hl			;2905   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;2906   ; lee el byte que toca
	bit 0,d		;2907   ; bit 0 de D?
	add a,c			;2909
	ld (01cb6h),a		;290a   ; guarda la columna de la sombra
	inc hl			;290d   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;290e   ; lee el byte que toca
	add a,b			;290f
	ld (01cb7h),a		;2910   ; guarda la linea de la sombra
	inc hl			;2913   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;2914   ; lee el byte que toca: el dibujo de la sombra
	ld (01cc3h),a		;2915   ; guarda el dibujo de la sombra
	jr pon_la_sombra_1		;2918   ; atras, a 0x28F7
trayectoria_acabada:		; El balon se queda quieto
	ld (ix+00bh),000h		;291a   ; como va el balon, a cero
	jr pon_la_sombra		;291e   ; la mancha del suelo
rebota_a_los_lados:		; Cambia el sentido de la columna
	ld a,(01c98h)		;2920   ; el sentido del balon
	xor 001h		;2923   ; el sentido del balon, con los bits de 1 del reves
	ld (01c98h),a		;2925   ; guarda el sentido del balon
	ld d,a			;2928   ; el sentido del balon, a D
	ret			;2929   ; fin de rebota_a_los_lados
rebota_a_lo_largo:		; Cambia el sentido de la linea; en la red se queda sin fuerza
	ld a,(01c98h)		;292a   ; el sentido del balon
	xor 002h		;292d   ; el sentido del balon, con los bits de 2 del reves
	ld (01c98h),a		;292f   ; guarda el sentido del balon
	ld a,(01c96h)		;2932   ; si el balon esta en la red
	and a			;2935   ; es cero? (si el balon esta en la red)
	ret z			;2936   ; sale de rebota_a_lo_largo si es cero: si el balon esta en la red
	ld hl,03cech		;2937   ; si ya ha dado en la red
	ld a,(hl)			;293a   ; lee si ya ha dado en la red
	and a			;293b   ; mira si A es cero
	ret nz			;293c   ; sale de rebota_a_lo_largo si no es cero
	ld (hl),001h		;293d   ; 1, en si ya ha dado en la red
	ld hl,021cdh		;293f   ; 12 pasos
	ld (ix+00dh),l		;2942   ; guarda por donde va la trayectoria
	ld (ix+00eh),h		;2945   ; guarda por donde va la trayectoria, byte alto
	ret			;2948   ; fin de rebota_a_lo_largo
balon_por_la_linea_de_fondo:		; Gol, poste, corner o saque de puerta
	ex af,af'			;2949   ; guarda A en el otro juego: a la izquierda de la porteria
	ld a,c			;294a
	cp 041h		;294b   ; a la izquierda de la porteria
	jr c,fuera_por_la_izquierda		;294d   ; si: corner en la esquina izquierda
	cp 060h		;294f   ; a la derecha
	jp nc,fuera_por_la_derecha		;2951   ; no: corner en la derecha
	cp 045h		;2954   ; entre 0x41 y 0x44, el poste
	jp c,da_en_el_poste		;2956   ; si: vuelve al campo
	cp 05dh		;2959   ; y entre 0x5D y 0x5F, el otro
	jp nc,da_en_el_poste		;295b   ; no: vuelve al campo
	ld a,(01cach)		;295e   ; por encima del larguero no hay gol
	and a			;2961   ; es cero? (por encima del larguero no hay gol)
	jr z,es_gol		;2962   ; si: mira quien la toco el ultimo y apunta el tanto
	ld a,e			;2964
	cp 050h		;2965   ; 0x50?
	jr c,fuera_por_la_izquierda		;2967   ; si: corner en la esquina izquierda
	jr fuera_por_la_derecha		;2969   ; corner en la derecha
es_gol:		; Mira quien la toco el ultimo y apunta el tanto
	ld d,009h		;296b   ; el 9 del primer equipo
	ld a,(09776h)		;296d   ; si juegan dos
	and a			;2970   ; es cero? (si juegan dos)
	jr nz,es_gol_1		;2971   ; no: adelante, a 0x2975: el ultimo que la ha tocado
	ld d,089h		;2973   ; con un solo jugador, el 9 del ordenador: por eso el letrero nunca sale para quien juega
es_gol_1:
	ld a,(01ca4h)		;2975   ; el ultimo que la ha tocado, aunque sea en su puerta
	cp d			;2978   ; el numero del ultimo que la ha tocado, contra con un solo jugador
	ld a,000h		;2979   ; 0, para el letrero GOL DE BUTRAGUE%O
	jr nz,saque_de_centro		;297b   ; no: saca el que lo ha encajado
	inc a			;297d   ; 0, para el letrero GOL DE BUTRAGUE%O + 1
saque_de_centro:		; Saca el que lo ha encajado
	ld (01ca5h),a		;297e   ; el letrero GOL DE BUTRAGUE%O
	ld e,054h		;2981   ; el balon, al centro
	ld d,080h		;2983
	exx			;2985   ; cambia al otro juego de registros
	ld d,001h		;2986
	ld l,00ah		;2988
	ld c,00bh		;298a
	exx			;298c   ; vuelve a los de antes: la mitad de arriba
	ld a,b			;298d
	cp 080h		;298e   ; la mitad de arriba: ha marcado el primer equipo
	ld iy,01ebfh		;2990   ; el saque es para el 9 del que encaja
	push hl			;2994   ; guarda HL: hace falta para otra cosa (si ha marcado el primer equipo)
	ld hl,086dch		;2995   ; si ha marcado el primer equipo
	ld a,001h		;2998
	jr c,apunta_el_gol		;299a   ; si: solo una vez
	inc a			;299c
	ld hl,086ddh		;299d   ; si ha marcado el segundo equipo
	exx			;29a0   ; cambia al otro juego de registros: la mitad de abajo: ha marcado el segundo
	ld d,007h		;29a1   ; la mitad de abajo: ha marcado el segundo
	ld l,005h		;29a3
	ld c,007h		;29a5
	exx			;29a7   ; vuelve a los de antes: la ficha del 9 del primer equipo
	ld e,04ch		;29a8
	ld iy,01dach		;29aa   ; la ficha del 9 del primer equipo
apunta_el_gol:		; Solo una vez
	ld (01cafh),a		;29ae   ; guarda que equipo ha marcado
	ld (hl),001h		;29b1   ; 1, en si ha marcado el primer equipo
	ld hl,01cadh		;29b3   ; si ha sido gol
	ld a,(hl)			;29b6   ; lee si ha sido gol
	and a			;29b7   ; mira si A es cero
	ld (hl),001h		;29b8   ; 1, en si ha sido gol
	pop hl			;29ba   ; HL otra vez, como en 0x2994
	ret nz			;29bb   ; sale de apunta_el_gol si no es cero
	exx			;29bc   ; cambia al otro juego de registros
	ld e,002h		;29bd
	ld h,007h		;29bf
	exx			;29c1   ; vuelve a los de antes: lo mismo, con el tipo en A
	ld a,002h		;29c2
	call para_el_juego		;29c4   ; lo mismo, con el tipo en A
	ret			;29c7   ; fin de apunta_el_gol
fuera_por_la_izquierda:		; Corner en la esquina izquierda
	ld e,00dh		;29c8   ; la esquina
	exx			;29ca   ; cambia al otro juego de registros
	ld d,007h		;29cb
	ld e,002h		;29cd
	ld l,001h		;29cf
	ld h,001h		;29d1
	exx			;29d3   ; vuelve a los de antes
	jr corner_o_saque_de_puerta		;29d4   ; si la toco el que defiende, corner
fuera_por_la_derecha:		; Corner en la derecha
	ld e,094h		;29d6   ; la otra esquina
	exx			;29d8   ; cambia al otro juego de registros
	ld d,001h		;29d9
	ld e,002h		;29db
	ld l,002h		;29dd
	ld h,003h		;29df
	exx			;29e1   ; vuelve a los de antes: el fondo de arriba o el de abajo
corner_o_saque_de_puerta:		; Si la toco el que defiende, corner
	ld a,001h		;29e2
	bit 7,d		;29e4   ; el fondo de arriba o el de abajo
	ld d,011h		;29e6
	ld iy,(01c9eh)		;29e8   ; la ficha del primero que lleva la flecha
	ld a,(01ca9h)		;29ec   ; que equipo la toco el ultimo
	jr z,fondo_de_arriba		;29ef   ; si: lo mismo en la otra porteria
	ld iy,(01ca0h)		;29f1   ; la ficha del segundo que lleva la flecha
	exx			;29f5   ; cambia al otro juego de registros
	dec h			;29f6
	exx			;29f7   ; vuelve a los de antes
	ld d,0eeh		;29f8
	cp 001h		;29fa   ; que equipo la toco el ultimo: 1?
	ld a,001h		;29fc
	jp z,para_el_juego		;29fe   ; si: lo mismo, con el tipo en A
	ld d,0e5h		;2a01   ; saque de puerta: la linea del area chica
	bit 7,e		;2a03   ; bit 7 de E?
	ld e,040h		;2a05
	jr z,saca_el_portero_uno		;2a07   ; si: desde el area chica
	ld e,060h		;2a09
saca_el_portero_uno:		; Desde el area chica
	ld iy,01ccbh		;2a0b   ; la ficha del primer portero
	exx			;2a0f   ; cambia al otro juego de registros: no sirve: el LD de detras lo pisa
	ld d,084h		;2a10   ; no sirve: el LD de detras lo pisa
	ld d,0a5h		;2a12
	ld e,002h		;2a14
	ld l,008h		;2a16
	ld c,003h		;2a18   ; los rumbos que se dejan: a los lados
	ld h,007h		;2a1a
	exx			;2a1c   ; vuelve a los de antes
	ld a,001h		;2a1d
	jp para_el_juego		;2a1f   ; lo mismo, con el tipo en A
fondo_de_arriba:		; Lo mismo en la otra porteria
	cp 002h		;2a22   ; que equipo la toco el ultimo: 2?
	ld a,001h		;2a24
	jp z,para_el_juego		;2a26   ; si: lo mismo, con el tipo en A
	ld d,01bh		;2a29
	ld iy,01ddeh		;2a2b   ; la ficha del segundo portero
	exx			;2a2f   ; cambia al otro juego de registros
	ld d,004h		;2a30
	ld d,025h		;2a32
	ld e,002h		;2a34
	ld l,004h		;2a36
	ld c,003h		;2a38
	ld h,007h		;2a3a
	exx			;2a3c   ; vuelve a los de antes
	bit 7,e		;2a3d   ; bit 7 de E?
	ld e,040h		;2a3f
	jr z,pide_el_saque		;2a41   ; si: de tipo 1
	ld e,060h		;2a43
pide_el_saque:		; De tipo 1
	ld a,001h		;2a45
	jp para_el_juego		;2a47   ; lo mismo, con el tipo en A
balon_en_el_pie:		; Donde queda segun el dibujo del jugador que lo lleva
	ld hl,(01c99h)		;2a4a   ; la ficha del que tiene el balon
	ld a,h			;2a4d   ; HL es cero? (la ficha del que tiene el balon)
	or l			;2a4e   ; cero si los dos bytes de HL lo son
	push hl			;2a4f   ; HL pasa a IY
	pop iy		;2a50   ; y ya esta en IY
	jr nz,balon_en_el_pie_1		;2a52   ; no: adelante, a 0x2A56: el dibujo del jugador
	jr balon_sin_duenio		;2a54   ; junto a la ficha
balon_en_el_pie_1:
	ld a,(iy+011h)		;2a56   ; el dibujo del jugador
	res 7,a		;2a59   ; quita el bit 7 del dibujo del jugador
	cp 024h		;2a5b   ; el dibujo del jugador: 0x24?
	jr c,balon_en_el_pie_2		;2a5d   ; si: adelante, a 0x2A61: su dibujo
	sub 020h		;2a5f   ; el dibujo del jugador - 0x20
balon_en_el_pie_2:
	ld l,a			;2a61   ; el dibujo del jugador, a L
	ld a,(iy+011h)		;2a62   ; su dibujo
	and 080h		;2a65   ; su dibujo: solo los bits de 0x80
	or l			;2a67   ; su dibujo, junto con el dibujo del jugador
	ld l,a			;2a68   ; su dibujo, a L
	and 03fh		;2a69   ; su dibujo: solo los bits de 0x3F
	bit 7,l		;2a6b   ; bit 7 de su dibujo?
	ld hl,02215h		;2a6d   ; columna, linea y dibujo del balon para cada figura
	jr z,balon_en_el_pie_3		;2a70   ; si: adelante, a 0x2A77
	sub 003h		;2a72   ; su dibujo - 3
	ld hl,02278h		;2a74   ; lo mismo con las figuras del reves
balon_en_el_pie_3:
	ld b,a			;2a77   ; su dibujo, a B
	add a,a			;2a78   ; su dibujo + su dibujo
	add a,b			;2a79   ; su dibujo + su dibujo + su dibujo
	add a,l			;2a7a   ; su dibujo + su dibujo + su dibujo + lo mismo con las figuras del reves
	ld l,a			;2a7b   ; su dibujo + su dibujo + su + lo mismo con las, a L
	ld a,h			;2a7c
	adc a,000h		;2a7d   ; A + 0, con el acarreo
	ld h,a			;2a7f
balon_sin_duenio:		; Junto a la ficha
	ld c,(iy+004h)		;2a80   ; su columna
	ld b,(iy+005h)		;2a83   ; su linea
	ld d,000h		;2a86
	jp suma_el_paso		;2a88   ; con el lado cambiado si va hacia la izquierda o hacia abajo

; ----------------------------------------------------------------------
; DATOS suelto_2A8B: Dos ceros y el principio de una instruccion cortada
;   0x2a8b..0x2a8e  (3 bytes)
DATA_suelto_2A8B:
	defb 000h,000h,032h	; 2a8b

; ======================================================================
; CODIGO 0x2a8e..0x2aac  (30 bytes)
; ======================================================================


rebote_con_un_jugador:		; A dos puntos de alguien cambia el sentido del balon; nadie la llama
	ld a,e			;2a8e
	sub 002h		;2a8f   ; A - 2
	cp c			;2a91
	jr nc,rebote_con_un_jugador_1		;2a92   ; no: adelante, a 0x2AAB: en un saque la camara va al sitio desde
	add a,004h		;2a94   ; A + 4
	cp c			;2a96
	jr c,rebote_con_un_jugador_1		;2a97   ; si: adelante, a 0x2AAB: en un saque la camara va al sitio desde
	ld a,d			;2a99
	sub 002h		;2a9a   ; A - 2
	cp b			;2a9c
	jr nc,rebote_con_un_jugador_1		;2a9d   ; no: adelante, a 0x2AAB: en un saque la camara va al sitio desde
	add a,004h		;2a9f   ; A + 4
	cp b			;2aa1
	jr c,rebote_con_un_jugador_1		;2aa2   ; si: adelante, a 0x2AAB: en un saque la camara va al sitio desde
	ld hl,01c98h		;2aa4   ; el sentido del balon
	ld a,002h		;2aa7   ; 2, para guardarloa en el sentido del balon
	xor (hl)			;2aa9   ; 2, comparado, bit a bit, con el sentido del balon
	ld (hl),a			;2aaa   ; lo guarda en el sentido del balon
rebote_con_un_jugador_1:
	ret			;2aab   ; fin de rebote_con_un_jugador

; ----------------------------------------------------------------------
; DATOS paso_del_balon: El ultimo, para la camara
;   0x2aac..0x2aae  (2 bytes)
DATA_paso_del_balon:
	defb 001h,000h	; 2aac

; ======================================================================
; CODIGO 0x2aae..0x2c11  (355 bytes)
; ======================================================================


mueve_la_camara:		; Sigue al balon, una casilla por vuelta a los lados
	ld a,(01cadh)		;2aae   ; en un saque la camara va al sitio desde el que se saca
	and a			;2ab1   ; es cero? (en un saque la camara va al sitio desde)
	jr nz,mueve_la_camara_1		;2ab2   ; no: adelante, a 0x2AC0: si la camara corre
	ld a,(01c97h)		;2ab4   ; lo que falta para seguir jugando
	and a			;2ab7   ; es cero? (lo que falta para seguir jugando)
	jr z,mueve_la_camara_1		;2ab8   ; si: adelante, a 0x2AC0: si la camara corre
	ld bc,(03ceeh)		;2aba   ; desde donde se saca
	ld e,001h		;2abe
mueve_la_camara_1:
	ld a,(03ce2h)		;2ac0   ; si la camara corre
	and a			;2ac3   ; es cero? (si la camara corre)
	jr z,camara_a_los_lados		;2ac4   ; si: hasta 0x38
	ld e,001h		;2ac6
	ld a,(03ce3h)		;2ac8   ; hacia donde corre la camara
camara_a_los_lados:		; Hasta 0x38
	ld hl,(011b9h)		;2acb   ; la columna de la camara
	ld a,c			;2ace   ; desde donde se saca, byte bajo, a A
	and 0feh		;2acf   ; desde donde se saca, byte bajo: solo los bits de 0xFE
	rra			;2ad1   ; desde donde se saca, byte bajo: a la derecha: el bit 0 sale al acarreo
	sub 00ch		;2ad2   ; desde donde se saca, byte bajo - 0x0C
	jr nc,camara_a_los_lados_1		;2ad4   ; no: adelante, a 0x2AD7
	xor a			;2ad6   ; A a cero, y sin acarreo
camara_a_los_lados_1:
	cp 038h		;2ad7   ; 0x38?
	jr c,camara_a_los_lados_2		;2ad9   ; si: adelante, a 0x2ADD
	ld a,038h		;2adb   ; 0x38, a comparar con la columna de la camara, byte bajo
camara_a_los_lados_2:
	cp l			;2add   ; 0x38, contra la columna de la camara, byte bajo
	jr z,camara_a_los_lados_3		;2ade   ; si: adelante, a 0x2AE5: la columna de la camara
	inc l			;2ae0   ; la columna de la camara, byte bajo + 1
	jr nc,camara_a_los_lados_3		;2ae1   ; no: adelante, a 0x2AE5: la columna de la camara
	dec l			;2ae3   ; la columna de la camara, byte bajo - 1
	dec l			;2ae4   ; la columna de la camara, byte bajo - 1
camara_a_los_lados_3:
	ld a,l			;2ae5   ; la columna de la camara, byte bajo, a A
	ld (011b9h),a		;2ae6   ; guarda la columna de la camara
	ld a,b			;2ae9   ; desde donde se saca, byte alto, a A
	and 0feh		;2aea   ; desde donde se saca, byte alto: solo los bits de 0xFE
	rra			;2aec   ; desde donde se saca, byte alto: a la derecha: el bit 0 sale al acarreo
	sub 00ch		;2aed   ; desde donde se saca, byte alto - 0x0C
	jp p,camara_a_lo_largo		;2aef   ; salta: hasta 0x68
	xor a			;2af2   ; A a cero, y sin acarreo
camara_a_lo_largo:		; Hasta 0x68
	cp 068h		;2af3   ; desde donde se saca, byte alto: 0x68?
	jr c,camara_a_lo_largo_1		;2af5   ; si: adelante, a 0x2AF9
	ld a,068h		;2af7   ; 0x68, a comparar con la columna de la camara, byte alto
camara_a_lo_largo_1:
	cp h			;2af9   ; 0x68, contra la columna de la camara, byte alto
	ld a,000h		;2afa
	jr z,camara_a_lo_largo_2		;2afc   ; si: adelante, a 0x2B03: si no se sale por arriba del campo
	ld a,e			;2afe
	jr nc,camara_a_lo_largo_2		;2aff   ; no: adelante, a 0x2B03: si no se sale por arriba del campo
	neg		;2b01   ; A, con el signo cambiado
camara_a_lo_largo_2:
	add a,h			;2b03   ; A + la columna de la camara, byte alto
	jp p,camara_a_lo_largo_3		;2b04   ; si no se sale por arriba del campo
	xor a			;2b07   ; A a cero, y sin acarreo
camara_a_lo_largo_3:
	cp 068h		;2b08   ; 0x68?
	jr c,camara_puesta		;2b0a   ; si: la linea de la camara
	ld a,068h		;2b0c   ; 0x68, para la camara mira la linea B
camara_puesta:		; La linea de la camara
	ld (011bah),a		;2b0e   ; la camara mira la linea B
	ret			;2b11   ; fin de camara_puesta
un_portero:		; La clase 1: sus dibujos, en 0x3E3A
	call anda		;2b12   ; suma el paso si no choca con nadie
	push bc			;2b15   ; guarda BC mientras llama a hacia_donde_mira
anima_al_portero:		; Que dibujo toca
	call hacia_donde_mira		;2b16   ; uno de cuatro lados, segun el rumbo de antes y el de ahora
	add a,a			;2b19   ; x 8: uno de cuatro lados
	add a,a			;2b1a   ; x 8: uno de cuatro lados
	add a,a			;2b1b   ; x 8: uno de cuatro lados
	ld d,a			;2b1c
	ld a,(ix+00ah)		;2b1d   ; el paso del dibujo
	and a			;2b20   ; es cero? (el paso del dibujo)
	jr z,anima_al_portero_2		;2b21   ; si: adelante, a 0x2B32: su jugada
	push af			;2b23   ; guarda A y banderas: hace falta para otra cosa (su rumbo)
	ld a,(ix+006h)		;2b24   ; su rumbo
	and 00fh		;2b27   ; su rumbo: solo los bits de 0x0F
	jr nz,anima_al_portero_1		;2b29   ; no: adelante, a 0x2B2E: el rumbo de la jugada
	ld a,(ix+007h)		;2b2b   ; hacia donde miraba
anima_al_portero_1:
	ld (ix+00ch),a		;2b2e   ; guarda el rumbo de la jugada
	pop af			;2b31   ; A y banderas otra vez: su jugada
anima_al_portero_2:
	ld c,a			;2b32
	ld a,(ix+008h)		;2b33   ; su jugada
	and a			;2b36   ; es cero? (su jugada)
	jr z,anima_al_portero_3		;2b37   ; si: adelante, a 0x2B41: su rumbo
	ld a,(ix+00ch)		;2b39   ; el rumbo de la jugada
	and 00fh		;2b3c   ; el rumbo de la jugada: solo los bits de 0x0F
	ld (ix+006h),a		;2b3e   ; guarda su rumbo
anima_al_portero_3:
	ld a,(ix+006h)		;2b41   ; su rumbo
	and a			;2b44   ; es cero? (su rumbo)
	ld a,c			;2b45
	jr z,anima_al_portero_4		;2b46   ; si: adelante, a 0x2B4E: su jugada
	inc a			;2b48
	and 007h		;2b49   ; A: solo los bits de 7
	ld (ix+00ah),a		;2b4b   ; guarda el paso del dibujo
anima_al_portero_4:
	ld c,a			;2b4e
	or d			;2b4f
	ld d,a			;2b50
	ld a,(ix+008h)		;2b51   ; su jugada
	and a			;2b54   ; es cero? (su jugada)
	ld b,a			;2b55
	ld a,(ix+001h)		;2b56   ; su clase
	rlca			;2b59   ; los bits altos, abajo: su clase
	ld a,b			;2b5a
	adc a,a			;2b5b
	add a,a			;2b5c   ; la jugada y el equipo, por 8
	add a,a			;2b5d   ; por 8
	add a,a			;2b5e   ; 32 dibujos por jugada
	ld l,a			;2b5f
	ld h,000h		;2b60   ; H a cero, para multiplicar solo L
	ld c,d			;2b62
	ld b,h			;2b63   ; H a cero, para multiplicar solo L, a B
	add hl,hl			;2b64   ; x 4: 32 dibujos por jugada
	add hl,hl			;2b65   ; x 4: 32 dibujos por jugada
	add hl,bc			;2b66   ; HL + BC
	ld bc,03e3ah		;2b67
	add hl,bc			;2b6a   ; HL + cuatro jugadas de cada equipo
	ld a,(ix+006h)		;2b6b   ; su rumbo
	and 00fh		;2b6e   ; su rumbo: solo los bits de 0x0F
	jr z,anima_al_portero_5		;2b70   ; si: adelante, a 0x2B75: si lleva la flecha
	ld (ix+007h),a		;2b72   ; guarda hacia donde miraba
anima_al_portero_5:
	ld a,(ix+00bh)		;2b75   ; si lleva la flecha
	and a			;2b78   ; es cero? (si lleva la flecha)
	jr z,anima_al_portero_7		;2b79   ; si: adelante, a 0x2B8B: su rumbo
	bit 7,(ix+001h)		;2b7b   ; es del segundo equipo?
	jr z,anima_al_portero_6		;2b7f   ; no: adelante, a 0x2B87: la ficha con la segunda flecha
	ld (02c11h),ix		;2b81   ; guarda la ficha con la primera flecha
	jr anima_al_portero_7		;2b85   ; adelante, a 0x2B8B: su rumbo
anima_al_portero_6:
	ld (02c13h),ix		;2b87   ; guarda la ficha con la segunda flecha
anima_al_portero_7:
	ld a,(ix+006h)		;2b8b   ; su rumbo
	and 01fh		;2b8e   ; su rumbo: solo los bits de 0x1F
	jr nz,anima_al_portero_10		;2b90   ; no: adelante, a 0x2BAE: el paso del dibujo, a cero
	ld a,(03cf0h)		;2b92   ; si se espera a que saque
	and a			;2b95   ; es cero? (si se espera a que saque)
	jr nz,anima_al_portero_8		;2b96   ; no: adelante, a 0x2BA7: su dibujo
	ld a,(02ff7h)		;2b98   ; si estan desfilando
	and a			;2b9b   ; es cero? (si estan desfilando)
	jr nz,anima_al_portero_8		;2b9c   ; no: adelante, a 0x2BA7: su dibujo
	ld a,(ix+001h)		;2b9e   ; su clase
	and 080h		;2ba1   ; su clase: solo los bits de 0x80
	xor 09dh		;2ba3   ; su clase, con los bits de 0x9D del reves
	jr anima_al_portero_9		;2ba5   ; adelante, a 0x2BAA
anima_al_portero_8:
	ld a,(ix+011h)		;2ba7   ; su dibujo
anima_al_portero_9:
	pop bc			;2baa   ; BC otra vez, como en 0x2B15
	jp guarda_la_ficha		;2bab   ; dibujo, columna y linea nuevos
anima_al_portero_10:
	ld a,(hl)			;2bae   ; lee el byte que toca
	cp 0ffh		;2baf   ; es 0xFF?
	jr nz,anima_al_portero_11		;2bb1   ; no: adelante, a 0x2BC9
	ld (ix+00ah),000h		;2bb3   ; el paso del dibujo, a cero
	ld (ix+008h),000h		;2bb7   ; su jugada, a cero
	ld a,(ix+00ch)		;2bbb   ; el rumbo de la jugada
	and 00fh		;2bbe   ; el rumbo de la jugada: solo los bits de 0x0F
	ld (ix+006h),a		;2bc0   ; guarda su rumbo
	ld (ix+00ch),a		;2bc3   ; guarda el rumbo de la jugada
	jp anima_al_portero		;2bc6   ; que dibujo toca
anima_al_portero_11:
	pop bc			;2bc9   ; saca BC, que se guardo antes de llegar aqui
	jp guarda_la_ficha		;2bca   ; dibujo, columna y linea nuevos
flechas_de_los_que_mandan:		; Una vuelta de cada dos
	ld hl,02c16h		;2bcd   ; la cuenta de las flechas
	inc (hl)			;2bd0   ; la cuenta de las flechas + 1
	bit 1,(hl)		;2bd1   ; bit 1 de la cuenta de las flechas?
	ret z			;2bd3   ; sale de flechas_de_los_que_mandan si es cero
	ld ix,(02c11h)		;2bd4   ; la ficha con la primera flecha
	ld a,008h		;2bd8
	ex af,af'			;2bda   ; guarda A en el otro juego: encima del jugador que se maneja
	call una_flecha		;2bdb   ; encima del jugador que se maneja
	ld ix,(02c13h)		;2bde   ; la ficha con la segunda flecha
	ld a,007h		;2be2
	ex af,af'			;2be4   ; recupera el A guardado: encima del jugador que se maneja
	call una_flecha		;2be5   ; encima del jugador que se maneja
	ret			;2be8   ; fin de flechas_de_los_que_mandan
una_flecha:		; Encima del jugador que se maneja; ninguna si no hay
	ld a,(ix+000h)		;2be9   ; de que color va
	cp 0ffh		;2bec   ; es 0xFF? (de que color va)
	ret z			;2bee   ; sale de una_flecha si es igual (de que color va)
	ld a,(ix+004h)		;2bef   ; su columna
	add a,0fch		;2bf2   ; su columna + 0xFC
	ld c,a			;2bf4   ; su columna, a C
	ld a,(ix+005h)		;2bf5   ; su linea
	bit 7,(ix+001h)		;2bf8   ; es del segundo equipo?
	ld b,004h		;2bfc
	ld e,03fh		;2bfe
	jr z,pinta_la_flecha		;2c00   ; si: solo con el juego en marcha
	ld e,0beh		;2c02
	ld b,0f9h		;2c04
pinta_la_flecha:		; Solo con el juego en marcha
	add a,b			;2c06   ; su linea + B
	ld b,a			;2c07
	ld a,(01c97h)		;2c08   ; lo que falta para seguir jugando
	and a			;2c0b   ; es cero? (lo que falta para seguir jugando)
	ld a,e			;2c0c
	jp z,pinta_una_figura		;2c0d   ; si: la figura A en la columna C y la linea B
	ret			;2c10   ; fin de pinta_la_flecha

; ----------------------------------------------------------------------
; DATOS fichas_con_flecha: Las dos y sus cuentas
;   0x2c11..0x2c18  (7 bytes)
DATA_fichas_con_flecha:
	defb 000h,000h,000h,000h,0ffh,000h,001h	; 2c11

; ======================================================================
; CODIGO 0x2c18..0x2ff5  (989 bytes)
; ======================================================================


pinta_las_figuras:		; Las 27 fichas y, si se ven, las porterias
	ld ix,01cb2h		;2c18   ; la ficha de la sombra
	ld b,01bh		;2c1c   ; 27 vueltas
pinta_las_figuras_1:
	push bc			;2c1e   ; guarda BC mientras llama a pinta_una_figura
	ld a,(ix+009h)		;2c1f   ; sus tarjetas, o si se ve
	bit 7,a		;2c22   ; bit 7 de sus tarjetas, o si se ve?
	jr nz,figura_siguiente		;2c24   ; si: 25 bytes mas alla
	ld c,(ix+004h)		;2c26   ; su columna
	ld b,(ix+005h)		;2c29   ; su linea
	ld a,b			;2c2c   ; su linea, a A
	add a,0fdh		;2c2d   ; su linea + 0xFD
	ld b,a			;2c2f   ; su linea, a B
	ld a,c			;2c30   ; su columna, a A
	add a,0fch		;2c31   ; su columna + 0xFC
	ld c,a			;2c33   ; su columna, a C
	ld a,(ix+001h)		;2c34   ; su clase
	cp 00eh		;2c37   ; su clase: 0x0E?
	jr z,figura_siguiente		;2c39   ; si: 25 bytes mas alla
	and a			;2c3b   ; es cero? (su clase)
	jp z,08bd4h		;2c3c   ; si: con tres sprites, menos junto a las porterias, para que lo tape la red
figura_en_la_copia:		; La que no va con sprites
	ld a,(ix+000h)		;2c3f   ; de que color va
	ex af,af'			;2c42   ; guarda A en el otro juego: su dibujo
	ld a,(ix+011h)		;2c43   ; su dibujo
	push ix		;2c46   ; guarda IX mientras llama a pinta_una_figura
	call pinta_una_figura		;2c48   ; la figura A en la columna C y la linea B
	pop ix		;2c4b   ; IX otra vez, como en 0x2C46
figura_siguiente:		; 25 bytes mas alla
	ld bc,00019h		;2c4d   ; 25: para sumarlo
	add ix,bc		;2c50   ; IX, 25 mas: a lo que sigue
	pop bc			;2c52   ; BC otra vez: si el balon va por alto
	djnz pinta_las_figuras_1		;2c53   ; repite desde 0x2C1E, 27 vueltas: sus tarjetas, o si se ve
	ld a,(01cach)		;2c55   ; si el balon va por alto
	and a			;2c58   ; es cero? (si el balon va por alto)
	jp nz,flechas_de_los_que_mandan		;2c59   ; no: una vuelta de cada dos
	ld a,(03cedh)		;2c5c   ; si el balon iba por alto al pararse
	and a			;2c5f   ; es cero? (si el balon iba por alto al pararse)
	jp nz,flechas_de_los_que_mandan		;2c60   ; no: una vuelta de cada dos
	ld a,(03ce5h)		;2c63   ; el tipo de saque
	cp 001h		;2c66   ; el tipo de saque: 1?
	jp z,flechas_de_los_que_mandan		;2c68   ; si: una vuelta de cada dos
	ld a,(09776h)		;2c6b   ; si juegan dos
	and a			;2c6e   ; es cero? (si juegan dos)
	ld a,006h		;2c6f
	jr nz,porteria_de_arriba		;2c71   ; no: cinco trozos de red
	ld a,(09777h)		;2c73   ; en un partido de uno, la red cambia con el color elegido
	and a			;2c76   ; es cero? (en un partido de uno)
	ld a,006h		;2c77
	jr z,porteria_de_arriba		;2c79   ; si: cinco trozos de red
	ld a,002h		;2c7b
porteria_de_arriba:		; Cinco trozos de red
	ld b,a			;2c7d
	ld a,(01f41h)		;2c7e   ; la linea del balon
	cp 012h		;2c81   ; se ve la porteria de arriba
	jr nc,porteria_de_abajo		;2c83   ; no: los mismos, al otro lado
	ld a,b			;2c85
	ld b,008h		;2c86
	ld c,043h		;2c88
	push af			;2c8a   ; guarda A y banderas mientras llama a pinta_una_figura
	ex af,af'			;2c8b   ; guarda A en el otro juego: la figura A en la columna C y la linea B
	ld a,0bdh		;2c8c
	call pinta_una_figura		;2c8e   ; la figura A en la columna C y la linea B
	ld b,008h		;2c91
	ld c,049h		;2c93
	pop af			;2c95   ; A y banderas otra vez: la figura A en la columna C y la linea B
	push af			;2c96   ; guarda A y banderas mientras llama a pinta_una_figura
	ex af,af'			;2c97   ; recupera el A guardado: la figura A en la columna C y la linea B
	ld a,0bdh		;2c98
	call pinta_una_figura		;2c9a   ; la figura A en la columna C y la linea B
	ld b,008h		;2c9d
	ld c,04fh		;2c9f
	pop af			;2ca1   ; A y banderas otra vez: la figura A en la columna C y la linea B
	push af			;2ca2   ; guarda A y banderas mientras llama a pinta_una_figura
	ex af,af'			;2ca3   ; guarda A en el otro juego: la figura A en la columna C y la linea B
	ld a,0bdh		;2ca4
	call pinta_una_figura		;2ca6   ; la figura A en la columna C y la linea B
	ld b,008h		;2ca9
	ld c,055h		;2cab
	pop af			;2cad   ; A y banderas otra vez: la figura A en la columna C y la linea B
	push af			;2cae   ; guarda A y banderas mientras llama a pinta_una_figura
	ex af,af'			;2caf   ; recupera el A guardado: la figura A en la columna C y la linea B
	ld a,0bdh		;2cb0
	call pinta_una_figura		;2cb2   ; la figura A en la columna C y la linea B
	ld b,008h		;2cb5
	ld c,057h		;2cb7
	pop af			;2cb9   ; A y banderas otra vez: la figura A en la columna C y la linea B
	ex af,af'			;2cba   ; guarda A en el otro juego: la figura A en la columna C y la linea B
	ld a,0bdh		;2cbb
	call pinta_una_figura		;2cbd   ; la figura A en la columna C y la linea B
	jr porteria_de_abajo_1		;2cc0   ; adelante, a 0x2D01: una vuelta de cada dos
porteria_de_abajo:		; Los mismos, al otro lado
	cp 0eeh		;2cc2   ; la linea del balon: 0xEE?
	jr c,porteria_de_abajo_1		;2cc4   ; si: adelante, a 0x2D01: una vuelta de cada dos
	ld a,b			;2cc6
	ld b,0f0h		;2cc7
	ld c,043h		;2cc9
	push af			;2ccb   ; guarda A y banderas mientras llama a pinta_una_figura
	ex af,af'			;2ccc   ; guarda A en el otro juego: la figura A en la columna C y la linea B
	ld a,03dh		;2ccd
	call pinta_una_figura		;2ccf   ; la figura A en la columna C y la linea B
	ld b,0f0h		;2cd2
	ld c,049h		;2cd4
	pop af			;2cd6   ; A y banderas otra vez: la figura A en la columna C y la linea B
	push af			;2cd7   ; guarda A y banderas mientras llama a pinta_una_figura
	ex af,af'			;2cd8   ; recupera el A guardado: la figura A en la columna C y la linea B
	ld a,03dh		;2cd9
	call pinta_una_figura		;2cdb   ; la figura A en la columna C y la linea B
	ld b,0f0h		;2cde
	ld c,04fh		;2ce0
	pop af			;2ce2   ; A y banderas otra vez: la figura A en la columna C y la linea B
	push af			;2ce3   ; guarda A y banderas mientras llama a pinta_una_figura
	ex af,af'			;2ce4   ; guarda A en el otro juego: la figura A en la columna C y la linea B
	ld a,03dh		;2ce5
	call pinta_una_figura		;2ce7   ; la figura A en la columna C y la linea B
	ld b,0f0h		;2cea
	ld c,055h		;2cec
	pop af			;2cee   ; A y banderas otra vez: la figura A en la columna C y la linea B
	push af			;2cef   ; guarda A y banderas mientras llama a pinta_una_figura
	ex af,af'			;2cf0   ; recupera el A guardado: la figura A en la columna C y la linea B
	ld a,03dh		;2cf1
	call pinta_una_figura		;2cf3   ; la figura A en la columna C y la linea B
	ld b,0f0h		;2cf6
	ld c,057h		;2cf8
	pop af			;2cfa   ; A y banderas otra vez: la figura A en la columna C y la linea B
	ex af,af'			;2cfb   ; guarda A en el otro juego: la figura A en la columna C y la linea B
	ld a,03dh		;2cfc
	call pinta_una_figura		;2cfe   ; la figura A en la columna C y la linea B
porteria_de_abajo_1:
	jp flechas_de_los_que_mandan		;2d01   ; una vuelta de cada dos
choca_con_alguien:		; Con acarreo, el sitio esta ocupado; y si iba por el suelo, lo derriba
	ld a,(02ff7h)		;2d04   ; en el desfile nadie choca
	and a			;2d07   ; es cero? (en el desfile nadie choca)
	ret nz			;2d08   ; sale de choca_con_alguien si no es cero: en el desfile nadie choca
	ld a,(01c97h)		;2d09   ; con el juego parado, tampoco
	and a			;2d0c   ; es cero? (con el juego parado, tampoco)
	ret nz			;2d0d   ; sale de choca_con_alguien si no es cero: con el juego parado, tampoco
	ld a,(ix+001h)		;2d0e   ; su clase
	and 07fh		;2d11   ; los jueces no chocan con nadie
	cp 00bh		;2d13   ; su clase: 0x0B?
	ret nc			;2d15   ; sale de choca_con_alguien si es mayor o igual (los jueces no chocan con nadie)
	ld a,(01caeh)		;2d16   ; lo que queda de celebracion
	and a			;2d19   ; es cero? (lo que queda de celebracion)
	ret nz			;2d1a   ; sale de choca_con_alguien si no es cero: lo que queda de celebracion
	ld iy,01ccbh		;2d1b   ; la ficha del primer portero
	xor a			;2d1f   ; el acarreo de este otro juego de banderas dira si ha chocado
	ex af,af'			;2d20   ; guarda A en el otro juego
	push de			;2d21   ; guarda DE: hace falta para otra cosa
	exx			;2d22   ; cambia al otro juego de registros
	ld d,016h		;2d23
	exx			;2d25   ; vuelve a los de antes
choca_con_este:		; Cuatro de lado y cuatro o dos de largo
	push iy		;2d26   ; IY pasa a DE
	pop de			;2d28   ; y ya esta en DE
	push ix		;2d29   ; IX pasa a HL
	pop hl			;2d2b   ; y ya esta en HL
	ld a,l			;2d2c
	cp e			;2d2d
	jr nz,choca_con_este_1		;2d2e   ; no: adelante, a 0x2D34: su columna
	ld a,h			;2d30
	cp d			;2d31
	jr z,el_siguiente_que_estorba		;2d32   ; si: los 22
choca_con_este_1:
	ld a,(iy+004h)		;2d34   ; su columna
	sub 004h		;2d37   ; su columna - 4
	cp c			;2d39   ; su columna, contra C
	jr nc,el_siguiente_que_estorba		;2d3a   ; no: los 22
	add a,008h		;2d3c   ; su columna + 8
	cp c			;2d3e   ; su columna, contra C
	jr c,el_siguiente_que_estorba		;2d3f   ; si: los 22
	ld a,(iy+005h)		;2d41   ; su linea
	sub 004h		;2d44   ; su linea - 4
	cp b			;2d46   ; su linea, contra B
	jr nc,el_siguiente_que_estorba		;2d47   ; no: los 22
	add a,006h		;2d49   ; su linea + 6
	cp b			;2d4b   ; su linea, contra B
	jr c,el_siguiente_que_estorba		;2d4c   ; si: los 22
	ld (03cf5h),iy		;2d4e   ; guarda la ficha del que la recibio
	ex af,af'			;2d52   ; guarda A en el otro juego
	scf			;2d53   ; acarreo: choca_con_este dice que no
	ex af,af'			;2d54   ; recupera el A guardado
el_siguiente_que_estorba:		; Los 22
	ld de,00019h		;2d55   ; 25: para sumarlo
	add iy,de		;2d58   ; IY, 25 mas: a lo que sigue
	exx			;2d5a   ; cambia al otro juego de registros: solo derriba quien va por el suelo
	dec d			;2d5b   ; 25: para sumarlo, byte alto - 1
	exx			;2d5c   ; vuelve a los de antes: solo derriba quien va por el suelo
	jr nz,choca_con_este		;2d5d   ; solo derriba quien va por el suelo
	pop de			;2d5f   ; DE otra vez: su jugada
	ld a,(ix+008h)		;2d60   ; su jugada
	cp 001h		;2d63   ; su jugada: 1?
	jp nz,choque_mirado		;2d65   ; no: las banderas dicen si el sitio estaba ocupado
	ex af,af'			;2d68   ; guarda A en el otro juego: el paso del dibujo
	jp nc,choque_mirado		;2d69   ; no: las banderas dicen si el sitio estaba ocupado
	ld a,(ix+00ah)		;2d6c   ; el paso del dibujo
	cp 004h		;2d6f   ; y solo en el cuarto dibujo de la entrada
	jp nz,choque_mirado		;2d71   ; no: las banderas dicen si el sitio estaba ocupado
	ld (03cf3h),ix		;2d74   ; guarda la ficha del que hizo la falta
	ld iy,(03cf5h)		;2d78   ; el caido
	ld (iy+008h),003h		;2d7c   ; su jugada: 3
	ld (iy+00ah),000h		;2d80   ; el paso del dibujo, a cero
	ld a,(ix+00ch)		;2d84   ; cae hacia donde iba el otro
	ld (iy+006h),a		;2d87   ; guarda su rumbo
	ld a,(ix+001h)		;2d8a   ; su clase
	and 00fh		;2d8d   ; su clase: solo los bits de 0x0F
	cp 001h		;2d8f   ; su clase: 1?
	jr z,derribo_sin_falta		;2d91   ; un portero nunca hace falta
	bit 7,(ix+001h)		;2d93   ; es del segundo equipo?
	jr z,derribo_del_primer_equipo		;2d97   ; no: mira de que equipo es el caido
	bit 7,(iy+001h)		;2d99   ; es del segundo equipo?
	jr z,falta_del_segundo_equipo		;2d9d   ; no: solo se pita si se ve en la pantalla
derribo_sin_falta:		; El portero, o contra alguien de su equipo
	ld (ix+008h),001h		;2d9f   ; su jugada: 1
	ld (ix+00ah),000h		;2da3   ; del mismo equipo: no hay falta, pero al suelo va igual
	jp choque_mirado		;2da7   ; las banderas dicen si el sitio estaba ocupado
falta_del_segundo_equipo:		; Solo se pita si se ve en la pantalla
	push hl			;2daa   ; guarda HL: se saca mas adelante, en otra parte
	push de			;2dab   ; guarda DE: se saca mas adelante, en otra parte
	push bc			;2dac   ; guarda BC: se saca mas adelante, en otra parte
	ld a,(ix+004h)		;2dad   ; desde aqui mira si el sitio se ve: lo que cae fuera de la pantalla no se pita
	add a,008h		;2db0   ; desde aqui mira si el sitio se ve + 8
	ld d,a			;2db2   ; desde aqui mira si el sitio se ve, a D
	ld a,(011b9h)		;2db3   ; la columna de la camara
	add a,a			;2db6   ; x 2: la columna de la camara
	cp d			;2db7   ; a la izquierda de lo que se ve
	jp nc,falta_mirada		;2db8   ; no: saca lo apartado
	add a,040h		;2dbb   ; la columna de la camara + la columna de la camara + 0x40
	cp d			;2dbd   ; la columna de la camara + la columna de, contra desde aqui mira si el sitio se ve
	jr c,falta_mirada		;2dbe   ; si: saca lo apartado
	ld a,(ix+005h)		;2dc0   ; su linea
	ld d,a			;2dc3   ; su linea, a D
	ld a,(011bah)		;2dc4   ; la linea de la camara
	add a,a			;2dc7   ; x 2: la linea de la camara
	add a,0f8h		;2dc8   ; la linea de la camara + la linea de la camara + 0xF8
	cp d			;2dca   ; la linea de la camara + la linea de la, contra su linea
	jr nc,falta_mirada		;2dcb   ; no: saca lo apartado
	add a,040h		;2dcd   ; la linea de la camara + la linea de la camara + 0x40
	cp d			;2dcf   ; la linea de la camara + la linea de la, contra su linea
	jr c,falta_mirada		;2dd0   ; si: saca lo apartado
	ld a,001h		;2dd2   ; hay falta
	ld (03cf2h),a		;2dd4   ; guarda si ha habido falta
	call que_tarjeta_toca		;2dd7   ; la primera, aviso
	ld e,c			;2dda
	ld d,b			;2ddb
	exx			;2ddc   ; cambia al otro juego de registros: el rumbo obligado del saque
	ld d,084h		;2ddd
	ld e,002h		;2ddf
	ld l,008h		;2de1   ; el rumbo obligado del saque
	ld c,003h		;2de3
	exx			;2de5   ; vuelve a los de antes: lo mismo, con el tipo en A
	call para_el_juego		;2de6   ; lo mismo, con el tipo en A
	jr falta_mirada		;2de9   ; saca lo apartado
derribo_del_primer_equipo:		; Mira de que equipo es el caido
	bit 7,(iy+001h)		;2deb   ; es del segundo equipo?
	jr nz,falta_del_primer_equipo		;2def   ; si: solo se pita si se ve en la pantalla
	ld (ix+008h),001h		;2df1   ; su jugada: 1
	ld (ix+00ah),000h		;2df5   ; el paso del dibujo, a cero
	jr choque_mirado		;2df9   ; las banderas dicen si el sitio estaba ocupado
falta_del_primer_equipo:		; Solo se pita si se ve en la pantalla
	push hl			;2dfb   ; guarda HL mientras llama a que_tarjeta_toca y para_el_juego
	push de			;2dfc   ; guarda DE mientras llama a que_tarjeta_toca y para_el_juego
	push bc			;2dfd   ; guarda BC mientras llama a que_tarjeta_toca y para_el_juego
	ld a,(ix+004h)		;2dfe   ; lo mismo para el otro equipo
	add a,008h		;2e01   ; lo mismo para el otro equipo + 8
	ld d,a			;2e03   ; lo mismo para el otro equipo, a D
	ld a,(011b9h)		;2e04   ; la columna de la camara
	add a,a			;2e07   ; x 2: la columna de la camara
	cp d			;2e08   ; a la izquierda de lo que se ve
	jr nc,falta_mirada		;2e09   ; no: saca lo apartado
	add a,040h		;2e0b   ; la columna de la camara + la columna de la camara + 0x40
	cp d			;2e0d   ; la columna de la camara + la columna de, contra lo mismo para el otro equipo
	jr c,falta_mirada		;2e0e   ; si: saca lo apartado
	ld a,(ix+005h)		;2e10   ; su linea
	ld d,a			;2e13   ; su linea, a D
	ld a,(011bah)		;2e14   ; la linea de la camara
	add a,a			;2e17   ; x 2: la linea de la camara
	add a,0f8h		;2e18   ; la linea de la camara + la linea de la camara + 0xF8
	cp d			;2e1a   ; la linea de la camara + la linea de la, contra su linea
	jr nc,falta_mirada		;2e1b   ; no: saca lo apartado
	add a,040h		;2e1d   ; la linea de la camara + la linea de la camara + 0x40
	cp d			;2e1f   ; la linea de la camara + la linea de la, contra su linea
	jr c,falta_mirada		;2e20   ; si: saca lo apartado
	ld a,001h		;2e22   ; 1, para si ha habido falta
	ld (03cf2h),a		;2e24   ; guarda si ha habido falta
	ld e,c			;2e27
	ld d,b			;2e28
	call que_tarjeta_toca		;2e29   ; la primera, aviso
	exx			;2e2c   ; cambia al otro juego de registros
	ld d,004h		;2e2d
	ld e,002h		;2e2f
	ld l,004h		;2e31
	ld c,003h		;2e33
	exx			;2e35   ; vuelve a los de antes: lo mismo, con el tipo en A
	call para_el_juego		;2e36   ; lo mismo, con el tipo en A
falta_mirada:		; Saca lo apartado
	pop bc			;2e39   ; BC otra vez, como en 0x2DFD
	pop de			;2e3a   ; DE otra vez, como en 0x2DFC
	pop hl			;2e3b   ; HL otra vez, como en 0x2DFB
	ex af,af'			;2e3c   ; guarda A en el otro juego
	xor a			;2e3d   ; A a cero, y sin acarreo
choque_mirado:		; Las banderas dicen si el sitio estaba ocupado
	ex af,af'			;2e3e   ; guarda A en el otro juego
	ret			;2e3f   ; fin de choque_mirado
que_tarjeta_toca:		; La primera, aviso; la segunda, amarilla; la tercera, roja
	exx			;2e40   ; las faltas que lleva
	ld a,(ix+009h)		;2e41   ; sus tarjetas, o si se ve
	cp 001h		;2e44   ; sus tarjetas, o si se ve: 1?
	jr c,primera_falta		;2e46   ; si: aviso
	jr z,segunda_falta		;2e48   ; si: amarilla
	ld h,005h		;2e4a   ; la tercera: roja, y no vuelve a salir
	ld a,0ffh		;2e4c
	jr apunta_la_tarjeta		;2e4e   ; lo que llevara el que la hace
primera_falta:		; Aviso
	ld h,004h		;2e50   ; solo aviso: el arbitro levanta el brazo
	ld a,001h		;2e52
	jr apunta_la_tarjeta		;2e54   ; lo que llevara el que la hace
segunda_falta:		; Amarilla
	ld h,006h		;2e56   ; amarilla
	ld a,002h		;2e58   ; 2, para la tarjeta que le toca
apunta_la_tarjeta:		; Lo que llevara el que la hace
	ld (03cf7h),a		;2e5a   ; guarda la tarjeta que le toca
	exx			;2e5d   ; cambia al otro juego de registros
	ret			;2e5e   ; fin de apunta_la_tarjeta
el_desfile:		; Los equipos salen, forman y van a su sitio; cualquier tecla lo salta
	ld a,0ffh		;2e5f   ; 0xFF, para si se ve el arbitro
	ld (01f2ch),a		;2e61   ; guarda si se ve el arbitro
	ld (01efah),a		;2e64   ; guarda si se ve un linea
	ld (01f13h),a		;2e67   ; guarda si se ve el otro linea
	ld hl,038e4h		;2e6a   ; la formacion de juego
	call coloca_a_todos		;2e6d   ; las 26 posiciones de HL
	ld de,038e4h		;2e70   ; la formacion de juego
	ld hl,03880h		;2e73   ; las zonas de los 22
	call reparte_zonas_y_sitios		;2e76   ; el rectangulo de HL y el sitio de la pila
	ld hl,06838h		;2e79
	ld (011b9h),hl		;2e7c   ; guarda la columna de la camara
	ld hl,0208fh		;2e7f
	ld (01f49h),hl		;2e82   ; guarda por donde va la trayectoria
baja_hasta_el_centro:		; La camara, hasta la mitad del campo
	xor a			;2e85   ; A a cero, para como va el balon
	ld (01f47h),a		;2e86   ; guarda como va el balon
	ld (01ca2h),a		;2e89   ; guarda que equipo tiene el balon
	call mueve_a_todos		;2e8c   ; las 26 fichas, cada una con la rutina de su clase
	ld l,050h		;2e8f
	ld h,080h		;2e91
	ld (01f40h),hl		;2e93   ; guarda la columna del balon
	call pinta_el_campo		;2e96   ; el trozo de campo que se ve, en la copia de la pantalla
	call pinta_las_figuras		;2e99   ; las 27 fichas y, si se ven, las porterias
	call a_la_pantalla		;2e9c   ; pide a la interrupcion que mande la escena y espera a que lo haga
	di			;2e9f   ; sin interrupciones mientras: las nueve filas
	call 09fb2h		;2ea0   ; las nueve filas
	ei			;2ea3   ; vuelven las interrupciones, y con ellas la musica
	jp nz,fin_del_desfile		;2ea4   ; no: A jugar
	ld a,(011bah)		;2ea7   ; la linea de la camara
	cp 040h		;2eaa   ; la linea de la camara: 0x40?
	jr nz,baja_hasta_el_centro		;2eac   ; no: la camara, hasta la mitad del campo
	ld hl,00000h		;2eae
	ld de,03948h		;2eb1   ; la formacion en fila
	call reparte_zonas_y_sitios		;2eb4   ; el rectangulo de HL y el sitio de la pila
	ld b,032h		;2eb7   ; 50 vueltas
en_fila:		; Cincuenta vueltas
	push bc			;2eb9   ; guarda BC mientras llama a van_andando_a_su_sitio y mueve_a_todos
	ld bc,00107h		;2eba
	call van_andando_a_su_sitio		;2ebd   ; todos, paso a paso, al que les toca
	call mueve_a_todos		;2ec0   ; las 26 fichas, cada una con la rutina de su clase
	call pinta_el_campo		;2ec3   ; el trozo de campo que se ve, en la copia de la pantalla
	call pinta_las_figuras		;2ec6   ; las 27 fichas y, si se ven, las porterias
	call a_la_pantalla		;2ec9   ; pide a la interrupcion que mande la escena y espera a que lo haga
	di			;2ecc   ; sin interrupciones mientras: las nueve filas
	call 09fb2h		;2ecd   ; las nueve filas
	ei			;2ed0   ; vuelven las interrupciones, y con ellas la musica
	pop bc			;2ed1   ; BC otra vez, como en 0x2EB9
	jp nz,fin_del_desfile		;2ed2   ; no: A jugar
	djnz en_fila		;2ed5   ; repite desde 0x2EB9, 50 vueltas: todos, paso a paso, al que les toca
	ld a,001h		;2ed7
	ld e,050h		;2ed9
	ld d,080h		;2edb
	ld iy,01cb2h		;2edd   ; la ficha de la sombra
	exx			;2ee1   ; cambia al otro juego de registros
	ld d,000h		;2ee2
	ld e,000h		;2ee4
	ld l,000h		;2ee6
	ld h,004h		;2ee8
	ld c,000h		;2eea
	exx			;2eec   ; vuelve a los de antes: para el juego
	call pide_un_saque		;2eed   ; para el juego
	ld hl,01cb2h		;2ef0   ; la ficha de la sombra
	ld (03cf5h),hl		;2ef3   ; guarda la ficha del que la recibio
	ld (03cf3h),hl		;2ef6   ; guarda la ficha del que hizo la falta
	ld hl,03880h		;2ef9   ; las zonas de los 22
	ld b,020h		;2efc   ; 32 vueltas
cada_uno_a_su_puesto:		; 32 vueltas
	push bc			;2efe   ; guarda BC mientras llama a reparte_zonas_y_sitios y van_andando_a_su_sitio
	ld de,03948h		;2eff   ; la formacion en fila
	call reparte_zonas_y_sitios		;2f02   ; el rectangulo de HL y el sitio de la pila
	ld ix,01dach		;2f05   ; la ficha del 9 del primer equipo
	ld (ix+017h),04ch		;2f09   ; la columna de su sitio: 0x4C
	ld (ix+018h),080h		;2f0d   ; la linea de su sitio: 0x80
	ld ix,01ebfh		;2f11   ; la ficha del 9 del segundo equipo
	ld (ix+017h),055h		;2f15   ; la columna de su sitio: 0x55
	ld (ix+018h),080h		;2f19   ; la linea de su sitio: 0x80
	ld bc,00107h		;2f1d
	call van_andando_a_su_sitio		;2f20   ; todos, paso a paso, al que les toca
	call pinta_al_juez_que_pita		;2f23   ; arbitro o linea, mientras dura la espera
	call mueve_a_todos		;2f26   ; las 26 fichas, cada una con la rutina de su clase
	call pinta_el_campo		;2f29   ; el trozo de campo que se ve, en la copia de la pantalla
	call pinta_las_figuras		;2f2c   ; las 27 fichas y, si se ven, las porterias
	call a_la_pantalla		;2f2f   ; pide a la interrupcion que mande la escena y espera a que lo haga
	ld hl,01c97h		;2f32   ; lo que falta para seguir jugando
	dec (hl)			;2f35   ; lo que falta para seguir jugando - 1
	ld a,(hl)			;2f36   ; lee lo que falta para seguir jugando
	dec a			;2f37   ; lo que falta para seguir jugando - 1
	jr nz,cada_uno_a_su_puesto_1		;2f38   ; no: adelante, a 0x2F3B: las nueve filas
	ld (hl),a			;2f3a   ; lo guarda en lo que falta para seguir jugando
cada_uno_a_su_puesto_1:
	di			;2f3b   ; sin interrupciones mientras: las nueve filas
	call 09fb2h		;2f3c   ; las nueve filas
	ei			;2f3f   ; vuelven las interrupciones, y con ellas la musica
	pop bc			;2f40   ; BC otra vez: el publico, voz B
	jr nz,fin_del_desfile		;2f41   ; no: A jugar
	djnz cada_uno_a_su_puesto		;2f43   ; repite desde 0x2EFE, 32 vueltas: la formacion en fila
	ld a,001h		;2f45
	ld de,0aa7ah		;2f47   ; el publico, voz B
	call 0a421h		;2f4a   ; borra la ficha de la voz A y le apunta la partitura DE
	inc a			;2f4d
	ld de,0aa8bh		;2f4e   ; el publico, voz C
	call 0a421h		;2f51   ; borra la ficha de la voz A y le apunta la partitura DE
	ld a,005h		;2f54   ; 5, para un codigo que nadie lee
	ld (011cch),a		;2f56   ; guarda un codigo que nadie lee
	ld de,03914h		;2f59   ; la formacion del centro
	call reparte_zonas_y_sitios		;2f5c   ; el rectangulo de HL y el sitio de la pila
	ld hl,0804ch		;2f5f
	ld (01dc3h),hl		;2f62   ; guarda el sitio del 9 del primer equipo
	ld b,028h		;2f65   ; 40 vueltas
ultimos_pasos:		; Cuarenta vueltas mas
	push bc			;2f67   ; guarda BC mientras llama a van_andando_a_su_sitio y mueve_a_todos
	ld bc,00484h		;2f68
	call van_andando_a_su_sitio		;2f6b   ; todos, paso a paso, al que les toca
	call mueve_a_todos		;2f6e   ; las 26 fichas, cada una con la rutina de su clase
	call pinta_el_campo		;2f71   ; el trozo de campo que se ve, en la copia de la pantalla
	call pinta_las_figuras		;2f74   ; las 27 fichas y, si se ven, las porterias
	call a_la_pantalla		;2f77   ; pide a la interrupcion que mande la escena y espera a que lo haga
	di			;2f7a   ; sin interrupciones mientras: las nueve filas
	call 09fb2h		;2f7b   ; las nueve filas
	ei			;2f7e   ; vuelven las interrupciones, y con ellas la musica
	pop bc			;2f7f   ; BC otra vez: lo que falta para seguir jugando
	jr nz,fin_del_desfile		;2f80   ; no: A jugar
	djnz ultimos_pasos		;2f82   ; repite desde 0x2F67, 40 vueltas: todos, paso a paso, al que les toca
fin_del_desfile:		; A jugar
	xor a			;2f84   ; A a cero, para lo que falta para seguir jugando
	ld (01c97h),a		;2f85   ; guarda lo que falta para seguir jugando
	ld (02ff7h),a		;2f88   ; guarda si estan desfilando
	ret			;2f8b   ; fin de fin_del_desfile
van_andando_a_su_sitio:		; Todos, paso a paso, al que les toca
	xor a			;2f8c   ; A a cero, para como va el balon
	ld (01f47h),a		;2f8d   ; guarda como va el balon
	ld (02ff5h),bc		;2f90   ; guarda los dibujos de los que llegan
	ld a,001h		;2f94   ; 1, para si estan desfilando
	ld (02ff7h),a		;2f96   ; guarda si estan desfilando
	ld ix,01ccbh		;2f99   ; la ficha del primer portero
	ld b,016h		;2f9d   ; 22 vueltas
	ld de,00019h		;2f9f
uno_que_anda:		; Hacia su sitio
	push bc			;2fa2   ; guarda BC: hace falta para otra cosa (la columna de su sitio)
	ld bc,00000h		;2fa3
	ld l,(ix+017h)		;2fa6   ; la columna de su sitio
	ld h,(ix+018h)		;2fa9   ; la linea de su sitio
	res 0,h		;2fac   ; quita el bit 0 de la linea de su sitio
	res 0,l		;2fae   ; quita el bit 0 de la columna de su sitio
	ld a,(ix+004h)		;2fb0   ; su columna
	res 0,a		;2fb3   ; quita el bit 0 de su columna
	cp l			;2fb5   ; su columna, contra la columna de su sitio
	jr z,uno_que_anda_a_lo_largo		;2fb6   ; si: arriba o abajo
	ld c,001h		;2fb8
	jr c,uno_que_anda_a_lo_largo		;2fba   ; si: arriba o abajo
	ld c,002h		;2fbc
uno_que_anda_a_lo_largo:		; Arriba o abajo
	ld a,(ix+005h)		;2fbe   ; su linea
	res 0,a		;2fc1   ; quita el bit 0 de su linea
	cp h			;2fc3   ; su linea, contra la linea de su sitio
	jr z,ha_llegado		;2fc4   ; si: mira al frente
	ld b,004h		;2fc6
	jr c,ha_llegado		;2fc8   ; si: mira al frente
	ld b,008h		;2fca
ha_llegado:		; Mira al frente
	ld a,b			;2fcc   ; BC es cero?
	or c			;2fcd   ; cero si los dos bytes de BC lo son
	ld (ix+006h),a		;2fce   ; guarda su rumbo
	and a			;2fd1   ; mira si A es cero
	jr nz,ha_llegado_3		;2fd2   ; no: adelante, a 0x2FEF
	ld hl,(02ff5h)		;2fd4   ; los dibujos de los que llegan
	ld a,(ix+001h)		;2fd7   ; su clase
	res 7,a		;2fda   ; quita el bit 7 de su clase
	cp 001h		;2fdc   ; su clase: 1?
	jr nz,ha_llegado_1		;2fde   ; no: adelante, a 0x2FE4: es del segundo equipo
	ld l,028h		;2fe0
	ld h,022h		;2fe2
ha_llegado_1:
	bit 7,(ix+001h)		;2fe4   ; es del segundo equipo?
	ld a,h			;2fe8
	jr nz,ha_llegado_2		;2fe9   ; no: adelante, a 0x2FEC: su dibujo
	ld a,l			;2feb
ha_llegado_2:
	ld (ix+011h),a		;2fec   ; guarda su dibujo
ha_llegado_3:
	add ix,de		;2fef   ; IX + DE
	pop bc			;2ff1   ; BC otra vez, como en 0x2FA2
	djnz uno_que_anda		;2ff2   ; repite desde 0x2FA2, 22 vueltas: la columna de su sitio
	ret			;2ff4   ; fin de ha_llegado

; ----------------------------------------------------------------------
; DATOS desfile: Los dibujos de quien llega y si estan desfilando
;   0x2ff5..0x2ff8  (3 bytes)
DATA_desfile:
	defb 000h,000h,000h	; 2ff5

; ======================================================================
; CODIGO 0x2ff8..0x367d  (1669 bytes)
; ======================================================================


aparta_a_la_gente:		; Nadie encima del que saca
	ld iy,01ccbh		;2ff8   ; la ficha del primer portero
	exx			;2ffc   ; cambia al otro juego de registros: su columna
	ld d,016h		;2ffd
	exx			;2fff   ; vuelve a los de antes: su columna
aparta_a_uno:		; Seis columnas a la izquierda del balon
	ld a,(iy+004h)		;3000   ; su columna
	sub 006h		;3003   ; su columna - 6
	cp c			;3005   ; su columna, contra C
	jr nc,aparta_a_uno_1		;3006   ; no: adelante, a 0x3020
	add a,00ch		;3008   ; su columna + 0x0C
	cp c			;300a   ; su columna, contra C
	jr c,aparta_a_uno_1		;300b   ; si: adelante, a 0x3020
	ld a,(iy+005h)		;300d   ; su linea
	sub 007h		;3010   ; su linea - 7
	cp b			;3012   ; su linea, contra B
	jr nc,aparta_a_uno_1		;3013   ; no: adelante, a 0x3020
	add a,00eh		;3015   ; su linea + 0x0E
	cp b			;3017   ; su linea, contra B
	jr c,aparta_a_uno_1		;3018   ; si: adelante, a 0x3020
	ld a,c			;301a
	sub 006h		;301b   ; A - 6
	ld (iy+004h),a		;301d   ; guarda su columna
aparta_a_uno_1:
	ld de,00019h		;3020   ; 25: para sumarlo
	add iy,de		;3023   ; IY, 25 mas: a lo que sigue
	exx			;3025   ; cambia al otro juego de registros
	dec d			;3026   ; 25: para sumarlo, byte alto - 1
	exx			;3027   ; vuelve a los de antes
	jr nz,aparta_a_uno		;3028   ; no: seis columnas a la izquierda del balon
	ret			;302a   ; fin de aparta_a_uno
quien_lleva_la_flecha:		; El mas cercano al balon de cada equipo, y quien lo tiene
	ld ix,(01c9eh)		;302b   ; la ficha del primero que lleva la flecha
	ld b,(ix+001h)		;302f   ; su clase
	ld (ix+006h),000h		;3032   ; su rumbo, a cero
	ld (ix+00bh),000h		;3036   ; si lleva la flecha, a cero
	ld ix,(01ca0h)		;303a   ; la ficha del segundo que lleva la flecha
	ld c,(ix+001h)		;303e   ; su clase
	ld (ix+006h),000h		;3041   ; su rumbo, a cero
	ld (ix+00bh),000h		;3045   ; si lleva la flecha, a cero
	push bc			;3049   ; guarda BC: hace falta para otra cosa (que equipo tiene el balon)
	exx			;304a   ; cambia al otro juego de registros: que equipo tiene el balon
	pop bc			;304b   ; BC otra vez: que equipo tiene el balon
	ld a,(01ca2h)		;304c   ; que equipo tiene el balon
	and a			;304f   ; es cero? (que equipo tiene el balon)
	jr nz,mira_el_area_de_abajo		;3050   ; no: con el balon ajeno dentro, solo cuenta el portero
	ld b,0ffh		;3052
mira_el_area_de_abajo:		; Con el balon ajeno dentro, solo cuenta el portero
	exx			;3054   ; cambia al otro juego de registros
	cp 002h		;3055   ; 2?
	jr nz,cuentan_los_once		;3057   ; no: todos
	exx			;3059   ; vuelve a los de antes: con el balon del otro en el area
	ld b,c			;305a
	exx			;305b   ; cambia al otro juego de registros: con el balon del otro en el area
	ld a,(ix+004h)		;305c   ; con el balon del otro en el area, la flecha pasa al portero
	cp 02ch		;305f   ; con el balon del otro en el area: 0x2C?
	jr c,cuentan_los_once		;3061   ; si: todos
	cp 078h		;3063   ; con el balon del otro en el area: 0x78?
	jr nc,cuentan_los_once		;3065   ; no: todos
	ld a,(ix+005h)		;3067   ; su linea
	cp 0d8h		;306a   ; su linea: 0xD8?
	jr c,cuentan_los_once		;306c   ; si: todos
	cp 0ebh		;306e   ; su linea: 0xEB?
	jr nc,cuentan_los_once		;3070   ; no: todos
	ld a,001h		;3072
	jr busca_al_mas_cercano		;3074   ; del primer equipo
cuentan_los_once:		; Todos
	ld a,00bh		;3076   ; 0x0B, para el numero del que tiene el balon
	ex af,af'			;3078   ; guarda A en el otro juego: el numero del que tiene el balon
	exx			;3079   ; cambia al otro juego de registros: el numero del que tiene el balon
	ld a,b			;307a
	ld (01ca3h),a		;307b   ; guarda el numero del que tiene el balon
	cp 0ffh		;307e   ; es 0xFF?
	jr z,cuentan_los_once_1		;3080   ; si: adelante, a 0x3085: la ficha del primer portero
	ld (01ca4h),a		;3082   ; guarda el numero del ultimo que la ha tocado
cuentan_los_once_1:
	exx			;3085   ; vuelve a los de antes: la ficha del primer portero
	ex af,af'			;3086   ; recupera el A guardado: la ficha del primer portero
busca_al_mas_cercano:		; Del primer equipo
	ld ix,01ccbh		;3087   ; la ficha del primer portero
	ld iy,01ccbh		;308b   ; la ficha del primer portero
	ld hl,0ffffh		;308f
distancia_al_balon:		; Columnas y lineas, sumadas
	push af			;3092   ; guarda A y banderas: se saca mas adelante, en otra parte
	ld de,(01f40h)		;3093   ; la columna del balon
	ld a,(ix+005h)		;3097   ; su linea
	sub d			;309a   ; su linea - la columna del balon, byte alto
	jr nc,distancia_al_balon_1		;309b   ; no: adelante, a 0x309F: su columna
	neg		;309d   ; su linea - la columna del balon, con el signo cambiado
distancia_al_balon_1:
	ld b,a			;309f   ; su linea - la columna del balon, a B
	ld a,(ix+004h)		;30a0   ; su columna
	sub e			;30a3   ; su columna - la columna del balon, byte bajo
	jr nc,distancia_al_balon_2		;30a4   ; no: adelante, a 0x30A8
	neg		;30a6   ; su columna - la columna del balon, con el signo cambiado
distancia_al_balon_2:
	ld c,a			;30a8   ; su columna - la columna del balon, a C
	add a,b			;30a9   ; su columna - la columna del balon + su linea - la columna del balon
	ld e,a			;30aa   ; su columna - la columna del + su linea - la, a E
	ld a,000h		;30ab
	adc a,d			;30ad
	ld d,a			;30ae
	push hl			;30af   ; guarda HL: hace falta para otra cosa
	sbc hl,de		;30b0   ; HL - DE
	pop hl			;30b2   ; HL otra vez, como en 0x30AF
	jr c,no_es_este		;30b3   ; si: se le quita la flecha
	ex de,hl			;30b5   ; HL pasa a DE, y al reves
	push ix		;30b6   ; IX pasa a IY
	pop iy		;30b8   ; y ya esta en IY
	jr el_siguiente_de_los_once		;30ba   ; otra ficha
no_es_este:		; Se le quita la flecha
	ld (ix+00bh),000h		;30bc   ; si lleva la flecha, a cero
el_siguiente_de_los_once:		; Otra ficha
	ld de,00019h		;30c0   ; 25: para sumarlo
	add ix,de		;30c3   ; IX, 25 mas: a lo que sigue
	pop af			;30c5   ; saca A y banderas, que se guardo antes de llegar aqui
	dec a			;30c6
	jr nz,distancia_al_balon		;30c7   ; no: columnas y lineas, sumadas
	push iy		;30c9   ; guarda IY: se saca mas adelante, en otra parte
	push hl			;30cb   ; guarda HL: se saca mas adelante, en otra parte
	push iy		;30cc   ; IY pasa a IX
	pop ix		;30ce   ; y ya esta en IX
	ld a,(01ca2h)		;30d0   ; que equipo tiene el balon
	cp 001h		;30d3   ; que equipo tiene el balon: 1?
	jr nz,el_siguiente_de_los_once_1		;30d5   ; no: adelante, a 0x30F1: la ficha del segundo portero
	ld a,(ix+004h)		;30d7   ; su columna
	cp 02ch		;30da   ; su columna: 0x2C?
	jr c,el_siguiente_de_los_once_1		;30dc   ; si: adelante, a 0x30F1: la ficha del segundo portero
	cp 078h		;30de   ; su columna: 0x78?
	jr nc,el_siguiente_de_los_once_1		;30e0   ; no: adelante, a 0x30F1: la ficha del segundo portero
	ld a,(ix+005h)		;30e2   ; su linea
	cp 015h		;30e5   ; su linea: 0x15?
	jr c,el_siguiente_de_los_once_1		;30e7   ; si: adelante, a 0x30F1: la ficha del segundo portero
	cp 028h		;30e9   ; su linea: 0x28?
	jr nc,el_siguiente_de_los_once_1		;30eb   ; no: adelante, a 0x30F1: la ficha del segundo portero
	ld a,001h		;30ed
	jr busca_al_rival_mas_cercano		;30ef   ; lo mismo con el otro equipo
el_siguiente_de_los_once_1:
	ld a,00bh		;30f1   ; 0x0B menos 25: para sumarlo, byte alto
busca_al_rival_mas_cercano:		; Lo mismo con el otro equipo
	ld ix,01ddeh		;30f3   ; la ficha del segundo portero
	ld iy,01ddeh		;30f7   ; la ficha del segundo portero
	ld hl,0ffffh		;30fb
distancia_del_rival:		; Columnas y lineas, sumadas
	push af			;30fe   ; guarda A y banderas: se saca mas adelante, en otra parte
	ld de,(01f40h)		;30ff   ; la columna del balon
	ld a,(ix+005h)		;3103   ; su linea
	sub d			;3106   ; su linea - la columna del balon, byte alto
	jr nc,distancia_del_rival_1		;3107   ; no: adelante, a 0x310B: su columna
	neg		;3109   ; su linea - la columna del balon, con el signo cambiado
distancia_del_rival_1:
	ld b,a			;310b   ; su linea - la columna del balon, a B
	ld a,(ix+004h)		;310c   ; su columna
	sub e			;310f   ; su columna - la columna del balon, byte bajo
	jr nc,distancia_del_rival_2		;3110   ; no: adelante, a 0x3114
	neg		;3112   ; su columna - la columna del balon, con el signo cambiado
distancia_del_rival_2:
	ld c,a			;3114   ; su columna - la columna del balon, a C
	add a,b			;3115   ; su columna - la columna del balon + su linea - la columna del balon
	ld e,a			;3116   ; su columna - la columna del + su linea - la, a E
	ld a,000h		;3117
	adc a,d			;3119
	ld d,a			;311a
	push hl			;311b   ; guarda HL: hace falta para otra cosa
	sbc hl,de		;311c   ; HL - DE
	pop hl			;311e   ; HL otra vez, como en 0x311B
	jr c,tampoco_es_este		;311f   ; si: se le quita la flecha
	ex de,hl			;3121   ; HL pasa a DE, y al reves
	push ix		;3122   ; IX pasa a IY
	pop iy		;3124   ; y ya esta en IY
	jr el_rival_siguiente		;3126   ; otra ficha
tampoco_es_este:		; Se le quita la flecha
	ld (ix+00bh),000h		;3128   ; si lleva la flecha, a cero
el_rival_siguiente:		; Otra ficha
	ld de,00019h		;312c   ; 25: para sumarlo
	add ix,de		;312f   ; IX, 25 mas: a lo que sigue
	pop af			;3131   ; saca A y banderas, que se guardo antes de llegar aqui
	dec a			;3132
	jr nz,distancia_del_rival		;3133   ; no: columnas y lineas, sumadas
	pop de			;3135   ; saca DE, que se guardo antes de llegar aqui
	pop ix		;3136   ; saca IX, que se guardo antes de llegar aqui
	ld a,(ix+008h)		;3138   ; su jugada
	cp 003h		;313b   ; su jugada: 3?
	jr nz,el_rival_siguiente_1		;313d   ; no: adelante, a 0x3143: que equipo tiene el balon
	ld a,002h		;313f
	jr quien_llega_antes		;3141   ; compara las dos distancias
el_rival_siguiente_1:
	cp 002h		;3143   ; su jugada: 2?
	ld a,001h		;3145   ; 1, para que equipo tiene el balon
	ld (01ca2h),a		;3147   ; guarda que equipo tiene el balon
	jr c,quien_llega_antes		;314a   ; si: compara las dos distancias
	xor a			;314c   ; A a cero, para como va el balon
quien_llega_antes:		; Compara las dos distancias
	ld (01f47h),a		;314d   ; guarda como va el balon
	ld b,002h		;3150
	ld c,001h		;3152
	push hl			;3154   ; guarda HL: hace falta para otra cosa
	push de			;3155   ; guarda DE: hace falta para otra cosa
	and a			;3156   ; quita el acarreo antes de restar
	sbc hl,de		;3157   ; HL - DE
	exx			;3159   ; cambia al otro juego de registros
	pop de			;315a   ; DE otra vez, como en 0x3155
	pop hl			;315b   ; HL otra vez, como en 0x3154
	exx			;315c   ; vuelve a los de antes
	push ix		;315d   ; IX pasa a DE
	pop de			;315f   ; y ya esta en DE
	jr z,lo_tiene_el_segundo		;3160   ; si: mas cerca el otro
	jr nc,tiene_el_balon		;3162   ; no: A menos de nueve y por el suelo
lo_tiene_el_segundo:		; Mas cerca el otro
	ld c,b			;3164
	ld a,(iy+008h)		;3165   ; su jugada
	cp 003h		;3168   ; su jugada: 3?
	jr nz,lo_tiene_el_segundo_1		;316a   ; no: adelante, a 0x3170: como va el balon
	ld a,002h		;316c
	jr lo_tiene_el_segundo_2		;316e   ; adelante, a 0x3177: como va el balon
lo_tiene_el_segundo_1:
	cp 002h		;3170   ; su jugada: 2?
	ld a,002h		;3172   ; 2, para como va el balon
	jr c,lo_tiene_el_segundo_2		;3174   ; si: adelante, a 0x3177: como va el balon
	xor a			;3176   ; A a cero, para como va el balon
lo_tiene_el_segundo_2:
	ld (01f47h),a		;3177   ; guarda como va el balon
	exx			;317a   ; cambia al otro juego de registros
	ex de,hl			;317b   ; HL pasa a DE: como va el balon
	exx			;317c   ; vuelve a los de antes: que equipo tiene el balon
	ld b,002h		;317d
	ld a,002h		;317f
	push hl			;3181   ; guarda HL: hace falta para otra cosa (que equipo tiene el balon)
	ld hl,01ca2h		;3182   ; que equipo tiene el balon
	cp (hl)			;3185   ; A, contra que equipo tiene el balon
	jr z,lo_tiene_el_segundo_3		;3186   ; si: adelante, a 0x318E: como va el balon
	xor a			;3188   ; A a cero, para la cuenta para volver a mirar el mapa
	ld (03769h),a		;3189   ; guarda la cuenta para volver a mirar el mapa
	ld a,002h		;318c   ; 2, para guardarloa en que equipo tiene el balon
lo_tiene_el_segundo_3:
	ld (hl),a			;318e   ; lo guarda en que equipo tiene el balon
	pop hl			;318f   ; HL otra vez: como va el balon
	push iy		;3190   ; IY pasa a DE
	pop de			;3192   ; y ya esta en DE
tiene_el_balon:		; A menos de nueve y por el suelo
	ld a,(01f47h)		;3193   ; como va el balon
	cp 003h		;3196   ; como va el balon: 3?
	jr z,balon_de_nadie		;3198   ; si: lejos de todos o por el aire
	ld a,(01cach)		;319a   ; si el balon va por alto
	and a			;319d   ; es cero? (si el balon va por alto)
	jr nz,balon_de_nadie		;319e   ; no: lejos de todos o por el aire
	ld a,(01caeh)		;31a0   ; lo que queda de celebracion
	and a			;31a3   ; es cero? (lo que queda de celebracion)
	jr nz,balon_de_nadie		;31a4   ; no: lejos de todos o por el aire
	exx			;31a6   ; cambia al otro juego de registros: nueve puntos, sumando lados
	ld a,e			;31a7
	exx			;31a8   ; vuelve a los de antes: nueve puntos, sumando lados
	cp 009h		;31a9   ; nueve puntos, sumando lados
	jr c,balon_de_nadie_1		;31ab   ; si: adelante, a 0x31BC: que equipo tiene el balon
balon_de_nadie:		; Lejos de todos o por el aire
	xor a			;31ad   ; A a cero, para como va el balon
	ld (01f47h),a		;31ae   ; guarda como va el balon
	ld bc,00101h		;31b1
	xor a			;31b4   ; A a cero, para que equipo tiene el balon
	ld d,a			;31b5
	ld e,a			;31b6
	ld (01ca2h),a		;31b7   ; guarda que equipo tiene el balon
	jr apunta_a_los_dos		;31ba   ; el que lleva el balon y el que va a por el
balon_de_nadie_1:
	ld a,(01ca2h)		;31bc   ; que equipo tiene el balon
	ld (01ca9h),a		;31bf   ; guarda que equipo la toco el ultimo
apunta_a_los_dos:		; El que lleva el balon y el que va a por el
	ld (iy+00bh),c		;31c2   ; guarda si lleva la flecha
	ld (ix+00bh),b		;31c5   ; guarda si lleva la flecha
	ld (01c99h),de		;31c8   ; guarda la ficha del que tiene el balon
	ld (01c9eh),ix		;31cc   ; guarda la ficha del primero que lleva la flecha
	ld (01ca0h),iy		;31d0   ; guarda la ficha del segundo que lleva la flecha
	ld (ix+014h),000h		;31d4   ; por donde va su carrera, byte alto, a cero
	ld (iy+014h),000h		;31d8   ; por donde va su carrera, byte alto, a cero
	ret			;31dc   ; fin de apunta_a_los_dos
mueve_al_primer_equipo:		; La flecha obedece al mando y los demas van solos
	ld ix,01ccbh		;31dd   ; la ficha del primer portero
	ld b,00bh		;31e1
uno_del_primero:		; Dentro de su zona
	push bc			;31e3   ; guarda BC: se saca mas adelante, en otra parte
	ld a,(ix+009h)		;31e4   ; sus tarjetas, o si se ve
	cp 0ffh		;31e7   ; es 0xFF? (sus tarjetas, o si se ve)
	jp z,pon_el_rumbo_1		;31e9   ; si: adelante, a 0x3332
	ld bc,00000h		;31ec
	ld a,(03cf1h)		;31ef   ; que equipo saca
	and a			;31f2   ; es cero? (que equipo saca)
	jr z,uno_del_primero_1		;31f3   ; si: adelante, a 0x31F9: si lleva la flecha
	cp 002h		;31f5   ; 2?
	jr z,vuelve_a_su_zona		;31f7   ; si: cada jugador tiene un rectangulo
uno_del_primero_1:
	ld a,(ix+00bh)		;31f9   ; si lleva la flecha
	and a			;31fc   ; es cero? (si lleva la flecha)
	jp nz,el_que_se_maneja		;31fd   ; no: lo que diga el mando
vuelve_a_su_zona:		; Cada jugador tiene un rectangulo
	ld bc,00000h		;3200   ; el rectangulo de su puesto
	ld e,000h		;3203
	ld a,(ix+004h)		;3205   ; su columna
	cp (ix+00dh)		;3208   ; el tope izquierdo de su zona
	jr nc,vuelve_a_su_zona_1		;320b   ; no: adelante, a 0x3211: el tope derecho de su zona
	ld c,001h		;320d
	jr vuelve_a_su_zona_2		;320f   ; adelante, a 0x322F: su linea
vuelve_a_su_zona_1:
	ld c,002h		;3211
	cp (ix+00fh)		;3213   ; el tope derecho de su zona
	jr nc,vuelve_a_su_zona_2		;3216   ; no: adelante, a 0x322F: su linea
	ld e,001h		;3218
	ld a,(ix+017h)		;321a   ; la columna de su sitio
	res 0,a		;321d   ; quita el bit 0 de la columna de su sitio
	ld d,(ix+004h)		;321f   ; su columna
	res 0,d		;3222   ; quita el bit 0 de su columna
	cp d			;3224   ; la columna de su sitio, contra su columna
	ld c,000h		;3225
	jr z,vuelve_a_su_zona_2		;3227   ; si: adelante, a 0x322F: su linea
	ld c,001h		;3229
	jr nc,vuelve_a_su_zona_2		;322b   ; no: adelante, a 0x322F: su linea
	ld c,002h		;322d
vuelve_a_su_zona_2:
	ld a,(ix+005h)		;322f   ; su linea
	cp (ix+00eh)		;3232   ; el tope de arriba de su zona
	jr nc,vuelve_a_su_zona_3		;3235   ; no: adelante, a 0x323B: el tope de abajo de su zona
	ld b,004h		;3237
	jr dentro_o_fuera		;3239   ; si esta dentro, una carrera al azar
vuelve_a_su_zona_3:
	cp (ix+010h)		;323b   ; el tope de abajo de su zona
	ld b,008h		;323e
	jr nc,dentro_o_fuera		;3240   ; no: si esta dentro, una carrera al azar
	inc e			;3242
	ld a,(ix+018h)		;3243   ; la linea de su sitio
	res 0,a		;3246   ; quita el bit 0 de la linea de su sitio
	ld d,(ix+005h)		;3248   ; su linea
	res 0,d		;324b   ; quita el bit 0 de su linea
	cp d			;324d   ; la linea de su sitio, contra su linea
	ld b,000h		;324e
	jr z,dentro_o_fuera		;3250   ; si: si esta dentro, una carrera al azar
	ld b,004h		;3252
	jr nc,dentro_o_fuera		;3254   ; no: si esta dentro, una carrera al azar
	ld b,008h		;3256
dentro_o_fuera:		; Si esta dentro, una carrera al azar
	ld a,e			;3258
	cp 002h		;3259   ; 2?
	jr z,carrera_al_azar		;325b   ; si: segun a que lado quede el balon
	ld a,c			;325d
	or b			;325e
	ld (ix+006h),a		;325f   ; guarda su rumbo
	jp sigue_la_carrera		;3262   ; el rumbo siguiente de la lista
carrera_al_azar:		; Segun a que lado quede el balon
	ld a,(03cf1h)		;3265   ; mientras se espera un saque nadie corre
	and a			;3268   ; es cero? (mientras se espera un saque nadie corre)
	jr nz,sigue_la_carrera		;3269   ; no: el rumbo siguiente de la lista
	ld a,(01f41h)		;326b   ; la linea del balon
	and 0fch		;326e   ; la linea del balon: solo los bits de 0xFC
	cp (ix+00eh)		;3270   ; el tope de arriba de su zona
	jr c,sigue_la_carrera		;3273   ; si: el rumbo siguiente de la lista
	cp (ix+010h)		;3275   ; el tope de abajo de su zona
	jr nc,sigue_la_carrera		;3278   ; no: el rumbo siguiente de la lista
	sub 008h		;327a   ; la linea del balon - 8
	res 0,a		;327c   ; quita el bit 0 de la linea del balon
	ld l,(ix+005h)		;327e   ; su linea
	res 0,l		;3281   ; quita el bit 0 de su linea
	sub l			;3283   ; la linea del balon - su linea
	ld hl,01fadh		;3284
	jr nc,carrera_al_azar_1		;3287   ; no: adelante, a 0x328E
	neg		;3289   ; la linea del balon - su linea, con el signo cambiado
	ld hl,01fa5h		;328b   ; cuatro tablas de cuatro
carrera_al_azar_1:
	cp 003h		;328e   ; la linea del balon - su linea: 3?
	jr nc,carrera_al_azar_2		;3290   ; no: adelante, a 0x3297
	ld hl,01fbdh		;3292
	jr elige_la_carrera		;3295   ; una de cuatro
carrera_al_azar_2:
	cp 008h		;3297   ; la linea del balon - su linea: 8?
	jr nc,carrera_al_azar_3		;3299   ; no: adelante, a 0x32A0: por donde va su carrera, byte alto
	ld hl,01fb5h		;329b
	jr elige_la_carrera		;329e   ; una de cuatro
carrera_al_azar_3:
	ld a,(ix+014h)		;32a0   ; por donde va su carrera, byte alto
	and a			;32a3   ; es cero? (por donde va su carrera, byte alto)
	jr nz,sigue_la_carrera		;32a4   ; no: el rumbo siguiente de la lista
elige_la_carrera:		; Una de cuatro
	ld a,r		;32a6   ; una de las cuatro, con el registro R
	and 003h		;32a8   ; un numero al azar: solo los bits de 3
	add a,a			;32aa   ; un numero al azar + un numero al azar
	add a,l			;32ab   ; un numero al azar + un numero al azar + L
	ld l,a			;32ac
	ld a,h			;32ad
	adc a,000h		;32ae   ; A + 0, con el acarreo
	ld h,a			;32b0
	ld a,(hl)			;32b1   ; lee el byte que toca: por donde va su carrera
	ld (ix+013h),a		;32b2   ; guarda por donde va su carrera
	inc hl			;32b5   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;32b6   ; lee el byte que toca: por donde va su carrera, byte alto
	ld (ix+014h),a		;32b7   ; guarda por donde va su carrera, byte alto
sigue_la_carrera:		; El rumbo siguiente de la lista
	ld a,(ix+014h)		;32ba   ; por donde va su carrera, byte alto
	and a			;32bd   ; es cero? (por donde va su carrera, byte alto)
	jr z,no_se_sale_del_campo		;32be   ; si: Y el portero, de su area
	ld h,a			;32c0
	ld l,(ix+013h)		;32c1   ; por donde va su carrera
	ld b,(hl)			;32c4
	inc hl			;32c5   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;32c6   ; lee el byte que toca
	cp 0ffh		;32c7   ; es 0xFF?
	jr nz,sigue_la_carrera_1		;32c9   ; no: adelante, a 0x32CD
	ld h,000h		;32cb
sigue_la_carrera_1:
	ld a,b			;32cd
	and 003h		;32ce   ; A: solo los bits de 3
	ld c,a			;32d0
	ld a,b			;32d1
	and 00ch		;32d2   ; A: solo los bits de 0x0C
	ld b,a			;32d4
	ld (ix+013h),l		;32d5   ; guarda por donde va su carrera
	ld (ix+014h),h		;32d8   ; guarda por donde va su carrera, byte alto
no_se_sale_del_campo:		; Y el portero, de su area
	ld a,(01c97h)		;32db   ; lo que falta para seguir jugando
	and a			;32de   ; es cero? (lo que falta para seguir jugando)
	jr nz,pon_el_rumbo		;32df   ; no: A la ficha
	ld a,(03cf0h)		;32e1   ; si se espera a que saque
	and a			;32e4   ; es cero? (si se espera a que saque)
	jr nz,pon_el_rumbo		;32e5   ; no: A la ficha
	ld d,015h		;32e7   ; los topes del campo: arriba, abajo, izquierda y derecha
	ld e,0ebh		;32e9
	ld h,00ch		;32eb
	ld l,098h		;32ed
	ld a,(ix+001h)		;32ef   ; su clase
	cp 001h		;32f2   ; su clase: 1?
	jr nz,no_se_sale_del_campo_1		;32f4   ; no: adelante, a 0x3305: su linea
	ld a,(ix+008h)		;32f6   ; su jugada
	cp 001h		;32f9   ; su jugada: 1?
	jr z,pon_el_rumbo		;32fb   ; si: A la ficha
	ld d,0cbh		;32fd
	ld e,0ebh		;32ff
	ld h,02ch		;3301
	ld l,078h		;3303
no_se_sale_del_campo_1:
	ld a,(ix+005h)		;3305   ; su linea
	cp d			;3308   ; su linea, contra D
	jr nc,no_se_sale_del_campo_2		;3309   ; no: adelante, a 0x3311: su linea
	dec d			;330b
	ld (ix+005h),d		;330c   ; guarda su linea
	res 3,b		;330f   ; quita el bit 3 de B
no_se_sale_del_campo_2:
	cp e			;3311   ; su linea, contra E
	jr c,no_se_sale_del_campo_3		;3312   ; si: adelante, a 0x3319: su columna
	ld (ix+005h),e		;3314   ; guarda su linea
	res 2,b		;3317   ; quita el bit 2 de B
no_se_sale_del_campo_3:
	ld a,(ix+004h)		;3319   ; su columna
	cp h			;331c   ; su columna, contra H
	jr nc,no_se_sale_del_campo_4		;331d   ; no: adelante, a 0x3325: su columna
	dec h			;331f
	ld (ix+004h),h		;3320   ; guarda su columna
	res 1,c		;3323   ; quita el bit 1 de C
no_se_sale_del_campo_4:
	cp l			;3325   ; su columna, contra L
	jr c,pon_el_rumbo		;3326   ; si: A la ficha
	ld (ix+004h),l		;3328   ; guarda su columna
	res 0,c		;332b   ; quita el bit 0 de C
pon_el_rumbo:		; A la ficha
	ld a,b			;332d   ; BC es cero?
	or c			;332e   ; cero si los dos bytes de BC lo son
	ld (ix+006h),a		;332f   ; guarda su rumbo
pon_el_rumbo_1:
	ld bc,00019h		;3332   ; 25: para sumarlo
	add ix,bc		;3335   ; IX, 25 mas: a lo que sigue
	pop bc			;3337   ; saca BC, que se guardo antes de llegar aqui
	dec b			;3338
	jp nz,uno_del_primero		;3339   ; no: dentro de su zona
	ret			;333c   ; fin de pon_el_rumbo
el_que_se_maneja:		; Lo que diga el mando
	ld a,(096cch)		;333d   ; el primer mando de la vuelta pasada
	and 010h		;3340   ; el primer mando de la vuelta pasada: solo los bits de 0x10
	ld a,(096cah)		;3342   ; el primer mando
	jr z,el_que_se_maneja_1		;3345   ; si: adelante, a 0x3349: lo que falta para seguir jugando
	and 00fh		;3347   ; el primer mando: solo los bits de 0x0F
el_que_se_maneja_1:
	ld d,a			;3349   ; el primer mando, a D
	ld a,(01c97h)		;334a   ; lo que falta para seguir jugando
	and a			;334d   ; es cero? (lo que falta para seguir jugando)
	jr z,con_el_disparo		;334e   ; si: chute, saque o entrada
	ld a,(ix+001h)		;3350   ; su clase
	cp 001h		;3353   ; su clase: 1?
	jr nz,con_el_disparo		;3355   ; no: chute, saque o entrada
	ld d,000h		;3357
con_el_disparo:		; Chute, saque o entrada
	ld a,d			;3359   ; el primer mando, a A
	bit 4,a		;335a   ; bit 4 del primer mando?
	call nz,dispara		;335c   ; con el balon chuta
	ld b,a			;335f
	ld a,b			;3360
	and 003h		;3361   ; A: solo los bits de 3
	ld c,a			;3363
	ld a,b			;3364
	and 01ch		;3365   ; A: solo los bits de 0x1C
	ld b,a			;3367
	jp no_se_sale_del_campo		;3368   ; Y el portero, de su area
dispara:		; Con el balon chuta; sin el, se tira al suelo
	ex af,af'			;336b   ; guarda A en el otro juego: si se espera a que saque
	ld a,(03cf0h)		;336c   ; si se espera a que saque
	and a			;336f   ; es cero? (si se espera a que saque)
	jr nz,chuta_o_se_tira		;3370   ; no: segun lleve el balon
	ld a,(ix+001h)		;3372   ; su clase
	res 7,a		;3375   ; quita el bit 7 de su clase
	cp 001h		;3377   ; fuera del area, el portero no se tira
	jr nz,chuta_o_se_tira		;3379   ; no: segun lleve el balon
	ld a,(ix+004h)		;337b   ; su columna
	cp 038h		;337e   ; su columna: 0x38?
	jr c,solo_el_rumbo		;3380   ; si: sin disparo
	cp 068h		;3382   ; su columna: 0x68?
	jr nc,solo_el_rumbo		;3384   ; no: sin disparo
chuta_o_se_tira:		; Segun lleve el balon
	ld iy,01f3ch		;3386   ; la ficha del balon
	ld a,(ix+001h)		;338a   ; su clase
	and 080h		;338d   ; su clase: solo los bits de 0x80
	rlca			;338f   ; su clase: gira a la izquierda
	inc a			;3390   ; su clase + 1
	cp (iy+00bh)		;3391   ; como va el balon
	jr z,chuta_de_verdad		;3394   ; si: O saca, si estaba parado
	ex af,af'			;3396   ; guarda A en el otro juego: sin el balon, al suelo
	and 00fh		;3397   ; A: solo los bits de 0x0F
	ret z			;3399   ; sale de chuta_o_se_tira si es cero
	ld (ix+008h),001h		;339a   ; sin el balon, al suelo
	ld (ix+00ah),000h		;339e   ; el paso del dibujo, a cero
	ret			;33a2   ; fin de chuta_o_se_tira
solo_el_rumbo:		; Sin disparo
	ex af,af'			;33a3   ; guarda A en el otro juego
	and 00fh		;33a4   ; A: solo los bits de 0x0F
	ret			;33a6   ; fin de solo_el_rumbo
chuta_de_verdad:		; O saca, si estaba parado
	ld a,(01c97h)		;33a7   ; lo que falta para seguir jugando
	and a			;33aa   ; es cero? (lo que falta para seguir jugando)
	ret nz			;33ab   ; sale de chuta_de_verdad si no es cero: lo que falta para seguir jugando
	ld a,(03cf0h)		;33ac   ; si se espera a que saque
	and a			;33af   ; es cero? (si se espera a que saque)
	jr z,chute		;33b0   ; si: sonido y dibujo
	ld a,(03cefh)		;33b2
	cp 080h		;33b5   ; en el saque de centro, espera a que llegue la camara
	jr nz,chuta_de_verdad_1		;33b7   ; no: adelante, a 0x33BF: la jugada del que saca
	ld a,(011bah)		;33b9   ; la linea de la camara
	cp 034h		;33bc   ; la linea de la camara: 0x34?
	ret nz			;33be   ; sale de chuta_de_verdad si no es igual (la linea de la camara)
chuta_de_verdad_1:
	ld a,(03ce7h)		;33bf   ; la jugada del que saca
	ld (ix+008h),a		;33c2   ; guarda su jugada
	ld a,(03ce9h)		;33c5   ; los rumbos que se dejan al que saca
	and d			;33c8   ; los rumbos que se dejan al que saca, solo lo comun con D
	ld d,a			;33c9   ; los rumbos que se dejan al que saca, a D
	ld a,(03ce8h)		;33ca   ; el rumbo obligado del saque
	or d			;33cd   ; el rumbo obligado del saque, junto con los rumbos que se dejan al que saca
	ld d,a			;33ce   ; el rumbo obligado del saque, a D
	ld (ix+00ch),a		;33cf   ; guarda el rumbo de la jugada
	xor a			;33d2   ; A a cero, para si se espera a que saque
	ld (03cf0h),a		;33d3   ; guarda si se espera a que saque
	ld (03cf1h),a		;33d6   ; guarda que equipo saca
	ld (03ce6h),a		;33d9   ; guarda el dibujo del que saca
	ld (03ce2h),a		;33dc   ; guarda si la camara corre
	ld a,002h		;33df   ; 2, para las vueltas en que no se miran las bandas
	ld (03ce4h),a		;33e1   ; guarda las vueltas en que no se miran las bandas
	ld a,(ix+008h)		;33e4   ; su jugada
	cp 002h		;33e7   ; su jugada: 2?
	jr nz,trayectoria_del_chute		;33e9   ; no: recta, de lado o en diagonal
chute:		; Sonido y dibujo
	ld (ix+008h),002h		;33eb   ; su jugada: 2
	push de			;33ef   ; guarda DE: hace falta para otra cosa (el sonido del chute, dos voces)
	ld a,001h		;33f0   ; el sonido del chute, dos voces
	ld de,0aa58h		;33f2   ; el golpe al balon, voz B
	call 0a421h		;33f5   ; borra la ficha de la voz A y le apunta la partitura DE
	inc a			;33f8
	ld de,0aa69h		;33f9   ; el golpe al balon, voz C
	call 0a421h		;33fc   ; borra la ficha de la voz A y le apunta la partitura DE
	pop de			;33ff   ; DE otra vez: un codigo que nadie lee
	ld a,000h		;3400   ; 0, para un codigo que nadie lee
	ld (011cch),a		;3402   ; guarda un codigo que nadie lee
trayectoria_del_chute:		; Recta, de lado o en diagonal; la fuerza es siempre la misma
	ld (ix+00ah),000h		;3405   ; el paso del dibujo, a cero
	ld a,(iy+00bh)		;3409   ; como va el balon
	cp 001h		;340c   ; como va el balon: 1?
	ld a,d			;340e   ; el rumbo obligado del saque, a A
	and 003h		;340f   ; el rumbo obligado del saque: solo los bits de 3
	ld c,003h		;3411   ; un chute hacia arriba o abajo lleva la sombra debajo; los demas, separada
	jr z,deja_ir_el_balon		;3413   ; si: suelto desde ahora
	ld c,000h		;3415   ; 0, para el balon ya no va en el pie
deja_ir_el_balon:		; Suelto desde ahora
	ld (iy+00bh),c		;3417   ; el balon ya no va en el pie
	ld hl,01f5fh		;341a   ; que trayectoria toca
	ld a,d			;341d   ; el rumbo obligado del saque, a A
	and 00fh		;341e   ; el rumbo obligado del saque: solo los bits de 0x0F
	jr nz,una_de_nueve_trayectorias		;3420   ; no: por el rumbo
	ld a,(ix+007h)		;3422   ; sin rumbo en el mando, chuta hacia donde iba
	and 00fh		;3425   ; sin rumbo en el mando, chuta hacia donde iba: solo los bits de 0x0F
una_de_nueve_trayectorias:		; Por el rumbo
	add a,l			;3427   ; el rumbo obligado del saque + que trayectoria toca, byte bajo
	ld l,a			;3428   ; el rumbo obligado del saque + que trayectoria toca, a L
	ld a,h			;3429
	adc a,000h		;342a   ; A + 0, con el acarreo
	ld h,a			;342c
	ld a,(hl)			;342d   ; lee el byte que toca
	ld l,a			;342e
	add a,a			;342f   ; por tres: cada chute son tres bytes
	add a,l			;3430
	ld hl,01ff6h		;3431   ; espejos y direccion, para nueve chutes
	add a,l			;3434   ; A + espejos y direccion
	ld l,a			;3435
	ld a,h			;3436
	adc a,000h		;3437   ; A + 0, con el acarreo
	ld h,a			;3439
	ld a,(hl)			;343a   ; los espejos: a la izquierda y hacia abajo
	ld (01c98h),a		;343b   ; guarda el sentido del balon
	inc hl			;343e   ; HL al byte siguiente: por donde empieza la trayectoria
	ld a,(hl)			;343f   ; por donde empieza la trayectoria: la fuerza no cambia nunca
	ld (iy+00dh),a		;3440   ; guarda por donde va la trayectoria
	inc hl			;3443   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;3444   ; lee el byte que toca: por donde va la trayectoria, byte alto
	ld (iy+00eh),a		;3445   ; guarda por donde va la trayectoria, byte alto
	ld a,(iy+004h)		;3448   ; su columna
	ld (01cb6h),a		;344b   ; guarda la columna de la sombra
	ld a,(iy+005h)		;344e   ; su linea
	ld (01cb7h),a		;3451   ; guarda la linea de la sombra
	xor a			;3454   ; A a cero, para si el balon va por alto
	ld (01cach),a		;3455   ; guarda si el balon va por alto
	ld (iy+00ah),a		;3458
	ret			;345b   ; fin de una_de_nueve_trayectorias
mueve_al_segundo_equipo:		; Igual, con el otro mando o con el ordenador
	ld ix,01ddeh		;345c   ; la ficha del segundo portero
	ld b,00bh		;3460
uno_del_segundo:		; Dentro de su zona
	push bc			;3462   ; guarda BC: se saca mas adelante, en otra parte
	ld a,(ix+009h)		;3463   ; sus tarjetas, o si se ve
	cp 0ffh		;3466   ; es 0xFF? (sus tarjetas, o si se ve)
	jp z,pon_el_rumbo_del_rival_1		;3468   ; si: adelante, a 0x35A1
	ld bc,00000h		;346b
	ld a,(03cf1h)		;346e   ; que equipo saca
	and a			;3471   ; es cero? (que equipo saca)
	jr z,uno_del_segundo_1		;3472   ; si: adelante, a 0x3478: si lleva la flecha
	cp 001h		;3474   ; 1?
	jr z,vuelve_a_la_suya		;3476   ; si: cada jugador tiene un rectangulo
uno_del_segundo_1:
	ld a,(ix+00bh)		;3478   ; si lleva la flecha
	and a			;347b   ; es cero? (si lleva la flecha)
	jp nz,el_segundo_que_se_maneja		;347c   ; no: con un jugador, piensa el ordenador
vuelve_a_la_suya:		; Cada jugador tiene un rectangulo
	ld e,000h		;347f
	ld a,(ix+004h)		;3481   ; su columna
	cp (ix+00dh)		;3484   ; el tope izquierdo de su zona
	jr nc,vuelve_a_la_suya_1		;3487   ; no: adelante, a 0x348D: el tope derecho de su zona
	ld c,001h		;3489
	jr vuelve_a_la_suya_2		;348b   ; adelante, a 0x34A9: su linea
vuelve_a_la_suya_1:
	ld c,002h		;348d
	cp (ix+00fh)		;348f   ; el tope derecho de su zona
	jr nc,vuelve_a_la_suya_2		;3492   ; no: adelante, a 0x34A9: su linea
	ld e,001h		;3494
	ld a,(ix+017h)		;3496   ; la columna de su sitio
	ld d,(ix+004h)		;3499   ; su columna
	res 0,d		;349c   ; quita el bit 0 de su columna
	cp d			;349e   ; la columna de su sitio, contra su columna
	ld c,000h		;349f
	jr z,vuelve_a_la_suya_2		;34a1   ; si: adelante, a 0x34A9: su linea
	ld c,001h		;34a3
	jr nc,vuelve_a_la_suya_2		;34a5   ; no: adelante, a 0x34A9: su linea
	ld c,002h		;34a7
vuelve_a_la_suya_2:
	ld a,(ix+005h)		;34a9   ; su linea
	cp (ix+00eh)		;34ac   ; el tope de arriba de su zona
	jr nc,vuelve_a_la_suya_3		;34af   ; no: adelante, a 0x34B5: el tope de abajo de su zona
	ld b,004h		;34b1
	jr dentro_o_fuera_el_rival		;34b3   ; si esta dentro, una carrera al azar
vuelve_a_la_suya_3:
	cp (ix+010h)		;34b5   ; el tope de abajo de su zona
	ld b,008h		;34b8
	jr nc,dentro_o_fuera_el_rival		;34ba   ; no: si esta dentro, una carrera al azar
	inc e			;34bc
	ld a,(ix+018h)		;34bd   ; la linea de su sitio
	ld d,(ix+005h)		;34c0   ; su linea
	res 0,d		;34c3   ; quita el bit 0 de su linea
	cp d			;34c5   ; la linea de su sitio, contra su linea
	ld b,000h		;34c6
	jr z,dentro_o_fuera_el_rival		;34c8   ; si: si esta dentro, una carrera al azar
	ld b,004h		;34ca
	jr nc,dentro_o_fuera_el_rival		;34cc   ; no: si esta dentro, una carrera al azar
	ld b,008h		;34ce
dentro_o_fuera_el_rival:		; Si esta dentro, una carrera al azar
	ld a,e			;34d0
	cp 002h		;34d1   ; 2?
	jr z,carrera_al_azar_del_rival		;34d3   ; si: segun a que lado quede el balon
	ld a,c			;34d5
	or b			;34d6
	ld (ix+006h),a		;34d7   ; guarda su rumbo
	jp pon_el_rumbo_del_rival		;34da   ; A la ficha
carrera_al_azar_del_rival:		; Segun a que lado quede el balon
	ld a,(03cf1h)		;34dd   ; que equipo saca
	and a			;34e0   ; es cero? (que equipo saca)
	jr nz,sigue_la_carrera_del_rival		;34e1   ; no: el rumbo siguiente de la lista
	ld a,(01f41h)		;34e3   ; la linea del balon
	and 0fch		;34e6   ; la linea del balon: solo los bits de 0xFC
	cp (ix+00eh)		;34e8   ; el tope de arriba de su zona
	jr c,sigue_la_carrera_del_rival		;34eb   ; si: el rumbo siguiente de la lista
	cp (ix+010h)		;34ed   ; el tope de abajo de su zona
	jr nc,sigue_la_carrera_del_rival		;34f0   ; no: el rumbo siguiente de la lista
	add a,008h		;34f2   ; la linea del balon + 8
	ld l,(ix+005h)		;34f4   ; su linea
	res 0,l		;34f7   ; quita el bit 0 de su linea
	sub l			;34f9   ; la linea del balon - su linea
	ld hl,01fadh		;34fa
	jr nc,carrera_al_azar_del_rival_1		;34fd   ; no: adelante, a 0x3504
	neg		;34ff   ; la linea del balon - su linea, con el signo cambiado
	ld hl,01fa5h		;3501   ; cuatro tablas de cuatro
carrera_al_azar_del_rival_1:
	cp 003h		;3504   ; la linea del balon - su linea: 3?
	jr nc,carrera_al_azar_del_rival_2		;3506   ; no: adelante, a 0x350D
	ld hl,01fbdh		;3508
	jr elige_la_carrera_del_rival		;350b   ; una de cuatro
carrera_al_azar_del_rival_2:
	cp 008h		;350d   ; la linea del balon - su linea: 8?
	jr nc,carrera_al_azar_del_rival_3		;350f   ; no: adelante, a 0x3516: por donde va su carrera, byte alto
	ld hl,01fb5h		;3511
	jr elige_la_carrera_del_rival		;3514   ; una de cuatro
carrera_al_azar_del_rival_3:
	ld a,(ix+014h)		;3516   ; por donde va su carrera, byte alto
	and a			;3519   ; es cero? (por donde va su carrera, byte alto)
	jr nz,sigue_la_carrera_del_rival		;351a   ; no: el rumbo siguiente de la lista
elige_la_carrera_del_rival:		; Una de cuatro
	ld a,r		;351c   ; un numero al azar: el registro R
	and 003h		;351e   ; un numero al azar: solo los bits de 3
	add a,a			;3520   ; un numero al azar + un numero al azar
	add a,l			;3521   ; un numero al azar + un numero al azar + L
	ld l,a			;3522
	ld a,h			;3523
	adc a,000h		;3524   ; A + 0, con el acarreo
	ld h,a			;3526
	ld a,(hl)			;3527   ; lee el byte que toca: por donde va su carrera
	ld (ix+013h),a		;3528   ; guarda por donde va su carrera
	inc hl			;352b   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;352c   ; lee el byte que toca: por donde va su carrera, byte alto
	ld (ix+014h),a		;352d   ; guarda por donde va su carrera, byte alto
sigue_la_carrera_del_rival:		; El rumbo siguiente de la lista
	ld a,(ix+014h)		;3530   ; por donde va su carrera, byte alto
	and a			;3533   ; es cero? (por donde va su carrera, byte alto)
	jr z,el_rival_no_se_sale		;3534   ; si: Y el portero, de su area
	ld h,a			;3536
	ld l,(ix+013h)		;3537   ; por donde va su carrera
	ld b,(hl)			;353a
	inc hl			;353b   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;353c   ; lee el byte que toca
	cp 0ffh		;353d   ; es 0xFF?
	jr nz,sigue_la_carrera_del_rival_1		;353f   ; no: adelante, a 0x3543
	ld h,000h		;3541
sigue_la_carrera_del_rival_1:
	ld a,b			;3543
	and 003h		;3544   ; A: solo los bits de 3
	ld c,a			;3546
	ld a,b			;3547
	and 00ch		;3548   ; A: solo los bits de 0x0C
	ld b,a			;354a
	ld (ix+013h),l		;354b   ; guarda por donde va su carrera
	ld (ix+014h),h		;354e   ; guarda por donde va su carrera, byte alto
el_rival_no_se_sale:		; Y el portero, de su area
	ld a,(01c97h)		;3551   ; lo que falta para seguir jugando
	and a			;3554   ; es cero? (lo que falta para seguir jugando)
	jr nz,pon_el_rumbo_del_rival		;3555   ; no: A la ficha
	ld a,(03cf0h)		;3557   ; si se espera a que saque
	and a			;355a   ; es cero? (si se espera a que saque)
	jr nz,pon_el_rumbo_del_rival		;355b   ; no: A la ficha
	ld d,015h		;355d
	ld e,0ebh		;355f
	ld h,00ch		;3561
	ld l,098h		;3563
	ld a,(ix+001h)		;3565   ; su clase
	cp 081h		;3568   ; su clase: 0x81?
	jr nz,el_rival_no_se_sale_1		;356a   ; no: adelante, a 0x3574: su linea
	ld d,015h		;356c
	ld e,035h		;356e
	ld h,02ch		;3570
	ld l,078h		;3572
el_rival_no_se_sale_1:
	ld a,(ix+005h)		;3574   ; su linea
	cp d			;3577   ; su linea, contra D
	jr nc,el_rival_no_se_sale_2		;3578   ; no: adelante, a 0x3580: su linea
	dec d			;357a
	ld (ix+005h),d		;357b   ; guarda su linea
	res 3,b		;357e   ; quita el bit 3 de B
el_rival_no_se_sale_2:
	cp e			;3580   ; su linea, contra E
	jr c,el_rival_no_se_sale_3		;3581   ; si: adelante, a 0x3588: su columna
	ld (ix+005h),e		;3583   ; guarda su linea
	res 2,b		;3586   ; quita el bit 2 de B
el_rival_no_se_sale_3:
	ld a,(ix+004h)		;3588   ; su columna
	cp h			;358b   ; su columna, contra H
	jr nc,el_rival_no_se_sale_4		;358c   ; no: adelante, a 0x3594: su columna
	dec h			;358e
	ld (ix+004h),h		;358f   ; guarda su columna
	res 1,c		;3592   ; quita el bit 1 de C
el_rival_no_se_sale_4:
	cp l			;3594   ; su columna, contra L
	jr c,pon_el_rumbo_del_rival		;3595   ; si: A la ficha
	ld (ix+004h),l		;3597   ; guarda su columna
	res 0,c		;359a   ; quita el bit 0 de C
pon_el_rumbo_del_rival:		; A la ficha
	ld a,b			;359c   ; BC es cero?
	or c			;359d   ; cero si los dos bytes de BC lo son
	ld (ix+006h),a		;359e   ; guarda su rumbo
pon_el_rumbo_del_rival_1:
	ld bc,00019h		;35a1   ; 25: para sumarlo
	add ix,bc		;35a4   ; IX, 25 mas: a lo que sigue
	pop bc			;35a6   ; saca BC, que se guardo antes de llegar aqui
	dec b			;35a7
	jp nz,uno_del_segundo		;35a8   ; no: dentro de su zona
	ret			;35ab   ; fin de pon_el_rumbo_del_rival
el_segundo_que_se_maneja:		; Con un jugador, piensa el ordenador
	ld a,(09776h)		;35ac   ; si juegan dos
	and a			;35af   ; es cero? (si juegan dos)
	call z,piensa_el_ordenador		;35b0   ; con un jugador, el rumbo y el disparo salen de aqui
	ld a,(09769h)		;35b3   ; el segundo mando de la vuelta pasada
	and 010h		;35b6   ; el segundo mando de la vuelta pasada: solo los bits de 0x10
	ld a,(09767h)		;35b8   ; el segundo mando
	jr z,el_segundo_que_se_maneja_1		;35bb   ; si: adelante, a 0x35BF: lo que falta para seguir jugando
	and 00fh		;35bd   ; el segundo mando: solo los bits de 0x0F
el_segundo_que_se_maneja_1:
	ld d,a			;35bf   ; el segundo mando, a D
	ld a,(01c97h)		;35c0   ; lo que falta para seguir jugando
	and a			;35c3   ; es cero? (lo que falta para seguir jugando)
	jr z,el_segundo_que_se_maneja_2		;35c4   ; si: adelante, a 0x35CF: con el balon chuta
	ld a,(ix+001h)		;35c6   ; su clase
	cp 081h		;35c9   ; su clase: 0x81?
	jr nz,el_segundo_que_se_maneja_2		;35cb   ; no: adelante, a 0x35CF: con el balon chuta
	ld d,000h		;35cd
el_segundo_que_se_maneja_2:
	ld a,d			;35cf
	bit 4,a		;35d0   ; bit 4 de A?
	call nz,dispara		;35d2   ; con el balon chuta
	ld b,a			;35d5
	ld a,b			;35d6
	and 003h		;35d7   ; A: solo los bits de 3
	ld c,a			;35d9
	ld a,b			;35da
	and 01ch		;35db   ; A: solo los bits de 0x1C
	ld b,a			;35dd
	jp el_rival_no_se_sale		;35de   ; Y el portero, de su area
piensa_el_ordenador:		; El rumbo y el disparo del jugador que lleva la flecha
	ld a,(01ca2h)		;35e1   ; que equipo tiene el balon
	cp 001h		;35e4   ; que equipo tiene el balon: 1?
	jr nz,decide_y_no_se_atasca		;35e6   ; no: si esta donde la vuelta pasada, dispara
	ld iy,(01c9eh)		;35e8   ; la ficha del primero que lleva la flecha
	ld a,(iy+001h)		;35ec   ; su clase
	cp 001h		;35ef   ; su clase: 1?
	jr nz,decide_y_no_se_atasca		;35f1   ; no: si esta donde la vuelta pasada, dispara
	ld e,000h		;35f3   ; si el que la lleva es el portero, no hace nada
	jr espera_entre_disparos		;35f5   ; seis vueltas
decide_y_no_se_atasca:		; Si esta donde la vuelta pasada, dispara
	call el_ordenador_con_el_balon		;35f7   ; finta si hay un rival a seis puntos
	ld e,(ix+004h)		;35fa   ; su columna
	ld d,(ix+005h)		;35fd   ; su linea
	ld (03680h),de		;3600   ; guarda donde estaba el del ordenador
	ld hl,(0367eh)		;3604   ; donde estaba la vuelta pasada
	and a			;3607   ; quita el acarreo antes de restar
	sbc hl,de		;3608   ; donde estaba el del ordenador hace dos - DE
	jr nz,el_disparo_a_medias		;360a   ; no: una de cada dos veces
	ld d,a			;360c
	ld a,(03cf0h)		;360d   ; si se espera a que saque
	and a			;3610   ; es cero? (si se espera a que saque)
	ld a,d			;3611
	jr nz,decide_y_no_se_atasca_1		;3612   ; no: adelante, a 0x361C: lleva dos vueltas en el mismo sitio
	ld a,(ix+001h)		;3614   ; su clase
	cp 081h		;3617   ; su clase: 0x81?
	ld a,d			;3619
	jr z,el_disparo_a_medias		;361a   ; si: una de cada dos veces
decide_y_no_se_atasca_1:
	or 010h		;361c   ; lleva dos vueltas en el mismo sitio: dispara para soltarse
el_disparo_a_medias:		; Una de cada dos veces
	ld d,a			;361e
	ld a,(01c97h)		;361f   ; lo que falta para seguir jugando
	and a			;3622   ; es cero? (lo que falta para seguir jugando)
	jr z,el_disparo_a_medias_1		;3623   ; si: adelante, a 0x3627: un bit del registro R
	res 4,d		;3625   ; quita el bit 4 de D
el_disparo_a_medias_1:
	bit 4,d		;3627   ; bit 4 de D?
	jr z,el_disparo_a_medias_2		;3629   ; no: adelante, a 0x3631: donde estaba el del ordenador hace dos
	ld a,r		;362b   ; un bit del registro R
	and 010h		;362d   ; un numero al azar: solo los bits de 0x10
	xor d			;362f   ; un numero al azar, comparado, bit a bit, con D
	ld d,a			;3630   ; un numero al azar, a D
el_disparo_a_medias_2:
	ld a,d			;3631   ; un numero al azar, a A
	ld de,0367eh		;3632   ; donde estaba el del ordenador hace dos vueltas
	ld hl,03680h		;3635   ; donde estaba el del ordenador
	ld bc,00002h		;3638   ; 2 bytes
	ldir		;363b   ; copia donde estaba el del ordenador en: donde estaba el del ordenador hace
	ld e,a			;363d   ; un numero al azar, a E
	and 00ch		;363e   ; un numero al azar: solo los bits de 0x0C
	cp 00ch		;3640   ; un numero al azar: 0x0C?
	jr nz,el_disparo_a_medias_3		;3642   ; no: adelante, a 0x364F
	ld a,e			;3644   ; un numero al azar, a A
	and 013h		;3645   ; un numero al azar: solo los bits de 0x13
	ld e,a			;3647   ; un numero al azar, a E
	ld a,(09769h)		;3648   ; el segundo mando de la vuelta pasada
	and 00ch		;364b   ; el segundo mando de la vuelta pasada: solo los bits de 0x0C
	or e			;364d   ; el segundo mando de la vuelta pasada, junto con un numero al azar
	ld e,a			;364e   ; el segundo mando de la vuelta pasada, a E
el_disparo_a_medias_3:
	ld a,e			;364f   ; el segundo mando de la vuelta pasada, a A
	and 003h		;3650   ; el segundo mando de la vuelta pasada: solo los bits de 3
	cp 003h		;3652   ; el segundo mando de la vuelta pasada: 3?
	jr nz,espera_entre_disparos		;3654   ; no: seis vueltas
	ld a,e			;3656   ; el segundo mando de la vuelta pasada, a A
	and 01ch		;3657   ; el segundo mando de la vuelta pasada: solo los bits de 0x1C
	ld e,a			;3659   ; el segundo mando de la vuelta pasada, a E
	ld a,(09769h)		;365a   ; el segundo mando de la vuelta pasada
	and 003h		;365d   ; el segundo mando de la vuelta pasada: solo los bits de 3
	or e			;365f   ; el segundo mando de la vuelta pasada, junto con el segundo mando de la vuelta pasada
	ld e,a			;3660   ; el segundo mando de la vuelta pasada, a E
espera_entre_disparos:		; Seis vueltas
	ld hl,0367dh		;3661   ; tras disparar, seis vueltas sin hacerlo
	ld a,(hl)			;3664   ; lee la espera entre disparos del ordenador
	and a			;3665   ; mira si A es cero
	ld a,e			;3666   ; si el que la lleva es el portero, no hace nada, a A
	jr z,espera_entre_disparos_1		;3667   ; si: adelante, a 0x366E: el segundo mando
	res 4,e		;3669   ; quita el bit 4 de si el que la lleva es el portero, no hace nada
	dec (hl)			;366b   ; la espera entre disparos del ordenador - 1
	jr guarda_lo_pensado		;366c   ; como si fuera el mando
espera_entre_disparos_1:
	bit 4,e		;366e   ; bit 4 de si el que la lleva es el portero, no hace nada?
	jr z,guarda_lo_pensado		;3670   ; no: como si fuera el mando
	ld (hl),006h		;3672   ; 6, en la espera entre disparos del ordenador
guarda_lo_pensado:		; Como si fuera el mando
	ld a,e			;3674   ; si el que la lleva es el portero, no hace nada, a A
	ld hl,09767h		;3675   ; el segundo mando
	and 01fh		;3678   ; si el que la lleva es el portero, no hace nada: solo los bits de 0x1F
	ld (hl),a			;367a   ; lo guarda en el segundo mando
	ld e,a			;367b   ; si el que la lleva es el portero, no hace nada, a E
	ret			;367c   ; fin de guarda_lo_pensado

; ----------------------------------------------------------------------
; DATOS cuentas_del_ordenador: Espera para disparar y donde estaba
;   0x367d..0x3682  (5 bytes)
DATA_cuentas_del_ordenador:
	defb 000h,000h,000h,000h,000h	; 367d

; ======================================================================
; CODIGO 0x3682..0x36f1  (111 bytes)
; ======================================================================


el_ordenador_con_el_balon:		; Finta si hay un rival a seis puntos; si no, mira el mapa de rumbos
	ld a,(ix+00bh)		;3682   ; si lleva la flecha
	cp 002h		;3685   ; si lleva la flecha: 2?
	jp nz,el_ordenador_sin_el_balon		;3687   ; no: va a por el, o el portero tapa el angulo
	ld a,(01c9bh)		;368a   ; en mitad de una finta
	and a			;368d   ; es cero? (en mitad de una finta)
	jp z,mira_si_hay_que_fintar		;368e   ; si: el que va a por el
	ld hl,(01c9ch)		;3691   ; por donde va la finta
	ld a,(hl)			;3694   ; lee por donde va la finta
	inc hl			;3695   ; HL al byte siguiente de por donde va la finta
	ld (01c9ch),hl		;3696   ; guarda por donde va la finta
	cp 0ffh		;3699   ; se acabo la finta
	ret nz			;369b   ; sale de el_ordenador_con_el_balon si no es igual (se acabo la finta)
	xor a			;369c   ; A a cero, para si el ordenador esta haciendo una finta
	ld (01c9bh),a		;369d   ; guarda si el ordenador esta haciendo una finta
	ld (03769h),a		;36a0   ; guarda la cuenta para volver a mirar el mapa
	jp mira_el_mapa_de_rumbos		;36a3   ; cada ocho vueltas
mira_si_hay_que_fintar:		; El que va a por el
	ld iy,(01c9eh)		;36a6   ; la ficha del primero que lleva la flecha
	ld a,(ix+005h)		;36aa   ; su linea
	cp 0d8h		;36ad   ; a esa altura ya no finta: solo mira el mapa
	jr nc,$+128		;36af   ; no: cada ocho vueltas
	sub 006h		;36b1   ; seis puntos de largo
	cp (iy+005h)		;36b3   ; su linea
	jp nc,mira_el_mapa_de_rumbos		;36b6   ; no: cada ocho vueltas
	add a,012h		;36b9   ; por los dos lados
	cp (iy+005h)		;36bb   ; su linea
	jp c,mira_el_mapa_de_rumbos		;36be   ; si: cada ocho vueltas
	ld a,(ix+004h)		;36c1   ; y seis de lado
	add a,0fah		;36c4   ; y seis de lado + 0xFA
	cp (iy+004h)		;36c6   ; su columna
	jp nc,mira_el_mapa_de_rumbos		;36c9   ; no: cada ocho vueltas
	add a,012h		;36cc   ; por los dos lados
	cp (iy+004h)		;36ce   ; su columna
	jp c,mira_el_mapa_de_rumbos		;36d1   ; si: cada ocho vueltas
	ld a,001h		;36d4   ; 1, para si el ordenador esta haciendo una finta
	ld (01c9bh),a		;36d6   ; guarda si el ordenador esta haciendo una finta
	ld a,r		;36d9   ; una de las cuatro, con el registro R
	and 003h		;36db   ; un numero al azar: solo los bits de 3
	ld hl,036f1h		;36dd   ; direccion de las cuatro
	add a,a			;36e0   ; un numero al azar + un numero al azar
	add a,l			;36e1   ; un numero al azar + un numero al azar + direccion de las cuatro, byte bajo
	ld l,a			;36e2   ; un numero al azar + un numero + direccion de las, a L
	ld a,h			;36e3
	adc a,000h		;36e4   ; A + 0, con el acarreo
	ld h,a			;36e6
	ld a,(hl)			;36e7   ; lee el byte que toca
	inc hl			;36e8   ; HL al byte siguiente, que es el que toca
	ld h,(hl)			;36e9
	ld l,a			;36ea
	ld a,(hl)			;36eb   ; lee el byte que toca
	inc hl			;36ec   ; HL al byte siguiente, para la proxima
	ld (01c9ch),hl		;36ed   ; guarda por donde va la finta
	ret			;36f0   ; fin de mira_si_hay_que_fintar

; ----------------------------------------------------------------------
; DATOS fintas: Direccion de las cuatro
;   0x36f1..0x36f9  (8 bytes)
DATA_fintas:
	defb 0f9h,036h,00ah,037h,017h,037h,022h,037h	; 36f1  .6.7.7"7

; ----------------------------------------------------------------------
; DATOS rumbos_de_las_fintas: Hasta un 255
;   0x36f9..0x372f  (54 bytes)
DATA_rumbos_de_las_fintas:
	defb 008h,008h,001h,001h,001h,001h,005h,005h,005h,005h,006h,006h,006h,006h,004h,004h	; 36f9  ................
	defb 0ffh,002h,002h,002h,002h,009h,009h,005h,005h,005h,005h,004h,004h,0ffh,002h,002h	; 3709  ................
	defb 002h,002h,006h,006h,006h,006h,004h,004h,0ffh,00ah,00ah,00ah,00ah,009h,009h,009h	; 3719  ................
	defb 009h,005h,005h,005h,005h,0ffh	; 3729

; ======================================================================
; CODIGO 0x372f..0x3768  (57 bytes)
; ======================================================================


mira_el_mapa_de_rumbos:		; Cada ocho vueltas
	ld hl,03769h		;372f   ; la cuenta para volver a mirar
	ld a,(hl)			;3732   ; lee la cuenta para volver a mirar el mapa
	dec (hl)			;3733   ; la cuenta para volver a mirar el mapa - 1
	and a			;3734   ; vale lo que dijo la ultima vez
	ld a,(03768h)		;3735   ; el rumbo que dijo el mapa
	ret nz			;3738   ; sale de mira_el_mapa_de_rumbos si no es cero: el rumbo que dijo el mapa
	ld (hl),007h		;3739   ; 7, en la cuenta para volver a mirar el mapa
	ld b,000h		;373b
	ld h,b			;373d
	ld a,(ix+004h)		;373e   ; su columna
	and 0f8h		;3741   ; su columna: solo los bits de 0xF8
	rrca			;3743   ; su columna: gira a la derecha
	rrca			;3744   ; su columna: gira a la derecha
	rrca			;3745   ; su columna: gira a la derecha
	ld c,a			;3746   ; su columna, a C
	push bc			;3747   ; guarda BC: hace falta para otra cosa (su linea)
	ld a,(ix+005h)		;3748   ; su linea
	and 0f8h		;374b   ; su linea: solo los bits de 0xF8
	rrca			;374d   ; su linea: gira a la derecha
	ld c,a			;374e   ; su linea, a C
	ld l,a			;374f   ; su linea, a L
	add hl,hl			;3750   ; x 4: su linea
	add hl,hl			;3751   ; x 4: su linea
	add hl,bc			;3752   ; HL + BC
	pop bc			;3753   ; BC otra vez: la casilla del mapa, de ocho en ocho
	add hl,bc			;3754   ; HL + BC
	ld bc,08c5ah		;3755   ; la casilla del mapa, de ocho en ocho
	add hl,bc			;3758   ; HL + la casilla del mapa, de ocho en ocho
	ld a,r		;3759   ; saca un numero al azar y no lo usa
	and 003h		;375b   ; un numero al azar: solo los bits de 3
	ld a,(hl)			;375d   ; lee el byte que toca: el rumbo que dijo el mapa
	ld (03768h),a		;375e   ; guarda el rumbo que dijo el mapa
	ret			;3761   ; fin de mira_el_mapa_de_rumbos
rumbo_sin_disparo:		; El que apunto el mapa, sin el bit de disparo; nadie la llama
	ld a,(03768h)		;3762   ; el rumbo que dijo el mapa
	and 00fh		;3765   ; el rumbo que dijo el mapa: solo los bits de 0x0F
	ret			;3767   ; fin de rumbo_sin_disparo

; ----------------------------------------------------------------------
; DATOS rumbo_del_mapa: El ultimo leido y su cuenta
;   0x3768..0x376a  (2 bytes)
DATA_rumbo_del_mapa:
	defb 001h,000h	; 3768

; ======================================================================
; CODIGO 0x376a..0x3880  (278 bytes)
; ======================================================================


el_ordenador_sin_el_balon:		; Va a por el, o el portero tapa el angulo
	ld bc,(01f40h)		;376a   ; la columna del balon
	res 0,b		;376e   ; redondeado a dos puntos
	res 0,c		;3770   ; quita el bit 0 de la columna del balon, byte bajo
	ld d,004h		;3772
	ld a,(01ca2h)		;3774   ; que equipo tiene el balon
	and a			;3777   ; es cero? (que equipo tiene el balon)
	jr z,va_a_por_el_balon		;3778   ; si: rumbo hacia el
	ld a,(ix+001h)		;377a   ; su clase
	cp 081h		;377d   ; un portero no sale a por el que lo lleva
	jr nz,no_se_pasa_del_balon		;377f   ; no: baja mientras lo tenga por delante
	ld iy,(01c9eh)		;3781   ; la ficha del primero que lleva la flecha
	ld a,c			;3785   ; la columna del balon, byte bajo, a A
	cp 030h		;3786   ; la columna del balon, byte bajo: 0x30?
	jr c,el_portero_tapa_el_angulo		;3788   ; si: se mueve la cuarta parte que el que ataca
	cp 060h		;378a   ; la columna del balon, byte bajo: 0x60?
	jr nc,el_portero_tapa_el_angulo		;378c   ; no: se mueve la cuarta parte que el que ataca
	ld a,b			;378e   ; la columna del balon, byte alto, a A
	cp 030h		;378f   ; la columna del balon, byte alto: 0x30?
	jr c,va_a_por_el_balon		;3791   ; si: rumbo hacia el
el_portero_tapa_el_angulo:		; Se mueve la cuarta parte que el que ataca
	ld a,(iy+004h)		;3793   ; la cuarta parte de lo que se aparta el que ataca
	sub 010h		;3796   ; la cuarta parte de lo que se aparta el que ataca - 0x10
	srl a		;3798   ; la cuarta parte de lo que se aparta el que ataca: entre 2
	srl a		;379a   ; la cuarta parte de lo que se aparta el que ataca: entre 2
	add a,040h		;379c   ; el centro de su porteria
	ld c,a			;379e   ; la cuarta parte de lo que se aparta el que ataca, a C
	res 0,c		;379f   ; quita el bit 0 de la cuarta parte de lo que se aparta el que ataca
	ld b,014h		;37a1   ; 20 vueltas
	jr va_a_por_el_balon		;37a3   ; rumbo hacia el
no_se_pasa_del_balon:		; Baja mientras lo tenga por delante
	ld a,(ix+005h)		;37a5   ; el balon le queda por detras: va recto hacia el
	add a,007h		;37a8   ; el balon le queda por detras: va recto hacia el + 7
	cp b			;37aa   ; el balon le queda por detras, contra la columna del balon, byte alto
	jr c,va_de_lado		;37ab   ; si: la columna
va_a_por_el_balon:		; Rumbo hacia el
	ld d,000h		;37ad
	ld a,(ix+005h)		;37af   ; su linea
	cp b			;37b2   ; su linea, contra la columna del balon, byte alto
	jr z,va_de_lado		;37b3   ; si: la columna
	ld d,004h		;37b5
	jr c,va_de_lado		;37b7   ; si: la columna
	ld d,008h		;37b9
va_de_lado:		; La columna
	ld e,000h		;37bb
	ld a,(ix+004h)		;37bd   ; su columna
	cp c			;37c0   ; su columna, contra la columna del balon, byte bajo
	jr z,se_tira_o_no		;37c1   ; si: persiguiendo al que lo lleva, una de cada dos veces
	ld e,001h		;37c3
	jr c,se_tira_o_no		;37c5   ; si: persiguiendo al que lo lleva, una de cada dos veces
	ld e,002h		;37c7
se_tira_o_no:		; Persiguiendo al que lo lleva, una de cada dos veces
	ld a,d			;37c9   ; DE es cero?
	or e			;37ca   ; cero si los dos bytes de DE lo son
	ld d,a			;37cb
	ld a,(ix+001h)		;37cc   ; su clase
	cp 081h		;37cf   ; su clase: 0x81?
	ld a,(01f47h)		;37d1   ; como va el balon
	jr z,el_portero_se_tira		;37d4   ; si: con el balon suelto cerca de su puerta
	cp 001h		;37d6   ; el balon va en un pie
	ld a,d			;37d8
	ret nz			;37d9   ; sale de se_tira_o_no si no es cero: el balon va en un pie
	bit 3,a		;37da   ; solo si le persigue hacia arriba
	ret z			;37dc   ; sale de se_tira_o_no si es cero: solo si le persigue hacia arriba
	ld a,r		;37dd   ; la mitad de las veces se tira
	and 001h		;37df   ; un numero al azar: solo los bits de 1
	jr z,dispara_al_azar		;37e1   ; si: un bit del registro R
	ld a,d			;37e3
	ret			;37e4   ; fin de se_tira_o_no
el_portero_se_tira:		; Con el balon suelto cerca de su puerta
	and a			;37e5   ; mira si A es cero
	ld a,d			;37e6
	ret nz			;37e7   ; sale de el_portero_se_tira si no es cero
	ld a,(01f41h)		;37e8   ; la linea del balon
	cp 00ch		;37eb   ; a partir de la linea 0x0C
	jr c,rumbo_pensado		;37ed   ; si: lo devuelve
	cp 030h		;37ef   ; y hasta la 0x30
	jr nc,rumbo_pensado		;37f1   ; no: lo devuelve
dispara_al_azar:		; Un bit del registro R
	ld a,r		;37f3   ; un numero al azar: el registro R
	and 010h		;37f5   ; un numero al azar: solo los bits de 0x10
	or d			;37f7   ; un numero al azar, junto con D
	ld d,a			;37f8   ; un numero al azar, a D
rumbo_pensado:		; Lo devuelve
	ld a,d			;37f9
	ret			;37fa   ; fin de rumbo_pensado
sitios_del_saque_inicial:		; Y enciende las 26 fichas
	ld hl,03914h		;37fb   ; la formacion del centro
	ld ix,01ccbh		;37fe   ; la ficha del primer portero
	ld de,00019h		;3802   ; 25: para sumarlo
	ld b,01ah		;3805   ; 26 vueltas
	xor a			;3807   ; A a cero, para sus tarjetas, o si se ve
sitios_del_saque_inicial_1:
	ld (ix+009h),a		;3808   ; guarda sus tarjetas, o si se ve
	ld (ix+00bh),a		;380b   ; guarda si lleva la flecha
	add ix,de		;380e   ; IX, 25 mas: a lo que sigue
	djnz sitios_del_saque_inicial_1		;3810   ; repite desde 0x3808, 26 vueltas: sus tarjetas, o si se ve
coloca_a_todos:		; Las 26 posiciones de HL
	ld ix,01ccbh		;3812   ; la ficha del primer portero
	ld de,00019h		;3816
	ld b,01ah		;3819   ; 26 vueltas
coloca_a_uno:		; Columna y linea
	xor a			;381b   ; A a cero, para su jugada
	ld (ix+008h),a		;381c   ; guarda su jugada
	ld (ix+00ah),a		;381f   ; guarda el paso del dibujo
	ld a,(hl)			;3822   ; lee la formacion del centro
	inc hl			;3823   ; HL al byte siguiente de la formacion del centro
	ld (ix+004h),a		;3824   ; guarda su columna
	ld a,(hl)			;3827   ; lee la formacion del centro
	ld (ix+005h),a		;3828   ; guarda su linea
	inc hl			;382b   ; HL al byte siguiente de la formacion del centro
	ld a,(ix+001h)		;382c   ; su clase
	cpl			;382f
	and 080h		;3830   ; su clase: solo los bits de 0x80
	add a,004h		;3832   ; su clase + 4
	ld (ix+011h),a		;3834   ; guarda su dibujo
	add ix,de		;3837   ; IX + DE
	djnz coloca_a_uno		;3839   ; repite desde 0x381B, 26 vueltas: su jugada
	ld hl,03880h		;383b   ; las zonas de los 22
	ld de,038e4h		;383e   ; la formacion de juego
reparte_zonas_y_sitios:		; El rectangulo de HL y el sitio de la pila
	push de			;3841   ; guarda DE, que saldra en HL
	ld ix,01ccbh		;3842   ; la ficha del primer portero
	ld de,00019h		;3846
	ld b,016h		;3849   ; 22 vueltas
zona_de_uno:		; Cuatro bytes
	ld a,(hl)			;384b   ; lee las zonas de los 22
	ld (ix+00dh),a		;384c   ; guarda el tope izquierdo de su zona
	inc hl			;384f   ; HL al byte siguiente de las zonas de los 22
	ld a,(hl)			;3850   ; lee las zonas de los 22
	ld (ix+00eh),a		;3851   ; guarda el tope de arriba de su zona
	inc hl			;3854   ; HL al byte siguiente de las zonas de los 22
	ld a,(hl)			;3855   ; lee las zonas de los 22
	ld (ix+00fh),a		;3856   ; guarda el tope derecho de su zona
	inc hl			;3859   ; HL al byte siguiente de las zonas de los 22
	ld a,(hl)			;385a   ; lee las zonas de los 22
	ld (ix+010h),a		;385b   ; guarda el tope de abajo de su zona
	inc hl			;385e   ; HL al byte siguiente de las zonas de los 22
	add ix,de		;385f   ; IX + DE
	djnz zona_de_uno		;3861   ; repite desde 0x384B, 22 vueltas: el tope izquierdo de su zona
	pop hl			;3863   ; HL, con lo que habia en DE
	ld ix,01ccbh		;3864   ; la ficha del primer portero
	ld de,00019h		;3868
	ld b,016h		;386b   ; 22 vueltas
sitio_de_uno:		; Dos bytes
	ld a,(hl)			;386d   ; lee el byte que toca: la columna de su sitio
	ld (ix+017h),a		;386e   ; guarda la columna de su sitio
	inc hl			;3871   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;3872   ; lee el byte que toca: la linea de su sitio
	ld (ix+018h),a		;3873   ; guarda la linea de su sitio
	ld (ix+006h),000h		;3876   ; su rumbo, a cero
	inc hl			;387a   ; HL al byte siguiente, para la proxima
	add ix,de		;387b   ; IX + DE
	djnz sitio_de_uno		;387d   ; repite desde 0x386D, 22 vueltas: la columna de su sitio
	ret			;387f   ; fin de sitio_de_uno

; ----------------------------------------------------------------------
; DATOS zonas: De los 22 jugadores, los dos lineas y el arbitro: donde puede
;   andar cada uno
;   0x3880..0x38e4  (100 bytes)
DATA_zonas:
	defb 038h,0e0h,068h,0f0h,018h,0a8h,040h,0e8h,030h,0b8h,070h,0e8h,060h,0a8h,088h,0e8h	; 3880  8.h...@.0.p.`...
	defb 028h,060h,058h,0b8h,048h,058h,078h,0b0h,018h,038h,038h,0c8h,068h,038h,088h,0c8h	; 3890  (`X.HXx..88.h8..
	defb 018h,018h,040h,050h,030h,018h,070h,060h,060h,018h,088h,050h,038h,010h,068h,020h	; 38a0  ..@P0.p``..P8.h 
	defb 060h,018h,088h,058h,030h,018h,070h,048h,018h,018h,040h,058h,048h,048h,078h,0a0h	; 38b0  `..X0.pH..@XHHx.
	defb 028h,050h,058h,0a8h,068h,038h,088h,0c8h,018h,038h,038h,0c8h,060h,0b0h,088h,0e8h	; 38c0  (PX.h8...88.`...
	defb 030h,0a0h,070h,0e8h,018h,0b0h,040h,0e8h,008h,008h,010h,0f8h,090h,008h,098h,0f8h	; 38d0  0.p...@.........
	defb 010h,010h,090h,0f0h	; 38e0

; ----------------------------------------------------------------------
; DATOS formacion_de_juego: Donde se colocan en cada saque
;   0x38e4..0x3914  (48 bytes)
DATA_formacion_de_juego:
	defb 050h,0eah,038h,0d4h,058h,0cch,078h,0d4h,040h,090h,068h,078h,028h,068h,080h,0a8h	; 38e4  P.8.X.x.@.hx(h..
	defb 030h,040h,048h,050h,070h,048h,050h,014h,068h,02ch,048h,034h,028h,02ch,060h,06ch	; 38f4  0@HPpHP.h,H4(,`l
	defb 038h,084h,078h,098h,020h,058h,070h,0c0h,050h,0b0h,030h,0b8h,08fh,020h,000h,000h	; 3904  8.x. Xp.P.0.. ..

; ----------------------------------------------------------------------
; DATOS formacion_de_centro_inicial: Columna y linea de los 26
;   0x3914..0x3948  (52 bytes)
DATA_formacion_de_centro_inicial:
	defb 050h,0eah,028h,0c0h,050h,0d4h,078h,0c0h,038h,0a8h,068h,0a8h,050h,094h,080h,0a0h	; 3914  P.(.P.x.8.h.P...
	defb 030h,088h,050h,08ch,060h,084h,050h,014h,078h,040h,050h,02ch,028h,040h,068h,058h	; 3924  0.P.`.P.x@P,(@hX
	defb 038h,058h,078h,078h,020h,060h,060h,070h,050h,078h,040h,078h,008h,008h,090h,008h	; 3934  8Xxx ``pPx@x....
	defb 028h,008h,050h,080h	; 3944

; ----------------------------------------------------------------------
; DATOS formacion_en_fila: La del desfile
;   0x3948..0x3974  (44 bytes)
DATA_formacion_en_fila:
	defb 040h,096h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,040h,06ch,040h,072h,040h,07eh,040h,084h	; 3948  @.......@l@r@~@.
	defb 040h,08ah,040h,078h,040h,090h,062h,06ch,000h,000h,000h,000h,000h,000h,062h,096h	; 3958  @.@x@.bl......b.
	defb 062h,072h,062h,07eh,062h,084h,062h,08ah,062h,078h,062h,090h	; 3968  brb~b.b.bxb.

; ======================================================================
; CODIGO 0x3974..0x3aab  (311 bytes)
; ======================================================================


celebraciones:		; El reloj corre, salvo mientras se celebra un gol
	ld a,001h		;3974   ; 1, para si corre el reloj
	ld (011b0h),a		;3976   ; guarda si corre el reloj
	call el_que_saca_va_al_balon		;3979   ; andando hasta el sitio
	ld hl,01caeh		;397c   ; lo que queda de celebracion
	ld a,(hl)			;397f   ; lee lo que queda de celebracion
	and a			;3980   ; mira si A es cero
	jp z,mano_del_portero		;3981   ; si: cuenta lo que retiene el balon
	xor a			;3984   ; el reloj, parado mientras se celebra
	ld (011b0h),a		;3985   ; guarda si corre el reloj
	ld a,(hl)			;3988   ; lee lo que queda de celebracion
	dec (hl)			;3989   ; lo que queda de celebracion - 1
	jp z,saque_preparado		;398a   ; si: pita, coloca a los 26 y espera el disparo
	cp 014h		;398d   ; el marcador sube cuando quedan 20 vueltas
	jr nc,los_que_celebran		;398f   ; no: corren hacia el que ha marcado
	xor a			;3991   ; A a cero, para si el gol es del 9
	ld (01ca5h),a		;3992   ; guarda si el gol es del 9
	call 0867eh		;3995   ; al equipo que lo ha marcado
	ld a,(086deh)		;3998   ; los goles del primer equipo
	cp 009h		;399b   ; nueve goles
	jr z,celebraciones_1		;399d   ; si: adelante, a 0x39A6: acaba el partido poniendo el reloj a cero
	ld a,(086dfh)		;399f   ; los goles del segundo equipo
	cp 009h		;39a2   ; los goles del segundo equipo: 9?
	jr nz,celebraciones_2		;39a4   ; no: adelante, a 0x39AC: la columna del balon
celebraciones_1:
	ld hl,00000h		;39a6   ; acaba el partido poniendo el reloj a cero
	ld (08b92h),hl		;39a9   ; guarda los minutos
celebraciones_2:
	ld h,080h		;39ac
	ld l,050h		;39ae
	ld (01f40h),hl		;39b0   ; guarda la columna del balon
los_que_celebran:		; Corren hacia el que ha marcado
	ld a,(01cb0h)		;39b3   ; la linea del que ha marcado
	res 0,a		;39b6   ; quita el bit 0 de la linea del que ha marcado
	ld c,a			;39b8   ; la linea del que ha marcado, a C
	ld hl,01ccbh		;39b9   ; la ficha del primer portero
	ld de,01ddeh		;39bc   ; la ficha del segundo portero
	ld a,(01cafh)		;39bf   ; que equipo ha marcado
	cp 001h		;39c2   ; que equipo ha marcado: 1?
	jr z,los_que_celebran_1		;39c4   ; si: adelante, a 0x39C7: 11 vueltas
	ex de,hl			;39c6   ; HL pasa a DE: la ficha del primer portero
los_que_celebran_1:
	push de			;39c7   ; guarda DE, que saldra en IX
	push hl			;39c8   ; HL pasa a IX
	pop ix		;39c9   ; y ya esta en IX
	ld de,00019h		;39cb
	ld b,00bh		;39ce   ; 11 vueltas
uno_que_celebra:		; A la banda derecha, a la altura del que ha marcado
	ld a,(ix+00ah)		;39d0   ; el paso del dibujo
	and 003h		;39d3   ; el paso del dibujo: solo los bits de 3
	ld (ix+00ah),a		;39d5   ; guarda el paso del dibujo
	ld (ix+008h),006h		;39d8   ; los brazos arriba
	ld a,(ix+005h)		;39dc   ; y hacia la linea del que ha marcado
	res 0,a		;39df   ; quita el bit 0 de y hacia la linea del que ha marcado
	cp c			;39e1   ; y hacia la linea del que ha marcado, contra C
	ld a,001h		;39e2   ; a la derecha
	jr z,corre_a_celebrar		;39e4   ; si: con el dibujo de los brazos arriba
	ld a,005h		;39e6   ; 5, para su rumbo
	jr c,corre_a_celebrar		;39e8   ; si: con el dibujo de los brazos arriba
	ld a,009h		;39ea   ; 9, para su rumbo
corre_a_celebrar:		; Con el dibujo de los brazos arriba
	ld (ix+006h),a		;39ec   ; guarda su rumbo
	ld (ix+00ch),a		;39ef   ; guarda el rumbo de la jugada
	add ix,de		;39f2   ; IX + DE
	djnz uno_que_celebra		;39f4   ; repite desde 0x39D0, 11 vueltas: el paso del dibujo
	pop ix		;39f6   ; IX, con lo que habia en DE
	ld b,00bh		;39f8   ; 11 vueltas
uno_que_ha_encajado:		; Se queda quieto
	ld (ix+006h),000h		;39fa   ; su rumbo, a cero
	ld (ix+00ch),000h		;39fe   ; el rumbo de la jugada, a cero
	ld (ix+00ah),a		;3a02   ; guarda el paso del dibujo
	add ix,de		;3a05   ; IX + DE
	djnz uno_que_ha_encajado		;3a07   ; repite desde 0x39FA, 11 vueltas: su rumbo, a cero
mano_del_portero:		; Cuenta lo que retiene el balon
	ld a,(01ca2h)		;3a09   ; que equipo tiene el balon
	cp 001h		;3a0c   ; que equipo tiene el balon: 1?
	ld ix,(01c9eh)		;3a0e   ; la ficha del primero que lleva la flecha
	jr z,el_portero_la_suelta		;3a12   ; si: A las siete vueltas, a sacar de puerta
	ld ix,(01ca0h)		;3a14   ; la ficha del segundo que lleva la flecha
el_portero_la_suelta:		; A las siete vueltas, a sacar de puerta
	ld hl,03aabh		;3a18   ; lo que aguanta el balon el portero
	ld a,(hl)			;3a1b   ; lee lo que aguanta el balon el portero
	and a			;3a1c   ; mira si A es cero
	jr z,la_coge_el_portero		;3a1d   ; si: si la pelota es suya
	dec (hl)			;3a1f   ; una vuelta menos con el balon en las manos
	jr nz,la_coge_el_portero		;3a20   ; no: si la pelota es suya
	ld a,(ix+001h)		;3a22   ; su clase
	res 7,a		;3a25   ; quita el bit 7 de su clase
	cp 001h		;3a27   ; su clase: 1?
	jr nz,la_coge_el_portero		;3a29   ; no: si la pelota es suya
	ld e,(ix+004h)		;3a2b   ; a la septima, saque de puerta sin que nadie lo pida
	ld d,(ix+005h)		;3a2e   ; su linea
	ld h,09dh		;3a31
	ld l,008h		;3a33
	ld a,00bh		;3a35
	bit 7,(ix+001h)		;3a37   ; es del segundo equipo?
	jr z,el_portero_la_suelta_1		;3a3b   ; no: adelante, a 0x3A43
	ld h,01dh		;3a3d
	ld l,004h		;3a3f
	ld a,007h		;3a41
el_portero_la_suelta_1:
	push hl			;3a43   ; guarda HL, que saldra en DE
	exx			;3a44   ; cambia al otro juego de registros
	pop de			;3a45   ; DE, con lo que habia en HL
	ld l,e			;3a46
	ld c,a			;3a47
	ld e,002h		;3a48
	ld h,007h		;3a4a
	exx			;3a4c   ; vuelve a los de antes: si ha sido gol
	push ix		;3a4d   ; IX pasa a IY
	pop iy		;3a4f   ; y ya esta en IY
	ld a,(01cadh)		;3a51   ; si ha sido gol
	and a			;3a54   ; es cero? (si ha sido gol)
	ld a,001h		;3a55
	jp z,pide_un_saque		;3a57   ; si: para el juego
la_coge_el_portero:		; Si la pelota es suya
	ld hl,03aabh		;3a5a   ; lo que aguanta el balon el portero
	ld a,(01ca3h)		;3a5d   ; el numero del que tiene el balon
	cp 0ffh		;3a60   ; es 0xFF? (del que tiene el balon)
	jr z,no_la_tiene		;3a62   ; si: se apunta
	ld d,a			;3a64   ; el numero del que tiene el balon, a D
	ld a,(ix+001h)		;3a65   ; su clase
	cp d			;3a68   ; su clase, contra el numero del que tiene el balon
	jr nz,no_la_tiene		;3a69   ; no: se apunta
	ld a,(ix+001h)		;3a6b   ; su clase
	and 07fh		;3a6e   ; su clase: solo los bits de 0x7F
	cp 001h		;3a70   ; su clase: 1?
	jr nz,ya_la_tenia		;3a72   ; no: no la vuelve a coger
	ld a,(03aach)		;3a74   ; si el portero ya la tenia
	and a			;3a77   ; es cero? (si el portero ya la tenia)
	jr nz,ya_la_tenia		;3a78   ; no: no la vuelve a coger
	ld a,(03cf0h)		;3a7a   ; si se espera a que saque
	and a			;3a7d   ; es cero? (si se espera a que saque)
	jr nz,ya_la_tenia		;3a7e   ; no: no la vuelve a coger
	ld (hl),007h		;3a80   ; 7, en lo que aguanta el balon el portero
	ld a,(ix+008h)		;3a82   ; su jugada
	and a			;3a85   ; es cero? (su jugada)
	jr nz,ya_la_tenia		;3a86   ; no: no la vuelve a coger
	ld a,r		;3a88   ; un numero al azar: el registro R
	and 003h		;3a8a   ; un numero al azar: solo los bits de 3
	jr nz,gira_hacia_un_lado		;3a8c   ; no: al azar
	inc a			;3a8e   ; un numero al azar + 1
gira_hacia_un_lado:		; Al azar
	ld (ix+007h),a		;3a8f   ; al azar, hacia un lado
	ld (ix+006h),a		;3a92   ; guarda su rumbo
	ld (ix+00ch),a		;3a95   ; guarda el rumbo de la jugada
	ld (ix+008h),001h		;3a98   ; su jugada: 1
	ld (ix+00ah),000h		;3a9c   ; el paso del dibujo, a cero
ya_la_tenia:		; No la vuelve a coger
	ld a,001h		;3aa0   ; 1, para si el portero ya la tenia
	ld (03aach),a		;3aa2   ; guarda si el portero ya la tenia
	ret			;3aa5   ; fin de ya_la_tenia
no_la_tiene:		; Se apunta
	xor a			;3aa6   ; A a cero, para si el portero ya la tenia
	ld (03aach),a		;3aa7   ; guarda si el portero ya la tenia
	ret			;3aaa   ; fin de no_la_tiene

; ----------------------------------------------------------------------
; DATOS cuenta_del_portero: Cuanto lleva con el balon
;   0x3aab..0x3aad  (2 bytes)
DATA_cuenta_del_portero:
	defb 000h,000h	; 3aab

; ======================================================================
; CODIGO 0x3aad..0x3ce2  (565 bytes)
; ======================================================================


el_que_saca_va_al_balon:		; Andando hasta el sitio
	ld a,(01c97h)		;3aad   ; lo que falta para seguir jugando
	and a			;3ab0   ; es cero? (lo que falta para seguir jugando)
	ret z			;3ab1   ; sale de el_que_saca_va_al_balon si es cero: lo que falta para seguir jugando
	ld a,(03cf2h)		;3ab2   ; si ha habido falta
	and a			;3ab5   ; es cero? (si ha habido falta)
	ret nz			;3ab6   ; sale de el_que_saca_va_al_balon si no es cero: si ha habido falta
	ld ix,(03ceah)		;3ab7   ; la ficha del que saca
	ld hl,(03ceeh)		;3abb   ; desde donde se saca
	ld de,00000h		;3abe
	res 0,h		;3ac1   ; quita el bit 0 de desde donde se saca, byte alto
	res 0,l		;3ac3   ; quita el bit 0 de desde donde se saca, byte bajo
	ld a,(ix+004h)		;3ac5   ; su columna
	res 0,a		;3ac8   ; quita el bit 0 de su columna
	cp l			;3aca   ; su columna, contra desde donde se saca, byte bajo
	jr z,el_que_saca_va_al_balon_1		;3acb   ; si: adelante, a 0x3AD3: su linea
	ld e,001h		;3acd
	jr c,el_que_saca_va_al_balon_1		;3acf   ; si: adelante, a 0x3AD3: su linea
	ld e,002h		;3ad1
el_que_saca_va_al_balon_1:
	ld a,(ix+005h)		;3ad3   ; su linea
	res 0,a		;3ad6   ; quita el bit 0 de su linea
	cp h			;3ad8   ; su linea, contra desde donde se saca, byte alto
	jr z,el_que_saca_va_al_balon_2		;3ad9   ; si: adelante, a 0x3AE1: su rumbo
	ld d,004h		;3adb
	jr c,el_que_saca_va_al_balon_2		;3add   ; si: adelante, a 0x3AE1: su rumbo
	ld d,008h		;3adf
el_que_saca_va_al_balon_2:
	ld a,d			;3ae1   ; DE es cero?
	or e			;3ae2   ; cero si los dos bytes de DE lo son
	ld (ix+006h),a		;3ae3   ; guarda su rumbo
	and a			;3ae6   ; mira si A es cero
	ret nz			;3ae7   ; sale de el_que_saca_va_al_balon si no es cero: su rumbo
	ld a,(03ce6h)		;3ae8   ; el dibujo del que saca
	ld (ix+011h),a		;3aeb   ; guarda su dibujo
	ld a,(ix+001h)		;3aee   ; su clase
	and 07fh		;3af1   ; su clase: solo los bits de 0x7F
	cp 001h		;3af3   ; su clase: 1?
	ret z			;3af5   ; sale de el_que_saca_va_al_balon si es igual
	ld hl,(03ceeh)		;3af6   ; desde donde se saca
	ld (01f40h),hl		;3af9   ; guarda la columna del balon
	ret			;3afc   ; fin de el_que_saca_va_al_balon
saque_preparado:		; Pita, coloca a los 26 y espera el disparo
	ld hl,01cb1h		;3afd   ; el primer saque del partido
	ld a,(hl)			;3b00   ; lee si es el primer saque
	and a			;3b01   ; mira si A es cero
	jr z,saque_preparado_1		;3b02   ; si: adelante, a 0x3B08: si ha sido gol
	ld (hl),000h		;3b04   ; 0, en si es el primer saque
	jr formacion_de_centro		;3b06   ; la de despues de un gol
saque_preparado_1:
	ld hl,01cadh		;3b08   ; si ha sido gol
	ld a,(hl)			;3b0b   ; lee si ha sido gol
	ld hl,038e4h		;3b0c   ; la formacion de juego
	and a			;3b0f   ; mira si A es cero
	jr z,formacion_puesta		;3b10   ; si: las 26 posiciones, de golpe
formacion_de_centro:		; La de despues de un gol
	ld hl,03914h		;3b12   ; tras un gol, la formacion del centro
formacion_puesta:		; Las 26 posiciones, de golpe
	xor a			;3b15   ; el silbato
	ld de,0aa25h		;3b16   ; el silbato que deja sacar, voz A
	call 0a421h		;3b19   ; borra la ficha de la voz A y le apunta la partitura DE
	ld a,003h		;3b1c   ; 3, para un codigo que nadie lee
	ld (011cch),a		;3b1e   ; guarda un codigo que nadie lee
	call coloca_a_todos		;3b21   ; aparecen de golpe en sus puestos: nadie vuelve andando
	ld hl,(03ceeh)		;3b24   ; desde donde se saca
	ld (01f40h),hl		;3b27   ; guarda la columna del balon
	xor a			;3b2a   ; A a cero, para si el balon va por alto
	ld (01cach),a		;3b2b   ; guarda si el balon va por alto
	ld (03cedh),a		;3b2e   ; guarda si el balon iba por alto al pararse
	ld (01cadh),a		;3b31   ; guarda si ha sido gol
	ld hl,0208fh		;3b34
	ld (01f49h),hl		;3b37   ; guarda por donde va la trayectoria
	ld ix,(03ceah)		;3b3a   ; la ficha del que saca
	ld bc,(03ceeh)		;3b3e   ; desde donde se saca
	call aparta_a_la_gente		;3b42   ; nadie encima del que saca
	ld (ix+004h),c		;3b45   ; guarda su columna
	ld (ix+005h),b		;3b48   ; guarda su linea
	ld a,(03ce6h)		;3b4b   ; el dibujo del que saca
	ld (ix+011h),a		;3b4e   ; guarda su dibujo
	ld a,(03ce8h)		;3b51   ; el rumbo obligado del saque
	ld (ix+006h),a		;3b54   ; guarda su rumbo
	ld (ix+007h),a		;3b57   ; guarda hacia donde miraba
	ld a,001h		;3b5a   ; 1, para si se espera a que saque
	ld (03cf0h),a		;3b5c   ; guarda si se espera a que saque
	ret			;3b5f   ; fin de formacion_puesta
pinta_al_juez_que_pita:		; Arbitro o linea, mientras dura la espera
	ld a,0ffh		;3b60   ; 0xFF, para si se ve un linea
	ld (01efah),a		;3b62   ; guarda si se ve un linea
	ld (01f13h),a		;3b65   ; guarda si se ve el otro linea
	ld (01f2ch),a		;3b68   ; guarda si se ve el arbitro
	ld hl,01c97h		;3b6b   ; lo que falta para seguir jugando
	ld a,(hl)			;3b6e   ; lee lo que falta para seguir jugando
	and a			;3b6f   ; mira si A es cero
	jr nz,juez_en_pantalla		;3b70   ; no: salvo en el saque de centro
	ld (03cf2h),a		;3b72   ; guarda si ha habido falta
	ret			;3b75   ; fin de pinta_al_juez_que_pita
juez_en_pantalla:		; Salvo en el saque de centro
	ld a,(03cf9h)		;3b76   ; que gesto hace el juez
	cp 007h		;3b79   ; que gesto hace el juez: 7?
	ret z			;3b7b   ; sale de juez_en_pantalla si es igual (que gesto hace el juez)
	ld e,a			;3b7c   ; que gesto hace el juez, a E
	cp 004h		;3b7d   ; que gesto hace el juez: 4?
	jr c,que_juez_sale		;3b7f   ; si: dos lineas y un arbitro
	ld iy,(03cf5h)		;3b81   ; la ficha del que la recibio
	ld a,(iy+006h)		;3b85   ; su rumbo
	and 01ch		;3b88   ; su rumbo: solo los bits de 0x1C
	or 002h		;3b8a   ; su rumbo, con los bits de 2 puestos
	ld (iy+006h),a		;3b8c   ; guarda su rumbo
	ld iy,(03cf3h)		;3b8f   ; el que hizo la falta
	ld (iy+006h),000h		;3b93   ; su rumbo, a cero
que_juez_sale:		; Dos lineas y un arbitro
	ld a,e			;3b97   ; que gesto hace el juez, a A
	ld d,001h		;3b98
	ld ix,01ef1h		;3b9a   ; la ficha de un linea
	cp 002h		;3b9e   ; que gesto hace el juez: 2?
	jr c,el_gesto		;3ba0   ; si: bandera, aviso, amarilla o roja
	ld d,0ffh		;3ba2
	ld ix,01f0ah		;3ba4   ; la ficha del otro linea
	cp 004h		;3ba8   ; que gesto hace el juez: 4?
	jr c,el_gesto		;3baa   ; si: bandera, aviso, amarilla o roja
	ld d,0fdh		;3bac
	ld ix,01f23h		;3bae   ; la ficha del arbitro
	ld (ix+000h),003h		;3bb2   ; de que color va: 3
	cp 005h		;3bb6   ; que gesto hace el juez: 5?
	jr nz,se_va_el_expulsado		;3bb8   ; no: en la ultima vuelta se queda con su tarjeta
	ld (ix+000h),004h		;3bba   ; de que color va: 4
	ld iy,(03cf3h)		;3bbe   ; la ficha del que hizo la falta
	ld e,a			;3bc2   ; que gesto hace el juez, a E
	ld a,(hl)			;3bc3   ; lee el byte que toca
	cp 00eh		;3bc4   ; lo que falta para seguir jugando: 0x0E?
	ld a,e			;3bc6   ; que gesto hace el juez, a A
	jr nc,se_va_el_expulsado		;3bc7   ; no: en la ultima vuelta se queda con su tarjeta
	ld a,(iy+009h)		;3bc9   ; a parpadear: lo han echado
	xor 080h		;3bcc   ; a parpadear: lo han echado, con los bits de 0x80 del reves
	ld (iy+009h),a		;3bce   ; guarda sus tarjetas, o si se ve
	ld a,e			;3bd1   ; que gesto hace el juez, a A
se_va_el_expulsado:		; En la ultima vuelta se queda con su tarjeta
	ld e,a			;3bd2   ; que gesto hace el juez, a E
	ld a,(hl)			;3bd3   ; lee el byte que toca
	cp 001h		;3bd4   ; lo que falta para seguir jugando: 1?
	jr nz,se_va_el_expulsado_1		;3bd6   ; no: adelante, a 0x3BE2: por donde sale el juez
	ld a,(03cf7h)		;3bd8   ; un 255 es que no vuelve
	ld iy,(03cf3h)		;3bdb   ; la ficha del que hizo la falta
	ld (iy+009h),a		;3bdf   ; guarda sus tarjetas, o si se ve
se_va_el_expulsado_1:
	ld a,e			;3be2   ; que gesto hace el juez, a A
el_gesto:		; Bandera, aviso, amarilla o roja
	add a,d			;3be3   ; que gesto hace el juez + D
	ld d,a			;3be4
	ld a,(03cf8h)		;3be5   ; por donde sale el juez
	xor 004h		;3be8   ; por donde sale el juez, con los bits de 4 del reves
	ld b,a			;3bea   ; por donde sale el juez, a B
	ld a,(hl)			;3beb   ; lee el byte que toca
	cp 01ch		;3bec   ; lo que falta para seguir jugando: 0x1C?
	jr nz,el_gesto_1		;3bee   ; no: adelante, a 0x3BF7: por donde sale el juez
	ld (ix+008h),d		;3bf0   ; guarda su jugada
	ld (ix+00ah),000h		;3bf3   ; el paso del dibujo, a cero
el_gesto_1:
	cp 016h		;3bf7   ; lo que falta para seguir jugando: 0x16?
	jr nc,enciende_al_juez		;3bf9   ; no: anda hasta que toca el gesto
	ld a,(03cf8h)		;3bfb   ; por donde sale el juez
	xor 008h		;3bfe   ; por donde sale el juez, con los bits de 8 del reves
	ld b,a			;3c00   ; por donde sale el juez, a B
enciende_al_juez:		; Anda hasta que toca el gesto
	ld (ix+006h),b		;3c01   ; guarda su rumbo
	ld (ix+009h),000h		;3c04   ; sus tarjetas, o si se ve, a cero
	ret			;3c08   ; fin de enciende_al_juez
pide_un_saque:		; Para el juego: quien saca, desde donde y con que rumbos
	ex af,af'			;3c09   ; guarda A en el otro juego: lo que falta para seguir jugando
	ld a,001h		;3c0a
para_el_juego:		; Lo mismo, con el tipo en A
	ex af,af'			;3c0c   ; guarda A en el otro juego: lo que falta para seguir jugando
	ld a,(01c97h)		;3c0d   ; lo que falta para seguir jugando
	and a			;3c10   ; es cero? (lo que falta para seguir jugando)
	jp nz,saque_pedido		;3c11   ; no: ya estaba parado
	ld a,(03cf0h)		;3c14   ; si se espera a que saque
	and a			;3c17   ; es cero? (si se espera a que saque)
	jp nz,saque_pedido		;3c18   ; no: ya estaba parado
	ex af,af'			;3c1b   ; recupera el A guardado: el tipo de saque
	ld (03ce5h),a		;3c1c   ; guarda el tipo de saque
	cp 001h		;3c1f   ; 1?
	ld a,014h		;3c21   ; veinte, de puerta
	jr z,lo_que_dura_la_espera		;3c23   ; si: 40 vueltas con juez, 20 el saque de puerta y 5 el de centro
	ld a,005h		;3c25   ; cinco vueltas para sacar de centro
lo_que_dura_la_espera:		; 40 vueltas con juez, 20 el saque de puerta y 5 el de centro
	ld (01c97h),a		;3c27   ; guarda lo que falta para seguir jugando
	ld a,(01cach)		;3c2a   ; si el balon va por alto
	ld (03cedh),a		;3c2d   ; guarda si el balon iba por alto al pararse
	ld (03ceeh),de		;3c30   ; guarda desde donde se saca
	push de			;3c34   ; guarda DE: hace falta para otra cosa (25 menos: la ficha de delante)
	ld de,0ffe7h		;3c35   ; 25 menos: la ficha de delante
el_que_saca_no_esta_expulsado:		; Si lo esta, el de antes
	ld a,(iy+009h)		;3c38   ; sus tarjetas, o si se ve
	cp 0ffh		;3c3b   ; es 0xFF? (sus tarjetas, o si se ve)
	jr nz,apunta_el_saque		;3c3d   ; no: dibujo, jugada y rumbos que se dejan
	add iy,de		;3c3f   ; IY, 25 menos: a lo que sigue
	ld a,(iy+001h)		;3c41   ; su clase
	res 7,a		;3c44   ; quita el bit 7 de su clase
	cp 001h		;3c46   ; un expulsado no saca
	jr nz,el_que_saca_no_esta_expulsado		;3c48   ; no: si lo esta, el de antes
apunta_el_saque:		; Dibujo, jugada y rumbos que se dejan
	pop de			;3c4a   ; DE otra vez: la ficha del que saca
	ld (03ceah),iy		;3c4b   ; guarda la ficha del que saca
	ld a,(iy+001h)		;3c4f   ; su clase
	and 080h		;3c52   ; su clase: solo los bits de 0x80
	rlca			;3c54   ; su clase: gira a la izquierda
	inc a			;3c55   ; su clase + 1
	ld (03cf1h),a		;3c56   ; guarda que equipo saca
	exx			;3c59   ; cambia al otro juego de registros: el dibujo del que saca
	ld a,d			;3c5a
	ld (03ce6h),a		;3c5b   ; guarda el dibujo del que saca
	ld a,e			;3c5e
	ld (03ce7h),a		;3c5f   ; guarda la jugada del que saca
	ld a,l			;3c62
	ld (03ce8h),a		;3c63   ; guarda el rumbo obligado del saque
	ld a,c			;3c66
	ld (03ce9h),a		;3c67   ; guarda los rumbos que se dejan al que saca
	ld a,h			;3c6a
	exx			;3c6b   ; vuelve a los de antes: que gesto hace el juez
	ld (03cf9h),a		;3c6c   ; guarda que gesto hace el juez
	cp 007h		;3c6f   ; 7?
	jr z,el_juez_de_este_saque		;3c71   ; si: la ficha que toca
	push af			;3c73   ; guarda A y banderas: hace falta para otra cosa (cuarenta con juez)
	ld a,028h		;3c74   ; cuarenta con juez
	ld (01c97h),a		;3c76   ; guarda lo que falta para seguir jugando
	pop af			;3c79   ; A y banderas otra vez: la ficha de un linea
el_juez_de_este_saque:		; La ficha que toca
	ld iy,01ef1h		;3c7a   ; la ficha de un linea
	cp 002h		;3c7e   ; 2?
	jr c,el_juez_de_este_saque_1		;3c80   ; si: adelante, a 0x3C8E
	ld iy,01f0ah		;3c82   ; la ficha del otro linea
	cp 004h		;3c86   ; 4?
	jr c,el_juez_de_este_saque_1		;3c88   ; si: adelante, a 0x3C8E
	ld iy,01f23h		;3c8a   ; la ficha del arbitro
el_juez_de_este_saque_1:
	ld a,d			;3c8e
	cp 080h		;3c8f   ; 0x80?
	jr nc,sale_por_abajo		;3c91   ; no: O por arriba, segun donde caiga
	add a,01ch		;3c93   ; A + 0x1C
	ld d,a			;3c95
	ld a,00ch		;3c96
	jr sale_por_abajo_1		;3c98   ; adelante, a 0x3C9E: por donde sale el juez
sale_por_abajo:		; O por arriba, segun donde caiga
	add a,0e4h		;3c9a   ; A + 0xE4
	ld d,a			;3c9c
	xor a			;3c9d   ; A a cero, para por donde sale el juez
sale_por_abajo_1:
	ld (03cf8h),a		;3c9e   ; guarda por donde sale el juez
	ld (iy+005h),d		;3ca1   ; guarda su linea
	ld (iy+004h),e		;3ca4   ; guarda su columna
	ld a,(01cadh)		;3ca7   ; si ha sido gol
	and a			;3caa   ; es cero? (si ha sido gol)
	jr z,pitido_sin_gol		;3cab   ; si: silbato
	xor a			;3cad   ; A a cero, para borra la ficha de la voz A y le apunta
	ld de,0aabah		;3cae   ; el silbato del gol, voz A
	call 0a421h		;3cb1   ; borra la ficha de la voz A y le apunta la partitura DE
	ld a,002h		;3cb4   ; 2, para un codigo que nadie lee
	ld de,0aa8bh		;3cb6   ; el publico, voz C
	ld a,001h		;3cb9   ; 1, para un codigo que nadie lee
	ld (011cch),a		;3cbb   ; guarda un codigo que nadie lee
	jr rumor_del_publico		;3cbe   ; dos voces
pitido_sin_gol:		; Silbato
	ld a,002h		;3cc0   ; 2, para un codigo que nadie lee
	ld (011cch),a		;3cc2   ; guarda un codigo que nadie lee
	ld de,0aa0eh		;3cc5   ; el silbato cuando se para el juego, voz A
	xor a			;3cc8   ; A a cero, para borra la ficha de la voz A y le apunta
rumor_del_publico:		; Dos voces
	call 0a421h		;3cc9   ; borra la ficha de la voz A y le apunta la partitura DE
	inc a			;3ccc
	ld de,0aa7ah		;3ccd   ; el publico, voz B
	call 0a421h		;3cd0   ; borra la ficha de la voz A y le apunta la partitura DE
saque_pedido:		; Ya estaba parado
	ex af,af'			;3cd3   ; guarda A en el otro juego
	ret			;3cd4   ; fin de saque_pedido
da_en_el_poste:		; Vuelve al campo
	ld a,b			;3cd5
	ld b,012h		;3cd6   ; el poste de arriba
	cp 080h		;3cd8   ; 0x80?
	jr c,da_en_el_poste_1		;3cda   ; si: adelante, a 0x3CDE: cambia el sentido de la linea
	ld b,0ech		;3cdc   ; y el de abajo
da_en_el_poste_1:
	call rebota_a_lo_largo		;3cde   ; cambia el sentido de la linea
	ret			;3ce1   ; fin de da_en_el_poste

; ----------------------------------------------------------------------
; DATOS datos_del_saque: Quien, donde, como y que juez
;   0x3ce2..0x3cfa  (24 bytes)
DATA_datos_del_saque:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3ce2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 3cf2  ........

; ----------------------------------------------------------------------
; DATOS animaciones_del_arbitro: Andar, aviso, roja y amarilla
;   0x3cfa..0x3d7a  (128 bytes)
DATA_animaciones_del_arbitro:
	defb 040h,041h,042h,041h,040h,041h,042h,041h,040h,041h,042h,041h,040h,041h,042h,041h	; 3cfa  @ABA@ABA@ABA@ABA
	defb 040h,041h,042h,041h,040h,041h,042h,041h,0c0h,0c1h,0c2h,0c1h,0c0h,0c1h,0c2h,0c1h	; 3d0a  @ABA@ABA........
	defb 041h,041h,041h,041h,041h,041h,041h,0ffh,041h,041h,041h,041h,041h,041h,041h,0ffh	; 3d1a  AAAAAAA.AAAAAAA.
	defb 041h,041h,041h,041h,041h,041h,041h,0ffh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0ffh	; 3d2a  AAAAAAA.........
	defb 041h,043h,043h,045h,045h,045h,045h,0ffh,041h,043h,043h,045h,045h,045h,045h,0ffh	; 3d3a  ACCEEEE.ACCEEEE.
	defb 041h,043h,043h,045h,045h,045h,045h,0ffh,0c1h,0c3h,0c3h,0c5h,0c5h,0c5h,0c5h,0ffh	; 3d4a  ACCEEEE.........
	defb 041h,043h,043h,044h,044h,044h,044h,0ffh,041h,043h,043h,044h,044h,044h,044h,0ffh	; 3d5a  ACCDDDD.ACCDDDD.
	defb 041h,043h,043h,044h,044h,044h,044h,0ffh,0c1h,0c3h,0c3h,0c4h,0c4h,0c4h,0c4h,0ffh	; 3d6a  ACCDDDD.........

; ----------------------------------------------------------------------
; DATOS animaciones_de_un_linea: Andar y dos gestos con la bandera
;   0x3d7a..0x3dda  (96 bytes)
DATA_animaciones_de_un_linea:
	defb 040h,041h,042h,041h,040h,041h,042h,041h,040h,041h,042h,041h,040h,041h,042h,041h	; 3d7a  @ABA@ABA@ABA@ABA
	defb 040h,041h,042h,041h,040h,041h,042h,041h,0c0h,0c1h,0c2h,0c1h,0c0h,0c1h,0c2h,0c1h	; 3d8a  @ABA@ABA........
	defb 0c6h,0c6h,0c6h,0c7h,0c7h,0c7h,0c7h,0ffh,0c6h,0c6h,0c6h,0c7h,0c7h,0c7h,0c7h,0ffh	; 3d9a  ................
	defb 0c6h,0c6h,0c6h,0c7h,0c7h,0c7h,0c7h,0ffh,0c6h,0c6h,0c6h,0c7h,0c7h,0c7h,0c7h,0ffh	; 3daa  ................
	defb 046h,046h,046h,047h,047h,047h,047h,0ffh,046h,046h,046h,047h,047h,047h,047h,0ffh	; 3dba  FFFGGGG.FFFGGGG.
	defb 046h,046h,046h,047h,047h,047h,047h,0ffh,046h,046h,046h,047h,047h,047h,047h,0ffh	; 3dca  FFFGGGG.FFFGGGG.

; ----------------------------------------------------------------------
; DATOS animaciones_del_otro_linea: Andar y dos gestos con la bandera
;   0x3dda..0x3e3a  (96 bytes)
DATA_animaciones_del_otro_linea:
	defb 040h,041h,042h,041h,040h,041h,042h,041h,040h,041h,042h,041h,040h,041h,042h,041h	; 3dda  @ABA@ABA@ABA@ABA
	defb 040h,041h,042h,041h,040h,041h,042h,041h,0c0h,0c1h,0c2h,0c1h,0c0h,0c1h,0c2h,0c1h	; 3dea  @ABA@ABA........
	defb 0c8h,0c8h,0c8h,0c9h,0c9h,0c9h,0c9h,0ffh,0c8h,0c8h,0c8h,0c9h,0c9h,0c9h,0c9h,0ffh	; 3dfa  ................
	defb 0c8h,0c8h,0c8h,0c9h,0c9h,0c9h,0c9h,0ffh,0c8h,0c8h,0c8h,0c9h,0c9h,0c9h,0c9h,0ffh	; 3e0a  ................
	defb 048h,048h,048h,049h,049h,049h,049h,0ffh,048h,048h,048h,049h,049h,049h,049h,0ffh	; 3e1a  HHHIIII.HHHIIII.
	defb 048h,048h,048h,049h,049h,049h,049h,0ffh,048h,048h,048h,049h,049h,049h,049h,0ffh	; 3e2a  HHHIIII.HHHIIII.

; ----------------------------------------------------------------------
; DATOS animaciones_del_portero: Cuatro jugadas de cada equipo
;   0x3e3a..0x3f3a  (256 bytes)
DATA_animaciones_del_portero:
	defb 027h,028h,029h,028h,027h,028h,029h,028h,021h,022h,023h,022h,021h,022h,023h,022h	; 3e3a  '()('()(!"#"!"#"
	defb 024h,025h,026h,025h,024h,025h,026h,025h,0a4h,0a5h,0a6h,0a5h,0a4h,0a5h,0a6h,0a5h	; 3e4a  $%&%$%&%........
	defb 027h,028h,029h,028h,027h,028h,029h,028h,021h,022h,023h,022h,021h,022h,023h,022h	; 3e5a  '()('()(!"#"!"#"
	defb 024h,025h,026h,025h,024h,025h,026h,025h,0a4h,0a5h,0a6h,0a5h,0a4h,0a5h,0a6h,0a5h	; 3e6a  $%&%$%&%........
	defb 09dh,09eh,09eh,09fh,09fh,0a0h,0a0h,0ffh,09dh,09ch,09ch,09bh,09bh,09ah,09ah,0ffh	; 3e7a  ................
	defb 01dh,0ffh,000h,000h,000h,000h,000h,000h,09dh,0ffh,000h,000h,000h,000h,000h,000h	; 3e8a  ................
	defb 01dh,01eh,01eh,01fh,01fh,020h,020h,0ffh,01dh,01ch,01ch,01bh,01bh,01ah,01ah,0ffh	; 3e9a  .....  .........
	defb 01dh,0ffh,000h,000h,000h,000h,000h,000h,09dh,0ffh,000h,000h,000h,000h,000h,000h	; 3eaa  ................
	defb 00bh,00bh,00bh,00bh,00bh,00bh,0ffh,000h,009h,009h,009h,009h,009h,009h,0ffh,000h	; 3eba  ................
	defb 019h,019h,019h,019h,019h,019h,0ffh,000h,099h,099h,099h,099h,099h,099h,0ffh,000h	; 3eca  ................
	defb 00bh,00bh,00bh,00bh,00bh,00bh,0ffh,000h,009h,009h,009h,009h,009h,009h,0ffh,000h	; 3eda  ................
	defb 019h,019h,019h,019h,019h,019h,0ffh,000h,099h,099h,099h,099h,099h,099h,0ffh,000h	; 3eea  ................
	defb 007h,018h,013h,011h,011h,011h,011h,0ffh,001h,016h,016h,00fh,00fh,00fh,00fh,0ffh	; 3efa  ................
	defb 004h,010h,010h,010h,010h,010h,010h,0ffh,084h,090h,090h,090h,090h,090h,090h,0ffh	; 3f0a  ................
	defb 007h,018h,013h,011h,011h,011h,011h,0ffh,001h,016h,016h,00fh,00fh,00fh,00fh,0ffh	; 3f1a  ................
	defb 004h,010h,010h,010h,010h,010h,010h,0ffh,084h,090h,090h,090h,090h,090h,090h,0ffh	; 3f2a  ................

; ----------------------------------------------------------------------
; DATOS figuras: Mascara, dibujo del primer equipo y del segundo: 72 bytes
;   cada uno
;   0x3f3a..0x4000  (198 bytes)
DATA_figuras:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0c3h,0ffh,0ffh,001h,0ffh,0feh,001h,0ffh,0f0h,001h,0f8h	; 3f3a  ................
	defb 000h,001h,0c0h,000h,001h,0c0h,000h,001h,0c0h,000h,000h,0c0h,000h,000h,0e0h,000h	; 3f4a  ................
	defb 000h,0f8h,000h,000h,0ffh,000h,000h,0ffh,000h,000h,0ffh,000h,001h,0ffh,000h,003h	; 3f5a  ................
	defb 0ffh,000h,00fh,0ffh,000h,00fh,0ffh,000h,01fh,0ffh,080h,03fh,0ffh,0e0h,07fh,0ffh	; 3f6a  ...........?....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; 3f7a  ................
	defb 018h,000h,000h,064h,000h,000h,0f4h,000h,007h,09ch,003h,0feh,008h,01ch,078h,078h	; 3f8a  ...d..........xx
	defb 01ch,079h,094h,00eh,07ah,08ah,003h,0fah,0c2h,000h,03ah,062h,000h,07ah,022h,000h	; 3f9a  .y..z.....:b.z".
	defb 07dh,044h,000h,03ch,0f8h,000h,056h,020h,000h,04eh,060h,000h,042h,0c0h,000h,033h	; 3faa  }D.<..V .N`.B..3
	defb 080h,000h,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3fba  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,018h,000h,000h,064h,000h,000h,0f4h,000h	; 3fca  ...........d....
	defb 007h,0ech,003h,0ffh,0e8h,01ch,04fh,0f8h,01ch,04fh,0ech,00eh,04eh,0d6h,003h,0ceh	; 3fda  ......O..O..N...
	defb 0eah,000h,02eh,07ah,000h,06eh,03eh,000h,077h,07ch,000h,03fh,0f8h,000h,05bh,0a0h	; 3fea  ...z.n>.w|.?..[.
	defb 000h,04fh,0a0h,000h,043h,040h	; 3ffa
