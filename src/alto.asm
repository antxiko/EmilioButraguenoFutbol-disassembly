; ==========================================================================
; EMILIO BUTRAGUENO FUTBOL - MSX (Topo Soft) - el menu, el marcador, el campo y el sonido
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08400


; ======================================================================
; CODIGO 0x8400..0x85c7  (455 bytes)
; ======================================================================


carga_los_sprites:		; Los dibujos del balon y del marco del radar
	ld hl,0915ah		;8400   ; el balon y el marco del radar
	ld de,03800h		;8403
	ld bc,00520h		;8406
	jp 06a3ah		;8409   ; BC bytes de DE en HL, y deja las interrupciones
una_linea_abajo:		; Baja una linea en la VRAM
	push af			;840c   ; guarda A y banderas: hace falta para otra cosa
	inc l			;840d
	ld a,l			;840e
	and 03fh		;840f   ; A: solo los bits de 0x3F
	jr nz,linea_bajada		;8411   ; no: Y vuelve
	ld a,l			;8413
	sub 040h		;8414   ; A - 0x40
	ld l,a			;8416
	ld a,h			;8417
	add a,008h		;8418   ; A + 8
	ld h,a			;841a
	call 06a50h		;841b   ; HL, para escribir
linea_bajada:		; Y vuelve
	pop af			;841e   ; A y banderas otra vez, como en 0x840C
	ret			;841f   ; fin de linea_bajada
bloque_a_la_vram:		; B filas de C casillas, desde DE
	di			;8420   ; sin interrupciones mientras: HL, para escribir
	sla b		;8421   ; B: x 2
	sla b		;8423   ; B: x 2
	sla b		;8425   ; B: x 2
una_fila_de_puntos:		; Una linea del bloque
	push bc			;8427   ; guarda BC mientras llama a una_linea_abajo
	push hl			;8428   ; guarda HL: hace falta para otra cosa (HL, para escribir)
un_byte_del_bloque:		; Y ocho mas alla
	call 06a50h		;8429   ; HL, para escribir
	ld a,(de)			;842c   ; lee el byte que toca: a la VRAM
	out (098h),a		;842d   ; a la VRAM
	push de			;842f   ; guarda DE: hace falta para otra cosa
	ld de,00040h		;8430   ; 64: para sumarlo
	add hl,de			;8433   ; HL + 64: para sumarlo
	pop de			;8434   ; DE otra vez, como en 0x842F
	inc de			;8435   ; DE al byte siguiente, para la proxima
	dec c			;8436
	jr nz,un_byte_del_bloque		;8437   ; no: Y ocho mas alla
	pop hl			;8439   ; HL otra vez: baja una linea en la VRAM
	call una_linea_abajo		;843a   ; baja una linea en la VRAM
	pop bc			;843d   ; BC otra vez, como en 0x8427
	djnz una_fila_de_puntos		;843e   ; repite desde 0x8427, B vueltas: HL, para escribir
	ei			;8440   ; vuelven las interrupciones, y con ellas la musica
	ret			;8441   ; fin de un_byte_del_bloque
pinta_el_tablero:		; El marcador, el reloj y el campo pequenio, a la derecha
	ld hl,00600h		;8442
	ld de,0bcb7h		;8445   ; 8 casillas por 24
	ld b,018h		;8448   ; 24 vueltas
	ld c,008h		;844a
	call bloque_a_la_vram		;844c   ; B filas de C casillas, desde DE
	ld hl,02600h		;844f   ; los colores, desde la columna 24
	ld de,0c2b7h		;8452   ; lo mismo
	ld b,018h		;8455   ; 24 vueltas
	ld c,008h		;8457
	jp bloque_a_la_vram		;8459   ; B filas de C casillas, desde DE
marco_en_el_radar:		; Un sprite que parpadea donde mira la camara
	ld a,(011b5h)		;845c   ; el parpadeo lo lleva su propia cuenta
	and a			;845f   ; es cero? (el parpadeo lo lleva su propia cuenta)
	jr nz,apaga_el_marco		;8460   ; no: cuatro vueltas si y cuatro no
	ld hl,02c17h		;8462   ; la cuenta del marco del radar
	dec (hl)			;8465   ; la cuenta del marco del radar - 1
	jr nz,pinta_el_marco_del_radar		;8466   ; no: en la mitad de la columna de la camara
	ld (hl),004h		;8468   ; 4, en la cuenta del marco del radar
	ld a,(011b5h)		;846a   ; si se ve el marco del radar
	xor 001h		;846d   ; si se ve el marco del radar, con los bits de 1 del reves
	ld (011b5h),a		;846f   ; guarda si se ve el marco del radar
pinta_el_marco_del_radar:		; En la mitad de la columna de la camara
	ld a,(011bah)		;8472   ; la linea de la camara
	srl a		;8475   ; entre 2: la linea de la camara
	add a,06eh		;8477   ; la linea de la camara + 0x6E
	ld b,a			;8479   ; la linea de la camara, a B
	ld a,(011b9h)		;847a   ; la columna de la camara
	srl a		;847d   ; entre 2: la columna de la camara
	add a,0cbh		;847f   ; cae en el campito de la derecha
	ld c,a			;8481   ; la columna de la camara, a C
	ld d,00fh		;8482
	ld a,028h		;8484
	jp apunta_un_sprite		;8486   ; linea, columna, dibujo y color
apaga_el_marco:		; Cuatro vueltas si y cuatro no
	ld hl,02c17h		;8489   ; la cuenta del marco del radar
	dec (hl)			;848c   ; la cuenta del marco del radar - 1
	ret nz			;848d   ; sale de apaga_el_marco si no es cero: la cuenta del marco del radar
	ld (hl),004h		;848e   ; 4, en la cuenta del marco del radar
	ld a,(011b5h)		;8490   ; si se ve el marco del radar
	xor 001h		;8493   ; si se ve el marco del radar, con los bits de 1 del reves
	ld (011b5h),a		;8495   ; guarda si se ve el marco del radar
	ret			;8498   ; fin de apaga_el_marco
punto_del_radar:		; Direccion en la VRAM y bit
	ld hl,00e70h		;8499
	ld a,(011bah)		;849c   ; la linea de la camara
	srl a		;849f   ; entre 2: la linea de la camara
	ld b,a			;84a1   ; la linea de la camara, a B
	and a			;84a2   ; mira si A es cero
	jr z,columna_del_radar		;84a3   ; si: ocho puntos por casilla
baja_en_el_radar:		; Tantas lineas
	call una_linea_abajo		;84a5   ; baja una linea en la VRAM
	djnz baja_en_el_radar		;84a8   ; repite desde 0x84A5, B vueltas: baja una linea en la VRAM
columna_del_radar:		; Ocho puntos por casilla
	ld a,(011b9h)		;84aa   ; la columna de la camara
	add a,008h		;84ad   ; la columna de la camara + 8
	srl a		;84af   ; la columna de la camara: entre 2
	ld b,a			;84b1   ; la columna de la camara, a B
	and 0f8h		;84b2   ; la columna de la camara: solo los bits de 0xF8
	ex de,hl			;84b4   ; HL pasa a DE, y al reves
	ld l,a			;84b5   ; la columna de la camara, a L
	ld h,000h		;84b6   ; H a cero, para multiplicar solo L
	add hl,hl			;84b8   ; HL x 2, y quedan 2
	add hl,hl			;84b9   ; HL x 2, y quedan 1
	add hl,hl			;84ba   ; HL x 2, y ya esta
	add hl,de			;84bb   ; HL + DE
	ld a,b			;84bc   ; la columna de la camara, a A
	and 007h		;84bd   ; la columna de la camara: solo los bits de 7
	ret			;84bf   ; fin de columna_del_radar
puntos_del_radar:		; Los dos que llevan la flecha
	ld a,(085c9h)		;84c0   ; si estan los puntos del radar
	xor 001h		;84c3   ; si estan los puntos del radar, con los bits de 1 del reves
	ld (085c9h),a		;84c5   ; guarda si estan los puntos del radar
	jp z,borra_los_puntos		;84c8   ; si: repone lo que habia
	ld a,(011b9h)		;84cb   ; la columna de la camara
	ld l,a			;84ce   ; la columna de la camara, a L
	ld a,(011bah)		;84cf   ; la linea de la camara
	ld h,a			;84d2   ; la linea de la camara, a H
	ld (085c7h),hl		;84d3   ; guarda la camara, guardada
	ld ix,(01c9eh)		;84d6   ; la ficha del primero que lleva la flecha
	ld a,(ix+004h)		;84da   ; su columna
	srl a		;84dd   ; entre 2: su columna
	ld (011b9h),a		;84df   ; guarda la columna de la camara
	ld a,(ix+005h)		;84e2   ; su linea
	srl a		;84e5   ; entre 2: su linea
	ld (011bah),a		;84e7   ; guarda la linea de la camara
	call punto_del_radar		;84ea   ; direccion en la VRAM y bit
	ld (085cah),hl		;84ed   ; guarda donde esta el primer punto
	push af			;84f0   ; guarda A y banderas mientras llama a lee_de_la_vram y una_linea_abajo
	push hl			;84f1   ; guarda HL mientras llama a lee_de_la_vram y una_linea_abajo
	call lee_de_la_vram		;84f2   ; un byte de HL
	ld (085cch),a		;84f5   ; guarda lo que habia debajo del primero
	call una_linea_abajo		;84f8   ; baja una linea en la VRAM
	call lee_de_la_vram		;84fb   ; un byte de HL
	ld (085cdh),a		;84fe   ; guarda lo que habia debajo del primero, parte 2
	pop hl			;8501   ; HL otra vez, como en 0x84F1
	pop af			;8502   ; A y banderas otra vez, como en 0x84F0
	ld b,a			;8503
	and a			;8504   ; mira si A es cero
	jr z,bit_del_primero_1		;8505   ; si: adelante, a 0x8514: un byte de HL
	cp 007h		;8507   ; 7?
	ld a,0c0h		;8509
	jr nz,bit_del_primero		;850b   ; no: corre los dos puntos
	dec b			;850d
bit_del_primero:		; Corre los dos puntos
	srl a		;850e   ; A: entre 2
	djnz bit_del_primero		;8510   ; repite desde 0x850E, B vueltas
	jr junta_el_primero		;8512   ; con lo que hay, y guarda lo de debajo
bit_del_primero_1:
	ld a,0c0h		;8514
junta_el_primero:		; Con lo que hay, y guarda lo de debajo
	ld b,a			;8516
	call lee_de_la_vram		;8517   ; un byte de HL
	or b			;851a
	call escribe_en_la_vram		;851b   ; A en HL
	call una_linea_abajo		;851e   ; baja una linea en la VRAM
	call lee_de_la_vram		;8521   ; un byte de HL
	or b			;8524
	call escribe_en_la_vram		;8525   ; A en HL
	ld ix,(01ca0h)		;8528   ; la ficha del segundo que lleva la flecha
	ld a,(ix+004h)		;852c   ; su columna
	srl a		;852f   ; entre 2: su columna
	ld (011b9h),a		;8531   ; guarda la columna de la camara
	ld a,(ix+005h)		;8534   ; su linea
	srl a		;8537   ; entre 2: su linea
	ld (011bah),a		;8539   ; guarda la linea de la camara
	call punto_del_radar		;853c   ; direccion en la VRAM y bit
	ld (085d0h),hl		;853f   ; guarda donde esta el segundo punto
	push af			;8542   ; guarda A y banderas mientras llama a lee_de_la_vram y una_linea_abajo
	push hl			;8543   ; guarda HL mientras llama a lee_de_la_vram y una_linea_abajo
	call lee_de_la_vram		;8544   ; un byte de HL
	ld (085d2h),a		;8547   ; guarda lo que habia debajo del segundo
	call una_linea_abajo		;854a   ; baja una linea en la VRAM
	call lee_de_la_vram		;854d   ; un byte de HL
	ld (085d3h),a		;8550   ; guarda lo que habia debajo del segundo, parte 2
	pop hl			;8553   ; HL otra vez, como en 0x8543
	pop af			;8554   ; A y banderas otra vez, como en 0x8542
	ld b,a			;8555
	and a			;8556   ; mira si A es cero
	jr z,bit_del_segundo_1		;8557   ; si: adelante, a 0x8566: un byte de HL
	cp 007h		;8559   ; 7?
	ld a,0c0h		;855b
	jr nz,bit_del_segundo		;855d   ; no: corre los dos puntos
	dec b			;855f
bit_del_segundo:		; Corre los dos puntos
	srl a		;8560   ; A: entre 2
	djnz bit_del_segundo		;8562   ; repite desde 0x8560, B vueltas
	jr junta_el_segundo		;8564   ; con lo que hay, y guarda lo de debajo
bit_del_segundo_1:
	ld a,0c0h		;8566
junta_el_segundo:		; Con lo que hay, y guarda lo de debajo
	ld b,a			;8568
	call lee_de_la_vram		;8569   ; un byte de HL
	or b			;856c
	call escribe_en_la_vram		;856d   ; A en HL
	call una_linea_abajo		;8570   ; baja una linea en la VRAM
	call lee_de_la_vram		;8573   ; un byte de HL
	or b			;8576
	call escribe_en_la_vram		;8577   ; A en HL
	ld hl,(085c7h)		;857a   ; la camara, guardada
	ld a,l			;857d   ; la camara, guardada, byte bajo, a A
	ld (011b9h),a		;857e   ; guarda la columna de la camara
	ld a,h			;8581   ; la camara, guardada, byte alto, a A
	ld (011bah),a		;8582   ; guarda la linea de la camara
	ret			;8585   ; fin de junta_el_segundo
borra_los_puntos:		; Repone lo que habia
	ld hl,(085d0h)		;8586   ; donde esta el segundo punto
	ld a,(085d2h)		;8589   ; lo que habia debajo del segundo
	call escribe_en_la_vram		;858c   ; A en HL
	call una_linea_abajo		;858f   ; baja una linea en la VRAM
	ld a,(085d3h)		;8592   ; lo que habia debajo del segundo, parte 2
	call escribe_en_la_vram		;8595   ; A en HL
	ld hl,(085cah)		;8598   ; donde esta el primer punto
	ld a,(085cch)		;859b   ; lo que habia debajo del primero
	call escribe_en_la_vram		;859e   ; A en HL
	call una_linea_abajo		;85a1   ; baja una linea en la VRAM
	ld a,(085cdh)		;85a4   ; lo que habia debajo del primero, parte 2
	jp escribe_en_la_vram		;85a7   ; A en HL
lee_de_la_vram:		; Un byte de HL
	di			;85aa   ; sin interrupciones mientras: HL
	call direccion_para_leer		;85ab   ; HL
	in a,(098h)		;85ae   ; a la VRAM
	ei			;85b0   ; vuelven las interrupciones, y con ellas la musica
	ret			;85b1   ; fin de lee_de_la_vram
direccion_para_leer:		; HL
	ld a,l			;85b2
	out (099h),a		;85b3   ; al VDP
	ld a,h			;85b5
	and 03fh		;85b6   ; solo 14 bits de direccion
	out (099h),a		;85b8   ; al VDP
	ex (sp),hl			;85ba   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;85bb   ; tiempo muerto: el VDP no va mas deprisa
	ret			;85bc   ; fin de direccion_para_leer
escribe_en_la_vram:		; A en HL
	di			;85bd   ; sin interrupciones mientras: HL, para escribir
	push af			;85be   ; guarda A y banderas: hace falta para otra cosa (HL, para escribir)
	call 06a50h		;85bf   ; HL, para escribir
	pop af			;85c2   ; A y banderas otra vez: a la VRAM
	out (098h),a		;85c3   ; a la VRAM
	ei			;85c5   ; vuelven las interrupciones, y con ellas la musica
	ret			;85c6   ; fin de escribe_en_la_vram

; ----------------------------------------------------------------------
; DATOS debajo_del_radar: Lo que habia donde estan los dos puntos
;   0x85c7..0x85d6  (15 bytes)
DATA_debajo_del_radar:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 85c7  ...............

; ======================================================================
; CODIGO 0x85d6..0x86db  (261 bytes)
; ======================================================================


marcador_a_cero:		; Y lo enciende
	xor a			;85d6   ; A a cero, para los goles del primer equipo
	ld (086deh),a		;85d7   ; guarda los goles del primer equipo
	ld (086dfh),a		;85da   ; guarda los goles del segundo equipo
	ld (086dch),a		;85dd   ; guarda si ha marcado el primer equipo
	ld (086ddh),a		;85e0   ; guarda si ha marcado el segundo equipo
	call dibuja_el_marcador		;85e3   ; digito, dos puntos y digito
enciende_el_marcador:		; De oscuro a claro, en cinco colores
	ld a,004h		;85e6   ; 4, para el paso del encendido
	ld (086dbh),a		;85e8   ; guarda el paso del encendido
	ld b,005h		;85eb   ; 5 vueltas
un_color_del_encendido:		; Los tres digitos
	push bc			;85ed   ; guarda BC mientras llama a color_de_un_digito y espera_del_marcador
	ld a,(086dbh)		;85ee   ; el paso del encendido
	ld hl,02650h		;85f1
	push af			;85f4   ; guarda A y banderas mientras llama a color_de_un_digito
	call color_de_un_digito		;85f5   ; una casilla de dos por cuatro
	pop af			;85f8   ; A y banderas otra vez: una casilla de dos por cuatro
	ld hl,026d0h		;85f9
	push af			;85fc   ; guarda A y banderas mientras llama a color_de_un_digito
	call color_de_un_digito		;85fd   ; una casilla de dos por cuatro
	pop af			;8600   ; A y banderas otra vez: una casilla de dos por cuatro
	ld hl,02750h		;8601
	call color_de_un_digito		;8604   ; una casilla de dos por cuatro
	ld a,(086dbh)		;8607   ; el paso del encendido
	dec a			;860a   ; el paso del encendido - 1
	ld (086dbh),a		;860b   ; guarda el paso del encendido
	call espera_del_marcador		;860e   ; 20
	pop bc			;8611   ; BC otra vez, como en 0x85ED
	djnz un_color_del_encendido		;8612   ; repite desde 0x85ED, 5 vueltas: el paso del encendido
	ret			;8614   ; fin de un_color_del_encendido
color_de_un_digito:		; Una casilla de dos por cuatro
	push hl			;8615   ; guarda HL: hace falta para otra cosa
	ld l,a			;8616
	ld h,000h		;8617   ; H a cero, para multiplicar solo L
	add hl,hl			;8619   ; HL x 2, y quedan 5
	add hl,hl			;861a   ; HL x 2, y quedan 4
	add hl,hl			;861b   ; HL x 2, y quedan 3
	add hl,hl			;861c   ; HL x 2, y quedan 2
	add hl,hl			;861d   ; HL x 2, y quedan 1
	add hl,hl			;861e   ; HL x 2, y ya esta
	ld de,01ae6h		;861f   ; cinco pasos de 64 bytes, de encendido a apagado
	add hl,de			;8622   ; HL + cinco pasos de 64 bytes
	ex de,hl			;8623   ; HL pasa a DE: cinco pasos de 64 bytes
	pop hl			;8624   ; HL otra vez, como en 0x8615
	ld bc,00402h		;8625
	jp bloque_a_la_vram		;8628   ; B filas de C casillas, desde DE
apaga_el_marcador:		; De claro a oscuro
	xor a			;862b   ; A a cero, para el paso del encendido
	ld (086dbh),a		;862c   ; guarda el paso del encendido
	ld b,005h		;862f   ; 5 vueltas
un_color_del_apagado:		; Los tres digitos
	push bc			;8631   ; guarda BC mientras llama a color_de_un_digito y espera_del_marcador
	ld a,(086dbh)		;8632   ; el paso del encendido
	ld hl,02650h		;8635
	push af			;8638   ; guarda A y banderas mientras llama a color_de_un_digito
	call color_de_un_digito		;8639   ; una casilla de dos por cuatro
	pop af			;863c   ; A y banderas otra vez: una casilla de dos por cuatro
	ld hl,026d0h		;863d
	push af			;8640   ; guarda A y banderas mientras llama a color_de_un_digito
	call color_de_un_digito		;8641   ; una casilla de dos por cuatro
	pop af			;8644   ; A y banderas otra vez: una casilla de dos por cuatro
	ld hl,02750h		;8645
	call color_de_un_digito		;8648   ; una casilla de dos por cuatro
	ld a,(086dbh)		;864b   ; el paso del encendido
	inc a			;864e   ; el paso del encendido + 1
	ld (086dbh),a		;864f   ; guarda el paso del encendido
	call espera_del_marcador		;8652   ; 20
	pop bc			;8655   ; BC otra vez, como en 0x8631
	djnz un_color_del_apagado		;8656   ; repite desde 0x8631, 5 vueltas: el paso del encendido
	ret			;8658   ; fin de un_color_del_apagado
llena_un_bloque:		; B filas de C casillas de la VRAM con A
	push bc			;8659   ; guarda BC: hace falta para otra cosa (BC bytes de A en HL)
	push hl			;865a   ; guarda HL: hace falta para otra cosa (BC bytes de A en HL)
una_casilla_llena:		; Ocho bytes
	push bc			;865b   ; guarda BC: hace falta para otra cosa (BC bytes de A en HL)
	ld bc,00008h		;865c
	push af			;865f   ; guarda A y banderas: hace falta para otra cosa (BC bytes de A en HL)
	call 06a2ah		;8660   ; BC bytes de A en HL
	pop af			;8663   ; A y banderas otra vez, como en 0x865F
	ld bc,00040h		;8664   ; 64: para sumarlo
	add hl,bc			;8667   ; HL + 64: para sumarlo
	pop bc			;8668   ; BC otra vez, como en 0x865B
	dec c			;8669
	jr nz,una_casilla_llena		;866a   ; no: ocho bytes
	pop hl			;866c   ; HL otra vez, como en 0x865A
	ld bc,00008h		;866d   ; 8: para sumarlo
	add hl,bc			;8670   ; HL + 8: para sumarlo
	pop bc			;8671   ; BC otra vez, como en 0x8659
	djnz llena_un_bloque		;8672   ; repite desde 0x8659, B vueltas
	ret			;8674   ; fin de una_casilla_llena
espera_del_marcador:		; 20.000 vueltas
	ld bc,04e20h		;8675
espera:		; Hasta cero
	dec bc			;8678   ; BC, una vuelta menos
	ld a,b			;8679   ; queda algo en BC?
	or c			;867a   ; cero si los dos bytes de BC lo son
	jr nz,espera		;867b   ; no: hasta cero
	ret			;867d   ; fin de espera
sube_el_gol:		; Al equipo que lo ha marcado
	ld a,(086dch)		;867e   ; si ha marcado el primer equipo
	and a			;8681   ; es cero? (si ha marcado el primer equipo)
	jr nz,gol_del_primero		;8682   ; no: el de la izquierda
	ld a,(086ddh)		;8684   ; si ha marcado el segundo equipo
	and a			;8687   ; es cero? (si ha marcado el segundo equipo)
	ret z			;8688   ; sale de sube_el_gol si es cero: si ha marcado el segundo equipo
	xor a			;8689   ; A a cero, para si ha marcado el segundo equipo
	ld (086ddh),a		;868a   ; guarda si ha marcado el segundo equipo
	call apaga_el_marcador		;868d   ; de claro a oscuro
	ld a,(086dfh)		;8690   ; los goles del segundo equipo
	inc a			;8693   ; los goles del segundo equipo + 1
	ld (086dfh),a		;8694   ; guarda los goles del segundo equipo
marcador_con_el_gol:		; Lo dibuja y lo enciende
	call dibuja_el_marcador		;8697   ; digito, dos puntos y digito
	jp enciende_el_marcador		;869a   ; de oscuro a claro, en cinco colores
gol_del_primero:		; El de la izquierda
	xor a			;869d   ; A a cero, para si ha marcado el primer equipo
	ld (086dch),a		;869e   ; guarda si ha marcado el primer equipo
	call apaga_el_marcador		;86a1   ; de claro a oscuro
	ld a,(086deh)		;86a4   ; los goles del primer equipo
	inc a			;86a7   ; los goles del primer equipo + 1
	ld (086deh),a		;86a8   ; guarda los goles del primer equipo
	jr marcador_con_el_gol		;86ab   ; lo dibuja y lo enciende
dibuja_el_marcador:		; Digito, dos puntos y digito
	ld a,(086deh)		;86ad   ; los goles del primer equipo
	ld hl,00650h		;86b0
	call dibuja_un_digito		;86b3   ; 64 bytes
	ld a,00ah		;86b6
	ld hl,006d0h		;86b8
	call dibuja_un_digito		;86bb   ; 64 bytes
	ld a,(086dfh)		;86be   ; los goles del segundo equipo
	ld hl,00750h		;86c1
dibuja_un_digito:		; 64 bytes
	push hl			;86c4   ; guarda HL: hace falta para otra cosa
	ld l,a			;86c5
	ld h,000h		;86c6   ; H a cero, para multiplicar solo L
	add hl,hl			;86c8   ; HL x 2, y quedan 5
	add hl,hl			;86c9   ; HL x 2, y quedan 4
	add hl,hl			;86ca   ; HL x 2, y quedan 3
	add hl,hl			;86cb   ; HL x 2, y quedan 2
	add hl,hl			;86cc   ; HL x 2, y quedan 1
	add hl,hl			;86cd   ; HL x 2, y ya esta
	ld de,086e2h		;86ce   ; del 0 al 9 y los dos puntos, 64 bytes cada uno
	add hl,de			;86d1   ; HL + del 0 al 9 y los dos puntos
	ex de,hl			;86d2   ; HL pasa a DE: del 0 al 9 y los dos puntos, 64 bytes cada uno
	pop hl			;86d3   ; HL otra vez, como en 0x86C4
	ld b,004h		;86d4
	ld c,002h		;86d6
	jp bloque_a_la_vram		;86d8   ; B filas de C casillas, desde DE

; ----------------------------------------------------------------------
; DATOS datos_del_marcador: Color, goles de los dos y luces
;   0x86db..0x86e2  (7 bytes)
DATA_datos_del_marcador:
	defb 000h,000h,000h,000h,000h,000h,000h	; 86db

; ----------------------------------------------------------------------
; DATOS digitos: Del 0 al 9 y los dos puntos, 64 bytes cada uno
;   0x86e2..0x89a2  (704 bytes)
DATA_digitos:
	defb 000h,000h,007h,070h,006h,060h,005h,050h,000h,000h,070h,007h,060h,006h,050h,005h	; 86e2  ...p.`.P..p.`.P.
	defb 000h,000h,070h,077h,060h,066h,050h,055h,000h,000h,070h,077h,060h,066h,050h,055h	; 86f2  ..pw`fPU..pw`fPU
	defb 000h,000h,077h,007h,066h,006h,055h,005h,000h,000h,077h,007h,066h,006h,055h,005h	; 8702  ..w.f.U...w.f.U.
	defb 000h,000h,070h,007h,060h,006h,050h,005h,000h,000h,007h,070h,006h,060h,005h,050h	; 8712  ..p.`.P....p.`.P
	defb 000h,000h,000h,070h,000h,060h,000h,050h,000h,000h,007h,070h,006h,060h,005h,050h	; 8722  ...p.`.P...p.`.P
	defb 000h,000h,007h,070h,006h,060h,005h,050h,000h,000h,000h,070h,000h,060h,000h,050h	; 8732  ...p.`.P...p.`.P
	defb 000h,000h,000h,070h,000h,060h,000h,050h,000h,000h,000h,070h,000h,060h,000h,050h	; 8742  ...p.`.P...p.`.P
	defb 000h,000h,000h,070h,000h,060h,000h,050h,000h,000h,007h,077h,006h,066h,005h,055h	; 8752  ...p.`.P...w.f.U
	defb 000h,000h,007h,070h,006h,060h,005h,050h,000h,000h,070h,007h,060h,006h,050h,005h	; 8762  ...p.`.P..p.`.P.
	defb 000h,000h,000h,007h,000h,006h,000h,005h,000h,000h,000h,070h,000h,060h,000h,050h	; 8772  ...........p.`.P
	defb 000h,000h,007h,000h,006h,000h,005h,000h,000h,000h,070h,000h,060h,000h,050h,000h	; 8782  ..........p.`.P.
	defb 000h,000h,070h,000h,060h,000h,050h,000h,000h,000h,077h,077h,066h,066h,055h,055h	; 8792  ..p.`.P...wwffUU
	defb 000h,000h,077h,077h,066h,066h,055h,055h,000h,000h,000h,007h,000h,006h,000h,005h	; 87a2  ..wwffUU........
	defb 000h,000h,000h,070h,000h,060h,000h,050h,000h,000h,007h,070h,006h,060h,005h,050h	; 87b2  ...p.`.P...p.`.P
	defb 000h,000h,000h,007h,000h,006h,000h,005h,000h,000h,070h,007h,060h,006h,050h,005h	; 87c2  ..........p.`.P.
	defb 000h,000h,070h,007h,060h,006h,050h,005h,000h,000h,007h,070h,006h,060h,005h,050h	; 87d2  ..p.`.P....p.`.P
	defb 000h,000h,000h,070h,000h,060h,000h,050h,000h,000h,007h,070h,006h,060h,005h,050h	; 87e2  ...p.`.P...p.`.P
	defb 000h,000h,070h,070h,060h,060h,050h,050h,000h,000h,070h,070h,060h,060h,050h,050h	; 87f2  ..pp``PP..pp``PP
	defb 000h,000h,077h,077h,066h,066h,055h,055h,000h,000h,000h,070h,000h,060h,000h,050h	; 8802  ..wwffUU...p.`.P
	defb 000h,000h,000h,070h,000h,060h,000h,050h,000h,000h,007h,077h,006h,066h,005h,055h	; 8812  ...p.`.P...w.f.U
	defb 000h,000h,077h,077h,066h,066h,055h,055h,000h,000h,070h,000h,060h,000h,050h,000h	; 8822  ..wwffUU..p.`.P.
	defb 000h,000h,077h,070h,066h,060h,055h,050h,000h,000h,000h,007h,000h,006h,000h,005h	; 8832  ..wpf`UP........
	defb 000h,000h,000h,007h,000h,006h,000h,005h,000h,000h,000h,007h,000h,006h,000h,005h	; 8842  ................
	defb 000h,000h,070h,007h,060h,006h,050h,005h,000h,000h,007h,070h,006h,060h,005h,050h	; 8852  ..p.`.P....p.`.P
	defb 000h,000h,007h,070h,006h,060h,005h,050h,000h,000h,070h,007h,060h,006h,050h,005h	; 8862  ...p.`.P..p.`.P.
	defb 000h,000h,070h,000h,060h,000h,050h,000h,000h,000h,077h,070h,066h,060h,055h,050h	; 8872  ..p.`.P...wpf`UP
	defb 000h,000h,070h,007h,060h,006h,050h,005h,000h,000h,070h,007h,060h,006h,050h,005h	; 8882  ..p.`.P...p.`.P.
	defb 000h,000h,070h,007h,060h,006h,050h,005h,000h,000h,007h,070h,006h,060h,005h,050h	; 8892  ..p.`.P....p.`.P
	defb 000h,000h,007h,077h,006h,066h,005h,055h,000h,000h,000h,007h,000h,006h,000h,005h	; 88a2  ...w.f.U........
	defb 000h,000h,000h,007h,000h,006h,000h,005h,000h,000h,000h,070h,000h,060h,000h,050h	; 88b2  ...........p.`.P
	defb 000h,000h,000h,070h,000h,060h,000h,050h,000h,000h,000h,070h,000h,060h,000h,050h	; 88c2  ...p.`.P...p.`.P
	defb 000h,000h,000h,070h,000h,060h,000h,050h,000h,000h,000h,070h,000h,060h,000h,050h	; 88d2  ...p.`.P...p.`.P
	defb 000h,000h,007h,070h,006h,060h,005h,050h,000h,000h,070h,007h,060h,006h,050h,005h	; 88e2  ...p.`.P..p.`.P.
	defb 000h,000h,070h,007h,060h,006h,050h,005h,000h,000h,007h,070h,006h,060h,005h,050h	; 88f2  ..p.`.P....p.`.P
	defb 000h,000h,070h,007h,060h,006h,050h,005h,000h,000h,070h,007h,060h,006h,050h,005h	; 8902  ..p.`.P...p.`.P.
	defb 000h,000h,070h,007h,060h,006h,050h,005h,000h,000h,007h,070h,006h,060h,005h,050h	; 8912  ..p.`.P....p.`.P
	defb 000h,000h,007h,070h,006h,060h,005h,050h,000h,000h,070h,007h,060h,006h,050h,005h	; 8922  ...p.`.P..p.`.P.
	defb 000h,000h,070h,007h,060h,006h,050h,005h,000h,000h,070h,007h,060h,006h,050h,005h	; 8932  ..p.`.P...p.`.P.
	defb 000h,000h,007h,077h,006h,066h,005h,055h,000h,000h,000h,007h,000h,006h,000h,005h	; 8942  ...w.f.U........
	defb 000h,000h,070h,007h,060h,006h,050h,005h,000h,000h,007h,070h,006h,060h,005h,050h	; 8952  ..p.`.P....p.`.P
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,070h,006h,060h,005h,050h	; 8962  ...........p.`.P
	defb 000h,000h,007h,070h,006h,060h,005h,050h,000h,000h,000h,000h,000h,000h,000h,000h	; 8972  ...p.`.P........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,070h,006h,060h,005h,050h	; 8982  ...........p.`.P
	defb 000h,000h,007h,070h,006h,060h,005h,050h,000h,000h,000h,000h,000h,000h,000h,000h	; 8992  ...p.`.P........

; ----------------------------------------------------------------------
; DATOS digito_que_sobra: 64 bytes detras de los dos puntos; no se ha visto
;   quien los lea
;   0x89a2..0x89e2  (64 bytes)
DATA_digito_que_sobra:
	defb 000h,000h,077h,077h,066h,066h,055h,055h,000h,000h,077h,077h,066h,066h,055h,055h	; 89a2  ..wwffUU..wwffUU
	defb 000h,000h,077h,077h,066h,066h,055h,055h,000h,000h,077h,077h,066h,066h,055h,055h	; 89b2  ..wwffUU..wwffUU
	defb 000h,000h,077h,077h,066h,066h,055h,055h,000h,000h,077h,077h,066h,066h,055h,055h	; 89c2  ..wwffUU..wwffUU
	defb 000h,000h,077h,077h,066h,066h,055h,055h,000h,000h,077h,077h,066h,066h,055h,055h	; 89d2  ..wwffUU..wwffUU

; ======================================================================
; CODIGO 0x89e2..0x8b81  (415 bytes)
; ======================================================================


luz_de_quien_la_tiene:		; Parpadea el color del equipo que lleva el balon
	ld a,(01ca2h)		;89e2   ; que equipo tiene el balon
	and a			;89e5   ; es cero? (que equipo tiene el balon)
	jr z,no_la_tiene_nadie		;89e6   ; si: las dos encendidas
	dec a			;89e8
	jr z,la_tiene_el_primero		;89e9   ; si: parpadea la suya
	ld a,001h		;89eb   ; 1, para la luz del primer equipo
	ld (086e0h),a		;89ed   ; guarda la luz del primer equipo
	ld a,(086e1h)		;89f0   ; la luz del segundo equipo
	xor 001h		;89f3   ; la luz del segundo equipo, con los bits de 1 del reves
	ld (086e1h),a		;89f5   ; guarda la luz del segundo equipo
	jr pinta_las_luces		;89f8   ; la primera
la_tiene_el_primero:		; Parpadea la suya
	ld a,001h		;89fa   ; 1, para la luz del segundo equipo
	ld (086e1h),a		;89fc   ; guarda la luz del segundo equipo
	ld a,(086e0h)		;89ff   ; la luz del primer equipo
	xor 001h		;8a02   ; la luz del primer equipo, con los bits de 1 del reves
	ld (086e0h),a		;8a04   ; guarda la luz del primer equipo
	jr pinta_las_luces		;8a07   ; la primera
no_la_tiene_nadie:		; Las dos encendidas
	ld a,001h		;8a09   ; 1, para la luz del primer equipo
	ld (086e0h),a		;8a0b   ; guarda la luz del primer equipo
	ld (086e1h),a		;8a0e   ; guarda la luz del segundo equipo
pinta_las_luces:		; La primera
	ld a,(086e0h)		;8a11   ; la luz del primer equipo
	and a			;8a14   ; es cero? (la luz del primer equipo)
	jr nz,luz_del_primero_encendida		;8a15   ; no: con su color
	ld a,001h		;8a17
	ld bc,00102h		;8a19
	ld hl,02648h		;8a1c
	call llena_un_bloque		;8a1f   ; B filas de C casillas de la VRAM con A
	jr luz_del_segundo		;8a22   ; la otra
luz_del_primero_encendida:		; Con su color
	ld hl,02648h		;8a24
	ld b,001h		;8a27
	ld c,002h		;8a29
	ld de,01c76h		;8a2b   ; colores de la luz del primer equipo
	call bloque_a_la_vram		;8a2e   ; B filas de C casillas, desde DE
luz_del_segundo:		; La otra
	ld a,(086e1h)		;8a31   ; la luz del segundo equipo
	and a			;8a34   ; es cero? (la luz del segundo equipo)
	jr nz,luz_del_segundo_encendida		;8a35   ; no: con su color
	ld a,001h		;8a37
	ld bc,00102h		;8a39
	ld hl,02748h		;8a3c
	jp llena_un_bloque		;8a3f   ; B filas de C casillas de la VRAM con A
luz_del_segundo_encendida:		; Con su color
	ld hl,02748h		;8a42
	ld de,01c86h		;8a45   ; colores de la luz del segundo equipo
	ld b,001h		;8a48
	ld c,002h		;8a4a
	jp bloque_a_la_vram		;8a4c   ; B filas de C casillas, desde DE
un_segundo_menos:		; El reloj, hacia atras
	ld hl,(08b92h)		;8a4f   ; en 0x8B92 los minutos y en 0x8B93 los segundos
	ld a,h			;8a52   ; HL es cero? (en 0x8B92 los minutos)
	or l			;8a53   ; cero si los dos bytes de HL lo son
	jr nz,pinta_el_reloj		;8a54   ; no: Y descuenta
	ld (011b0h),a		;8a56   ; guarda si corre el reloj
pinta_el_reloj:		; Y descuenta
	ld hl,00e48h		;8a59
	ld de,08b92h		;8a5c   ; los minutos
	call cuatro_cifras		;8a5f   ; dos bytes en BCD
	ld a,(08b93h)		;8a62   ; los segundos
	dec a			;8a65   ; los segundos, en BCD
	daa			;8a66
	ld (08b93h),a		;8a67   ; guarda los segundos
	cp 099h		;8a6a   ; los segundos: 0x99?
	ret nz			;8a6c   ; sale de pinta_el_reloj si no es igual
	ld a,059h		;8a6d   ; de 0 a 59
	ld (08b93h),a		;8a6f   ; guarda los segundos
	ld a,(08b92h)		;8a72   ; los minutos
	and a			;8a75   ; si los minutos ya son cero, se acabo
	ret z			;8a76   ; sale de pinta_el_reloj si es cero: si los minutos ya son cero, se acabo
	dec a			;8a77
	daa			;8a78
	ld (08b92h),a		;8a79   ; guarda los minutos
	ret			;8a7c   ; fin de pinta_el_reloj
cuatro_cifras:		; Dos bytes en BCD
	ld b,002h		;8a7d   ; 2 vueltas
dos_cifras:		; Alta y baja
	push bc			;8a7f   ; guarda BC mientras llama a pinta_una_letra
	ld a,030h		;8a80
	ex de,hl			;8a82   ; HL pasa a DE, y al reves
	rld		;8a83
	ex de,hl			;8a85   ; HL pasa a DE, y al reves
	push de			;8a86   ; guarda DE mientras llama a pinta_una_letra
	push af			;8a87   ; guarda A y banderas mientras llama a pinta_una_letra
	push hl			;8a88   ; guarda HL mientras llama a pinta_una_letra
	call pinta_una_letra		;8a89   ; la de A, a doble altura
	pop hl			;8a8c   ; HL otra vez, como en 0x8A88
	pop af			;8a8d   ; A y banderas otra vez, como en 0x8A87
	pop de			;8a8e   ; DE otra vez, como en 0x8A86
	ex de,hl			;8a8f   ; HL pasa a DE, y al reves
	rld		;8a90
	ex de,hl			;8a92   ; HL pasa a DE, y al reves
	push de			;8a93   ; guarda DE: hace falta para otra cosa
	ld de,00040h		;8a94   ; 64: para sumarlo
	add hl,de			;8a97   ; HL + 64: para sumarlo
	pop de			;8a98   ; DE otra vez: la de A, a doble altura
	push de			;8a99   ; guarda DE mientras llama a pinta_una_letra
	push af			;8a9a   ; guarda A y banderas mientras llama a pinta_una_letra
	push hl			;8a9b   ; guarda HL mientras llama a pinta_una_letra
	call pinta_una_letra		;8a9c   ; la de A, a doble altura
	pop hl			;8a9f   ; HL otra vez, como en 0x8A9B
	pop af			;8aa0   ; A y banderas otra vez, como en 0x8A9A
	pop de			;8aa1   ; DE otra vez, como en 0x8A99
	ex de,hl			;8aa2   ; HL pasa a DE, y al reves
	rld		;8aa3
	ex de,hl			;8aa5   ; HL pasa a DE, y al reves
	inc de			;8aa6   ; DE al byte siguiente, para la proxima
	push de			;8aa7   ; guarda DE: hace falta para otra cosa
	ld de,000c0h		;8aa8   ; 192: para sumarlo
	add hl,de			;8aab   ; HL + 192: para sumarlo
	pop de			;8aac   ; DE otra vez, como en 0x8AA7
	pop bc			;8aad   ; BC otra vez, como en 0x8A7F
	djnz dos_cifras		;8aae   ; repite desde 0x8A7F, 2 vueltas
	ret			;8ab0   ; fin de dos_cifras
pinta_una_letra:		; La de A, a doble altura
	push hl			;8ab1   ; guarda HL: hace falta para otra cosa
	ld l,a			;8ab2
	ld h,000h		;8ab3   ; H a cero, para multiplicar solo L
	add hl,hl			;8ab5   ; HL x 2, y quedan 2
	add hl,hl			;8ab6   ; HL x 2, y quedan 1
	add hl,hl			;8ab7   ; HL x 2, y ya esta
	ld de,0a9dfh		;8ab8   ; las letras, contando 32 atras: la primera es el espacio
	add hl,de			;8abb   ; el dibujo de la letra
	ex de,hl			;8abc   ; HL pasa a DE: el dibujo de la letra
	pop hl			;8abd   ; HL otra vez: HL, para escribir
	di			;8abe   ; sin interrupciones mientras: HL, para escribir
	call 06a50h		;8abf   ; HL, para escribir
	ld b,008h		;8ac2   ; 8 vueltas
una_linea_de_la_letra:		; Dos veces en la pantalla
	push bc			;8ac4   ; guarda BC mientras llama a una_linea_abajo
	ld a,000h		;8ac5   ; el numero se escribe aqui desde 0x9B35 y 0x9B5A y 0x9B93: el operando que dibuja la letra tachada o no
	out (098h),a		;8ac7   ; a la VRAM
	call una_linea_abajo		;8ac9   ; baja una linea en la VRAM
	ex (sp),hl			;8acc   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;8acd   ; tiempo muerto: el VDP no va mas deprisa
	ld a,(de)			;8ace   ; lee el byte que toca
	nop			;8acf
	out (098h),a		;8ad0   ; a la VRAM
	call una_linea_abajo		;8ad2   ; baja una linea en la VRAM
	inc de			;8ad5   ; DE al byte siguiente, para la proxima
	pop bc			;8ad6   ; BC otra vez, como en 0x8AC4
	djnz una_linea_de_la_letra		;8ad7   ; repite desde 0x8AC4, 8 vueltas: a la VRAM
	ei			;8ad9   ; vuelven las interrupciones, y con ellas la musica
	ret			;8ada   ; fin de una_linea_de_la_letra
pon_la_interrupcion:		; IM 1, el reloj a 15:00 y las luces
	di			;8adb   ; sin interrupciones mientras: un JP
	ld a,0c3h		;8adc   ; un JP en 0x0038
	ld hl,interrupcion		;8ade   ; la rutina: escena, reloj, luces, mandos y musica
	ld (00038h),a		;8ae1
	ld (00039h),hl		;8ae4   ; IM 1: la interrupcion salta a 0x0038
	im 1		;8ae7
	ld a,032h		;8ae9   ; cincuenta interrupciones, un segundo
	ld (011b3h),a		;8aeb   ; guarda las interrupciones que faltan para el segundo
	ld a,015h		;8aee   ; 0x15 en BCD: quince minutos
	ld (08b92h),a		;8af0   ; guarda los minutos
	ld a,01ah		;8af3   ; 0x1A, para las interrupciones que faltan para las luces
	ld (011b4h),a		;8af5   ; guarda las interrupciones que faltan para las luces
	ld a,001h		;8af8   ; 1, para la cuenta del marco del radar
	ld (02c17h),a		;8afa   ; guarda la cuenta del marco del radar
	xor a			;8afd   ; A a cero, para los segundos
	ld (08b93h),a		;8afe   ; guarda los segundos
	ld (011b0h),a		;8b01   ; guarda si corre el reloj
	ld (011b1h),a		;8b04   ; guarda si estan las luces de quien la lleva
	ld (011b5h),a		;8b07   ; guarda si se ve el marco del radar
	ld (085c9h),a		;8b0a   ; guarda si estan los puntos del radar
	ei			;8b0d   ; vuelven las interrupciones, y con ellas la musica
	ret			;8b0e   ; fin de pon_la_interrupcion
interrupcion:		; Escena, reloj, luces, mandos y musica: cincuenta veces por segundo
	di			;8b0f   ; sin interrupciones: va a usar la pila o el VDP
	push af			;8b10   ; guarda A y banderas mientras llama a un_segundo_menos y luz_de_quien_la_tiene
	push bc			;8b11   ; guarda BC mientras llama a un_segundo_menos y luz_de_quien_la_tiene
	push de			;8b12   ; guarda DE mientras llama a un_segundo_menos y luz_de_quien_la_tiene
	push hl			;8b13   ; guarda HL mientras llama a un_segundo_menos y luz_de_quien_la_tiene
	push ix		;8b14   ; guarda IX mientras llama a un_segundo_menos y luz_de_quien_la_tiene
	push iy		;8b16   ; guarda IY mientras llama a un_segundo_menos y luz_de_quien_la_tiene
	ex af,af'			;8b18   ; guarda A en el otro juego
	exx			;8b19   ; cambia al otro juego de registros
	push af			;8b1a   ; guarda A y banderas mientras llama a un_segundo_menos y luz_de_quien_la_tiene
	push bc			;8b1b   ; guarda BC mientras llama a un_segundo_menos y luz_de_quien_la_tiene
	push de			;8b1c   ; guarda DE mientras llama a un_segundo_menos y luz_de_quien_la_tiene
	push hl			;8b1d   ; guarda HL mientras llama a un_segundo_menos y luz_de_quien_la_tiene
	ld a,(013deh)		;8b1e   ; si hay escena que mandar
	and a			;8b21   ; es cero? (si hay escena que mandar)
	jr z,reloj_si_corre		;8b22   ; si: cada 50 interrupciones
	xor a			;8b24   ; A a cero, para si hay escena que mandar
	ld (013deh),a		;8b25   ; guarda si hay escena que mandar
	call 013dfh		;8b28   ; tarda mas de un cuadro: las interrupciones que caen dentro se pierden, y el reloj se atrasa
reloj_si_corre:		; Cada 50 interrupciones
	ld a,(011b0h)		;8b2b   ; solo con el juego en marcha
	and a			;8b2e   ; es cero? (solo con el juego en marcha)
	jr z,luces_si_estan		;8b2f   ; si: cada 25
	ld a,(011b3h)		;8b31   ; las interrupciones que faltan para el segundo
	dec a			;8b34   ; las interrupciones que faltan para el segundo - 1
	ld (011b3h),a		;8b35   ; guarda las interrupciones que faltan para el segundo
	jr nz,luces_si_estan		;8b38   ; no: cada 25
	ld a,032h		;8b3a   ; 0x32, para las interrupciones que faltan para el segundo
	ld (011b3h),a		;8b3c   ; guarda las interrupciones que faltan para el segundo
	call un_segundo_menos		;8b3f   ; el reloj, hacia atras
luces_si_estan:		; Cada 25
	ld a,(011b1h)		;8b42   ; si estan las luces de quien la lleva
	and a			;8b45   ; es cero? (si estan las luces de quien la lleva)
	jr z,mandos_y_musica		;8b46   ; si: Y repone el modo de video
	ld a,(011b4h)		;8b48   ; las interrupciones que faltan para las luces
	dec a			;8b4b   ; las interrupciones que faltan para las luces - 1
	ld (011b4h),a		;8b4c   ; guarda las interrupciones que faltan para las luces
	jr nz,mandos_y_musica		;8b4f   ; no: Y repone el modo de video
	ld a,019h		;8b51   ; 0x19, para las interrupciones que faltan para las luces
	ld (011b4h),a		;8b53   ; guarda las interrupciones que faltan para las luces
	call luz_de_quien_la_tiene		;8b56   ; parpadea el color del equipo que lleva el balon
mandos_y_musica:		; Y repone el modo de video
	call mando_del_primero		;8b59   ; teclado o palanca
	call mando_del_segundo		;8b5c   ; solo con dos jugadores
	call toca_la_musica		;8b5f   ; las tres voces, la envolvente del ruido y al PSG
	pop hl			;8b62   ; HL otra vez, como en 0x8B1D
	pop de			;8b63   ; DE otra vez, como en 0x8B1C
	pop bc			;8b64   ; BC otra vez, como en 0x8B1B
	pop af			;8b65   ; A y banderas otra vez, como en 0x8B1A
	exx			;8b66   ; cambia al otro juego de registros
	ex af,af'			;8b67   ; guarda A en el otro juego
	pop iy		;8b68   ; IY otra vez, como en 0x8B16
	pop ix		;8b6a   ; IX otra vez: al VDP
	pop hl			;8b6c   ; HL otra vez: al VDP
	pop de			;8b6d   ; DE otra vez: al VDP
	pop bc			;8b6e   ; BC otra vez: al VDP
mandos_y_musica_1:
	in a,(099h)		;8b6f   ; al VDP
	ld a,(08b81h)		;8b71   ; el registro 1 del video
	out (099h),a		;8b74   ; al VDP
	ld a,081h		;8b76
	out (099h),a		;8b78   ; al VDP
	pop af			;8b7a   ; A y banderas otra vez, como en 0x8B10
	ei			;8b7b   ; vuelven las interrupciones, y con ellas la musica
	reti		;8b7c
entrada_que_nadie_usa:		; Salta al final de la interrupcion; nadie la llama
	push af			;8b7e   ; guarda A y banderas: se saca mas adelante, en otra parte
	jr mandos_y_musica_1		;8b7f   ; atras, a 0x8B6F: al VDP

; ----------------------------------------------------------------------
; DATOS registro_uno_del_video: Lo escribe la interrupcion
;   0x8b81..0x8b82  (1 bytes)
DATA_registro_uno_del_video:
	defb 0e2h	; 8b81

; ======================================================================
; CODIGO 0x8b82..0x8b92  (16 bytes)
; ======================================================================


enciende_la_imagen:		; Registro 1, en la interrupcion siguiente
	ld a,0e2h		;8b82   ; 0xE2, para el registro 1 del video
	ld (08b81h),a		;8b84   ; guarda el registro 1 del video
	ei			;8b87   ; vuelven las interrupciones, y con ellas la musica
	halt			;8b88
	ret			;8b89   ; fin de enciende_la_imagen
apaga_la_imagen:		; Registro 1, en la interrupcion siguiente
	ld a,0a2h		;8b8a   ; 0xA2, para el registro 1 del video
	ld (08b81h),a		;8b8c   ; guarda el registro 1 del video
	ei			;8b8f   ; vuelven las interrupciones, y con ellas la musica
	halt			;8b90
	ret			;8b91   ; fin de apaga_la_imagen

; ----------------------------------------------------------------------
; DATOS reloj: Minutos y segundos, en BCD
;   0x8b92..0x8b94  (2 bytes)
DATA_reloj:
	defb 015h,000h	; 8b92

; ======================================================================
; CODIGO 0x8b94..0x8bbf  (43 bytes)
; ======================================================================


borde_que_nadie_pone:		; Pone A en el registro 7; nadie la llama
	out (099h),a		;8b94   ; al VDP
	ld a,087h		;8b96
	out (099h),a		;8b98   ; al VDP
	ret			;8b9a   ; fin de borde_que_nadie_pone
firma_escondida:		; Con C, U y P pulsadas a la vez escribe quien hizo el juego
	ld a,003h		;8b9b   ; fila 3
	call 011eeh		;8b9d   ; las teclas de la fila A
	and 001h		;8ba0   ; la C
	ret nz			;8ba2   ; sale de firma_escondida si no es cero: la C
	ld a,005h		;8ba3   ; fila 5
	call 011eeh		;8ba5   ; las teclas de la fila A
	and 004h		;8ba8   ; la U
	ret nz			;8baa   ; sale de firma_escondida si no es cero: la U
	ld a,004h		;8bab   ; fila 4
	call 011eeh		;8bad   ; las teclas de la fila A
	and 020h		;8bb0   ; la P
	ret nz			;8bb2   ; sale de firma_escondida si no es cero: la P
	ld hl,008a8h		;8bb3   ; abajo, sobre el campo
	ld de,08bbfh		;8bb6   ; & ANIMAGIC JUNIO/1988
	di			;8bb9   ; sin interrupciones mientras: escribe el texto DE una vuelta si y otra no
	call 011e0h		;8bba   ; escribe el texto DE una vuelta si y otra no
	ei			;8bbd   ; vuelven las interrupciones, y con ellas la musica
	ret			;8bbe   ; fin de firma_escondida

; ----------------------------------------------------------------------
; DATOS texto_de_la_firma: & ANIMAGIC JUNIO/1988; el & es el signo de
;   copyright
;   0x8bbf..0x8bd4  (21 bytes)
DATA_texto_de_la_firma:
	defb 026h,020h,041h,04eh,049h,04dh,041h,047h,049h,043h,020h,04ah,055h,04eh,049h,04fh	; 8bbf  & ANIMAGIC JUNIO
	defb 02fh,031h,039h,038h,0b8h	; 8bcf

; ======================================================================
; CODIGO 0x8bd4..0x8c58  (132 bytes)
; ======================================================================


balon_con_sprites:		; Con tres sprites, menos junto a las porterias, para que lo tape la red
	ld a,(01cach)		;8bd4   ; si el balon va por alto
	and a			;8bd7   ; es cero? (si el balon va por alto)
	jp nz,tres_sprites_del_balon		;8bd8   ; no: negro, gris y blanco
	ld a,(03cedh)		;8bdb   ; si el balon iba por alto al pararse
	and a			;8bde   ; es cero? (si el balon iba por alto al pararse)
	jr nz,tres_sprites_del_balon		;8bdf   ; no: negro, gris y blanco
	ld a,(03ce5h)		;8be1   ; el tipo de saque
	cp 001h		;8be4   ; el tipo de saque: 1?
	jr z,tres_sprites_del_balon		;8be6   ; si: negro, gris y blanco
	ld a,(01f41h)		;8be8   ; la linea del balon
	cp 012h		;8beb   ; muy cerca de la porteria de arriba
	jp c,02c3fh		;8bed   ; si: la que no va con sprites
	cp 0f1h		;8bf0   ; o de la de abajo
	jp nc,02c3fh		;8bf2   ; no: la que no va con sprites
tres_sprites_del_balon:		; Negro, gris y blanco
	call 017c2h		;8bf5   ; lo mismo para un sprite, con precision de dos puntos
	jp c,02c4dh		;8bf8   ; si: 25 bytes mas alla
	ld d,001h		;8bfb   ; el borde negro
	ld a,(ix+011h)		;8bfd   ; su dibujo
	sub 02ah		;8c00   ; su dibujo - 0x2A
	call apunta_un_sprite		;8c02   ; linea, columna, dibujo y color
	ld d,00eh		;8c05   ; lo gris
	add a,00ch		;8c07   ; A + 0x0C
	call apunta_un_sprite		;8c09   ; linea, columna, dibujo y color
	ld d,00fh		;8c0c   ; y lo blanco
	add a,00ch		;8c0e   ; A + 0x0C
	call apunta_un_sprite		;8c10   ; linea, columna, dibujo y color
	push ix		;8c13   ; guarda IX: hace falta para otra cosa (la ficha de la sombra)
	ld ix,01cb2h		;8c15   ; la ficha de la sombra
	bit 7,(ix+009h)		;8c19   ; mira el bit 7: sus tarjetas, o si se ve
	scf			;8c1d   ; acarreo: tres_sprites_del_balon dice que no
	jr nz,sprite_de_la_sombra		;8c1e   ; no: si se ve
	ld c,(ix+004h)		;8c20   ; su columna
	ld b,(ix+005h)		;8c23   ; su linea
	ld a,b			;8c26   ; su linea, a A
	add a,0fdh		;8c27   ; su linea + 0xFD
	ld b,a			;8c29   ; su linea, a B
	ld a,c			;8c2a   ; su columna, a A
	add a,0fch		;8c2b   ; su columna + 0xFC
	ld c,a			;8c2d   ; su columna, a C
	call 017c2h		;8c2e   ; lo mismo para un sprite, con precision de dos puntos
	ld a,(ix+011h)		;8c31   ; su dibujo
sprite_de_la_sombra:		; Si se ve
	pop ix		;8c34   ; IX otra vez: linea, columna, dibujo y color
	jp c,02c4dh		;8c36   ; si: 25 bytes mas alla
	ld d,001h		;8c39
	sub 015h		;8c3b   ; A - 0x15
	call apunta_un_sprite		;8c3d   ; linea, columna, dibujo y color
	jp 02c4dh		;8c40   ; 25 bytes mas alla
apunta_un_sprite:		; Linea, columna, dibujo y color
	push af			;8c43   ; guarda A y banderas: hace falta para otra cosa (donde va el sprite siguiente)
	ld hl,(08c58h)		;8c44   ; donde va el sprite siguiente
	ld (hl),b			;8c47   ; guarda la linea de la camara en donde va el sprite siguiente
	inc hl			;8c48   ; HL al byte siguiente de donde va el sprite siguiente
	ld (hl),c			;8c49   ; guarda la columna de la camara en donde va el sprite siguiente
	inc hl			;8c4a   ; HL al byte siguiente de donde va el sprite siguiente
	add a,a			;8c4b   ; cada dibujo de sprite son cuatro: por 2
	add a,a			;8c4c   ; por 4
	ld (hl),a			;8c4d   ; lo guarda en donde va el sprite siguiente
	inc hl			;8c4e   ; HL al byte siguiente de donde va el sprite siguiente
	ld (hl),d			;8c4f   ; guarda D en donde va el sprite siguiente
	inc hl			;8c50   ; HL al byte siguiente de donde va el sprite siguiente
	ld (hl),0d0h		;8c51   ; 0xD0, en donde va el sprite siguiente
	ld (08c58h),hl		;8c53   ; guarda donde va el sprite siguiente
	pop af			;8c56   ; A y banderas otra vez, como en 0x8C43
	ret			;8c57   ; fin de apunta_un_sprite

; ----------------------------------------------------------------------
; DATOS siguiente_sprite: Donde va el proximo
;   0x8c58..0x8c5a  (2 bytes)
DATA_siguiente_sprite:
	defb 000h,000h	; 8c58

; ----------------------------------------------------------------------
; DATOS mapa_de_rumbos: 32 filas de 20: hacia donde lleva el balon el
;   ordenador; el bit 4, chutar
;   0x8c5a..0x8eda  (640 bytes)
DATA_mapa_de_rumbos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c5a  ................
	defb 000h,000h,000h,000h,000h,005h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; 8c6a  ................
	defb 004h,004h,004h,004h,004h,004h,006h,000h,000h,011h,015h,014h,006h,004h,006h,004h	; 8c7a  ................
	defb 004h,004h,004h,004h,004h,004h,005h,006h,006h,004h,012h,000h,000h,015h,004h,002h	; 8c8a  ................
	defb 005h,006h,002h,014h,014h,014h,014h,014h,014h,004h,004h,004h,001h,004h,012h,000h	; 8c9a  ................
	defb 000h,015h,005h,006h,004h,004h,016h,006h,004h,004h,005h,006h,004h,005h,016h,001h	; 8caa  ................
	defb 005h,006h,016h,000h,000h,015h,004h,004h,004h,004h,005h,006h,004h,015h,006h,005h	; 8cba  ................
	defb 006h,004h,001h,005h,006h,014h,016h,000h,000h,015h,004h,004h,005h,006h,004h,005h	; 8cca  ................
	defb 006h,004h,004h,004h,004h,004h,006h,004h,004h,004h,016h,000h,000h,011h,014h,004h	; 8cda  ................
	defb 004h,001h,015h,006h,004h,004h,015h,006h,014h,006h,006h,004h,004h,006h,016h,000h	; 8cea  ................
	defb 000h,015h,004h,004h,006h,006h,002h,004h,004h,005h,006h,004h,004h,004h,004h,004h	; 8cfa  ................
	defb 004h,004h,016h,000h,000h,015h,005h,005h,006h,014h,005h,006h,004h,004h,015h,005h	; 8d0a  ................
	defb 004h,005h,006h,016h,006h,004h,016h,000h,000h,019h,004h,004h,004h,004h,004h,004h	; 8d1a  ................
	defb 005h,006h,014h,004h,004h,006h,005h,006h,005h,006h,012h,000h,000h,011h,011h,004h	; 8d2a  ................
	defb 004h,005h,004h,004h,004h,004h,006h,004h,005h,006h,002h,005h,006h,004h,016h,000h	; 8d3a  ................
	defb 000h,015h,008h,006h,015h,006h,002h,005h,006h,004h,006h,005h,006h,005h,014h,004h	; 8d4a  ................
	defb 004h,004h,012h,000h,000h,015h,004h,00ah,006h,005h,006h,004h,005h,014h,004h,004h	; 8d5a  ................
	defb 005h,009h,004h,004h,004h,004h,012h,000h,000h,015h,004h,004h,005h,006h,004h,004h	; 8d6a  ................
	defb 004h,004h,004h,004h,008h,004h,004h,016h,004h,012h,016h,000h,000h,011h,004h,004h	; 8d7a  ................
	defb 004h,004h,004h,005h,006h,004h,005h,004h,005h,004h,004h,005h,005h,008h,016h,000h	; 8d8a  ................
	defb 000h,015h,004h,004h,004h,004h,004h,004h,011h,004h,004h,015h,006h,005h,006h,004h	; 8d9a  ................
	defb 009h,004h,012h,000h,000h,011h,005h,006h,004h,005h,004h,005h,006h,006h,004h,004h	; 8daa  ................
	defb 004h,004h,005h,006h,004h,004h,016h,000h,000h,011h,004h,015h,006h,002h,004h,004h	; 8dba  ................
	defb 004h,004h,004h,005h,004h,004h,004h,005h,006h,004h,012h,000h,000h,015h,004h,004h	; 8dca  ................
	defb 005h,011h,004h,004h,004h,004h,006h,006h,015h,006h,004h,004h,005h,006h,016h,000h	; 8dda  ................
	defb 000h,015h,004h,005h,009h,005h,006h,005h,004h,006h,004h,004h,004h,004h,005h,016h	; 8dea  ................
	defb 002h,004h,016h,000h,000h,011h,004h,004h,005h,006h,001h,001h,014h,006h,004h,004h	; 8dfa  ................
	defb 004h,004h,004h,001h,001h,004h,016h,000h,000h,011h,004h,004h,004h,005h,004h,004h	; 8e0a  ................
	defb 004h,004h,004h,001h,005h,006h,004h,006h,002h,016h,012h,000h,000h,015h,015h,005h	; 8e1a  ................
	defb 004h,001h,015h,004h,005h,006h,005h,006h,002h,004h,004h,004h,004h,008h,012h,000h	; 8e2a  ................
	defb 000h,019h,008h,004h,004h,004h,006h,004h,006h,001h,001h,014h,006h,004h,004h,006h	; 8e3a  ................
	defb 004h,004h,012h,000h,000h,011h,008h,005h,006h,015h,008h,015h,001h,004h,004h,006h	; 8e4a  ................
	defb 002h,005h,016h,004h,004h,004h,01ah,000h,000h,011h,008h,006h,005h,006h,008h,009h	; 8e5a  ................
	defb 004h,014h,004h,005h,016h,00ah,001h,005h,006h,004h,012h,000h,000h,019h,004h,00ah	; 8e6a  ................
	defb 004h,001h,015h,008h,005h,004h,014h,001h,004h,00ah,002h,002h,004h,006h,012h,000h	; 8e7a  ................
	defb 000h,011h,011h,005h,006h,009h,009h,009h,001h,015h,00ah,008h,016h,002h,002h,006h	; 8e8a  ................
	defb 012h,002h,01ah,000h,000h,019h,008h,002h,001h,008h,009h,001h,019h,009h,009h,00ah	; 8e9a  ................
	defb 008h,002h,002h,00ah,002h,002h,01ah,000h,000h,019h,008h,008h,008h,008h,008h,008h	; 8eaa  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,01ah,000h,000h,000h,000h,000h	; 8eba  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8eca  ................

; ----------------------------------------------------------------------
; DATOS mapa_del_campo: 32 filas de 20 piezas; el bit 7, del reves
;   0x8eda..0x915a  (640 bytes)
DATA_mapa_del_campo:
	defb 09ch,000h,001h,000h,097h,098h,000h,099h,000h,081h,000h,001h,098h,099h,097h,000h	; 8eda  ................
	defb 001h,098h,081h,01fh,01bh,001h,082h,083h,082h,083h,082h,083h,094h,095h,095h,096h	; 8eea  ................
	defb 082h,083h,082h,083h,082h,083h,000h,01eh,01ch,084h,08ch,000h,085h,000h,084h,000h	; 8efa  ................
	defb 081h,000h,081h,000h,081h,086h,081h,087h,000h,08dh,007h,09fh,09bh,085h,000h,081h	; 8f0a  ................
	defb 084h,000h,085h,083h,082h,083h,082h,083h,082h,087h,000h,086h,081h,000h,006h,01eh	; 8f1a  ................
	defb 09ah,004h,081h,000h,085h,000h,081h,000h,081h,000h,081h,000h,081h,000h,081h,007h	; 8f2a  ................
	defb 000h,081h,007h,09dh,09bh,005h,000h,081h,084h,081h,000h,081h,000h,00bh,000h,081h	; 8f3a  ................
	defb 000h,081h,000h,086h,081h,000h,006h,09eh,01ch,004h,081h,000h,005h,082h,083h,082h	; 8f4a  ................
	defb 083h,082h,083h,082h,083h,082h,083h,086h,081h,081h,007h,09dh,01ah,085h,081h,081h	; 8f5a  ................
	defb 081h,000h,081h,000h,00fh,000h,081h,012h,081h,000h,081h,000h,081h,000h,006h,01fh	; 8f6a  ................
	defb 01bh,084h,081h,081h,000h,081h,000h,081h,000h,010h,011h,081h,000h,081h,000h,081h	; 8f7a  ................
	defb 000h,081h,087h,01eh,09ah,005h,081h,000h,081h,000h,081h,000h,081h,000h,081h,000h	; 8f8a  ................
	defb 081h,000h,081h,000h,081h,000h,006h,09dh,09bh,004h,000h,081h,000h,081h,000h,081h	; 8f9a  ................
	defb 000h,081h,000h,081h,000h,081h,000h,081h,000h,081h,007h,09eh,09ch,085h,081h,000h	; 8faa  ................
	defb 081h,000h,081h,000h,081h,000h,081h,000h,081h,000h,081h,000h,081h,000h,006h,01dh	; 8fba  ................
	defb 09ah,084h,000h,081h,000h,081h,000h,081h,000h,081h,000h,081h,000h,081h,000h,081h	; 8fca  ................
	defb 000h,081h,087h,01eh,01bh,005h,081h,000h,081h,000h,081h,000h,081h,090h,091h,000h	; 8fda  ................
	defb 081h,000h,081h,000h,081h,000h,006h,01fh,01ah,004h,000h,081h,000h,081h,000h,081h	; 8fea  ................
	defb 08fh,081h,000h,092h,000h,081h,000h,081h,000h,081h,007h,01dh,01ch,085h,089h,088h	; 8ffa  ................
	defb 089h,088h,089h,088h,08eh,08ah,089h,093h,089h,088h,089h,088h,089h,088h,006h,09fh	; 900a  ................
	defb 01ah,004h,008h,009h,008h,009h,008h,009h,00eh,00ah,008h,013h,008h,009h,008h,009h	; 901a  ................
	defb 008h,009h,087h,09eh,01bh,005h,081h,000h,081h,000h,081h,000h,00fh,000h,081h,012h	; 902a  ................
	defb 081h,000h,081h,000h,081h,000h,006h,01dh,09ah,004h,000h,081h,000h,081h,000h,081h	; 903a  ................
	defb 000h,010h,011h,081h,000h,081h,000h,081h,000h,081h,007h,01eh,01bh,085h,081h,000h	; 904a  ................
	defb 081h,000h,081h,000h,081h,000h,081h,000h,081h,000h,081h,000h,081h,000h,086h,09dh	; 905a  ................
	defb 01ah,004h,000h,081h,000h,081h,000h,081h,000h,081h,000h,081h,000h,081h,000h,081h	; 906a  ................
	defb 000h,081h,087h,09eh,09ch,005h,081h,000h,081h,000h,081h,000h,081h,000h,081h,000h	; 907a  ................
	defb 081h,000h,081h,000h,081h,000h,006h,01fh,09bh,004h,000h,081h,000h,081h,000h,081h	; 908a  ................
	defb 000h,000h,081h,000h,000h,081h,000h,001h,000h,001h,007h,09dh,01ah,085h,081h,000h	; 909a  ................
	defb 081h,000h,081h,000h,001h,090h,091h,000h,081h,000h,081h,081h,081h,000h,006h,09fh	; 90aa  ................
	defb 01ah,084h,000h,001h,000h,001h,000h,001h,08fh,001h,000h,092h,000h,001h,000h,001h	; 90ba  ................
	defb 081h,001h,087h,01eh,01bh,005h,001h,000h,005h,003h,002h,003h,002h,003h,002h,003h	; 90ca  ................
	defb 002h,003h,002h,087h,000h,000h,006h,01dh,01ah,004h,081h,000h,084h,000h,081h,000h	; 90da  ................
	defb 081h,00bh,081h,000h,081h,000h,081h,086h,081h,000h,007h,09eh,01ch,085h,000h,001h	; 90ea  ................
	defb 005h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,007h,000h,000h,006h,09dh	; 90fa  ................
	defb 01bh,004h,001h,000h,084h,000h,005h,003h,002h,003h,002h,003h,002h,007h,001h,086h	; 910a  ................
	defb 001h,000h,087h,01fh,01ah,005h,00ch,000h,005h,000h,084h,000h,000h,001h,001h,000h	; 911a  ................
	defb 000h,006h,000h,087h,000h,00dh,006h,01eh,01bh,000h,003h,002h,003h,002h,003h,002h	; 912a  ................
	defb 014h,015h,015h,016h,003h,002h,003h,002h,003h,002h,001h,01dh,01ch,001h,018h,000h	; 913a  ................
	defb 019h,000h,017h,018h,081h,000h,001h,000h,019h,000h,018h,017h,000h,081h,000h,09fh	; 914a  ................

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_sprites: El balon y el marco del radar
;   0x915a..0x967a  (1312 bytes)
DATA_dibujos_de_los_sprites:
	defb 000h,000h,000h,000h,000h,000h,003h,002h,000h,000h,001h,004h,003h,000h,000h,000h	; 915a  ................
	defb 000h,000h,000h,000h,000h,020h,010h,048h,068h,008h,098h,0b0h,0e0h,000h,000h,000h	; 916a  ..... .Hh.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,002h,003h,000h,004h,003h,000h,000h,000h	; 917a  ................
	defb 000h,000h,000h,000h,000h,0a0h,0d0h,008h,008h,008h,038h,030h,0e0h,000h,000h,000h	; 918a  ..........80....
	defb 000h,000h,000h,000h,000h,001h,000h,00ch,005h,001h,000h,004h,003h,000h,000h,000h	; 919a  ................
	defb 000h,000h,000h,000h,080h,0a0h,010h,038h,0b8h,008h,018h,030h,0e0h,000h,000h,000h	; 91aa  .......8...0....
	defb 000h,000h,000h,000h,006h,007h,000h,000h,002h,003h,003h,008h,004h,003h,000h,000h	; 91ba  ................
	defb 000h,000h,000h,000h,020h,010h,008h,068h,068h,008h,008h,018h,030h,0e0h,000h,000h	; 91ca  .... ..hh...0...
	defb 000h,000h,000h,000h,000h,000h,008h,01ch,00ch,000h,000h,008h,004h,003h,000h,000h	; 91da  ................
	defb 000h,000h,000h,000h,020h,0d0h,0c8h,008h,008h,0c8h,0c8h,098h,030h,0e0h,000h,000h	; 91ea  .... .......0...
	defb 000h,000h,000h,000h,006h,006h,000h,003h,003h,000h,001h,009h,004h,003h,000h,000h	; 91fa  ................
	defb 000h,000h,000h,000h,020h,010h,008h,098h,018h,008h,088h,098h,030h,0e0h,000h,000h	; 920a  .... .......0...
	defb 000h,000h,000h,004h,00eh,01eh,00eh,00ch,000h,000h,003h,017h,017h,00fh,003h,000h	; 921a  ................
	defb 000h,000h,040h,0f0h,068h,008h,004h,034h,07ch,07ch,034h,08ch,088h,038h,0e0h,000h	; 922a  ..@.h..4||4..8..
	defb 000h,000h,000h,00eh,00eh,000h,001h,013h,03bh,039h,018h,010h,010h,00ch,003h,000h	; 923a  ........;9......
	defb 000h,000h,000h,010h,018h,018h,09ch,0cch,0c4h,084h,004h,06ch,0f8h,078h,0e0h,000h	; 924a  ...........l.x..
	defb 000h,000h,000h,000h,008h,01ch,01ch,018h,000h,003h,007h,017h,01fh,00eh,003h,000h	; 925a  ................
	defb 000h,000h,000h,000h,068h,0f8h,0f4h,064h,004h,00ch,09ch,094h,008h,038h,0e0h,000h	; 926a  ....h..d.....8..
	defb 000h,000h,006h,00fh,00fh,006h,040h,060h,060h,003h,007h,027h,023h,010h,00eh,003h	; 927a  ......@``..'#...
	defb 000h,000h,030h,038h,01ch,004h,002h,01ah,03eh,03eh,09ah,082h,004h,00ch,038h,0e0h	; 928a  ..08....>>....8.
	defb 000h,000h,00eh,01eh,00ch,000h,000h,018h,07ch,07ch,038h,000h,000h,011h,00fh,003h	; 929a  ........||8.....
	defb 000h,000h,000h,000h,004h,064h,0f2h,0f2h,062h,002h,002h,006h,0c4h,0ech,0f8h,0e0h	; 92aa  .....d..b.......
	defb 000h,000h,00ch,01ch,018h,001h,043h,063h,071h,070h,020h,003h,027h,017h,00fh,003h	; 92ba  ......Ccqp .'...
	defb 000h,000h,030h,038h,01ch,084h,0c2h,0c2h,082h,00eh,01eh,01eh,08ch,08ch,0b8h,0e0h	; 92ca  ..08............
	defb 000h,000h,000h,000h,003h,004h,00bh,00ah,008h,00ch,00fh,007h,003h,000h,000h,000h	; 92da  ................
	defb 000h,000h,000h,000h,0c0h,020h,010h,078h,078h,0f8h,0f8h,0f0h,0e0h,000h,000h,000h	; 92ea  ..... .xx.......
	defb 000h,000h,000h,000h,003h,004h,00ch,008h,00ah,00fh,00fh,007h,003h,000h,000h,000h	; 92fa  ................
	defb 000h,000h,000h,000h,0c0h,0a0h,0d0h,038h,038h,078h,0f8h,0f0h,0e0h,000h,000h,000h	; 930a  .......88x......
	defb 000h,000h,000h,000h,003h,005h,008h,00ch,00dh,00dh,00fh,007h,003h,000h,000h,000h	; 931a  ................
	defb 000h,000h,000h,000h,0c0h,0a0h,010h,038h,0f8h,0f8h,0f8h,0f0h,0e0h,000h,000h,000h	; 932a  .......8........
	defb 000h,000h,000h,003h,006h,00fh,010h,010h,012h,01bh,01fh,00fh,007h,003h,000h,000h	; 933a  ................
	defb 000h,000h,000h,0c0h,020h,010h,018h,078h,078h,078h,0f8h,0f8h,0f0h,0e0h,000h,000h	; 934a  .... ..xxx......
	defb 000h,000h,000h,003h,004h,008h,018h,01ch,01ch,018h,01dh,00fh,007h,003h,000h,000h	; 935a  ................
	defb 000h,000h,000h,0c0h,020h,0d0h,0d8h,018h,038h,0f8h,0f8h,0f8h,0f0h,0e0h,000h,000h	; 936a  .... ...8.......
	defb 000h,000h,000h,003h,006h,00eh,010h,013h,013h,018h,01dh,00fh,007h,003h,000h,000h	; 937a  ................
	defb 000h,000h,000h,0c0h,020h,010h,018h,098h,038h,078h,0f8h,0f8h,0f0h,0e0h,000h,000h	; 938a  .... ...8x......
	defb 000h,000h,003h,00ch,01eh,01eh,02eh,02ch,020h,030h,03bh,01fh,01fh,00fh,003h,000h	; 939a  ......., 0;.....
	defb 000h,000h,0c0h,0f0h,068h,008h,00ch,03ch,07ch,07ch,07ch,0fch,0f8h,0f8h,0e0h,000h	; 93aa  ....h..<|||.....
	defb 000h,000h,003h,00eh,01eh,010h,021h,033h,03bh,039h,038h,01eh,01fh,00fh,003h,000h	; 93ba  ......!3;98.....
	defb 000h,000h,0c0h,030h,018h,018h,09ch,0cch,0dch,09ch,03ch,07ch,0f8h,0f8h,0e0h,000h	; 93ca  ...0......<|....
	defb 000h,000h,003h,00ch,018h,01ch,03ch,038h,020h,033h,03fh,01fh,01fh,00fh,003h,000h	; 93da  ......<8 3?.....
	defb 000h,000h,0c0h,030h,068h,0f8h,0fch,06ch,01ch,01ch,0bch,0fch,0f8h,0f8h,0e0h,000h	; 93ea  ...0h..l........
	defb 000h,003h,00eh,01fh,02fh,026h,040h,060h,060h,063h,077h,03fh,03fh,01fh,00fh,003h	; 93fa  ..../&@``cw??...
	defb 000h,0c0h,030h,038h,01ch,00ch,00eh,01eh,03eh,03eh,0beh,0feh,0fch,0fch,0f8h,0e0h	; 940a  ..08....>>......
	defb 000h,003h,00eh,01eh,02ch,020h,060h,078h,07ch,07ch,078h,03ch,03fh,01fh,00fh,003h	; 941a  ...., `x||x<?...
	defb 000h,0c0h,030h,008h,004h,064h,0f6h,0f6h,06eh,00eh,01eh,07eh,0fch,0fch,0f8h,0e0h	; 942a  ..0..d..n..~....
	defb 000h,003h,00ch,01ch,038h,021h,043h,063h,071h,070h,070h,03bh,03fh,01fh,00fh,003h	; 943a  ....8!Ccqpp;?...
	defb 000h,0c0h,030h,038h,01ch,084h,0c6h,0ceh,08eh,01eh,01eh,07eh,0fch,0fch,0f8h,0e0h	; 944a  ..08.......~....
	defb 000h,000h,000h,000h,003h,007h,00fh,00fh,00fh,00fh,00fh,007h,003h,000h,000h,000h	; 945a  ................
	defb 000h,000h,000h,000h,0c0h,0e0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,000h,000h,000h	; 946a  ................
	defb 000h,000h,000h,000h,003h,007h,00fh,00fh,00fh,00fh,00fh,007h,003h,000h,000h,000h	; 947a  ................
	defb 000h,000h,000h,000h,0c0h,0e0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,000h,000h,000h	; 948a  ................
	defb 000h,000h,000h,000h,003h,007h,00fh,00fh,00fh,00fh,00fh,007h,003h,000h,000h,000h	; 949a  ................
	defb 000h,000h,000h,000h,0c0h,0e0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,000h,000h,000h	; 94aa  ................
	defb 000h,000h,000h,003h,007h,00fh,01fh,01fh,01fh,01fh,01fh,00fh,007h,003h,000h,000h	; 94ba  ................
	defb 000h,000h,000h,0c0h,0e0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,000h,000h	; 94ca  ................
	defb 000h,000h,000h,003h,007h,00fh,01fh,01fh,01fh,01fh,01fh,00fh,007h,003h,000h,000h	; 94da  ................
	defb 000h,000h,000h,0c0h,0e0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,000h,000h	; 94ea  ................
	defb 000h,000h,000h,003h,007h,00fh,01fh,01fh,01fh,01fh,01fh,00fh,007h,003h,000h,000h	; 94fa  ................
	defb 000h,000h,000h,0c0h,0e0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,000h,000h	; 950a  ................
	defb 000h,000h,003h,00fh,01fh,01fh,03fh,03fh,03fh,03fh,03fh,01fh,01fh,00fh,003h,000h	; 951a  ......?????.....
	defb 000h,000h,0c0h,0f0h,0f8h,0f8h,0fch,0fch,0fch,0fch,0fch,0fch,0f8h,0f8h,0e0h,000h	; 952a  ................
	defb 000h,000h,003h,00fh,01fh,01fh,03fh,03fh,03fh,03fh,03fh,01fh,01fh,00fh,003h,000h	; 953a  ......?????.....
	defb 000h,000h,0c0h,0f0h,0f8h,0f8h,0fch,0fch,0fch,0fch,0fch,0fch,0f8h,0f8h,0e0h,000h	; 954a  ................
	defb 000h,000h,003h,00fh,01fh,01fh,03fh,03fh,03fh,03fh,03fh,01fh,01fh,00fh,003h,000h	; 955a  ......?????.....
	defb 000h,000h,0c0h,0f0h,0f8h,0f8h,0fch,0fch,0fch,0fch,0fch,0fch,0f8h,0f8h,0e0h,000h	; 956a  ................
	defb 000h,003h,00fh,01fh,03fh,03fh,07fh,07fh,07fh,07fh,07fh,03fh,03fh,01fh,00fh,003h	; 957a  ....??.....??...
	defb 000h,0c0h,0f0h,0f8h,0fch,0fch,0feh,0feh,0feh,0feh,0feh,0feh,0fch,0fch,0f8h,0e0h	; 958a  ................
	defb 000h,003h,00fh,01fh,03fh,03fh,07fh,07fh,07fh,07fh,07fh,03fh,03fh,01fh,00fh,003h	; 959a  ....??.....??...
	defb 000h,0c0h,0f0h,0f8h,0fch,0fch,0feh,0feh,0feh,0feh,0feh,0feh,0fch,0fch,0f8h,0e0h	; 95aa  ................
	defb 000h,003h,00fh,01fh,03fh,03fh,07fh,07fh,07fh,07fh,07fh,03fh,03fh,01fh,00fh,003h	; 95ba  ....??.....??...
	defb 000h,0c0h,0f0h,0f8h,0fch,0fch,0feh,0feh,0feh,0feh,0feh,0feh,0fch,0fch,0f8h,0e0h	; 95ca  ................
	defb 000h,000h,000h,000h,003h,007h,00fh,00fh,00fh,00fh,007h,003h,000h,000h,000h,000h	; 95da  ................
	defb 000h,000h,000h,000h,0c0h,0e0h,0f0h,0f0h,0f0h,0f0h,0e0h,0c0h,000h,000h,000h,000h	; 95ea  ................
	defb 000h,000h,000h,003h,007h,00fh,01fh,01fh,01fh,01fh,00fh,007h,003h,000h,000h,000h	; 95fa  ................
	defb 000h,000h,000h,0c0h,0e0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,0c0h,000h,000h,000h	; 960a  ................
	defb 000h,000h,003h,00fh,01fh,01fh,03fh,03fh,03fh,03fh,01fh,01fh,00fh,003h,000h,000h	; 961a  ......????......
	defb 000h,000h,0c0h,0f0h,0f8h,0f8h,0fch,0fch,0fch,0fch,0f8h,0f8h,0f0h,0c0h,000h,000h	; 962a  ................
	defb 000h,003h,00fh,01fh,03fh,03fh,07fh,07fh,07fh,07fh,03fh,03fh,01fh,00fh,003h,000h	; 963a  ....??....??....
	defb 000h,0c0h,0f0h,0f8h,0fch,0fch,0feh,0feh,0feh,0feh,0fch,0fch,0f8h,0f0h,0c0h,000h	; 964a  ................
	defb 000h,07fh,07fh,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,07fh,07fh,000h	; 965a  ...``````````...
	defb 000h,0feh,0feh,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,0feh,0feh,000h	; 966a  ................

; ======================================================================
; CODIGO 0x967a..0x96ca  (80 bytes)
; ======================================================================


mando_del_primero:		; Teclado o palanca
	ld a,(09774h)		;967a   ; si el primero juega con palanca
	and a			;967d   ; es cero? (si el primero juega con palanca)
	jr z,teclas_del_primero		;967e   ; si: cinco
	call lee_la_palanca		;9680   ; el mando esta en la palanca
	jp sin_rumbos_contrarios		;9683   ; arriba y abajo a la vez no valen
teclas_del_primero:		; Cinco
	ld hl,096d6h		;9686   ; las teclas del primer jugador
	ld e,000h		;9689
	ld b,005h		;968b   ; 5 vueltas
una_tecla_del_primero:		; Fila y bit
	call esta_pulsada		;968d   ; de la tabla
	jr nz,una_tecla_del_primero_1		;9690   ; no: adelante, a 0x9697
	scf			;9692   ; acarreo: una_tecla_del_primero dice que no
	rl e		;9693   ; E: a la izquierda, con el acarreo
	jr una_tecla_del_primero_2		;9695   ; adelante, a 0x969A
una_tecla_del_primero_1:
	and a			;9697   ; mira si A es cero
	rl e		;9698   ; E: a la izquierda, con el acarreo
una_tecla_del_primero_2:
	djnz una_tecla_del_primero		;969a   ; repite desde 0x968D, 5 vueltas: de la tabla
sin_rumbos_contrarios:		; Arriba y abajo a la vez no valen: manda lo de antes
	ld a,e			;969c
	and 00ch		;969d   ; A: solo los bits de 0x0C
	cp 00ch		;969f   ; 0x0C?
	jr nz,ni_a_los_lados		;96a1   ; no: lo mismo
	ld a,e			;96a3
	and 013h		;96a4   ; A: solo los bits de 0x13
	ld e,a			;96a6
	ld a,(096cch)		;96a7   ; el primer mando de la vuelta pasada
	and 00ch		;96aa   ; el primer mando de la vuelta pasada: solo los bits de 0x0C
	or e			;96ac   ; el primer mando de la vuelta pasada, junto con E
	ld e,a			;96ad   ; el primer mando de la vuelta pasada, a E
ni_a_los_lados:		; Lo mismo
	ld a,e			;96ae
	and 003h		;96af   ; A: solo los bits de 3
	cp 003h		;96b1   ; 3?
	jr nz,junta_el_mando		;96b3   ; no: hasta que la vuelta lo lea
	ld a,e			;96b5
	and 01ch		;96b6   ; A: solo los bits de 0x1C
	ld e,a			;96b8
	ld a,(096cch)		;96b9   ; el primer mando de la vuelta pasada
	and 003h		;96bc   ; el primer mando de la vuelta pasada: solo los bits de 3
	or e			;96be   ; el primer mando de la vuelta pasada, junto con E
	ld e,a			;96bf   ; el primer mando de la vuelta pasada, a E
junta_el_mando:		; Hasta que la vuelta lo lea
	ld a,e			;96c0
	ld hl,096cah		;96c1   ; el primer mando
	or (hl)			;96c4   ; A, junto con el primer mando
	and 01fh		;96c5   ; A: solo los bits de 0x1F
	ld (hl),a			;96c7   ; lo guarda en el primer mando
	ld e,a			;96c8
	ret			;96c9   ; fin de junta_el_mando

; ----------------------------------------------------------------------
; DATOS mando_leido: El de ahora y el de la vuelta pasada
;   0x96ca..0x96cd  (3 bytes)
DATA_mando_leido:
	defb 000h,000h,000h	; 96ca

; ======================================================================
; CODIGO 0x96cd..0x96d6  (9 bytes)
; ======================================================================


esta_pulsada:		; De la tabla
	ld a,(hl)			;96cd   ; lee el byte que toca
	inc hl			;96ce   ; HL al byte siguiente, que es el que toca
	out (0aah),a		;96cf   ; la fila del teclado
	in a,(0a9h)		;96d1   ; las teclas de la fila
	and (hl)			;96d3
	inc hl			;96d4   ; HL al byte siguiente, para la proxima
	ret			;96d5   ; fin de esta_pulsada

; ----------------------------------------------------------------------
; DATOS teclas_del_primer_jugador: Fila y bit: espacio, Q, A, O y P
;   0x96d6..0x96e0  (10 bytes)
DATA_teclas_del_primer_jugador:
	defb 0f8h,001h,0f4h,040h,0f2h,040h,0f4h,010h,0f4h,020h	; 96d6  ...@.@... 

; ======================================================================
; CODIGO 0x96e0..0x9767  (135 bytes)
; ======================================================================


lee_la_palanca:		; El puerto que este puesto, por el registro 14 del PSG
	ld a,007h		;96e0   ; el registro 7: los puertos
	out (0a0h),a		;96e2   ; elige el registro del PSG
	in a,(0a2h)		;96e4   ; lo que lee el PSG
	or 0c0h		;96e6   ; A, con los bits de 0xC0 puestos
	push af			;96e8   ; guarda A y banderas: hace falta para otra cosa (elige el registro del PSG)
	ld a,007h		;96e9
	out (0a0h),a		;96eb   ; elige el registro del PSG
	pop af			;96ed   ; A y banderas otra vez: su valor
	out (0a1h),a		;96ee   ; su valor
	ld a,00eh		;96f0
	out (0a0h),a		;96f2   ; el registro 14, la palanca
	in a,(0a2h)		;96f4   ; lo que lee el PSG
	ld e,000h		;96f6
	rra			;96f8   ; A: a la derecha: el bit 0 sale al acarreo
	jr c,lee_la_palanca_1		;96f9   ; si: adelante, a 0x96FD
	set 3,e		;96fb   ; pone el bit 3 de E
lee_la_palanca_1:
	rra			;96fd   ; A: a la derecha: el bit 0 sale al acarreo
	jr c,lee_la_palanca_2		;96fe   ; si: adelante, a 0x9702
	set 2,e		;9700   ; pone el bit 2 de E
lee_la_palanca_2:
	rra			;9702   ; A: a la derecha: el bit 0 sale al acarreo
	jr c,lee_la_palanca_3		;9703   ; si: adelante, a 0x9707
	set 1,e		;9705   ; pone el bit 1 de E
lee_la_palanca_3:
	rra			;9707   ; A: a la derecha: el bit 0 sale al acarreo
	jr c,lee_la_palanca_4		;9708   ; si: adelante, a 0x970C
	set 0,e		;970a   ; pone el bit 0 de E
lee_la_palanca_4:
	rra			;970c   ; A: a la derecha: el bit 0 sale al acarreo
	jr c,lee_la_palanca_5		;970d   ; si: adelante, a 0x9711
	set 4,e		;970f   ; pone el bit 4 de E
lee_la_palanca_5:
	ld a,e			;9711
	ret			;9712   ; fin de lee_la_palanca
mando_del_segundo:		; Solo con dos jugadores
	ld a,(09776h)		;9713   ; si juegan dos
	and a			;9716   ; es cero? (si juegan dos)
	ret z			;9717   ; sale de mando_del_segundo si es cero: si juegan dos
	ld a,(09775h)		;9718   ; si el segundo juega con palanca
	and a			;971b   ; es cero? (si el segundo juega con palanca)
	jr z,teclas_del_segundo		;971c   ; si: cinco
	call lee_la_palanca		;971e   ; el puerto que este puesto, por el registro 14 del PSG
	jr sin_contrarios_el_segundo		;9721   ; manda lo de antes
teclas_del_segundo:		; Cinco
	ld hl,0976ah		;9723   ; las teclas del segundo jugador
	ld e,000h		;9726
	ld b,005h		;9728   ; 5 vueltas
una_tecla_del_segundo:		; Fila y bit
	call esta_pulsada		;972a   ; de la tabla
	jr nz,una_tecla_del_segundo_1		;972d   ; no: adelante, a 0x9734
	scf			;972f   ; acarreo: una_tecla_del_segundo dice que no
	rl e		;9730   ; E: a la izquierda, con el acarreo
	jr una_tecla_del_segundo_2		;9732   ; adelante, a 0x9737
una_tecla_del_segundo_1:
	and a			;9734   ; mira si A es cero
	rl e		;9735   ; E: a la izquierda, con el acarreo
una_tecla_del_segundo_2:
	djnz una_tecla_del_segundo		;9737   ; repite desde 0x972A, 5 vueltas: de la tabla
sin_contrarios_el_segundo:		; Manda lo de antes
	ld a,e			;9739
	and 00ch		;973a   ; A: solo los bits de 0x0C
	cp 00ch		;973c   ; 0x0C?
	jr nz,ni_a_los_lados_el_segundo		;973e   ; no: lo mismo
	ld a,e			;9740
	and 013h		;9741   ; A: solo los bits de 0x13
	ld e,a			;9743
	ld a,(09769h)		;9744   ; el segundo mando de la vuelta pasada
	and 00ch		;9747   ; el segundo mando de la vuelta pasada: solo los bits de 0x0C
	or e			;9749   ; el segundo mando de la vuelta pasada, junto con E
	ld e,a			;974a   ; el segundo mando de la vuelta pasada, a E
ni_a_los_lados_el_segundo:		; Lo mismo
	ld a,e			;974b
	and 003h		;974c   ; A: solo los bits de 3
	cp 003h		;974e   ; 3?
	jr nz,junta_el_segundo_mando		;9750   ; no: hasta que la vuelta lo lea
	ld a,e			;9752
	and 01ch		;9753   ; A: solo los bits de 0x1C
	ld e,a			;9755
	ld a,(09769h)		;9756   ; el segundo mando de la vuelta pasada
	and 003h		;9759   ; el segundo mando de la vuelta pasada: solo los bits de 3
	or e			;975b   ; el segundo mando de la vuelta pasada, junto con E
	ld e,a			;975c   ; el segundo mando de la vuelta pasada, a E
junta_el_segundo_mando:		; Hasta que la vuelta lo lea
	ld a,e			;975d
	ld hl,09767h		;975e   ; el segundo mando
	or (hl)			;9761   ; A, junto con el segundo mando
	and 01fh		;9762   ; A: solo los bits de 0x1F
	ld (hl),a			;9764   ; lo guarda en el segundo mando
	ld e,a			;9765
	ret			;9766   ; fin de junta_el_segundo_mando

; ----------------------------------------------------------------------
; DATOS segundo_mando_leido: Igual
;   0x9767..0x976a  (3 bytes)
DATA_segundo_mando_leido:
	defb 000h,000h,000h	; 9767

; ----------------------------------------------------------------------
; DATOS teclas_del_segundo_jugador: Fila y bit: RETURN y las flechas
;   0x976a..0x9774  (10 bytes)
DATA_teclas_del_segundo_jugador:
	defb 0f7h,080h,0f8h,020h,0f8h,040h,0f8h,010h,0f8h,080h	; 976a  ... .@....

; ----------------------------------------------------------------------
; DATOS opciones: Palancas, jugadores, cuadro y cuentas del menu
;   0x9774..0x9788  (20 bytes)
DATA_opciones:
	defb 000h,000h,001h,000h,000h,000h,00ah,001h,001h,000h,000h,000h,000h,000h,000h,000h	; 9774  ................
	defb 000h,000h,000h,000h	; 9784

; ======================================================================
; CODIGO 0x9788..0x9992  (522 bytes)
; ======================================================================


el_menu:		; Borra y lo dibuja entero
	call borra_la_pantalla		;9788   ; puntos y colores
dibuja_el_menu:		; Los dos cuadros
	ld a,(09776h)		;978b   ; si juegan dos
	and a			;978e   ; es cero? (si juegan dos)
	jr nz,cuadro_del_primero		;978f   ; no: bordes azules
	ld a,(09777h)		;9791   ; de que color juega el que va solo
	and a			;9794   ; es cero? (de que color juega el que va solo)
	push af			;9795   ; guarda A y banderas mientras llama a marcos_del_primero
	call z,marcos_del_primero		;9796   ; tres
	pop af			;9799   ; A y banderas otra vez, como en 0x9795
	jr nz,cuadro_del_segundo		;979a   ; no: bordes rojos
	jr opciones_del_menu		;979c   ; teclado, redefinir y joystick
cuadro_del_primero:		; Bordes azules
	call marcos_del_primero		;979e   ; tres
cuadro_del_segundo:		; Bordes rojos
	call marcos_del_segundo		;97a1   ; tres
opciones_del_menu:		; Teclado, redefinir y joystick
	ld a,(09776h)		;97a4   ; si juegan dos
	and a			;97a7   ; es cero? (si juegan dos)
	jr nz,opciones_del_primero		;97a8   ; no: textos y colores
	ld a,(09777h)		;97aa   ; de que color juega el que va solo
	and a			;97ad   ; es cero? (de que color juega el que va solo)
	push af			;97ae   ; guarda A y banderas mientras llama a textos_del_primero
	call z,textos_del_primero		;97af   ; segun la opcion
	pop af			;97b2   ; A y banderas otra vez: los del cuadro elegido, mas claros
	push af			;97b3   ; guarda A y banderas mientras llama a colores_del_primero
	call z,colores_del_primero		;97b4   ; los del cuadro elegido, mas claros
	pop af			;97b7   ; A y banderas otra vez, como en 0x97B3
	jr nz,opciones_del_segundo		;97b8   ; no: textos y colores
	jr textos_del_menu		;97ba   ; los tres renglones de abajo
opciones_del_primero:		; Textos y colores
	call textos_del_primero		;97bc   ; segun la opcion
	call colores_del_primero		;97bf   ; los del cuadro elegido, mas claros
opciones_del_segundo:		; Textos y colores
	call textos_del_segundo		;97c2   ; segun la opcion
	call colores_del_segundo		;97c5   ; lo mismo con los rojos
textos_del_menu:		; Los tres renglones de abajo
	call renglones_del_menu		;97c8   ; seleccion, jugadores y comenzar
	call colores_de_los_renglones		;97cb   ; uno por casilla de alto
espera_una_tecla_del_menu:		; Mueve las flechas mientras
	call mueve_las_flechas		;97ce   ; una pasada de cada diez
	ld a,(09787h)		;97d1   ; si vuelve de redefinir
	and a			;97d4   ; es cero? (si vuelve de redefinir)
	jr z,lee_las_teclas_del_menu		;97d5   ; si: 1, 2, 0, espacio y RETURN
	call deja_la_opcion_elegida		;97d7   ; gira hasta que el cuadro ensenia lo que esta puesto
	xor a			;97da   ; A a cero, para si vuelve de redefinir
	ld (09787h),a		;97db   ; guarda si vuelve de redefinir
lee_las_teclas_del_menu:		; 1, 2, 0, espacio y RETURN
	call teclas_de_la_lista		;97de   ; cinco bits en E
	bit 0,e		;97e1   ; bit 0 de E?
	jr z,tecla_del_dos		;97e3   ; no: uno o dos jugadores
	call deja_la_opcion_elegida		;97e5   ; gira hasta que el cuadro ensenia lo que esta puesto
	ld a,(09776h)		;97e8   ; si juegan dos
	and a			;97eb   ; es cero? (si juegan dos)
	jr nz,cambia_de_columna		;97ec   ; no: con dos jugadores, la 1 pasa de un cuadro al otro
	ld a,(09777h)		;97ee   ; de que color juega el que va solo
	xor 001h		;97f1   ; de que color juega el que va solo, con los bits de 1 del reves
	ld (09777h),a		;97f3   ; guarda de que color juega el que va solo
	call borra_el_otro_cuadro		;97f6   ; con un jugador solo hay uno
	jr dibuja_el_menu		;97f9   ; los dos cuadros
cambia_de_columna:		; Con dos jugadores, la 1 pasa de un cuadro al otro
	ld a,(09778h)		;97fb   ; que cuadro del menu esta elegido
	xor 001h		;97fe   ; que cuadro del menu esta elegido, con los bits de 1 del reves
	ld (09778h),a		;9800   ; guarda que cuadro del menu esta elegido
	jr espera_una_tecla_del_menu		;9803   ; mueve las flechas mientras
tecla_del_dos:		; Uno o dos jugadores
	bit 1,e		;9805   ; bit 1 de E?
	jr z,tecla_del_cero		;9807   ; no: empieza
	call deja_la_opcion_elegida		;9809   ; gira hasta que el cuadro ensenia lo que esta puesto
	ld a,(09776h)		;980c   ; si juegan dos
	xor 001h		;980f   ; si juegan dos, con los bits de 1 del reves
	ld (09776h),a		;9811   ; guarda si juegan dos
	jp nz,dibuja_el_menu		;9814   ; no: los dos cuadros
	ld a,(09778h)		;9817   ; que cuadro del menu esta elegido
	ld (09777h),a		;981a   ; guarda de que color juega el que va solo
	call borra_el_otro_cuadro		;981d   ; con un jugador solo hay uno
	jp dibuja_el_menu		;9820   ; los dos cuadros
tecla_del_cero:		; Empieza
	bit 2,e		;9823   ; bit 2 de E?
	jr z,tecla_de_espacio		;9825   ; no: la opcion siguiente
	call deja_la_opcion_elegida		;9827   ; gira hasta que el cuadro ensenia lo que esta puesto
	jp borra_la_pantalla		;982a   ; puntos y colores
tecla_de_espacio:		; La opcion siguiente
	bit 3,e		;982d   ; bit 3 de E?
	jp z,tecla_de_return		;982f   ; no: entra en redefinir
	ld a,(09776h)		;9832   ; si juegan dos
	and a			;9835   ; es cero? (si juegan dos)
	jr nz,espacio_con_dos		;9836   ; no: el cuadro que este elegido
	ld a,(0977bh)		;9838   ; la opcion del primer cuadro
	call opcion_de_antes		;983b   ; de 3 a 1, y otra vez 3
	ld (0977bh),a		;983e   ; guarda la opcion del primer cuadro
	cp 002h		;9841   ; 2?
	ld a,001h		;9843   ; 1, para si el primero juega con palanca
	jr z,gira_las_opciones		;9845   ; si: con su animacion
	xor a			;9847   ; A a cero, para si el primero juega con palanca
gira_las_opciones:		; Con su animacion
	ld (09774h),a		;9848   ; guarda si el primero juega con palanca
	ld a,(09777h)		;984b   ; de que color juega el que va solo
	and a			;984e   ; es cero? (de que color juega el que va solo)
	push af			;984f   ; guarda A y banderas mientras llama a color_del_primer_cuadro
	call z,color_del_primer_cuadro		;9850   ; azul
	pop af			;9853   ; A y banderas otra vez: quince pasos
	push af			;9854   ; guarda A y banderas mientras llama a gira_el_primer_cuadro
	call z,gira_el_primer_cuadro		;9855   ; quince pasos
	pop af			;9858   ; A y banderas otra vez: rojo
	push af			;9859   ; guarda A y banderas mientras llama a color_del_segundo_cuadro
	call nz,color_del_segundo_cuadro		;985a   ; rojo
	pop af			;985d   ; A y banderas otra vez: quince pasos
	push af			;985e   ; guarda A y banderas mientras llama a gira_el_segundo_cuadro
	call nz,gira_el_segundo_cuadro		;985f   ; quince pasos
	pop af			;9862   ; A y banderas otra vez: los del cuadro elegido, mas claros
	push af			;9863   ; guarda A y banderas mientras llama a colores_del_primero
	call z,colores_del_primero		;9864   ; los del cuadro elegido, mas claros
	pop af			;9867   ; A y banderas otra vez: lo mismo con los rojos
	call nz,colores_del_segundo		;9868   ; lo mismo con los rojos
	jp opciones_del_menu		;986b   ; teclado, redefinir y joystick
espacio_con_dos:		; El cuadro que este elegido
	ld a,(09778h)		;986e   ; que cuadro del menu esta elegido
	and a			;9871   ; es cero? (que cuadro del menu esta elegido)
	jr nz,el_segundo_con_dos		;9872   ; no: su opcion
	ld a,(0977bh)		;9874   ; la opcion del primer cuadro
	call opcion_de_antes		;9877   ; de 3 a 1, y otra vez 3
	ld (0977bh),a		;987a   ; guarda la opcion del primer cuadro
	cp 002h		;987d   ; 2?
	ld a,001h		;987f   ; 1, para si el primero juega con palanca
	jr z,el_primero_con_dos		;9881   ; si: su opcion
	xor a			;9883   ; A a cero, para si el primero juega con palanca
el_primero_con_dos:		; Su opcion
	ld (09774h),a		;9884   ; guarda si el primero juega con palanca
	ld a,(0977bh)		;9887   ; la opcion del primer cuadro
	cp 002h		;988a   ; la opcion del primer cuadro: 2?
	jr nz,el_primero_con_dos_1		;988c   ; no: adelante, a 0x9892: azul
	xor a			;988e   ; A a cero, para si el segundo juega con palanca
	ld (09775h),a		;988f   ; guarda si el segundo juega con palanca
el_primero_con_dos_1:
	call color_del_primer_cuadro		;9892   ; azul
	call gira_el_primer_cuadro		;9895   ; quince pasos
	call colores_del_primero		;9898   ; los del cuadro elegido, mas claros
	jp opciones_del_menu		;989b   ; teclado, redefinir y joystick
el_segundo_con_dos:		; Su opcion; solo hay una palanca para los dos
	ld a,(0977ch)		;989e   ; la opcion del segundo cuadro
	call opcion_de_antes		;98a1   ; la opcion siguiente
	ld (0977ch),a		;98a4   ; guarda la opcion del segundo cuadro
	cp 002h		;98a7   ; 2?
	ld a,001h		;98a9   ; 1, para si el segundo juega con palanca
	jr z,el_segundo_con_dos_1		;98ab   ; si: adelante, a 0x98AE: si el segundo juega con palanca
	xor a			;98ad   ; A a cero, para si el segundo juega con palanca
el_segundo_con_dos_1:
	ld (09775h),a		;98ae   ; guarda si el segundo juega con palanca
	and a			;98b1   ; mira si A es cero
	jr z,gira_las_del_segundo		;98b2   ; si: con su animacion
	ld a,(0977bh)		;98b4   ; solo hay una palanca: si la tiene el primero, el segundo se queda sin ella
	cp 001h		;98b7   ; la opcion del primer cuadro: 1?
	jr z,gira_las_del_segundo		;98b9   ; si: con su animacion
	xor a			;98bb   ; A a cero, para si el segundo juega con palanca
	ld (09775h),a		;98bc   ; guarda si el segundo juega con palanca
gira_las_del_segundo:		; Con su animacion
	call color_del_segundo_cuadro		;98bf   ; rojo
	call gira_el_segundo_cuadro		;98c2   ; quince pasos
	call colores_del_segundo		;98c5   ; lo mismo con los rojos
	jp opciones_del_menu		;98c8   ; teclado, redefinir y joystick
tecla_de_return:		; Entra en redefinir
	bit 4,e		;98cb   ; bit 4 de E?
	jp z,espera_una_tecla_del_menu		;98cd   ; no: mueve las flechas mientras
	ld a,(0977bh)		;98d0   ; la opcion del primer cuadro
	cp 003h		;98d3   ; la opcion del primer cuadro: 3?
	jr z,a_redefinir		;98d5   ; si: borra la pantalla
	ld a,(0977ch)		;98d7   ; la opcion del segundo cuadro
	cp 003h		;98da   ; la opcion del segundo cuadro: 3?
	jp nz,espera_una_tecla_del_menu		;98dc   ; no: mueve las flechas mientras
a_redefinir:		; Borra la pantalla
	call colores_de_redefinir		;98df   ; dos bloques
	ld a,(09776h)		;98e2   ; si juegan dos
	and a			;98e5   ; es cero? (si juegan dos)
	jr z,redefine_el_primero		;98e6   ; si: cinco teclas
	ld a,(09778h)		;98e8   ; que cuadro del menu esta elegido
	and a			;98eb   ; es cero? (que cuadro del menu esta elegido)
	jr nz,redefine_el_segundo		;98ec   ; no: cinco teclas
redefine_el_primero:		; Cinco teclas
	ld a,(0977bh)		;98ee   ; la opcion del primer cuadro
	cp 003h		;98f1   ; la opcion del primer cuadro: 3?
	jp nz,espera_una_tecla_del_menu		;98f3   ; no: mueve las flechas mientras
	call teclas_a_cambiar_del_primero		;98f6   ; su tabla
	xor a			;98f9   ; A a cero, para si el primero juega con palanca
	ld (09774h),a		;98fa   ; guarda si el primero juega con palanca
	inc a			;98fd
	ld (09787h),a		;98fe   ; guarda si vuelve de redefinir
	ld a,0ffh		;9901   ; 0xFF, para el paso de las flechas del menu
	ld (09779h),a		;9903   ; guarda el paso de las flechas del menu
	jr redefine_el_segundo_1		;9906   ; adelante, a 0x9920: borra y lo dibuja entero
redefine_el_segundo:		; Cinco teclas
	ld a,(0977ch)		;9908   ; la opcion del segundo cuadro
	cp 003h		;990b   ; la opcion del segundo cuadro: 3?
	jp nz,espera_una_tecla_del_menu		;990d   ; no: mueve las flechas mientras
	call teclas_a_cambiar_del_segundo		;9910   ; su tabla
	xor a			;9913   ; A a cero, para si el segundo juega con palanca
	ld (09775h),a		;9914   ; guarda si el segundo juega con palanca
	inc a			;9917
	ld (09787h),a		;9918   ; guarda si vuelve de redefinir
	ld a,0ffh		;991b   ; 0xFF, para el paso de las flechas del menu
	ld (09779h),a		;991d   ; guarda el paso de las flechas del menu
redefine_el_segundo_1:
	jp el_menu		;9920   ; borra y lo dibuja entero
opcion_de_antes:		; De 3 a 1, y otra vez 3
	dec a			;9923   ; 3, 2, 1 y vuelta
	and 003h		;9924   ; A: solo los bits de 3
	jr z,opcion_de_antes		;9926   ; si: de 3 a 1, y otra vez 3
	ret			;9928   ; fin de opcion_de_antes
borra_la_pantalla:		; Puntos y colores
	call apaga_la_imagen		;9929   ; registro 1, en la interrupcion siguiente
	ld hl,00000h		;992c
	xor a			;992f   ; A a cero, para BC bytes de A en HL
	ld bc,01800h		;9930
	call 06a2ah		;9933   ; BC bytes de A en HL
	ld hl,02000h		;9936
	ld a,001h		;9939
	ld bc,01800h		;993b
	call 06a2ah		;993e   ; BC bytes de A en HL
	call enciende_la_imagen		;9941   ; registro 1, en la interrupcion siguiente
	ret			;9944   ; fin de borra_la_pantalla
colores_de_redefinir:		; Dos bloques
	call borra_la_pantalla		;9945   ; puntos y colores
	ld hl,02000h		;9948
	ld d,003h		;994b
colores_de_redefinir_1:
	push hl			;994d   ; guarda HL mientras llama a llena_un_bloque
	ld a,0d1h		;994e
	ld b,008h		;9950   ; 8 vueltas
	ld c,010h		;9952
	call llena_un_bloque		;9954   ; B filas de C casillas de la VRAM con A
	pop hl			;9957   ; HL otra vez, como en 0x994D
	ld bc,00800h		;9958   ; 2048: para sumarlo
	add hl,bc			;995b   ; HL + 2048: para sumarlo
	dec d			;995c
	jr nz,colores_de_redefinir_1		;995d   ; no: atras, a 0x994D: 8 vueltas
	ld hl,02400h		;995f
	ld d,003h		;9962
colores_de_redefinir_2:
	push hl			;9964   ; guarda HL mientras llama a llena_un_bloque
	ld a,0f1h		;9965
	ld b,008h		;9967   ; 8 vueltas
	ld c,010h		;9969
	call llena_un_bloque		;996b   ; B filas de C casillas de la VRAM con A
	pop hl			;996e   ; HL otra vez, como en 0x9964
	ld bc,00800h		;996f   ; 2048: para sumarlo
	add hl,bc			;9972   ; HL + 2048: para sumarlo
	dec d			;9973
	jr nz,colores_de_redefinir_2		;9974   ; no: atras, a 0x9964: 8 vueltas
	ret			;9976   ; fin de colores_de_redefinir
teclas_de_la_lista:		; Cinco bits en E
	ld b,005h		;9977   ; 5 vueltas
	ld hl,09992h		;9979   ; fila y bit
	ld e,000h		;997c
teclas_de_la_lista_1:
	ld a,(hl)			;997e   ; lee fila y bit
	call 011eeh		;997f   ; las teclas de la fila A
	inc hl			;9982   ; HL al byte siguiente, que es el que toca
	and (hl)			;9983
	inc hl			;9984   ; HL al byte siguiente, para la proxima
	jr nz,teclas_de_la_lista_2		;9985   ; no: adelante, a 0x998C
	scf			;9987   ; acarreo: teclas_de_la_lista dice que no
	rl e		;9988   ; E: a la izquierda, con el acarreo
	jr teclas_de_la_lista_3		;998a   ; adelante, a 0x998F
teclas_de_la_lista_2:
	and a			;998c   ; mira si A es cero
	rl e		;998d   ; E: a la izquierda, con el acarreo
teclas_de_la_lista_3:
	djnz teclas_de_la_lista_1		;998f   ; repite desde 0x997E, 5 vueltas: las teclas de la fila A
	ret			;9991   ; fin de teclas_de_la_lista

; ----------------------------------------------------------------------
; DATOS teclas_del_menu: Fila y bit: RETURN, espacio, 0, 2 y 1
;   0x9992..0x999c  (10 bytes)
DATA_teclas_del_menu:
	defb 007h,080h,008h,001h,000h,001h,000h,004h,000h,002h	; 9992  ..........

; ======================================================================
; CODIGO 0x999c..0x99d5  (57 bytes)
; ======================================================================


escribe_un_texto:		; Hasta la letra con el bit 7
	ld a,(de)			;999c   ; lee el byte que toca
	res 7,a		;999d   ; quita el bit 7 de A
	push de			;999f   ; guarda DE mientras llama a pinta_una_letra
	push hl			;99a0   ; guarda HL mientras llama a pinta_una_letra
	call pinta_una_letra		;99a1   ; la de A, a doble altura
	pop hl			;99a4   ; HL otra vez, como en 0x99A0
	ld de,00040h		;99a5   ; 64: para sumarlo
	add hl,de			;99a8   ; HL + 64: para sumarlo
	pop de			;99a9   ; DE otra vez, como en 0x999F
	ld a,(de)			;99aa   ; lee el byte que toca
	cp 080h		;99ab   ; 0x80?
	ret nc			;99ad   ; sale de escribe_un_texto si es mayor o igual
	inc de			;99ae   ; DE al byte siguiente, para la proxima
	jr escribe_un_texto		;99af   ; hasta la letra con el bit 7
renglones_del_menu:		; Seleccion, jugadores y comenzar
	ld hl,01280h		;99b1
	ld de,099d5h		;99b4   ; seleccion, jugadores y comenzar
	call escribe_un_texto		;99b7   ; hasta la letra con el bit 7
	ld hl,01298h		;99ba
	ld a,(09776h)		;99bd   ; si juegan dos
	and a			;99c0   ; es cero? (si juegan dos)
	ld de,099e2h		;99c1
	jr z,renglones_del_menu_1		;99c4   ; si: adelante, a 0x99C9: hasta la letra con el bit 7
	ld de,099f1h		;99c6
renglones_del_menu_1:
	call escribe_un_texto		;99c9   ; hasta la letra con el bit 7
	ld hl,012b0h		;99cc
	ld de,09a00h		;99cf
	jp escribe_un_texto		;99d2   ; hasta la letra con el bit 7

; ----------------------------------------------------------------------
; DATOS textos_de_abajo: Seleccion, jugadores y comenzar
;   0x99d5..0x9a0c  (55 bytes)
DATA_textos_de_abajo:
	defb 031h,02eh,02dh,020h,053h,045h,04ch,045h,043h,043h,049h,04fh,0ceh,032h,02eh,02dh	; 99d5  1.- SELECCIO.2.-
	defb 020h,031h,020h,04ah,055h,047h,041h,044h,04fh,052h,020h,0a0h,032h,02eh,02dh,020h	; 99e5   1 JUGADOR .2.- 
	defb 032h,020h,04ah,055h,047h,041h,044h,04fh,052h,045h,0d3h,030h,02eh,02dh,020h,043h	; 99f5  2 JUGADORE.0.- C
	defb 04fh,04dh,045h,04eh,05ah,041h,0d2h	; 9a05

; ======================================================================
; CODIGO 0x9a0c..0x9c5e  (594 bytes)
; ======================================================================


mueve_las_flechas:		; Una pasada de cada diez
	ld a,(0977ah)		;9a0c   ; la espera de las flechas del menu
	dec a			;9a0f   ; la espera de las flechas del menu - 1
	ld (0977ah),a		;9a10   ; guarda la espera de las flechas del menu
	ret nz			;9a13   ; sale de mueve_las_flechas si no es cero: la espera de las flechas del menu
	ld a,00ah		;9a14   ; 0x0A, para la espera de las flechas del menu
	ld (0977ah),a		;9a16   ; guarda la espera de las flechas del menu
	ld a,(09779h)		;9a19   ; el paso de las flechas del menu
	inc a			;9a1c   ; el paso de las flechas del menu + 1
	ld (09779h),a		;9a1d   ; guarda el paso de las flechas del menu
	jr z,paso_de_las_flechas		;9a20   ; si: A que lado
	cp 080h		;9a22   ; el paso de las flechas del menu: 0x80?
	ret nz			;9a24   ; sale de mueve_las_flechas si no es igual
paso_de_las_flechas:		; A que lado
	push af			;9a25   ; guarda A y banderas mientras llama a flechas_rojas
	ld a,(09776h)		;9a26   ; si juegan dos
	and a			;9a29   ; es cero? (si juegan dos)
	jr nz,paso_de_las_flechas_1		;9a2a   ; no: adelante, a 0x9A34: que cuadro del menu esta elegido
	ld a,(09777h)		;9a2c   ; de que color juega el que va solo
	and a			;9a2f   ; es cero? (de que color juega el que va solo)
	jr nz,paso_de_las_flechas_4		;9a30   ; no: adelante, a 0x9A4B: las del segundo
	jr paso_de_las_flechas_2		;9a32   ; adelante, a 0x9A3D: las del primer cuadro
paso_de_las_flechas_1:
	ld a,(09778h)		;9a34   ; que cuadro del menu esta elegido
	and a			;9a37   ; es cero? (que cuadro del menu esta elegido)
	jr nz,paso_de_las_flechas_3		;9a38   ; no: adelante, a 0x9A48: las del primer cuadro
	call flechas_rojas		;9a3a   ; las del segundo
paso_de_las_flechas_2:
	pop af			;9a3d   ; A y banderas otra vez: las del primer cuadro
	and a			;9a3e   ; mira si A es cero
	push af			;9a3f   ; guarda A y banderas mientras llama a flechas_azules
	call nz,flechas_azules		;9a40   ; las del primer cuadro
	pop af			;9a43   ; A y banderas otra vez: en negro
	call z,apaga_las_azules		;9a44   ; en negro
	ret			;9a47   ; fin de paso_de_las_flechas
paso_de_las_flechas_3:
	call flechas_azules		;9a48   ; las del primer cuadro
paso_de_las_flechas_4:
	pop af			;9a4b   ; saca A y banderas, que se guardo antes de llegar aqui
	and a			;9a4c   ; mira si A es cero
	push af			;9a4d   ; guarda A y banderas mientras llama a flechas_rojas
	call nz,flechas_rojas		;9a4e   ; las del segundo
	pop af			;9a51   ; A y banderas otra vez: en negro
	call z,apaga_las_rojas		;9a52   ; en negro
	ret			;9a55   ; fin de paso_de_las_flechas
flechas_azules:		; Las del primer cuadro
	call cuatro_flechas_azules		;9a56   ; las quietas
	ld hl,02180h		;9a59
	ld de,01c76h		;9a5c   ; colores de la luz del primer equipo
	ld bc,00102h		;9a5f
	call bloque_a_la_vram		;9a62   ; B filas de C casillas, desde DE
	ld hl,00180h		;9a65
	ld de,01c66h		;9a68   ; del menu
	jr una_flecha_del_menu		;9a6b   ; dos casillas
flechas_rojas:		; Las del segundo
	call cuatro_flechas_rojas		;9a6d   ; las quietas
	ld hl,02580h		;9a70
	ld de,01c86h		;9a73   ; colores de la luz del segundo equipo
	ld bc,00102h		;9a76
	call bloque_a_la_vram		;9a79   ; B filas de C casillas, desde DE
	ld hl,00580h		;9a7c
	ld de,01c66h		;9a7f   ; del menu
una_flecha_del_menu:		; Dos casillas
	ld bc,00102h		;9a82
	jp bloque_a_la_vram		;9a85   ; B filas de C casillas, desde DE
apaga_las_azules:		; En negro
	call cuatro_flechas_azules		;9a88   ; las quietas
	ld hl,02180h		;9a8b
	ld a,001h		;9a8e
	ld bc,00102h		;9a90
	jp llena_un_bloque		;9a93   ; B filas de C casillas de la VRAM con A
apaga_las_rojas:		; En negro
	call cuatro_flechas_rojas		;9a96   ; las quietas
	ld hl,02580h		;9a99
	ld a,001h		;9a9c
	ld bc,00102h		;9a9e
	jp llena_un_bloque		;9aa1   ; B filas de C casillas de la VRAM con A
borra_el_otro_cuadro:		; Con un jugador solo hay uno
	ld a,(09777h)		;9aa4   ; de que color juega el que va solo
	and a			;9aa7   ; es cero? (de que color juega el que va solo)
	jr nz,borra_el_otro_cuadro_1		;9aa8   ; no: adelante, a 0x9AB2
	ld hl,00400h		;9aaa
	ld de,02400h		;9aad
	jr borra_el_otro_cuadro_2		;9ab0   ; adelante, a 0x9AB8
borra_el_otro_cuadro_1:
	ld hl,00000h		;9ab2
	ld de,02000h		;9ab5
borra_el_otro_cuadro_2:
	push de			;9ab8   ; guarda DE, que saldra en HL
	ld d,002h		;9ab9
borra_el_otro_cuadro_3:
	push hl			;9abb   ; guarda HL: hace falta para otra cosa (BC bytes de A en HL)
	ld bc,00080h		;9abc
	ld a,000h		;9abf
	call 06a2ah		;9ac1   ; BC bytes de A en HL
	pop hl			;9ac4   ; HL otra vez, como en 0x9ABB
	ld bc,00800h		;9ac5   ; 2048: para sumarlo
	add hl,bc			;9ac8   ; HL + 2048: para sumarlo
	dec d			;9ac9
	jr nz,borra_el_otro_cuadro_3		;9aca   ; no: atras, a 0x9ABB: BC bytes de A en HL
	pop hl			;9acc   ; HL, con lo que habia en DE
	ld d,002h		;9acd
borra_el_otro_cuadro_4:
	push hl			;9acf   ; guarda HL mientras llama a llena_un_bloque
	ld a,001h		;9ad0
	ld b,008h		;9ad2
	ld c,010h		;9ad4
	call llena_un_bloque		;9ad6   ; B filas de C casillas de la VRAM con A
	pop hl			;9ad9   ; HL otra vez, como en 0x9ACF
	ld bc,00800h		;9ada   ; 2048: para sumarlo
	add hl,bc			;9add   ; HL + 2048: para sumarlo
	dec d			;9ade
	jr nz,borra_el_otro_cuadro_4		;9adf   ; no: atras, a 0x9ACF: B filas de C casillas de la VRAM con A
	ret			;9ae1   ; fin de borra_el_otro_cuadro
color_del_segundo_cuadro:		; Rojo
	ld a,061h		;9ae2
	ld hl,02410h		;9ae4
pinta_el_fondo_del_cuadro:		; Catorce filas
	push hl			;9ae7   ; guarda HL mientras llama a llena_un_bloque
	push af			;9ae8   ; guarda A y banderas mientras llama a llena_un_bloque
	ld b,006h		;9ae9
	ld c,010h		;9aeb
	call llena_un_bloque		;9aed   ; B filas de C casillas de la VRAM con A
	pop af			;9af0   ; A y banderas otra vez, como en 0x9AE8
	pop hl			;9af1   ; HL otra vez, como en 0x9AE7
	ld bc,007f0h		;9af2   ; 2032: para sumarlo
	add hl,bc			;9af5   ; HL + 2032: para sumarlo
	ld b,008h		;9af6
	ld c,010h		;9af8
	jp llena_un_bloque		;9afa   ; B filas de C casillas de la VRAM con A
color_del_primer_cuadro:		; Azul
	ld a,041h		;9afd
	ld hl,02010h		;9aff
	jr pinta_el_fondo_del_cuadro		;9b02   ; catorce filas
marcos_del_primero:		; Tres
	ld hl,00050h		;9b04
	call un_marco		;9b07   ; con sus bordes
	ld hl,00070h		;9b0a
	call un_marco		;9b0d   ; con sus bordes
	ld hl,00850h		;9b10
un_marco:		; Con sus bordes
	ld de,0a321h		;9b13   ; puntos
	jp dibuja_un_marco		;9b16   ; arriba, lados y abajo
marcos_del_segundo:		; Tres
	ld hl,00450h		;9b19
	call marcos_del_segundo_1		;9b1c   ; adelante, a 0x9B28: puntos
	ld hl,00470h		;9b1f
	call marcos_del_segundo_1		;9b22   ; adelante, a 0x9B28: puntos
	ld hl,00c50h		;9b25
marcos_del_segundo_1:
	ld de,0a321h		;9b28   ; puntos
	jp dibuja_un_marco		;9b2b   ; arriba, lados y abajo
textos_del_primero:		; Segun la opcion
	ld a,02fh		;9b2e   ; 0x2F, para el operando que dibuja la letra tachada o no
	ld (08acfh),a		;9b30   ; guarda el operando que dibuja la letra tachada o no, parte 2
	ld a,0ffh		;9b33   ; 0xFF, para el operando que dibuja la letra tachada o no
	ld (08ac6h),a		;9b35   ; guarda el operando que dibuja la letra tachada o no
	ld a,(0977bh)		;9b38   ; la opcion del primer cuadro
	call orden_de_las_opciones		;9b3b   ; cual va arriba, en medio y abajo
	ld a,(de)			;9b3e   ; lee el byte que toca
	inc de			;9b3f   ; DE al byte siguiente, para la proxima
	push de			;9b40   ; guarda DE mientras llama a un_texto_del_primero
	ld hl,00098h		;9b41
	call un_texto_del_primero		;9b44   ; teclado, redefinir o joystick
	pop de			;9b47   ; DE otra vez, como en 0x9B40
	ld a,(de)			;9b48   ; lee el byte que toca
	inc de			;9b49   ; DE al byte siguiente, para la proxima
	push de			;9b4a   ; guarda DE mientras llama a un_texto_del_primero
	ld hl,000b8h		;9b4b
	call un_texto_del_primero		;9b4e   ; teclado, redefinir o joystick
	pop de			;9b51   ; DE otra vez: teclado, redefinir o joystick
	ld a,(de)			;9b52   ; lee el byte que toca
	ld hl,00898h		;9b53
	call un_texto_del_primero		;9b56   ; teclado, redefinir o joystick
	xor a			;9b59   ; A a cero, para el operando que dibuja la letra tachada o no
	ld (08ac6h),a		;9b5a   ; guarda el operando que dibuja la letra tachada o no
	ld (08acfh),a		;9b5d   ; guarda el operando que dibuja la letra tachada o no, parte 2
	ret			;9b60   ; fin de textos_del_primero
un_texto_del_primero:		; Teclado, redefinir o joystick
	dec a			;9b61
	jr z,un_texto_del_primero_2		;9b62   ; si: adelante, a 0x9B6D: teclado, redefinir y joystick, y su orden
	dec a			;9b64
	jr z,un_texto_del_primero_3		;9b65   ; si: adelante, a 0x9B72
	ld de,09c74h		;9b67
un_texto_del_primero_1:
	jp escribe_un_texto		;9b6a   ; hasta la letra con el bit 7
un_texto_del_primero_2:
	ld de,09c5eh		;9b6d   ; teclado, redefinir y joystick, y su orden
	jr un_texto_del_primero_1		;9b70   ; atras, a 0x9B6A: hasta la letra con el bit 7
un_texto_del_primero_3:
	ld de,09c69h		;9b72
	jr un_texto_del_primero_1		;9b75   ; atras, a 0x9B6A: hasta la letra con el bit 7
un_texto_del_segundo:		; Teclado, redefinir o joystick
	dec a			;9b77
	jr z,un_texto_del_segundo_1		;9b78   ; si: adelante, a 0x9B82
	dec a			;9b7a
	jr z,un_texto_del_segundo_2		;9b7b   ; si: adelante, a 0x9B87
	ld de,09c95h		;9b7d
	jr un_texto_del_primero_1		;9b80   ; atras, a 0x9B6A: hasta la letra con el bit 7
un_texto_del_segundo_1:
	ld de,09c7fh		;9b82
	jr un_texto_del_primero_1		;9b85   ; atras, a 0x9B6A: hasta la letra con el bit 7
un_texto_del_segundo_2:
	ld de,09c8ah		;9b87
	jr un_texto_del_primero_1		;9b8a   ; atras, a 0x9B6A: hasta la letra con el bit 7
textos_del_segundo:		; Segun la opcion
	ld a,02fh		;9b8c   ; 0x2F, para el operando que dibuja la letra tachada o no
	ld (08acfh),a		;9b8e   ; guarda el operando que dibuja la letra tachada o no, parte 2
	ld a,0ffh		;9b91   ; 0xFF, para el operando que dibuja la letra tachada o no
	ld (08ac6h),a		;9b93   ; guarda el operando que dibuja la letra tachada o no
	ld a,(09776h)		;9b96   ; si juegan dos
	and a			;9b99   ; es cero? (si juegan dos)
	jr nz,textos_del_segundo_1		;9b9a   ; no: adelante, a 0x9BC5: la opcion del segundo cuadro
	ld a,(0977bh)		;9b9c   ; la opcion del primer cuadro
	call orden_de_las_opciones		;9b9f   ; cual va arriba, en medio y abajo
	ld a,(de)			;9ba2   ; lee el byte que toca
	inc de			;9ba3   ; DE al byte siguiente, para la proxima
	push de			;9ba4   ; guarda DE mientras llama a un_texto_del_segundo
	ld hl,00498h		;9ba5
	call un_texto_del_segundo		;9ba8   ; teclado, redefinir o joystick
	pop de			;9bab   ; DE otra vez, como en 0x9BA4
	ld a,(de)			;9bac   ; lee el byte que toca
	inc de			;9bad   ; DE al byte siguiente, para la proxima
	push de			;9bae   ; guarda DE mientras llama a un_texto_del_segundo
	ld hl,004b8h		;9baf
	call un_texto_del_segundo		;9bb2   ; teclado, redefinir o joystick
	pop de			;9bb5   ; DE otra vez: teclado, redefinir o joystick
	ld a,(de)			;9bb6   ; lee el byte que toca
	ld hl,00c98h		;9bb7
	call un_texto_del_segundo		;9bba   ; teclado, redefinir o joystick
	xor a			;9bbd   ; A a cero, para el operando que dibuja la letra tachada o no
	ld (08ac6h),a		;9bbe   ; guarda el operando que dibuja la letra tachada o no
	ld (08acfh),a		;9bc1   ; guarda el operando que dibuja la letra tachada o no, parte 2
	ret			;9bc4   ; fin de textos_del_segundo
textos_del_segundo_1:
	ld a,(0977ch)		;9bc5   ; la opcion del segundo cuadro
	call orden_de_las_opciones		;9bc8   ; cual va arriba, en medio y abajo
	ld a,(de)			;9bcb   ; lee el byte que toca
	inc de			;9bcc   ; DE al byte siguiente, para la proxima
	push de			;9bcd   ; guarda DE mientras llama a un_texto_del_segundo_con_dos
	ld hl,00498h		;9bce
	call un_texto_del_segundo_con_dos		;9bd1   ; lo mismo
	pop de			;9bd4   ; DE otra vez, como en 0x9BCD
	ld a,(de)			;9bd5   ; lee el byte que toca
	inc de			;9bd6   ; DE al byte siguiente, para la proxima
	push de			;9bd7   ; guarda DE mientras llama a un_texto_del_segundo_con_dos
	ld hl,004b8h		;9bd8
	call un_texto_del_segundo_con_dos		;9bdb   ; lo mismo
	pop de			;9bde   ; DE otra vez: lo mismo
	ld a,(de)			;9bdf   ; lee el byte que toca
	ld hl,00c98h		;9be0
	call un_texto_del_segundo_con_dos		;9be3   ; lo mismo
	xor a			;9be6   ; A a cero, para el operando que dibuja la letra tachada o no
	ld (08ac6h),a		;9be7   ; guarda el operando que dibuja la letra tachada o no
	ld (08acfh),a		;9bea   ; guarda el operando que dibuja la letra tachada o no, parte 2
	ret			;9bed   ; fin de textos_del_segundo
un_texto_del_segundo_con_dos:		; Lo mismo
	dec a			;9bee
	jr z,un_texto_del_segundo_con_dos_2		;9bef   ; si: adelante, a 0x9BFA
	dec a			;9bf1
	jr z,un_texto_del_segundo_con_dos_3		;9bf2   ; si: adelante, a 0x9BFF
	ld de,09c95h		;9bf4
un_texto_del_segundo_con_dos_1:
	jp escribe_un_texto		;9bf7   ; hasta la letra con el bit 7
un_texto_del_segundo_con_dos_2:
	ld de,09c7fh		;9bfa
	jr un_texto_del_segundo_con_dos_1		;9bfd   ; atras, a 0x9BF7: hasta la letra con el bit 7
un_texto_del_segundo_con_dos_3:
	ld de,09c8ah		;9bff
	jr un_texto_del_segundo_con_dos_1		;9c02   ; atras, a 0x9BF7: hasta la letra con el bit 7
orden_de_las_opciones:		; Cual va arriba, en medio y abajo
	ld de,09ca0h		;9c04
	cp 001h		;9c07   ; 1?
	ret z			;9c09   ; sale de orden_de_las_opciones si es igual
	ld de,09ca6h		;9c0a
	cp 002h		;9c0d   ; 2?
	ret z			;9c0f   ; sale de orden_de_las_opciones si es igual
	ld de,09ca3h		;9c10
	ret			;9c13   ; fin de orden_de_las_opciones
cuatro_flechas_azules:		; Las quietas
	ld hl,00810h		;9c14
	ld de,0a381h		;9c17
	call una_flecha_quieta		;9c1a   ; cuatro casillas
	ld hl,00b90h		;9c1d
	ld de,0a3a1h		;9c20
	call una_flecha_quieta		;9c23   ; cuatro casillas
	ld hl,02810h		;9c26
	ld de,01c26h		;9c29   ; del menu
	call una_flecha_quieta		;9c2c   ; cuatro casillas
	ld hl,02b90h		;9c2f
	ld de,01c26h		;9c32   ; del menu
una_flecha_quieta:		; Cuatro casillas
	ld bc,00401h		;9c35
	jp bloque_a_la_vram		;9c38   ; B filas de C casillas, desde DE
cuatro_flechas_rojas:		; Las quietas
	ld hl,00c10h		;9c3b
	ld de,0a381h		;9c3e
	call una_flecha_quieta		;9c41   ; cuatro casillas
	ld hl,00f90h		;9c44
	ld de,0a3a1h		;9c47
	call una_flecha_quieta		;9c4a   ; cuatro casillas
	ld hl,02c10h		;9c4d
	ld de,01c46h		;9c50   ; del menu
	call una_flecha_quieta		;9c53   ; cuatro casillas
	ld hl,02f90h		;9c56
	ld de,01c46h		;9c59   ; del menu
	jr una_flecha_quieta		;9c5c   ; cuatro casillas

; ----------------------------------------------------------------------
; DATOS textos_de_los_cuadros: Teclado, redefinir y joystick, y su orden
;   0x9c5e..0x9ca9  (75 bytes)
DATA_textos_de_los_cuadros:
	defb 020h,020h,054h,045h,043h,04ch,041h,044h,04fh,020h,0a0h,020h,052h,045h,044h,045h	; 9c5e    TECLADO . REDE
	defb 046h,049h,04eh,049h,052h,0a0h,020h,04ah,04fh,059h,053h,054h,049h,043h,04bh,020h	; 9c6e  FINIR. JOYSTICK 
	defb 0a0h,020h,020h,054h,045h,043h,04ch,041h,044h,04fh,020h,0a0h,020h,052h,045h,044h	; 9c7e  .  TECLADO . RED
	defb 045h,046h,049h,04eh,049h,052h,0a0h,020h,04ah,04fh,059h,053h,054h,049h,043h,04bh	; 9c8e  EFINIR. JOYSTICK
	defb 020h,0a0h,003h,002h,001h,001h,003h,002h,002h,001h,003h	; 9c9e   ..........

; ======================================================================
; CODIGO 0x9ca9..0x9d9d  (244 bytes)
; ======================================================================


dibuja_un_marco:		; Arriba, lados y abajo
	push hl			;9ca9   ; guarda HL mientras llama a bloque_a_la_vram
	push de			;9caa   ; guarda DE mientras llama a bloque_a_la_vram
	ld bc,00401h		;9cab
	call bloque_a_la_vram		;9cae   ; B filas de C casillas, desde DE
	pop de			;9cb1   ; DE otra vez, como en 0x9CAA
	ld hl,00020h		;9cb2   ; 0x0020: a lo que se suma
	add hl,de			;9cb5   ; 0x0020: a lo que se suma + DE
	ex de,hl			;9cb6   ; HL pasa a DE, y al reves
	pop hl			;9cb7   ; HL otra vez: 11 vueltas
	ld bc,00040h		;9cb8   ; 64: para sumarlo
	add hl,bc			;9cbb   ; HL + 64: para sumarlo
	ld b,00bh		;9cbc   ; 11 vueltas
un_lado_del_marco:		; Una linea
	push bc			;9cbe   ; guarda BC mientras llama a bloque_a_la_vram
	push de			;9cbf   ; guarda DE mientras llama a bloque_a_la_vram
	push hl			;9cc0   ; guarda HL mientras llama a bloque_a_la_vram
	ld bc,00401h		;9cc1
	call bloque_a_la_vram		;9cc4   ; B filas de C casillas, desde DE
	pop hl			;9cc7   ; HL otra vez, como en 0x9CC0
	ld bc,00040h		;9cc8   ; 64: para sumarlo
	add hl,bc			;9ccb   ; HL + 64: para sumarlo
	pop de			;9ccc   ; DE otra vez, como en 0x9CBF
	pop bc			;9ccd   ; BC otra vez, como en 0x9CBE
	djnz un_lado_del_marco		;9cce   ; repite desde 0x9CBE, 11 vueltas: B filas de C casillas, desde DE
	push hl			;9cd0   ; guarda HL: hace falta para otra cosa
	ld hl,00020h		;9cd1   ; 0x0020: a lo que se suma
	add hl,de			;9cd4   ; 0x0020: a lo que se suma + DE
	ex de,hl			;9cd5   ; HL pasa a DE, y al reves
	pop hl			;9cd6   ; HL otra vez, como en 0x9CD0
	ld bc,00401h		;9cd7
	jp bloque_a_la_vram		;9cda   ; B filas de C casillas, desde DE
gira_el_segundo_cuadro:		; Quince pasos
	ld b,00fh		;9cdd   ; 15 vueltas
gira_el_segundo_cuadro_1:
	push bc			;9cdf   ; guarda BC mientras llama a corre_el_cuadro
	ld hl,00c5eh		;9ce0
	ld (0977fh),hl		;9ce3   ; guarda una linea del cuadro
	ld hl,00c5fh		;9ce6
	ld (09783h),hl		;9ce9   ; guarda una linea del cuadro, guardada
	ld hl,00c60h		;9cec
	ld (09785h),hl		;9cef   ; guarda la otra linea del cuadro, guardada
	ld hl,00c61h		;9cf2
	ld (09781h),hl		;9cf5   ; guarda la otra linea del cuadro
	call corre_el_cuadro		;9cf8   ; dieciseis lineas
	pop bc			;9cfb   ; BC otra vez: el sitio del cuadro que bota
	djnz gira_el_segundo_cuadro_1		;9cfc   ; repite desde 0x9CDF, 15 vueltas: una linea del cuadro
	ld hl,0046fh		;9cfe
	ld (0977dh),hl		;9d01   ; guarda el sitio del cuadro que bota
	call hace_botar_el_cuadro		;9d04   ; una tabla de saltos
	ld hl,0044fh		;9d07
	ld (0977dh),hl		;9d0a   ; guarda el sitio del cuadro que bota
	call hace_botar_el_cuadro		;9d0d   ; una tabla de saltos
	ld hl,00450h		;9d10
	ld de,0a321h		;9d13   ; puntos
	jp dibuja_un_marco		;9d16   ; arriba, lados y abajo
gira_el_primer_cuadro:		; Quince pasos
	ld b,00fh		;9d19   ; 15 vueltas
gira_el_primer_cuadro_1:
	push bc			;9d1b   ; guarda BC mientras llama a corre_el_cuadro
	ld hl,0085eh		;9d1c
	ld (0977fh),hl		;9d1f   ; guarda una linea del cuadro
	ld hl,0085fh		;9d22
	ld (09783h),hl		;9d25   ; guarda una linea del cuadro, guardada
	ld hl,00860h		;9d28
	ld (09785h),hl		;9d2b   ; guarda la otra linea del cuadro, guardada
	ld hl,00861h		;9d2e
	ld (09781h),hl		;9d31   ; guarda la otra linea del cuadro
	call corre_el_cuadro		;9d34   ; dieciseis lineas
	pop bc			;9d37   ; BC otra vez: el sitio del cuadro que bota
	djnz gira_el_primer_cuadro_1		;9d38   ; repite desde 0x9D1B, 15 vueltas: una linea del cuadro
	ld hl,0006fh		;9d3a
	ld (0977dh),hl		;9d3d   ; guarda el sitio del cuadro que bota
	call hace_botar_el_cuadro		;9d40   ; una tabla de saltos
	ld hl,0004fh		;9d43
	ld (0977dh),hl		;9d46   ; guarda el sitio del cuadro que bota
	call hace_botar_el_cuadro		;9d49   ; una tabla de saltos
	ld hl,00050h		;9d4c
	ld de,0a321h		;9d4f   ; puntos
	jp dibuja_un_marco		;9d52   ; arriba, lados y abajo
espera_corta:		; BC vueltas
	dec bc			;9d55   ; BC, una vuelta menos
	ld a,b			;9d56   ; queda algo en BC?
	or c			;9d57   ; cero si los dos bytes de BC lo son
	jr nz,espera_corta		;9d58   ; no: BC vueltas
	ret			;9d5a   ; fin de espera_corta
hace_botar_el_cuadro:		; Una tabla de saltos
	ld hl,09d9dh		;9d5b   ; saltos arriba y abajo
un_salto:		; Arriba o abajo
	ld a,(hl)			;9d5e   ; lee saltos arriba y abajo
	inc hl			;9d5f   ; HL al byte siguiente de saltos arriba y abajo
	push hl			;9d60   ; guarda HL mientras llama a una_linea_abajo y baja_el_cuadro
	and a			;9d61   ; mira si A es cero
	jr z,un_salto_5		;9d62   ; si: adelante, a 0x9D9B
	cp 080h		;9d64   ; 0x80?
	jr nc,un_salto_2		;9d66   ; no: adelante, a 0x9D81: el sitio del cuadro que bota
	ld hl,(0977dh)		;9d68   ; el sitio del cuadro que bota
un_salto_1:
	push af			;9d6b   ; guarda A y banderas mientras llama a una_linea_abajo
	call una_linea_abajo		;9d6c   ; baja una linea en la VRAM
	pop af			;9d6f   ; A y banderas otra vez, como en 0x9D6B
	dec a			;9d70
	jr nz,un_salto_1		;9d71   ; no: atras, a 0x9D6B: baja una linea en la VRAM
	push hl			;9d73   ; guarda HL mientras llama a baja_el_cuadro
	ex de,hl			;9d74   ; HL pasa a DE, y al reves
	ld hl,(0977dh)		;9d75   ; el sitio del cuadro que bota
	call baja_el_cuadro		;9d78   ; una linea, copiando VRAM a VRAM
	pop hl			;9d7b   ; HL otra vez: el sitio del cuadro que bota
	ld (0977dh),hl		;9d7c   ; guarda el sitio del cuadro que bota
	jr un_salto_4		;9d7f   ; adelante, a 0x9D98
un_salto_2:
	ld hl,(0977dh)		;9d81   ; el sitio del cuadro que bota
un_salto_3:
	push af			;9d84   ; guarda A y banderas mientras llama a una_linea_arriba
	call una_linea_arriba		;9d85   ; sube una linea en la VRAM
	pop af			;9d88   ; A y banderas otra vez, como en 0x9D84
	inc a			;9d89
	jr nz,un_salto_3		;9d8a   ; no: atras, a 0x9D84: sube una linea en la VRAM
	push hl			;9d8c   ; guarda HL mientras llama a sube_el_cuadro
	ex de,hl			;9d8d   ; HL pasa a DE, y al reves
	ld hl,(0977dh)		;9d8e   ; el sitio del cuadro que bota
	call sube_el_cuadro		;9d91   ; una linea
	pop hl			;9d94   ; HL otra vez: el sitio del cuadro que bota
	ld (0977dh),hl		;9d95   ; guarda el sitio del cuadro que bota
un_salto_4:
	pop hl			;9d98   ; HL otra vez, como en 0x9D60
	jr un_salto		;9d99   ; arriba o abajo
un_salto_5:
	pop hl			;9d9b   ; saca HL, que se guardo antes de llegar aqui
	ret			;9d9c   ; fin de un_salto

; ----------------------------------------------------------------------
; DATOS botes_del_cuadro: Saltos arriba y abajo
;   0x9d9d..0x9db1  (20 bytes)
DATA_botes_del_cuadro:
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,002h,0ffh,0ffh,0ffh,0ffh,001h	; 9d9d  ................
	defb 001h,001h,001h,000h	; 9dad

; ======================================================================
; CODIGO 0x9db1..0xa07b  (714 bytes)
; ======================================================================


baja_el_cuadro:		; Una linea, copiando VRAM a VRAM
	di			;9db1   ; sin interrupciones mientras: 31 vueltas
	ld b,01fh		;9db2   ; 31 vueltas
baja_el_cuadro_1:
	call una_linea_abajo		;9db4   ; baja una linea en la VRAM
	djnz baja_el_cuadro_1		;9db7   ; repite desde 0x9DB4, 31 vueltas: baja una linea en la VRAM
	ex de,hl			;9db9   ; HL pasa a DE: baja una linea en la VRAM
	ld b,01fh		;9dba   ; 31 vueltas
baja_el_cuadro_2:
	call una_linea_abajo		;9dbc   ; baja una linea en la VRAM
	djnz baja_el_cuadro_2		;9dbf   ; repite desde 0x9DBC, 31 vueltas: baja una linea en la VRAM
	ex de,hl			;9dc1   ; HL pasa a DE: baja una linea en la VRAM
	ld b,01fh		;9dc2   ; 31 vueltas
baja_el_cuadro_3:
	push bc			;9dc4   ; guarda BC mientras llama a lee_de_la_vram y escribe_en_la_vram
	push hl			;9dc5   ; guarda HL mientras llama a lee_de_la_vram y escribe_en_la_vram
	push de			;9dc6   ; guarda DE, que saldra en HL
	ld c,00dh		;9dc7
baja_el_cuadro_4:
	push bc			;9dc9   ; guarda BC mientras llama a lee_de_la_vram y escribe_en_la_vram
	call lee_de_la_vram		;9dca   ; un byte de HL
	ex de,hl			;9dcd   ; HL pasa a DE: un byte de HL
	call escribe_en_la_vram		;9dce   ; A en HL
	ld bc,00040h		;9dd1   ; 64: para sumarlo
	add hl,bc			;9dd4   ; HL + 64: para sumarlo
	ex de,hl			;9dd5   ; HL pasa a DE, y al reves
	add hl,bc			;9dd6   ; HL + 64: para sumarlo
	pop bc			;9dd7   ; BC otra vez: sube una linea en la VRAM
	dec c			;9dd8
	jr nz,baja_el_cuadro_4		;9dd9   ; no: atras, a 0x9DC9: un byte de HL
	pop hl			;9ddb   ; HL, con lo que habia en DE
	call una_linea_arriba		;9ddc   ; sube una linea en la VRAM
	ex de,hl			;9ddf   ; HL pasa a DE: sube una linea en la VRAM
	pop hl			;9de0   ; HL otra vez: sube una linea en la VRAM
	call una_linea_arriba		;9de1   ; sube una linea en la VRAM
	pop bc			;9de4   ; BC otra vez, como en 0x9DC4
	djnz baja_el_cuadro_3		;9de5   ; repite desde 0x9DC4, 31 vueltas
	ret			;9de7   ; fin de baja_el_cuadro
sube_el_cuadro:		; Una linea
	di			;9de8   ; sin interrupciones mientras: 31 vueltas
	ld b,01fh		;9de9   ; 31 vueltas
sube_el_cuadro_1:
	push bc			;9deb   ; guarda BC mientras llama a lee_de_la_vram y escribe_en_la_vram
	push hl			;9dec   ; guarda HL mientras llama a lee_de_la_vram y escribe_en_la_vram
	push de			;9ded   ; guarda DE, que saldra en HL
	ld c,00dh		;9dee
sube_el_cuadro_2:
	push bc			;9df0   ; guarda BC mientras llama a lee_de_la_vram y escribe_en_la_vram
	call lee_de_la_vram		;9df1   ; un byte de HL
	ex de,hl			;9df4   ; HL pasa a DE: un byte de HL
	call escribe_en_la_vram		;9df5   ; A en HL
	ld bc,00040h		;9df8   ; 64: para sumarlo
	add hl,bc			;9dfb   ; HL + 64: para sumarlo
	ex de,hl			;9dfc   ; HL pasa a DE, y al reves
	add hl,bc			;9dfd   ; HL + 64: para sumarlo
	pop bc			;9dfe   ; BC otra vez: baja una linea en la VRAM
	dec c			;9dff
	jr nz,sube_el_cuadro_2		;9e00   ; no: atras, a 0x9DF0: un byte de HL
	pop hl			;9e02   ; HL, con lo que habia en DE
	call una_linea_abajo		;9e03   ; baja una linea en la VRAM
	ex de,hl			;9e06   ; HL pasa a DE: baja una linea en la VRAM
	pop hl			;9e07   ; HL otra vez: baja una linea en la VRAM
	call una_linea_abajo		;9e08   ; baja una linea en la VRAM
	pop bc			;9e0b   ; BC otra vez, como en 0x9DEB
	djnz sube_el_cuadro_1		;9e0c   ; repite desde 0x9DEB, 31 vueltas
	ret			;9e0e   ; fin de sube_el_cuadro
corre_el_cuadro:		; Dieciseis lineas
	ld a,010h		;9e0f
corre_el_cuadro_1:
	push af			;9e11   ; guarda A y banderas mientras llama a dos_lineas_del_cuadro y una_linea_arriba
	call dos_lineas_del_cuadro		;9e12   ; las de los dos lados
	ld hl,(0977fh)		;9e15   ; una linea del cuadro
	ld (09783h),hl		;9e18   ; guarda una linea del cuadro, guardada
	call una_linea_arriba		;9e1b   ; sube una linea en la VRAM
	ld (0977fh),hl		;9e1e   ; guarda una linea del cuadro
	ld hl,(09781h)		;9e21   ; la otra linea del cuadro
	ld (09785h),hl		;9e24   ; guarda la otra linea del cuadro, guardada
	call una_linea_abajo		;9e27   ; baja una linea en la VRAM
	ld (09781h),hl		;9e2a   ; guarda la otra linea del cuadro
	pop af			;9e2d   ; A y banderas otra vez, como en 0x9E11
	dec a			;9e2e
	jr nz,corre_el_cuadro_1		;9e2f   ; no: atras, a 0x9E11: las de los dos lados
	ret			;9e31   ; fin de corre_el_cuadro
dos_lineas_del_cuadro:		; Las de los dos lados
	ld hl,(0977fh)		;9e32   ; una linea del cuadro
	ld de,(09783h)		;9e35   ; una linea del cuadro, guardada
	call copia_una_linea		;9e39   ; trece casillas de VRAM a VRAM
	ld hl,(09781h)		;9e3c   ; la otra linea del cuadro
	ld de,(09785h)		;9e3f   ; la otra linea del cuadro, guardada
copia_una_linea:		; Trece casillas de VRAM a VRAM
	ld c,00dh		;9e43
copia_una_linea_1:
	push bc			;9e45   ; guarda BC mientras llama a lee_de_la_vram y escribe_en_la_vram
	call lee_de_la_vram		;9e46   ; un byte de HL
	ex de,hl			;9e49   ; HL pasa a DE: un byte de HL
	call escribe_en_la_vram		;9e4a   ; A en HL
	ld bc,00040h		;9e4d   ; 64: para sumarlo
	add hl,bc			;9e50   ; HL + 64: para sumarlo
	ex de,hl			;9e51   ; HL pasa a DE, y al reves
	add hl,bc			;9e52   ; HL + 64: para sumarlo
	pop bc			;9e53   ; BC otra vez, como en 0x9E45
	dec c			;9e54
	jr nz,copia_una_linea_1		;9e55   ; no: atras, a 0x9E45: un byte de HL
	ret			;9e57   ; fin de copia_una_linea
una_linea_arriba:		; Sube una linea en la VRAM
	push bc			;9e58   ; guarda BC: hace falta para otra cosa
	ld a,l			;9e59
	and 0c0h		;9e5a   ; A: solo los bits de 0xC0
	ld c,a			;9e5c
	ld a,l			;9e5d
	dec l			;9e5e
	ld a,l			;9e5f
	inc a			;9e60
	and 03fh		;9e61   ; A: solo los bits de 0x3F
	jr nz,una_linea_arriba_1		;9e63   ; no: adelante, a 0x9E6D
	ld a,c			;9e65
	or 03fh		;9e66   ; A, con los bits de 0x3F puestos
	ld l,a			;9e68
	ld a,h			;9e69
	add a,0f8h		;9e6a   ; A + 0xF8
	ld h,a			;9e6c
una_linea_arriba_1:
	pop bc			;9e6d   ; BC otra vez, como en 0x9E58
	ret			;9e6e   ; fin de una_linea_arriba
deja_la_opcion_elegida:		; Gira hasta que el cuadro ensenia lo que esta puesto
	ld a,(09776h)		;9e6f   ; si juegan dos
	and a			;9e72   ; es cero? (si juegan dos)
	jp nz,con_dos_jugadores		;9e73   ; no: primero uno y luego el otro
	ld a,(09777h)		;9e76   ; de que color juega el que va solo
	and a			;9e79   ; es cero? (de que color juega el que va solo)
	jr nz,hasta_la_palanca_1		;9e7a   ; no: adelante, a 0x9EC2: si el primero juega con palanca
	ld a,(09774h)		;9e7c   ; si el primero juega con palanca
	and a			;9e7f   ; es cero? (si el primero juega con palanca)
	jr nz,hasta_la_palanca		;9e80   ; no: la opcion 2
hasta_el_teclado:		; La opcion 1
	ld a,(0977bh)		;9e82   ; la opcion del primer cuadro
	cp 001h		;9e85   ; la opcion del primer cuadro: 1?
	ret z			;9e87   ; sale de hasta_el_teclado si es igual (la opcion del primer cuadro)
	call opcion_de_antes		;9e88   ; de 3 a 1, y otra vez 3
	ld (0977bh),a		;9e8b   ; guarda la opcion del primer cuadro
	call color_del_primer_cuadro		;9e8e   ; azul
	call gira_el_primer_cuadro		;9e91   ; quince pasos
	call textos_del_primero		;9e94   ; segun la opcion
	call colores_del_primero		;9e97   ; los del cuadro elegido, mas claros
	ld bc,09c40h		;9e9a
	call espera_corta		;9e9d   ; BC vueltas
	jr hasta_el_teclado		;9ea0   ; la opcion 1
hasta_la_palanca:		; La opcion 2
	ld a,(0977bh)		;9ea2   ; la opcion del primer cuadro
	cp 002h		;9ea5   ; la opcion del primer cuadro: 2?
	ret z			;9ea7   ; sale de hasta_la_palanca si es igual (la opcion del primer cuadro)
	call opcion_de_antes		;9ea8   ; de 3 a 1, y otra vez 3
	ld (0977bh),a		;9eab   ; guarda la opcion del primer cuadro
	call color_del_primer_cuadro		;9eae   ; azul
	call gira_el_primer_cuadro		;9eb1   ; quince pasos
	call textos_del_primero		;9eb4   ; segun la opcion
	call colores_del_primero		;9eb7   ; los del cuadro elegido, mas claros
	ld bc,09c40h		;9eba
	call espera_corta		;9ebd   ; BC vueltas
	jr hasta_la_palanca		;9ec0   ; la opcion 2
hasta_la_palanca_1:
	ld a,(09774h)		;9ec2   ; si el primero juega con palanca
	and a			;9ec5   ; es cero? (si el primero juega con palanca)
	jr nz,hasta_la_palanca_del_segundo		;9ec6   ; no: la opcion 2
hasta_el_teclado_del_segundo:		; La opcion 1
	ld a,(0977bh)		;9ec8   ; la opcion del primer cuadro
	cp 001h		;9ecb   ; la opcion del primer cuadro: 1?
	ret z			;9ecd   ; sale de hasta_el_teclado_del_segundo si es igual (la opcion del primer cuadro)
	call opcion_de_antes		;9ece   ; de 3 a 1, y otra vez 3
	ld (0977bh),a		;9ed1   ; guarda la opcion del primer cuadro
	call color_del_segundo_cuadro		;9ed4   ; rojo
	call gira_el_segundo_cuadro		;9ed7   ; quince pasos
	call textos_del_segundo		;9eda   ; segun la opcion
	call colores_del_segundo		;9edd   ; lo mismo con los rojos
	ld bc,09c40h		;9ee0
	call espera_corta		;9ee3   ; BC vueltas
	jr hasta_el_teclado_del_segundo		;9ee6   ; la opcion 1
hasta_la_palanca_del_segundo:		; La opcion 2
	ld a,(0977bh)		;9ee8   ; la opcion del primer cuadro
	cp 002h		;9eeb   ; la opcion del primer cuadro: 2?
	ret z			;9eed   ; sale de hasta_la_palanca_del_segundo si es igual (la opcion del primer cuadro)
	call opcion_de_antes		;9eee   ; de 3 a 1, y otra vez 3
	ld (0977bh),a		;9ef1   ; guarda la opcion del primer cuadro
	call color_del_segundo_cuadro		;9ef4   ; rojo
	call gira_el_segundo_cuadro		;9ef7   ; quince pasos
	call textos_del_segundo		;9efa   ; segun la opcion
	call colores_del_segundo		;9efd   ; lo mismo con los rojos
	ld bc,09c40h		;9f00
	call espera_corta		;9f03   ; BC vueltas
	jr hasta_la_palanca_del_segundo		;9f06   ; la opcion 2
con_dos_jugadores:		; Primero uno y luego el otro
	ld a,(09774h)		;9f08   ; si el primero juega con palanca
	and a			;9f0b   ; es cero? (si el primero juega con palanca)
	jr nz,con_dos_jugadores_2		;9f0c   ; no: adelante, a 0x9F2F: la opcion del primer cuadro
con_dos_jugadores_1:
	ld a,(0977bh)		;9f0e   ; la opcion del primer cuadro
	cp 001h		;9f11   ; la opcion del primer cuadro: 1?
	jr z,con_dos_jugadores_3		;9f13   ; si: adelante, a 0x9F50: si el segundo juega con palanca
	call opcion_de_antes		;9f15   ; de 3 a 1, y otra vez 3
	ld (0977bh),a		;9f18   ; guarda la opcion del primer cuadro
	call color_del_primer_cuadro		;9f1b   ; azul
	call gira_el_primer_cuadro		;9f1e   ; quince pasos
	call textos_del_primero		;9f21   ; segun la opcion
	call colores_del_primero		;9f24   ; los del cuadro elegido, mas claros
	ld bc,09c40h		;9f27
	call espera_corta		;9f2a   ; BC vueltas
	jr con_dos_jugadores_1		;9f2d   ; atras, a 0x9F0E: la opcion del primer cuadro
con_dos_jugadores_2:
	ld a,(0977bh)		;9f2f   ; la opcion del primer cuadro
	cp 002h		;9f32   ; la opcion del primer cuadro: 2?
	jr z,con_dos_jugadores_3		;9f34   ; si: adelante, a 0x9F50: si el segundo juega con palanca
	call opcion_de_antes		;9f36   ; de 3 a 1, y otra vez 3
	ld (0977bh),a		;9f39   ; guarda la opcion del primer cuadro
	call color_del_primer_cuadro		;9f3c   ; azul
	call gira_el_primer_cuadro		;9f3f   ; quince pasos
	call textos_del_primero		;9f42   ; segun la opcion
	call colores_del_primero		;9f45   ; los del cuadro elegido, mas claros
	ld bc,09c40h		;9f48
	call espera_corta		;9f4b   ; BC vueltas
	jr con_dos_jugadores_2		;9f4e   ; atras, a 0x9F2F: la opcion del primer cuadro
con_dos_jugadores_3:
	ld a,(09775h)		;9f50   ; si el segundo juega con palanca
	and a			;9f53   ; es cero? (si el segundo juega con palanca)
	jr nz,con_dos_jugadores_5		;9f54   ; no: adelante, a 0x9F76: la opcion del segundo cuadro
con_dos_jugadores_4:
	ld a,(0977ch)		;9f56   ; la opcion del segundo cuadro
	cp 001h		;9f59   ; la opcion del segundo cuadro: 1?
	ret z			;9f5b   ; sale de con_dos_jugadores si es igual (la opcion del segundo cuadro)
	call opcion_de_antes		;9f5c   ; de 3 a 1, y otra vez 3
	ld (0977ch),a		;9f5f   ; guarda la opcion del segundo cuadro
	call color_del_segundo_cuadro		;9f62   ; rojo
	call gira_el_segundo_cuadro		;9f65   ; quince pasos
	call textos_del_segundo		;9f68   ; segun la opcion
	call colores_del_segundo		;9f6b   ; lo mismo con los rojos
	ld bc,09c40h		;9f6e
	call espera_corta		;9f71   ; BC vueltas
	jr con_dos_jugadores_4		;9f74   ; atras, a 0x9F56: la opcion del segundo cuadro
con_dos_jugadores_5:
	ld a,(0977ch)		;9f76   ; la opcion del segundo cuadro
	cp 002h		;9f79   ; la opcion del segundo cuadro: 2?
	ret z			;9f7b   ; sale de con_dos_jugadores si es igual (la opcion del segundo cuadro)
	call opcion_de_antes		;9f7c   ; de 3 a 1, y otra vez 3
	ld (0977ch),a		;9f7f   ; guarda la opcion del segundo cuadro
	call color_del_segundo_cuadro		;9f82   ; rojo
	call gira_el_segundo_cuadro		;9f85   ; quince pasos
	call textos_del_segundo		;9f88   ; segun la opcion
	call colores_del_segundo		;9f8b   ; lo mismo con los rojos
	ld bc,09c40h		;9f8e
	call espera_corta		;9f91   ; BC vueltas
	jr con_dos_jugadores_5		;9f94   ; atras, a 0x9F76: la opcion del segundo cuadro
teclas_a_cambiar_del_primero:		; Su tabla
	ld hl,096d6h		;9f96   ; las teclas del primer jugador
	ld (0a197h),hl		;9f99   ; guarda donde se guarda la tecla
	jr pide_las_cinco_teclas		;9f9c   ; fuego, arriba, abajo, izquierda y derecha
teclas_a_cambiar_del_segundo:		; Su tabla
	ld hl,0976ah		;9f9e   ; las teclas del segundo jugador
	ld (0a197h),hl		;9fa1   ; guarda donde se guarda la tecla
	jr pide_las_cinco_teclas_1		;9fa4   ; adelante, a 0x9FCA: fuego, arriba, abajo, izquierda y derecha
espera_a_que_pulsen:		; Cualquier tecla
	call hay_una_tecla		;9fa6   ; las nueve filas
	jr z,espera_a_que_pulsen		;9fa9   ; si: cualquier tecla
	ret			;9fab   ; fin de espera_a_que_pulsen
espera_a_que_suelten:		; Todas
	call hay_una_tecla		;9fac   ; las nueve filas
	jr nz,espera_a_que_suelten		;9faf   ; no: todas
	ret			;9fb1   ; fin de espera_a_que_suelten
hay_una_tecla:		; Las nueve filas; con Z, ninguna
	ld c,000h		;9fb2   ; desde la fila 0
hay_una_tecla_1:
	in a,(0aah)		;9fb4   ; la fila del teclado
	and 0f0h		;9fb6   ; A: solo los bits de 0xF0
	add a,c			;9fb8   ; A + desde la fila 0
	out (0aah),a		;9fb9   ; la fila del teclado
	in a,(0a9h)		;9fbb   ; las teclas de la fila
	cp 0ffh		;9fbd   ; es 0xFF? (las teclas de la fila)
	ret nz			;9fbf   ; sale de hay_una_tecla si no es igual (las teclas de la fila)
	inc c			;9fc0   ; desde la fila 0 + 1
	ld a,009h		;9fc1   ; hasta la 8
	cp c			;9fc3   ; hasta la 8, contra desde la fila 0
	ret z			;9fc4   ; sale de hay_una_tecla si es igual (hasta la 8)
	jr hay_una_tecla_1		;9fc5   ; atras, a 0x9FB4: la fila del teclado
pide_las_cinco_teclas:		; Fuego, arriba, abajo, izquierda y derecha
	call olvida_las_usadas		;9fc7   ; quita la marca a las 72
pide_las_cinco_teclas_1:
	ld hl,00160h		;9fca
	ld de,0a07bh		;9fcd   ; fuego, arriba, abajo, izquierda y derecha
	call escribe_un_texto		;9fd0   ; hasta la letra con el bit 7
	call lee_una_tecla_nueva		;9fd3   ; que no este ya puesta
	ld a,(0a199h)		;9fd6   ; la tecla pulsada
	ld hl,00560h		;9fd9
	cp 024h		;9fdc   ; la tecla pulsada: 0x24?
	push af			;9fde   ; guarda A y banderas mientras llama a nombre_de_la_tecla
	call c,nombre_de_la_tecla		;9fdf   ; espacio, SHIFT, CTRL
	pop af			;9fe2   ; A y banderas otra vez: la de A, a doble altura
	jr c,pide_las_cinco_teclas_2		;9fe3   ; si: adelante, a 0x9FE8: hasta la letra con el bit 7
	call pinta_una_letra		;9fe5   ; la de A, a doble altura
pide_las_cinco_teclas_2:
	ld hl,00178h		;9fe8
	ld de,0a080h		;9feb
	call escribe_un_texto		;9fee   ; hasta la letra con el bit 7
	call lee_una_tecla_nueva		;9ff1   ; que no este ya puesta
	ld a,(0a199h)		;9ff4   ; la tecla pulsada
	ld hl,00578h		;9ff7
	cp 024h		;9ffa   ; la tecla pulsada: 0x24?
	push af			;9ffc   ; guarda A y banderas mientras llama a nombre_de_la_tecla
	call c,nombre_de_la_tecla		;9ffd   ; espacio, SHIFT, CTRL
	pop af			;a000   ; A y banderas otra vez: la de A, a doble altura
	jr c,pide_las_cinco_teclas_3		;a001   ; si: adelante, a 0xA006: hasta la letra con el bit 7
	call pinta_una_letra		;a003   ; la de A, a doble altura
pide_las_cinco_teclas_3:
	ld hl,00950h		;a006
	ld de,0a086h		;a009
	call escribe_un_texto		;a00c   ; hasta la letra con el bit 7
	call lee_una_tecla_nueva		;a00f   ; que no este ya puesta
	ld a,(0a199h)		;a012   ; la tecla pulsada
	ld hl,00d50h		;a015
	cp 024h		;a018   ; la tecla pulsada: 0x24?
	push af			;a01a   ; guarda A y banderas mientras llama a nombre_de_la_tecla
	call c,nombre_de_la_tecla		;a01b   ; espacio, SHIFT, CTRL
	pop af			;a01e   ; A y banderas otra vez: la de A, a doble altura
	jr c,pide_las_cinco_teclas_4		;a01f   ; si: adelante, a 0xA024: hasta la letra con el bit 7
	call pinta_una_letra		;a021   ; la de A, a doble altura
pide_las_cinco_teclas_4:
	ld hl,00968h		;a024
	ld de,0a08bh		;a027
	call escribe_un_texto		;a02a   ; hasta la letra con el bit 7
	call lee_una_tecla_nueva		;a02d   ; que no este ya puesta
	ld a,(0a199h)		;a030   ; la tecla pulsada
	ld hl,00d68h		;a033
	cp 024h		;a036   ; la tecla pulsada: 0x24?
	push af			;a038   ; guarda A y banderas mientras llama a nombre_de_la_tecla
	call c,nombre_de_la_tecla		;a039   ; espacio, SHIFT, CTRL
	pop af			;a03c   ; A y banderas otra vez: la de A, a doble altura
	jr c,pide_las_cinco_teclas_5		;a03d   ; si: adelante, a 0xA042: hasta la letra con el bit 7
	call pinta_una_letra		;a03f   ; la de A, a doble altura
pide_las_cinco_teclas_5:
	ld hl,01140h		;a042
	ld de,0a094h		;a045
	call escribe_un_texto		;a048   ; hasta la letra con el bit 7
	call lee_una_tecla_nueva		;a04b   ; que no este ya puesta
	ld a,(0a199h)		;a04e   ; la tecla pulsada
	ld hl,01540h		;a051
	cp 024h		;a054   ; la tecla pulsada: 0x24?
	push af			;a056   ; guarda A y banderas mientras llama a nombre_de_la_tecla
	call c,nombre_de_la_tecla		;a057   ; espacio, SHIFT, CTRL
	pop af			;a05a   ; A y banderas otra vez: la de A, a doble altura
	jr c,teclas_cambiadas		;a05b   ; si: espera y vuelve
	call pinta_una_letra		;a05d   ; la de A, a doble altura
teclas_cambiadas:		; Espera y vuelve
	call espera_a_que_suelten		;a060   ; todas
	call espera_a_que_pulsen		;a063   ; cualquier tecla
	jp borra_la_pantalla		;a066   ; puntos y colores
nombre_de_la_tecla:		; Espacio, SHIFT, CTRL...
	push hl			;a069   ; guarda HL: el bucle lo gasta
	dec a			;a06a   ; SHIFT es el 1: la cuenta queda en cero, da 256 vueltas y el nombre sale de donde no hay letras
	ld b,a			;a06b
	ld hl,0a0b5h		;a06c   ; espacio, SHIFT, CTRL y demas
busca_el_nombre:		; El que toca
	bit 7,(hl)		;a06f   ; bit 7 de lo que hay en HL?
	inc hl			;a071   ; HL al byte siguiente de espacio, SHIFT, CTRL y demas
	jr z,busca_el_nombre		;a072   ; si: el que toca
	djnz busca_el_nombre		;a074   ; repite desde 0xA06F, B vueltas
	ex de,hl			;a076   ; HL pasa a DE: espacio, SHIFT, CTRL y demas
	pop hl			;a077   ; HL otra vez, como en 0xA069
	jp escribe_un_texto		;a078   ; hasta la letra con el bit 7

; ----------------------------------------------------------------------
; DATOS textos_de_redefinir: Fuego, arriba, abajo, izquierda y derecha
;   0xa07b..0xa0b5  (58 bytes)
DATA_textos_de_redefinir:
	defb 046h,055h,045h,047h,0cfh,041h,052h,052h,049h,042h,0c1h,041h,042h,041h,04ah,0cfh	; a07b  FUEG.ARRIB.ABAJ.
	defb 049h,05ah,051h,055h,049h,045h,052h,044h,0c1h,044h,045h,052h,045h,043h,048h,0c1h	; a08b  IZQUIERD.DERECH.
	defb 045h,053h,050h,041h,043h,049h,0cfh,053h,02eh,053h,048h,049h,046h,0d4h,043h,02eh	; a09b  ESPACI.S.SHIF.C.
	defb 053h,048h,049h,046h,0d4h,045h,04eh,054h,045h,0d2h	; a0ab  SHIF.ENTE.

; ----------------------------------------------------------------------
; DATOS nombres_de_las_teclas: Espacio, SHIFT, CTRL y demas
;   0xa0b5..0xa103  (78 bytes)
DATA_nombres_de_las_teclas:
	defb 053h,048h,049h,046h,0d4h,043h,054h,052h,0cch,047h,052h,041h,050h,0c8h,043h,041h	; a0b5  SHIF.CTR.GRAP.CA
	defb 050h,0d3h,0a0h,046h,020h,0b1h,046h,020h,0b2h,046h,020h,0b3h,046h,020h,0b4h,046h	; a0c5  P..F .F .F .F .F
	defb 020h,0b5h,045h,053h,0c3h,054h,041h,0c2h,053h,054h,04fh,0d0h,042h,0d3h,053h,045h	; a0d5   .ES.TA.STO.B.SE
	defb 04ch,045h,043h,0d4h,045h,04eh,054h,045h,0d2h,045h,053h,050h,041h,043h,049h,0cfh	; a0e5  LEC.ENTE.ESPACI.
	defb 048h,04fh,04dh,0c5h,049h,04eh,0d3h,044h,045h,0cch,0a1h,0a2h,0a3h,0a4h	; a0f5  HOM.IN.DE.....

; ======================================================================
; CODIGO 0xa103..0xa14f  (76 bytes)
; ======================================================================


olvida_las_usadas:		; Quita la marca a las 72
	ld hl,0a14fh		;a103   ; 72 teclas
	ld b,048h		;a106   ; 72 vueltas
olvida_las_usadas_1:
	res 7,(hl)		;a108   ; el bit 7 marca las que ya estan cogidas
	inc hl			;a10a   ; HL al byte siguiente de 72 teclas
	djnz olvida_las_usadas_1		;a10b   ; repite desde 0xA108, 72 vueltas: el bit 7 marca las que ya estan cogidas
	ret			;a10d   ; fin de olvida_las_usadas
lee_una_tecla_nueva:		; Que no este ya puesta
	ld hl,(0a197h)		;a10e   ; donde se guarda la tecla
	call espera_a_que_suelten		;a111   ; todas
lee_una_tecla_nueva_1:
	ld de,0f000h		;a114
fila_del_teclado:		; Las nueve
	ld a,d			;a117
	out (0aah),a		;a118   ; la fila del teclado
	in a,(0a9h)		;a11a   ; las teclas de la fila
	ld b,008h		;a11c   ; 8 vueltas
fila_del_teclado_1:
	rrca			;a11e   ; A: gira a la derecha
	jr nc,tecla_encontrada		;a11f   ; no: fila y bit a la tabla
	inc e			;a121
	djnz fila_del_teclado_1		;a122   ; repite desde 0xA11E, 8 vueltas
	inc d			;a124
	ld a,d			;a125
	cp 0f9h		;a126   ; 0xF9?
	jr nz,fila_del_teclado		;a128   ; no: las nueve
	jr lee_una_tecla_nueva_1		;a12a   ; atras, a 0xA114: la fila del teclado
tecla_encontrada:		; Fila y bit a la tabla
	ld a,000h		;a12c   ; 0, para guardarloa donde apunta HL
	scf			;a12e   ; acarreo: tecla_encontrada dice que no
tecla_encontrada_1:
	rra			;a12f   ; 0, para guardarloa donde apunta HL: a la derecha: el bit 0 sale al acarreo
	djnz tecla_encontrada_1		;a130   ; repite desde 0xA12F, B vueltas
	ld (hl),d			;a132
	inc hl			;a133   ; HL al byte siguiente, que es el que toca
	ld (hl),a			;a134   ; lo guarda donde apunta HL
	inc hl			;a135   ; HL al byte siguiente, para la proxima
	push hl			;a136   ; guarda HL: hace falta para otra cosa (72 teclas)
	ld d,000h		;a137   ; D a cero: solo cuenta E
	ld hl,0a14fh		;a139   ; 72 teclas
	add hl,de			;a13c   ; 72 teclas + DE
	ld a,(hl)			;a13d   ; lee 72 teclas
	bit 7,a		;a13e   ; bit 7 de 72 teclas?
	jr z,apunta_la_tecla		;a140   ; no: Y la marca como usada
	pop hl			;a142   ; HL otra vez, como en 0xA136
	jr lee_una_tecla_nueva		;a143   ; que no este ya puesta
apunta_la_tecla:		; Y la marca como usada
	ld (0a199h),a		;a145   ; esa letra ya no se puede repetir
	set 7,(hl)		;a148   ; pone el bit 7 de 72 teclas
	pop hl			;a14a   ; saca HL, que se guardo antes de llegar aqui
	ld (0a197h),hl		;a14b   ; guarda donde se guarda la tecla
	ret			;a14e   ; fin de apunta_la_tecla

; ----------------------------------------------------------------------
; DATOS letras_del_teclado: 72 teclas; el bit 7, usada
;   0xa14f..0xa197  (72 bytes)
DATA_letras_del_teclado:
	defb 030h,031h,032h,033h,034h,035h,036h,037h,038h,039h,02dh,03dh,05ch,07bh,07dh,03bh	; a14f  0123456789-=\{};
	defb 03ah,020h,02ch,02eh,02fh,05eh,041h,042h,043h,044h,045h,046h,047h,048h,049h,04ah	; a15f  : ,./^ABCDEFGHIJ
	defb 04bh,04ch,04dh,04eh,04fh,050h,051h,052h,053h,054h,055h,056h,057h,058h,059h,05ah	; a16f  KLMNOPQRSTUVWXYZ
	defb 001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh,010h	; a17f  ................
	defb 011h,012h,013h,014h,015h,016h,017h,018h	; a18f  ........

; ----------------------------------------------------------------------
; DATOS tecla_que_se_pide: Donde va y cual es
;   0xa197..0xa19a  (3 bytes)
DATA_tecla_que_se_pide:
	defb 000h,000h,000h	; a197

; ----------------------------------------------------------------------
; DATOS colores_de_un_cuadro_azul: 13 por 4
;   0xa19a..0xa1ce  (52 bytes)
DATA_colores_de_un_cuadro_azul:
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,039h,039h	; a19a  ..............99
	defb 039h,039h,039h,039h,039h,039h,039h,039h,039h,005h,005h,029h,029h,029h,029h,029h	; a1aa  999999999..)))))
	defb 029h,029h,029h,029h,029h,029h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; a1ba  ))))))..........
	defb 005h,005h,005h,005h	; a1ca

; ----------------------------------------------------------------------
; DATOS colores_de_un_cuadro_rojo: 13 por 4
;   0xa1ce..0xa202  (52 bytes)
DATA_colores_de_un_cuadro_rojo:
	defb 006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,03ah,03ah	; a1ce  ..............::
	defb 03ah,03ah,03ah,03ah,03ah,03ah,03ah,03ah,03ah,006h,006h,01ah,01ah,01ah,01ah,01ah	; a1de  :::::::::.......
	defb 01ah,01ah,01ah,01ah,01ah,01ah,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h	; a1ee  ................
	defb 006h,006h,006h,006h	; a1fe

; ======================================================================
; CODIGO 0xa202..0xa319  (279 bytes)
; ======================================================================


colores_del_primero:		; Los del cuadro elegido, mas claros
	ld a,(09774h)		;a202   ; si el primero juega con palanca
	and a			;a205   ; es cero? (si el primero juega con palanca)
	ld a,(0977bh)		;a206   ; la opcion del primer cuadro
	jr nz,colores_del_primero_1		;a209   ; no: adelante, a 0xA226: claro u oscuro
	ld de,02050h		;a20b
	cp 003h		;a20e   ; la opcion del primer cuadro: 3?
	push af			;a210   ; guarda A y banderas mientras llama a color_segun_la_opcion
	call color_segun_la_opcion		;a211   ; claro u oscuro
	pop af			;a214   ; A y banderas otra vez: claro u oscuro
	ld de,02070h		;a215
	cp 002h		;a218   ; 2?
	push af			;a21a   ; guarda A y banderas mientras llama a color_segun_la_opcion
	call color_segun_la_opcion		;a21b   ; claro u oscuro
	pop af			;a21e   ; A y banderas otra vez, como en 0xA21A
	ld de,02850h		;a21f
	cp 001h		;a222   ; 1?
	jr color_segun_la_opcion		;a224   ; claro u oscuro
colores_del_primero_1:
	ld de,02050h		;a226
	cp 001h		;a229   ; la opcion del primer cuadro: 1?
	push af			;a22b   ; guarda A y banderas mientras llama a color_segun_la_opcion
	call color_segun_la_opcion		;a22c   ; claro u oscuro
	pop af			;a22f   ; A y banderas otra vez: claro u oscuro
	ld de,02070h		;a230
	cp 003h		;a233   ; 3?
	push af			;a235   ; guarda A y banderas mientras llama a color_segun_la_opcion
	call color_segun_la_opcion		;a236   ; claro u oscuro
	pop af			;a239   ; A y banderas otra vez: 13 por 4
	ld de,02850h		;a23a
	cp 002h		;a23d   ; 2?
color_segun_la_opcion:		; Claro u oscuro
	ld hl,0a19ah		;a23f   ; 13 por 4
	push af			;a242   ; guarda A y banderas mientras llama a cuadro_claro
	call z,cuadro_claro		;a243   ; con el brillo del Spectrum
	pop af			;a246   ; A y banderas otra vez: sin
	call nz,cuadro_oscuro		;a247   ; sin el
	ret			;a24a   ; fin de color_segun_la_opcion
colores_del_segundo:		; Lo mismo con los rojos
	ld a,(09776h)		;a24b   ; si juegan dos
	and a			;a24e   ; es cero? (si juegan dos)
	jr nz,colores_del_segundo_3		;a24f   ; no: adelante, a 0xA290: si el segundo juega con palanca
	ld a,(09774h)		;a251   ; si el primero juega con palanca
	and a			;a254   ; es cero? (si el primero juega con palanca)
	ld a,(0977bh)		;a255   ; la opcion del primer cuadro
	jr nz,colores_del_segundo_2		;a258   ; no: adelante, a 0xA275: claro u oscuro
colores_del_segundo_1:
	ld de,02450h		;a25a
	cp 003h		;a25d   ; la opcion del primer cuadro: 3?
	push af			;a25f   ; guarda A y banderas mientras llama a color_segun_la_opcion_roja
	call color_segun_la_opcion_roja		;a260   ; claro u oscuro
	pop af			;a263   ; A y banderas otra vez: claro u oscuro
	ld de,02470h		;a264
	cp 002h		;a267   ; 2?
	push af			;a269   ; guarda A y banderas mientras llama a color_segun_la_opcion_roja
	call color_segun_la_opcion_roja		;a26a   ; claro u oscuro
	pop af			;a26d   ; A y banderas otra vez, como en 0xA269
	ld de,02c50h		;a26e
	cp 001h		;a271   ; 1?
	jr color_segun_la_opcion_roja		;a273   ; claro u oscuro
colores_del_segundo_2:
	ld de,02450h		;a275
	cp 001h		;a278   ; la opcion del primer cuadro: 1?
	push af			;a27a   ; guarda A y banderas mientras llama a color_segun_la_opcion_roja
	call color_segun_la_opcion_roja		;a27b   ; claro u oscuro
	pop af			;a27e   ; A y banderas otra vez: claro u oscuro
	ld de,02470h		;a27f
	cp 003h		;a282   ; 3?
	push af			;a284   ; guarda A y banderas mientras llama a color_segun_la_opcion_roja
	call color_segun_la_opcion_roja		;a285   ; claro u oscuro
	pop af			;a288   ; A y banderas otra vez, como en 0xA284
	ld de,02c50h		;a289
	cp 002h		;a28c   ; 2?
	jr color_segun_la_opcion_roja		;a28e   ; claro u oscuro
colores_del_segundo_3:
	ld a,(09775h)		;a290   ; si el segundo juega con palanca
	and a			;a293   ; es cero? (si el segundo juega con palanca)
	ld a,(0977ch)		;a294   ; la opcion del segundo cuadro
	jr nz,colores_del_segundo_2		;a297   ; no: atras, a 0xA275: claro u oscuro
	jr colores_del_segundo_1		;a299   ; atras, a 0xA25A: claro u oscuro
color_segun_la_opcion_roja:		; Claro u oscuro
	ld hl,0a1ceh		;a29b   ; 13 por 4
	push af			;a29e   ; guarda A y banderas mientras llama a cuadro_claro
	call z,cuadro_claro		;a29f   ; con el brillo del Spectrum
	pop af			;a2a2   ; A y banderas otra vez: sin
	call nz,cuadro_oscuro		;a2a3   ; sin el
	ret			;a2a6   ; fin de color_segun_la_opcion_roja
cuadro_claro:		; Con el brillo del Spectrum
	ex de,hl			;a2a7   ; HL pasa a DE, y al reves
	ld b,004h		;a2a8   ; 4 vueltas
cuadro_claro_1:
	push bc			;a2aa   ; guarda BC mientras llama a una_linea_abajo
	push hl			;a2ab   ; guarda HL: hace falta para otra cosa
	ld c,00dh		;a2ac
cuadro_claro_2:
	push bc			;a2ae   ; guarda BC: hace falta para otra cosa (tinta y papel, con la tabla)
	push hl			;a2af   ; guarda HL: hace falta para otra cosa (tinta y papel, con la tabla)
	ld a,(de)			;a2b0   ; lee el byte que toca
	set 6,a		;a2b1   ; pone el bit 6 de A
	call 06a6ah		;a2b3   ; tinta y papel, con la tabla
	ld bc,00008h		;a2b6
	call 06a2ah		;a2b9   ; BC bytes de A en HL
	inc de			;a2bc   ; DE al byte siguiente, para la proxima
	pop hl			;a2bd   ; HL otra vez, como en 0xA2AF
	ld bc,00040h		;a2be   ; 64: para sumarlo
	add hl,bc			;a2c1   ; HL + 64: para sumarlo
	pop bc			;a2c2   ; BC otra vez: 8 vueltas
	dec c			;a2c3
	jr nz,cuadro_claro_2		;a2c4   ; no: atras, a 0xA2AE: tinta y papel, con la tabla
	pop hl			;a2c6   ; HL otra vez: 8 vueltas
	ld b,008h		;a2c7   ; 8 vueltas
cuadro_claro_3:
	call una_linea_abajo		;a2c9   ; baja una linea en la VRAM
	djnz cuadro_claro_3		;a2cc   ; repite desde 0xA2C9, 8 vueltas: baja una linea en la VRAM
	pop bc			;a2ce   ; BC otra vez, como en 0xA2AA
	djnz cuadro_claro_1		;a2cf   ; repite desde 0xA2AA, 4 vueltas
	ret			;a2d1   ; fin de cuadro_claro
cuadro_oscuro:		; Sin el
	ex de,hl			;a2d2   ; HL pasa a DE, y al reves
	ld b,004h		;a2d3   ; 4 vueltas
cuadro_oscuro_1:
	push bc			;a2d5   ; guarda BC mientras llama a una_linea_abajo
	push hl			;a2d6   ; guarda HL: hace falta para otra cosa (tinta y papel, con la tabla)
	ld c,00dh		;a2d7
cuadro_oscuro_2:
	push bc			;a2d9   ; guarda BC: hace falta para otra cosa (tinta y papel, con la tabla)
	push hl			;a2da   ; guarda HL: hace falta para otra cosa (tinta y papel, con la tabla)
	ld a,(de)			;a2db   ; lee el byte que toca: tinta y papel, con la tabla
	call 06a6ah		;a2dc   ; tinta y papel, con la tabla
	ld bc,00008h		;a2df
	call 06a2ah		;a2e2   ; BC bytes de A en HL
	inc de			;a2e5   ; DE al byte siguiente, para la proxima
	pop hl			;a2e6   ; HL otra vez, como en 0xA2DA
	ld bc,00040h		;a2e7   ; 64: para sumarlo
	add hl,bc			;a2ea   ; HL + 64: para sumarlo
	pop bc			;a2eb   ; BC otra vez: 8 vueltas
	dec c			;a2ec
	jr nz,cuadro_oscuro_2		;a2ed   ; no: atras, a 0xA2D9: tinta y papel, con la tabla
	pop hl			;a2ef   ; HL otra vez: 8 vueltas
	ld b,008h		;a2f0   ; 8 vueltas
cuadro_oscuro_3:
	call una_linea_abajo		;a2f2   ; baja una linea en la VRAM
	djnz cuadro_oscuro_3		;a2f5   ; repite desde 0xA2F2, 8 vueltas: baja una linea en la VRAM
	pop bc			;a2f7   ; BC otra vez, como en 0xA2D5
	djnz cuadro_oscuro_1		;a2f8   ; repite desde 0xA2D5, 4 vueltas
	ret			;a2fa   ; fin de cuadro_oscuro
colores_de_los_renglones:		; Uno por casilla de alto
	ld b,008h		;a2fb   ; 8 vueltas
	ld de,0a319h		;a2fd   ; ocho
	ld hl,03000h		;a300   ; los colores del ultimo tercio
colores_de_los_renglones_1:
	push bc			;a303   ; guarda BC mientras llama a llena_un_bloque
	push hl			;a304   ; guarda HL mientras llama a llena_un_bloque
	push de			;a305   ; guarda DE mientras llama a llena_un_bloque
	ld a,(de)			;a306   ; lee ocho
	ld b,001h		;a307
	ld c,020h		;a309
	call llena_un_bloque		;a30b   ; B filas de C casillas de la VRAM con A
	pop de			;a30e   ; DE otra vez, como en 0xA305
	inc de			;a30f   ; DE al byte siguiente, para la proxima
	pop hl			;a310   ; HL otra vez, como en 0xA304
	ld bc,00008h		;a311   ; 8: para sumarlo
	add hl,bc			;a314   ; HL + 8: para sumarlo
	pop bc			;a315   ; BC otra vez, como en 0xA303
	djnz colores_de_los_renglones_1		;a316   ; repite desde 0xA303, 8 vueltas
	ret			;a318   ; fin de colores_de_los_renglones

; ----------------------------------------------------------------------
; DATOS color_de_cada_renglon: Ocho
;   0xa319..0xa321  (8 bytes)
DATA_color_de_cada_renglon:
	defb 091h,081h,011h,091h,081h,011h,071h,051h	; a319  ......qQ

; ----------------------------------------------------------------------
; DATOS bordes_del_cuadro: Puntos
;   0xa321..0xa421  (256 bytes)
DATA_bordes_del_cuadro:
	defb 000h,000h,000h,000h,00fh,00fh,00fh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; a321  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00ch,008h,000h,000h,000h,000h,000h	; a331  ................
	defb 000h,000h,000h,000h,0ffh,0ffh,0ffh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a341  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; a351  ................
	defb 000h,000h,000h,000h,0e0h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a361  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a371  ................
	defb 000h,000h,000h,000h,000h,000h,00ch,01ch,03eh,07eh,07eh,01fh,003h,000h,000h,000h	; a381  ........>~~.....
	defb 000h,000h,000h,003h,01fh,07eh,07eh,03eh,01ch,00ch,000h,000h,000h,000h,000h,000h	; a391  .....~~>........
	defb 000h,000h,000h,000h,000h,000h,030h,038h,07ch,07eh,07eh,0f8h,0c0h,000h,000h,000h	; a3a1  ......08|~~.....
	defb 000h,000h,000h,0c0h,0f8h,07eh,07eh,07ch,038h,030h,000h,000h,000h,000h,000h,000h	; a3b1  .....~~|80......
	defb 000h,000h,0ffh,000h,000h,000h,000h,000h,0ffh,07fh,0feh,000h,000h,000h,0ffh,07fh	; a3c1  ................
	defb 0feh,000h,000h,000h,0ffh,060h,006h,000h,00fh,0f0h,0ffh,060h,006h,000h,00fh,0f0h	; a3d1  .....`.....`....
	defb 0ffh,060h,006h,000h,00fh,0f0h,0ffh,060h,006h,000h,00fh,0f0h,0ffh,060h,006h,000h	; a3e1  .`.....`.....`..
	defb 00fh,0f0h,0ffh,060h,006h,000h,00fh,0f0h,0ffh,060h,006h,000h,00fh,0f0h,0ffh,060h	; a3f1  ...`.....`.....`
	defb 006h,000h,00fh,0f0h,0ffh,060h,006h,000h,000h,000h,0ffh,060h,006h,000h,000h,000h	; a401  .....`.....`....
	defb 0ffh,07fh,0feh,000h,000h,000h,0ffh,07fh,0feh,000h,000h,000h,0ffh,000h,000h,000h	; a411  ................

; ======================================================================
; CODIGO 0xa421..0xa837  (1046 bytes)
; ======================================================================


prepara_la_voz:		; Borra la ficha de la voz A y le apunta la partitura DE
	push af			;a421   ; guarda A y banderas mientras llama a multiplica
	push hl			;a422   ; guarda HL mientras llama a multiplica
	push bc			;a423   ; guarda BC mientras llama a multiplica
	push de			;a424   ; guarda DE mientras llama a multiplica
	ld de,0002eh		;a425
	call multiplica		;a428   ; HL = A por DE
	ld de,0a922h		;a42b   ; las fichas de las tres voces
	add hl,de			;a42e   ; HL + las fichas de las tres voces
	push hl			;a42f   ; guarda HL: el bucle lo gasta
	xor a			;a430   ; A a cero, y sin acarreo
	ld b,02eh		;a431   ; 46 vueltas
prepara_la_voz_1:
	ld (hl),a			;a433   ; lo guarda donde apunta HL
	inc hl			;a434   ; HL al byte siguiente, para la proxima
	djnz prepara_la_voz_1		;a435   ; repite desde 0xA433, 46 vueltas
	pop hl			;a437   ; HL otra vez, como en 0xA42F
	pop de			;a438   ; DE otra vez, como en 0xA424
	ld (hl),e			;a439
	inc hl			;a43a   ; HL al byte siguiente, que es el que toca
	ld (hl),d			;a43b
	inc hl			;a43c   ; HL al byte siguiente, que es el que toca
	ld (hl),e			;a43d
	inc hl			;a43e   ; HL al byte siguiente, que es el que toca
	ld (hl),d			;a43f
	pop bc			;a440   ; BC otra vez, como en 0xA423
	pop hl			;a441   ; HL otra vez, como en 0xA422
	pop af			;a442   ; A y banderas otra vez, como en 0xA421
	ret			;a443   ; fin de prepara_la_voz
toca_la_musica:		; Las tres voces, la envolvente del ruido y al PSG
	push af			;a444   ; guarda A y banderas mientras llama a mezcla_del_canal y elemento_de_la_tabla
	ld b,003h		;a445
	xor a			;a447   ; A a cero, y sin acarreo
	ld ix,0a922h		;a448   ; las fichas de las tres voces
	ld de,0a917h		;a44c   ; la copia de los registros del PSG
	ld hl,0a91fh		;a44f   ; la copia de los volumenes
una_voz:		; Descuenta su nota y, si se acaba, lee la siguiente
	push af			;a452   ; guarda A y banderas mientras llama a mezcla_del_canal y elemento_de_la_tabla
	push hl			;a453   ; guarda HL mientras llama a mezcla_del_canal y elemento_de_la_tabla
	push de			;a454   ; guarda DE mientras llama a mezcla_del_canal y elemento_de_la_tabla
	push bc			;a455   ; guarda BC mientras llama a mezcla_del_canal y elemento_de_la_tabla
	ld (0a915h),a		;a456   ; guarda la voz que toca
	ld a,(ix+004h)		;a459   ; lo que queda de la nota
	or (ix+005h)		;a45c   ; lo que queda, byte alto
	jp nz,sigue_la_nota		;a45f   ; no: un cuadro menos de esta nota
	xor a			;a462   ; A a cero, para pone los bits de esta voz en el registro 7
	call mezcla_del_canal		;a463   ; pone los bits de esta voz en el registro 7
	ld c,(ix+002h)		;a466   ; por donde va la partitura
	ld b,(ix+003h)		;a469   ; por donde va, byte alto
	ld a,b			;a46c   ; BC es cero? (por donde va, byte alto)
	or c			;a46d   ; cero si los dos bytes de BC lo son
	jp z,saca_la_voz		;a46e   ; si: volumen y periodo de esta voz, a la copia de los registros
lee_la_partitura:		; Una nota, o una orden si el byte pasa de 0x7F
	ld a,(bc)			;a471
	cp 080h		;a472   ; 0x80?
	jp c,es_una_nota		;a474   ; si: saca su periodo de la tabla, con el transporte de la voz
	sub 080h		;a477   ; A - 0x80
	ld hl,0a8f7h		;a479   ; la rutina de cada orden, de 0x80 a 0x8E
	call elemento_de_la_tabla		;a47c   ; HL, la palabra A de la tabla HL
	jp (hl)			;a47f   ; salta a donde diga HL
es_una_nota:		; Saca su periodo de la tabla, con el transporte de la voz
	push af			;a480   ; guarda A y banderas mientras llama a transporte_de_la_voz
	call transporte_de_la_voz		;a481   ; HL, donde se guarda
	pop af			;a484   ; A y banderas otra vez: el periodo del chip para cada nota, 96
	add a,(hl)			;a485
	ld hl,0a837h		;a486   ; el periodo del chip para cada nota, 96
	call elemento_de_la_tabla		;a489   ; HL, la palabra A de la tabla HL
	ld (ix+00ah),l		;a48c   ; guarda el periodo
	ld (ix+00bh),h		;a48f   ; guarda el periodo, byte alto
	inc bc			;a492   ; BC, uno mas
empieza_la_nota:		; Enciende el canal y arranca las envolventes
	ld a,(ix+008h)		;a493   ; si hay tono o ruido
	call mezcla_del_canal		;a496   ; pone los bits de esta voz en el registro 7
	call arranca_el_volumen		;a499   ; carga las dos partes de la envolvente de volumen
	ld (ix+02ah),000h		;a49c   ; lo que suma la envolvente al volumen, a cero
	call arranca_el_tono		;a4a0   ; carga las tres partes de la envolvente de tono
	ld (ix+02bh),000h		;a4a3   ; lo que suma la envolvente al periodo, a cero
	ld (ix+02ch),000h		;a4a7   ; lo que suma al periodo, byte alto, a cero
deja_la_partitura:		; Guarda por donde va y pone la duracion
	ld (ix+002h),c		;a4ab   ; guarda por donde va la partitura
	ld (ix+003h),b		;a4ae   ; guarda por donde va, byte alto
	ld l,(ix+006h)		;a4b1   ; la duracion de las notas
	ld h,(ix+007h)		;a4b4   ; la duracion, byte alto
	ld (ix+004h),l		;a4b7   ; guarda lo que queda de la nota
	ld (ix+005h),h		;a4ba   ; guarda lo que queda, byte alto
sigue_la_nota:		; Un cuadro menos de esta nota
	ld l,(ix+004h)		;a4bd   ; lo que queda de la nota
	ld h,(ix+005h)		;a4c0   ; lo que queda, byte alto
	dec hl			;a4c3   ; HL, al byte de antes
	ld (ix+004h),l		;a4c4   ; guarda lo que queda de la nota
	ld (ix+005h),h		;a4c7   ; guarda lo que queda, byte alto
	push ix		;a4ca   ; IX pasa a IY
	pop iy		;a4cc   ; y ya esta en IY
	ld d,002h		;a4ce
	ld c,000h		;a4d0
paso_de_volumen:		; Una de las dos partes de la envolvente de volumen
	ld a,(iy+00ch)		;a4d2   ; espera del volumen
	or a			;a4d5   ; espera del volumen: es cero?
	jr z,paso_de_volumen_1		;a4d6   ; si: adelante, a 0xA4DF: escalones de volumen que quedan
	dec a			;a4d8   ; espera del volumen - 1
	ld (iy+00ch),a		;a4d9   ; guarda espera del volumen
	inc c			;a4dc
	jr paso_de_volumen_3		;a4dd   ; adelante, a 0xA500: mira el bit 0: que envolventes dan vueltas
paso_de_volumen_1:
	ld a,(iy+00eh)		;a4df   ; escalones de volumen que quedan
	or a			;a4e2   ; escalones de volumen que quedan: es cero?
	jr z,paso_de_volumen_2		;a4e3   ; si: adelante, a 0xA4FB
	dec a			;a4e5   ; escalones de volumen que quedan - 1
	ld (iy+00eh),a		;a4e6   ; guarda escalones de volumen que quedan
	ld a,(ix+02ah)		;a4e9   ; lo que suma la envolvente al volumen
	add a,(iy+01bh)		;a4ec   ; lo que suma cada escalon de volumen
	ld (ix+02ah),a		;a4ef   ; guarda lo que suma la envolvente al volumen
	ld a,(iy+020h)		;a4f2   ; cuadros por escalon de volumen
	ld (iy+00ch),a		;a4f5   ; guarda espera del volumen
	inc c			;a4f8
	jr paso_de_volumen_3		;a4f9   ; adelante, a 0xA500: mira el bit 0: que envolventes dan vueltas
paso_de_volumen_2:
	inc iy		;a4fb   ; IY al byte siguiente
	dec d			;a4fd
	jr nz,paso_de_volumen		;a4fe   ; no: una de las dos partes de la envolvente de volumen
paso_de_volumen_3:
	ld a,c			;a500
	or a			;a501   ; A es cero?
	jr nz,paso_de_volumen_4		;a502   ; no: adelante, a 0xA50B: espera del tono
	bit 0,(ix+02dh)		;a504   ; mira el bit 0: que envolventes dan vueltas
	call nz,arranca_el_volumen		;a508   ; carga las dos partes de la envolvente de volumen
paso_de_volumen_4:
	push ix		;a50b   ; IX pasa a IY
	pop iy		;a50d   ; y ya esta en IY
	ld d,003h		;a50f
	ld c,000h		;a511
paso_de_tono:		; Una de las tres partes de la envolvente de tono
	ld a,(iy+010h)		;a513   ; espera del tono
	or a			;a516   ; espera del tono: es cero?
	jr z,paso_de_tono_1		;a517   ; si: adelante, a 0xA520: escalones de tono que quedan
	dec a			;a519   ; espera del tono - 1
	ld (iy+010h),a		;a51a   ; guarda espera del tono
	inc c			;a51d
	jr paso_de_tono_5		;a51e   ; adelante, a 0xA56B: mira el bit 1: que envolventes dan vueltas
paso_de_tono_1:
	ld a,(iy+013h)		;a520   ; escalones de tono que quedan
	or a			;a523   ; escalones de tono que quedan: es cero?
	jr z,paso_de_tono_4		;a524   ; si: adelante, a 0xA566
	dec a			;a526   ; escalones de tono que quedan - 1
	ld (iy+013h),a		;a527   ; guarda escalones de tono que quedan
	ld a,(iy+01dh)		;a52a   ; lo que suma cada escalon de tono
	or a			;a52d   ; lo que suma cada escalon de tono: es cero?
	jp p,paso_de_tono_2		;a52e   ; el escalon sube el tono: lo suma tal cual
	ld a,(iy+01dh)		;a531   ; lo que suma cada escalon de tono
	cpl			;a534
	inc a			;a535   ; lo que suma cada escalon de tono + 1
	ld e,a			;a536   ; lo que suma cada escalon de tono, a E
	ld a,(ix+02bh)		;a537   ; lo que suma la envolvente al periodo
	sub e			;a53a   ; lo que suma la envolvente al periodo - lo que suma cada escalon de tono
	ld (ix+02bh),a		;a53b   ; guarda lo que suma la envolvente al periodo
	ld a,(ix+02ch)		;a53e   ; lo que suma al periodo, byte alto
	sbc a,000h		;a541   ; lo que suma al periodo, byte alto - 0, con el acarreo
	and 00fh		;a543   ; lo que suma al periodo, byte alto: solo los bits de 0x0F
	ld (ix+02ch),a		;a545   ; guarda lo que suma al periodo, byte alto
	jr paso_de_tono_3		;a548   ; adelante, a 0xA55D: cuadros por escalon de tono
paso_de_tono_2:
	ld a,(ix+02bh)		;a54a   ; lo que suma la envolvente al periodo
	add a,(iy+01dh)		;a54d   ; lo que suma cada escalon de tono
	ld (ix+02bh),a		;a550   ; guarda lo que suma la envolvente al periodo
	ld a,(ix+02ch)		;a553   ; lo que suma al periodo, byte alto
	adc a,000h		;a556   ; lo que suma al periodo, byte alto + 0, con el acarreo
	and 00fh		;a558   ; lo que suma al periodo, byte alto: solo los bits de 0x0F
	ld (ix+02ch),a		;a55a   ; guarda lo que suma al periodo, byte alto
paso_de_tono_3:
	ld a,(iy+022h)		;a55d   ; cuadros por escalon de tono
	ld (iy+010h),a		;a560   ; guarda espera del tono
	inc c			;a563
	jr paso_de_tono_5		;a564   ; adelante, a 0xA56B: mira el bit 1: que envolventes dan vueltas
paso_de_tono_4:
	inc iy		;a566   ; IY al byte siguiente
	dec d			;a568
	jr nz,paso_de_tono		;a569   ; no: una de las tres partes de la envolvente de tono
paso_de_tono_5:
	ld a,c			;a56b
	or a			;a56c   ; A es cero?
	jr nz,saca_la_voz		;a56d   ; no: volumen y periodo de esta voz, a la copia de los registros
	bit 1,(ix+02dh)		;a56f   ; mira el bit 1: que envolventes dan vueltas
	call nz,arranca_el_tono		;a573   ; carga las tres partes de la envolvente de tono
saca_la_voz:		; Volumen y periodo de esta voz, a la copia de los registros
	pop bc			;a576   ; BC otra vez: el volumen
	pop de			;a577   ; DE otra vez: el volumen
	pop hl			;a578   ; HL otra vez: el volumen
	ld a,(ix+009h)		;a579   ; el volumen
	add a,(ix+02ah)		;a57c   ; lo que suma la envolvente al volumen
	and 00fh		;a57f   ; el volumen: solo los bits de 0x0F
	ld (hl),a			;a581   ; lo guarda donde apunta HL: lo que suma la envolvente al volumen
	ld a,(ix+00ah)		;a582   ; el periodo
	add a,(ix+02bh)		;a585   ; lo que suma la envolvente al periodo
	ld (de),a			;a588   ; lo guarda donde apunta DE: lo que suma la envolvente al periodo
	inc de			;a589   ; DE al byte siguiente, que es el que toca
	ld a,(ix+00bh)		;a58a   ; el periodo, byte alto
	adc a,(ix+02ch)		;a58d   ; lo que suma al periodo, byte alto
	ld (de),a			;a590   ; lo guarda donde apunta DE: lo que suma al periodo, byte alto
	inc de			;a591   ; DE al byte siguiente, para la proxima
	push de			;a592   ; guarda DE: hace falta para otra cosa
	ld de,0002eh		;a593   ; 46: para sumarlo
	add ix,de		;a596   ; IX, 46 mas: a lo que sigue
	pop de			;a598   ; DE otra vez, como en 0xA592
	pop af			;a599   ; A y banderas otra vez, como en 0xA452
	inc a			;a59a
	inc hl			;a59b   ; HL al byte siguiente, para la proxima
	dec b			;a59c
	jp nz,una_voz		;a59d   ; no: descuenta su nota y, si se acaba, lee la siguiente
	ld iy,0a9ach		;a5a0   ; la envolvente del ruido
	ld d,002h		;a5a4
	ld c,000h		;a5a6
envolvente_del_ruido:		; Mueve el periodo del ruido
	ld a,(iy+000h)		;a5a8   ; espera del ruido
	or a			;a5ab   ; espera del ruido: es cero?
	jr z,envolvente_del_ruido_1		;a5ac   ; si: adelante, a 0xA5B5: escalones del ruido que quedan
	dec a			;a5ae   ; espera del ruido - 1
	ld (iy+000h),a		;a5af   ; guarda espera del ruido
	inc c			;a5b2
	jr envolvente_del_ruido_3		;a5b3   ; adelante, a 0xA5D6: que envolventes dan vueltas
envolvente_del_ruido_1:
	ld a,(iy+002h)		;a5b5   ; escalones del ruido que quedan
	or a			;a5b8   ; escalones del ruido que quedan: es cero?
	jr z,envolvente_del_ruido_2		;a5b9   ; si: adelante, a 0xA5D1
	dec a			;a5bb   ; escalones del ruido que quedan - 1
	ld (iy+002h),a		;a5bc   ; guarda escalones del ruido que quedan
	ld a,(0a9b8h)		;a5bf   ; lo que suma la envolvente del ruido
	add a,(iy+006h)		;a5c2   ; lo que suma cada escalon de ruido
	ld (0a9b8h),a		;a5c5   ; guarda lo que suma la envolvente del ruido
	ld a,(iy+008h)		;a5c8   ; cuadros por escalon de ruido
	ld (iy+000h),a		;a5cb   ; guarda espera del ruido
	inc c			;a5ce
	jr envolvente_del_ruido_3		;a5cf   ; adelante, a 0xA5D6: que envolventes dan vueltas
envolvente_del_ruido_2:
	inc iy		;a5d1   ; IY al byte siguiente
	dec d			;a5d3
	jr nz,envolvente_del_ruido		;a5d4   ; no: mueve el periodo del ruido
envolvente_del_ruido_3:
	ld a,c			;a5d6
	or a			;a5d7   ; A es cero?
	jr nz,envolvente_del_ruido_4		;a5d8   ; no: adelante, a 0xA5E2: el periodo del ruido
	ld a,(0a9b6h)		;a5da   ; que envolventes dan vueltas
	bit 2,a		;a5dd   ; bit 2 de que envolventes dan vueltas?
	call nz,arranca_el_ruido		;a5df   ; carga las dos partes de la envolvente del ruido
envolvente_del_ruido_4:
	ld a,(0a9b7h)		;a5e2   ; el periodo del ruido
	ld e,a			;a5e5   ; el periodo del ruido, a E
	ld a,(0a9b8h)		;a5e6   ; lo que suma la envolvente del ruido
	add a,e			;a5e9   ; lo que suma la envolvente del ruido + el periodo del ruido
	ld (0a91dh),a		;a5ea   ; guarda la copia del periodo del ruido
	call manda_al_psg		;a5ed   ; los once primeros registros, de la copia al PSG
	pop af			;a5f0   ; A y banderas otra vez, como en 0xA444
	ret			;a5f1   ; fin de envolvente_del_ruido
arranca_el_volumen:		; Carga las dos partes de la envolvente de volumen
	push ix		;a5f2   ; guarda IX: hace falta para otra cosa (cuadros por escalon de volumen)
	ld d,002h		;a5f4
arranca_el_volumen_1:
	ld a,(ix+020h)		;a5f6   ; cuadros por escalon de volumen
	ld (ix+00ch),a		;a5f9   ; guarda espera del volumen
	ld a,(ix+016h)		;a5fc   ; cuantos escalones de volumen
	ld (ix+00eh),a		;a5ff   ; guarda escalones de volumen que quedan
	inc ix		;a602   ; IX al byte siguiente
	dec d			;a604
	jr nz,arranca_el_volumen_1		;a605   ; no: atras, a 0xA5F6: cuadros por escalon de volumen
	pop ix		;a607   ; IX otra vez, como en 0xA5F2
	ret			;a609   ; fin de arranca_el_volumen
arranca_el_tono:		; Carga las tres partes de la envolvente de tono
	ld d,003h		;a60a
	push ix		;a60c   ; guarda IX: hace falta para otra cosa (cuadros por escalon de tono)
arranca_el_tono_1:
	ld a,(ix+022h)		;a60e   ; cuadros por escalon de tono
	ld (ix+010h),a		;a611   ; guarda espera del tono
	ld a,(ix+018h)		;a614   ; cuantos escalones de tono
	ld (ix+013h),a		;a617   ; guarda escalones de tono que quedan
	inc ix		;a61a   ; IX al byte siguiente
	dec d			;a61c
	jr nz,arranca_el_tono_1		;a61d   ; no: atras, a 0xA60E: cuadros por escalon de tono
	pop ix		;a61f   ; IX otra vez, como en 0xA60C
	ret			;a621   ; fin de arranca_el_tono
arranca_el_ruido:		; Carga las dos partes de la envolvente del ruido
	ld d,002h		;a622
	push iy		;a624   ; guarda IY: hace falta para otra cosa (la envolvente del ruido)
	ld iy,0a9ach		;a626   ; la envolvente del ruido
arranca_el_ruido_1:
	ld a,(iy+008h)		;a62a   ; cuadros por escalon de ruido
	ld (iy+000h),a		;a62d   ; guarda espera del ruido
	ld a,(iy+004h)		;a630   ; cuantos escalones de ruido
	ld (iy+002h),a		;a633   ; guarda escalones del ruido que quedan
	inc iy		;a636   ; IY al byte siguiente
	dec d			;a638
	jr nz,arranca_el_ruido_1		;a639   ; no: atras, a 0xA62A: cuadros por escalon de ruido
	pop iy		;a63b   ; IY otra vez, como en 0xA624
	ret			;a63d   ; fin de arranca_el_ruido
orden_volumen:		; El byte que sigue es el volumen
	inc bc			;a63e   ; BC, uno mas
	ld a,(bc)			;a63f
	ld (ix+009h),a		;a640   ; guarda el volumen
	inc bc			;a643   ; BC, uno mas
	jp lee_la_partitura		;a644   ; una nota, o una orden si el byte pasa de 0x7F
orden_duracion:		; El byte que sigue es la duracion, por el tempo
	inc bc			;a647   ; BC, uno mas
	ld a,(bc)			;a648
	ld de,(0a916h)		;a649   ; el tempo
	ld d,000h		;a64d
	call multiplica		;a64f   ; HL = A por DE
	ld (ix+006h),l		;a652   ; guarda la duracion de las notas
	ld (ix+007h),h		;a655   ; guarda la duracion, byte alto
	inc bc			;a658   ; BC, uno mas
	jp lee_la_partitura		;a659   ; una nota, o una orden si el byte pasa de 0x7F
orden_mezcla:		; Tono, ruido o los dos
	inc bc			;a65c   ; BC, uno mas
	ld a,(bc)			;a65d
	and 009h		;a65e   ; A: solo los bits de 9
	ld (ix+008h),a		;a660   ; guarda si hay tono o ruido
	inc bc			;a663   ; BC, uno mas
	jp lee_la_partitura		;a664   ; una nota, o una orden si el byte pasa de 0x7F
orden_fin:		; Calla la voz
	push ix		;a667   ; IX pasa a HL
	pop hl			;a669   ; y ya esta en HL
	xor a			;a66a   ; A a cero, y sin acarreo
	ld b,02eh		;a66b   ; 46 vueltas
orden_fin_1:
	ld (hl),a			;a66d   ; lo guarda donde apunta HL
	inc hl			;a66e   ; HL al byte siguiente, para la proxima
	djnz orden_fin_1		;a66f   ; repite desde 0xA66D, 46 vueltas: la voz que toca
	ld a,(0a915h)		;a671   ; la voz que toca
	ld hl,0a9b9h		;a674   ; la voz que lleva el ruido
	xor (hl)			;a677   ; la voz que toca, comparado, bit a bit, con la voz que lleva el ruido
	jp nz,saca_la_voz		;a678   ; no: volumen y periodo de esta voz, a la copia de los registros
	ld hl,0a9ach		;a67b   ; la envolvente del ruido
	ld de,0a9adh		;a67e
	ld bc,0000ah		;a681   ; 10 bytes
	ld (hl),a			;a684   ; lo guarda en la envolvente del ruido
	ldir		;a685   ; copia la envolvente del ruido
	inc de			;a687   ; DE al byte siguiente, que es el que toca
	ld (de),a			;a688   ; lo guarda donde apunta DE
	jp saca_la_voz		;a689   ; volumen y periodo de esta voz, a la copia de los registros
orden_tempo:		; Saca el tempo de una division
	inc bc			;a68c   ; BC, uno mas
	ld a,(bc)			;a68d
	push bc			;a68e   ; guarda BC mientras llama a multiplica y divide
	ld de,00010h		;a68f
	call multiplica		;a692   ; HL = A por DE
	ld bc,00bb8h		;a695
	push hl			;a698   ; HL pasa a DE
	pop de			;a699   ; y ya esta en DE
	call divide		;a69a   ; BC entre DE
	ld a,c			;a69d
	ld (0a916h),a		;a69e   ; guarda el tempo
	pop bc			;a6a1   ; BC otra vez, como en 0xA68E
	inc bc			;a6a2   ; BC, uno mas
	jp lee_la_partitura		;a6a3   ; una nota, o una orden si el byte pasa de 0x7F
orden_ruido:		; Fija el periodo del ruido
	inc bc			;a6a6   ; BC, uno mas
	ld a,(bc)			;a6a7
	push af			;a6a8   ; guarda A y banderas mientras llama a arranca_el_ruido
	and 01fh		;a6a9   ; A: solo los bits de 0x1F
	ld (0a9b7h),a		;a6ab   ; guarda el periodo del ruido
	call arranca_el_ruido		;a6ae   ; carga las dos partes de la envolvente del ruido
	pop af			;a6b1   ; A y banderas otra vez: salta
	inc bc			;a6b2   ; BC, uno mas
	or a			;a6b3   ; sin acarreo
	jp m,lee_la_partitura		;a6b4   ; salta: una nota, o una orden si el byte pasa de 0x7F
	jp empieza_la_nota		;a6b7   ; enciende el canal y arranca las envolventes
orden_silencio:		; Espera sin tocar
	inc bc			;a6ba   ; BC, uno mas
	jp deja_la_partitura		;a6bb   ; guarda por donde va y pone la duracion
orden_desde_el_principio:		; Vuelve al comienzo de la partitura
	ld c,(ix+000h)		;a6be   ; el principio de la partitura
	ld b,(ix+001h)		;a6c1   ; el principio, byte alto
	ld (ix+002h),c		;a6c4   ; guarda por donde va la partitura
	ld (ix+003h),b		;a6c7   ; guarda por donde va, byte alto
	jp lee_la_partitura		;a6ca   ; una nota, o una orden si el byte pasa de 0x7F
orden_ligadura:		; Suma varias duraciones
	inc bc			;a6cd   ; BC, uno mas
	ld a,(bc)			;a6ce
	inc bc			;a6cf   ; BC, uno mas
	ld de,00000h		;a6d0
orden_ligadura_1:
	push af			;a6d3   ; guarda A y banderas mientras llama a multiplica
	ld a,(bc)			;a6d4
	push de			;a6d5   ; guarda DE mientras llama a multiplica
	ld de,(0a916h)		;a6d6   ; el tempo
	ld d,000h		;a6da
	call multiplica		;a6dc   ; HL = A por DE
	pop de			;a6df   ; DE otra vez, como en 0xA6D5
	add hl,de			;a6e0   ; HL + DE
	ex de,hl			;a6e1   ; HL pasa a DE, y al reves
	inc bc			;a6e2   ; BC, uno mas
	pop af			;a6e3   ; A y banderas otra vez: la duracion de las notas
	dec a			;a6e4
	jr nz,orden_ligadura_1		;a6e5   ; no: atras, a 0xA6D3: el tempo
	ld (ix+006h),l		;a6e7   ; guarda la duracion de las notas
	ld (ix+007h),h		;a6ea   ; guarda la duracion, byte alto
	jp lee_la_partitura		;a6ed   ; una nota, o una orden si el byte pasa de 0x7F
orden_dan_vueltas:		; Marca que envolventes se repiten
	inc bc			;a6f0   ; BC, uno mas
	ld a,(bc)			;a6f1
	ld e,a			;a6f2
	or (ix+02dh)		;a6f3   ; que envolventes dan vueltas
	ld (ix+02dh),a		;a6f6   ; guarda que envolventes dan vueltas
	ld a,(0a9b6h)		;a6f9   ; que envolventes dan vueltas
	or e			;a6fc   ; que envolventes dan vueltas, junto con E
	ld (0a9b6h),a		;a6fd   ; guarda que envolventes dan vueltas
	inc bc			;a700   ; BC, uno mas
	jp lee_la_partitura		;a701   ; una nota, o una orden si el byte pasa de 0x7F
orden_instrumento:		; Copia 15 bytes de la tabla de instrumentos
	inc bc			;a704   ; BC, uno mas
	res 0,(ix+02dh)		;a705   ; quita el bit 0: que envolventes dan vueltas
	res 1,(ix+02dh)		;a709   ; quita el bit 1: que envolventes dan vueltas
	ld a,(bc)			;a70d
	ld de,0000fh		;a70e
	call multiplica		;a711   ; HL = A por DE
	ld de,0a9c3h		;a714   ; los instrumentos
	add hl,de			;a717   ; HL + los instrumentos
	push ix		;a718   ; guarda IX: hace falta para otra cosa (cuantos escalones de volumen)
	ld d,00fh		;a71a
orden_instrumento_1:
	ld a,(hl)			;a71c   ; lee el byte que toca: cuantos escalones de volumen
	ld (ix+016h),a		;a71d   ; guarda cuantos escalones de volumen
	inc hl			;a720   ; HL al byte siguiente, para la proxima
	inc ix		;a721   ; IX al byte siguiente: espera del volumen, a cero
	dec d			;a723
	jp nz,orden_instrumento_1		;a724   ; no: atras, a 0xA71C: cuantos escalones de volumen
	pop ix		;a727   ; IX otra vez: espera del volumen, a cero
	inc bc			;a729   ; BC, uno mas
	ld (ix+00ch),000h		;a72a   ; espera del volumen, a cero
	ld (ix+00dh),000h		;a72e   ; espera del volumen, parte 2, a cero
	ld (ix+010h),000h		;a732   ; espera del tono, a cero
	ld (ix+011h),000h		;a736   ; espera del tono, parte 2, a cero
	ld (ix+012h),000h		;a73a   ; espera del tono, parte 3, a cero
	ld (ix+02ah),000h		;a73e   ; lo que suma la envolvente al volumen, a cero
	ld (ix+02bh),000h		;a742   ; lo que suma la envolvente al periodo, a cero
	ld (ix+02ch),000h		;a746   ; lo que suma al periodo, byte alto, a cero
	jp lee_la_partitura		;a74a   ; una nota, o una orden si el byte pasa de 0x7F
orden_instrumento_de_ruido:		; Copia 6 bytes de la tabla del ruido
	inc bc			;a74d   ; BC, uno mas
	ld a,(0a9b6h)		;a74e   ; que envolventes dan vueltas
	res 2,a		;a751   ; quita el bit 2 de que envolventes dan vueltas
	ld (0a9b6h),a		;a753   ; guarda que envolventes dan vueltas
	ld a,(bc)			;a756
	ld de,00006h		;a757
	call multiplica		;a75a   ; HL = A por DE
	ld de,0aa0eh		;a75d   ; el silbato cuando se para el juego, voz A
	add hl,de			;a760   ; HL + el silbato cuando se para el juego
	ld iy,0a9ach		;a761   ; la envolvente del ruido
	ld (iy+000h),000h		;a765   ; espera del ruido, a cero
	ld (iy+001h),000h		;a769   ; espera del ruido, parte 2, a cero
	ld d,006h		;a76d
orden_instrumento_de_ruido_1:
	ld a,(hl)			;a76f   ; lee el byte que toca: cuantos escalones de ruido
	ld (iy+004h),a		;a770   ; guarda cuantos escalones de ruido
	inc hl			;a773   ; HL al byte siguiente, para la proxima
	inc iy		;a774   ; IY al byte siguiente
	dec d			;a776
	jr nz,orden_instrumento_de_ruido_1		;a777   ; no: atras, a 0xA76F: cuantos escalones de ruido
	xor a			;a779   ; A a cero, para lo que suma la envolvente del ruido
	ld (0a9b8h),a		;a77a   ; guarda lo que suma la envolvente del ruido
	inc bc			;a77d   ; BC, uno mas
	ld a,(0a915h)		;a77e   ; la voz que toca
	ld (0a9b9h),a		;a781   ; guarda la voz que lleva el ruido
	jp lee_la_partitura		;a784   ; una nota, o una orden si el byte pasa de 0x7F
mezcla_del_canal:		; Pone los bits de esta voz en el registro 7
	push de			;a787   ; guarda DE: hace falta para otra cosa (la voz que toca)
	cpl			;a788
	ld e,a			;a789
	ld d,009h		;a78a
	ld a,(0a915h)		;a78c   ; la voz que toca
mezcla_del_canal_1:
	dec a			;a78f   ; la voz que toca - 1
	jp m,mezcla_del_canal_2		;a790   ; ya esta en el bit de esta voz
	scf			;a793   ; acarreo: mezcla_del_canal dice que no
	rl e		;a794   ; E: a la izquierda, con el acarreo
	sla d		;a796   ; D: x 2
	jr mezcla_del_canal_1		;a798   ; atras, a 0xA78F: ya esta en el bit de esta voz
mezcla_del_canal_2:
	ld a,(0a91eh)		;a79a   ; la copia del registro 7
	or d			;a79d   ; la copia del registro 7, junto con D
	and e			;a79e   ; la copia del registro 7, solo lo comun con E
	ld (0a91eh),a		;a79f   ; guarda la copia del registro 7
	pop de			;a7a2   ; DE otra vez, como en 0xA787
	ret			;a7a3   ; fin de mezcla_del_canal
orden_frase:		; Salta a una frase y guarda por donde iba
	ld a,(0a915h)		;a7a4   ; la voz que toca
	inc bc			;a7a7   ; BC, uno mas
	add a,a			;a7a8   ; x 2: la voz que toca
	ld l,a			;a7a9   ; la voz que toca + la voz que toca, a L
	ld h,000h		;a7aa
	ld a,(bc)			;a7ac
	inc bc			;a7ad   ; BC, uno mas
	ld de,0a9bah		;a7ae   ; por donde iba cada voz antes de la frase
	add hl,de			;a7b1   ; HL + por donde iba cada voz antes de la frase
	ld (hl),c			;a7b2   ; guarda C en por donde iba cada voz antes de la frase
	inc hl			;a7b3   ; HL al byte siguiente, que es el que toca
	ld (hl),b			;a7b4   ; guarda B en por donde iba cada voz antes de la frase
	ld hl,0aa0eh		;a7b5   ; el silbato cuando se para el juego, voz A
	call elemento_de_la_tabla		;a7b8   ; HL, la palabra A de la tabla HL
	ld b,h			;a7bb
	ld c,l			;a7bc
	jp lee_la_partitura		;a7bd   ; una nota, o una orden si el byte pasa de 0x7F
orden_fin_de_frase:		; Vuelve a donde estaba
	ld a,(0a915h)		;a7c0   ; la voz que toca
	add a,a			;a7c3   ; x 2: la voz que toca
	ld l,a			;a7c4   ; la voz que toca + la voz que toca, a L
	ld h,000h		;a7c5
	ld de,0a9bah		;a7c7   ; por donde iba cada voz antes de la frase
	add hl,de			;a7ca   ; HL + por donde iba cada voz antes de la frase
	ld c,(hl)			;a7cb   ; C, byte bajo de la direccion leida
	inc hl			;a7cc   ; HL al byte siguiente, que es el que toca
	ld b,(hl)			;a7cd   ; B, byte alto de la direccion leida
	jp lee_la_partitura		;a7ce   ; una nota, o una orden si el byte pasa de 0x7F
orden_transporte:		; Sube o baja las notas de esta voz
	inc bc			;a7d1   ; BC, uno mas
	call transporte_de_la_voz		;a7d2   ; HL, donde se guarda
	ld a,(bc)			;a7d5
	inc bc			;a7d6   ; BC, uno mas
	ld (hl),a			;a7d7   ; lo guarda donde apunta HL: HL, donde se guarda
	jp lee_la_partitura		;a7d8   ; una nota, o una orden si el byte pasa de 0x7F
transporte_de_la_voz:		; HL, donde se guarda
	ld a,(0a915h)		;a7db   ; la voz que toca
	ld l,a			;a7de   ; la voz que toca, a L
	ld h,000h		;a7df
	ld de,0a9c0h		;a7e1   ; el transporte de cada voz
	add hl,de			;a7e4   ; HL + el transporte de cada voz
	ret			;a7e5   ; fin de transporte_de_la_voz
multiplica:		; HL = A por DE
	ld hl,00000h		;a7e6
	and a			;a7e9   ; mira si A es cero
	ret z			;a7ea   ; sale de multiplica si es cero
	push bc			;a7eb   ; guarda BC: el bucle lo gasta
	ld b,008h		;a7ec   ; 8 vueltas
multiplica_1:
	srl a		;a7ee   ; A: entre 2
	jr nc,multiplica_2		;a7f0   ; no: adelante, a 0xA7F3
	add hl,de			;a7f2   ; HL + DE
multiplica_2:
	sla e		;a7f3   ; E: x 2
	rl d		;a7f5   ; D: a la izquierda, con el acarreo
	djnz multiplica_1		;a7f7   ; repite desde 0xA7EE, 8 vueltas
	pop bc			;a7f9   ; BC otra vez, como en 0xA7EB
	ret			;a7fa   ; fin de multiplica
divide:		; BC entre DE
	push af			;a7fb   ; guarda A y banderas: el bucle lo gasta
	ld hl,00000h		;a7fc
	ld a,b			;a7ff
	ld b,010h		;a800   ; 16 vueltas
divide_1:
	rl c		;a802   ; C: a la izquierda, con el acarreo
	rla			;a804   ; A: a la izquierda, con el acarreo
	adc hl,hl		;a805   ; HL + HL
	sbc hl,de		;a807   ; HL - DE
	jr nc,divide_2		;a809   ; no: adelante, a 0xA80C
	add hl,de			;a80b   ; HL + DE
divide_2:
	ccf			;a80c   ; el acarreo, del reves: ahora avisa de lo contrario
	djnz divide_1		;a80d   ; repite desde 0xA802, 16 vueltas
	rl c		;a80f   ; C: a la izquierda, con el acarreo
	rla			;a811   ; A: a la izquierda, con el acarreo
	ld b,a			;a812
	pop af			;a813   ; A y banderas otra vez, como en 0xA7FB
	ret			;a814   ; fin de divide
elemento_de_la_tabla:		; HL, la palabra A de la tabla HL
	push af			;a815   ; guarda A y banderas: hace falta para otra cosa (dos bytes por elemento)
	add a,a			;a816   ; dos bytes por elemento
	add a,l			;a817
	ld l,a			;a818
	jr nc,elemento_de_la_tabla_1		;a819   ; no: adelante, a 0xA81C
	inc h			;a81b
elemento_de_la_tabla_1:
	ld a,(hl)			;a81c   ; lee el byte que toca
	inc hl			;a81d   ; HL al byte siguiente, que es el que toca
	ld h,(hl)			;a81e
	ld l,a			;a81f
	pop af			;a820   ; A y banderas otra vez, como en 0xA815
	ret			;a821   ; fin de elemento_de_la_tabla
manda_al_psg:		; Los once primeros registros, de la copia al PSG
	ld hl,0a917h		;a822   ; la copia de los registros del PSG
	ld a,000h		;a825
	ld d,00bh		;a827
manda_al_psg_1:
	push af			;a829   ; guarda A y banderas: hace falta para otra cosa (elige el registro del PSG)
	ld c,(hl)			;a82a   ; C, de la copia de los registros del PSG
	out (0a0h),a		;a82b   ; elige el registro del PSG
	ld a,c			;a82d   ; la copia de los registros del PSG, a A
	out (0a1h),a		;a82e   ; su valor
	pop af			;a830   ; A y banderas otra vez, como en 0xA829
	inc a			;a831
	inc hl			;a832   ; HL al byte siguiente de la copia de los registros del PSG
	dec d			;a833
	jr nz,manda_al_psg_1		;a834   ; no: atras, a 0xA829: elige el registro del PSG
	ret			;a836   ; fin de manda_al_psg

; ----------------------------------------------------------------------
; DATOS periodos: El periodo del chip para cada nota, 96
;   0xa837..0xa8f7  (192 bytes)
DATA_periodos:
	defb 05dh,00dh,09dh,00ch,0e7h,00bh,03ch,00bh,09bh,00ah,003h,00ah,073h,009h,0ebh,008h	; a837  ].....<.....s...
	defb 06bh,008h,0f2h,007h,080h,007h,014h,007h,0aeh,006h,04eh,006h,0f4h,005h,09eh,005h	; a847  k.........N.....
	defb 04dh,005h,001h,005h,0b9h,004h,075h,004h,035h,004h,0f9h,003h,0c0h,003h,08ah,003h	; a857  M.....u.5.......
	defb 057h,003h,027h,003h,0fah,002h,0cfh,002h,0a7h,002h,081h,002h,05dh,002h,03bh,002h	; a867  W.'.........].;.
	defb 01bh,002h,0fch,001h,0e0h,001h,0c5h,001h,0ach,001h,094h,001h,07dh,001h,068h,001h	; a877  ............}.h.
	defb 053h,001h,040h,001h,02eh,001h,01dh,001h,00dh,001h,0feh,000h,0f0h,000h,0e2h,000h	; a887  S.@.............
	defb 0d6h,000h,0cah,000h,0beh,000h,0b4h,000h,0aah,000h,0a0h,000h,097h,000h,08fh,000h	; a897  ................
	defb 087h,000h,07fh,000h,078h,000h,071h,000h,06bh,000h,065h,000h,05fh,000h,05ah,000h	; a8a7  ....x.q.k.e._.Z.
	defb 055h,000h,050h,000h,04ch,000h,047h,000h,043h,000h,040h,000h,03ch,000h,039h,000h	; a8b7  U.P.L.G.C.@.<.9.
	defb 035h,000h,032h,000h,030h,000h,02dh,000h,02ah,000h,028h,000h,026h,000h,024h,000h	; a8c7  5.2.0.-.*.(.&.$.
	defb 022h,000h,020h,000h,01eh,000h,01ch,000h,01bh,000h,019h,000h,018h,000h,016h,000h	; a8d7  ". .............
	defb 015h,000h,014h,000h,013h,000h,012h,000h,011h,000h,010h,000h,00fh,000h,00eh,000h	; a8e7  ................

; ----------------------------------------------------------------------
; DATOS ordenes_de_la_musica: La rutina de cada orden, de 0x80 a 0x8E
;   0xa8f7..0xa915  (30 bytes)
DATA_ordenes_de_la_musica:
	defb 03eh,0a6h,05ch,0a6h,0beh,0a6h,047h,0a6h,0bah,0a6h,08ch,0a6h,0cdh,0a6h,004h,0a7h	; a8f7  >.\...G.........
	defb 0a6h,0a6h,04dh,0a7h,0f0h,0a6h,067h,0a6h,0a4h,0a7h,0c0h,0a7h,0d1h,0a7h	; a907  ..M...g.......

; ----------------------------------------------------------------------
; DATOS estado_de_la_musica: La voz en curso, el tempo, la copia de los
;   registros, las tres fichas y los instrumentos
;   0xa915..0xaa0e  (249 bytes)
DATA_estado_de_la_musica:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a915  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a925  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a935  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a945  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a955  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a965  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a975  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a985  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a995  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9a5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,002h	; a9b5  ................
	defb 001h,001h,000h,001h,0ffh,0ffh,001h,000h,001h,004h,000h,000h,000h,001h,00ah,000h	; a9c5  ................
	defb 000h,000h,000h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,001h,00ah,000h,000h	; a9d5  ................
	defb 000h,000h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,009h,009h,000h,000h,000h	; a9e5  ................
	defb 001h,0ffh,000h,000h,000h,001h,019h,000h,000h,000h,001h,007h,000h,000h,000h,001h	; a9f5  ................
	defb 0ffh,000h,000h,000h,000h,001h,000h,000h,000h	; aa05  .........

; ----------------------------------------------------------------------
; DATOS sonido_del_silbato: El silbato cuando se para el juego, voz A
;   0xaa0e..0xaa25  (23 bytes)
DATA_sonido_del_silbato:
	defb 085h,064h,081h,001h,080h,008h,087h,000h,08ah,003h,083h,019h,084h,083h,001h,04bh	; aa0e  .d.............K
	defb 083h,00ah,04ch,083h,001h,04ah,08bh	; aa1e

; ----------------------------------------------------------------------
; DATOS silbato_del_saque: El silbato que deja sacar, voz A
;   0xaa25..0xaa36  (17 bytes)
DATA_silbato_del_saque:
	defb 085h,064h,081h,001h,080h,008h,087h,000h,08ah,003h,083h,001h,04bh,083h,004h,04ch	; aa25  .d..........K..L
	defb 08bh	; aa35

; ----------------------------------------------------------------------
; DATOS silbato_del_final: El silbato del final, voz A
;   0xaa36..0xaa58  (34 bytes)
DATA_silbato_del_final:
	defb 085h,064h,081h,001h,080h,008h,087h,000h,08ah,003h,083h,001h,04bh,083h,019h,04ch	; aa36  .d..........K..L
	defb 083h,00fh,084h,083h,004h,04bh,083h,01eh,04ch,083h,001h,080h,007h,04bh,080h,005h	; aa46  .....K..L....K..
	defb 04ah,08bh	; aa56

; ----------------------------------------------------------------------
; DATOS sonido_del_chute: El golpe al balon, voz B
;   0xaa58..0xaa69  (17 bytes)
DATA_sonido_del_chute:
	defb 085h,064h,081h,001h,080h,00ah,087h,001h,08ah,000h,083h,004h,084h,083h,006h,001h	; aa58  .d..............
	defb 08bh	; aa68

; ----------------------------------------------------------------------
; DATOS sonido_del_chute_2: El golpe al balon, voz C
;   0xaa69..0xaa7a  (17 bytes)
DATA_sonido_del_chute_2:
	defb 085h,064h,081h,008h,080h,00ah,087h,002h,08ah,000h,083h,004h,084h,083h,006h,028h	; aa69  .d.............(
	defb 08bh	; aa79

; ----------------------------------------------------------------------
; DATOS rumor_del_publico_b: El publico, voz B
;   0xaa7a..0xaa8b  (17 bytes)
DATA_rumor_del_publico_b:
	defb 085h,064h,081h,008h,080h,000h,087h,003h,08ah,000h,083h,002h,00ah,083h,0ffh,00ah	; aa7a  .d..............
	defb 08bh	; aa8a

; ----------------------------------------------------------------------
; DATOS rumor_del_publico_c: El publico, voz C
;   0xaa8b..0xaaba  (47 bytes)
DATA_rumor_del_publico_c:
	defb 085h,064h,081h,001h,080h,009h,087h,004h,08ah,000h,083h,014h,084h,083h,006h,00ah	; aa8b  .d..............
	defb 084h,00ah,084h,00ah,00ah,00ah,084h,00ah,00ah,00ah,00ah,084h,00ah,00ah,084h,00ah	; aa9b  ................
	defb 084h,00ah,084h,00ah,00ah,00ah,084h,00ah,00ah,00ah,00ah,084h,00ah,00ah,08bh	; aaab  ...............

; ----------------------------------------------------------------------
; DATOS silbato_del_gol: El silbato del gol, voz A
;   0xaaba..0xaad1  (23 bytes)
DATA_silbato_del_gol:
	defb 085h,064h,081h,001h,080h,008h,087h,000h,08ah,003h,083h,019h,084h,083h,001h,04bh	; aaba  .d.............K
	defb 083h,028h,04ch,083h,001h,04ah,08bh	; aaca

; ======================================================================
; CODIGO 0xaad1..0xaadf  (14 bytes)
; ======================================================================


calla_las_tres_voces:		; A una partitura vacia
	xor a			;aad1   ; A a cero, para borra la ficha de la voz A y le apunta
	ld e,a			;aad2
	ld d,e			;aad3
	call prepara_la_voz		;aad4   ; borra la ficha de la voz A y le apunta la partitura DE
	inc a			;aad7
	call prepara_la_voz		;aad8   ; borra la ficha de la voz A y le apunta la partitura DE
	inc a			;aadb
	jp prepara_la_voz		;aadc   ; borra la ficha de la voz A y le apunta la partitura DE

; ----------------------------------------------------------------------
; DATOS letras: 59 de ocho bytes, desde el espacio
;   0xaadf..0xacb7  (472 bytes)
DATA_letras:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,018h,018h,018h,018h,000h,018h	; aadf  ................
	defb 000h,000h,000h,000h,000h,03ch,03ch,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh	; aaef  .....<<.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,038h,046h,066h,076h,06eh,066h,066h,000h	; aaff  ........8Ffvnff.
	defb 07eh,0c3h,09dh,0b1h,0bdh,09dh,0c3h,07eh,036h,036h,036h,000h,000h,000h,000h,000h	; ab0f  ~......~666.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,03ch,03ch,030h,030h,030h,030h,03ch,03ch	; ab1f  ........<<0000<<
	defb 03ch,03ch,00ch,00ch,00ch,00ch,03ch,03ch,000h,000h,000h,000h,000h,000h,000h,000h	; ab2f  <<....<<........
	defb 000h,000h,000h,000h,000h,018h,018h,030h,000h,000h,000h,03ch,03ch,000h,000h,000h	; ab3f  .......0...<<...
	defb 000h,000h,000h,000h,000h,030h,030h,000h,000h,002h,006h,00ch,018h,030h,020h,000h	; ab4f  .....00......0 .
	defb 000h,03ch,066h,06eh,076h,066h,03ch,000h,000h,018h,038h,058h,018h,018h,07eh,000h	; ab5f  .<fnvf<...8X..~.
	defb 000h,03ch,066h,006h,03ch,060h,07eh,000h,000h,03ch,066h,00ch,006h,066h,03ch,000h	; ab6f  .<f.<`~..<f..f<.
	defb 000h,00ch,01ch,02ch,04ch,07eh,00ch,000h,000h,07eh,060h,07ch,006h,066h,03ch,000h	; ab7f  ...,L~...~`|.f<.
	defb 000h,03ch,060h,07ch,066h,066h,03ch,000h,000h,07eh,066h,00ch,018h,030h,030h,000h	; ab8f  .<`|ff<..~f..00.
	defb 000h,03ch,066h,03ch,066h,066h,03ch,000h,000h,03ch,066h,066h,03eh,006h,03ch,000h	; ab9f  .<f<ff<..<ff>.<.
	defb 000h,000h,03ch,03ch,000h,03ch,03ch,000h,000h,000h,018h,018h,000h,018h,018h,030h	; abaf  ..<<.<<........0
	defb 000h,002h,00eh,03eh,07eh,03eh,00eh,002h,000h,040h,070h,07ch,07eh,07ch,070h,040h	; abbf  ...>~>...@p|~|p@
	defb 000h,07fh,03eh,03eh,01ch,01ch,008h,000h,000h,008h,01ch,01ch,03eh,03eh,07fh,000h	; abcf  ..>>........>>..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,03ch,066h,066h,07eh,066h,066h,000h	; abdf  .........<ff~ff.
	defb 000h,07ch,066h,07ch,066h,066h,07ch,000h,000h,03eh,066h,060h,060h,066h,03ch,000h	; abef  .|f|ff|..>f``f<.
	defb 000h,07ch,066h,066h,066h,066h,07ch,000h,000h,07eh,060h,078h,060h,060h,07eh,000h	; abff  .|ffff|..~`x``~.
	defb 000h,07eh,060h,078h,060h,060h,060h,000h,000h,03eh,066h,060h,06eh,066h,03ch,000h	; ac0f  .~`x```..>f`nf<.
	defb 000h,066h,066h,07eh,066h,066h,066h,000h,000h,03ch,018h,018h,018h,018h,03ch,000h	; ac1f  .ff~fff..<....<.
	defb 000h,006h,006h,006h,066h,066h,03ch,000h,000h,066h,06ch,078h,06ch,066h,066h,000h	; ac2f  ....ff<..flxlff.
	defb 000h,060h,060h,060h,060h,060h,07eh,000h,000h,042h,066h,07eh,066h,066h,066h,000h	; ac3f  .`````~..Bf~fff.
	defb 000h,046h,066h,076h,06eh,066h,066h,000h,000h,03ch,066h,066h,066h,066h,03ch,000h	; ac4f  .Ffvnff..<ffff<.
	defb 000h,07ch,066h,066h,07ch,060h,060h,000h,000h,03ch,066h,066h,06eh,076h,03eh,000h	; ac5f  .|ff|``..<ffnv>.
	defb 000h,07ch,066h,066h,07ch,06ch,066h,000h,000h,03ch,060h,03ch,006h,066h,03ch,000h	; ac6f  .|ff|lf..<`<.f<.
	defb 000h,07eh,018h,018h,018h,018h,018h,000h,000h,066h,066h,066h,066h,066h,03ch,000h	; ac7f  .~.......fffff<.
	defb 000h,066h,066h,066h,066h,03ch,018h,000h,000h,066h,066h,066h,066h,07eh,024h,000h	; ac8f  .ffff<...ffff~$.
	defb 000h,066h,034h,018h,02ch,066h,066h,000h,000h,066h,066h,03ch,018h,018h,018h,000h	; ac9f  .f4.,ff..ff<....
	defb 000h,07eh,06ch,018h,030h,066h,07eh,000h	; acaf  .~l.0f~.

; ----------------------------------------------------------------------
; DATOS piezas_del_campo: 32 de 32 por 32 puntos
;   0xacb7..0xbcb7  (4096 bytes)
DATA_piezas_del_campo:
	defb 000h,000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acb7  ................
	defb 000h,018h,008h,000h,000h,000h,000h,010h,000h,000h,000h,000h,008h,000h,000h,000h	; acc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acd7  ................
	defb 004h,000h,010h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,004h,000h,002h	; ace7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,00ch,000h	; acf7  ................
	defb 001h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad07  ................
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h	; ad17  ... ........@...
	defb 000h,000h,020h,000h,000h,020h,000h,000h,000h,000h,004h,003h,000h,000h,000h,002h	; ad27  .. .. ..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; ad37  ................
	defb 000h,000h,000h,000h,000h,040h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h	; ad47  .....@...`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h,000h,000h	; ad57  ..........@.....
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad67  ... ............
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,001h,080h,000h,000h,000h,000h,000h	; ad77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; ad87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; ad97  ................
	defb 004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ada7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; adb7  ................
	defb 000h,018h,008h,000h,000h,000h,000h,010h,000h,000h,000h,000h,008h,000h,000h,000h	; adc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; add7  ................
	defb 004h,000h,010h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,004h,000h,002h	; ade7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,00ch,000h	; adf7  ................
	defb 001h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae07  ................
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h	; ae17  ... ........@...
	defb 000h,000h,020h,000h,000h,020h,000h,000h,000h,000h,004h,002h,000h,000h,000h,000h	; ae27  .. .. ..........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; ae37  ................
	defb 000h,000h,004h,000h,000h,040h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h	; ae47  .....@...`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h,000h,000h	; ae57  ..........@.....
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae67  ... ............
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,001h,080h,000h,000h,000h,000h,000h	; ae77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; ae87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; ae97  ................
	defb 004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aea7  ................
	defb 000h,000h,000h,003h,000h,080h,000h,003h,000h,000h,000h,003h,000h,000h,000h,003h	; aeb7  ................
	defb 000h,018h,008h,003h,000h,000h,000h,013h,000h,000h,000h,003h,008h,000h,000h,003h	; aec7  ................
	defb 000h,000h,000h,003h,000h,000h,000h,003h,000h,000h,000h,003h,000h,000h,000h,003h	; aed7  ................
	defb 004h,000h,010h,003h,000h,000h,000h,003h,000h,000h,000h,003h,000h,004h,000h,003h	; aee7  ................
	defb 000h,000h,000h,003h,000h,000h,000h,003h,000h,000h,000h,003h,000h,080h,00ch,003h	; aef7  ................
	defb 001h,080h,000h,003h,000h,000h,000h,003h,000h,000h,000h,003h,000h,000h,000h,003h	; af07  ................
	defb 000h,000h,000h,023h,000h,000h,000h,003h,000h,000h,000h,003h,040h,000h,000h,003h	; af17  ...#........@...
	defb 000h,000h,020h,003h,000h,020h,000h,003h,000h,000h,004h,003h,000h,000h,000h,003h	; af27  .. .. ..........
	defb 000h,000h,000h,003h,000h,000h,000h,003h,000h,000h,010h,003h,000h,000h,000h,003h	; af37  ................
	defb 000h,000h,000h,003h,000h,040h,000h,003h,000h,060h,000h,003h,000h,000h,000h,003h	; af47  .....@...`......
	defb 000h,000h,000h,003h,000h,000h,000h,003h,000h,000h,040h,003h,000h,000h,000h,003h	; af57  ..........@.....
	defb 000h,000h,000h,023h,000h,000h,000h,003h,000h,000h,000h,003h,000h,000h,000h,003h	; af67  ...#............
	defb 001h,000h,000h,003h,000h,000h,000h,003h,000h,001h,080h,003h,000h,000h,000h,003h	; af77  ................
	defb 000h,000h,000h,003h,000h,000h,000h,003h,000h,000h,000h,013h,000h,000h,000h,003h	; af87  ................
	defb 000h,000h,000h,003h,000h,000h,000h,003h,000h,000h,010h,003h,000h,000h,000h,003h	; af97  ................
	defb 004h,000h,000h,003h,000h,000h,000h,003h,000h,000h,000h,003h,000h,000h,000h,003h	; afa7  ................
	defb 0c0h,000h,000h,000h,0c0h,080h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,000h	; afb7  ................
	defb 0c0h,018h,008h,000h,0c0h,000h,000h,010h,0c0h,000h,000h,000h,0c8h,000h,000h,000h	; afc7  ................
	defb 0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,000h	; afd7  ................
	defb 0c4h,000h,010h,000h,0c0h,000h,000h,004h,0c0h,000h,000h,000h,0c0h,004h,000h,002h	; afe7  ................
	defb 0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,080h,00ch,000h	; aff7  ................
	defb 0c1h,080h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,000h	; b007  ................
	defb 0c0h,000h,000h,020h,0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,000h	; b017  ... ............
	defb 0c0h,000h,020h,000h,0c0h,020h,000h,000h,0c0h,000h,004h,002h,0c0h,000h,000h,000h	; b027  .. .. ..........
	defb 0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,010h,000h,0c0h,000h,000h,000h	; b037  ................
	defb 0c0h,000h,000h,000h,0c0h,040h,000h,000h,0c0h,060h,000h,000h,0c0h,000h,000h,000h	; b047  .....@...`......
	defb 0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,040h,000h,0c0h,000h,000h,000h	; b057  ..........@.....
	defb 0c0h,000h,000h,020h,0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,000h	; b067  ... ............
	defb 0c1h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,001h,080h,000h,0c0h,000h,000h,000h	; b077  ................
	defb 0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,010h,0c0h,000h,000h,000h	; b087  ................
	defb 0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,010h,000h,0c0h,000h,000h,000h	; b097  ................
	defb 0c4h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,000h	; b0a7  ................
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0b7  ................
	defb 000h,018h,008h,000h,000h,000h,000h,010h,000h,000h,000h,000h,008h,000h,000h,000h	; b0c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0d7  ................
	defb 004h,000h,010h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,004h,000h,002h	; b0e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,00ch,000h	; b0f7  ................
	defb 001h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b107  ................
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h	; b117  ... ........@...
	defb 000h,000h,020h,000h,000h,020h,000h,000h,000h,000h,004h,002h,000h,000h,000h,000h	; b127  .. .. ..........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; b137  ................
	defb 000h,000h,000h,000h,000h,040h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h	; b147  .....@...`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h,000h,000h	; b157  ..........@.....
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b167  ... ............
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,001h,080h,000h,000h,000h,000h,000h	; b177  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; b187  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; b197  ................
	defb 004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1a7  ................
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,00fh,000h,000h,010h,006h,000h,000h,000h,000h	; b1b7  ................
	defb 000h,000h,000h,000h,000h,040h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h	; b1c7  .....@...`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h,000h,000h	; b1d7  ..........@.....
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1e7  ... ............
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,001h,080h,000h,000h,000h,000h,000h	; b1f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; b207  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; b217  ................
	defb 004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b227  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; b237  ................
	defb 000h,000h,000h,000h,000h,040h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h	; b247  .....@...`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h,000h,000h	; b257  ..........@.....
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,006h,000h,000h,000h,00fh	; b267  ... ............
	defb 001h,000h,000h,00fh,000h,000h,000h,006h,000h,001h,080h,000h,000h,000h,000h,000h	; b277  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; b287  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; b297  ................
	defb 004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2a7  ................
	defb 000h,000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2b7  ................
	defb 000h,018h,008h,000h,000h,000h,000h,010h,000h,000h,000h,000h,008h,000h,000h,000h	; b2c7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2d7  ................
	defb 004h,000h,010h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,004h,000h,002h	; b2e7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,00ch,000h	; b2f7  ................
	defb 0f1h,080h,000h,000h,0fch,000h,000h,000h,00fh,000h,000h,000h,003h,080h,000h,000h	; b307  ................
	defb 001h,0c0h,000h,020h,000h,0c0h,000h,000h,000h,060h,000h,000h,000h,060h,000h,000h	; b317  ... .....`...`..
	defb 000h,030h,020h,000h,000h,030h,000h,000h,000h,030h,004h,000h,000h,030h,000h,000h	; b327  .0 ..0...0...0..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; b337  ................
	defb 000h,000h,000h,000h,000h,040h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h	; b347  .....@...`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h,000h,000h	; b357  ..........@.....
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b367  ... ............
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,003h,000h	; b377  ................
	defb 000h,000h,000h,00fh,000h,000h,000h,03fh,000h,000h,000h,0f0h,000h,000h,001h,0c0h	; b387  .......?........
	defb 000h,000h,003h,080h,000h,000h,003h,000h,000h,000h,006h,000h,000h,000h,006h,000h	; b397  ................
	defb 004h,000h,00ch,000h,000h,000h,00ch,000h,000h,000h,00ch,000h,000h,000h,00ch,000h	; b3a7  ................
	defb 0ffh,0ffh,0ffh,0ffh,0c0h,000h,000h,000h,0c0h,000h,000h,000h,0c0h,000h,000h,000h	; b3b7  ................
	defb 0c0h,018h,008h,000h,0c0h,000h,000h,010h,0c0h,000h,000h,000h,0c8h,000h,000h,000h	; b3c7  ................
	defb 0e0h,000h,000h,000h,060h,000h,000h,000h,060h,000h,000h,000h,060h,000h,000h,000h	; b3d7  ....`...`...`...
	defb 064h,000h,010h,000h,070h,000h,000h,004h,030h,000h,000h,000h,030h,004h,000h,002h	; b3e7  d...p...0...0...
	defb 030h,000h,000h,000h,030h,000h,000h,000h,030h,000h,000h,000h,038h,080h,00ch,000h	; b3f7  0...0...0...8...
	defb 019h,080h,000h,000h,018h,000h,000h,000h,018h,000h,000h,000h,018h,000h,000h,000h	; b407  ................
	defb 01ch,000h,000h,020h,00ch,000h,000h,000h,00ch,000h,000h,000h,04eh,000h,000h,000h	; b417  ... ........N...
	defb 006h,000h,020h,000h,006h,020h,000h,000h,007h,000h,004h,003h,003h,000h,000h,002h	; b427  .. .. ..........
	defb 003h,080h,000h,000h,001h,080h,000h,000h,001h,0c0h,000h,000h,000h,0c0h,000h,000h	; b437  ................
	defb 000h,0e0h,008h,000h,000h,060h,000h,010h,000h,070h,000h,000h,008h,030h,000h,000h	; b447  .....`...p...0..
	defb 000h,038h,000h,000h,000h,018h,000h,000h,000h,01ch,000h,000h,000h,00eh,000h,000h	; b457  .8..............
	defb 004h,006h,010h,000h,000h,007h,000h,004h,000h,003h,000h,000h,000h,003h,080h,002h	; b467  ................
	defb 000h,001h,0c0h,000h,000h,000h,0c0h,000h,000h,000h,060h,000h,000h,080h,070h,000h	; b477  ..........`...p.
	defb 001h,080h,038h,000h,000h,000h,01ch,000h,000h,000h,00eh,000h,000h,000h,007h,000h	; b487  ..8.............
	defb 000h,000h,003h,0a0h,000h,000h,001h,0c0h,000h,000h,000h,0e0h,040h,000h,000h,070h	; b497  ............@..p
	defb 000h,000h,020h,038h,000h,020h,000h,00ch,000h,000h,004h,006h,000h,000h,000h,003h	; b4a7  .. 8. ..........
	defb 0c0h,000h,000h,000h,070h,080h,000h,000h,03ch,000h,000h,008h,00fh,000h,000h,000h	; b4b7  ....p...<.......
	defb 007h,0c0h,080h,000h,001h,0f8h,000h,000h,000h,07fh,080h,000h,008h,00fh,0f8h,000h	; b4c7  ................
	defb 000h,000h,0ffh,0c0h,000h,000h,00fh,0ffh,000h,000h,000h,07fh,000h,000h,000h,000h	; b4d7  ................
	defb 000h,000h,010h,000h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,002h	; b4e7  ........ .......
	defb 000h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,004h,000h	; b4f7  ................
	defb 001h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b507  ................
	defb 000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h	; b517  ... ........@...
	defb 000h,000h,020h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b527  .. .. ..........
	defb 000h,000h,000h,003h,000h,000h,001h,00eh,000h,000h,000h,03ch,000h,000h,000h,0f0h	; b537  ...........<....
	defb 000h,010h,003h,0e0h,008h,000h,01fh,080h,000h,001h,0feh,000h,000h,01fh,0f0h,010h	; b547  ................
	defb 003h,0ffh,000h,000h,0ffh,0f0h,000h,000h,0feh,000h,000h,000h,000h,000h,000h,000h	; b557  ................
	defb 000h,008h,000h,020h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,000h	; b567  ...  ......... .
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,030h,000h,000h	; b577  .............0..
	defb 000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b587  ................
	defb 004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h	; b597  ................
	defb 000h,004h,000h,000h,000h,000h,004h,000h,0c0h,020h,000h,000h,040h,000h,000h,000h	; b5a7  ......... ..@...
	defb 000h,000h,001h,0c0h,000h,000h,001h,080h,000h,000h,003h,080h,000h,000h,003h,000h	; b5b7  ................
	defb 000h,010h,007h,000h,008h,000h,006h,000h,000h,000h,00eh,000h,000h,000h,00ch,010h	; b5c7  ................
	defb 000h,000h,01ch,000h,000h,000h,018h,000h,000h,000h,038h,000h,000h,000h,070h,000h	; b5d7  ..........8...p.
	defb 000h,008h,060h,020h,020h,000h,0e0h,000h,000h,000h,0c0h,000h,040h,001h,0c0h,000h	; b5e7  ..`  .......@...
	defb 000h,003h,080h,000h,000h,003h,000h,000h,000h,006h,000h,000h,000h,00eh,001h,000h	; b5f7  ................
	defb 000h,01ch,001h,080h,000h,038h,000h,000h,000h,070h,000h,000h,000h,0e0h,000h,000h	; b607  .....8...p......
	defb 005h,0c0h,000h,000h,003h,080h,000h,000h,007h,000h,000h,000h,00eh,000h,000h,002h	; b617  ................
	defb 01ch,004h,000h,000h,030h,000h,004h,000h,060h,020h,000h,000h,0c0h,000h,000h,000h	; b627  ....0...` ......
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,003h,000h,000h,000h,003h,000h,000h,000h,003h	; b637  ................
	defb 000h,010h,018h,003h,008h,000h,000h,003h,000h,000h,000h,003h,000h,000h,000h,013h	; b647  ................
	defb 000h,000h,000h,007h,000h,000h,000h,006h,000h,000h,000h,006h,000h,000h,000h,006h	; b657  ................
	defb 000h,008h,000h,026h,020h,000h,000h,00eh,000h,000h,000h,00ch,040h,000h,020h,00ch	; b667  ...& .......@. .
	defb 000h,000h,000h,00ch,000h,000h,000h,00ch,000h,000h,000h,00ch,000h,030h,001h,01ch	; b677  .............0..
	defb 000h,000h,001h,098h,000h,000h,000h,018h,000h,000h,000h,018h,000h,000h,000h,018h	; b687  ................
	defb 004h,000h,000h,038h,000h,000h,000h,030h,000h,000h,000h,030h,000h,000h,000h,072h	; b697  ...8...0...0...r
	defb 000h,004h,000h,060h,000h,000h,004h,060h,0c0h,020h,000h,0e0h,040h,000h,000h,0c0h	; b6a7  ...`...`. ..@...
	defb 0eah,0aah,0aah,0aah,0c0h,000h,000h,000h,080h,000h,000h,000h,0a8h,000h,000h,000h	; b6b7  ................
	defb 0d5h,055h,055h,055h,0eah,0aah,0aah,0aah,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh,0ffh	; b6c7  .UUU............
	defb 00eh,055h,055h,055h,00ch,022h,022h,022h,00eh,055h,055h,055h,00ch,088h,088h,088h	; b6d7  .UUU.""".UUU....
	defb 00eh,055h,055h,055h,00ch,022h,022h,022h,00eh,055h,055h,055h,00fh,088h,088h,088h	; b6e7  .UUU.""".UUU....
	defb 006h,055h,055h,055h,007h,022h,022h,022h,006h,055h,055h,055h,007h,088h,088h,088h	; b6f7  .UUU.""".UUU....
	defb 006h,055h,055h,055h,007h,022h,022h,022h,006h,055h,055h,055h,007h,088h,088h,088h	; b707  .UUU.""".UUU....
	defb 007h,055h,055h,055h,003h,022h,022h,022h,003h,055h,055h,055h,003h,0aah,0aah,0aah	; b717  .UUU.""".UUU....
	defb 003h,05dh,05dh,05dh,003h,0aah,0aah,0aah,003h,077h,077h,077h,001h,0ffh,0ffh,0ffh	; b727  .]]].....www....
	defb 0aah,0aah,0aah,0aah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b737  ................
	defb 055h,055h,055h,055h,0aah,0aah,0aah,0aah,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b747  UUUU............
	defb 055h,055h,055h,055h,022h,022h,022h,022h,055h,055h,055h,055h,088h,088h,088h,088h	; b757  UUUU""""UUUU....
	defb 055h,055h,055h,055h,022h,022h,022h,022h,055h,055h,055h,055h,088h,088h,088h,088h	; b767  UUUU""""UUUU....
	defb 055h,055h,055h,055h,022h,022h,022h,022h,055h,055h,055h,055h,088h,088h,088h,088h	; b777  UUUU""""UUUU....
	defb 055h,055h,055h,055h,022h,022h,022h,022h,055h,055h,055h,055h,088h,088h,088h,088h	; b787  UUUU""""UUUU....
	defb 055h,055h,055h,055h,022h,022h,022h,022h,055h,055h,055h,055h,0aah,0aah,0aah,0aah	; b797  UUUU""""UUUU....
	defb 05dh,05dh,05dh,05dh,0aah,0aah,0aah,0aah,077h,077h,077h,077h,0ffh,0ffh,0ffh,0ffh	; b7a7  ]]]]....wwww....
	defb 0aah,0aah,0aah,0abh,000h,000h,000h,001h,000h,000h,000h,005h,000h,000h,000h,02bh	; b7b7  ...............+
	defb 055h,055h,055h,055h,0aah,0aah,0aah,0abh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; b7c7  UUUU............
	defb 055h,055h,055h,07eh,022h,022h,022h,03eh,055h,055h,055h,07ch,088h,088h,088h,03ch	; b7d7  UUU~""">UUU|...<
	defb 055h,055h,055h,07ch,022h,022h,022h,03ch,055h,055h,055h,078h,088h,088h,088h,0f8h	; b7e7  UUU|"""<UUUx....
	defb 055h,055h,055h,078h,022h,022h,022h,0f8h,055h,055h,055h,078h,088h,088h,088h,0f0h	; b7f7  UUUx""".UUUx....
	defb 055h,055h,055h,070h,022h,022h,022h,0f0h,055h,055h,055h,070h,088h,088h,088h,0e0h	; b807  UUUp""".UUUp....
	defb 055h,055h,055h,0e0h,022h,022h,022h,0e0h,055h,055h,055h,0e0h,0aah,0aah,0aah,0e0h	; b817  UUU.""".UUU.....
	defb 05dh,05dh,05dh,0c0h,0aah,0aah,0aah,0c0h,077h,077h,077h,0c0h,0ffh,0ffh,0ffh,080h	; b827  ]]].....www.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,000h,040h,000h,000h	; b837  ........... .@..
	defb 000h,060h,000h,000h,020h,001h,0feh,000h,000h,001h,00eh,000h,000h,001h,016h,000h	; b847  .`.. ...........
	defb 000h,000h,0feh,000h,000h,000h,0cch,008h,008h,001h,0feh,000h,000h,0fdh,00eh,000h	; b857  ................
	defb 007h,0e1h,047h,000h,00fh,0efh,0cfh,000h,01fh,0cfh,0c7h,000h,01fh,0ffh,0cfh,000h	; b867  ..G.............
	defb 01fh,083h,047h,001h,01fh,081h,08fh,02bh,01fh,001h,087h,015h,01fh,002h,08fh,02bh	; b877  ..G....+.......+
	defb 01fh,001h,087h,001h,00fh,08ah,08fh,06dh,001h,055h,087h,00dh,001h,0abh,0ffh,04dh	; b887  .......m.U.....M
	defb 000h,0ffh,0feh,04dh,000h,03fh,080h,00dh,000h,000h,000h,06dh,000h,000h,00ch,001h	; b897  ...M.?.....m....
	defb 002h,002h,000h,02bh,006h,000h,000h,015h,01ch,000h,080h,02bh,000h,000h,000h,0ffh	; b8a7  ...+.......+....
	defb 000h,0b8h,000h,000h,020h,0b8h,006h,000h,000h,0b8h,004h,000h,000h,0bbh,000h,000h	; b8b7  .... ...........
	defb 000h,045h,0c0h,000h,008h,0fah,060h,0f0h,001h,07dh,0e0h,0f0h,001h,0fch,070h,0f0h	; b8c7  .E....`..}....p.
	defb 007h,0feh,070h,0f0h,007h,0c3h,078h,000h,00fh,081h,078h,000h,00fh,003h,078h,000h	; b8d7  ..p...x...x...x.
	defb 00fh,001h,078h,000h,00fh,003h,0f8h,004h,00fh,095h,0f8h,000h,00fh,0abh,0f8h,000h	; b8e7  ..x.............
	defb 00fh,0ffh,0f0h,000h,00fh,0ffh,0f0h,040h,007h,0ffh,0f0h,080h,003h,0ffh,0e0h,000h	; b8f7  .......@........
	defb 003h,0ffh,0c0h,000h,001h,0ffh,0c0h,000h,001h,0ffh,080h,000h,001h,0ffh,080h,000h	; b907  ................
	defb 030h,084h,080h,000h,001h,0ffh,082h,000h,001h,0ffh,0c0h,000h,001h,0ffh,0c0h,004h	; b917  0...............
	defb 001h,0ffh,0c0h,000h,009h,0ffh,0c0h,000h,000h,0efh,0c0h,000h,001h,0f7h,0c0h,000h	; b927  ................
	defb 000h,000h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h,000h,004h,000h	; b937  ...... .........
	defb 000h,000h,000h,018h,004h,000h,000h,000h,000h,000h,07ch,000h,000h,000h,04ch,000h	; b947  ..........|...L.
	defb 000h,03eh,054h,078h,000h,07fh,0cdh,0fch,000h,07fh,0d7h,0fch,000h,07fh,0ffh,0fch	; b957  .>Tx............
	defb 000h,071h,0eeh,0fch,004h,037h,07dh,0fch,006h,010h,082h,0f8h,000h,01fh,082h,030h	; b967  .q...7}........0
	defb 000h,030h,07fh,018h,000h,020h,083h,08ch,000h,041h,003h,0cch,020h,041h,001h,0ceh	; b977  .0... ...A.. A..
	defb 000h,041h,005h,086h,000h,021h,003h,086h,000h,031h,045h,09eh,000h,01fh,0abh,0feh	; b987  .A...!...1E.....
	defb 000h,007h,0ffh,0f8h,004h,000h,07fh,000h,000h,000h,000h,000h,000h,000h,040h,000h	; b997  ..............@.
	defb 000h,000h,000h,000h,000h,000h,000h,020h,000h,018h,000h,000h,000h,000h,000h,000h	; b9a7  ....... ........
	defb 0ach,07fh,0f8h,001h,076h,01fh,0f8h,001h,082h,01fh,0f8h,001h,043h,0bfh,0f8h,001h	; b9b7  ....v.......C...
	defb 083h,0ffh,0f8h,001h,077h,0ffh,0f8h,001h,0ach,038h,078h,001h,0f8h,070h,038h,001h	; b9c7  ....w....8x..p8.
	defb 0e1h,0ffh,038h,001h,0ffh,0e1h,0b8h,001h,0ffh,0c0h,0f8h,001h,0ffh,0e0h,0f8h,001h	; b9d7  ..8.............
	defb 0ffh,0c0h,0f8h,001h,0f8h,0e8h,0f8h,001h,0f0h,054h,0f8h,001h,0feh,069h,0b8h,001h	; b9e7  .........T...i..
	defb 0c3h,0ffh,038h,001h,081h,0f0h,038h,001h,0c1h,0f8h,078h,001h,0a1h,09fh,0f8h,001h	; b9f7  ..8...8...x.....
	defb 0c1h,04fh,0f8h,001h,0a9h,06fh,0f8h,001h,0d3h,09fh,0f8h,001h,0feh,0ffh,0f8h,001h	; ba07  .O...o..........
	defb 030h,03eh,0f8h,001h,098h,062h,078h,001h,01fh,0f9h,018h,001h,01fh,08ch,018h,001h	; ba17  0>...bx.........
	defb 09fh,064h,0f8h,001h,05fh,074h,0f8h,001h,0bfh,074h,078h,001h,0ffh,08eh,078h,001h	; ba27  .d.._t...tx...x.
	defb 0ffh,0f8h,038h,001h,0ffh,0ffh,004h,001h,0ffh,0e1h,0e4h,001h,0ffh,0d0h,0bch,001h	; ba37  ..8.............
	defb 0ffh,0c0h,0b8h,001h,0e0h,0e0h,0b8h,001h,0c0h,054h,0bch,001h,0feh,069h,0e4h,001h	; ba47  .........T...i..
	defb 0fbh,0ffh,004h,001h,0f1h,078h,038h,001h,081h,0ffh,0f8h,001h,081h,017h,0f8h,001h	; ba57  .....x8.........
	defb 081h,057h,0f8h,001h,081h,0ffh,0f8h,001h,0f1h,0bfh,0f8h,001h,0fbh,03fh,0f8h,001h	; ba67  .W...........?..
	defb 0feh,07fh,0f8h,001h,0c0h,07fh,0f8h,001h,0e0h,0ffh,0f8h,001h,0ffh,0ffh,0f8h,001h	; ba77  ................
	defb 0ffh,0ffh,0f8h,001h,0ffh,0ffh,0f8h,001h,0ffh,0e0h,0f8h,001h,0ffh,0fch,078h,001h	; ba87  ..............x.
	defb 01fh,086h,078h,001h,00fh,07bh,0f8h,001h,00fh,03bh,0f8h,001h,08fh,03bh,0f8h,001h	; ba97  ..x..{...;...;..
	defb 00fh,003h,0f8h,001h,0afh,086h,078h,001h,05fh,0fch,078h,001h,0ffh,0e0h,0f8h,001h	; baa7  ......x._.x.....
	defb 0dfh,0fch,038h,001h,0dfh,0ffh,098h,001h,0dfh,0f0h,0d8h,001h,03fh,0e0h,078h,001h	; bab7  ..8.........?.x.
	defb 0ffh,0e0h,078h,001h,0e1h,0e1h,078h,001h,0c0h,067h,078h,001h,0feh,030h,0d8h,001h	; bac7  ..x...x..gx..0..
	defb 0d7h,0ffh,098h,001h,0abh,0fch,038h,001h,055h,0bfh,0f8h,001h,0a9h,0ffh,0f8h,001h	; bad7  ......8.U.......
	defb 041h,0bfh,0f8h,001h,0a1h,0bfh,0f8h,001h,051h,0b1h,0f8h,001h,0a3h,0e0h,0f8h,001h	; bae7  A.......Q.......
	defb 0ffh,0fch,0f8h,001h,0c1h,087h,0f8h,001h,0e3h,003h,0f8h,001h,0ffh,083h,0f8h,001h	; baf7  ................
	defb 0ffh,043h,0f8h,001h,0ffh,083h,0f8h,001h,0e1h,043h,0f8h,001h,0fdh,0a7h,0f8h,001h	; bb07  .C.......C......
	defb 086h,0fch,0f8h,001h,003h,0e0h,0f8h,001h,003h,0f1h,0f8h,001h,0a3h,0ffh,0f8h,001h	; bb17  ................
	defb 053h,0ffh,0f8h,001h,0a6h,07fh,0f8h,001h,0fch,07fh,0f8h,001h,0e0h,0ffh,0f8h,001h	; bb27  S...............
	defb 080h,01fh,0feh,035h,080h,01fh,0f8h,06eh,080h,01fh,0f8h,041h,080h,01fh,0fdh,0c2h	; bb37  ...5...n...A....
	defb 080h,01fh,0ffh,0c1h,080h,01fh,0ffh,0eeh,080h,01eh,01ch,035h,080h,01ch,00eh,01fh	; bb47  ...........5....
	defb 080h,01ch,0ffh,087h,080h,01dh,087h,0ffh,080h,01fh,003h,0ffh,080h,01fh,007h,0ffh	; bb57  ................
	defb 080h,01fh,003h,0ffh,080h,01fh,017h,01fh,080h,01fh,02ah,00fh,080h,01dh,096h,07fh	; bb67  ..........*.....
	defb 080h,01ch,0ffh,0c3h,080h,01ch,00fh,081h,080h,01eh,01fh,083h,080h,01fh,0f9h,085h	; bb77  ................
	defb 080h,01fh,0f2h,083h,080h,01fh,0f6h,095h,080h,01fh,0f9h,0cbh,080h,01fh,0ffh,07fh	; bb87  ................
	defb 080h,01fh,07ch,00ch,080h,01eh,046h,019h,080h,018h,09fh,0f8h,080h,018h,031h,0f8h	; bb97  ..|...F.......1.
	defb 080h,01fh,026h,0f9h,080h,01fh,02eh,0fah,080h,01eh,02eh,0fdh,080h,01eh,071h,0ffh	; bba7  ..&...........q.
	defb 080h,01ch,03fh,0fbh,080h,019h,0ffh,0fbh,080h,01bh,00fh,0fbh,080h,01eh,007h,0fch	; bbb7  ..?.............
	defb 080h,01eh,007h,0ffh,080h,01eh,087h,087h,080h,01eh,0e6h,003h,080h,01bh,00ch,07fh	; bbc7  ................
	defb 080h,019h,0ffh,0ebh,080h,01ch,03fh,0d5h,080h,01fh,0fdh,0aah,080h,01fh,0ffh,095h	; bbd7  ......?.........
	defb 080h,01fh,0fdh,082h,080h,01fh,0fdh,085h,080h,01fh,08dh,08ah,080h,01fh,007h,0c5h	; bbe7  ................
	defb 080h,01fh,03fh,0ffh,080h,01fh,0e1h,083h,080h,01fh,0c0h,0c7h,080h,01fh,0c1h,0ffh	; bbf7  ..?.............
	defb 080h,01fh,0c2h,0ffh,080h,01fh,0c1h,0ffh,080h,01fh,0c2h,087h,080h,01fh,0e5h,0bfh	; bc07  ................
	defb 080h,01fh,03fh,061h,080h,01fh,007h,0c0h,080h,01fh,08fh,0c0h,080h,01fh,0ffh,0c5h	; bc17  ..?a............
	defb 080h,01fh,0ffh,0cah,080h,01fh,0feh,065h,080h,01fh,0feh,03fh,080h,01fh,0ffh,007h	; bc27  .......e...?....
	defb 080h,01ch,01fh,0ffh,080h,020h,0ffh,0ffh,080h,027h,087h,0ffh,080h,03dh,00bh,0ffh	; bc37  ..... ...'...=..
	defb 080h,01dh,003h,0ffh,080h,01dh,007h,007h,080h,03dh,02ah,003h,080h,027h,016h,07fh	; bc47  .........=*..'..
	defb 080h,020h,0ffh,0dfh,080h,01ch,01eh,08fh,080h,01fh,0ffh,081h,080h,01fh,0e8h,081h	; bc57  . ..............
	defb 080h,01fh,0eah,081h,080h,01fh,0ffh,081h,080h,01fh,0fdh,08fh,080h,01fh,0fch,0dfh	; bc67  ................
	defb 080h,01fh,0feh,07fh,080h,01fh,0feh,003h,080h,01fh,0ffh,007h,080h,01fh,0ffh,0ffh	; bc77  ................
	defb 080h,01fh,0ffh,0ffh,080h,01fh,0ffh,0ffh,080h,01fh,007h,0ffh,080h,01eh,03fh,0ffh	; bc87  ..............?.
	defb 080h,01eh,061h,0f8h,080h,01fh,0deh,0f0h,080h,01fh,0dch,0f0h,080h,01fh,0dch,0f1h	; bc97  ..a.............
	defb 080h,01fh,0c0h,0f0h,080h,01eh,061h,0f5h,080h,01eh,03fh,0fah,080h,01fh,007h,0ffh	; bca7  ......a...?.....

; ----------------------------------------------------------------------
; DATOS puntos_del_tablero: 8 casillas por 24
;   0xbcb7..0xc2b7  (1536 bytes)
DATA_puntos_del_tablero:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcc7  ................
	defb 00fh,0ffh,0ffh,0f0h,00fh,0ffh,0ffh,0f0h,00fh,0ffh,0ffh,0e0h,00fh,0ffh,0ffh,0e0h	; bcd7  ................
	defb 00fh,0ffh,0ffh,0c0h,00fh,0ffh,0ffh,0c0h,00fh,0ffh,0ffh,080h,00fh,0ffh,0ffh,080h	; bce7  ................
	defb 00fh,000h,000h,000h,00fh,000h,000h,050h,00fh,080h,001h,000h,00fh,080h,001h,0b0h	; bcf7  .......P........
	defb 00fh,0c0h,003h,000h,00fh,0c0h,003h,0f0h,00fh,0e0h,007h,000h,00fh,0e0h,007h,0f0h	; bd07  ................
	defb 00fh,0e0h,007h,01fh,0f0h,0e0h,007h,0f0h,00fh,0e0h,007h,03fh,0ffh,0e0h,007h,0f0h	; bd17  ...........?....
	defb 00fh,03fh,0ffh,07fh,0ffh,03fh,0ffh,0f0h,00fh,07fh,0ffh,0ffh,0ffh,07fh,0ffh,0f0h	; bd27  .?...?..........
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,077h,077h,077h,077h,077h,077h,0f0h	; bd37  .........wwwwww.
	defb 00fh,066h,066h,066h,066h,066h,066h,0f0h,00fh,055h,055h,055h,055h,055h,055h,0f0h	; bd47  .ffffff..UUUUUU.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,077h,077h,077h,077h,077h,077h,0f0h	; bd57  .........wwwwww.
	defb 00fh,066h,066h,066h,066h,066h,066h,0f0h,00fh,055h,055h,055h,055h,055h,055h,0f0h	; bd67  .ffffff..UUUUUU.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,077h,077h,077h,077h,077h,077h,0f0h	; bd77  .........wwwwww.
	defb 00fh,066h,066h,066h,066h,066h,066h,0f0h,00fh,055h,055h,055h,055h,055h,055h,0f0h	; bd87  .ffffff..UUUUUU.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,077h,077h,077h,077h,077h,077h,0f0h	; bd97  .........wwwwww.
	defb 00fh,066h,066h,066h,066h,066h,066h,0f0h,00fh,055h,055h,055h,055h,055h,055h,0f0h	; bda7  .ffffff..UUUUUU.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,077h,077h,077h,077h,077h,077h,0f0h	; bdb7  .........wwwwww.
	defb 00fh,066h,066h,066h,066h,066h,066h,0f0h,00fh,055h,055h,055h,055h,055h,055h,0f0h	; bdc7  .ffffff..UUUUUU.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,077h,077h,077h,077h,077h,077h,0f0h	; bdd7  .........wwwwww.
	defb 00fh,066h,066h,066h,066h,066h,066h,0f0h,00fh,055h,055h,055h,055h,055h,055h,0f0h	; bde7  .ffffff..UUUUUU.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,077h,077h,077h,077h,077h,077h,0f0h	; bdf7  .........wwwwww.
	defb 00fh,066h,066h,066h,066h,066h,066h,0f0h,00fh,055h,055h,055h,055h,055h,055h,0f0h	; be07  .ffffff..UUUUUU.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,077h,077h,077h,077h,077h,077h,0f0h	; be17  .........wwwwww.
	defb 00fh,066h,066h,066h,066h,066h,066h,0f0h,00fh,055h,055h,055h,055h,055h,055h,0f0h	; be27  .ffffff..UUUUUU.
	defb 00fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,00eh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h	; be37  ................
	defb 00ch,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,008h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h	; be47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be57  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be67  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be77  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be87  ................
	defb 000h,00fh,0ffh,0ffh,0ffh,0ffh,0f0h,000h,000h,00fh,0ffh,0ffh,0ffh,0ffh,0e0h,000h	; be97  ................
	defb 000h,00fh,0ffh,0ffh,0ffh,0ffh,0c0h,000h,000h,00fh,0ffh,0ffh,0ffh,0ffh,080h,000h	; bea7  ................
	defb 000h,00fh,000h,000h,000h,000h,000h,000h,000h,00fh,07eh,07eh,066h,07eh,000h,000h	; beb7  ..........~~f~..
	defb 000h,00fh,018h,018h,07eh,060h,000h,000h,000h,00fh,018h,018h,07eh,078h,000h,000h	; bec7  ....~`......~x..
	defb 00fh,0f0h,018h,018h,066h,060h,01fh,0f0h,00fh,0ffh,018h,07eh,066h,07eh,03fh,0e0h	; bed7  ....f`.....~f~?.
	defb 00fh,0ffh,018h,07eh,066h,07eh,07fh,0c0h,00fh,0ffh,000h,000h,000h,000h,0ffh,080h	; bee7  ...~f~..........
	defb 00fh,000h,000h,000h,000h,000h,000h,050h,00fh,03ch,03ch,000h,000h,03ch,03ch,0b0h	; bef7  .......P.<<..<<.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,076h,076h,003h,000h,076h,076h,0f0h	; bf07  .........vv..vv.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,066h,066h,003h,000h,066h,066h,0f0h	; bf17  .........ff..ff.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,066h,066h,000h,000h,066h,066h,0f0h	; bf27  .........ff..ff.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,066h,066h,003h,000h,066h,066h,0f0h	; bf37  .........ff..ff.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,06eh,06eh,003h,000h,06eh,06eh,0f0h	; bf47  .........nn..nn.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,03ch,03ch,000h,000h,03ch,03ch,0f0h	; bf57  .........<<..<<.
	defb 00fh,000h,000h,000h,000h,000h,000h,0f0h,00fh,000h,000h,000h,000h,000h,000h,0f0h	; bf67  ................
	defb 00fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,00eh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h	; bf77  ................
	defb 00ch,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,008h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h	; bf87  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf97  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfa7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfc7  ................
	defb 00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0e0h	; bfd7  ................
	defb 00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0c0h,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,080h	; bfe7  ................
	defb 00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,050h,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0b0h	; bff7  .......P........
	defb 00fh,0e3h,01dh,031h,0bah,0cdh,0d7h,0f0h,00fh,0f2h,0bbh,069h,0cbh,04ch,0ffh,0f0h	; c007  ...1.......i.L..
	defb 00fh,0bfh,0ffh,0ffh,0ffh,0ffh,0e5h,0f0h,00fh,0e7h,000h,000h,000h,000h,0e7h,0f0h	; c017  ................
	defb 00fh,0ech,000h,000h,000h,000h,03fh,0f0h,00fh,0b8h,000h,00fh,0f0h,000h,019h,0f0h	; c027  ......?.........
	defb 00fh,098h,000h,00fh,0f0h,000h,01dh,0f0h,00fh,0f0h,000h,00fh,0f0h,000h,00fh,0f0h	; c037  ................
	defb 00fh,0f0h,0ffh,0ffh,0ffh,0ffh,00dh,0f0h,00fh,0b0h,084h,020h,004h,021h,00bh,0f0h	; c047  ........... .!..
	defb 00fh,0f0h,084h,020h,004h,021h,00fh,0f0h,00fh,090h,084h,03fh,0fch,021h,009h,0f0h	; c057  ... .!.....?.!..
	defb 00fh,0b0h,084h,000h,000h,021h,009h,0f0h,00fh,0f0h,084h,000h,000h,021h,00fh,0f0h	; c067  .....!.......!..
	defb 00fh,0f0h,084h,000h,000h,021h,00bh,0f0h,00fh,090h,084h,000h,000h,021h,00fh,0f0h	; c077  .....!.......!..
	defb 00fh,090h,084h,000h,000h,021h,00dh,0f0h,00fh,0f0h,087h,0ffh,0ffh,0e1h,00dh,0f0h	; c087  .....!..........
	defb 00fh,0f0h,080h,010h,008h,001h,00fh,0f0h,00fh,0d0h,080h,00ch,030h,001h,009h,0f0h	; c097  ............0...
	defb 00fh,0b0h,080h,003h,0c0h,001h,00dh,0f0h,00fh,0f0h,080h,000h,000h,001h,00fh,0f0h	; c0a7  ................
	defb 00fh,0f0h,080h,000h,000h,001h,00bh,0f0h,00fh,090h,080h,000h,000h,001h,00fh,0f0h	; c0b7  ................
	defb 00fh,0d0h,080h,000h,000h,001h,009h,0f0h,00fh,0f0h,080h,000h,000h,001h,009h,0f0h	; c0c7  ................
	defb 00fh,0f0h,080h,000h,000h,001h,00fh,0f0h,00fh,090h,080h,000h,000h,001h,00fh,0f0h	; c0d7  ................
	defb 00fh,090h,080h,000h,000h,001h,00dh,0f0h,00fh,0f0h,080h,000h,000h,001h,00fh,0f0h	; c0e7  ................
	defb 00fh,0d0h,080h,000h,000h,001h,009h,0f0h,00fh,0b0h,080h,000h,000h,001h,00fh,0f0h	; c0f7  ................
	defb 00fh,0f0h,080h,003h,0c0h,001h,00bh,0f0h,00fh,0d0h,080h,00ch,030h,001h,00dh,0f0h	; c107  ............0...
	defb 00fh,0d0h,080h,010h,008h,001h,00fh,0f0h,00fh,0f0h,080h,010h,008h,001h,00fh,0f0h	; c117  ................
	defb 00fh,090h,080h,020h,004h,001h,00bh,0f0h,00fh,0b0h,080h,020h,004h,001h,00bh,0f0h	; c127  ... ....... ....
	defb 00fh,0f0h,0ffh,0ffh,0ffh,0ffh,00fh,0f0h,00fh,0d0h,080h,020h,004h,001h,00dh,0f0h	; c137  ........... ....
	defb 00fh,0f0h,080h,020h,004h,001h,00bh,0f0h,00fh,090h,080h,010h,008h,001h,00fh,0f0h	; c147  ... ............
	defb 00fh,090h,080h,010h,008h,001h,009h,0f0h,00fh,0f0h,080h,00ch,030h,001h,009h,0f0h	; c157  ............0...
	defb 00fh,0f0h,080h,003h,0c0h,001h,00fh,0f0h,00fh,0d0h,080h,000h,000h,001h,00fh,0f0h	; c167  ................
	defb 00fh,090h,080h,000h,000h,001h,009h,0f0h,00fh,0b0h,080h,000h,000h,001h,00bh,0f0h	; c177  ................
	defb 00fh,0d0h,080h,000h,000h,001h,00dh,0f0h,00fh,0f0h,080h,000h,000h,001h,00fh,0f0h	; c187  ................
	defb 00fh,0b0h,080h,000h,000h,001h,00fh,0f0h,00fh,0b0h,080h,000h,000h,001h,00bh,0f0h	; c197  ................
	defb 00fh,0d0h,080h,000h,000h,001h,009h,0f0h,00fh,0f0h,080h,000h,000h,001h,00fh,0f0h	; c1a7  ................
	defb 00fh,090h,080h,000h,000h,001h,00dh,0f0h,00fh,0d0h,080h,000h,000h,001h,00bh,0f0h	; c1b7  ................
	defb 00fh,0b0h,080h,003h,0c0h,001h,00bh,0f0h,00fh,0f0h,080h,00ch,030h,001h,00fh,0f0h	; c1c7  ............0...
	defb 00fh,0f0h,080h,010h,008h,001h,00dh,0f0h,00fh,090h,087h,0ffh,0ffh,0e1h,00fh,0f0h	; c1d7  ................
	defb 00fh,090h,084h,000h,000h,021h,00bh,0f0h,00fh,0f0h,084h,000h,000h,021h,00fh,0f0h	; c1e7  .....!.......!..
	defb 00fh,0d0h,084h,000h,000h,021h,00fh,0f0h,00fh,0b0h,084h,000h,000h,021h,009h,0f0h	; c1f7  .....!.......!..
	defb 00fh,0b0h,084h,000h,000h,021h,009h,0f0h,00fh,0f0h,084h,03fh,0fch,021h,00fh,0f0h	; c207  .....!.....?.!..
	defb 00fh,0d0h,084h,020h,004h,021h,00dh,0f0h,00fh,090h,084h,020h,004h,021h,00bh,0f0h	; c217  ... .!..... .!..
	defb 00fh,0f0h,0ffh,0ffh,0ffh,0ffh,00bh,0f0h,00fh,090h,000h,00fh,0f0h,000h,00fh,0f0h	; c227  ................
	defb 00fh,098h,000h,00fh,0f0h,000h,01dh,0f0h,00fh,0f8h,000h,00fh,0f0h,000h,019h,0f0h	; c237  ................
	defb 00fh,0e4h,000h,000h,000h,000h,03fh,0f0h,00fh,0d7h,000h,000h,000h,000h,0e5h,0f0h	; c247  ......?.........
	defb 00fh,0ddh,0ffh,0ffh,0ffh,0ffh,0e7h,0f0h,00fh,0f9h,029h,0e4h,0b7h,03ch,07dh,0f0h	; c257  ..........)..<}.
	defb 00fh,0ffh,03dh,07ch,0d3h,0ach,0ddh,0f0h,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h	; c267  ..=|............
	defb 00fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,00eh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h	; c277  ................
	defb 00ch,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,008h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h	; c287  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c297  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c2a7  ................

; ----------------------------------------------------------------------
; DATOS colores_del_tablero: Lo mismo
;   0xc2b7..0xc8b7  (1536 bytes)
DATA_colores_del_tablero:
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,08ah,06ah,06ah,06ah,06ah,06ah,06ah	; c2b7  jjjjjjjjj.jjjjjj
	defb 06ah,08ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,08ah,06ah,06ah,06ah,06ah,06ah,06ah	; c2c7  j.jjjjjjj.jjjjjj
	defb 08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; c2d7  ........jjjjjjjj
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; c2e7  jjjjjjjjjjjjjjjj
	defb 06ah,0f1h,051h,06ah,06ah,061h,061h,0fah,06ah,0ffh,05fh,06ah,06ah,099h,069h,0fah	; c2f7  j.Qjjaa.j._jj.i.
	defb 06ah,0ffh,05fh,06ah,06ah,099h,069h,0fah,06ah,0f7h,057h,06ah,06ah,098h,068h,0fah	; c307  j._jj.i.j.Wjj.h.
	defb 06ah,0f7h,057h,08ah,086h,098h,068h,0fah,06ah,0f7h,057h,06ah,06ah,098h,068h,0fah	; c317  j.W...h.j.Wjj.h.
	defb 06ah,05fh,057h,06ah,06ah,069h,06ah,0fah,06ah,05fh,057h,06ah,06ah,069h,06ah,0fah	; c327  j_Wjjij.j_Wjjij.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c337  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c347  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c357  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c367  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c377  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c387  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c397  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c3a7  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c3b7  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c3c7  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c3d7  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c3e7  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c3f7  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c407  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c417  jaaaaaa.jaaaaaa.
	defb 06ah,061h,061h,061h,061h,061h,061h,0fah,06ah,061h,061h,061h,061h,061h,061h,0fah	; c427  jaaaaaa.jaaaaaa.
	defb 06ah,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fah,06ah,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fah	; c437  j.......j.......
	defb 06ah,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fah,06ah,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bah	; c447  j.......j.......
	defb 06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah	; c457  j.......j.......
	defb 06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah	; c467  j.......j.......
	defb 06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah	; c477  j.......j.......
	defb 06ah,08ah,08ah,08ah,08ah,08ah,06ah,08ah,06ah,08ah,08ah,08ah,08ah,08ah,06ah,08ah	; c487  j.....j.j.....j.
	defb 06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,08ah	; c497  j.......jjjjjjj.
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,08ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; c4a7  jjjjjjj.jjjjjjjj
	defb 06ah,06ah,031h,031h,031h,031h,06ah,06ah,06ah,06ah,0f1h,0f1h,0f1h,0f1h,06ah,06ah	; c4b7  jj1111jjjj....jj
	defb 06ah,06ah,0e1h,0e1h,0e1h,0e1h,06ah,06ah,06ah,06ah,071h,071h,071h,071h,06ah,06ah	; c4c7  jj....jjjjqqqqjj
	defb 08ah,086h,071h,071h,071h,071h,08ah,08ah,06ah,06ah,051h,051h,051h,051h,06ah,06ah	; c4d7  ..qqqq..jjQQQQjj
	defb 06ah,06ah,041h,041h,041h,041h,06ah,06ah,06ah,06ah,031h,031h,031h,031h,06ah,06ah	; c4e7  jjAAAAjjjj1111jj
	defb 06ah,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0fah,06ah,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0fah	; c4f7  j.......j.......
	defb 06ah,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0fah,06ah,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0fah	; c507  j.......j.......
	defb 06ah,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0fah,06ah,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0fah	; c517  j.......j.......
	defb 06ah,0f1h,0f1h,0f1h,0f1h,0f1h,071h,0fah,06ah,071h,071h,071h,071h,071h,071h,0fah	; c527  j.....q.jqqqqqq.
	defb 06ah,071h,0e1h,0e1h,0e1h,0e1h,0e1h,0fah,06ah,071h,071h,071h,071h,071h,071h,0fah	; c537  jq......jqqqqqq.
	defb 06ah,0e1h,0e1h,0e1h,0e1h,0e1h,051h,0fah,06ah,051h,051h,051h,051h,051h,051h,0fah	; c547  j.....Q.jQQQQQQ.
	defb 06ah,051h,0e1h,0e1h,0e1h,0e1h,0e1h,0fah,06ah,051h,051h,051h,051h,051h,051h,0fah	; c557  jQ......jQQQQQQ.
	defb 06ah,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0fah,06ah,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0fah	; c567  j.......j.......
	defb 06ah,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fah,06ah,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fah	; c577  j.......j.......
	defb 06ah,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fah,06ah,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bah	; c587  j.......j.......
	defb 06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah	; c597  j.......j.......
	defb 06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah	; c5a7  j.......j.......
	defb 06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah	; c5b7  j.......j.......
	defb 06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,06ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah	; c5c7  j.......j.......
	defb 08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; c5d7  ........jjjjjjjj
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; c5e7  jjjjjjjjjjjjjjjj
	defb 06ah,01ch,01ch,01ch,01ch,01ch,01ch,0fah,06ah,01ch,01ch,01ch,01ch,01ch,01ch,0fah	; c5f7  j.......j.......
	defb 06ah,01ch,01ch,01ch,01ch,01ch,01ch,0fah,06ah,01ch,01ch,01ch,01ch,01ch,01ch,0fah	; c607  j.......j.......
	defb 06ah,01ch,01ch,01ch,01ch,01ch,01ch,0fah,06ah,01ch,0ech,0ech,0ech,0ech,01ch,0fah	; c617  j.......j.......
	defb 06ah,01ch,0ech,0ech,0ech,0ech,01ch,0fah,06ah,01ch,0ech,09ch,09ch,0ech,01ch,0fah	; c627  j.......j.......
	defb 06ah,01ch,0ech,0ach,0ach,0ech,01ch,0fah,06ah,01ch,0ech,0bch,0bch,0ech,01ch,0fah	; c637  j.......j.......
	defb 06ah,01ch,0ech,0ech,0ech,0ech,01ch,0fah,06ah,01ch,0ech,0ech,0ech,0ech,01ch,0fah	; c647  j.......j.......
	defb 06ah,01ch,0ech,0ech,0ech,0ech,01ch,0fah,06ah,01ch,0ech,0ech,0ech,0ech,01ch,0fah	; c657  j.......j.......
	defb 06ah,01ch,0ech,0ech,0ech,0ech,01ch,0fah,06ah,01ch,0ech,0ech,0fch,0ech,01ch,0fah	; c667  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c677  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c687  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c697  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c6a7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c6b7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c6c7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c6d7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c6e7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c6f7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c707  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c717  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c727  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c737  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c747  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c757  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c767  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c777  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c787  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c797  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c7a7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c7b7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c7c7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c7d7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c7e7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c7f7  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c807  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah	; c817  j.......j.......
	defb 06ah,01ch,0ech,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,0ech,0b2h,0b2h,0f2h,012h,0fah	; c827  j.......j.......
	defb 06ah,01ch,01ch,0a2h,0a2h,0f2h,012h,0fah,06ah,01ch,01ch,092h,092h,0f2h,012h,0fah	; c837  j.......j.......
	defb 06ah,01ch,01ch,0f2h,0f2h,0f2h,012h,0fah,06ah,01ch,01ch,0f2h,0f2h,0f2h,012h,0fah	; c847  j.......j.......
	defb 06ah,01ch,01ch,013h,013h,013h,012h,0fah,06ah,01ch,01ch,013h,013h,013h,013h,0fah	; c857  j.......j.......
	defb 06ah,01ch,01ch,013h,013h,013h,013h,0fah,06ah,01ch,01ch,013h,013h,013h,013h,0fah	; c867  j.......j.......
	defb 06ah,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fah,06ah,0fah,0fah,0fbh,0fbh,0fbh,0fah,0fah	; c877  j.......j.......
	defb 06ah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,06ah,0bah,0bah,0bah,0bah,0bah,0bah,0bah	; c887  j.......j.......
	defb 06ah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,06ah,0fah,0fah,0fah,0fah,0fah,0fah,0fah	; c897  j.......j.......
	defb 06ah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,06ah,0fah,0fah,0fah,0fah,0fah,0fah,0fah	; c8a7  j.......j.......

; ----------------------------------------------------------------------
; DATOS suelto_C8B7: El ultimo byte de la cinta; nadie lo lee
;   0xc8b7..0xc8b8  (1 bytes)
DATA_suelto_C8B7:
	defb 0e1h	; c8b7
