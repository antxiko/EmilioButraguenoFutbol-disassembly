; ==========================================================================
; EMILIO BUTRAGUENO FUTBOL - MSX (Topo Soft) - el cargador
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0d6d8


; ======================================================================
; CODIGO 0xd6d8..0xd736  (94 bytes)
; ======================================================================


carga_y_ejecuta:		; RAM en las cuatro paginas, los cuatro bloques y a jugar
	call 00041h		;d6d8   ; BIOS DISSCR - Inhibits the screen display | DISSCR, en la BIOS: la pantalla, apagada mientras tanto
	call busca_la_ram		;d6db   ; RAM en las cuatro paginas
	call ram_en_la_2		;d6de   ; RAM en 0x8000
	ld ix,088b8h		;d6e1   ; la pantalla de carga y la rutina que la pinta
	ld de,03064h		;d6e5   ; 12.388 bytes
	xor a			;d6e8   ; la marca de los cuatro bloques es cero
	scf			;d6e9   ; con acarreo: cargar, y no comprobar
	call 0d87ch		;d6ea
	call 088b8h		;d6ed   ; se ensenia mientras se lee lo demas
	call ram_en_la_0		;d6f0   ; RAM donde estaba la BIOS
	call ram_en_la_1		;d6f3   ; RAM donde estaba el BASIC
	ld ix,01000h		;d6f6   ; la primera parte del programa
	ld de,03000h		;d6fa   ; 12.288 bytes
	xor a			;d6fd   ; A a cero, y sin acarreo
	scf			;d6fe   ; con acarreo: cargar
	call 0d87ch		;d6ff
	ld ix,04000h		;d702   ; la segunda, justo detras
	ld de,02ab2h		;d706   ; 10.930 bytes
	xor a			;d709   ; A a cero, y sin acarreo
	scf			;d70a   ; con acarreo: cargar
	call 0d87ch		;d70b
	ld ix,08400h		;d70e   ; la tercera
	ld de,044b8h		;d712   ; 17.592 bytes, hasta 0xC8B7
	xor a			;d715   ; A a cero, y sin acarreo
	scf			;d716   ; con acarreo: cargar
	call 0d87ch		;d717
mira_si_hay_un_cambio:		; Si en 0xDAC0 hay tres RET seguidos, escribe los bytes que digan los de detras
	di			;d71a   ; nadie ha mirado si las cuatro lecturas han ido bien
	ld hl,0dac0h		;d71b   ; 0xDAC0 cae fuera de todo lo que carga la cinta
	ld b,003h		;d71e   ; tres RET seguidos son la senial
cuenta_los_ret:		; Tienen que ser tres
	ld a,(hl)			;d720   ; lee 0xDAC0 cae fuera de todo lo que carga la cinta
	cp 0c9h		;d721   ; 0xC9, un RET
	jr nz,empieza_el_programa		;d723   ; no estan: a jugar sin mas
	inc hl			;d725   ; HL al byte siguiente: cuantos bytes hay que cambiar
	djnz cuenta_los_ret		;d726   ; repite desde 0xD720, 3 vueltas: 0xC9, un RET
	ld b,(hl)			;d728   ; cuantos bytes hay que cambiar
	inc hl			;d729   ; HL al byte siguiente: la direccion
escribe_un_byte_del_cambio:		; Direccion y valor, tantas veces como diga la cuenta
	ld e,(hl)			;d72a   ; la direccion
	inc hl			;d72b   ; HL al byte siguiente de 0xDAC0 cae fuera de todo lo que carga
	ld d,(hl)			;d72c   ; D, byte alto de 0xDAC0 cae fuera de todo lo que carga la cinta
	inc hl			;d72d   ; HL al byte siguiente: y lo que va en ella
	ld a,(hl)			;d72e   ; y lo que va en ella
	inc hl			;d72f   ; HL al byte siguiente de 0xDAC0 cae fuera de todo lo que carga
	ld (de),a			;d730   ; lo guarda donde apunta DE: y lo que va en ella
	djnz escribe_un_byte_del_cambio		;d731   ; repite desde 0xD72A, B vueltas: la direccion
empieza_el_programa:		; En 0x1000, haya cambio o no
	jp 01000h		;d733

; ----------------------------------------------------------------------
; DATOS ranuras_apuntadas: Las de antes y las de la RAM, primaria y secundaria
;   0xd736..0xd73a  (4 bytes)
DATA_ranuras_apuntadas:
	defb 000h,000h,000h,000h	; d736

; ======================================================================
; CODIGO 0xd73a..0xd802  (200 bytes)
; ======================================================================


ranura_de_antes_en_la_0:		; Como 0xD749, con lo que habia al empezar; nadie la llama
	ld hl,0d737h		;d73a   ; las que habia al empezar
	jr mascaras_de_la_0		;d73d   ; los dos bits de la pagina 0
ranura_de_antes_en_la_1:		; Lo mismo para la pagina 1; nadie la llama
	ld hl,0d737h		;d73f   ; las que habia al empezar
	jr mascaras_de_la_1		;d742   ; los dos bits de la pagina 1
ranura_de_antes_en_la_2:		; Lo mismo para la pagina 2; nadie la llama
	ld hl,0d737h		;d744   ; las que habia al empezar
	jr mascaras_de_la_2		;d747   ; los dos bits de la pagina 2
ram_en_la_0:		; La RAM que ha encontrado busca_la_ram, en 0x0000
	ld hl,0d739h		;d749   ; las que ha dejado busca_la_ram
	jr mascaras_de_la_0		;d74c   ; los dos bits de la pagina 0
ram_en_la_1:		; En 0x4000
	ld hl,0d739h		;d74e   ; las que ha dejado busca_la_ram
	jr mascaras_de_la_1		;d751   ; los dos bits de la pagina 1
ram_en_la_2:		; En 0x8000
	ld hl,0d739h		;d753   ; las que ha dejado busca_la_ram
	jr mascaras_de_la_2		;d756   ; los dos bits de la pagina 2
mascaras_de_la_0:		; Los dos bits de la pagina 0
	ld d,003h		;d758   ; los dos bits de esa pagina
	ld e,0fch		;d75a   ; y los otros seis
	jr cambia_la_ranura		;d75c   ; primero la secundaria y luego la primaria
mascaras_de_la_1:		; Los dos bits de la pagina 1
	ld d,00ch		;d75e   ; los dos bits de esa pagina
	ld e,0f3h		;d760   ; y los otros seis
	jr cambia_la_ranura		;d762   ; primero la secundaria y luego la primaria
mascaras_de_la_2:		; Los dos bits de la pagina 2
	ld d,030h		;d764   ; los dos bits de esa pagina
	ld e,0cfh		;d766   ; y los otros seis
cambia_la_ranura:		; Primero la secundaria y luego la primaria
	di			;d768   ; sin interrupciones mientras: la secundaria se lee del reves
	ld a,(hl)			;d769   ; lee las que ha dejado busca_la_ram
	and d			;d76a
	ld b,a			;d76b
	ld a,(0ffffh)		;d76c   ; la secundaria se lee del reves
	cpl			;d76f
	and e			;d770
	or b			;d771   ; lo de las otras paginas no se toca
	ld (0ffffh),a		;d772
	dec hl			;d775   ; delante esta la primaria
	ld a,(hl)			;d776   ; lee las que ha dejado busca_la_ram
	and d			;d777
	ld b,a			;d778
	in a,(0a8h)		;d779   ; las ranuras de las cuatro paginas
	and e			;d77b
	or b			;d77c
	out (0a8h),a		;d77d   ; las ranuras de las cuatro paginas
	ret			;d77f   ; fin de cambia_la_ranura
busca_la_ram:		; En las paginas 1, 2 y 0, y apunta las ranuras
	di			;d780   ; sin interrupciones mientras: el byte que la prueba va a estropear
	ld a,(08000h)		;d781   ; el byte que la prueba va a estropear
	push af			;d784   ; guarda A y banderas mientras llama a apunta_las_de_antes y prueba_una_pagina
	call apunta_las_de_antes		;d785   ; como estaban las ranuras al empezar
	ld hl,00024h		;d788   ; ENASLT, en la BIOS
	ld (0d7e3h),hl		;d78b   ; lo escribe dentro de la instruccion de 0xD7E2
	ld hl,04000h		;d78e   ; la pagina 1: el BASIC
	call prueba_una_pagina		;d791   ; las dieciseis ranuras, hasta que lo escrito se lee
	ld hl,08000h		;d794   ; la pagina 2
	call prueba_una_pagina		;d797   ; las dieciseis ranuras, hasta que lo escrito se lee
	ld hl,0d802h		;d79a   ; la copia de esa misma rutina
	ld de,0afc8h		;d79d   ; en RAM alta, para cuando no haya BIOS
	ld bc,0007ah		;d7a0   ; 122 bytes
	ldir		;d7a3   ; copia la copia de esa misma rutina en: en RAM alta
	ld hl,0afc8h		;d7a5   ; desde aqui se llama a la copia
	ld (0d7e3h),hl		;d7a8   ; lo escribe dentro de la instruccion de 0xD7E2
	ld hl,00000h		;d7ab   ; la pagina 0: la BIOS
	call prueba_una_pagina		;d7ae   ; las dieciseis ranuras, hasta que lo escrito se lee
	call apunta_las_de_la_ram		;d7b1   ; como quedan
	ld a,(0d736h)		;d7b4   ; deja las ranuras como estaban
	out (0a8h),a		;d7b7   ; las ranuras de las cuatro paginas
	ld a,(0d737h)		;d7b9
	ld (0ffffh),a		;d7bc
	pop af			;d7bf   ; A y banderas otra vez: y el byte, en su sitio
	ld (08000h),a		;d7c0   ; y el byte, en su sitio
	ei			;d7c3   ; vuelven las interrupciones, y con ellas la musica
	ret			;d7c4   ; fin de busca_la_ram
apunta_las_de_antes:		; Como estaban las ranuras al empezar
	ld hl,0d736h		;d7c5   ; las de antes y las de la RAM, primaria y secundaria
	jr apunta_las_ranuras		;d7c8   ; primarias y secundarias
apunta_las_de_la_ram:		; Como quedan
	ld hl,0d738h		;d7ca
apunta_las_ranuras:		; Primarias y secundarias
	in a,(0a8h)		;d7cd   ; las ranuras de las cuatro paginas
	ld (hl),a			;d7cf   ; lo guarda donde apunta HL: las ranuras de las cuatro paginas
	inc hl			;d7d0   ; HL al byte siguiente, que es el que toca
	ld a,(0ffffh)		;d7d1
	cpl			;d7d4   ; se lee del reves
	ld (hl),a			;d7d5   ; lo guarda donde apunta HL: se lee del reves
	ret			;d7d6   ; fin de apunta_las_ranuras
prueba_una_pagina:		; Las dieciseis ranuras, hasta que lo escrito se lee
	ld a,080h		;d7d7   ; ranura con expansor
	ld c,004h		;d7d9
prueba_una_ranura:		; Las cuatro de dentro
	and 083h		;d7db   ; ranura 0 de dentro
	ld b,004h		;d7dd   ; 4 vueltas
prueba_una_de_dentro:		; Escribe 0x20 y 0xFA, y mira si se quedan
	push af			;d7df   ; guarda A y banderas mientras llama a la BIOS
	push bc			;d7e0   ; guarda BC mientras llama a la BIOS
	push hl			;d7e1   ; guarda HL mientras llama a la BIOS
	call 00024h		;d7e2   ; BIOS ENASLT - Switches to specified slot and page definitively | pone esa ranura; la direccion cambia de la BIOS a la copia
	pop hl			;d7e5   ; HL otra vez: si es ROM, no se queda
	ld (hl),020h		;d7e6   ; si es ROM, no se queda
	ld a,(hl)			;d7e8   ; lee el byte que toca
	cp 020h		;d7e9
	jr nz,no_es_ram		;d7eb   ; no: A la siguiente
	ld (hl),0fah		;d7ed   ; y otro valor, por si acaso
	ld a,(hl)			;d7ef   ; lee el byte que toca
	cp 0fah		;d7f0
	jr z,es_ram		;d7f2   ; si: la deja puesta
no_es_ram:		; A la siguiente
	pop bc			;d7f4   ; BC otra vez: la ranura de dentro siguiente
	pop af			;d7f5   ; A y banderas otra vez: la ranura de dentro siguiente
	add a,004h		;d7f6   ; la ranura de dentro siguiente
	djnz prueba_una_de_dentro		;d7f8   ; repite desde 0xD7DF, 4 vueltas: pone esa ranura
	inc a			;d7fa   ; la ranura primaria siguiente
	dec c			;d7fb
	jr nz,prueba_una_ranura		;d7fc   ; no: las cuatro de dentro
	ret			;d7fe   ; fin de no_es_ram
es_ram:		; La deja puesta
	pop bc			;d7ff   ; saca BC, que se guardo antes de llegar aqui
	pop af			;d800   ; saca A y banderas, que se guardo antes de llegar aqui
	ret			;d801   ; fin de es_ram
