; ==========================================================================
; EMILIO BUTRAGUENO FUTBOL - MSX (Topo Soft) - el cargador, lo que lee la cinta
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0d87c


; ======================================================================
; CODIGO 0xd87c..0xd93d  (193 bytes)
; ======================================================================


lee_un_bloque:		; La LD-BYTES del Spectrum, con los puertos del MSX: IX donde y DE cuantos
	di			;d87c   ; sin interrupciones mientras: la rutina: para el motor y pone el borde negro
	ld hl,fin_de_lectura		;d87d   ; la rutina: para el motor y pone el borde negro
	push hl			;d880   ; guarda HL: se saca mas adelante, en otra parte
	push af			;d881   ; guarda A y banderas: hace falta para otra cosa (el mezclador del PSG)
	ld a,007h		;d882   ; el mezclador del PSG
	out (0a0h),a		;d884   ; elige el registro del PSG
	ld a,03fh		;d886   ; las tres voces, calladas
	out (0a1h),a		;d888   ; su valor
	ld a,008h		;d88a   ; el bit 4, a cero: en marcha el motor
	out (0abh),a		;d88c   ; el motor de la cinta y la tecla de mayusculas
	ld a,00eh		;d88e   ; por ese registro llega la senial de la cinta
	out (0a0h),a		;d890   ; elige el registro del PSG
	pop af			;d892   ; A y banderas otra vez: asi queda sin Z
	inc d			;d893   ; asi queda sin Z, que quiere decir "falta la marca"
	ex af,af'			;d894   ; guarda A en el otro juego: el color y el bit que se espera
	dec d			;d895
	di			;d896   ; sin interrupciones mientras: el color y el bit que se espera
	ld a,005h		;d897   ; el color y el bit que se espera
	ld c,a			;d899
	cp a			;d89a   ; con Z y sin acarreo
busca_el_tono:		; Espera un cambio en la senial
	call mide_un_cambio		;d89b   ; cuenta hasta que cambia la senial y mueve el color del borde
	jr nc,busca_el_tono		;d89e   ; no: espera un cambio en la senial
	ld hl,00415h		;d8a0   ; un segundo largo de espera, por si es ruido
busca_el_tono_1:
	djnz busca_el_tono_1		;d8a3   ; repite desde 0xD8A3, B vueltas
	dec hl			;d8a5
	ld a,h			;d8a6   ; queda algo en HL?
	or l			;d8a7   ; cero si los dos bytes de HL lo son
	jr nz,busca_el_tono_1		;d8a8   ; no: atras, a 0xD8A3
	call mide_dos_cambios		;d8aa   ; para un bit entero
	jr nc,busca_el_tono		;d8ad   ; no: espera un cambio en la senial
cuenta_el_tono:		; 256 cambios seguidos
	ld b,09ch		;d8af   ; lo que tarda el tono
	call mide_dos_cambios		;d8b1   ; para un bit entero
	jr nc,busca_el_tono		;d8b4   ; no: espera un cambio en la senial
	ld a,0c6h		;d8b6   ; si los cambios van muy seguidos, no es el tono
	cp b			;d8b8
	jr nc,busca_el_tono		;d8b9   ; no: espera un cambio en la senial
	inc h			;d8bb
	jr nz,cuenta_el_tono		;d8bc   ; no: 256 cambios seguidos
espera_la_sincronia:		; El pulso corto que acaba el tono
	ld b,0c9h		;d8be   ; el pulso corto es mucho mas breve
	call mide_un_cambio		;d8c0   ; cuenta hasta que cambia la senial y mueve el color del borde
	jr nc,busca_el_tono		;d8c3   ; no: espera un cambio en la senial
	ld a,b			;d8c5
	cp 0d4h		;d8c6   ; todavia es el tono
	jr nc,espera_la_sincronia		;d8c8   ; no: el pulso corto que acaba el tono
	call mide_un_cambio		;d8ca   ; cuenta hasta que cambia la senial y mueve el color del borde
	ret nc			;d8cd   ; sale de espera_la_sincronia si mide_un_cambio vuelve con NC
	ld h,000h		;d8ce   ; la suma de comprobacion empieza en cero
	ld b,0b0h		;d8d0
	jr cuenta_un_byte_1		;d8d2   ; adelante, a 0xD8EC: un uno que saldra por arriba al octavo bit
un_byte_leido:		; El primero es la marca y los demas van a la memoria
	ex af,af'			;d8d4   ; guarda A en el otro juego: el byte leido, a la memoria
	jr nz,un_byte_leido_1		;d8d5   ; no: adelante, a 0xD8DC: la marca tiene que ser la pedida
	ld (ix+000h),l		;d8d7   ; el byte leido, a la memoria
	jr un_byte_leido_2		;d8da   ; adelante, a 0xD8E6: un uno que saldra por arriba al octavo bit
un_byte_leido_1:
	rr c		;d8dc
	xor l			;d8de   ; la marca tiene que ser la pedida
	ret nz			;d8df   ; sale de un_byte_leido si no es cero: la marca tiene que ser la pedida
	ld a,c			;d8e0
	rla			;d8e1
	ld c,a			;d8e2
	inc de			;d8e3   ; DE al byte siguiente, para la proxima
	jr cuenta_un_byte		;d8e4   ; uno menos por leer
un_byte_leido_2:
	inc ix		;d8e6   ; IX al byte siguiente
cuenta_un_byte:		; Uno menos por leer
	dec de			;d8e8
	ex af,af'			;d8e9   ; guarda A en el otro juego: un uno que saldra por arriba al octavo bit
	ld b,0b2h		;d8ea
cuenta_un_byte_1:
	ld l,001h		;d8ec   ; un uno que saldra por arriba al octavo bit
un_bit:		; Dos pulsos largos son un 1 y dos cortos un 0
	call mide_dos_cambios		;d8ee   ; para un bit entero
	ret nc			;d8f1   ; sale de un_bit si mide_dos_cambios vuelve con NC
	ld a,0cbh		;d8f2   ; mas largo que esto es un uno
	cp b			;d8f4
	rl l		;d8f5   ; el bit entra por abajo
	ld b,0b0h		;d8f7
	jp nc,un_bit		;d8f9   ; no: dos pulsos largos son un 1 y dos cortos un 0
	ld a,h			;d8fc
	xor l			;d8fd   ; se suma a la comprobacion
	ld h,a			;d8fe
	ld a,d			;d8ff   ; DE es cero? (se suma a la comprobacion)
	or e			;d900   ; cero si los dos bytes de DE lo son
	jr nz,un_byte_leido		;d901   ; no: el primero es la marca y los demas van a la memoria
	ld a,h			;d903
	cp 001h		;d904   ; bien leido, si la suma da cero
	ret			;d906   ; sale con las banderas de esa comparacion de un_bit
mide_dos_cambios:		; Para un bit entero
	call mide_un_cambio		;d907   ; cuenta hasta que cambia la senial y mueve el color del borde
	ret nc			;d90a   ; sale de mide_dos_cambios si mide_un_cambio vuelve con NC
mide_un_cambio:		; Cuenta hasta que cambia la senial y mueve el color del borde
	ld a,016h		;d90b   ; una espera fija antes de empezar a contar
mide_un_cambio_1:
	dec a			;d90d
	jr nz,mide_un_cambio_1		;d90e   ; no: atras, a 0xD90D: cuenta una vuelta
	and a			;d910   ; mira si A es cero
mide_un_cambio_2:
	inc b			;d911   ; cuenta una vuelta
	nop			;d912
	ret z			;d913   ; sale de mide_un_cambio si es cero: cuenta una vuelta
	ld a,000h		;d914   ; donde el Spectrum lee la fila de la tecla de parar
	in a,(0a2h)		;d916   ; lo que lee el PSG
	cpl			;d918
	xor c			;d919
	and 080h		;d91a
	jp z,mide_un_cambio_2		;d91c   ; no ha cambiado: otra vuelta
	ld a,c			;d91f
	cpl			;d920   ; el bit que se espera ahora es el contrario
	ld c,a			;d921
	ld a,r		;d922   ; el borde, de un color cualquiera: el registro R
	and 00fh		;d924
	out (099h),a		;d926   ; al VDP
	ld a,087h		;d928   ; registro 7, el color del borde
	out (099h),a		;d92a   ; al VDP
	scf			;d92c   ; acarreo: mide_un_cambio dice que no
	ret			;d92d   ; sale con acarreo de mide_un_cambio
fin_de_lectura:		; Para el motor y pone el borde negro
	ld e,013h		;d92e   ; un resto: E no se usa
	ld a,009h		;d930   ; para el motor
	out (0abh),a		;d932   ; el motor de la cinta y la tecla de mayusculas
	ld a,001h		;d934   ; borde negro
	out (099h),a		;d936   ; al VDP
	ld a,087h		;d938   ; registro 7
	out (099h),a		;d93a   ; al VDP
	ret			;d93c   ; fin de fin_de_lectura

; ----------------------------------------------------------------------
; DATOS suelto_D93D: Un POP HL detras del final; nadie lo usa
;   0xd93d..0xd93e  (1 bytes)
DATA_suelto_D93D:
	defb 0e1h	; d93d
