; ==========================================================================
; EMILIO BUTRAGUENO FUTBOL - MSX (Topo Soft) - el cargador, el cambio de ranura
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0afc8


; ======================================================================
; CODIGO 0xafc8..0xb040  (120 bytes)
; ======================================================================


pon_la_ranura:		; La de A en la pagina de HL: la ENASLT de la BIOS, copiada para poder quitar la BIOS
	call bits_de_la_ranura		;afc8   ; los dos bits que tocan, y su mascara
	jp m,con_expansor		;afcb   ; salta: primero la de dentro
	in a,(0a8h)		;afce   ; las ranuras de las cuatro paginas
	and c			;afd0   ; quita lo que habia en esa pagina
	or b			;afd1   ; y pone la ranura pedida
	out (0a8h),a		;afd2   ; las ranuras de las cuatro paginas
	ret			;afd4   ; fin de pon_la_ranura
con_expansor:		; Primero la de dentro
	push hl			;afd5   ; guarda HL mientras llama a cambia_la_de_dentro
	call cambia_la_de_dentro		;afd6   ; el registro 0xFFFF de esa ranura
	ld c,a			;afd9   ; que ranura primaria es
	ld b,000h		;afda   ; 0 vueltas
	ld a,l			;afdc
	and h			;afdd
	or d			;afde
	ld hl,0fcc5h		;afdf   ; SLTTBL: lo que hay en cada registro de ranuras de dentro
	add hl,bc			;afe2
	ld (hl),a			;afe3   ; lo guarda en SLTTBL: lo que hay en cada registro de ranuras de dentro
	pop hl			;afe4   ; HL otra vez, como en 0xAFD5
	ld a,c			;afe5
	jr pon_la_ranura		;afe6   ; la de A en la pagina de HL
bits_de_la_ranura:		; Los dos bits que tocan, y su mascara
	push af			;afe8   ; guarda A y banderas: hace falta para otra cosa (los dos bits altos de la direccion)
	ld a,h			;afe9
	rlca			;afea   ; los dos bits altos de la direccion
	rlca			;afeb   ; abajo: el numero de la pagina
	and 003h		;afec   ; el numero de la pagina
	ld e,a			;afee
	ld a,0c0h		;afef
bits_de_la_ranura_1:
	rlca			;aff1   ; la mascara, dos sitios mas arriba
	rlca			;aff2   ; por cada pagina
	dec e			;aff3
	jp p,bits_de_la_ranura_1		;aff4   ; una vez mas que el numero de la pagina
	ld e,a			;aff7
	cpl			;aff8   ; la mascara de las otras tres paginas
	ld c,a			;aff9
	pop af			;affa   ; A y banderas otra vez, como en 0xAFE8
	push af			;affb   ; guarda A y banderas: el bucle lo gasta
	and 003h		;affc
	inc a			;affe
	ld b,a			;afff
	ld a,0abh		;b000   ; 0x00, 0x55, 0xAA o 0xFF: la ranura, repetida en las cuatro paginas
bits_de_la_ranura_2:
	add a,055h		;b002
	djnz bits_de_la_ranura_2		;b004   ; repite desde 0xB002, B vueltas: solo los bits de esta pagina
	ld d,a			;b006
	and e			;b007   ; solo los bits de esta pagina
	ld b,a			;b008
	pop af			;b009   ; A y banderas otra vez, como en 0xAFFB
	and a			;b00a   ; sale sin acarreo, y con Z si A es cero
	ret			;b00b   ; sale con Z si A es cero, y sin acarreo de bits_de_la_ranura
cambia_la_de_dentro:		; El registro 0xFFFF de esa ranura
	push af			;b00c   ; guarda A y banderas: hace falta para otra cosa (la pagina 3, en la ranura pedida)
	ld a,d			;b00d
	and 0c0h		;b00e   ; la pagina 3, en la ranura pedida
	ld c,a			;b010
	pop af			;b011   ; A y banderas otra vez: las ranuras de las cuatro paginas
	push af			;b012   ; guarda A y banderas: hace falta para otra cosa (las ranuras de las cuatro paginas)
	ld d,a			;b013
	in a,(0a8h)		;b014   ; las ranuras de las cuatro paginas
	ld b,a			;b016
	and 03fh		;b017
	or c			;b019
	out (0a8h),a		;b01a   ; las ranuras de las cuatro paginas
	ld a,d			;b01c
	rrca			;b01d   ; los dos bits de la ranura de dentro
	rrca			;b01e   ; abajo
	and 003h		;b01f
	ld d,a			;b021
	ld a,0abh		;b022   ; 0x00, 0x55, 0xAA o 0xFF, otra vez
cambia_la_de_dentro_1:
	add a,055h		;b024
	dec d			;b026
	jp p,cambia_la_de_dentro_1		;b027   ; hasta que se acabe la cuenta
	and e			;b02a
	ld d,a			;b02b
	ld a,e			;b02c
	cpl			;b02d
	ld h,a			;b02e
	ld a,(0ffffh)		;b02f
	cpl			;b032   ; se lee del reves
	ld l,a			;b033
	and h			;b034
	or d			;b035
	ld (0ffffh),a		;b036   ; la ranura de dentro, puesta
	ld a,b			;b039   ; la pagina 3 vuelve a su RAM
	out (0a8h),a		;b03a   ; las ranuras de las cuatro paginas
	pop af			;b03c   ; A y banderas otra vez: de la ranura primaria
	and 003h		;b03d   ; el numero de la ranura primaria
	ret			;b03f   ; fin de cambia_la_de_dentro

; ----------------------------------------------------------------------
; DATOS suelto_B040: 2 bytes que nadie usa
;   0xb040..0xb042  (2 bytes)
DATA_suelto_B040:
	defb 0ffh,0ffh	; b040
