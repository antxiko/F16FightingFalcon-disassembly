; ==========================================================================
; F16 Fighting Falcon - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 8010h
;   0x8000..0x8010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB..............

; ======================================================================
; CODIGO 0x8010..0x8788  (1912 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ARRANQUE =====
; ----------------------------------------------------------------------
inicio:		; empieza otra vez desde la portada
	call 00072h		;8010   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels)
	call 00041h		;8013   ; BIOS DISSCR - Inhibits the screen display
	call 00069h		;8016   ; BIOS CLRSPR - Initialises all sprites
	call 00044h		;8019   ; BIOS ENASCR - Displays the screen
	call borra_la_ram		;801c   ; pone a cero 12 KB de RAM, desde C000h
	call llena_de_ret		;801f   ; llena C000h de RET: las llamadas a C000h, C004h, C008h... no hacen nada
	di			;8022
	ld de,interrupcion		;8023   ; el gancho de la interrupcion: JP 84EAh
	ld (0fda0h),de		;8026
	ld a,0c3h		;802a   ; un JP
	ld (0fd9fh),a		;802c
	ei			;802f
	ld hl,01800h		;8030   ; las tres tablas de nombres, correlativas
numera_los_caracteres:
	ld a,l			;8033
	call 0004dh		;8034   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8037
	ld a,000h		;8038   ; ¿es cero?
	cp l			;803a
	jr nz,numera_los_caracteres		;803b
	ld a,01bh		;803d   ; hasta 1B00h
	cp h			;803f
	jr nz,numera_los_caracteres		;8040
	call dibuja_la_portada		;8042   ; dibuja la portada y espera F1 o F2
	call prepara_el_sonido		;8045   ; prepara el PSG y otra vez el gancho
	call monta_las_tablas		;8048   ; monta el seno y el coseno de una vuelta entera
	call descomprime_el_arcotangente		;804b   ; monta la tabla del arcotangente
	call prepara_el_vdp		;804e   ; sprites de 16 por 16 y dibujos ampliados
	ld a,001h		;8051   ; el color de la tinta
	ld (0f3e9h),a		;8053
	ld a,00eh		;8056   ; y el del fondo y el borde, gris
	ld (0f3eah),a		;8058
	ld a,00eh		;805b
	ld (0f3ebh),a		;805d
	call 00062h		;8060   ; BIOS CHGCLR - Changes the screen colors
	call 00072h		;8063   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels)
	ld hl,0c18ah		;8066   ; los dibujos pequenos de los enemigos, ya ampliados
	ld iy,0c115h		;8069   ; la ficha del primer enemigo
	ld (0d6fch),iy		;806d   ; el enemigo elegido como blanco
	ld (0d638h),iy		;8071   ; el enemigo que ha lanzado el misil
	ld (iy+023h),018h		;8075   ; el sprite 6
	ld (iy+024h),l		;8079   ; sus dibujos, byte bajo
	ld (iy+025h),h		;807c   ; sus dibujos, byte alto
	ld iy,0c13ch		;807f   ; la ficha del segundo enemigo
	ld (iy+023h),01ch		;8083   ; el sprite 7
	ld (iy+024h),l		;8087   ; sus dibujos, byte bajo
	ld (iy+025h),h		;808a   ; sus dibujos, byte alto
	ld iy,0c163h		;808d   ; la ficha del tercer enemigo
	ld (iy+023h),020h		;8091   ; el sprite 8
	ld (iy+024h),l		;8095   ; sus dibujos, byte bajo
	ld (iy+025h),h		;8098   ; sus dibujos, byte alto
	ld a,004h		;809b   ; el mando, en su punto medio
	ld (0d6cdh),a		;809d   ; cuanto gira el mando, al primer toque
	ld a,00ch		;80a0   ; empieza en 12
	ld (0d6ceh),a		;80a2   ; cuanto gira el mando, si se mantiene
	ld a,0b6h		;80a5   ; el saludo que dice que hay alguien
	ld (0d62bh),a		;80a7   ; el saludo que se envia al otro MSX: B6h
	ld (0d657h),sp		;80aa   ; la pila, para volver a empezar
	ld hl,03800h		;80ae
	ld (0d6a7h),hl		;80b1   ; sin uso: solo se escribe aqui
	call prepara_el_nivel		;80b4   ; prepara el nivel y empieza

; ----------------------------------------------------------------------
; ===== LA VUELTA DEL JUEGO =====
; ----------------------------------------------------------------------
vuelta_del_juego:		; una vuelta mas
	ld hl,0d6e3h		;80b7   ; la cuenta de vueltas
	inc (hl)			;80ba   ; la cuenta de vueltas
	call dispara		;80bb   ; mira si se dispara, y con que arma
	call lee_el_mando		;80be   ; lee el mando y los cursores y mueve el avion
	call vuela_solo		;80c1   ; persigue al blanco, si esta puesto
	call vuela_el_jugador		;80c4   ; mueve el avion del jugador
	call escala_de_velocidad_a_la_izquierda		;80c7   ; escribe los numeros de la velocidad
	call escala_de_altitud_a_la_derecha		;80ca   ; escribe los numeros de la altitud
	call escala_del_rumbo_arriba		;80cd   ; escribe los numeros del rumbo
	call puntos_del_rumbo		;80d0   ; dibuja la escala del rumbo
	call puntos_de_la_altitud		;80d3   ; dibuja la escala de la altitud y las marcas fijas
	call puntos_de_la_velocidad		;80d6   ; dibuja la escala de la velocidad
	call municion_en_el_visor		;80d9   ; escribe ARM y lo que queda del arma elegida
	call dibuja_la_mira		;80dc   ; dibuja la mira del arma elegida
	call dibuja_el_suelo		;80df   ; dibuja el horizonte y las rayas del suelo
	call 0c01ch		;80e2   ; un RET: hueco que quedo sin usar
	call escribe_los_puntos		;80e5   ; escribe los puntos en el panel
	call mueve_a_los_enemigos		;80e8   ; mueve a los enemigos y calcula donde se ven
	call dispara		;80eb   ; mira si se dispara, y con que arma
	call pinta_los_destellos		;80ee   ; pone los destellos del canon sobre los enemigos
	call recibe_los_datos		;80f1   ; recibe veinte bytes del otro MSX
	call pinta_la_esfera		;80f4   ; pone a cada enemigo en la esfera
segunda_mitad_de_la_vuelta:		; la segunda mitad de la vuelta
	call datos_del_blanco		;80f7   ; escribe distancia, rumbo, altitud y velocidad del blanco
	call pinta_el_radar		;80fa   ; borra el radar y pone a los enemigos
	call sigue_el_misil		;80fd   ; lleva el misil hacia el blanco
	call lanzan_un_misil		;8100   ; a veces, uno de los enemigos lanza un misil
	call llega_el_misil_enemigo		;8103   ; lo que hace el misil enemigo mientras llega
	call lee_las_teclas		;8106   ; lee las teclas de la cabina
	call cartel_y_piloto_wrn		;8109   ; quita el cartel CHANGE y hace parpadear WRN
	ld hl,0d910h		;810c   ; la pantalla que se ha dibujado en RAM
	ld de,00000h		;810f   ; a los dibujos de los dos tercios de arriba
	ld bc,01000h		;8112   ; 4 KB en cada vuelta
	call copia_a_la_vram		;8115   ; copia a la VRAM sin que moleste la interrupcion
	call sube_los_sprites		;8118   ; sube los sprites a la VRAM
	call borra_la_pantalla_de_ram		;811b   ; borra la pantalla de RAM y afina el ruido del motor
	call envia_los_datos		;811e   ; envia veinte bytes al otro MSX
	ld a,007h		;8121   ; la fila 7 del teclado
	call 00141h		;8123   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;8126   ; ESC
	jp nz,vuelta_del_juego		;8128   ; una vuelta mas
	call calla_todo		;812b   ; calla las tres voces
	jp inicio		;812e   ; empieza otra vez desde la portada

; ----------------------------------------------------------------------
; ===== PINTAR EN LA PANTALLA =====
; ----------------------------------------------------------------------
rellena_un_rectangulo:		; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld b,000h		;8131   ; el ancho, por ocho bytes
	sla c		;8133   ; por 2
	rl b		;8135
	sla c		;8137   ; por 2
	rl b		;8139
	sla c		;813b   ; por 2
	rl b		;813d
rellena_una_fila:
	push bc			;813f
	push hl			;8140
	call rellena_la_vram		;8141   ; rellena la VRAM sin que moleste la interrupcion
	pop hl			;8144
	inc h			;8145
	pop bc			;8146
	dec d			;8147
	jr nz,rellena_una_fila		;8148
	ret			;814a
rellena_la_vram:		; rellena la VRAM sin que moleste la interrupcion
	push af			;814b
	push af			;814c
	ld a,0ffh		;814d   ; que la interrupcion no toque la VRAM
	ld (0d63dh),a		;814f   ; la interrupcion no debe tocar la VRAM
	pop af			;8152
	call 00056h		;8153   ; BIOS FILVRM - Fills VRAM with value
	ld a,000h		;8156   ; ya puede
	ld (0d63dh),a		;8158   ; la interrupcion no debe tocar la VRAM
	pop af			;815b
	ret			;815c
copia_a_la_vram:		; copia a la VRAM sin que moleste la interrupcion
	push af			;815d
	push af			;815e
	ld a,0ffh		;815f   ; que la interrupcion no toque la VRAM
	ld (0d63dh),a		;8161   ; la interrupcion no debe tocar la VRAM
	pop af			;8164
	call 0005ch		;8165   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,000h		;8168   ; ya puede
	ld (0d63dh),a		;816a   ; la interrupcion no debe tocar la VRAM
	pop af			;816d
	ret			;816e
mira_el_disparo:		; la barra o el gatillo del mando 2; de paso, remueve el azar
	ld a,000h		;816f   ; la barra
	call 000d8h		;8171   ; BIOS GTTRIG - Returns current trigger status
	or a			;8174
	ret nz			;8175
	ld a,002h		;8176   ; el gatillo del mando 2
	call 000d8h		;8178   ; BIOS GTTRIG - Returns current trigger status
	ld hl,0d6ddh		;817b   ; el numero al azar
	inc (hl)			;817e   ; el numero al azar
	or a			;817f
	ret			;8180
pone_un_punto:		; pone un punto en la pantalla de RAM
	call donde_cae_el_punto		;8181   ; de (C, E) a la direccion y al bit
	push bc			;8184
	ld c,(hl)			;8185
	or c			;8186
	ld (hl),a			;8187
	pop bc			;8188
	ret			;8189
punto_en_la_vram:
	call 00111h		;818a   ; BIOS MAPXY - Places cursor at current cursor address
	call 00114h		;818d   ; BIOS FETCHC - Gets current cursor addresses mask pattern
	ld d,a			;8190
	call lee_de_la_vram		;8191   ; lee un byte de la VRAM
	xor d			;8194
	ld bc,0d910h		;8195   ; la pantalla en RAM: 4 KB
	add hl,bc			;8198
	ld (hl),a			;8199
	ret			;819a
lee_de_la_vram:		; lee un byte de la VRAM
	push af			;819b
	ld a,0ffh		;819c   ; que la interrupcion no toque la VRAM
	ld (0d63dh),a		;819e   ; la interrupcion no debe tocar la VRAM
	pop af			;81a1
	call 0004ah		;81a2   ; BIOS RDVRM - Reads the content of VRAM
	push af			;81a5
	ld a,000h		;81a6   ; ya puede
	ld (0d63dh),a		;81a8   ; la interrupcion no debe tocar la VRAM
	pop af			;81ab
	ret			;81ac
escribe_en_la_vram:		; escribe un byte en la VRAM
	push af			;81ad
	push af			;81ae
	ld a,0ffh		;81af   ; que la interrupcion no toque la VRAM
	ld (0d63dh),a		;81b1   ; la interrupcion no debe tocar la VRAM
	pop af			;81b4
	call 0004dh		;81b5   ; BIOS WRTVRM - Writes data in VRAM
	ld a,000h		;81b8   ; ya puede
	ld (0d63dh),a		;81ba   ; la interrupcion no debe tocar la VRAM
	pop af			;81bd
	ret			;81be
donde_cae_el_punto:		; de (C, E) a la direccion y al bit
	push bc			;81bf
	push de			;81c0
	ld a,007h		;81c1   ; que punto del byte
	ld hl,0b691h		;81c3
	and c			;81c6
	add a,l			;81c7
	jr nc,sigue_el_punto		;81c8
	inc h			;81ca
sigue_el_punto:
	ld l,a			;81cb
	ld a,(hl)			;81cc
	push af			;81cd
	ld a,0f8h		;81ce   ; la columna, de ocho en ocho
	and c			;81d0
	ld c,a			;81d1
	ld a,0f8h		;81d2   ; la fila, de ocho en ocho
	and e			;81d4
	ld d,a			;81d5
	ld a,007h		;81d6   ; y la linea dentro del caracter
	and e			;81d8
	ld e,a			;81d9
	srl d		;81da   ; cada fila de caracteres, 256 bytes
	srl d		;81dc
	srl d		;81de
	ld hl,0d910h		;81e0   ; la pantalla en RAM: 4 KB
	ld b,000h		;81e3
	add hl,bc			;81e5
	add hl,de			;81e6
	pop af			;81e7
	pop de			;81e8
	pop bc			;81e9
	ret			;81ea
escribe_con_la_bios:		; escribe C letras de (IY) con las del MSX
	push bc			;81eb
	push de			;81ec
	ld a,(iy+000h)		;81ed
	inc iy		;81f0
	ld l,a			;81f2
	ld h,000h		;81f3   ; por ocho
	add hl,hl			;81f5   ; por 8
	add hl,hl			;81f6
	add hl,hl			;81f7
	ld bc,(00004h)		;81f8   ; las letras de la BIOS
	add hl,bc			;81fc
	pop de			;81fd
	push de			;81fe
	ld bc,00008h		;81ff   ; un caracter
	call copia_a_la_vram		;8202   ; copia a la VRAM sin que moleste la interrupcion
	pop de			;8205
	ld hl,00008h		;8206   ; el siguiente
	add hl,de			;8209
	ex de,hl			;820a
	pop bc			;820b
	dec c			;820c
	jr nz,escribe_con_la_bios		;820d   ; escribe C letras de (IY) con las del MSX
	ret			;820f
escribe_con_las_del_panel:		; escribe C letras de (IY) con las del panel
	push bc			;8210
	push de			;8211
	ld a,(iy+000h)		;8212
	inc iy		;8215
	ld l,a			;8217
	ld h,000h		;8218   ; por ocho
	add hl,hl			;821a   ; por 8
	add hl,hl			;821b
	add hl,hl			;821c
	ld bc,0b2deh		;821d
	add hl,bc			;8220
	pop de			;8221
	push de			;8222
	ld bc,00008h		;8223   ; un caracter
	call copia_a_la_vram		;8226   ; copia a la VRAM sin que moleste la interrupcion
	pop de			;8229
	ld hl,00008h		;822a   ; el siguiente
	add hl,de			;822d
	ex de,hl			;822e
	pop bc			;822f
	dec c			;8230
	jr nz,escribe_con_las_del_panel		;8231   ; escribe C letras de (IY) con las del panel
	ret			;8233
borra_la_pantalla_de_ram:		; borra la pantalla de RAM y afina el ruido del motor
	ld hl,0d910h		;8234   ; la pantalla en RAM: 4 KB
	ld bc,01000h		;8237   ; los 4 KB
	ld a,000h		;823a   ; a cero
borra_la_pantalla_de_ram_2:
	ld (hl),a			;823c   ; la pantalla en RAM: 4 KB
	inc hl			;823d
	dec c			;823e
	jp nz,borra_la_pantalla_de_ram_2		;823f
	djnz borra_la_pantalla_de_ram_2		;8242
	ld hl,00000h		;8244
	ld de,(0c103h)		;8247   ; la velocidad del jugador
	ld bc,0005ah		;824b   ; la velocidad entre noventa
	call divide		;824e   ; divide HL:DE entre BC; cociente en DE, resto en HL
	push de			;8251
	ld a,006h		;8252   ; cuanto mas deprisa, mas agudo es el motor
	call 00093h		;8254   ; BIOS WRTPSG - Writes data to PSG-register
	pop de			;8257
	ld a,e			;8258
	srl a		;8259   ; entre 2
	add a,004h		;825b   ; el volumen tambien sube
	ld e,a			;825d
	ld a,(0c112h)		;825e   ; los impactos que aguanta el jugador; con el bit 7, derribado
	cp 020h		;8261   ; derribado: el motor, al maximo
	jr c,volumen_del_motor		;8263
	ld e,00fh		;8265
volumen_del_motor:
	ld a,00ah		;8267   ; la voz C
	jp 00093h		;8269   ; BIOS WRTPSG - Writes data to PSG-register
borra_la_ram:		; pone a cero 12 KB de RAM, desde C000h
	ld hl,0c000h		;826c   ; el principio de la RAM
	ld bc,03000h		;826f   ; 12 KB
	ld a,000h		;8272   ; a cero
borra_la_ram_2:
	ld (hl),a			;8274   ; un cero
	inc hl			;8275
	dec c			;8276
	jp nz,borra_la_ram_2		;8277
	djnz borra_la_ram_2		;827a   ; 48 tandas de 256
	ret			;827c
rellena_guardando:
	push bc			;827d
	push de			;827e
	call rellena_un_rectangulo		;827f   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	pop de			;8282
	pop bc			;8283
	ret			;8284
pone_un_punto_guardando:		; pone un punto sin perder A ni HL
	push af			;8285
	push hl			;8286
	call pone_un_punto		;8287   ; pone un punto en la pantalla de RAM
	pop hl			;828a
	pop af			;828b
	ret			;828c

; ----------------------------------------------------------------------
; ===== LAS TRES ESCALAS DEL VISOR =====
; ----------------------------------------------------------------------
escala_de_velocidad_a_la_izquierda:		; escribe los numeros de la velocidad
	ld hl,(0c103h)		;828d   ; la velocidad del jugador
	ld de,0000dh		;8290   ; redondeando
	add hl,de			;8293
	ex de,hl			;8294
	ld hl,00000h		;8295
	ld bc,00019h		;8298   ; un numero cada 25
	call divide		;829b   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld iy,0b593h		;829e
	ex de,hl			;82a2
	add hl,hl			;82a3   ; cuatro letras por numero
	add hl,hl			;82a4
	ex de,hl			;82a5
	add iy,de		;82a6
	ld a,018h		;82a8   ; lo que le falta para el numero siguiente
	sub l			;82aa
	ld (0d6e5h),a		;82ab   ; cuanto se corre la escala de velocidad
	ld bc,00010h		;82ae   ; columna 16
	ld de,00018h		;82b1   ; desde la linea 24
	add a,e			;82b4
	ld e,a			;82b5
	ld l,004h		;82b6   ; cuatro letras
	push af			;82b8
	call escribe_en_la_ram		;82b9   ; escribe L letras del panel en la pantalla de RAM
	pop af			;82bc
	add a,019h		;82bd   ; 25 lineas mas abajo
	ld e,a			;82bf
	ld d,000h		;82c0
	ld bc,00010h		;82c2
	ld l,004h		;82c5
	push af			;82c7
	call escribe_en_la_ram		;82c8   ; escribe L letras del panel en la pantalla de RAM
	pop af			;82cb
	add a,019h		;82cc
	ld e,a			;82ce
	ld d,000h		;82cf
	ld l,004h		;82d1
	ld bc,00010h		;82d3
	jp escribe_en_la_ram		;82d6   ; escribe L letras del panel en la pantalla de RAM
escala_de_altitud_a_la_derecha:		; escribe los numeros de la altitud
	ld hl,(0c10fh)		;82d9   ; la altitud del jugador
	ld de,0000dh		;82dc   ; redondeando
	add hl,de			;82df
	ex de,hl			;82e0
	ld hl,00000h		;82e1
	ld bc,00019h		;82e4   ; un numero cada 25
	call divide		;82e7   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld iy,0b45eh		;82ea
	add iy,de		;82ee   ; tres letras por numero
	add iy,de		;82f0
	add iy,de		;82f2
	ld a,018h		;82f4   ; lo que le falta para el numero siguiente
	sub l			;82f6
	ld (0d6e6h),a		;82f7   ; cuanto se corre la escala de altitud
	ld bc,000d8h		;82fa   ; columna 216
	ld de,00018h		;82fd
	add a,e			;8300
	ld e,a			;8301
	ld l,003h		;8302   ; tres letras
	push af			;8304
	call escribe_en_la_ram		;8305   ; escribe L letras del panel en la pantalla de RAM
	pop af			;8308
	add a,019h		;8309
	ld e,a			;830b
	ld d,000h		;830c
	ld bc,000d8h		;830e
	ld l,003h		;8311
	push af			;8313
	call escribe_en_la_ram		;8314   ; escribe L letras del panel en la pantalla de RAM
	pop af			;8317
	add a,019h		;8318
	ld e,a			;831a
	ld d,000h		;831b
	ld l,003h		;831d
	ld bc,000d8h		;831f
	jp escribe_en_la_ram		;8322   ; escribe L letras del panel en la pantalla de RAM
escala_del_rumbo_arriba:		; escribe los numeros del rumbo
	ld hl,(0c100h)		;8325   ; el rumbo del jugador, en cuartos de grado (0 a 1439)
	ld de,00014h		;8328   ; redondeando
	add hl,de			;832b
	ex de,hl			;832c
	ld hl,00000h		;832d
	ld bc,00028h		;8330   ; un numero cada diez grados
	call divide		;8333   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld iy,0b613h		;8336
	add iy,de		;833a   ; tres letras por numero
	add iy,de		;833c
	add iy,de		;833e
	ld a,027h		;8340   ; lo que le falta para el numero siguiente
	sub l			;8342
	ld (0d6e7h),a		;8343   ; cuanto se corre la escala del rumbo
	ld bc,00040h		;8346   ; desde la columna 64
	ld de,00008h		;8349   ; en la linea 8
	and 078h		;834c
	add a,c			;834e
	ld c,a			;834f
	ld l,003h		;8350
	push af			;8352
	call escribe_en_la_ram		;8353   ; escribe L letras del panel en la pantalla de RAM
	pop af			;8356
	add a,028h		;8357   ; cuarenta puntos a la derecha
	ld c,a			;8359
	ld b,000h		;835a
	ld de,00008h		;835c
	ld l,003h		;835f
	push af			;8361
	call escribe_en_la_ram		;8362   ; escribe L letras del panel en la pantalla de RAM
	pop af			;8365
	add a,028h		;8366
	ld c,a			;8368
	ld b,000h		;8369
	ld l,003h		;836b
	ld de,00008h		;836d
	jp escribe_en_la_ram		;8370   ; escribe L letras del panel en la pantalla de RAM
descomprime_el_arcotangente:		; monta la tabla del arcotangente
	ld b,021h		;8373   ; treinta y tres angulos
	ld de,0d6ffh		;8375   ; la tabla del arcotangente
	ld hl,0b822h		;8378
	ld a,000h		;837b
	ld c,(hl)			;837d
repite_el_angulo:
	ld (de),a			;837e   ; este angulo, tantas veces como diga la tabla
	inc de			;837f
	dec c			;8380
	jp nz,repite_el_angulo		;8381
	inc hl			;8384
	inc a			;8385   ; el angulo siguiente
	ld c,(hl)			;8386
	djnz repite_el_angulo		;8387
	ret			;8389

; ----------------------------------------------------------------------
; ===== EL GATILLO =====
; ----------------------------------------------------------------------
dispara:		; mira si se dispara, y con que arma
	ld a,001h		;838a   ; el gatillo del mando 1
	call 000d8h		;838c   ; BIOS GTTRIG - Returns current trigger status
	or a			;838f
	jp nz,que_arma		;8390
	ld a,006h		;8393   ; la fila 6 del teclado
	call 00141h		;8395   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;8398   ; SHIFT
	ret nz			;839a
que_arma:
	ld a,(0d6a4h)		;839b   ; lo que dura el cartel CHANGE
	or a			;839e   ; se esta cambiando de arma
	ret nz			;839f
	ld a,(0d6a2h)		;83a0   ; el arma elegida: 0, canon; 1, misiles
	cp 001h		;83a3   ; los misiles
	jp z,lanza_un_misil		;83a5   ; lanza un misil
	jp nc,no_hay_mas_armas		;83a8
	call 0c004h		;83ab   ; un RET: hueco que quedo sin usar
	jp dispara_el_canon		;83ae   ; dispara el canon
punto_directo_a_la_vram:		; enciende un punto en la VRAM, sin pasar por la RAM
	call 00111h		;83b1   ; BIOS MAPXY - Places cursor at current cursor address
	call 00114h		;83b4   ; BIOS FETCHC - Gets current cursor addresses mask pattern
	ld d,a			;83b7
	call lee_de_la_vram		;83b8   ; lee un byte de la VRAM
	or d			;83bb
	jp escribe_en_la_vram		;83bc   ; escribe un byte en la VRAM

; ----------------------------------------------------------------------
; ===== MOVER A LOS ENEMIGOS =====
; ----------------------------------------------------------------------
mueve_a_los_enemigos:		; mueve a los enemigos y calcula donde se ven
	ld iy,0c115h		;83bf   ; la ficha del primer enemigo
	ld a,(0d80fh)		;83c3   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;83c6   ; con dos MSX, el enemigo es el otro jugador
	jp nz,donde_se_ve		;83c7   ; donde esta respecto al jugador, y en que punto de la pantalla
	call avanza_el_enemigo		;83ca   ; mueve a un enemigo segun su rumbo, su cabeceo y su velocidad
	call piensa_el_enemigo		;83cd   ; decide que hace, mas veces cuanto mas alto es el nivel
	call donde_se_ve		;83d0   ; donde esta respecto al jugador, y en que punto de la pantalla
	ld a,(0d6f8h)		;83d3   ; el nivel, menos uno
	cp 001h		;83d6   ; desde el nivel 2, dos a la vez
	ret c			;83d8
	ld iy,0c13ch		;83d9   ; la ficha del segundo enemigo
	call avanza_el_enemigo		;83dd   ; mueve a un enemigo segun su rumbo, su cabeceo y su velocidad
	call piensa_el_enemigo		;83e0   ; decide que hace, mas veces cuanto mas alto es el nivel
	call donde_se_ve		;83e3   ; donde esta respecto al jugador, y en que punto de la pantalla
	ld a,(0d6f8h)		;83e6   ; el nivel, menos uno
	cp 005h		;83e9   ; desde el nivel 6, tres
	ret c			;83eb
	ld iy,0c163h		;83ec   ; la ficha del tercer enemigo
	call avanza_el_enemigo		;83f0   ; mueve a un enemigo segun su rumbo, su cabeceo y su velocidad
	call piensa_el_enemigo		;83f3   ; decide que hace, mas veces cuanto mas alto es el nivel
	jp donde_se_ve		;83f6   ; donde esta respecto al jugador, y en que punto de la pantalla
prepara_el_nivel:		; prepara el nivel y empieza
	call quita_el_fogonazo		;83f9   ; devuelve el color y los nombres
	call elige_el_nivel		;83fc   ; la pantalla del nivel
	call prepara_los_sprites		;83ff   ; prepara los dibujos de los sprites y su tabla
	ld a,(0d6f8h)		;8402   ; el nivel, menos uno
	cp 004h		;8405   ; el nivel 5 es de noche
	jr nz,prepara_al_jugador		;8407
	ld a,006h		;8409   ; las balas, en rojo
	ld (0d3b2h),a		;840b   ; la primera bala: color
	ld (0d3b6h),a		;840e   ; la segunda bala: color
prepara_al_jugador:
	ld hl,00000h		;8411
	ld (0c100h),hl		;8414   ; el rumbo del jugador, en cuartos de grado (0 a 1439)
	ld (0c105h),hl		;8417   ; el alabeo del jugador
	ld (0c107h),hl		;841a   ; la X del jugador
	ld (0c10bh),hl		;841d   ; la Y del jugador
	ld a,h			;8420
	ld (0d6a1h),a		;8421   ; lo que falta para que llegue el misil propio
	ld (0d637h),a		;8424   ; lo que falta para que llegue el misil enemigo
	ld (0d664h),a		;8427   ; sin uso: solo se pone a cero y se envia
	ld (0d6a5h),a		;842a   ; los impactos dados con el canon
	ld (0d6a6h),a		;842d   ; los impactos recibidos del otro MSX
	ld (0c12ah),a		;8430   ; la cuenta de la explosion del primer enemigo
	ld (0d668h),a		;8433   ; D5h: el jugador se ha estrellado
	ld (0d62dh),a		;8436   ; se ha derribado al otro jugador con un misil
	ld (0d62eh),a		;8439   ; el otro jugador nos ha derribado con un misil
	ld a,(0d80fh)		;843c   ; 0, un solo MSX; 1 o 2, que jugador es este
	add a,a			;843f   ; con dos MSX, cada uno sale de un sitio
	add a,a			;8440
	add a,a			;8441
	ld (0c10ch),a		;8442   ; la Y del jugador
	ld de,(0d6f8h)		;8445   ; el nivel, menos uno
	ld d,h			;8449
	ld (0d6abh),hl		;844a   ; el combustible
	ld hl,0ba31h		;844d
	add hl,de			;8450   ; el que toca
	ld a,(hl)			;8451
	ld (0d6a0h),a		;8452   ; los misiles que quedan
	ld hl,0ba3bh		;8455
	add hl,de			;8458   ; el que toca
	ld a,(hl)			;8459
	ld (0d6feh),a		;845a   ; los aviones que faltan por derribar
	ld a,(0d6f8h)		;845d   ; el nivel, menos uno
	add a,006h		;8460   ; aguanta seis mas el nivel
	ld (0c112h),a		;8462   ; los impactos que aguanta el jugador; con el bit 7, derribado
	ld hl,001f4h		;8465   ; quinientas balas
	ld (0d69eh),hl		;8468   ; las balas que quedan
	ld a,030h		;846b   ; empieza en 48
	ld (0d6fbh),a		;846d   ; la separacion entre rayas, segun la altitud
	ld hl,00190h		;8470   ; 400 de velocidad
	ld (0c103h),hl		;8473   ; la velocidad del jugador
	ld hl,004e2h		;8476   ; 1.250 de altitud
	ld (0c10fh),hl		;8479   ; la altitud del jugador
	ld hl,0006eh		;847c   ; el radar, hacia abajo
	ld (0d6cfh),hl		;847f   ; lo que abarca el radar: 006Eh, hacia abajo; 01D6h, hacia arriba
	ld a,(0d80fh)		;8482   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;8485   ; un solo MSX
	jp nz,a_volar		;8486
	ld iy,0c115h		;8489   ; la ficha del primer enemigo
	ld (0d6fch),iy		;848d   ; el enemigo elegido como blanco
	call saca_un_enemigo		;8491   ; saca un enemigo nuevo, a lo lejos
	ld a,(0d6f8h)		;8494   ; el nivel, menos uno
	cp 001h		;8497   ; el segundo, desde el nivel 2
	jp c,a_volar		;8499
	ld iy,0c13ch		;849c   ; la ficha del segundo enemigo
	call saca_un_enemigo		;84a0   ; saca un enemigo nuevo, a lo lejos
	ld a,(0d6f8h)		;84a3   ; el nivel, menos uno
	cp 005h		;84a6   ; el tercero, desde el nivel 6
	jp c,a_volar		;84a8
	ld iy,0c163h		;84ab   ; la ficha del tercer enemigo
	call saca_un_enemigo		;84af   ; saca un enemigo nuevo, a lo lejos
a_volar:
	call dibuja_la_cabina		;84b2   ; dibuja la cabina entera
	ld sp,(0d657h)		;84b5   ; la pila, para volver a empezar
	ld a,(0d80fh)		;84b9   ; 0, un solo MSX; 1 o 2, que jugador es este
	cp 002h		;84bc   ; el jugador 2 empieza por la otra mitad: uno envia mientras el otro recibe
	jp z,segunda_mitad_de_la_vuelta		;84be   ; la segunda mitad de la vuelta
	jp vuelta_del_juego		;84c1   ; una vuelta mas
dibuja_el_combustible:		; baja la aguja del combustible
	ld a,(0d6ach)		;84c4   ; el combustible, byte alto
	ld de,08000h		;84c7   ; un solo punto encendido
corre_la_aguja:
	sub 010h		;84ca   ; un punto por cada 4.096
	jp c,pinta_la_aguja		;84cc
	sra d		;84cf   ; se va llenando por la derecha
	rr e		;84d1
	jp corre_la_aguja		;84d3
pinta_la_aguja:
	ld hl,03ac0h		;84d6
	ld a,d			;84d9
	ld bc,00008h		;84da   ; ocho lineas: un caracter
	call rellena_la_vram		;84dd   ; rellena la VRAM sin que moleste la interrupcion
	ld hl,03ad0h		;84e0
	ld a,e			;84e3
	ld bc,00008h		;84e4   ; ocho lineas: un caracter
	jp rellena_la_vram		;84e7   ; rellena la VRAM sin que moleste la interrupcion

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION =====
; ----------------------------------------------------------------------
interrupcion:
	ld hl,0d6e4h		;84ea   ; la cuenta de interrupciones
	inc (hl)			;84ed   ; la cuenta de interrupciones
	ld a,0ffh		;84ee
	ld a,(0d63dh)		;84f0   ; la interrupcion no debe tocar la VRAM
	or a			;84f3   ; alguien esta usando la VRAM
	jp nz,atiende_el_sonido		;84f4
	call mueve_las_balas		;84f7   ; lleva las dos balas hacia la mira
	ld a,(0d6e4h)		;84fa   ; la cuenta de interrupciones
	bit 0,a		;84fd   ; un cuadro si y otro no, los sprites en otro orden
	jp nz,sprites_en_otro_orden		;84ff
	ld hl,0d3abh		;8502   ; la mira: linea
	ld bc,00060h		;8505   ; los veinticuatro sprites, tal cual
	ld de,01b00h		;8508
	call copia_a_la_vram		;850b   ; copia a la VRAM sin que moleste la interrupcion
	jp atiende_el_sonido		;850e
sprites_en_otro_orden:
	ld hl,0d3abh		;8511   ; la mira: linea
	ld bc,00014h		;8514   ; los cinco primeros
	ld de,01b00h		;8517
	call copia_a_la_vram		;851a   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,0d3c7h		;851d   ; el sprite del segundo enemigo: linea y columna
	ld bc,00028h		;8520   ; y los demas, cambiados de prioridad para que no desaparezcan siempre los mismos
	ld de,01b14h		;8523
	call copia_a_la_vram		;8526   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,0d3bfh		;8529   ; el misil enemigo: linea y columna
	ld bc,00008h		;852c   ; ocho lineas: un caracter
	ld de,01b3ch		;852f
	call copia_a_la_vram		;8532   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,0d3efh		;8535   ; los destellos del primer enemigo
	ld bc,0001ch		;8538
	ld de,01b44h		;853b
	call copia_a_la_vram		;853e   ; copia a la VRAM sin que moleste la interrupcion
atiende_el_sonido:
	pop hl			;8541   ; se tira la vuelta a la BIOS: no se lee el teclado
	ld hl,0d64eh		;8542   ; las interrupciones que faltan para atender el sonido
	dec (hl)			;8545   ; las interrupciones que faltan para atender el sonido
	jr nz,sale_de_la_interrupcion		;8546
	call atiende_las_voces		;8548   ; avanza las tres voces
sale_de_la_interrupcion:
	pop ix		;854b
	pop iy		;854d
	pop af			;854f
	pop bc			;8550
	pop de			;8551
	pop hl			;8552
	ex af,af'			;8553   ; todo lo que guardo la BIOS, en el orden contrario
	exx			;8554   ; y el otro juego de registros
	pop af			;8555
	pop bc			;8556
	pop de			;8557
	pop hl			;8558
	ei			;8559
	ret			;855a
mueve_las_balas:		; lleva las dos balas hacia la mira
	ld a,000h		;855b
	ld de,005fah		;855d   ; seis lineas arriba y cinco columnas
	ld hl,(0d3afh)		;8560   ; la primera bala: linea y columna
	cp h			;8563   ; no esta en el aire
	jr z,mueve_la_segunda_bala		;8564
	add hl,de			;8566
	bit 6,l		;8567   ; ya ha llegado arriba
	jr nz,apunta_la_primera_bala		;8569
	ld hl,000d1h		;856b   ; fuera de la pantalla
apunta_la_primera_bala:
	ld (0d3afh),hl		;856e   ; la primera bala: linea y columna
mueve_la_segunda_bala:
	ld hl,(0d3b3h)		;8571   ; la segunda bala: linea y columna
	cp h			;8574
	jr z,balas_movidas		;8575
	add hl,de			;8577
	bit 6,l		;8578   ; ya ha llegado arriba
	jr nz,apunta_la_segunda_bala		;857a
	ld hl,000d1h		;857c   ; fuera de la pantalla
apunta_la_segunda_bala:
	ld (0d3b3h),hl		;857f   ; la segunda bala: linea y columna
balas_movidas:
	ret			;8582

; ----------------------------------------------------------------------
; ===== LAS MIRAS =====
; ----------------------------------------------------------------------
dibuja_la_mira:		; dibuja la mira del arma elegida
	ld a,(0d6a2h)		;8583   ; el arma elegida: 0, canon; 1, misiles
	or a			;8586   ; con misiles es un circulo que sigue al blanco
	jp nz,mira_de_los_misiles		;8587
	ld de,0d910h		;858a   ; la pantalla en RAM: 4 KB
	ld hl,00670h		;858d   ; el centro de la pantalla
	add hl,de			;8590
	ex de,hl			;8591
	ld hl,0b7a2h		;8592
	ld bc,00020h		;8595   ; 32 bytes
	ldir		;8598   ; 32 bytes
	ld hl,000e0h		;859a   ; la fila siguiente
	add hl,de			;859d
	ex de,hl			;859e
	ld hl,0b7c2h		;859f
	ld bc,00008h		;85a2
	ldir		;85a5   ; 8 bytes
	ld hl,00010h		;85a7   ; al otro lado
	add hl,de			;85aa
	ex de,hl			;85ab
	ld hl,0b7dah		;85ac
	ld bc,00008h		;85af
	ldir		;85b2   ; 8 bytes
	ld hl,000e0h		;85b4   ; la fila siguiente
	add hl,de			;85b7
	ex de,hl			;85b8
	ld hl,0b7e2h		;85b9
	ld bc,00008h		;85bc
	ldir		;85bf   ; 8 bytes
	ld hl,00010h		;85c1   ; al otro lado
	add hl,de			;85c4
	ex de,hl			;85c5
	ld hl,0b7fah		;85c6
	ld bc,00008h		;85c9
	ldir		;85cc   ; 8 bytes
	ld hl,000e0h		;85ce   ; la fila siguiente
	add hl,de			;85d1
	ex de,hl			;85d2
	ld hl,0b802h		;85d3
	ld bc,00020h		;85d6   ; 32 bytes
	ldir		;85d9   ; 32 bytes
	ld bc,00301h		;85db   ; de entrada, en verde
	call enemigo_grande_en_la_mira		;85de   ; mira si el enemigo dibujado en grande esta en la mira
	ld a,b			;85e1
	cp 008h		;85e2   ; hay uno dentro
	jp z,mira_del_canon		;85e4
	ld hl,(0d3c3h)		;85e7   ; el sprite del primer enemigo: linea y columna
	ld iy,0c115h		;85ea   ; la ficha del primer enemigo
	call esta_en_la_mira		;85ee   ; mira si ese enemigo cae dentro de la mira
	ld a,b			;85f1
	cp 008h		;85f2
	jp z,mira_del_canon		;85f4
	ld c,002h		;85f7
	ld iy,0c13ch		;85f9   ; la ficha del segundo enemigo
	ld hl,(0d3c7h)		;85fd   ; el sprite del segundo enemigo: linea y columna
	call esta_en_la_mira		;8600   ; mira si ese enemigo cae dentro de la mira
	ld a,b			;8603
	cp 008h		;8604
	jp z,mira_del_canon		;8606
	ld hl,(0d3cbh)		;8609   ; el sprite del tercer enemigo: linea y columna
	ld c,003h		;860c
	ld iy,0c163h		;860e   ; la ficha del tercer enemigo
	call esta_en_la_mira		;8612   ; mira si ese enemigo cae dentro de la mira
	ld a,b			;8615
mira_del_canon:
	ld hl,07837h		;8616   ; el centro exacto
	ld (0d3aeh),a		;8619   ; la mira: color
	ld (0d3abh),hl		;861c   ; la mira: linea
	ret			;861f
mira_de_los_misiles:
	ld hl,(0d3c3h)		;8620   ; el sprite del primer enemigo: linea y columna
	ld de,0c115h		;8623   ; la ficha del primer enemigo
	ld a,(0d6fch)		;8626   ; el enemigo elegido como blanco
	cp e			;8629   ; el primero es el blanco
	jr z,sigue_al_blanco		;862a
	ld hl,(0d3c7h)		;862c   ; el sprite del segundo enemigo: linea y columna
	ld de,0c13ch		;862f   ; la ficha del segundo enemigo
	cp e			;8632   ; lo es el segundo
	jr z,sigue_al_blanco		;8633
	ld hl,(0d3cbh)		;8635   ; el sprite del tercer enemigo: linea y columna
sigue_al_blanco:
	ld a,h			;8638
	cp 040h		;8639   ; muy a la izquierda
	jr c,sin_blanco		;863b
	cp 0c0h		;863d   ; muy a la derecha
	jr nc,sin_blanco		;863f
	ld a,l			;8641
	cp 020h		;8642   ; muy arriba
	jr c,sin_blanco		;8644
	cp 060h		;8646   ; muy abajo
	jr nc,sin_blanco		;8648
	ld (0d3abh),hl		;864a   ; la mira: linea
	call tiempo_al_blanco		;864d   ; cuanto tardaria un misil en llegar
	ld a,(0d6a3h)		;8650   ; el tiempo hasta el blanco
	cp 060h		;8653   ; a mas de 96 segundos no hay blanco
	jp nc,blanco_lejano		;8655
	ld a,008h		;8658   ; rojo: se puede disparar
	ld (0d3aeh),a		;865a   ; la mira: color
	jp escribe_el_tiempo		;865d
blanco_lejano:
	ld a,003h		;8660   ; verde: todavia no
	ld (0d3aeh),a		;8662   ; la mira: color
	jp escribe_el_tiempo		;8665
sin_blanco:
	ld hl,000d1h		;8668   ; la mira, fuera de la pantalla
	ld (0d3abh),hl		;866b   ; la mira: linea
	ld a,0ffh		;866e   ; sin tiempo que contar
	ld (0d6a3h),a		;8670   ; el tiempo hasta el blanco
escribe_el_tiempo:
	jp tiempo_hasta_el_blanco		;8673   ; escribe los segundos que faltan
esta_en_la_mira:		; mira si ese enemigo cae dentro de la mira
	ld a,h			;8676
	cp 075h		;8677   ; siete puntos de ancho
	ret c			;8679
	cp 07ch		;867a
	ret nc			;867c
	ld a,l			;867d
	cp 035h		;867e   ; y seis de alto
	ret c			;8680
	cp 03bh		;8681
	ret nc			;8683
	ld h,(iy+020h)		;8684   ; a que distancia esta, byte alto
	ld a,001h		;8687   ; y a menos de 512 de distancia
	cp h			;8689
	ret c			;868a
	ld a,c			;868b
	ld (0d6f9h),a		;868c   ; que enemigo esta en la mira
	ld b,008h		;868f   ; rojo
	ret			;8691
lanza_un_misil:		; lanza un misil
	ld a,(0d6a1h)		;8692   ; lo que falta para que llegue el misil propio
	or a			;8695   ; ya hay uno en el aire
	ret nz			;8696
	ld a,(0d6a0h)		;8697   ; los misiles que quedan
	or a			;869a   ; no le quedan
	ret z			;869b
	ld a,(0d6a3h)		;869c   ; el tiempo hasta el blanco
	cp 060h		;869f   ; no hay blanco
	ret nc			;86a1
	inc a			;86a2
	ld (0d6a1h),a		;86a3   ; lo que falta para que llegue el misil propio
	ld a,(0d6a0h)		;86a6   ; los misiles que quedan
	dec a			;86a9
	ld (0d6a0h),a		;86aa   ; los misiles que quedan
	bit 0,a		;86ad   ; sale de un ala o de la otra
	jp z,por_la_derecha		;86af
	ld hl,00068h		;86b2   ; por la izquierda
	jp misil_lanzado		;86b5
por_la_derecha:
	ld hl,0f768h		;86b8
misil_lanzado:
	ld (0d3cfh),hl		;86bb   ; el misil del jugador: linea
	ld a,003h		;86be   ; el ruido del misil
	call suena		;86c0   ; hace sonar el efecto A, de 0 a 4
	jp 0c00ch		;86c3   ; un RET: hueco que quedo sin usar
no_hay_mas_armas:
	ret			;86c6
tiempo_hasta_el_blanco:		; escribe los segundos que faltan
	ld a,(0d6a1h)		;86c7   ; lo que falta para que llegue el misil propio
	ld de,(0d6a3h)		;86ca   ; el tiempo hasta el blanco
	ld hl,00000h		;86ce
	ld d,h			;86d1
	ld bc,00003h		;86d2   ; tres vueltas por segundo
	cp 000h		;86d5   ; con un misil en el aire, lo que le falta al misil
	jp z,divide_el_tiempo		;86d7
	ld e,a			;86da
divide_el_tiempo:
	ld a,0ffh		;86db   ; no hay blanco
	cp e			;86dd
	ret z			;86de
	call divide		;86df   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ex de,hl			;86e2
	call dos_cifras		;86e3   ; pasa HL a dos cifras en texto
	ld iy,0d807h		;86e6   ; las cifras del numero, desde las decenas
	ld bc,000c8h		;86ea   ; columna 200
	ld de,00062h		;86ed   ; linea 98
	ld l,002h		;86f0   ; dos cifras
	call escribe_en_la_ram		;86f2   ; escribe L letras del panel en la pantalla de RAM
	ld iy,08788h		;86f5   ; letra de los segundos
	ld bc,000d8h		;86f9
	ld de,00062h		;86fc
	ld l,001h		;86ff   ; y una S
	jp escribe_en_la_ram		;8701   ; escribe L letras del panel en la pantalla de RAM
enemigo_grande_en_la_mira:		; mira si el enemigo dibujado en grande esta en la mira
	ld hl,0d3dbh		;8704   ; el enemigo grande: primer cuarto
	ld a,(hl)			;8707   ; el enemigo grande: primer cuarto
	cp 02bh		;8708   ; diez puntos de alto
	ret c			;870a
	cp 035h		;870b
	ret nc			;870d
	inc hl			;870e
	ld a,(hl)			;870f
	cp 06bh		;8710   ; y once de ancho
	ret c			;8712
	cp 076h		;8713
	ret nc			;8715
	ld b,008h		;8716   ; rojo
	ld a,(0d809h)		;8718   ; que enemigo se dibuja en grande
	sub 014h		;871b   ; de su sprite, que enemigo es
	srl a		;871d   ; entre 4
	srl a		;871f
	ld (0d6f9h),a		;8721   ; que enemigo esta en la mira
	ret			;8724
cartel_y_piloto_wrn:		; quita el cartel CHANGE y hace parpadear WRN
	ld a,(0d6a4h)		;8725   ; lo que dura el cartel CHANGE
	dec a			;8728
	jp m,piloto_wrn		;8729
	ld (0d6a4h),a		;872c   ; lo que dura el cartel CHANGE
	jp nz,piloto_wrn		;872f
	ld iy,0b296h		;8732
	ld c,009h		;8736   ; nueve letras
	ld de,01208h		;8738
	call escribe_con_las_del_panel		;873b   ; escribe C letras de (IY) con las del panel
piloto_wrn:
	ld hl,07483h		;873e   ; en su sitio
	ld (0d3ebh),hl		;8741   ; el piloto WRN: linea y columna
	ld a,(0d6e3h)		;8744   ; la cuenta de vueltas
	bit 0,a		;8747   ; una vuelta si y otra no
	ret z			;8749
	ld hl,0d3eeh		;874a   ; el piloto WRN: color
	ld a,(0d637h)		;874d   ; lo que falta para que llegue el misil enemigo
	or a			;8750   ; no viene ningun misil
	jp z,wrn_apagado		;8751
	ld hl,03a80h		;8754   ; encendido entero
	call llena_medio_sprite		;8757   ; dos tiras de ocho lineas: el cristal del piloto
	ld hl,0d3eeh		;875a   ; el piloto WRN: color
	ld a,(hl)			;875d   ; el piloto WRN: color
	xor 009h		;875e   ; de blanco a rojo y al reves
	jp pinta_el_wrn		;8760
wrn_apagado:
	ld a,00fh		;8763   ; blanco
pinta_el_wrn:
	push af			;8765
	ld (hl),a			;8766
	pop af			;8767
	cp 006h		;8768   ; en rojo, pita
	ret nz			;876a
	ld a,000h		;876b   ; el pitido
	jp suena		;876d   ; hace sonar el efecto A, de 0 a 4
sube_los_sprites:		; sube los sprites a la VRAM
	ld hl,0d3abh		;8770   ; la mira: linea
	ld de,01b00h		;8773
	ld bc,00060h		;8776
	jp copia_a_la_vram		;8779   ; copia a la VRAM sin que moleste la interrupcion
llena_de_ret:		; llena C000h de RET: las llamadas a C000h, C004h, C008h... no hacen nada
	ld hl,0c000h		;877c   ; el principio de la RAM
	ld b,000h		;877f   ; 0 veces
llena_de_ret_2:
	ld a,0c9h		;8781   ; un RET
	ld (hl),a			;8783
	inc hl			;8784
	djnz llena_de_ret_2		;8785
	ret			;8787

; ----------------------------------------------------------------------
; DATOS letra_de_los_segundos: La S de segundos, en el juego de caracteres del
;   panel
;   0x8788..0x8789  (1 bytes)
DATA_letra_de_los_segundos:
	defb 025h	; 8788

; ======================================================================
; CODIGO 0x8789..0x9378  (3055 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA CABINA =====
; ----------------------------------------------------------------------
dibuja_la_cabina:		; dibuja la cabina entera
	ld a,01eh		;8789   ; negro sobre gris
	ld d,018h		;878b   ; toda la pantalla
	ld c,020h		;878d   ; 32 unidades por punto
	ld hl,02000h		;878f
	call rellena_un_rectangulo		;8792   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	call trama_del_panel		;8795   ; llena el panel de trama
	ld a,(0d6f8h)		;8798   ; el nivel, menos uno
	cp 004h		;879b   ; el nivel 5
	jr nz,cielo_del_nivel_7		;879d
	ld a,0f1h		;879f   ; de noche: blanco sobre negro
	jp pinta_el_cielo		;87a1
cielo_del_nivel_7:
	cp 006h		;87a4   ; el nivel 7
	jr nz,cielo_azul		;87a6
	ld a,0feh		;87a8   ; blanco sobre gris: nublado
	jp pinta_el_cielo		;87aa
cielo_azul:
	ld a,0f4h		;87ad   ; blanco sobre azul
pinta_el_cielo:
	ld d,010h		;87af   ; los dos tercios de arriba
	ld c,020h		;87b1   ; 32 unidades por punto
	ld hl,02000h		;87b3
	call rellena_un_rectangulo		;87b6   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld a,0a2h		;87b9   ; la esfera grande: amarillo sobre verde
	ld d,006h		;87bb
	ld c,009h		;87bd
	ld hl,032b0h		;87bf
	call rellena_un_rectangulo		;87c2   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld a,012h		;87c5   ; sus datos: negro sobre verde
	ld d,002h		;87c7
	ld c,009h		;87c9
	ld hl,030b0h		;87cb
	call rellena_un_rectangulo		;87ce   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld a,000h		;87d1
	ld d,008h		;87d3
	ld c,009h		;87d5
	ld hl,010b0h		;87d7
	call rellena_un_rectangulo		;87da   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld a,0f1h		;87dd   ; los rotulos: blanco sobre negro
	ld c,009h		;87df
	ld d,006h		;87e1
	ld hl,03108h		;87e3
	call rellena_un_rectangulo		;87e6   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	call escribe_el_modo		;87e9   ; MANUAL, SEMI-AUTO o AUTOPILOT
	ld c,009h		;87ec
	ld iy,0b296h		;87ee
	ld de,01208h		;87f2
	call escribe_con_las_del_panel		;87f5   ; escribe C letras de (IY) con las del panel
	ld c,009h		;87f8
	ld iy,0b2b1h		;87fa
	ld de,01308h		;87fe
	call escribe_con_las_del_panel		;8801   ; escribe C letras de (IY) con las del panel
	ld c,009h		;8804
	ld iy,0b2bah		;8806
	ld de,01408h		;880a
	call escribe_con_las_del_panel		;880d   ; escribe C letras de (IY) con las del panel
	ld c,009h		;8810
	ld iy,0b2cch		;8812
	ld de,01508h		;8816
	call escribe_con_las_del_panel		;8819   ; escribe C letras de (IY) con las del panel
	ld c,009h		;881c
	ld iy,0b2d5h		;881e
	ld de,01608h		;8822
	call escribe_con_la_bios		;8825   ; escribe C letras de (IY) con las del MSX
	ld iy,0938bh		;8828   ; letras del blanco
	ld c,001h		;882c   ; una letra: R, la distancia
	ld de,010b0h		;882e
	call escribe_con_la_bios		;8831   ; escribe C letras de (IY) con las del MSX
	ld c,001h		;8834   ; I, el rumbo
	ld de,010d8h		;8836
	call escribe_con_la_bios		;8839   ; escribe C letras de (IY) con las del MSX
	ld c,001h		;883c   ; A, la altitud
	ld de,011b0h		;883e
	call escribe_con_la_bios		;8841   ; escribe C letras de (IY) con las del MSX
	ld c,001h		;8844   ; S, la velocidad
	ld de,011d0h		;8846
	call escribe_con_la_bios		;8849   ; escribe C letras de (IY) con las del MSX
	ld de,00008h		;884c
	ld c,005h		;884f   ; cinco rayas
	ld hl,0310fh		;8851
	ld a,0f4h		;8854   ; con una linea azul debajo de cada rotulo
raya_bajo_el_rotulo:
	push hl			;8856
	ld b,009h		;8857   ; nueve caracteres
raya_bajo_el_rotulo_2:
	call escribe_en_la_vram		;8859   ; escribe un byte en la VRAM
	add hl,de			;885c
	dec b			;885d
	jr nz,raya_bajo_el_rotulo_2		;885e
	pop hl			;8860
	inc h			;8861
	dec c			;8862
	jr nz,raya_bajo_el_rotulo		;8863
	ld c,009h		;8865
	ld de,01008h		;8867
	ld iy,09381h		;886a   ; fila del panel
	call escribe_con_las_del_panel		;886e   ; escribe C letras de (IY) con las del panel
	ld c,009h		;8871
	ld de,01708h		;8873
	ld iy,09381h		;8876   ; fila del panel
	call escribe_con_las_del_panel		;887a   ; escribe C letras de (IY) con las del panel
	ld de,01100h		;887d
	call columna_del_panel		;8880   ; dibuja un lado del panel
	ld de,01150h		;8883
	call columna_del_panel		;8886   ; dibuja un lado del panel
	ld de,00008h		;8889
	ld b,00bh		;888c   ; once caracteres
	ld hl,03007h		;888e
borde_izquierdo:
	ld a,011h		;8891   ; en negro
	call escribe_en_la_vram		;8893   ; escribe un byte en la VRAM
	add hl,de			;8896
	djnz borde_izquierdo		;8897
	call franja_del_borde		;8899   ; cuatro lineas que separan el cielo del panel
	ld bc,00020h		;889c   ; cuatro caracteres
	ld hl,0b843h		;889f
	ld de,01188h		;88a2
	call copia_a_la_vram		;88a5   ; copia a la VRAM sin que moleste la interrupcion
	ld bc,00020h		;88a8   ; 32 bytes
	ld hl,0b863h		;88ab
	ld de,01288h		;88ae
	call copia_a_la_vram		;88b1   ; copia a la VRAM sin que moleste la interrupcion
	ld bc,00020h		;88b4   ; 32 bytes
	ld hl,0b883h		;88b7
	ld de,01388h		;88ba
	call copia_a_la_vram		;88bd   ; copia a la VRAM sin que moleste la interrupcion
	ld bc,00020h		;88c0   ; 32 bytes
	ld hl,0b8a3h		;88c3
	ld de,01488h		;88c6
	call copia_a_la_vram		;88c9   ; copia a la VRAM sin que moleste la interrupcion
	ld c,004h		;88cc
	ld d,c			;88ce
	ld a,0c1h		;88cf   ; la esfera pequena, en verde oscuro
	ld hl,03188h		;88d1
	call rellena_un_rectangulo		;88d4   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld c,002h		;88d7
	ld d,c			;88d9
	ld a,0cah		;88da   ; y su circulo, en amarillo
	ld hl,03290h		;88dc
	call rellena_un_rectangulo		;88df   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld hl,00010h		;88e2   ; los diez tornillos
	call pone_un_tornillo		;88e5   ; pone un tornillo del panel en la columna H, fila L
	ld hl,00a10h		;88e8
	call pone_un_tornillo		;88eb   ; pone un tornillo del panel en la columna H, fila L
	ld hl,00017h		;88ee
	call pone_un_tornillo		;88f1   ; pone un tornillo del panel en la columna H, fila L
	ld hl,00a17h		;88f4
	call pone_un_tornillo		;88f7   ; pone un tornillo del panel en la columna H, fila L
	ld hl,01f17h		;88fa
	call pone_un_tornillo		;88fd   ; pone un tornillo del panel en la columna H, fila L
	ld hl,01f10h		;8900
	call pone_un_tornillo		;8903   ; pone un tornillo del panel en la columna H, fila L
	ld hl,01110h		;8906
	call pone_un_tornillo		;8909   ; pone un tornillo del panel en la columna H, fila L
	ld hl,01115h		;890c
	call pone_un_tornillo		;890f   ; pone un tornillo del panel en la columna H, fila L
	ld hl,01410h		;8912
	call pone_un_tornillo		;8915   ; pone un tornillo del panel en la columna H, fila L
	ld hl,01415h		;8918
	call pone_un_tornillo		;891b   ; pone un tornillo del panel en la columna H, fila L
	call borra_la_pantalla_de_ram		;891e   ; borra la pantalla de RAM y afina el ruido del motor
	call escribe_los_puntos		;8921   ; escribe los puntos en el panel
	ld de,01070h		;8924   ; los cuatro pilotos
	call dibuja_un_piloto		;8927   ; dibuja el marco de un piloto
	ld de,01270h		;892a
	call dibuja_un_piloto		;892d   ; dibuja el marco de un piloto
	ld de,01470h		;8930
	call dibuja_un_piloto		;8933   ; dibuja el marco de un piloto
	ld de,01670h		;8936
	call dibuja_un_piloto		;8939   ; dibuja el marco de un piloto
	ld c,003h		;893c
	ld de,01158h		;893e   ; y sus cuatro letreros
	ld iy,0babbh		;8941
	call escribe_con_las_del_panel		;8945   ; escribe C letras de (IY) con las del panel
	ld c,003h		;8948
	ld de,01358h		;894a
	call escribe_con_las_del_panel		;894d   ; escribe C letras de (IY) con las del panel
	ld c,003h		;8950
	ld de,01558h		;8952
	call escribe_con_las_del_panel		;8955   ; escribe C letras de (IY) con las del panel
	ld c,003h		;8958
	ld de,01758h		;895a
	call escribe_con_las_del_panel		;895d   ; escribe C letras de (IY) con las del panel
	ret			;8960
escala_vertical:		; dibuja los puntos de una escala vertical
	cp 005h		;8961   ; un punto cada cinco lineas
	jr c,escala_vertical_3		;8963
escala_vertical_2:
	sub 005h		;8965
	cp 005h		;8967
	jr nc,escala_vertical_2		;8969
escala_vertical_3:
	add a,e			;896b
	ld e,a			;896c
punto_de_la_escala:
	call pone_un_punto_guardando		;896d   ; pone un punto sin perder A ni HL
	inc c			;8970
	call pone_un_punto_guardando		;8971   ; pone un punto sin perder A ni HL
	add a,005h		;8974
	ld e,a			;8976
	dec c			;8977
	dec h			;8978
	jr nz,punto_de_la_escala		;8979
	ret			;897b
rayas_largas:		; tres rayas mas largas, donde van los numeros
	add a,e			;897c
	ld e,a			;897d
	call pone_un_punto_guardando		;897e   ; pone un punto sin perder A ni HL
	add a,019h		;8981   ; cada 25 lineas
	ld e,a			;8983
	call pone_un_punto_guardando		;8984   ; pone un punto sin perder A ni HL
	add a,019h		;8987
	ld e,a			;8989
	call pone_un_punto_guardando		;898a   ; pone un punto sin perder A ni HL
	ret			;898d
puntos_de_la_velocidad:		; dibuja la escala de la velocidad
	ld a,(0d6e5h)		;898e   ; cuanto se corre la escala de velocidad
	ld bc,00033h		;8991
	ld de,0001bh		;8994
	ld h,00fh		;8997   ; quince puntos
	call escala_vertical		;8999   ; dibuja los puntos de una escala vertical
	ld a,(0d6e5h)		;899c   ; cuanto se corre la escala de velocidad
	ld bc,00032h		;899f
	ld de,0001bh		;89a2
	call rayas_largas		;89a5   ; tres rayas mas largas, donde van los numeros
	ld hl,00310h		;89a8   ; borra lo que sobresale por arriba
	ld b,028h		;89ab   ; cinco caracteres
	call borra_un_trozo		;89ad   ; borra B bytes de la pantalla de RAM
	ld hl,00c10h		;89b0   ; y por abajo
	ld b,028h		;89b3
	call borra_un_trozo		;89b5   ; borra B bytes de la pantalla de RAM
	ret			;89b8
puntos_de_la_altitud:		; dibuja la escala de la altitud y las marcas fijas
	ld a,(0d6e6h)		;89b9   ; cuanto se corre la escala de altitud
	ld bc,000d3h		;89bc
	ld de,0001bh		;89bf
	ld h,00fh		;89c2   ; quince puntos
	call escala_vertical		;89c4   ; dibuja los puntos de una escala vertical
	ld a,(0d6e6h)		;89c7   ; cuanto se corre la escala de altitud
	ld bc,000d5h		;89ca
	ld de,0001bh		;89cd
	call rayas_largas		;89d0   ; tres rayas mas largas, donde van los numeros
	ld hl,003d0h		;89d3   ; borra lo que sobresale por arriba
	ld b,020h		;89d6
	call borra_un_trozo		;89d8   ; borra B bytes de la pantalla de RAM
	ld hl,00cd0h		;89db   ; y por abajo
	ld b,021h		;89de
	call borra_un_trozo		;89e0   ; borra B bytes de la pantalla de RAM
	ld hl,00de8h		;89e3
	ld b,001h		;89e6
	call borra_un_trozo		;89e8   ; borra B bytes de la pantalla de RAM
	ld hl,00d10h		;89eb
	add hl,de			;89ee
	ld de,00008h		;89ef
	ld (hl),a			;89f2
	add hl,de			;89f3
	ld (hl),a			;89f4
	add hl,de			;89f5
	ld (hl),a			;89f6
	add hl,de			;89f7
	ld (hl),a			;89f8
	ld de,000a8h		;89f9
	add hl,de			;89fc
	ld de,00008h		;89fd
	ld (hl),a			;8a00
	add hl,de			;8a01
	ld (hl),a			;8a02
	add hl,de			;8a03
	ld (hl),a			;8a04
	ld bc,00081h		;8a05   ; la marca del rumbo, cuatro puntos
	ld de,00015h		;8a08
	call pone_un_punto		;8a0b   ; pone un punto en la pantalla de RAM
	inc e			;8a0e
	call pone_un_punto		;8a0f   ; pone un punto en la pantalla de RAM
	inc e			;8a12
	call pone_un_punto		;8a13   ; pone un punto en la pantalla de RAM
	inc e			;8a16
	call pone_un_punto		;8a17   ; pone un punto en la pantalla de RAM
	ld bc,00037h		;8a1a   ; la de la velocidad
	ld de,0003fh		;8a1d
	call pone_un_punto		;8a20   ; pone un punto en la pantalla de RAM
	inc c			;8a23
	call pone_un_punto		;8a24   ; pone un punto en la pantalla de RAM
	inc c			;8a27
	call pone_un_punto		;8a28   ; pone un punto en la pantalla de RAM
	inc c			;8a2b
	call pone_un_punto		;8a2c   ; pone un punto en la pantalla de RAM
	ld bc,000cdh		;8a2f   ; y la de la altitud
	call pone_un_punto		;8a32   ; pone un punto en la pantalla de RAM
	inc c			;8a35
	call pone_un_punto		;8a36   ; pone un punto en la pantalla de RAM
	inc c			;8a39
	call pone_un_punto		;8a3a   ; pone un punto en la pantalla de RAM
	inc c			;8a3d
	call pone_un_punto		;8a3e   ; pone un punto en la pantalla de RAM
	ret			;8a41
puntos_del_rumbo:		; dibuja la escala del rumbo
	ld a,(0d6e7h)		;8a42   ; cuanto se corre la escala del rumbo
	ld bc,00046h		;8a45
	ld de,00012h		;8a48
	cp 008h		;8a4b   ; un punto cada ocho columnas
	jr c,puntos_del_rumbo_3		;8a4d
puntos_del_rumbo_2:
	sub 008h		;8a4f
	cp 008h		;8a51
	jr nc,puntos_del_rumbo_2		;8a53
puntos_del_rumbo_3:
	add a,c			;8a55
	ld c,a			;8a56
	ld h,00fh		;8a57   ; quince puntos
punto_del_rumbo:
	call pone_un_punto_guardando		;8a59   ; pone un punto sin perder A ni HL
	inc e			;8a5c
	call pone_un_punto_guardando		;8a5d   ; pone un punto sin perder A ni HL
	add a,008h		;8a60
	ld c,a			;8a62
	dec e			;8a63
	dec h			;8a64
	jr nz,punto_del_rumbo		;8a65
	ld bc,00046h		;8a67   ; las tres rayas de los numeros
	ld de,00010h		;8a6a
	ld a,(0d6e7h)		;8a6d   ; cuanto se corre la escala del rumbo
	add a,c			;8a70
	ld c,a			;8a71
	call pone_un_punto_guardando		;8a72   ; pone un punto sin perder A ni HL
	inc e			;8a75
	call pone_un_punto_guardando		;8a76   ; pone un punto sin perder A ni HL
	dec e			;8a79
	add a,028h		;8a7a
	ld c,a			;8a7c
	call pone_un_punto_guardando		;8a7d   ; pone un punto sin perder A ni HL
	inc e			;8a80
	call pone_un_punto_guardando		;8a81   ; pone un punto sin perder A ni HL
	dec e			;8a84
	add a,028h		;8a85
	ld c,a			;8a87
	call pone_un_punto_guardando		;8a88   ; pone un punto sin perder A ni HL
	inc e			;8a8b
	call pone_un_punto_guardando		;8a8c   ; pone un punto sin perder A ni HL
	dec e			;8a8f
	ld hl,00140h		;8a90   ; borra lo que sobresale por la izquierda
	ld b,010h		;8a93
	call borra_un_trozo		;8a95   ; borra B bytes de la pantalla de RAM
	ld hl,00240h		;8a98
	ld b,010h		;8a9b
	call borra_un_trozo		;8a9d   ; borra B bytes de la pantalla de RAM
	ld hl,001b8h		;8aa0   ; y por la derecha
	ld b,010h		;8aa3
	call borra_un_trozo		;8aa5   ; borra B bytes de la pantalla de RAM
	ld hl,002b8h		;8aa8
	ld b,008h		;8aab
	call borra_un_trozo		;8aad   ; borra B bytes de la pantalla de RAM
	ret			;8ab0
columna_del_panel:		; dibuja un lado del panel
	ld b,006h		;8ab1   ; seis filas
	ld c,001h		;8ab3
columna_del_panel_2:
	push bc			;8ab5
	push de			;8ab6
	ld iy,09381h		;8ab7   ; fila del panel
	call escribe_con_las_del_panel		;8abb   ; escribe C letras de (IY) con las del panel
	pop de			;8abe
	pop bc			;8abf
	inc d			;8ac0
	dec b			;8ac1
	jr nz,columna_del_panel_2		;8ac2
	ret			;8ac4
prepara_el_vdp:		; sprites de 16 por 16 y dibujos ampliados
	ld a,(0f3e0h)		;8ac5   ; el registro 1
	and 0fch		;8ac8
	or 002h		;8aca   ; sprites de 16 por 16
	ld b,a			;8acc
	ld c,001h		;8acd
	call 00047h		;8acf   ; BIOS WRTVDP - Writes data in the VDP-register
	ld ix,0b699h		;8ad2
	ld iy,0c18ah		;8ad6   ; los dibujos pequenos de los enemigos, ya ampliados
	call amplia_los_dibujos		;8ada   ; amplia tres tamanos de cada postura
	ld ix,0b929h		;8add
	ld iy,0c48ah		;8ae1   ; los dibujos pequenos, segunda mitad
	call amplia_los_dibujos		;8ae5   ; amplia tres tamanos de cada postura
	call amplia_los_grandes		;8ae8   ; amplia los dibujos grandes
prepara_los_sprites:		; prepara los dibujos de los sprites y su tabla
	ld hl,0b8c3h		;8aeb
	ld de,03800h		;8aee
	ld bc,00020h		;8af1   ; un sprite de 16 por 16
	call copia_a_la_vram		;8af4   ; copia a la VRAM sin que moleste la interrupcion
	ld b,008h		;8af7   ; una diagonal de ocho puntos: la bala
	ld hl,03820h		;8af9
	ld a,001h		;8afc
dibuja_la_bala:
	call escribe_en_la_vram		;8afe   ; escribe un byte en la VRAM
	add a,a			;8b01   ; por 2
	inc hl			;8b02
	djnz dibuja_la_bala		;8b03
	ld b,008h		;8b05   ; y otra igual
	ld hl,03840h		;8b07
	ld a,001h		;8b0a
dibuja_la_otra_bala:
	call escribe_en_la_vram		;8b0c   ; escribe un byte en la VRAM
	add a,a			;8b0f   ; por 2
	inc hl			;8b10
	djnz dibuja_la_otra_bala		;8b11
	ld hl,0938fh		;8b13   ; punto de la esfera
	ld de,03860h		;8b16
	ld bc,00003h		;8b19
	call copia_a_la_vram		;8b1c   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,0938fh		;8b1f   ; punto de la esfera
	ld de,03880h		;8b22
	ld bc,00003h		;8b25
	call copia_a_la_vram		;8b28   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,0938fh		;8b2b   ; punto de la esfera
	ld de,038a0h		;8b2e
	ld bc,00003h		;8b31
	call copia_a_la_vram		;8b34   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,09392h		;8b37   ; misil izquierda
	ld de,0d390h		;8b3a   ; el sprite del misil, mitad izquierda
	ld bc,00004h		;8b3d
	ldir		;8b40   ; 4 bytes
	ld hl,09396h		;8b42   ; misil derecha
	ld de,0d3a0h		;8b45   ; el sprite del misil, mitad derecha
	ld bc,00004h		;8b48
	ldir		;8b4b   ; 4 bytes
	ld hl,0d38ah		;8b4d   ; el sprite del misil
	ld de,03920h		;8b50
	ld bc,00020h		;8b53   ; 32 bytes
	call copia_a_la_vram		;8b56   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,0b9e9h		;8b59
	ld de,03940h		;8b5c
	ld bc,00020h		;8b5f   ; 32 bytes
	call copia_a_la_vram		;8b62   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,03a00h		;8b65
	call llena_medio_sprite		;8b68   ; dos tiras de ocho lineas: el cristal del piloto
	ld hl,03a80h		;8b6b
	call llena_medio_sprite		;8b6e   ; dos tiras de ocho lineas: el cristal del piloto
	ld hl,03aa0h		;8b71
	call llena_medio_sprite		;8b74   ; dos tiras de ocho lineas: el cristal del piloto
	ld hl,03ac0h		;8b77
	call llena_medio_sprite		;8b7a   ; dos tiras de ocho lineas: el cristal del piloto
	ld hl,03ae0h		;8b7d
	call llena_medio_sprite		;8b80   ; dos tiras de ocho lineas: el cristal del piloto
	ld hl,0ba7bh		;8b83
	ld de,03a20h		;8b86
	ld bc,00020h		;8b89   ; 32 bytes
	call copia_a_la_vram		;8b8c   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,0ba7bh		;8b8f
	ld de,03a40h		;8b92
	ld bc,00020h		;8b95   ; 32 bytes
	call copia_a_la_vram		;8b98   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,0ba7bh		;8b9b
	ld de,03a60h		;8b9e
	ld bc,00020h		;8ba1   ; 32 bytes
	call copia_a_la_vram		;8ba4   ; copia a la VRAM sin que moleste la interrupcion
	ld a,0d1h		;8ba7   ; fuera de la pantalla
	ld (0d3abh),a		;8ba9   ; la mira: linea
	ld a,000h		;8bac   ; a cero
	ld (0d3ach),a		;8bae   ; la mira: columna
	ld a,000h		;8bb1   ; a cero
	ld (0d3adh),a		;8bb3   ; la mira: dibujo
	ld a,003h		;8bb6   ; la mira, verde
	ld (0d3aeh),a		;8bb8   ; la mira: color
	ld a,0d1h		;8bbb   ; fuera de la pantalla
	ld b,020h		;8bbd   ; los treinta y dos sprites
	ld de,00004h		;8bbf
	ld hl,0d3abh		;8bc2   ; la mira: linea
esconde_los_sprites:
	ld (hl),a			;8bc5   ; la mira: linea
	add hl,de			;8bc6
	djnz esconde_los_sprites		;8bc7
	ld hl,00104h		;8bc9   ; negra
	ld (0d3b1h),hl		;8bcc   ; la primera bala: dibujo y color
	ld l,008h		;8bcf
	ld (0d3b5h),hl		;8bd1   ; la segunda bala: dibujo y color
	ld hl,0070ch		;8bd4   ; celeste
	ld (0d3b9h),hl		;8bd7   ; el primer punto de la esfera: dibujo y color
	ld hl,00110h		;8bda   ; negro
	ld (0d3bdh),hl		;8bdd   ; el segundo punto de la esfera: dibujo y color
	ld hl,00f14h		;8be0   ; blanco
	ld (0d3d5h),hl		;8be3   ; el tercer punto de la esfera: dibujo y color
	ld hl,00e18h		;8be6   ; gris
	ld (0d3c5h),hl		;8be9   ; el sprite del primer enemigo: dibujo y color
	ld l,01ch		;8bec
	ld (0d3c9h),hl		;8bee   ; el sprite del segundo enemigo: dibujo y color
	ld l,020h		;8bf1
	ld (0d3cdh),hl		;8bf3   ; el sprite del tercer enemigo: dibujo y color
	ld hl,00b24h		;8bf6   ; amarillo
	ld (0d3d1h),hl		;8bf9   ; el misil del jugador: dibujo
	ld hl,00128h		;8bfc   ; negro
	ld (0d3c1h),hl		;8bff   ; el misil enemigo: dibujo y color
	ld hl,00e30h		;8c02   ; gris
	ld (0d3ddh),hl		;8c05   ; el enemigo grande: dibujo y color del primer cuarto
	ld l,034h		;8c08
	ld (0d3e1h),hl		;8c0a   ; el enemigo grande: dibujo y color del segundo cuarto
	ld l,038h		;8c0d
	ld (0d3e5h),hl		;8c0f   ; el enemigo grande: dibujo y color del tercer cuarto
	ld l,03ch		;8c12
	ld (0d3e9h),hl		;8c14   ; el enemigo grande: dibujo y color del ultimo cuarto
	ld hl,07483h		;8c17   ; en el panel
	ld (0d3ebh),hl		;8c1a   ; el piloto WRN: linea y columna
	ld hl,00f40h		;8c1d   ; blanco
	ld (0d3edh),hl		;8c20   ; el piloto WRN: dibujo y color
	ld hl,00144h		;8c23   ; negro
	ld (0d3f1h),hl		;8c26   ; los destellos del primer enemigo: dibujo y color
	ld hl,00148h		;8c29
	ld (0d3f5h),hl		;8c2c   ; los destellos del segundo enemigo: dibujo y color
	ld hl,0014ch		;8c2f
	ld (0d3f9h),hl		;8c32   ; los destellos del tercer enemigo: dibujo y color
	ld hl,07493h		;8c35   ; debajo del anterior
	ld (0d3fbh),hl		;8c38   ; el piloto EJT: linea y columna
	ld hl,00f50h		;8c3b   ; blanco
	ld (0d3fdh),hl		;8c3e   ; el piloto EJT: dibujo y color
	ld hl,074a3h		;8c41   ; debajo del anterior
	ld (0d3ffh),hl		;8c44   ; el piloto ECM: linea y columna
	ld hl,00f54h		;8c47   ; blanco
	ld (0d401h),hl		;8c4a   ; el piloto ECM: dibujo y color
	ld hl,074b3h		;8c4d   ; debajo del anterior
	ld (0d403h),hl		;8c50   ; la aguja del combustible: linea y columna
	ld hl,00258h		;8c53   ; verde
	ld (0d405h),hl		;8c56   ; la aguja del combustible: dibujo y color
	ld hl,074b3h		;8c59
	ld (0d407h),hl		;8c5c   ; el fondo del piloto FUL: linea y columna
	ld hl,00f5ch		;8c5f   ; blanco
	ld (0d409h),hl		;8c62   ; el fondo del piloto FUL: dibujo y color
	ld hl,0d3abh		;8c65   ; la mira: linea
	ld de,01b00h		;8c68
	ld bc,00080h		;8c6b
	call copia_a_la_vram		;8c6e   ; copia a la VRAM sin que moleste la interrupcion
	ret			;8c71
franja_del_borde:		; cuatro lineas que separan el cielo del panel
	ld b,020h		;8c72   ; treinta y dos caracteres
	ld de,00008h		;8c74
	ld hl,02f04h		;8c77
linea_celeste:
	ld a,055h		;8c7a   ; en azul claro
	call escribe_en_la_vram		;8c7c   ; escribe un byte en la VRAM
	add hl,de			;8c7f
	djnz linea_celeste		;8c80
	ld b,020h		;8c82   ; 32 veces
	ld hl,02f05h		;8c84
linea_negra:
	ld a,011h		;8c87   ; en negro
	call escribe_en_la_vram		;8c89   ; escribe un byte en la VRAM
	add hl,de			;8c8c
	djnz linea_negra		;8c8d
	ld b,020h		;8c8f   ; 32 veces
	ld hl,02f06h		;8c91
linea_azul:
	ld a,044h		;8c94   ; en azul
	call escribe_en_la_vram		;8c96   ; escribe un byte en la VRAM
	add hl,de			;8c99
	djnz linea_azul		;8c9a
	ld b,020h		;8c9c   ; 32 veces
	ld hl,02f07h		;8c9e
otra_linea_celeste:
	ld a,055h		;8ca1   ; en azul claro
	call escribe_en_la_vram		;8ca3   ; escribe un byte en la VRAM
	add hl,de			;8ca6
	djnz otra_linea_celeste		;8ca7
	ret			;8ca9
apunta_el_sprite:		; apunta linea y columna
	ld (ix+000h),l		;8caa   ; su linea en la esfera
	ld (ix+001h),h		;8cad   ; su columna en la esfera
	ret			;8cb0
espera_el_disparo:		; espera a que se pulse y se suelte
	call mira_el_disparo		;8cb1   ; la barra o el gatillo del mando 2; de paso, remueve el azar
	jr nz,espera_el_disparo		;8cb4   ; espera a que se pulse y se suelte
espera_a_que_se_suelte:
	call mira_el_disparo		;8cb6   ; la barra o el gatillo del mando 2; de paso, remueve el azar
	jr z,espera_a_que_se_suelte		;8cb9
	ret			;8cbb

; ----------------------------------------------------------------------
; ===== EL SUELO Y EL HORIZONTE =====
; ----------------------------------------------------------------------
dibuja_el_suelo:		; dibuja el horizonte y las rayas del suelo
	call centro_del_horizonte		;8cbc   ; calcula por donde pasa el horizonte
	ld (0d6f1h),bc		;8cbf   ; el punto del horizonte, X
	ld (0d6f3h),de		;8cc3   ; el punto del horizonte, Y
	ld a,d			;8cc7
	or a			;8cc8   ; el horizonte no se ve
	jp nz,solo_se_ve_el_suelo		;8cc9   ; sin horizonte y bajando: todo azul claro
	call pone_un_punto_guardando		;8ccc   ; pone un punto sin perder A ni HL
	push de			;8ccf
	ld hl,02000h		;8cd0
	call lee_de_la_vram		;8cd3   ; lee un byte de la VRAM
	cp 0f5h		;8cd6   ; no se veia mas que suelo
	jp nz,acerca_el_suelo		;8cd8
	ld a,0f4h		;8cdb   ; otra vez el azul del cielo
	push bc			;8cdd
	ld c,020h		;8cde   ; 32 unidades por punto
	ld d,010h		;8ce0
	call rellena_un_rectangulo		;8ce2   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	call franja_del_borde		;8ce5   ; cuatro lineas que separan el cielo del panel
	pop bc			;8ce8
acerca_el_suelo:
	ld hl,(0d6ech)		;8ce9   ; por donde va el suelo que se acerca
	ld de,(0c103h)		;8cec   ; la velocidad del jugador
	add hl,de			;8cf0
	ld a,h			;8cf1
	cp 007h		;8cf2   ; el suelo se repite cada siete pasos
	jr nc,acerca_el_suelo_2		;8cf4
	sub 006h		;8cf6   ; vuelve a empezar
acerca_el_suelo_2:
	ld h,a			;8cf8
	ld (0d6ech),hl		;8cf9   ; por donde va el suelo que se acerca
	ld l,000h		;8cfc
	ld (0d660h),hl		;8cfe   ; la profundidad de la linea del suelo
	ld hl,0d42bh		;8d01   ; la tabla del seno, 256 entradas
	ld a,(0c105h)		;8d04   ; el alabeo del jugador
	and 07fh		;8d07   ; el alabeo, en media vuelta
	add a,a			;8d09   ; por 2
	ld e,a			;8d0a
	ld d,000h		;8d0b
	add hl,de			;8d0d
	ld l,(hl)			;8d0e
	pop de			;8d0f
	call raya_segun_el_alabeo		;8d10   ; una raya hacia los dos lados, con la inclinacion del alabeo
	call rayas_de_fuga		;8d13   ; las rayas que salen del horizonte, a un lado y al otro
otra_raya_del_suelo:
	call siguiente_raya_del_suelo		;8d16   ; la raya siguiente, cada vez mas separada
	ld a,d			;8d19
	or a			;8d1a   ; ya no caben mas
	ret nz			;8d1b
	call pone_un_punto_guardando		;8d1c   ; pone un punto sin perder A ni HL
	call raya_segun_el_alabeo		;8d1f   ; una raya hacia los dos lados, con la inclinacion del alabeo
	jp otra_raya_del_suelo		;8d22
raya_segun_el_alabeo:		; una raya hacia los dos lados, con la inclinacion del alabeo
	ld a,(0c105h)		;8d25   ; el alabeo del jugador
	and 07fh		;8d28
	push bc			;8d2a
	push de			;8d2b
	cp 040h		;8d2c   ; en que octavo esta
	jr nc,raya_al_otro_lado		;8d2e
	cp 020h		;8d30   ; cerca de la horizontal
	jr nc,raya_de_pie		;8d32
	call raya_izquierda_arriba		;8d34   ; hacia la izquierda y arriba: un punto de cada cuatro
	pop de			;8d37
	pop bc			;8d38
	jp raya_derecha_abajo		;8d39   ; hacia la derecha y abajo: un punto de cada cuatro
raya_de_pie:
	call raya_arriba_izquierda		;8d3c   ; hacia arriba y a la izquierda: un punto de cada cuatro
	pop de			;8d3f
	pop bc			;8d40
	jp raya_abajo_derecha		;8d41   ; hacia abajo y a la derecha: un punto de cada cuatro
raya_al_otro_lado:
	cp 060h		;8d44   ; cerca de la horizontal
	jr nc,raya_tumbada		;8d46
	call raya_abajo_izquierda		;8d48   ; hacia abajo y a la izquierda: un punto de cada cuatro
	pop de			;8d4b
	pop bc			;8d4c
	jp raya_arriba_derecha		;8d4d   ; hacia arriba y a la derecha: un punto de cada cuatro
raya_tumbada:
	call raya_izquierda_abajo		;8d50   ; hacia la izquierda y abajo: un punto de cada cuatro
	pop de			;8d53
	pop bc			;8d54
	jp raya_derecha_arriba		;8d55   ; hacia la derecha y arriba: un punto de cada cuatro

; ----------------------------------------------------------------------
; ===== OCHO MANERAS DE TRAZAR UNA RAYA =====
; ----------------------------------------------------------------------
raya_izquierda_arriba:		; hacia la izquierda y arriba: un punto de cada cuatro
	ld h,080h		;8d58   ; el redondeo
raya_1:
	ld a,003h		;8d5a   ; hasta el borde
	cp c			;8d5c
	ret nc			;8d5d
	cp e			;8d5e
	ret nc			;8d5f
	ld a,h			;8d60
	add a,l			;8d61
	jr nc,raya_1b		;8d62
	dec e			;8d64   ; sube una linea cada vez que se pasa de 256
raya_1b:
	dec c			;8d65
	add a,l			;8d66
	jr nc,raya_1c		;8d67
	dec e			;8d69
raya_1c:
	dec c			;8d6a
	add a,l			;8d6b
	jr nc,raya_1d		;8d6c
	dec e			;8d6e
raya_1d:
	dec c			;8d6f
	add a,l			;8d70
	jr nc,raya_1e		;8d71
	dec e			;8d73
raya_1e:
	dec c			;8d74
	ld h,a			;8d75
	push hl			;8d76
	call pone_un_punto		;8d77   ; pone un punto en la pantalla de RAM
	pop hl			;8d7a
	jp raya_1		;8d7b
raya_izquierda_abajo:		; hacia la izquierda y abajo: un punto de cada cuatro
	ld h,080h		;8d7e   ; el redondeo
raya_2:
	ld a,003h		;8d80   ; hasta el borde
	cp c			;8d82
	ret nc			;8d83
	ld a,07bh		;8d84   ; o hasta el panel
	cp e			;8d86
	ret c			;8d87
	ld a,h			;8d88
	add a,l			;8d89
	jr nc,raya_2b		;8d8a
	inc e			;8d8c   ; baja una linea cada vez que se pasa de 256
raya_2b:
	dec c			;8d8d
	add a,l			;8d8e
	jr nc,raya_2c		;8d8f
	inc e			;8d91
raya_2c:
	dec c			;8d92
	add a,l			;8d93
	jr nc,raya_2d		;8d94
	inc e			;8d96
raya_2d:
	dec c			;8d97
	add a,l			;8d98
	jr nc,raya_2e		;8d99
	inc e			;8d9b
raya_2e:
	dec c			;8d9c
	ld h,a			;8d9d
	push hl			;8d9e
	call pone_un_punto		;8d9f   ; pone un punto en la pantalla de RAM
	pop hl			;8da2
	jp raya_2		;8da3
raya_abajo_izquierda:		; hacia abajo y a la izquierda: un punto de cada cuatro
	ld h,080h		;8da6   ; el redondeo
raya_3:
	ld a,003h		;8da8   ; hasta el borde
	cp c			;8daa
	ret nc			;8dab
	ld a,07bh		;8dac   ; o hasta el panel
	cp e			;8dae
	ret c			;8daf
	ld a,h			;8db0
	add a,l			;8db1
	jr nc,raya_3b		;8db2
	dec c			;8db4   ; una columna cada vez que se pasa de 256
raya_3b:
	inc e			;8db5
	add a,l			;8db6
	jr nc,raya_3c		;8db7
	dec c			;8db9
raya_3c:
	inc e			;8dba
	add a,l			;8dbb
	jr nc,raya_3d		;8dbc
	dec c			;8dbe
raya_3d:
	inc e			;8dbf
	add a,l			;8dc0
	jr nc,raya_3e		;8dc1
	dec c			;8dc3
raya_3e:
	inc e			;8dc4
	ld h,a			;8dc5
	push hl			;8dc6
	call pone_un_punto		;8dc7   ; pone un punto en la pantalla de RAM
	pop hl			;8dca
	jp raya_3		;8dcb
raya_arriba_izquierda:		; hacia arriba y a la izquierda: un punto de cada cuatro
	ld h,080h		;8dce   ; el redondeo
raya_4:
	ld a,003h		;8dd0   ; hasta el borde
	cp c			;8dd2
	ret nc			;8dd3
	cp e			;8dd4
	ret nc			;8dd5
	ld a,h			;8dd6
	add a,l			;8dd7
	jr nc,raya_4b		;8dd8
	dec c			;8dda   ; una columna cada vez que se pasa de 256
raya_4b:
	dec e			;8ddb
	add a,l			;8ddc
	jr nc,raya_4c		;8ddd
	dec c			;8ddf
raya_4c:
	dec e			;8de0
	add a,l			;8de1
	jr nc,raya_4d		;8de2
	dec c			;8de4
raya_4d:
	dec e			;8de5
	add a,l			;8de6
	jr nc,raya_4e		;8de7
	dec c			;8de9
raya_4e:
	dec e			;8dea
	ld h,a			;8deb
	push hl			;8dec
	call pone_un_punto		;8ded   ; pone un punto en la pantalla de RAM
	pop hl			;8df0
	jp raya_4		;8df1
raya_derecha_abajo:		; hacia la derecha y abajo: un punto de cada cuatro
	ld h,080h		;8df4   ; el redondeo
raya_5:
	ld a,0fbh		;8df6   ; hasta el borde
	cp c			;8df8
	ret c			;8df9
	ld a,07bh		;8dfa   ; o hasta el panel
	cp e			;8dfc
	ret c			;8dfd
	ld a,h			;8dfe
	add a,l			;8dff
	jr nc,raya_5b		;8e00
	inc e			;8e02   ; baja una linea cada vez que se pasa de 256
raya_5b:
	inc c			;8e03
	add a,l			;8e04
	jr nc,raya_5c		;8e05
	inc e			;8e07
raya_5c:
	inc c			;8e08
	add a,l			;8e09
	jr nc,raya_5d		;8e0a
	inc e			;8e0c
raya_5d:
	inc c			;8e0d
	add a,l			;8e0e
	jr nc,raya_5e		;8e0f
	inc e			;8e11
raya_5e:
	inc c			;8e12
	ld h,a			;8e13
	push hl			;8e14
	call pone_un_punto		;8e15   ; pone un punto en la pantalla de RAM
	pop hl			;8e18
	jp raya_5		;8e19
raya_derecha_arriba:		; hacia la derecha y arriba: un punto de cada cuatro
	ld h,080h		;8e1c   ; el redondeo
raya_6:
	ld a,0fbh		;8e1e   ; hasta el borde
	cp c			;8e20
	ret c			;8e21
	ld a,003h		;8e22   ; o hasta arriba
	cp e			;8e24
	ret nc			;8e25
	ld a,h			;8e26
	add a,l			;8e27
	jr nc,raya_6b		;8e28
	dec e			;8e2a   ; sube una linea cada vez que se pasa de 256
raya_6b:
	inc c			;8e2b
	add a,l			;8e2c
	jr nc,raya_6c		;8e2d
	dec e			;8e2f
raya_6c:
	inc c			;8e30
	add a,l			;8e31
	jr nc,raya_6d		;8e32
	dec e			;8e34
raya_6d:
	inc c			;8e35
	add a,l			;8e36
	jr nc,raya_6e		;8e37
	dec e			;8e39
raya_6e:
	inc c			;8e3a
	ld h,a			;8e3b
	push hl			;8e3c
	call pone_un_punto		;8e3d   ; pone un punto en la pantalla de RAM
	pop hl			;8e40
	jp raya_6		;8e41
raya_abajo_derecha:		; hacia abajo y a la derecha: un punto de cada cuatro
	ld h,080h		;8e44   ; el redondeo
raya_7:
	ld a,0fbh		;8e46   ; hasta el borde
	cp c			;8e48
	ret c			;8e49
	ld a,07bh		;8e4a   ; o hasta el panel
	cp e			;8e4c
	ret c			;8e4d
	ld a,h			;8e4e
	add a,l			;8e4f
	jr nc,raya_7b		;8e50
	inc c			;8e52   ; una columna cada vez que se pasa de 256
raya_7b:
	inc e			;8e53
	add a,l			;8e54
	jr nc,raya_7c		;8e55
	inc c			;8e57
raya_7c:
	inc e			;8e58
	add a,l			;8e59
	jr nc,raya_7d		;8e5a
	inc c			;8e5c
raya_7d:
	inc e			;8e5d
	add a,l			;8e5e
	jr nc,raya_7e		;8e5f
	inc c			;8e61
raya_7e:
	inc e			;8e62
	ld h,a			;8e63
	push hl			;8e64
	call pone_un_punto		;8e65   ; pone un punto en la pantalla de RAM
	pop hl			;8e68
	jp raya_7		;8e69
raya_arriba_derecha:		; hacia arriba y a la derecha: un punto de cada cuatro
	ld h,080h		;8e6c   ; el redondeo
raya_8:
	ld a,0fbh		;8e6e   ; hasta el borde
	cp c			;8e70
	ret c			;8e71
	ld a,003h		;8e72   ; o hasta arriba
	cp e			;8e74
	ret nc			;8e75
	ld a,h			;8e76
	add a,l			;8e77
	jr nc,raya_8b		;8e78
	inc c			;8e7a   ; una columna cada vez que se pasa de 256
raya_8b:
	dec e			;8e7b
	add a,l			;8e7c
	jr nc,raya_8c		;8e7d
	inc c			;8e7f
raya_8c:
	dec e			;8e80
	add a,l			;8e81
	jr nc,raya_8d		;8e82
	inc c			;8e84
raya_8d:
	dec e			;8e85
	add a,l			;8e86
	jr nc,raya_8e		;8e87
	inc c			;8e89
raya_8e:
	dec e			;8e8a
	ld h,a			;8e8b
	push hl			;8e8c
	call pone_un_punto		;8e8d   ; pone un punto en la pantalla de RAM
	pop hl			;8e90
	jp raya_8		;8e91
centro_del_horizonte:		; calcula por donde pasa el horizonte
	call cabeceo_visible		;8e94   ; el cabeceo, con un poco mas cuanto mas alto se vuela
	ld hl,0d42bh		;8e97   ; la tabla del seno, 256 entradas
	ld de,(0c105h)		;8e9a   ; el alabeo del jugador
	ld d,000h		;8e9e
	add hl,de			;8ea0
	push hl			;8ea1
	ld e,(hl)			;8ea2   ; la tabla del seno, 256 entradas
	ld a,e			;8ea3
	ld (0d6ebh),a		;8ea4   ; el seno del alabeo
	ld a,(0d63ch)		;8ea7   ; el cabeceo con el que se dibuja el suelo
	cp 080h		;8eaa   ; hacia abajo
	jp c,centro_del_horizonte_2		;8eac
	neg		;8eaf   ; sin signo
centro_del_horizonte_2:
	ld c,a			;8eb1
	sla c		;8eb2   ; por 2
	push bc			;8eb4
	call multiplica_8		;8eb5   ; multiplica E por C; resultado en HL
	ex de,hl			;8eb8
	pop bc			;8eb9
	pop hl			;8eba
	inc h			;8ebb   ; del seno al coseno
	ld e,(hl)			;8ebc
	ld a,e			;8ebd
	ld (0d6eah),a		;8ebe   ; el coseno del alabeo
	call multiplica_8		;8ec1   ; multiplica E por C; resultado en HL
	ld e,h			;8ec4
	ld c,d			;8ec5
	ld d,0ffh		;8ec6   ; de momento, no se ve
	call signos_del_horizonte		;8ec8   ; hacia que lado se corre, segun el alabeo y el cabeceo
	ld a,h			;8ecb
	or a			;8ecc   ; hacia que lado
	ld a,080h		;8ecd   ; la columna del centro
	jp nz,horizonte_a_la_izquierda		;8ecf
	add a,c			;8ed2
	ld c,a			;8ed3
	jp altura_del_horizonte		;8ed4
horizonte_a_la_izquierda:
	sub c			;8ed7
	ld c,a			;8ed8
altura_del_horizonte:
	ret c			;8ed9
	ld a,l			;8eda
	or a			;8edb
	ld a,044h		;8edc   ; la linea del centro
	jp nz,horizonte_mas_arriba		;8ede
	add a,e			;8ee1
	jp horizonte_visible		;8ee2
horizonte_mas_arriba:
	sub e			;8ee5
horizonte_visible:
	cp 07dh		;8ee6   ; cae en el panel
	ret nc			;8ee8
	ld e,a			;8ee9
	ld d,000h		;8eea   ; se ve
	ld b,000h		;8eec
	ret			;8eee
signos_del_horizonte:		; hacia que lado se corre, segun el alabeo y el cabeceo
	ld a,(0d63ch)		;8eef   ; el cabeceo con el que se dibuja el suelo
	and 07fh		;8ef2
	cp 040h		;8ef4   ; boca abajo
	jp nc,boca_abajo		;8ef6
	ld hl,00000h		;8ef9
	jp signos_del_horizonte_2		;8efc
boca_abajo:
	ld hl,08080h		;8eff
signos_del_horizonte_2:
	ld a,(0c105h)		;8f02   ; el alabeo del jugador
	cp 080h		;8f05   ; girado a un lado
	jp nc,signos_del_horizonte_3		;8f07
	ld a,080h		;8f0a   ; se cambia el signo de los lados
	add a,h			;8f0c
	ld h,a			;8f0d
	ld a,(0c105h)		;8f0e   ; el alabeo del jugador
signos_del_horizonte_3:
	cp 040h		;8f11   ; todavia derecho
	jp c,signos_del_horizonte_4		;8f13
	cp 0c0h		;8f16   ; todavia derecho
	jp nc,signos_del_horizonte_4		;8f18
	ld a,l			;8f1b
	add a,080h		;8f1c   ; se cambia el signo de la altura
	ld l,a			;8f1e
signos_del_horizonte_4:
	push de			;8f1f
	ld a,(0d63ch)		;8f20   ; el cabeceo con el que se dibuja el suelo
	ld d,h			;8f23
	ld e,l			;8f24
	cp 080h		;8f25   ; hacia abajo, los dos al reves
	jr c,signos_apuntados		;8f27
	ld a,d			;8f29
	add a,080h		;8f2a
	ld d,a			;8f2c
	ld a,e			;8f2d
	add a,080h		;8f2e
	ld e,a			;8f30
signos_apuntados:
	ld (0d6e8h),de		;8f31   ; los signos del horizonte
	pop de			;8f35
	ret			;8f36
siguiente_raya_del_suelo:		; la raya siguiente, cada vez mas separada
	push hl			;8f37
	ld de,(0d660h)		;8f38   ; la profundidad de la linea del suelo
	ld a,d			;8f3c
	add a,006h		;8f3d   ; cada paso crece en seis: asi se hace la perspectiva
	ld d,a			;8f3f
	add a,e			;8f40
	jp nc,siguiente_raya_2		;8f41
	ld d,0ffh		;8f44   ; se acabo
	jp raya_calculada		;8f46
siguiente_raya_2:
	ld e,a			;8f49
	ld (0d660h),de		;8f4a   ; la profundidad de la linea del suelo
	ld de,(0d6ebh)		;8f4e   ; el seno del alabeo
	ld c,a			;8f52
	push bc			;8f53
	call multiplica_8		;8f54   ; multiplica E por C; resultado en HL
	ld a,h			;8f57
	pop bc			;8f58
	ld de,(0d6eah)		;8f59   ; el coseno del alabeo
	ld d,a			;8f5d
	call multiplica_8		;8f5e   ; multiplica E por C; resultado en HL
	ld e,h			;8f61
	ld c,d			;8f62
	ld d,0ffh		;8f63
	ld hl,(0d6e8h)		;8f65   ; los signos del horizonte
	ld a,h			;8f68
	or a			;8f69
	ld a,(0d6f1h)		;8f6a   ; el punto del horizonte, X
	jp nz,raya_hacia_el_otro_lado		;8f6d
	add a,c			;8f70
	ld c,a			;8f71
	jp raya_altura		;8f72
raya_hacia_el_otro_lado:
	sub c			;8f75
	ld c,a			;8f76
raya_altura:
	jr c,raya_calculada		;8f77
	ld a,l			;8f79
	or a			;8f7a
	ld a,(0d6f3h)		;8f7b   ; el punto del horizonte, Y
	jp nz,raya_mas_arriba		;8f7e
	add a,e			;8f81
	cp 07dh		;8f82   ; cae en el panel
	jr nc,raya_calculada		;8f84
	jp raya_visible		;8f86
raya_mas_arriba:
	sub e			;8f89
	jr c,raya_calculada		;8f8a
raya_visible:
	ld e,a			;8f8c
	ld d,000h		;8f8d
	ld b,000h		;8f8f   ; 0 veces
raya_calculada:
	pop hl			;8f91
	ret			;8f92
borra_un_trozo:		; borra B bytes de la pantalla de RAM
	ld a,000h		;8f93
	ld de,0d910h		;8f95   ; la pantalla en RAM: 4 KB
	add hl,de			;8f98
borra_un_trozo_2:
	ld (hl),a			;8f99
	inc hl			;8f9a
	djnz borra_un_trozo_2		;8f9b
	ret			;8f9d

; ----------------------------------------------------------------------
; ===== LA ESFERA PEQUENA =====
; ----------------------------------------------------------------------
pinta_la_esfera:		; pone a cada enemigo en la esfera
	ld iy,0c115h		;8f9e   ; la ficha del primer enemigo
	ld ix,0d3b7h		;8fa2   ; el primer enemigo en la esfera del radar
	call enemigo_en_la_esfera		;8fa6   ; pone un enemigo en la esfera, visto desde arriba
	ld a,(0d80fh)		;8fa9   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;8fac   ; un solo MSX
	ret nz			;8fad
	ld a,(0d6f8h)		;8fae   ; el nivel, menos uno
	cp 001h		;8fb1   ; el segundo, desde el nivel 2
	ret c			;8fb3
	call mueve_las_balas		;8fb4   ; lleva las dos balas hacia la mira
	ld iy,0c13ch		;8fb7   ; la ficha del segundo enemigo
	ld ix,0d3bbh		;8fbb   ; el segundo enemigo en la esfera del radar
	call enemigo_en_la_esfera		;8fbf   ; pone un enemigo en la esfera, visto desde arriba
	ld a,(0d6f8h)		;8fc2   ; el nivel, menos uno
	cp 005h		;8fc5   ; el tercero, desde el nivel 6
	ret c			;8fc7
	ld iy,0c163h		;8fc8   ; la ficha del tercer enemigo
	ld ix,0d3d3h		;8fcc   ; el tercer enemigo en la esfera del radar
	jp enemigo_en_la_esfera		;8fd0   ; pone un enemigo en la esfera, visto desde arriba
enemigo_en_la_esfera:		; pone un enemigo en la esfera, visto desde arriba
	ld c,(iy+020h)		;8fd3   ; a que distancia esta, byte alto
	srl c		;8fd6   ; la distancia, entre 512
	ld a,c			;8fd8
	cp 00fh		;8fd9   ; fuera de la esfera
	jp nc,fuera_de_la_esfera		;8fdb
	push bc			;8fde
	ld a,(iy+01ch)		;8fdf   ; en que direccion esta
	ld de,(0c102h)		;8fe2   ; el rumbo del jugador, en vueltas de 256
	sub e			;8fe6   ; segun hacia donde mira el jugador
	ld (0d65bh),a		;8fe7   ; cuenta o punto de trabajo, X
	ld e,a			;8fea
	ld d,000h		;8feb
	ld hl,0d42bh		;8fed   ; la tabla del seno, 256 entradas
	add hl,de			;8ff0
	push hl			;8ff1
	ld e,(hl)			;8ff2   ; la tabla del seno, 256 entradas
	call multiplica_8		;8ff3   ; multiplica E por C; resultado en HL
	ld e,h			;8ff6
	pop hl			;8ff7
	inc h			;8ff8   ; del seno al coseno
	pop bc			;8ff9
	push de			;8ffa
	ld e,(hl)			;8ffb
	call multiplica_8		;8ffc   ; multiplica E por C; resultado en HL
	pop de			;8fff
	ld b,000h		;9000
	ld c,h			;9002
	ld hl,00096h		;9003   ; la columna del centro
	ld a,(0d65bh)		;9006   ; cuenta o punto de trabajo, X
	bit 7,a		;9009   ; a un lado o al otro
	jr nz,a_la_izquierda_de_la_esfera		;900b
	add hl,de			;900d
	ex de,hl			;900e
	jp altura_en_la_esfera		;900f
a_la_izquierda_de_la_esfera:
	or a			;9012   ; sin acarreo, para restar
	sbc hl,de		;9013
	ex de,hl			;9015
altura_en_la_esfera:
	ld hl,00096h		;9016   ; la linea del centro
	sub 040h		;9019
	bit 7,a		;901b   ; delante o detras
	jr nz,detras_en_la_esfera		;901d
	add hl,bc			;901f
	jp apunta_en_la_esfera		;9020
detras_en_la_esfera:
	sbc hl,bc		;9023
apunta_en_la_esfera:
	ld h,e			;9025
	jp apunta_el_sprite		;9026   ; apunta linea y columna
fuera_de_la_esfera:
	ld hl,0ffffh		;9029
	jp apunta_el_sprite		;902c   ; apunta linea y columna

; ----------------------------------------------------------------------
; ===== LOS DATOS DEL BLANCO =====
; ----------------------------------------------------------------------
datos_del_blanco:		; escribe distancia, rumbo, altitud y velocidad del blanco
	ld ix,(0d6fch)		;902f   ; el enemigo elegido como blanco
	ld e,(ix+01fh)		;9033   ; a que distancia esta, byte bajo
	ld d,(ix+020h)		;9036   ; a que distancia esta, byte alto
	ld a,03ch		;9039   ; a mas de 15.360 no llega el radar
	cp d			;903b
	jp c,blanco_lejos		;903c
escribe_los_datos:
	ld hl,00000h		;903f
	ld bc,0001ah		;9042   ; la distancia, entre 26
	call divide		;9045   ; divide HL:DE entre BC; cociente en DE, resto en HL
	call cinco_cifras		;9048   ; pasa DE a cinco cifras en texto
	ld iy,0d806h		;904b   ; las cifras del numero, desde las centenas
	ld c,003h		;904f
	ld de,010b8h		;9051   ; tras la R
	call escribe_con_la_bios		;9054   ; escribe C letras de (IY) con las del MSX
	ld l,(ix+01ch)		;9057   ; en que direccion esta
	ld h,000h		;905a
	ld bc,00168h		;905c   ; de 256 a 360 grados
	call multiplica_16		;905f   ; multiplica HL por BC; resultado en BC:DE
	ld l,d			;9062
	ld h,c			;9063
	call tres_cifras		;9064   ; pasa HL a tres cifras en texto
	ld iy,0d806h		;9067   ; las cifras del numero, desde las centenas
	ld c,003h		;906b
	ld de,010e0h		;906d   ; tras la I
	call escribe_con_la_bios		;9070   ; escribe C letras de (IY) con las del MSX
	ld e,(ix+00dh)		;9073   ; su altitud, byte bajo
	ld d,(ix+00eh)		;9076   ; su altitud, byte alto
	ld hl,00000h		;9079
	ld bc,00032h		;907c   ; la altitud, entre cincuenta
	call divide		;907f   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ex de,hl			;9082
	call dos_cifras		;9083   ; pasa HL a dos cifras en texto
	ld iy,0d807h		;9086   ; las cifras del numero, desde las decenas
	ld c,002h		;908a
	ld de,011b8h		;908c   ; tras la A
	call escribe_con_la_bios		;908f   ; escribe C letras de (IY) con las del MSX
	ld e,(ix+001h)		;9092   ; su velocidad, byte bajo
	ld d,(ix+002h)		;9095   ; su velocidad, byte alto
	sla e		;9098   ; DE por 2
	rl d		;909a
	call cinco_cifras		;909c   ; pasa DE a cinco cifras en texto
	ld iy,0d805h		;909f   ; las cifras del numero, desde los millares
	ld c,004h		;90a3
	ld de,011d8h		;90a5   ; tras la S
	call escribe_con_la_bios		;90a8   ; escribe C letras de (IY) con las del MSX
	ret			;90ab
raya_de_fuga:		; traza una raya de fuga, del horizonte hacia abajo
	cp 080h		;90ac   ; en que mitad esta
	jr nc,raya_de_fuga_4		;90ae
	and 07fh		;90b0
	cp 020h		;90b2   ; en que octavo
	jr nc,raya_de_fuga_2		;90b4
	jp raya_abajo_izquierda		;90b6   ; hacia abajo y a la izquierda: un punto de cada cuatro
raya_de_fuga_2:
	cp 040h		;90b9
	jr nc,raya_de_fuga_3		;90bb
	jp raya_izquierda_abajo		;90bd   ; hacia la izquierda y abajo: un punto de cada cuatro
raya_de_fuga_3:
	cp 060h		;90c0
	jp nc,raya_arriba_izquierda		;90c2   ; hacia arriba y a la izquierda: un punto de cada cuatro
	jp raya_izquierda_arriba		;90c5   ; hacia la izquierda y arriba: un punto de cada cuatro
raya_de_fuga_4:
	and 07fh		;90c8
	cp 040h		;90ca
	jr nc,raya_de_fuga_5		;90cc
	cp 020h		;90ce
	jp c,raya_arriba_derecha		;90d0   ; hacia arriba y a la derecha: un punto de cada cuatro
	jp raya_derecha_arriba		;90d3   ; hacia la derecha y arriba: un punto de cada cuatro
raya_de_fuga_5:
	cp 060h		;90d6
	jp c,raya_derecha_abajo		;90d8   ; hacia la derecha y abajo: un punto de cada cuatro
	jp raya_abajo_derecha		;90db   ; hacia abajo y a la derecha: un punto de cada cuatro
rayas_de_fuga:		; las rayas que salen del horizonte, a un lado y al otro
	ld bc,(0d6f1h)		;90de   ; el punto del horizonte, X
	ld de,(0d6f3h)		;90e2   ; el punto del horizonte, Y
	ld (0d65bh),bc		;90e6   ; cuenta o punto de trabajo, X
	ld (0d65dh),de		;90ea   ; punto de trabajo, Y
	ld a,(0c105h)		;90ee   ; el alabeo del jugador
	ld (0d65fh),a		;90f1   ; signo o angulo de trabajo
	push hl			;90f4
	ld a,(0d6fah)		;90f5   ; a que distancia del centro cae la primera raya del suelo
	ld (0d662h),a		;90f8   ; la separacion entre las rayas del suelo
	srl a		;90fb   ; entre 2
	ld (0d663h),a		;90fd   ; la mitad de esa separacion
raya_de_fuga_a_la_derecha:
	call paso_entre_rayas		;9100   ; cuanto hay que moverse por el horizonte hasta la raya siguiente
	ld hl,(0d65bh)		;9103   ; cuenta o punto de trabajo, X
	add hl,bc			;9106
	ld (0d65bh),hl		;9107   ; cuenta o punto de trabajo, X
	ld b,h			;910a
	ld c,l			;910b
	ld hl,(0d65dh)		;910c   ; punto de trabajo, Y
	add hl,de			;910f
	ld (0d65dh),hl		;9110   ; punto de trabajo, Y
	ex de,hl			;9113
	ld a,b			;9114
	or a			;9115   ; ya se ha salido
	jr nz,las_de_la_izquierda		;9116
	ld a,d			;9118
	or a			;9119
	jr nz,las_de_la_izquierda		;911a
	ld a,e			;911c
	cp 07ch		;911d   ; cae en el panel
	jr nc,las_de_la_izquierda		;911f
	ld a,(0d65fh)		;9121   ; signo o angulo de trabajo
	ld hl,(0d662h)		;9124   ; la separacion entre las rayas del suelo
	add a,h			;9127   ; cada una, mas abierta
	ld (0d65fh),a		;9128   ; signo o angulo de trabajo
	ld hl,0d42bh		;912b   ; la tabla del seno, 256 entradas
	and 07fh		;912e
	add a,a			;9130   ; por 2
	push de			;9131
	ld e,a			;9132
	ld d,000h		;9133
	add hl,de			;9135
	ld l,(hl)			;9136
	pop de			;9137
	ld a,(0d65fh)		;9138   ; signo o angulo de trabajo
	call raya_de_fuga		;913b   ; traza una raya de fuga, del horizonte hacia abajo
	pop hl			;913e
	push hl			;913f
	ld a,(0d6fbh)		;9140   ; la separacion entre rayas, segun la altitud
	ld (0d662h),a		;9143   ; la separacion entre las rayas del suelo
	srl a		;9146   ; entre 2
	ld (0d663h),a		;9148   ; la mitad de esa separacion
	jp raya_de_fuga_a_la_derecha		;914b
las_de_la_izquierda:
	ld hl,(0d6f1h)		;914e   ; el punto del horizonte, X
	ld (0d65bh),hl		;9151   ; cuenta o punto de trabajo, X
	ld hl,(0d6f3h)		;9154   ; el punto del horizonte, Y
	ld (0d65dh),hl		;9157   ; punto de trabajo, Y
	ld a,(0c105h)		;915a   ; el alabeo del jugador
	ld (0d65fh),a		;915d   ; signo o angulo de trabajo
	pop hl			;9160
	push hl			;9161
	ld a,(0d6fbh)		;9162   ; la separacion entre rayas, segun la altitud
	ld bc,(0d6fah)		;9165   ; a que distancia del centro cae la primera raya del suelo
	sub c			;9169
	ld (0d662h),a		;916a   ; la separacion entre las rayas del suelo
	srl a		;916d   ; entre 2
	ld (0d663h),a		;916f   ; la mitad de esa separacion
raya_de_fuga_a_la_izquierda:
	call paso_entre_rayas		;9172   ; cuanto hay que moverse por el horizonte hasta la raya siguiente
	ld hl,(0d65bh)		;9175   ; cuenta o punto de trabajo, X
	or a			;9178   ; sin acarreo, para restar
	sbc hl,bc		;9179
	ld (0d65bh),hl		;917b   ; cuenta o punto de trabajo, X
	ld b,h			;917e
	ld c,l			;917f
	ld hl,(0d65dh)		;9180   ; punto de trabajo, Y
	or a			;9183   ; sin acarreo, para restar
	sbc hl,de		;9184
	ld (0d65dh),hl		;9186   ; punto de trabajo, Y
	ex de,hl			;9189
	ld a,b			;918a
	or d			;918b
	or a			;918c
	jr nz,rayas_de_fuga_hechas		;918d
	ld a,e			;918f
	cp 07ch		;9190   ; cae en el panel
	jr nc,rayas_de_fuga_hechas		;9192
	ld a,(0d65fh)		;9194   ; signo o angulo de trabajo
	ld hl,(0d662h)		;9197   ; la separacion entre las rayas del suelo
	sub h			;919a   ; cada una, mas abierta
	ld (0d65fh),a		;919b   ; signo o angulo de trabajo
	ld hl,0d42bh		;919e   ; la tabla del seno, 256 entradas
	push de			;91a1
	and 07fh		;91a2
	add a,a			;91a4   ; por 2
	ld e,a			;91a5
	ld d,000h		;91a6
	add hl,de			;91a8
	ld l,(hl)			;91a9
	pop de			;91aa
	ld a,(0d65fh)		;91ab   ; signo o angulo de trabajo
	call raya_de_fuga		;91ae   ; traza una raya de fuga, del horizonte hacia abajo
	pop hl			;91b1
	push hl			;91b2
	ld a,(0d6fbh)		;91b3   ; la separacion entre rayas, segun la altitud
	ld (0d662h),a		;91b6   ; la separacion entre las rayas del suelo
	srl a		;91b9   ; entre 2
	ld (0d663h),a		;91bb   ; la mitad de esa separacion
	jp raya_de_fuga_a_la_izquierda		;91be
rayas_de_fuga_hechas:
	pop hl			;91c1
	ret			;91c2
paso_entre_rayas:		; cuanto hay que moverse por el horizonte hasta la raya siguiente
	ld e,l			;91c3
	ld bc,(0d662h)		;91c4   ; la separacion entre las rayas del suelo
	call multiplica_8		;91c8   ; multiplica E por C; resultado en HL
	ld l,h			;91cb
	ld h,000h		;91cc
	ld a,(0c105h)		;91ce   ; el alabeo del jugador
	bit 7,a		;91d1   ; en que cuarto esta el alabeo
	jr nz,paso_5		;91d3
	bit 6,a		;91d5   ; en que octavo
	jr nz,paso_3		;91d7
	bit 5,a		;91d9   ; y en que mitad
	jr nz,paso_2		;91db
	call cambia_de_signo_hl		;91dd   ; cambia de signo HL
	ex de,hl			;91e0
	jp paso_9		;91e1
paso_2:
	call cambia_de_signo_hl		;91e4   ; cambia de signo HL
	ld b,h			;91e7
	ld c,l			;91e8
	jp paso_9		;91e9
paso_3:
	bit 5,a		;91ec
	jr nz,paso_4		;91ee
	ld b,h			;91f0
	ld c,l			;91f1
	jp paso_9		;91f2
paso_4:
	call cambia_de_signo_hl		;91f5   ; cambia de signo HL
	ex de,hl			;91f8
	jp paso_9		;91f9
paso_5:
	bit 6,a		;91fc
	jr nz,paso_7		;91fe
	bit 5,a		;9200
	jr nz,paso_6		;9202   ; en el otro lado
	ex de,hl			;9204   ; los dos ejes, cambiados
	jp paso_9		;9205
paso_6:
	ld b,h			;9208
	ld c,l			;9209
	jp paso_9		;920a
paso_7:
	bit 5,a		;920d
	jr nz,paso_8		;920f
	call cambia_de_signo_hl		;9211   ; cambia de signo HL
	ld b,h			;9214
	ld c,l			;9215
	jp paso_9		;9216
paso_8:
	ex de,hl			;9219
paso_9:
	add a,020h		;921a   ; lo mismo, en el otro eje
	ld hl,(0d662h)		;921c   ; la separacion entre las rayas del suelo
	ld h,000h		;921f
	bit 7,a		;9221
	jr nz,paso_11		;9223
	bit 6,a		;9225
	jr nz,paso_10		;9227
	call cambia_de_signo_hl		;9229   ; cambia de signo HL
	ld b,h			;922c
	ld c,l			;922d
	ret			;922e
paso_10:
	call cambia_de_signo_hl		;922f   ; cambia de signo HL
	ex de,hl			;9232
	ret			;9233
paso_11:
	bit 6,a		;9234
	jr nz,paso_12		;9236
	ld b,h			;9238
	ld c,l			;9239
	ret			;923a
paso_12:
	ex de,hl			;923b
	ret			;923c
pone_un_tornillo:		; pone un tornillo del panel en la columna H, fila L
	ld d,l			;923d
	ld a,h			;923e
	add a,a			;923f   ; por 8
	add a,a			;9240
	add a,a			;9241
	ld e,a			;9242
	ld c,001h		;9243
	ld iy,0938ah		;9245   ; tornillo
	jp escribe_con_las_del_panel		;9249   ; escribe C letras de (IY) con las del panel
municion_en_el_visor:		; escribe ARM y lo que queda del arma elegida
	ld hl,0b44eh		;924c
	ld de,0e520h		;924f   ; en la pantalla de RAM, fila 12
	ld bc,00010h		;9252
	ldir		;9255   ; 16 bytes
	ld a,(0d6a2h)		;9257   ; el arma elegida: 0, canon; 1, misiles
	or a			;925a   ; los misiles
	jr nz,misiles_en_el_visor		;925b
	ld hl,(0d69eh)		;925d   ; las balas que quedan
	call tres_cifras		;9260   ; pasa HL a tres cifras en texto
	ld hl,(0d806h)		;9263   ; las cifras del numero, desde las centenas
	ld h,000h		;9266
	add hl,hl			;9268   ; por ocho: la cifra de las centenas
	add hl,hl			;9269   ; por ocho: la de las decenas
	add hl,hl			;926a   ; por ocho: la de las unidades
	ld bc,0b24eh		;926b
	add hl,bc			;926e
	ld bc,00008h		;926f
	ld de,0e538h		;9272
	ldir		;9275   ; 8 bytes
	ld hl,(0d807h)		;9277   ; las cifras del numero, desde las decenas
	ld h,000h		;927a
	add hl,hl			;927c   ; por 8
	add hl,hl			;927d
	add hl,hl			;927e
	ld bc,0b24eh		;927f
	add hl,bc			;9282
	ld bc,00008h		;9283
	ld de,0e540h		;9286
	ldir		;9289   ; 8 bytes
	ld hl,(0d808h)		;928b   ; las cifras del numero: las unidades
	ld h,000h		;928e
	add hl,hl			;9290   ; por 8
	add hl,hl			;9291
	add hl,hl			;9292
	ld bc,0b24eh		;9293
	add hl,bc			;9296
	ld bc,00008h		;9297
	ld de,0e548h		;929a
	ldir		;929d   ; 8 bytes
	ret			;929f
misiles_en_el_visor:
	ld hl,(00004h)		;92a0   ; las letras de la BIOS
	ld bc,00268h		;92a3   ; la M, de las letras del MSX
	add hl,bc			;92a6
	ld bc,00008h		;92a7
	ld de,0e538h		;92aa
	ldir		;92ad   ; 8 bytes
	ld a,(0d6a0h)		;92af   ; los misiles que quedan
	sla a		;92b2   ; por ocho
	sla a		;92b4
	sla a		;92b6
	ld l,a			;92b8
	ld h,000h		;92b9
	ld de,0b3ceh		;92bb
	add hl,de			;92be
	ld de,0e540h		;92bf
	ld bc,00008h		;92c2
	ldir		;92c5   ; 8 bytes
	ret			;92c7
solo_se_ve_el_suelo:		; sin horizonte y bajando: todo azul claro
	ld a,(0c106h)		;92c8   ; el cabeceo del jugador
	bit 7,a		;92cb   ; subiendo, todo es cielo: se queda como esta
	ret z			;92cd
	ld hl,02000h		;92ce
	call lee_de_la_vram		;92d1   ; lee un byte de la VRAM
	cp 0f4h		;92d4   ; solo si era azul
	ret nz			;92d6
	ld a,0f5h		;92d7   ; azul claro
	ld c,020h		;92d9   ; 32 unidades por punto
	ld d,010h		;92db
	call rellena_un_rectangulo		;92dd   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	jp franja_del_borde		;92e0   ; cuatro lineas que separan el cielo del panel
trama_del_panel:		; llena el panel de trama
	ld de,01058h		;92e3
	ld b,0ech		;92e6   ; 236 caracteres
trama_del_panel_2:
	ld c,001h		;92e8
	ld iy,09379h		;92ea
	call escribe_con_las_del_panel		;92ee   ; escribe C letras de (IY) con las del panel
	djnz trama_del_panel_2		;92f1
	ret			;92f3
cabeceo_visible:		; el cabeceo, con un poco mas cuanto mas alto se vuela
	ld hl,00000h		;92f4
	ld de,(0c10fh)		;92f7   ; la altitud del jugador
	ld bc,000fah		;92fb   ; un paso por cada 250 de altitud
	call divide		;92fe   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld a,(0c106h)		;9301   ; el cabeceo del jugador
	add a,e			;9304
	ld c,a			;9305
	add a,040h		;9306
	bit 7,a		;9308   ; no pasa de la vertical
	ld a,c			;930a
	jp z,apunta_el_cabeceo		;930b
	ld a,03fh		;930e   ; tope
apunta_el_cabeceo:
	ld (0d63ch),a		;9310   ; el cabeceo con el que se dibuja el suelo
	ret			;9313
blanco_lejos:
	ld a,(0d6d0h)		;9314   ; lo que abarca el radar, byte alto
	or a			;9317   ; hacia abajo alcanza menos
	jp z,blanco_sin_datos		;9318
	ld a,050h		;931b   ; hacia arriba, hasta 20.480
	cp d			;931d
	jp nc,escribe_los_datos		;931e
blanco_sin_datos:
	ld iy,0b2deh		;9321
	ld c,003h		;9325   ; tres espacios: no se sabe
	ld de,010b8h		;9327
	call escribe_con_las_del_panel		;932a   ; escribe C letras de (IY) con las del panel
	ld c,003h		;932d
	ld de,010e0h		;932f
	call escribe_con_las_del_panel		;9332   ; escribe C letras de (IY) con las del panel
	ld iy,0b2deh		;9335
	ld c,002h		;9339   ; dos espacios
	ld de,011b8h		;933b
	call escribe_con_las_del_panel		;933e   ; escribe C letras de (IY) con las del panel
	ld c,004h		;9341   ; cuatro espacios
	ld de,011d8h		;9343
	call escribe_con_las_del_panel		;9346   ; escribe C letras de (IY) con las del panel
	call elige_otro_blanco		;9349   ; pasa al enemigo siguiente
	ret			;934c
dibuja_un_piloto:		; dibuja el marco de un piloto
	ld hl,0ba4bh		;934d
	ld bc,00018h		;9350
	push de			;9353
	call copia_a_la_vram		;9354   ; copia a la VRAM sin que moleste la interrupcion
	pop de			;9357
	inc d			;9358
	ld hl,0ba63h		;9359
	ld bc,00018h		;935c
	jp copia_a_la_vram		;935f   ; copia a la VRAM sin que moleste la interrupcion
llena_medio_sprite:		; dos tiras de ocho lineas: el cristal del piloto
	ld a,0ffh		;9362   ; todo encendido
	ld bc,00008h		;9364   ; ocho lineas: un caracter
	push hl			;9367
	call rellena_la_vram		;9368   ; rellena la VRAM sin que moleste la interrupcion
	pop hl			;936b
	ld de,00010h		;936c
	add hl,de			;936f
	ld a,0ffh		;9370
	ld bc,00008h		;9372   ; ocho lineas: un caracter
	jp rellena_la_vram		;9375   ; rellena la VRAM sin que moleste la interrupcion

; ----------------------------------------------------------------------
; DATOS marco_del_panel: Los caracteres 2Ch y 1Dh, alternados; solo se usa el
;   segundo byte
;   0x9378..0x9381  (9 bytes)
DATA_marco_del_panel:
	defb 01dh,02ch,01dh,02ch,01dh,02ch,01dh,02ch,01dh	; 9378  .,.,.,.,.

; ----------------------------------------------------------------------
; DATOS fila_del_panel: Nueve caracteres: 1Ch y 2Ch alternados
;   0x9381..0x938a  (9 bytes)
DATA_fila_del_panel:
	defb 01ch,02ch,01ch,02ch,01ch,02ch,01ch,02ch,01ch	; 9381  .,.,.,.,.

; ----------------------------------------------------------------------
; DATOS tornillo: El tornillo de las esquinas, caracter 2Bh
;   0x938a..0x938b  (1 bytes)
DATA_tornillo:
	defb 02bh	; 938a

; ----------------------------------------------------------------------
; DATOS letras_del_blanco: R, I, A y S: distancia, rumbo, altitud y velocidad
;   del blanco
;   0x938b..0x938f  (4 bytes)
DATA_letras_del_blanco:
	defb 052h,049h,041h,053h	; 938b

; ----------------------------------------------------------------------
; DATOS punto_de_la_esfera: Tres bytes: una cruz minima, el enemigo en la
;   esfera
;   0x938f..0x9392  (3 bytes)
DATA_punto_de_la_esfera:
	defb 040h,0e0h,040h	; 938f

; ----------------------------------------------------------------------
; DATOS misil_izquierda: Cuatro lineas de la mitad izquierda del misil
;   0x9392..0x9396  (4 bytes)
DATA_misil_izquierda:
	defb 001h,003h,003h,001h	; 9392

; ----------------------------------------------------------------------
; DATOS misil_derecha: Y cuatro de la derecha
;   0x9396..0x939a  (4 bytes)
DATA_misil_derecha:
	defb 080h,0c0h,0c0h,080h	; 9396

; ----------------------------------------------------------------------
; DATOS sin_uso_1: Cuatro bytes que no lee nadie
;   0x939a..0x939e  (4 bytes)
DATA_sin_uso_1:
	defb 03ch,042h,03ah,03bh	; 939a

; ======================================================================
; CODIGO 0x939e..0xb23c  (7838 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== COMO VUELA UN ENEMIGO =====
; ----------------------------------------------------------------------
avanza_el_enemigo:		; mueve a un enemigo segun su rumbo, su cabeceo y su velocidad
	ld hl,0d52bh		;939e   ; la tabla del coseno, 256 entradas
	ld e,(iy+000h)		;93a1   ; su rumbo
	ld d,000h		;93a4
	add hl,de			;93a6   ; el coseno de su rumbo
	push hl			;93a7
	ld e,(hl)			;93a8   ; la tabla del coseno, 256 entradas
	ld hl,0d52bh		;93a9   ; la tabla del coseno, 256 entradas
	ld c,(iy+004h)		;93ac   ; su cabeceo
	ld b,000h		;93af
	add hl,bc			;93b1   ; el coseno de su cabeceo
	ld c,(hl)			;93b2   ; la tabla del coseno, 256 entradas
	push bc			;93b3
	call multiplica_8		;93b4   ; multiplica E por C; resultado en HL
	ld c,(iy+001h)		;93b7   ; su velocidad, byte bajo
	ld b,(iy+002h)		;93ba   ; su velocidad, byte alto
	call multiplica_16		;93bd   ; multiplica HL por BC; resultado en BC:DE
	call entre_ocho		;93c0   ; divide BC entre ocho
	srl a		;93c3   ; entre 2
	ld (iy+008h),a		;93c5   ; lo que avanza en X
	pop bc			;93c8
	pop hl			;93c9
	dec h			;93ca   ; del coseno al seno
	ld e,(hl)			;93cb
	call multiplica_8		;93cc   ; multiplica E por C; resultado en HL
	ld c,(iy+001h)		;93cf   ; su velocidad, byte bajo
	ld b,(iy+002h)		;93d2   ; su velocidad, byte alto
	call multiplica_16		;93d5   ; multiplica HL por BC; resultado en BC:DE
	call entre_ocho		;93d8   ; divide BC entre ocho
	srl a		;93db   ; entre 2
	ld (iy+00ch),a		;93dd   ; lo que avanza en Y
	ld hl,0d42bh		;93e0   ; la tabla del seno, 256 entradas
	ld c,(iy+004h)		;93e3   ; su cabeceo
	ld b,000h		;93e6
	add hl,bc			;93e8   ; el seno de su cabeceo
	ld b,(hl)			;93e9   ; la tabla del seno, 256 entradas
	ld c,000h		;93ea
	ld l,(iy+001h)		;93ec   ; su velocidad, byte bajo
	ld h,(iy+002h)		;93ef   ; su velocidad, byte alto
	call multiplica_16		;93f2   ; multiplica HL por BC; resultado en BC:DE
	call entre_ocho		;93f5   ; divide BC entre ocho
	ld (iy+00fh),a		;93f8   ; lo que sube o baja
	ld l,(iy+005h)		;93fb   ; su X, byte bajo
	ld h,(iy+006h)		;93fe   ; su X, byte medio
	ld e,(iy+008h)		;9401   ; lo que avanza en X
	ld d,000h		;9404
	ld a,(iy+000h)		;9406   ; su rumbo
	cp 0c0h		;9409   ; hacia que lado vuela en X
	jr nc,avanza_en_x		;940b
	cp 03fh		;940d   ; en el otro cuarto
	jr c,avanza_en_x		;940f
	sbc hl,de		;9411
	jr nc,avanza_en_y		;9413
	dec (iy+007h)		;9415   ; su X, byte alto
	jr avanza_en_y		;9418
avanza_en_x:
	add hl,de			;941a
	jr nc,avanza_en_y		;941b
	inc (iy+007h)		;941d   ; su X, byte alto
avanza_en_y:
	ld (iy+005h),l		;9420   ; su X, byte bajo
	ld (iy+006h),h		;9423   ; su X, byte medio
	ld l,(iy+009h)		;9426   ; su Y, byte bajo
	ld h,(iy+00ah)		;9429   ; su Y, byte medio
	ld e,(iy+00ch)		;942c   ; lo que avanza en Y
	ld d,000h		;942f
	ld a,(iy+000h)		;9431   ; su rumbo
	cp 080h		;9434   ; hacia que lado vuela en Y
	jr c,avanza_en_y_2		;9436
	sbc hl,de		;9438
	jr nc,cambia_la_altitud		;943a
	dec (iy+00bh)		;943c   ; su Y, byte alto
	jr cambia_la_altitud		;943f
avanza_en_y_2:
	add hl,de			;9441
	jr nc,cambia_la_altitud		;9442
	inc (iy+00bh)		;9444   ; su Y, byte alto
cambia_la_altitud:
	ld (iy+009h),l		;9447   ; su Y, byte bajo
	ld (iy+00ah),h		;944a   ; su Y, byte medio
	ld l,(iy+00dh)		;944d   ; su altitud, byte bajo
	ld h,(iy+00eh)		;9450   ; su altitud, byte alto
	ld e,(iy+00fh)		;9453   ; lo que sube o baja
	ld d,000h		;9456
	ld a,(iy+004h)		;9458   ; su cabeceo
	cp 080h		;945b   ; sube o baja
	jr c,sube_el_enemigo		;945d
	sbc hl,de		;945f
	jp c,enemigo_al_suelo		;9461   ; un enemigo toca el suelo: se para y arde
	jr altitud_apuntada		;9464
sube_el_enemigo:
	add hl,de			;9466
	push hl			;9467
	ld e,(iy+010h)		;9468   ; su altitud maxima, byte bajo
	ld d,(iy+011h)		;946b   ; su altitud maxima, byte alto
	sbc hl,de		;946e
	pop hl			;9470
	jr c,altitud_apuntada		;9471
	ex de,hl			;9473
altitud_apuntada:
	ld (iy+00dh),l		;9474   ; su altitud, byte bajo
	ld (iy+00eh),h		;9477   ; su altitud, byte alto
	ret			;947a
donde_se_ve:		; donde esta respecto al jugador, y en que punto de la pantalla
	ld l,(iy+005h)		;947b   ; su X, byte bajo
	ld h,(iy+006h)		;947e   ; su X, byte medio
	ld de,(0c107h)		;9481   ; la X del jugador
	ld a,000h		;9485   ; a cero
	ld (0d65fh),a		;9487   ; signo o angulo de trabajo
	or a			;948a   ; sin acarreo, para restar
	sbc hl,de		;948b
	ld (iy+016h),l		;948d   ; la distancia en X, byte bajo
	ld (iy+017h),h		;9490   ; la distancia en X, byte alto
	ld l,(iy+009h)		;9493   ; su Y, byte bajo
	ld h,(iy+00ah)		;9496   ; su Y, byte medio
	ld de,(0c10bh)		;9499   ; la Y del jugador
	or a			;949d   ; sin acarreo, para restar
	sbc hl,de		;949e
	ld (iy+018h),l		;94a0   ; la distancia en Y, byte bajo
	ld (iy+019h),h		;94a3   ; la distancia en Y, byte alto
	ld l,(iy+00dh)		;94a6   ; su altitud, byte bajo
	ld h,(iy+00eh)		;94a9   ; su altitud, byte alto
	ld de,(0c10fh)		;94ac   ; la altitud del jugador
	or a			;94b0   ; sin acarreo, para restar
	sbc hl,de		;94b1
	ld (iy+01ah),l		;94b3   ; la diferencia de altitud, byte bajo
	ld (iy+01bh),h		;94b6   ; la diferencia de altitud, byte alto
	ld l,(iy+016h)		;94b9   ; la distancia en X, byte bajo
	ld h,(iy+017h)		;94bc   ; la distancia en X, byte alto
	ld a,000h		;94bf
	ld d,h			;94c1
	ld e,l			;94c2
	ld bc,08000h		;94c3   ; negativo
	sbc hl,bc		;94c6
	jr c,distancia_en_y		;94c8
	call cambia_de_signo_de		;94ca   ; cambia de signo DE
	ld (iy+016h),e		;94cd   ; la distancia en X, byte bajo
	ld (iy+017h),d		;94d0   ; la distancia en X, byte alto
	ld a,080h		;94d3   ; empieza en 128
	ld (0d65fh),a		;94d5   ; signo o angulo de trabajo
distancia_en_y:
	ld l,(iy+018h)		;94d8   ; la distancia en Y, byte bajo
	ld h,(iy+019h)		;94db   ; la distancia en Y, byte alto
	push hl			;94de
	ld bc,08000h		;94df   ; negativo
	sbc hl,bc		;94e2
	jr c,distancia_en_y_2		;94e4
	pop hl			;94e6
	call cambia_de_signo_hl		;94e7   ; cambia de signo HL
	add a,0c0h		;94ea   ; otro cuarto de vuelta
	ld (iy+018h),l		;94ec   ; la distancia en Y, byte bajo
	ld (iy+019h),h		;94ef   ; la distancia en Y, byte alto
	push hl			;94f2
distancia_en_y_2:
	pop hl			;94f3
	push af			;94f4
	add a,a			;94f5   ; por 2
	jr z,que_lado_es_mayor		;94f6
	ex de,hl			;94f8
que_lado_es_mayor:
	pop af			;94f9
	push hl			;94fa
	push de			;94fb
	or a			;94fc   ; sin acarreo, para restar
	sbc hl,de		;94fd
	pop de			;94ff
	pop hl			;9500
	jr c,angulo_2		;9501
	call angulo_desde_90		;9503   ; el arcotangente, restado de 90 grados
	jr direccion_del_enemigo		;9506
angulo_2:
	call angulo		;9508   ; el arcotangente
direccion_del_enemigo:
	ld b,a			;950b
	ld a,(0d65fh)		;950c   ; signo o angulo de trabajo
	or a			;950f
	ld a,b			;9510
	jr z,direccion_apuntada		;9511
	neg		;9513   ; al otro lado
direccion_apuntada:
	ld (iy+01ch),a		;9515   ; en que direccion esta
	add a,a			;9518   ; por 2
	cp 040h		;9519   ; mejor con el seno o con el coseno
	jr c,con_el_coseno		;951b
	cp 0c0h		;951d
	jr nc,con_el_coseno		;951f
	ld hl,0d42bh		;9521   ; la tabla del seno, 256 entradas
	ld c,(iy+018h)		;9524   ; la distancia en Y, byte bajo
	ld b,(iy+019h)		;9527   ; la distancia en Y, byte alto
	jr distancia_al_enemigo		;952a
con_el_coseno:
	ld hl,0d52bh		;952c   ; la tabla del coseno, 256 entradas
	ld c,(iy+016h)		;952f   ; la distancia en X, byte bajo
	ld b,(iy+017h)		;9532   ; la distancia en X, byte alto
distancia_al_enemigo:
	push bc			;9535
	ld e,(iy+01ch)		;9536   ; en que direccion esta
	ld d,000h		;9539
	add hl,de			;953b
	ld c,(hl)			;953c
	ld b,000h		;953d
	ld hl,00001h		;953f   ; 65.536 entre el coseno
	ld de,00000h		;9542
	call divide		;9545   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ex de,hl			;9548
	pop bc			;9549
	call multiplica_16		;954a   ; multiplica HL por BC; resultado en BC:DE
	ld h,c			;954d
	ld l,d			;954e
	push hl			;954f
	ld a,000h		;9550
	ld l,(iy+01ah)		;9552   ; la diferencia de altitud, byte bajo
	ld h,(iy+01bh)		;9555   ; la diferencia de altitud, byte alto
	bit 7,h		;9558
	jr z,altura_del_enemigo		;955a
	call cambia_de_signo_hl		;955c   ; cambia de signo HL
	ld (iy+01ah),l		;955f   ; la diferencia de altitud, byte bajo
	ld (iy+01bh),h		;9562   ; la diferencia de altitud, byte alto
	ld a,0c0h		;9565   ; por debajo del jugador
altura_del_enemigo:
	pop de			;9567
	ld (iy+01fh),e		;9568   ; a que distancia esta, byte bajo
	ld (iy+020h),d		;956b   ; a que distancia esta, byte alto
	or a			;956e
	jr z,altura_del_enemigo_2		;956f
	ex de,hl			;9571
altura_del_enemigo_2:
	push de			;9572
	push hl			;9573
	or a			;9574   ; sin acarreo, para restar
	sbc hl,de		;9575
	pop hl			;9577
	pop de			;9578
	jr nc,altura_del_enemigo_3		;9579
	call angulo		;957b   ; el arcotangente
	jr cabe_en_la_pantalla		;957e
altura_del_enemigo_3:
	call angulo_desde_90		;9580   ; el arcotangente, restado de 90 grados
cabe_en_la_pantalla:
	ld (iy+01dh),a		;9583   ; a que altura sobre el horizonte esta
	ld a,(iy+020h)		;9586   ; a que distancia esta, byte alto
	cp 050h		;9589   ; demasiado lejos
	ld ix,00001h		;958b   ; el motivo numero 1, que luego no mira nadie
	jp nc,no_se_ve		;958f
	ld a,(iy+01ch)		;9592   ; en que direccion esta
	ld b,a			;9595
	ld a,(0c102h)		;9596   ; el rumbo del jugador, en vueltas de 256
	sub b			;9599
	add a,040h		;959a
	bit 7,a		;959c   ; esta detras
	ld a,(iy+01dh)		;959e   ; a que altura sobre el horizonte esta
	ld b,a			;95a1
	ld a,(0c106h)		;95a2   ; el cabeceo del jugador
	jr nz,va_boca_abajo		;95a5
	sub b			;95a7
	jr va_boca_abajo_2		;95a8
va_boca_abajo:
	add a,b			;95aa
va_boca_abajo_2:
	cp 041h		;95ab   ; el jugador va derecho
	jr c,angulo_en_la_pantalla		;95ad
	cp 0bfh		;95af   ; el jugador va derecho
	jr nc,angulo_en_la_pantalla		;95b1
	add a,080h		;95b3
	neg		;95b5   ; cambia de signo
	ld b,a			;95b7
	ld a,(iy+01ch)		;95b8   ; en que direccion esta
	add a,080h		;95bb
	neg		;95bd   ; cambia de signo
	ld (iy+01ch),a		;95bf   ; en que direccion esta
	ld a,b			;95c2
angulo_en_la_pantalla:
	ld (iy+022h),a		;95c3   ; cuanto se aparta del centro, en altura
	ld c,(iy+01ch)		;95c6   ; en que direccion esta
	ld a,(0c102h)		;95c9   ; el rumbo del jugador, en vueltas de 256
	sub c			;95cc
	ld (iy+021h),a		;95cd   ; cuanto se aparta del centro, a los lados
	bit 7,a		;95d0
	ld bc,(0d6eah)		;95d2   ; el coseno del alabeo
	jr z,a_la_derecha		;95d6
	neg		;95d8   ; cambia de signo
	ld e,a			;95da
	sla e		;95db
	ld ix,00002h		;95dd   ; el motivo 2: se sale por un lado
	jp c,no_se_ve		;95e1
	call multiplica_8		;95e4   ; multiplica E por C; resultado en HL
	ld c,h			;95e7
	jr gira_con_el_alabeo		;95e8
a_la_derecha:
	ld e,a			;95ea
	sla e		;95eb
	ld ix,00003h		;95ed   ; el motivo 3: por el otro
	jp c,no_se_ve		;95f1
	call multiplica_8		;95f4   ; multiplica E por C; resultado en HL
	ld a,h			;95f7
	call cambia_de_signo_ab		;95f8
gira_con_el_alabeo:
	ld a,(0c105h)		;95fb   ; el alabeo del jugador
	add a,040h		;95fe
	bit 7,a		;9600
	jr z,gira_con_el_alabeo_2		;9602
	call cambia_de_signo_bc		;9604   ; cambia de signo BC
gira_con_el_alabeo_2:
	push bc			;9607
	ld (0d65dh),de		;9608   ; punto de trabajo, Y
	ld (0d65bh),bc		;960c   ; cuenta o punto de trabajo, X
	ld bc,(0d6ebh)		;9610   ; el seno del alabeo
	ld a,(iy+022h)		;9614   ; cuanto se aparta del centro, en altura
	bit 7,a		;9617
	jr z,gira_con_el_alabeo_3		;9619
	neg		;961b   ; cambia de signo
	ld e,a			;961d
	sla e		;961e
	call multiplica_8		;9620   ; multiplica E por C; resultado en HL
	ld a,h			;9623
	call cambia_de_signo_ab		;9624
	jr gira_con_el_alabeo_4		;9627
gira_con_el_alabeo_3:
	ld e,a			;9629
	sla e		;962a
	call multiplica_8		;962c   ; multiplica E por C; resultado en HL
	ld c,h			;962f
gira_con_el_alabeo_4:
	ld a,(0c105h)		;9630   ; el alabeo del jugador
	bit 7,a		;9633
	jr nz,columna_del_enemigo		;9635
	call cambia_de_signo_bc		;9637   ; cambia de signo BC
columna_del_enemigo:
	pop hl			;963a
	add hl,bc			;963b
	ld de,00078h		;963c   ; la columna del centro
	add hl,de			;963f
	ld a,h			;9640
	or a			;9641
	ld ix,00004h		;9642   ; el motivo 4: la columna no cabe
	jp nz,no_se_ve		;9646
	push hl			;9649
	ld de,(0d6ebh)		;964a   ; el seno del alabeo
	ld a,(iy+021h)		;964e   ; cuanto se aparta del centro, a los lados
	bit 7,a		;9651
	jr z,linea_2		;9653
	neg		;9655   ; cambia de signo
	ld c,a			;9657
	sla c		;9658   ; por 2
	call multiplica_8		;965a   ; multiplica E por C; resultado en HL
	ld a,h			;965d
	call cambia_de_signo_ab		;965e
	jr linea_3		;9661
linea_2:
	ld c,a			;9663
	sla c		;9664   ; por 2
	call multiplica_8		;9666   ; multiplica E por C; resultado en HL
	ld c,h			;9669
linea_3:
	ld a,(0c105h)		;966a   ; el alabeo del jugador
	bit 7,a		;966d
	jr nz,linea_4		;966f
	call cambia_de_signo_bc		;9671   ; cambia de signo BC
linea_4:
	push bc			;9674
	ld de,(0d6eah)		;9675   ; el coseno del alabeo
	ld a,(iy+022h)		;9679   ; cuanto se aparta del centro, en altura
	bit 7,a		;967c
	jr z,linea_5		;967e
	neg		;9680   ; cambia de signo
	ld c,a			;9682
	sla c		;9683   ; por 2
	call multiplica_8		;9685   ; multiplica E por C; resultado en HL
	ld a,h			;9688
	call cambia_de_signo_ab		;9689
	jr linea_6		;968c
linea_5:
	ld c,a			;968e
	sla c		;968f   ; por 2
	call multiplica_8		;9691   ; multiplica E por C; resultado en HL
	ld c,h			;9694
linea_6:
	ld a,(0c105h)		;9695   ; el alabeo del jugador
	add a,040h		;9698
	bit 7,a		;969a
	jr z,linea_del_enemigo		;969c
	call cambia_de_signo_bc		;969e   ; cambia de signo BC
linea_del_enemigo:
	pop hl			;96a1
	add hl,bc			;96a2
	ld de,0003ch		;96a3   ; la linea del centro
	add hl,de			;96a6
	push hl			;96a7
	ld de,0007bh		;96a8   ; cae en el panel
	or a			;96ab   ; sin acarreo, para restar
	sbc hl,de		;96ac
	pop de			;96ae
	pop bc			;96af
	ld ix,00005h		;96b0   ; el motivo 5
	jp nc,no_se_ve		;96b4
	ld d,c			;96b7
	ld bc,0d3abh		;96b8   ; la mira: linea
	ld l,(iy+023h)		;96bb   ; que sprite usa
	ld h,000h		;96be
	add hl,bc			;96c0
	ld (hl),e			;96c1
	inc hl			;96c2
	ld (hl),d			;96c3
	push hl			;96c4
	ld a,(0c105h)		;96c5   ; el alabeo del jugador
	neg		;96c8   ; cambia de signo
	add a,010h		;96ca
	ld c,(iy+023h)		;96cc   ; que sprite usa
	ld b,000h		;96cf
	ld hl,0d3aeh		;96d1   ; la mira: color
	add hl,bc			;96d4
	ld b,a			;96d5
	ld a,00fh		;96d6   ; en blanco viene de espaldas
	cp (hl)			;96d8   ; la mira: color
	ld a,(iy+003h)		;96d9   ; su alabeo: 12h y EEh, girando
	ld (iy+007h),000h		;96dc   ; su X, byte alto
	jr z,elige_la_postura		;96e0
	neg		;96e2   ; cambia de signo
	ld (iy+007h),0ffh		;96e4   ; su X, byte alto
elige_la_postura:
	ld hl,00000h		;96e8
	add a,b			;96eb
elige_la_postura_2:
	sub 020h		;96ec   ; ocho inclinaciones, de 32 en 32
	jr c,de_frente_o_de_perfil		;96ee
	inc l			;96f0
	jp elige_la_postura_2		;96f1
de_frente_o_de_perfil:
	ld a,(0c106h)		;96f4   ; el cabeceo del jugador
	ld e,(iy+01dh)		;96f7   ; a que altura sobre el horizonte esta
	sub e			;96fa
	cp 008h		;96fb   ; mas o menos a la misma altura
	jr c,dibuja_al_enemigo		;96fd
	cp 080h		;96ff   ; ¿negativo?
	jr c,esta_mas_bajo		;9701
	cp 0f9h		;9703
	jr nc,dibuja_al_enemigo		;9705
	ld a,(iy+007h)		;9707   ; su X, byte alto
	or a			;970a
	jr z,mas_alto_y_se_aleja		;970b
	jr otra_postura		;970d
esta_mas_bajo:
	ld a,(iy+007h)		;970f   ; su X, byte alto
	or a			;9712
	jr z,otra_postura		;9713
	jr otra_postura		;9715
otra_postura:
	ld bc,00010h		;9717
	add hl,bc			;971a
	jr dibuja_al_enemigo		;971b
mas_alto_y_se_aleja:
	ld bc,00008h		;971d
	add hl,bc			;9720
dibuja_al_enemigo:
	call postura_segun_la_distancia		;9721   ; elige el dibujo por la distancia y lo sube
	ld a,(iy+015h)		;9724   ; la cuenta de su explosion
	or a			;9727   ; esta ardiendo
	call nz,deshace_el_dibujo		;9728   ; le quita puntos al azar: se esta deshaciendo
	pop hl			;972b
	ret			;972c
no_se_ve:
	call quita_el_grande		;972d   ; quita el dibujo grande, si era de este
	ld hl,0d3abh		;9730   ; la mira: linea
	ld e,(iy+023h)		;9733   ; que sprite usa
	ld d,000h		;9736
	add hl,de			;9738
	ld a,0d1h		;9739   ; fuera de la pantalla
	ld (hl),a			;973b   ; la mira: linea
	ret			;973c
saca_un_enemigo:		; saca un enemigo nuevo, a lo lejos
	ld hl,00008h		;973d   ; aguanta ocho impactos
	ld (iy+003h),h		;9740   ; su alabeo: 12h y EEh, girando
	ld (iy+004h),h		;9743   ; su cabeceo
	ld (iy+015h),h		;9746   ; la cuenta de su explosion
	ld (iy+014h),l		;9749   ; los impactos que aguanta
	ld hl,(0c107h)		;974c   ; la X del jugador
	ld de,01400h		;974f   ; 5.120 mas alla
	add hl,de			;9752
	ld (iy+005h),l		;9753   ; su X, byte bajo
	ld (iy+006h),h		;9756   ; su X, byte medio
	call azar		;9759   ; un numero al azar
	ld c,a			;975c
	ld e,007h		;975d   ; altitud al azar, hasta 1.785
	call multiplica_8		;975f   ; multiplica E por C; resultado en HL
	ld (iy+00dh),l		;9762   ; su altitud, byte bajo
	ld (iy+00eh),h		;9765   ; su altitud, byte alto
	ld hl,(0c10bh)		;9768   ; la Y del jugador
	ld a,(iy+023h)		;976b   ; que sprite usa
	sub 01ch		;976e   ; cada uno, a un lado
	add a,a			;9770   ; por 4
	add a,a			;9771
	ld d,a			;9772
	add hl,de			;9773
	ld (iy+009h),l		;9774   ; su Y, byte bajo
	ld (iy+00ah),h		;9777   ; su Y, byte medio
	call azar		;977a   ; un numero al azar
	ld l,a			;977d
	ld h,001h		;977e   ; entre 256 y 511 de velocidad
	ld (iy+001h),l		;9780   ; su velocidad, byte bajo
	ld (iy+002h),h		;9783   ; su velocidad, byte alto
	ld a,080h		;9786   ; de frente al jugador
	ld (iy+000h),a		;9788   ; su rumbo
	ld a,(0d6f8h)		;978b   ; el nivel, menos uno
	add a,a			;978e   ; por 2
	ld e,a			;978f
	ld d,000h		;9790
	ld hl,0ba09h		;9792
	add hl,de			;9795   ; el que toca
	ld a,(hl)			;9796
	ld (iy+010h),a		;9797   ; su altitud maxima, byte bajo
	inc hl			;979a
	ld a,(hl)			;979b
	ld (iy+011h),a		;979c   ; su altitud maxima, byte alto
	ld hl,0ba1dh		;979f
	add hl,de			;97a2   ; el que toca
	ld a,(hl)			;97a3
	ld (iy+012h),a		;97a4   ; su velocidad maxima, byte bajo
	inc hl			;97a7
	ld a,(hl)			;97a8
	ld (iy+013h),a		;97a9   ; su velocidad maxima, byte alto
	ld e,(iy+023h)		;97ac   ; que sprite usa
	ld d,000h		;97af
	ld hl,0d3aeh		;97b1   ; la mira: color
	ld a,00eh		;97b4   ; en gris
	add hl,de			;97b6
	ld (hl),a			;97b7   ; la mira: color
	ld hl,(0c107h)		;97b8   ; la X del jugador
	ret			;97bb
enemigo_al_suelo:		; un enemigo toca el suelo: se para y arde
	ld (iy+015h),040h		;97bc   ; la cuenta de su explosion
	ld (iy+001h),000h		;97c0   ; su velocidad, byte bajo
	ld (iy+002h),000h		;97c4   ; su velocidad, byte alto
	ld (iy+00dh),000h		;97c8   ; su altitud, byte bajo
	ld (iy+00eh),000h		;97cc   ; su altitud, byte alto
	ld a,008h		;97d0   ; en rojo
	ld c,(iy+023h)		;97d2   ; que sprite usa
	ld b,000h		;97d5
	ld hl,0d3aeh		;97d7   ; la mira: color
	add hl,bc			;97da
	ld (hl),a			;97db   ; la mira: color
	ret			;97dc
enemigo_ardiendo:		; cuenta la explosion; al acabar sale otro, o se pasa de nivel
	ld a,(iy+015h)		;97dd   ; la cuenta de su explosion
	dec a			;97e0
	ld (iy+015h),a		;97e1   ; la cuenta de su explosion
	ret nz			;97e4
	ld a,(0d6feh)		;97e5   ; los aviones que faltan por derribar
	dec a			;97e8
	jr nz,sale_otro_enemigo		;97e9
	call suma_lo_que_sobra		;97eb   ; diez puntos por misil y uno por cada treinta balas
	ld a,(0d6f8h)		;97ee   ; el nivel, menos uno
	cp 009h		;97f1   ; en el nivel 10 se queda
	jp z,prepara_el_nivel		;97f3   ; prepara el nivel y empieza
	inc a			;97f6
	ld (0d6f8h),a		;97f7   ; el nivel, menos uno
	jp prepara_el_nivel		;97fa   ; prepara el nivel y empieza
sale_otro_enemigo:
	ld (0d6feh),a		;97fd   ; los aviones que faltan por derribar
	call saca_un_enemigo		;9800   ; saca un enemigo nuevo, a lo lejos
	ld hl,(0c107h)		;9803   ; la X del jugador
	ld de,05300h		;9806   ; 21.248 mas alla
	add hl,de			;9809
	ld (iy+005h),l		;980a   ; su X, byte bajo
	ld (iy+006h),h		;980d   ; su X, byte medio
	ret			;9810

; ----------------------------------------------------------------------
; ===== COMO PIENSA UN ENEMIGO =====
; ----------------------------------------------------------------------
piensa_el_enemigo:		; decide que hace, mas veces cuanto mas alto es el nivel
	call le_tiene_a_tiro		;9811   ; mira si el enemigo esta encima y apuntando
	call una_decision		;9814   ; una decision: arde, o maniobra
	ld a,(0d6f8h)		;9817   ; el nivel, menos uno
	cp 003h		;981a   ; desde el nivel 4, dos veces
	call nc,una_decision		;981c   ; una decision: arde, o maniobra
	ld a,(0d6f8h)		;981f   ; el nivel, menos uno
	cp 005h		;9822   ; desde el nivel 6, tres
	call nc,una_decision		;9824   ; una decision: arde, o maniobra
	ld a,(0d6f8h)		;9827   ; el nivel, menos uno
	cp 008h		;982a   ; desde el nivel 9
	ret c			;982c
	call azar		;982d   ; un numero al azar
	cp 040h		;9830   ; una cuarta, una vuelta de cada cuatro
	call c,una_decision		;9832   ; una decision: arde, o maniobra
	ret			;9835
una_decision:		; una decision: arde, o maniobra
	ld a,(iy+015h)		;9836   ; la cuenta de su explosion
	or a			;9839   ; esta ardiendo
	jp nz,enemigo_ardiendo		;983a   ; cuenta la explosion; al acabar sale otro, o se pasa de nivel
	jp maniobra_de_evasion		;983d   ; desde el nivel 4, a veces hace un quiebro
persigue_al_jugador:
	ld a,(iy+014h)		;9840   ; los impactos que aguanta
	cp 009h		;9843   ; por debajo de cero: tocado
	jr c,persigue_al_jugador_2		;9845
	ld hl,0d3aeh		;9847   ; la mira: color
	ld a,006h		;984a   ; en rojo
	ld d,000h		;984c
	ld e,(iy+023h)		;984e   ; que sprite usa
	add hl,de			;9851
	ld (hl),a			;9852   ; la mira: color
	ld a,(iy+004h)		;9853   ; su cabeceo
	cp 0c0h		;9856   ; ya cae en picado
	ret z			;9858
	dec a			;9859
	ld (iy+004h),a		;985a   ; su cabeceo
	ret			;985d
persigue_al_jugador_2:
	ld a,(0d6e3h)		;985e   ; la cuenta de vueltas
	bit 0,a		;9861   ; una vuelta de cada cuatro
	jr z,busca_el_rumbo		;9863
	bit 1,a		;9865
	jp z,busca_la_altura		;9867
busca_el_rumbo:
	ld a,(iy+01ch)		;986a   ; en que direccion esta
	add a,080h		;986d   ; el rumbo que lleva hasta el jugador
	ld c,(iy+000h)		;986f   ; su rumbo
	sub c			;9872
	or a			;9873
	jr nz,gira_hacia_el_jugador		;9874
	ld (iy+003h),000h		;9876   ; derecho
	ret			;987a
gira_hacia_el_jugador:
	bit 7,a		;987b
	jr z,gira_al_otro_lado		;987d
	dec c			;987f
	ld (iy+003h),012h		;9880   ; inclinado a un lado
	jr rumbo_nuevo		;9884
gira_al_otro_lado:
	inc c			;9886
	ld (iy+003h),0eeh		;9887   ; inclinado al otro
rumbo_nuevo:
	ld a,c			;988b
	ld (iy+000h),a		;988c   ; su rumbo
	ret			;988f
busca_la_altura:
	ld a,(iy+01dh)		;9890   ; a que altura sobre el horizonte esta
	neg		;9893   ; cambia de signo
	ld c,(iy+004h)		;9895   ; su cabeceo
	sub c			;9898
	or a			;9899
	jr z,y_la_velocidad		;989a
	bit 7,a		;989c
	jr z,levanta_el_morro		;989e
	dec c			;98a0
	jr cabeceo_nuevo		;98a1
levanta_el_morro:
	inc c			;98a3
cabeceo_nuevo:
	ld a,c			;98a4
	ld (iy+004h),a		;98a5   ; su cabeceo
y_la_velocidad:
	jp cambia_la_velocidad		;98a8   ; el enemigo ajusta su velocidad
le_tiene_a_tiro:		; mira si el enemigo esta encima y apuntando
	ld a,(iy+020h)		;98ab   ; a que distancia esta, byte alto
	cp 002h		;98ae   ; a menos de 512
	ret nc			;98b0
	ld a,(iy+01ch)		;98b1   ; en que direccion esta
	add a,080h		;98b4
	ld c,(iy+000h)		;98b6   ; su rumbo
	cp c			;98b9   ; justo hacia el jugador
	ret nz			;98ba
	ld a,(iy+01dh)		;98bb   ; a que altura sobre el horizonte esta
	neg		;98be   ; cambia de signo
	ld c,(iy+004h)		;98c0   ; su cabeceo
	sub c			;98c3
	inc a			;98c4
	cp 003h		;98c5   ; y a la misma altura
	ret nc			;98c7
	ld hl,0c112h		;98c8   ; los impactos que aguanta el jugador; con el bit 7, derribado
	dec (hl)			;98cb   ; los impactos que aguanta el jugador; con el bit 7, derribado
	ld a,002h		;98cc   ; el ruido de un impacto
	call suena		;98ce   ; hace sonar el efecto A, de 0 a 4
	jp 0c008h		;98d1   ; un RET: hueco que quedo sin usar
postura_segun_la_distancia:		; elige el dibujo por la distancia y lo sube
	ld a,(0d80fh)		;98d4   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;98d7   ; un solo MSX
	jr z,postura_segun_la_distancia_2		;98d8
	ld a,(0d62ch)		;98da   ; el saludo que llega del otro MSX
	cp 0b6h		;98dd   ; el otro MSX no contesta
	ret nz			;98df
postura_segun_la_distancia_2:
	ld a,(iy+020h)		;98e0   ; a que distancia esta, byte alto
	cp 020h		;98e3   ; a mas de 8.192 es un punto
	jr c,postura_2		;98e5
	call quita_el_grande		;98e7   ; quita el dibujo grande, si era de este
	ld hl,0b9e9h		;98ea
	jr sube_la_postura		;98ed
postura_2:
	ld bc,00020h		;98ef   ; 32 bytes por dibujo
	call multiplica_16		;98f2   ; multiplica HL por BC; resultado en BC:DE
	ld l,(iy+024h)		;98f5   ; sus dibujos, byte bajo
	ld h,(iy+025h)		;98f8   ; sus dibujos, byte alto
	add hl,de			;98fb
	ld a,000h		;98fc   ; ¿es cero?
	cp (iy+00dh)		;98fe   ; su altitud, byte bajo
	jr nz,postura_3		;9901
	cp (iy+00eh)		;9903   ; su altitud, byte alto
	jr z,postura_4		;9906
postura_3:
	ld a,(iy+020h)		;9908   ; a que distancia esta, byte alto
	or a			;990b   ; a menos de 256, en grande
	jp z,dibuja_en_grande		;990c
postura_4:
	call quita_el_grande		;990f   ; quita el dibujo grande, si era de este
	ld a,(iy+020h)		;9912   ; a que distancia esta, byte alto
	cp 00ah		;9915   ; a mas de 2.560, el dibujo mas pequeno
	jr c,sube_la_postura		;9917
	ld de,00300h		;9919   ; el otro juego de dibujos
	add hl,de			;991c
sube_la_postura:
	push hl			;991d
	ld c,008h		;991e   ; su hueco entre los sprites
	ld e,(iy+023h)		;9920   ; que sprite usa
	call multiplica_8		;9923   ; multiplica E por C; resultado en HL
	ld de,03800h		;9926
	add hl,de			;9929
	ex de,hl			;992a
	pop hl			;992b
	push de			;992c
	ld bc,00020h		;992d   ; 32 bytes
	call copia_a_la_vram		;9930   ; copia a la VRAM sin que moleste la interrupcion
	ld l,(iy+023h)		;9933   ; que sprite usa
	ld h,000h		;9936
	ld de,0d3abh		;9938   ; la mira: linea
	add hl,de			;993b
	ld a,(hl)			;993c
	sub 06bh		;993d   ; lo que pisa el panel
	jp c,postura_lista		;993f
	ld b,a			;9942
	ld c,a			;9943
	ld a,010h		;9944
	sub b			;9946
	ld e,a			;9947
	ld d,000h		;9948
	pop hl			;994a
	push hl			;994b
	add hl,de			;994c
recorta_la_postura:
	ld a,000h		;994d
	call escribe_en_la_vram		;994f   ; escribe un byte en la VRAM
	inc hl			;9952
	djnz recorta_la_postura		;9953
	ld b,c			;9955
	ld a,020h		;9956
	sub b			;9958
	ld e,a			;9959
	pop hl			;995a
	add hl,de			;995b
recorta_la_postura_2:
	ld a,000h		;995c
	call escribe_en_la_vram		;995e   ; escribe un byte en la VRAM
	inc hl			;9961
	djnz recorta_la_postura_2		;9962
	ret			;9964
postura_lista:
	pop hl			;9965
	ret			;9966
deshace_el_dibujo:		; le quita puntos al azar: se esta deshaciendo
	ld l,(iy+023h)		;9967   ; que sprite usa
	ld h,000h		;996a
	add hl,hl			;996c   ; por 8
	add hl,hl			;996d
	add hl,hl			;996e
	ld de,03800h		;996f
	add hl,de			;9972
	ld b,020h		;9973   ; sus 32 bytes
deshace_el_dibujo_2:
	call lee_de_la_vram		;9975   ; lee un byte de la VRAM
	ld c,a			;9978
	call azar		;9979   ; un numero al azar
	and c			;997c   ; solo se queda los que coinciden con el azar
	call escribe_en_la_vram		;997d   ; escribe un byte en la VRAM
	inc hl			;9980
	djnz deshace_el_dibujo_2		;9981
	ret			;9983
cambia_la_velocidad:		; el enemigo ajusta su velocidad
	ld e,(iy+001h)		;9984   ; su velocidad, byte bajo
	ld d,(iy+002h)		;9987   ; su velocidad, byte alto
	ld a,(iy+020h)		;998a   ; a que distancia esta, byte alto
	cp 010h		;998d   ; lejos vuela a 450
	jr c,cerca_del_jugador		;998f
	ld hl,001c2h		;9991   ; 450
cambia_la_velocidad_2:
	sbc hl,de		;9994
	jp c,frena_el_enemigo		;9996
	ld a,l			;9999   ; es justo la que lleva
	or a			;999a
	jr nz,acelera_el_enemigo		;999b
	ld a,h			;999d
	or a			;999e
	jr nz,acelera_el_enemigo		;999f
	ret			;99a1
cerca_del_jugador:
	ld hl,(0c103h)		;99a2   ; la velocidad del jugador
	ld bc,00020h		;99a5   ; 32 mas que el jugador
	add hl,bc			;99a8
	ld a,(iy+000h)		;99a9   ; su rumbo
	add a,040h		;99ac
	sub (iy+01ch)		;99ae   ; en que direccion esta
	bit 7,a		;99b1
	jp nz,cambia_la_velocidad_2		;99b3
	or a			;99b6   ; sin acarreo, para restar
	sbc hl,de		;99b7
	jp nc,frena_el_enemigo		;99b9
acelera_el_enemigo:
	ld hl,00005h		;99bc   ; de cinco en cinco
	add hl,de			;99bf
	push hl			;99c0
	ld e,(iy+012h)		;99c1   ; su velocidad maxima, byte bajo
	ld d,(iy+013h)		;99c4   ; su velocidad maxima, byte alto
	sbc hl,de		;99c7
	pop hl			;99c9
	ret nc			;99ca
	ld (iy+001h),l		;99cb   ; su velocidad, byte bajo
	ld (iy+002h),h		;99ce   ; su velocidad, byte alto
	ret			;99d1
frena_el_enemigo:
	push de			;99d2
	ld hl,00000h		;99d3
	ld bc,00032h		;99d6   ; una cincuentava parte
	call divide		;99d9   ; divide HL:DE entre BC; cociente en DE, resto en HL
	pop hl			;99dc
	or a			;99dd   ; sin acarreo, para restar
	sbc hl,de		;99de
	push hl			;99e0
	ld de,000e0h		;99e1   ; nunca por debajo de 224
	sbc hl,de		;99e4
	pop hl			;99e6
	ret c			;99e7
	ld (iy+001h),l		;99e8   ; su velocidad, byte bajo
	ld (iy+002h),h		;99eb   ; su velocidad, byte alto
	ret			;99ee

; ----------------------------------------------------------------------
; ===== LA PANTALLA GRANDE DEL RADAR =====
; ----------------------------------------------------------------------
enemigo_en_el_radar:		; dibuja un enemigo en la pantalla del radar
	ld l,(iy+01ch)		;99ef   ; en que direccion esta
	ld a,(0c102h)		;99f2   ; el rumbo del jugador, en vueltas de 256
	sub l			;99f5
	neg		;99f6   ; cambia de signo
	add a,047h		;99f8
	srl a		;99fa   ; entre 2
	cp 046h		;99fc   ; fuera del cono
	ret nc			;99fe
	add a,0b0h		;99ff
	ld c,a			;9a01
	ld b,000h		;9a02
	push bc			;9a04
	ld hl,(0c10fh)		;9a05   ; la altitud del jugador
	ld e,(iy+00dh)		;9a08   ; su altitud, byte bajo
	ld d,(iy+00eh)		;9a0b   ; su altitud, byte alto
	sbc hl,de		;9a0e
	ld de,(0d6cfh)		;9a10   ; lo que abarca el radar: 006Eh, hacia abajo; 01D6h, hacia arriba
	add hl,de			;9a14
	ex de,hl			;9a15
	ld hl,00000h		;9a16
	ld bc,0000dh		;9a19   ; un punto por cada 13 de altitud
	call divide		;9a1c   ; divide HL:DE entre BC; cociente en DE, resto en HL
	pop bc			;9a1f
	ld a,d			;9a20
	or a			;9a21
	ret nz			;9a22
	ld a,e			;9a23
	cp 02ch		;9a24   ; fuera de la pantalla
	ret nc			;9a26
	add a,090h		;9a27
	ld e,a			;9a29
	push de			;9a2a
	push de			;9a2b
	call cuatro_puntos		;9a2c   ; cuatro puntos en columna
	pop de			;9a2f
	inc c			;9a30   ; tres columnas de ancho
	call cuatro_puntos		;9a31   ; cuatro puntos en columna
	pop de			;9a34
	inc c			;9a35
	jp cuatro_puntos		;9a36   ; cuatro puntos en columna
cruz_del_radar:		; dibuja la cruz, mas arriba o mas abajo segun el modo
	ld a,(0d6cfh)		;9a39   ; lo que abarca el radar: 006Eh, hacia abajo; 01D6h, hacia arriba
	cp 06eh		;9a3c   ; hacia abajo
	jr nz,cruz_del_radar_2		;9a3e
	ld hl,012d7h		;9a40
	jp cruz_del_radar_3		;9a43
cruz_del_radar_2:
	ld hl,016d3h		;9a46
cruz_del_radar_3:
	ld a,07fh		;9a49   ; siete puntos
	call escribe_en_la_vram		;9a4b   ; escribe un byte en la VRAM
	ld a,(0d6cfh)		;9a4e   ; lo que abarca el radar: 006Eh, hacia abajo; 01D6h, hacia arriba
	cp 06eh		;9a51
	jr nz,cruz_del_radar_4		;9a53
	ld de,00094h		;9a55
	jp cruz_del_radar_5		;9a58
cruz_del_radar_4:
	ld de,000b0h		;9a5b
cruz_del_radar_5:
	ld bc,000d4h		;9a5e
	ld a,007h		;9a61   ; y siete de alto
cruz_del_radar_6:
	push af			;9a63
	push bc			;9a64
	push de			;9a65   ; la linea y la columna, que se pierden al pintar
	call punto_directo_a_la_vram		;9a66   ; enciende un punto en la VRAM, sin pasar por la RAM
	pop de			;9a69
	pop bc			;9a6a
	pop af			;9a6b
	inc e			;9a6c   ; una linea mas abajo
	dec a			;9a6d
	jp nz,cruz_del_radar_6		;9a6e
	ret			;9a71
pinta_el_radar:		; borra el radar y pone a los enemigos
	ld hl,012b0h		;9a72
	ld a,000h		;9a75
	ld d,006h		;9a77
	ld c,009h		;9a79
	call rellena_un_rectangulo		;9a7b   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	call cruz_del_radar		;9a7e   ; dibuja la cruz, mas arriba o mas abajo segun el modo
	ld iy,0c115h		;9a81   ; la ficha del primer enemigo
	call enemigo_en_el_radar		;9a85   ; dibuja un enemigo en la pantalla del radar
	ld a,(0d80fh)		;9a88   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;9a8b   ; un solo MSX
	jp nz,el_otro_nos_da		;9a8c   ; suena cuando el otro MSX nos alcanza
	ld a,(0d6f8h)		;9a8f   ; el nivel, menos uno
	cp 001h		;9a92   ; el segundo, desde el nivel 2
	ret c			;9a94
	ld iy,0c13ch		;9a95   ; la ficha del segundo enemigo
	call enemigo_en_el_radar		;9a99   ; dibuja un enemigo en la pantalla del radar
	ld a,(0d6f8h)		;9a9c   ; el nivel, menos uno
	cp 005h		;9a9f   ; el tercero, desde el nivel 6
	ret c			;9aa1
	ld iy,0c163h		;9aa2   ; la ficha del tercer enemigo
	jp enemigo_en_el_radar		;9aa6   ; dibuja un enemigo en la pantalla del radar
cuatro_puntos:		; cuatro puntos en columna
	call punto_directo_a_la_vram		;9aa9   ; enciende un punto en la VRAM, sin pasar por la RAM
	inc e			;9aac
	call punto_directo_a_la_vram		;9aad   ; enciende un punto en la VRAM, sin pasar por la RAM
	inc e			;9ab0
	call punto_directo_a_la_vram		;9ab1   ; enciende un punto en la VRAM, sin pasar por la RAM
	inc e			;9ab4
	jp punto_directo_a_la_vram		;9ab5   ; enciende un punto en la VRAM, sin pasar por la RAM

; ----------------------------------------------------------------------
; ===== EL ENEMIGO EN GRANDE =====
; ----------------------------------------------------------------------
dibuja_en_grande:
	call solo_uno_en_grande		;9ab8   ; solo cabe un enemigo en grande
	call sprite_del_enemigo		;9abb   ; donde esta su sprite
	call copia_el_grande		;9abe   ; copia el dibujo grande que toca
	call centra_el_grande		;9ac1   ; ocho puntos arriba y ocho a la izquierda
	call recorta_por_la_izquierda		;9ac4   ; corre el dibujo si se sale por la izquierda
	call recorta_por_arriba		;9ac7   ; sube el dibujo si se sale por arriba
	call recorta_por_abajo		;9aca   ; quita lo que pisa el panel
	call sube_el_grande		;9acd   ; sube los cuatro sprites del grande
	jp coloca_el_grande		;9ad0   ; coloca los cuatro sprites
copia_el_grande:		; copia el dibujo grande que toca
	push hl			;9ad3
	ld hl,0c78ah		;9ad4   ; los dibujos grandes del enemigo cercano
	add hl,de			;9ad7   ; cuatro veces mas grande
	add hl,de			;9ad8
	add hl,de			;9ad9
	add hl,de			;9ada
	ld bc,00080h		;9adb   ; 128 bytes
	ld de,0d810h		;9ade   ; el dibujo grande, ya corrido
	ldir		;9ae1   ; 128 bytes
	ld ix,0d810h		;9ae3   ; el dibujo grande, ya corrido
	pop hl			;9ae7
	ret			;9ae8
centra_el_grande:		; ocho puntos arriba y ocho a la izquierda
	ld bc,0fff8h		;9ae9
	ld de,0fff8h		;9aec
	push hl			;9aef
	ld h,000h		;9af0
	add hl,de			;9af2   ; la linea, ocho menos
	ex de,hl			;9af3
	pop hl			;9af4
	ld l,h			;9af5
	ld h,000h		;9af6
	add hl,bc			;9af8   ; la columna, ocho menos
	ld b,h			;9af9
	ld c,l			;9afa
	ret			;9afb
recorta_por_la_izquierda:		; corre el dibujo si se sale por la izquierda
	bit 7,b		;9afc   ; cabe entero
	ret z			;9afe
	call cambia_de_signo_bc		;9aff   ; cambia de signo BC
	push de			;9b02
	ld de,00010h		;9b03
corre_un_punto:
	push ix		;9b06
	ld b,010h		;9b08   ; la mitad de arriba
corre_un_punto_2:
	sla (ix+050h)		;9b0a   ; el dibujo grande: abajo a la derecha
	rl (ix+040h)		;9b0e   ; el dibujo grande: abajo a la izquierda
	rl (ix+010h)		;9b12   ; el dibujo grande: arriba a la derecha
	rl (ix+000h)		;9b16   ; el dibujo grande: arriba a la izquierda
	inc ix		;9b1a
	djnz corre_un_punto_2		;9b1c
	add ix,de		;9b1e   ; la siguiente
	ld b,010h		;9b20   ; la mitad de abajo
corre_un_punto_3:
	sla (ix+050h)		;9b22   ; el dibujo grande: abajo a la derecha
	rl (ix+040h)		;9b26   ; el dibujo grande: abajo a la izquierda
	rl (ix+010h)		;9b2a   ; el dibujo grande: arriba a la derecha
	rl (ix+000h)		;9b2e   ; el dibujo grande: arriba a la izquierda
	inc ix		;9b32
	djnz corre_un_punto_3		;9b34
	pop ix		;9b36
	dec c			;9b38
	jp nz,corre_un_punto		;9b39
	pop de			;9b3c
	ld bc,00000h		;9b3d
	ret			;9b40
recorta_por_arriba:		; sube el dibujo si se sale por arriba
	bit 7,d		;9b41   ; cabe entero
	ret z			;9b43
	push bc			;9b44
	push iy		;9b45
	push ix		;9b47
	call cambia_de_signo_de		;9b49   ; cambia de signo DE
	push ix		;9b4c
	pop iy		;9b4e
	add iy,de		;9b50
	ld a,010h		;9b52   ; las lineas que quedan
	sub e			;9b54
	ld d,a			;9b55
	ld b,d			;9b56
	call copia_lineas		;9b57   ; copia B lineas de los cuatro cuartos
	ld b,e			;9b5a
	push de			;9b5b
	ld de,00010h		;9b5c
	add iy,de		;9b5f
	pop de			;9b61
	call copia_lineas		;9b62   ; copia B lineas de los cuatro cuartos
	push de			;9b65
	ld de,00010h		;9b66
	add ix,de		;9b69   ; la siguiente
	pop de			;9b6b
	ld b,d			;9b6c
	call copia_lineas		;9b6d   ; copia B lineas de los cuatro cuartos
	ld b,e			;9b70
	ld a,000h		;9b71   ; a cero
borra_lo_que_sobra:
	ld (ix+000h),a		;9b73   ; el dibujo grande: arriba a la izquierda
	ld (ix+010h),a		;9b76   ; el dibujo grande: arriba a la derecha
	ld (ix+040h),a		;9b79   ; el dibujo grande: abajo a la izquierda
	ld (ix+050h),a		;9b7c   ; el dibujo grande: abajo a la derecha
	inc ix		;9b7f
	djnz borra_lo_que_sobra		;9b81
	ld de,00000h		;9b83
	pop ix		;9b86
	pop iy		;9b88
	pop bc			;9b8a
	ret			;9b8b
copia_lineas:		; copia B lineas de los cuatro cuartos
	ld a,(iy+000h)		;9b8c   ; el dibujo grande: arriba a la izquierda
	ld (ix+000h),a		;9b8f   ; el dibujo grande: arriba a la izquierda
	ld a,(iy+010h)		;9b92   ; el dibujo grande: arriba a la derecha
	ld (ix+010h),a		;9b95   ; el dibujo grande: arriba a la derecha
	ld a,(iy+040h)		;9b98   ; el dibujo grande: abajo a la izquierda
	ld (ix+040h),a		;9b9b   ; el dibujo grande: abajo a la izquierda
	ld a,(iy+050h)		;9b9e   ; el dibujo grande: abajo a la derecha
	ld (ix+050h),a		;9ba1   ; el dibujo grande: abajo a la derecha
	inc ix		;9ba4
	inc iy		;9ba6
	djnz copia_lineas		;9ba8
	ret			;9baa
recorta_por_abajo:		; quita lo que pisa el panel
	ld a,05ch		;9bab   ; la linea 92
	sub e			;9bad
	ret nc			;9bae
	neg		;9baf   ; cambia de signo
	push ix		;9bb1
	push bc			;9bb3
	ld b,a			;9bb4
	ld a,000h		;9bb5   ; a cero
recorta_por_abajo_2:
	ld (ix+02fh),a		;9bb7   ; el dibujo grande: fuera lo que pisa el panel
	ld (ix+03fh),a		;9bba   ; el dibujo grande: fuera lo que pisa el panel
	ld (ix+06fh),a		;9bbd   ; el dibujo grande: fuera lo que pisa el panel
	ld (ix+07fh),a		;9bc0   ; el dibujo grande: fuera lo que pisa el panel
	dec ix		;9bc3
	djnz recorta_por_abajo_2		;9bc5
	pop bc			;9bc7
	pop ix		;9bc8
	ret			;9bca
sube_el_grande:		; sube los cuatro sprites del grande
	push bc			;9bcb
	push de			;9bcc
	ld hl,0d810h		;9bcd   ; el dibujo grande, ya corrido
	ld de,03980h		;9bd0
	ld bc,00080h		;9bd3
	call copia_a_la_vram		;9bd6   ; copia a la VRAM sin que moleste la interrupcion
	pop de			;9bd9
	pop bc			;9bda
	ret			;9bdb
coloca_el_grande:		; coloca los cuatro sprites
	ld h,c			;9bdc
	ld l,e			;9bdd
	ld (0d3dbh),hl		;9bde   ; el enemigo grande: primer cuarto
	ld a,010h		;9be1   ; 16 lineas mas abajo
	add a,e			;9be3
	ld l,a			;9be4
	ld (0d3dfh),hl		;9be5   ; el enemigo grande: segundo cuarto
	ld a,010h		;9be8   ; 16 columnas mas alla
	add a,c			;9bea
	jp c,no_cabe_a_la_derecha		;9beb
	ld h,a			;9bee
	ld (0d3e7h),hl		;9bef   ; el enemigo grande: ultimo cuarto
	ld l,e			;9bf2
	ld (0d3e3h),hl		;9bf3   ; el enemigo grande: tercer cuarto
	jp quita_el_pequeno		;9bf6
no_cabe_a_la_derecha:
	ld hl,000d1h		;9bf9
	ld (0d3e3h),hl		;9bfc   ; el enemigo grande: tercer cuarto
	ld (0d3e7h),hl		;9bff   ; el enemigo grande: ultimo cuarto
quita_el_pequeno:
	ld hl,0d3abh		;9c02   ; la mira: linea
	ld e,(iy+023h)		;9c05   ; que sprite usa
	ld d,000h		;9c08
	add hl,de			;9c0a
	ld a,0d1h		;9c0b   ; fuera de la pantalla
	ld (hl),a			;9c0d   ; la mira: linea
	ret			;9c0e
quita_el_grande:		; quita el dibujo grande, si era de este
	ld a,(0d809h)		;9c0f   ; que enemigo se dibuja en grande
	cp (iy+023h)		;9c12   ; que sprite usa
	ret nz			;9c15
	push hl			;9c16
	ld a,0d1h		;9c17   ; fuera de la pantalla
	ld hl,0d3dbh		;9c19   ; el enemigo grande: primer cuarto
	ld (hl),a			;9c1c   ; el enemigo grande: primer cuarto
	ld hl,0d3dfh		;9c1d   ; el enemigo grande: segundo cuarto
	ld (hl),a			;9c20   ; el enemigo grande: segundo cuarto
	ld hl,0d3e3h		;9c21   ; el enemigo grande: tercer cuarto
	ld (hl),a			;9c24   ; el enemigo grande: tercer cuarto
	ld hl,0d3e7h		;9c25   ; el enemigo grande: ultimo cuarto
	ld (hl),a			;9c28   ; el enemigo grande: ultimo cuarto
	pop hl			;9c29
	ret			;9c2a
sprite_del_enemigo:		; donde esta su sprite
	ld a,(iy+023h)		;9c2b   ; que sprite usa
	ld (0d809h),a		;9c2e   ; que enemigo se dibuja en grande
	push de			;9c31
	ld hl,0d3abh		;9c32   ; la mira: linea
	ld e,a			;9c35
	ld d,000h		;9c36
	add hl,de			;9c38
	ld a,(hl)			;9c39   ; la mira: linea
	inc hl			;9c3a
	ld h,(hl)			;9c3b
	ld l,a			;9c3c
	pop de			;9c3d
	ret			;9c3e
pinta_los_destellos:		; pone los destellos del canon sobre los enemigos
	ld a,(0d80fh)		;9c3f   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;9c42   ; el otro jugador no dispara
	jp z,pinta_los_destellos_2		;9c43
	ld a,(0d630h)		;9c46   ; el otro jugador dispara su canon
	or a			;9c49   ; no dispara
	jp z,el_otro_no_dispara		;9c4a
pinta_los_destellos_2:
	ld bc,0d3efh		;9c4d   ; los destellos del primer enemigo
	ld hl,0d3c3h		;9c50   ; el sprite del primer enemigo: linea y columna
	ld iy,0c115h		;9c53   ; la ficha del primer enemigo
	call destellos_de_un_enemigo		;9c57   ; destellos sobre el que viene de frente y cerca
	ld bc,0d3f3h		;9c5a   ; los destellos del segundo enemigo
	ld hl,0d3c7h		;9c5d   ; el sprite del segundo enemigo: linea y columna
	ld iy,0c13ch		;9c60   ; la ficha del segundo enemigo
	call destellos_de_un_enemigo		;9c64   ; destellos sobre el que viene de frente y cerca
	ld bc,0d3f7h		;9c67   ; los destellos del tercer enemigo
	ld hl,0d3cbh		;9c6a   ; el sprite del tercer enemigo: linea y columna
	ld iy,0c163h		;9c6d   ; la ficha del tercer enemigo
	jp destellos_de_un_enemigo		;9c71   ; destellos sobre el que viene de frente y cerca
destellos_de_un_enemigo:		; destellos sobre el que viene de frente y cerca
	ld de,00003h		;9c74
	add hl,de			;9c77
	ld a,(hl)			;9c78
	cp 006h		;9c79   ; tocado: se queda en rojo
	call nz,color_del_enemigo		;9c7b   ; gris si viene de frente, blanco si va de espaldas
	or a			;9c7e   ; sin acarreo, para restar
	sbc hl,de		;9c7f
	ld de,000d1h		;9c81   ; fuera de la pantalla
	ld a,(iy+020h)		;9c84   ; a que distancia esta, byte alto
	cp 006h		;9c87   ; a mas de 1.536
	jp nc,apunta_los_destellos		;9c89
	ld a,(iy+014h)		;9c8c   ; los impactos que aguanta
	cp 009h		;9c8f   ; tocado
	jp nc,apunta_los_destellos		;9c91
	ld a,(iy+01ch)		;9c94   ; en que direccion esta
	add a,0c0h		;9c97   ; hacia donde mira
	sub (iy+000h)		;9c99   ; su rumbo
	cp 080h		;9c9c   ; viene de frente
	jp nc,apunta_los_destellos		;9c9e
	ld a,(hl)			;9ca1
	cp 070h		;9ca2   ; muy abajo
	jp nc,apunta_los_destellos		;9ca4
	ld e,a			;9ca7
	inc hl			;9ca8
	ld d,(hl)			;9ca9
tiembla:		; un punto al azar en cada direccion
	call azar		;9caa   ; un numero al azar
	bit 7,a		;9cad   ; una de cada dos veces
	jr z,tiembla_3		;9caf
	bit 6,a		;9cb1   ; a un lado o al otro
	jr z,tiembla_2		;9cb3
	inc e			;9cb5
	jp tiembla_3		;9cb6
tiembla_2:
	dec e			;9cb9
tiembla_3:
	bit 5,a		;9cba   ; una de cada dos veces
	jr z,apunta_los_destellos		;9cbc
	bit 4,a		;9cbe   ; a un lado o al otro
	jr z,tiembla_4		;9cc0
	inc d			;9cc2
	jp apunta_los_destellos		;9cc3
tiembla_4:
	dec d			;9cc6
apunta_los_destellos:
	ld h,b			;9cc7
	ld l,c			;9cc8
	ld a,e			;9cc9
	ld (hl),a			;9cca   ; la linea
	inc hl			;9ccb
	ld a,d			;9ccc
	ld (hl),a			;9ccd   ; y la columna
	ret			;9cce
maniobra_de_evasion:		; desde el nivel 4, a veces hace un quiebro
	ld a,(0d6f8h)		;9ccf   ; el nivel, menos uno
	cp 003h		;9cd2   ; hasta el nivel 3, solo persigue
	jp c,persigue_al_jugador		;9cd4
	call azar		;9cd7   ; un numero al azar
	cp 002h		;9cda   ; una vez de cada 128, sube
	jp c,sube_el_morro		;9cdc
	jp nz,evasion_de_lado		;9cdf
	ld l,(iy+00dh)		;9ce2   ; su altitud, byte bajo
	ld h,(iy+00eh)		;9ce5   ; su altitud, byte alto
	ld de,00196h		;9ce8   ; por debajo de 406 no baja
	sbc hl,de		;9ceb
	jp c,sube_el_morro		;9ced
	ld a,(iy+004h)		;9cf0   ; su cabeceo
	sub 00ah		;9cf3   ; baja el morro
	jp cabeceo_de_evasion		;9cf5
sube_el_morro:
	ld a,(iy+004h)		;9cf8   ; su cabeceo
	add a,00ah		;9cfb   ; lo sube
cabeceo_de_evasion:
	ld (iy+004h),a		;9cfd   ; su cabeceo
	ret			;9d00
evasion_de_lado:
	cp 004h		;9d01   ; a un lado, al otro, o nada
	jp c,evasion_al_otro_lado		;9d03
	jp nz,persigue_al_jugador		;9d06
	ld a,(iy+000h)		;9d09   ; su rumbo
	add a,00dh		;9d0c   ; un volantazo
	jp rumbo_de_evasion		;9d0e
evasion_al_otro_lado:
	ld a,(iy+000h)		;9d11   ; su rumbo
	sub 00dh		;9d14
rumbo_de_evasion:
	ld (iy+000h),a		;9d16   ; su rumbo
	ret			;9d19

; ----------------------------------------------------------------------
; ===== LOS MISILES DEL ENEMIGO =====
; ----------------------------------------------------------------------
lanzan_un_misil:		; a veces, uno de los enemigos lanza un misil
	ld a,(0d80fh)		;9d1a   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;9d1d   ; con dos MSX lo lanza el otro jugador
	ret nz			;9d1e
	call azar		;9d1f   ; un numero al azar
	cp 003h		;9d22   ; tres de cada 256
	ret nc			;9d24
	ld iy,0c115h		;9d25   ; la ficha del primer enemigo
	call lanza_el_suyo		;9d29   ; lanza un misil, si puede
	ld a,(0d6f8h)		;9d2c   ; el nivel, menos uno
	cp 001h		;9d2f   ; el segundo, desde el nivel 2
	ret c			;9d31
	ld iy,0c13ch		;9d32   ; la ficha del segundo enemigo
	call lanza_el_suyo		;9d36   ; lanza un misil, si puede
	ld a,(0d6f8h)		;9d39   ; el nivel, menos uno
	cp 005h		;9d3c   ; el tercero, desde el nivel 6
	ret c			;9d3e
	ld iy,0c163h		;9d3f   ; la ficha del tercer enemigo
	jp lanza_el_suyo		;9d43   ; lanza un misil, si puede
lanza_el_suyo:		; lanza un misil, si puede
	ld a,(0d637h)		;9d46   ; lo que falta para que llegue el misil enemigo
	or a			;9d49   ; ya viene uno
	ret nz			;9d4a
	ld a,(iy+01ch)		;9d4b   ; en que direccion esta
	add a,0c0h		;9d4e
	sub (iy+000h)		;9d50   ; su rumbo
	bit 7,a		;9d53   ; solo si viene de frente
	ret nz			;9d55
	ld l,(iy+01fh)		;9d56   ; a que distancia esta, byte bajo
	ld h,(iy+020h)		;9d59   ; a que distancia esta, byte alto
	ld bc,00010h		;9d5c   ; por dieciseis
	call multiplica_16		;9d5f   ; multiplica HL por BC; resultado en BC:DE
	push de			;9d62
	push bc			;9d63
	ld a,(0c102h)		;9d64   ; el rumbo del jugador, en vueltas de 256
	sub (iy+000h)		;9d67   ; su rumbo
	add a,040h		;9d6a
	ld hl,003e8h		;9d6c   ; 1.000, la velocidad del misil
	ld de,(0c103h)		;9d6f   ; la velocidad del jugador
	bit 7,a		;9d73
	jr z,misil_por_detras		;9d75
	add hl,de			;9d77
	jp cuanto_tarda		;9d78
misil_por_detras:
	or a			;9d7b   ; sin acarreo, para restar
	sbc hl,de		;9d7c
cuanto_tarda:
	push hl			;9d7e
	pop bc			;9d7f
	pop hl			;9d80
	pop de			;9d81
	call divide		;9d82   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld a,d			;9d85
	or a			;9d86
	ret nz			;9d87
	ld a,e			;9d88
	cp 020h		;9d89   ; demasiado cerca
	ret c			;9d8b
	cp 040h		;9d8c   ; demasiado lejos
	ret nc			;9d8e
	ld (0d637h),a		;9d8f   ; lo que falta para que llegue el misil enemigo
	ld bc,(0d6f8h)		;9d92   ; el nivel, menos uno
	ld e,00ah		;9d96   ; un 4 % mas por nivel
	call multiplica_8		;9d98   ; multiplica E por C; resultado en HL
	ld a,l			;9d9b
	add a,020h		;9d9c   ; y un 12 % de partida
	ld (0d63ah),a		;9d9e   ; la probabilidad de que acierte el misil enemigo
	ld (0d63bh),a		;9da1   ; la probabilidad que queda tras las maniobras
	ld (0d638h),iy		;9da4   ; el enemigo que ha lanzado el misil
	ret			;9da8
llega_el_misil_enemigo:		; lo que hace el misil enemigo mientras llega
	ld a,(0d637h)		;9da9   ; lo que falta para que llegue el misil enemigo
	or a			;9dac   ; no viene ninguno
	ret z			;9dad
	dec a			;9dae
	ld (0d637h),a		;9daf   ; lo que falta para que llegue el misil enemigo
	cp 001h		;9db2   ; ha llegado
	jp z,misil_en_el_blanco		;9db4
	or a			;9db7
	jp z,misil_perdido		;9db8
	cp 012h		;9dbb   ; ya se ve de cerca
	call z,misil_de_cerca		;9dbd   ; el misil enemigo pasa a verse de cerca
	ld iy,(0d638h)		;9dc0   ; el enemigo que ha lanzado el misil
	ld hl,0d3abh		;9dc4   ; la mira: linea
	ld e,(iy+023h)		;9dc7   ; que sprite usa
	ld d,000h		;9dca
	add hl,de			;9dcc
	ld e,(hl)			;9dcd   ; la mira: linea
	inc hl			;9dce
	ld d,(hl)			;9dcf
	ld bc,0d3bfh		;9dd0   ; el misil enemigo: linea y columna
	ld a,e			;9dd3
	cp 06fh		;9dd4   ; por debajo del cristal
	jp c,misil_a_la_vista		;9dd6
	ld e,0d1h		;9dd9
	call apunta_los_destellos		;9ddb
	jp lo_esquiva		;9dde
misil_a_la_vista:
	call tiembla		;9de1   ; un punto al azar en cada direccion
lo_esquiva:
	ld a,(0c105h)		;9de4   ; el alabeo del jugador
	add a,020h		;9de7   ; con el avion inclinado 45 grados o mas
	cp 040h		;9de9   ; no basta
	ret c			;9deb
	ld a,(0d63bh)		;9dec   ; la probabilidad que queda tras las maniobras
	ld bc,(0d63ah)		;9def   ; la probabilidad de que acierte el misil enemigo
	cp c			;9df3   ; sin contramedidas, inclinarse no sirve
	ret z			;9df4
	sub 002h		;9df5   ; con ellas, baja dos puntos por vuelta
	ret c			;9df7
	ld (0d63bh),a		;9df8   ; la probabilidad que queda tras las maniobras
	ret			;9dfb
misil_perdido:
	ld hl,0b9e9h		;9dfc
	ld de,03940h		;9dff
	ld bc,00020h		;9e02   ; 32 bytes
	call copia_a_la_vram		;9e05   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,0d3bfh		;9e08   ; el misil enemigo: linea y columna
	ld a,0d1h		;9e0b   ; fuera de la pantalla
	ld (hl),a			;9e0d   ; el misil enemigo: linea y columna
	call quita_el_fogonazo		;9e0e   ; devuelve el color y los nombres
	jp franja_del_borde		;9e11   ; cuatro lineas que separan el cielo del panel
misil_en_el_blanco:
	ld a,001h		;9e14   ; la explosion
	call suena		;9e16   ; hace sonar el efecto A, de 0 a 4
	call azar		;9e19   ; un numero al azar
	ld bc,(0d63bh)		;9e1c   ; la probabilidad que queda tras las maniobras
	cp c			;9e20   ; la suerte: si sale menos, derribado
	jp c,pantalla_en_rojo		;9e21
	call fogonazo		;9e24   ; enciende la pantalla un momento
	ld a,00fh		;9e27   ; el piloto ECM, otra vez en blanco
	ld (0d402h),a		;9e29   ; el piloto ECM: color
	ld a,001h		;9e2c   ; la explosion
	call suena		;9e2e   ; hace sonar el efecto A, de 0 a 4
	jp 0c010h		;9e31   ; un RET: hueco que quedo sin usar
misil_de_cerca:		; el misil enemigo pasa a verse de cerca
	ld hl,0d38ah		;9e34   ; el sprite del misil
	ld de,03940h		;9e37
	ld bc,00020h		;9e3a   ; 32 bytes
	jp copia_a_la_vram		;9e3d   ; copia a la VRAM sin que moleste la interrupcion
solo_uno_en_grande:		; solo cabe un enemigo en grande
	ld a,(0d3dbh)		;9e40   ; el enemigo grande: primer cuarto
	cp 0d1h		;9e43   ; no hay ninguno
	ret z			;9e45
	ld a,(0d809h)		;9e46   ; que enemigo se dibuja en grande
	cp (iy+023h)		;9e49   ; que sprite usa
	ret z			;9e4c
	pop hl			;9e4d   ; este, en pequeno
	ld l,(iy+024h)		;9e4e   ; sus dibujos, byte bajo
	ld h,(iy+025h)		;9e51   ; sus dibujos, byte alto
	jp postura_4		;9e54
el_otro_no_dispara:
	ld a,0d1h		;9e57   ; fuera de la pantalla
	ld (0d3efh),a		;9e59   ; los destellos del primer enemigo
	ld hl,0d3c6h		;9e5c   ; el sprite del primer enemigo: color
color_del_enemigo:		; gris si viene de frente, blanco si va de espaldas
	ld a,(iy+01ch)		;9e5f   ; en que direccion esta
	add a,0c0h		;9e62
	sub (iy+000h)		;9e64   ; su rumbo
	cp 080h		;9e67   ; ¿negativo?
	jr nc,de_espaldas		;9e69
	ld a,00eh		;9e6b   ; gris
	jr apunta_el_color		;9e6d
de_espaldas:
	ld a,00fh		;9e6f
apunta_el_color:
	ld (hl),a			;9e71
	ret			;9e72
el_otro_nos_da:		; suena cuando el otro MSX nos alcanza
	ld a,(0d632h)		;9e73   ; el otro nos ha alcanzado con el canon
	cp 03ch		;9e76   ; nos ha dado
	ret nz			;9e78
	ld a,002h		;9e79   ; el ruido de un impacto
	call suena		;9e7b   ; hace sonar el efecto A, de 0 a 4
	ret			;9e7e
fogonazo:		; enciende la pantalla un momento
	ld a,(0d80fh)		;9e7f   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;9e82   ; un solo MSX
	ret nz			;9e83
	ld hl,02000h		;9e84   ; el primer caracter: blanco
	ld a,0ffh		;9e87   ; en blanco
	ld bc,00008h		;9e89   ; ocho lineas: un caracter
	call rellena_la_vram		;9e8c   ; rellena la VRAM sin que moleste la interrupcion
	ld hl,02800h		;9e8f
	ld a,0ffh		;9e92
	ld bc,00008h		;9e94   ; ocho lineas: un caracter
	call rellena_la_vram		;9e97   ; rellena la VRAM sin que moleste la interrupcion
	ld hl,01800h		;9e9a
	ld bc,00200h		;9e9d   ; y el cielo entero con ese caracter
	ld a,000h		;9ea0
	jp rellena_la_vram		;9ea2   ; rellena la VRAM sin que moleste la interrupcion
quita_el_fogonazo:		; devuelve el color y los nombres
	ld hl,02010h		;9ea5   ; el color que tenia el cielo
	call lee_de_la_vram		;9ea8   ; lee un byte de la VRAM
	ld l,000h		;9eab
	ld bc,00008h		;9ead   ; ocho lineas: un caracter
	push af			;9eb0
	call rellena_la_vram		;9eb1   ; rellena la VRAM sin que moleste la interrupcion
	ld hl,02800h		;9eb4
	ld bc,00008h		;9eb7   ; ocho lineas: un caracter
	pop af			;9eba
	call rellena_la_vram		;9ebb   ; rellena la VRAM sin que moleste la interrupcion
	ld hl,01800h		;9ebe
otra_vez_los_nombres:
	ld a,l			;9ec1
otra_vez_los_nombres_2:
	call escribe_en_la_vram		;9ec2   ; escribe un byte en la VRAM
	inc hl			;9ec5
	ld a,l			;9ec6
	or a			;9ec7
	jr nz,otra_vez_los_nombres_2		;9ec8
	ld a,01ah		;9eca
	cp h			;9ecc
	jr nz,otra_vez_los_nombres		;9ecd
	ret			;9ecf

; ----------------------------------------------------------------------
; ===== EL MANDO =====
; ----------------------------------------------------------------------
lee_el_mando:		; lee el mando y los cursores y mueve el avion
	ld a,(0c112h)		;9ed0   ; los impactos que aguanta el jugador; con el bit 7, derribado
	bit 7,a		;9ed3   ; derribado
	jp nz,cae_derribado		;9ed5   ; el avion cae: el morro abajo y la pantalla roja
	ld a,(0d62bh)		;9ed8   ; el saludo que se envia al otro MSX: B6h
	cp 0b6h		;9edb   ; no se ha perdido el enlace
	jp nz,lee_el_mando_2		;9edd
	ld a,(0d6a6h)		;9ee0   ; los impactos recibidos del otro MSX
	cp 009h		;9ee3   ; nueve impactos del otro jugador
	jp nc,cae_derribado		;9ee5   ; el avion cae: el morro abajo y la pantalla roja
lee_el_mando_2:
	ld a,00fh		;9ee8   ; el piloto EJT, en blanco
	ld (0d3feh),a		;9eea   ; el piloto EJT: color
	ld a,(0d80ah)		;9eed   ; el piloto automatico; FFh, la demostracion
	or a			;9ef0   ; con el piloto automatico no se lee
	ret nz			;9ef1
	ld a,001h		;9ef2   ; el mando 1
	call 000d5h		;9ef4   ; BIOS GTSTCK - Returns the joystick status
	ld h,a			;9ef7
	push hl			;9ef8
	ld a,000h		;9ef9   ; los cursores
	call 000d5h		;9efb   ; BIOS GTSTCK - Returns the joystick status
	pop hl			;9efe
	or h			;9eff
	ld hl,(0d6f6h)		;9f00   ; la direccion anterior del mando
	ld (0d6f5h),hl		;9f03   ; las dos direcciones anteriores del mando
	ld (0d6f7h),a		;9f06   ; la direccion del mando
	cp 001h		;9f09   ; no sirve: lo pisa la comparacion siguiente
	or a			;9f0b
	ret z			;9f0c
	cp 005h		;9f0d   ; los de la mitad izquierda y el de bajar
	jr nc,mitad_izquierda		;9f0f
	cp 003h		;9f11
	jr nc,derecha_y_abajo		;9f13
	cp 002h		;9f15   ; arriba a la derecha
	call z,alabea_a_la_derecha		;9f17
	jp empuja_el_mando		;9f1a
derecha_y_abajo:
	call nz,tira_del_mando		;9f1d   ; sube el morro: con el avion inclinado, tambien gira
	jp alabea_a_la_derecha		;9f20
mitad_izquierda:
	cp 007h		;9f23
	jr nc,izquierda_y_arriba		;9f25
	cp 006h		;9f27
	call z,alabea_a_la_izquierda		;9f29   ; el mando a la izquierda
	jp tira_del_mando		;9f2c   ; sube el morro: con el avion inclinado, tambien gira
izquierda_y_arriba:
	call nz,empuja_el_mando		;9f2f
	jp alabea_a_la_izquierda		;9f32   ; el mando a la izquierda
alabea_a_la_izquierda:		; el mando a la izquierda
	call cuanto_gira		;9f35   ; cuanto responde: poco al primer toque, mucho si se mantiene
suma_al_alabeo:		; inclina el avion
	ld a,(0c105h)		;9f38   ; el alabeo del jugador
	add a,c			;9f3b
	ld (0c105h),a		;9f3c   ; el alabeo del jugador
	ret			;9f3f
alabea_a_la_derecha:
	call cuanto_gira		;9f40   ; cuanto responde: poco al primer toque, mucho si se mantiene
resta_al_alabeo:		; inclina el avion al otro lado
	ld a,(0c105h)		;9f43   ; el alabeo del jugador
	sub c			;9f46
	ld (0c105h),a		;9f47   ; el alabeo del jugador
	ret			;9f4a
tira_del_mando:		; sube el morro: con el avion inclinado, tambien gira
	ld hl,0d52bh		;9f4b   ; la tabla del coseno, 256 entradas
	ld a,(0c105h)		;9f4e   ; el alabeo del jugador
	ld d,000h		;9f51   ; A, en DE
	ld e,a			;9f53
	add hl,de			;9f54   ; el coseno del alabeo: cuanto sube
	ld e,(hl)			;9f55   ; la tabla del coseno, 256 entradas
	push hl			;9f56
	call cuanto_gira		;9f57   ; cuanto responde: poco al primer toque, mucho si se mantiene
	ld b,000h		;9f5a
	srl c		;9f5c   ; entre 2
	push bc			;9f5e
	call multiplica_8		;9f5f   ; multiplica E por C; resultado en HL
	call boca_abajo_al_reves		;9f62   ; boca abajo, el mando va al reves
	ld a,(0c106h)		;9f65   ; el cabeceo del jugador
	add a,h			;9f68
	ld (0c106h),a		;9f69   ; el cabeceo del jugador
	pop bc			;9f6c
	pop hl			;9f6d
	dec h			;9f6e   ; el seno: cuanto gira
	ld e,(hl)			;9f6f
	call multiplica_8		;9f70   ; multiplica E por C; resultado en HL
	ld bc,005a0h		;9f73   ; 1.440 cuartos de grado
	call multiplica_16		;9f76   ; multiplica HL por BC; resultado en BC:DE
	ld de,(0c100h)		;9f79   ; el rumbo del jugador, en cuartos de grado (0 a 1439)
	ld a,(0c105h)		;9f7d   ; el alabeo del jugador
	cp 080h		;9f80   ; gira hacia el lado al que va inclinado
	jp nc,suma_al_rumbo		;9f82
	jp resta_al_rumbo		;9f85
empuja_el_mando:
	ld hl,0d52bh		;9f88   ; la tabla del coseno, 256 entradas
	ld de,(0c105h)		;9f8b   ; el alabeo del jugador
	ld d,000h		;9f8f
	add hl,de			;9f91
	ld e,(hl)			;9f92   ; la tabla del coseno, 256 entradas
	push hl			;9f93
	ld bc,00002h		;9f94   ; empujar hace la mitad
	call multiplica_8		;9f97   ; multiplica E por C; resultado en HL
	call boca_abajo_al_reves		;9f9a   ; boca abajo, el mando va al reves
	ld a,(0c106h)		;9f9d   ; el cabeceo del jugador
	sub h			;9fa0
	ld (0c106h),a		;9fa1   ; el cabeceo del jugador
	ld bc,00002h		;9fa4
	pop hl			;9fa7
	dec h			;9fa8   ; el seno: cuanto gira
	ld e,(hl)			;9fa9
	call multiplica_8		;9faa   ; multiplica E por C; resultado en HL
	ld bc,005a0h		;9fad
	call multiplica_16		;9fb0   ; multiplica HL por BC; resultado en BC:DE
	ld de,(0c100h)		;9fb3   ; el rumbo del jugador, en cuartos de grado (0 a 1439)
	ld a,(0c105h)		;9fb7   ; el alabeo del jugador
	cp 080h		;9fba   ; gira al reves
	jp nc,resta_al_rumbo		;9fbc
	jp suma_al_rumbo		;9fbf
suma_al_rumbo:
	ld h,b			;9fc2
	ld l,c			;9fc3
	add hl,hl			;9fc4   ; por 2
	add hl,de			;9fc5
	push hl			;9fc6
	ld de,005a0h		;9fc7   ; la vuelta entera
	sbc hl,de		;9fca
	jp c,rumbo_sumado		;9fcc
	pop de			;9fcf
	ld (0c100h),hl		;9fd0   ; el rumbo del jugador, en cuartos de grado (0 a 1439)
	ret			;9fd3
rumbo_sumado:
	pop hl			;9fd4
	ld (0c100h),hl		;9fd5   ; el rumbo del jugador, en cuartos de grado (0 a 1439)
	ret			;9fd8
da_media_vuelta:		; suma media vuelta al rumbo
	ld de,(0c100h)		;9fd9   ; el rumbo del jugador, en cuartos de grado (0 a 1439)
	ld bc,00168h		;9fdd
resta_al_rumbo:
	ex de,hl			;9fe0
	ld d,b			;9fe1
	ld e,c			;9fe2
	sla e		;9fe3   ; DE por 2
	rl d		;9fe5
	or a			;9fe7   ; sin acarreo, para restar
	sbc hl,de		;9fe8
	jp nc,rumbo_restado		;9fea
	ld de,005a0h		;9fed   ; la vuelta entera
	add hl,de			;9ff0
rumbo_restado:
	ld (0c100h),hl		;9ff1   ; el rumbo del jugador, en cuartos de grado (0 a 1439)
	ret			;9ff4
cuanto_gira:		; cuanto responde: poco al primer toque, mucho si se mantiene
	ld a,(0d6f7h)		;9ff5   ; la direccion del mando
	ld c,001h		;9ff8
	ld hl,(0d6f5h)		;9ffa   ; las dos direcciones anteriores del mando
	cp h			;9ffd   ; la misma que antes
	ret nz			;9ffe
	ld bc,(0d6cdh)		;9fff   ; cuanto gira el mando, al primer toque
	cp l			;a003   ; y que la anterior
	ret nz			;a004
	ld bc,(0d6ceh)		;a005   ; cuanto gira el mando, si se mantiene
	ret			;a009
boca_abajo_al_reves:		; boca abajo, el mando va al reves
	ld a,(0c105h)		;a00a   ; el alabeo del jugador
	cp 040h		;a00d
	ret c			;a00f
	cp 0c0h		;a010
	ret nc			;a012
	ld a,h			;a013
	neg		;a014   ; cambia de signo
	ld h,a			;a016
	ret			;a017

; ----------------------------------------------------------------------
; ===== COMO VUELA EL F16 =====
; ----------------------------------------------------------------------
vuela_el_jugador:		; mueve el avion del jugador
	ld a,(0c106h)		;a018   ; el cabeceo del jugador
	cp 041h		;a01b   ; ha pasado de la vertical
	jr c,gira_por_el_alabeo		;a01d
	cp 0c0h		;a01f
	jp nc,gira_por_el_alabeo		;a021
	neg		;a024   ; se sigue por el otro lado
	sub 080h		;a026   ; y el avion queda boca abajo
	ld (0c106h),a		;a028   ; el cabeceo del jugador
	call da_media_vuelta		;a02b   ; suma media vuelta al rumbo
	ld a,(0c105h)		;a02e   ; el alabeo del jugador
	sub 080h		;a031
	ld (0c105h),a		;a033   ; el alabeo del jugador
gira_por_el_alabeo:
	ld bc,(0d6ebh)		;a036   ; el seno del alabeo
	ld de,00020h		;a03a   ; inclinado, el rumbo cambia solo
	call multiplica_8		;a03d   ; multiplica E por C; resultado en HL
	ld l,h			;a040
	ld h,000h		;a041
	ld a,(0c105h)		;a043   ; el alabeo del jugador
	bit 7,a		;a046
	call z,cambia_de_signo_hl		;a048   ; cambia de signo HL
	ld de,(0c100h)		;a04b   ; el rumbo del jugador, en cuartos de grado (0 a 1439)
	add hl,de			;a04f
	bit 7,h		;a050
	ld de,005a0h		;a052
	jp z,gira_por_el_alabeo_2		;a055
	add hl,de			;a058
	jp apunta_el_rumbo		;a059
gira_por_el_alabeo_2:
	push hl			;a05c
	ld de,005a0h		;a05d
	or a			;a060   ; sin acarreo, para restar
	sbc hl,de		;a061
	jp c,gira_por_el_alabeo_3		;a063
	pop de			;a066
	jp apunta_el_rumbo		;a067
gira_por_el_alabeo_3:
	pop hl			;a06a
apunta_el_rumbo:
	ld (0c100h),hl		;a06b   ; el rumbo del jugador, en cuartos de grado (0 a 1439)
	ld bc,005a0h		;a06e   ; de 1.440 a 256
	ld de,00000h		;a071
	call divide		;a074   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld a,d			;a077
	ld (0c102h),a		;a078   ; el rumbo del jugador, en vueltas de 256
	ld hl,(0c103h)		;a07b   ; la velocidad del jugador
	ld de,(0c111h)		;a07e   ; lo que sube o baja el jugador
	ld d,000h		;a082
	ld a,(0c106h)		;a084   ; el cabeceo del jugador
	cp 080h		;a087   ; cuesta abajo gana velocidad, cuesta arriba la pierde
	jr nc,gana_velocidad		;a089
	or a			;a08b   ; sin acarreo, para restar
	sbc hl,de		;a08c
	jp nc,la_velocidad_del_f16		;a08e
	ld hl,00000h		;a091
	jp la_velocidad_del_f16		;a094
gana_velocidad:
	add hl,de			;a097
la_velocidad_del_f16:
	push hl			;a098
	ld de,0012ch		;a099   ; por debajo de 300, nada
	sbc hl,de		;a09c
	jr c,velocidad_3		;a09e
	ld de,00032h		;a0a0   ; de 300 a 350, que en el visor son 600 y 700, tiembla
	sbc hl,de		;a0a3
	jp nc,demasiado_deprisa		;a0a5
	pop hl			;a0a8
	ld de,00002h		;a0a9   ; y pierde dos
	sbc hl,de		;a0ac
	call vibra_el_avion		;a0ae   ; entre 300 y 350 de velocidad, el avion tiembla
	jp velocidad_2		;a0b1
demasiado_deprisa:
	ld de,0015eh		;a0b4   ; por encima de 700 le cuesta
	sbc hl,de		;a0b7
	jp c,velocidad_3		;a0b9
	srl l		;a0bc   ; entre 2
	inc l			;a0be
	ld e,l			;a0bf
	ld d,000h		;a0c0
	pop hl			;a0c2
	sbc hl,de		;a0c3
velocidad_2:
	push hl			;a0c5
velocidad_3:
	ld de,00000h		;a0c6
	ld a,(0d80fh)		;a0c9   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;a0cc   ; un solo MSX
	jp nz,velocidad_4		;a0cd
	ld a,002h		;a0d0   ; el mando 2 es la palanca de gases: atras acelera, adelante frena
	call 000d5h		;a0d2   ; BIOS GTSTCK - Returns the joystick status
	ld hl,0b799h		;a0d5
	ld e,a			;a0d8
	add hl,de			;a0d9   ; el que toca
	ld e,(hl)			;a0da
velocidad_4:
	call acelera_con_las_teclas		;a0db   ; lee W, Z y X
	bit 7,e		;a0de   ; frena
	jr z,velocidad_5		;a0e0
	pop hl			;a0e2
	call frena		;a0e3   ; frena una centesima parte
	jp entra_en_perdida		;a0e6
velocidad_5:
	pop hl			;a0e9
	add hl,de			;a0ea
	ld (0c103h),hl		;a0eb   ; la velocidad del jugador
entra_en_perdida:
	ld de,00030h		;a0ee   ; por debajo de 48, el morro cae
	sbc hl,de		;a0f1
	jp nc,entra_en_perdida_3		;a0f3
	ld a,(0c106h)		;a0f6   ; el cabeceo del jugador
	cp 040h		;a0f9
	jr c,entra_en_perdida_2		;a0fb
	cp 0c0h		;a0fd
	jp nc,entra_en_perdida_2		;a0ff
	add a,010h		;a102   ; de golpe
	jp cabeceo_del_jugador		;a104
entra_en_perdida_2:
	sub 010h		;a107
	jp cabeceo_del_jugador		;a109
entra_en_perdida_3:
	sbc hl,de		;a10c
	jp nc,avanza_el_jugador		;a10e
	ld a,(0c106h)		;a111   ; el cabeceo del jugador
	cp 040h		;a114
	jr c,entra_en_perdida_4		;a116
	cp 0c0h		;a118
	jp nc,entra_en_perdida_4		;a11a
	add a,005h		;a11d   ; por debajo de 96, algo menos
	jp cabeceo_del_jugador		;a11f
entra_en_perdida_4:
	sub 005h		;a122
cabeceo_del_jugador:
	ld (0c106h),a		;a124   ; el cabeceo del jugador
avanza_el_jugador:
	ld hl,(0c10fh)		;a127   ; la altitud del jugador
	or a			;a12a
	ld de,00001h		;a12b   ; ha tocado el suelo
	sbc hl,de		;a12e
	jp c,se_estrella		;a130   ; el jugador se estrella
	ld hl,0d52bh		;a133   ; la tabla del coseno, 256 entradas
	ld de,(0c102h)		;a136   ; el rumbo del jugador, en vueltas de 256
	ld d,000h		;a13a
	add hl,de			;a13c   ; el coseno del rumbo
	ld e,(hl)			;a13d   ; la tabla del coseno, 256 entradas
	ld hl,0d52bh		;a13e   ; la tabla del coseno, 256 entradas
	ld bc,(0c106h)		;a141   ; el cabeceo del jugador
	ld b,000h		;a145
	add hl,bc			;a147   ; el coseno del cabeceo
	ld c,(hl)			;a148   ; la tabla del coseno, 256 entradas
	call multiplica_8		;a149   ; multiplica E por C; resultado en HL
	ld bc,(0c103h)		;a14c   ; la velocidad del jugador
	call multiplica_16		;a150   ; multiplica HL por BC; resultado en BC:DE
	call entre_ocho		;a153   ; divide BC entre ocho
	srl a		;a156   ; entre 2
	ld (0c10ah),a		;a158   ; lo que avanza el jugador en X
	ld hl,0d42bh		;a15b   ; la tabla del seno, 256 entradas
	ld de,(0c102h)		;a15e   ; el rumbo del jugador, en vueltas de 256
	ld d,000h		;a162
	add hl,de			;a164   ; el seno del rumbo
	ld e,(hl)			;a165   ; la tabla del seno, 256 entradas
	ld hl,0d52bh		;a166   ; la tabla del coseno, 256 entradas
	ld bc,(0c106h)		;a169   ; el cabeceo del jugador
	ld b,000h		;a16d
	add hl,bc			;a16f   ; el coseno del cabeceo
	ld c,(hl)			;a170   ; la tabla del coseno, 256 entradas
	call multiplica_8		;a171   ; multiplica E por C; resultado en HL
	ld bc,(0c103h)		;a174   ; la velocidad del jugador
	call multiplica_16		;a178   ; multiplica HL por BC; resultado en BC:DE
	call entre_ocho		;a17b   ; divide BC entre ocho
	srl a		;a17e   ; entre 2
	ld (0c10eh),a		;a180   ; lo que avanza el jugador en Y
	ld hl,0d42bh		;a183   ; la tabla del seno, 256 entradas
	ld bc,(0c106h)		;a186   ; el cabeceo del jugador
	ld b,000h		;a18a
	add hl,bc			;a18c   ; el seno del cabeceo
	ld b,(hl)			;a18d   ; la tabla del seno, 256 entradas
	ld c,000h		;a18e
	ld hl,(0c103h)		;a190   ; la velocidad del jugador
	call multiplica_16		;a193   ; multiplica HL por BC; resultado en BC:DE
	call entre_ocho		;a196   ; divide BC entre ocho
	call entre_ocho		;a199   ; divide BC entre ocho
	ld (0c111h),a		;a19c   ; lo que sube o baja el jugador
	ld hl,(0c107h)		;a19f   ; la X del jugador
	ld de,(0c10ah)		;a1a2   ; lo que avanza el jugador en X
	ld d,000h		;a1a6
	ld a,(0c102h)		;a1a8   ; el rumbo del jugador, en vueltas de 256
	cp 0c0h		;a1ab   ; hacia que lado, en X
	jp nc,avanza_el_jugador_x		;a1ad
	cp 03fh		;a1b0
	jp c,avanza_el_jugador_x		;a1b2
	sbc hl,de		;a1b5
	jp nc,avanza_el_jugador_y		;a1b7
	ld a,(0c109h)		;a1ba   ; la X del jugador, byte alto
	dec a			;a1bd
	ld (0c109h),a		;a1be   ; la X del jugador, byte alto
	jp avanza_el_jugador_y		;a1c1
avanza_el_jugador_x:
	add hl,de			;a1c4
	jp nc,avanza_el_jugador_y		;a1c5
	ld a,(0c109h)		;a1c8   ; la X del jugador, byte alto
	inc a			;a1cb
	ld (0c109h),a		;a1cc   ; la X del jugador, byte alto
avanza_el_jugador_y:
	ld (0c107h),hl		;a1cf   ; la X del jugador
	ld hl,(0c10bh)		;a1d2   ; la Y del jugador
	ld de,(0c10eh)		;a1d5   ; lo que avanza el jugador en Y
	ld d,000h		;a1d9
	ld a,(0c102h)		;a1db   ; el rumbo del jugador, en vueltas de 256
	cp 080h		;a1de   ; hacia que lado, en Y
	jp c,avanza_el_jugador_y_2		;a1e0
	sbc hl,de		;a1e3
	jp nc,altitud_del_jugador		;a1e5
	ld a,(0c10dh)		;a1e8   ; la Y del jugador, byte alto
	dec a			;a1eb
	ld (0c10dh),a		;a1ec   ; la Y del jugador, byte alto
	jp altitud_del_jugador		;a1ef
avanza_el_jugador_y_2:
	add hl,de			;a1f2
	jp nc,altitud_del_jugador		;a1f3
	ld a,(0c10dh)		;a1f6   ; la Y del jugador, byte alto
	inc a			;a1f9
	ld (0c10dh),a		;a1fa   ; la Y del jugador, byte alto
altitud_del_jugador:
	ld (0c10bh),hl		;a1fd   ; la Y del jugador
	ld hl,(0c10fh)		;a200   ; la altitud del jugador
	ld de,(0c111h)		;a203   ; lo que sube o baja el jugador
	ld d,000h		;a207
	ld a,(0c106h)		;a209   ; el cabeceo del jugador
	cp 080h		;a20c   ; sube o baja
	jp c,sube_el_jugador		;a20e
	sbc hl,de		;a211
	jp nc,altitud_nueva		;a213
	call se_estrella		;a216   ; el jugador se estrella
sube_el_jugador:
	add hl,de			;a219
	push hl			;a21a
	ld de,009c4h		;a21b   ; 2.500: el techo
	sbc hl,de		;a21e
	pop hl			;a220
	jp c,altitud_nueva		;a221
	ld hl,009c4h		;a224
altitud_nueva:
	ld (0c10fh),hl		;a227   ; la altitud del jugador
	ld a,(0c105h)		;a22a   ; el alabeo del jugador
	bit 7,a		;a22d   ; a que lado va inclinado
	jp z,pierde_altitud		;a22f
	neg		;a232   ; cambia de signo
pierde_altitud:
	cp 010h		;a234   ; inclinado, baja un poco
	jr c,gasta_combustible		;a236
	ld bc,0ffffh		;a238
	cp 040h		;a23b   ; y si esta mas que de canto, el doble
	jp c,pierde_altitud_2		;a23d
	dec c			;a240
pierde_altitud_2:
	add hl,bc			;a241
	ld (0c10fh),hl		;a242   ; la altitud del jugador
	bit 7,h		;a245   ; ha tocado el suelo
	jp nz,se_estrella		;a247   ; el jugador se estrella
gasta_combustible:
	ld bc,(0d6abh)		;a24a   ; el combustible
	ld a,014h		;a24e   ; veinte por vuelta
	add a,c			;a250
	ld c,a			;a251
	ld (0d6abh),bc		;a252   ; el combustible
	jp nc,rayas_segun_la_altitud		;a256
	dec b			;a259
	jp nz,combustible_apuntado		;a25a
	ld a,0ffh		;a25d   ; se acabo: derribado
	ld (0c112h),a		;a25f   ; los impactos que aguanta el jugador; con el bit 7, derribado
	ld a,00fh		;a262   ; el piloto FUL, en blanco
	ld (0d406h),a		;a264   ; el piloto FUL: color de la aguja
combustible_apuntado:
	ld (0d6abh),bc		;a267   ; el combustible
	call dibuja_el_combustible		;a26b   ; baja la aguja del combustible
rayas_segun_la_altitud:
	ld bc,00032h		;a26e   ; una linea por cada cincuenta
	ld de,(0c10fh)		;a271   ; la altitud del jugador
	ld hl,00000h		;a275
	call divide		;a278   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld a,04ah		;a27b
	sub e			;a27d
	ld (0d6fbh),a		;a27e   ; la separacion entre rayas, segun la altitud
	ld bc,0004ah		;a281   ; y segun el rumbo, por donde empiezan
	ld de,(0c100h)		;a284   ; el rumbo del jugador, en cuartos de grado (0 a 1439)
	ld hl,00000h		;a288
	ld b,h			;a28b
	call divide		;a28c   ; divide HL:DE entre BC; cociente en DE, resto en HL
rayas_segun_el_rumbo:
	ld a,(0d6fbh)		;a28f   ; la separacion entre rayas, segun la altitud
	cp l			;a292
	jp nc,endereza_el_avion		;a293
	sub l			;a296
	neg		;a297   ; cambia de signo
	ld l,a			;a299
	jp rayas_segun_el_rumbo		;a29a
endereza_el_avion:
	ld a,l			;a29d
	ld (0d6fah),a		;a29e   ; a que distancia del centro cae la primera raya del suelo
	ld a,(0c105h)		;a2a1   ; el alabeo del jugador
	add a,040h		;a2a4
	cp 081h		;a2a6   ; boca abajo no
	jp c,avion_movido		;a2a8
	sub 040h		;a2ab
	cp 080h		;a2ad   ; a que lado va inclinado
	jp nc,endereza_el_avion_2		;a2af
	sub 001h		;a2b2   ; se endereza solo, punto a punto
	jp alabeo_nuevo		;a2b4
endereza_el_avion_2:
	add a,001h		;a2b7
alabeo_nuevo:
	ld (0c105h),a		;a2b9   ; el alabeo del jugador
avion_movido:
	ret			;a2bc
acelera_con_las_teclas:		; lee W, Z y X
	ld a,(0d6a6h)		;a2bd   ; los impactos recibidos del otro MSX
	cp 009h		;a2c0   ; nueve impactos del otro jugador
	jp nc,sin_motor		;a2c2
	ld a,(0c112h)		;a2c5   ; los impactos que aguanta el jugador; con el bit 7, derribado
	cp 020h		;a2c8   ; todavia vuela
	jp c,mira_w_z_x		;a2ca
sin_motor:
	ld de,00000h		;a2cd
	ret			;a2d0
mira_w_z_x:
	ld a,005h		;a2d1   ; la fila 5 del teclado
	call 00141h		;a2d3   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	push af			;a2d6
	bit 5,a		;a2d7   ; X, el freno
	call z,frena		;a2d9   ; frena una centesima parte
	pop af			;a2dc
	bit 7,a		;a2dd   ; Z
	jr nz,mira_la_w		;a2df
	ld de,0fffeh		;a2e1   ; frena lo mismo que X
	ret			;a2e4
mira_la_w:
	bit 4,a		;a2e5   ; W
	ret nz			;a2e7
	ld de,00005h		;a2e8   ; cinco mas
	ret			;a2eb
angulo_desde_90:		; el arcotangente, restado de 90 grados
	push af			;a2ec
	ld b,h			;a2ed
	ld c,l			;a2ee
	ld h,000h		;a2ef
	ld l,d			;a2f1
	ld d,e			;a2f2   ; el menor, por 256
	ld e,000h		;a2f3
	call divide		;a2f5   ; entre el mayor
	ld a,d			;a2f8
	or a			;a2f9
	jp z,angulo_desde_90_2		;a2fa
	ld de,000ffh		;a2fd
angulo_desde_90_2:
	ld hl,0d6ffh		;a300   ; la tabla del arcotangente
	add hl,de			;a303
	ld e,(hl)			;a304   ; la tabla del arcotangente
	pop af			;a305
	add a,040h		;a306   ; un cuarto de vuelta
	sub e			;a308
	ret			;a309
angulo:		; el arcotangente
	push af			;a30a
	ld b,d			;a30b
	ld c,e			;a30c
	ld e,000h		;a30d
	ld d,l			;a30f   ; el menor, por 256
	ld l,h			;a310
	ld h,000h		;a311
	call divide		;a313   ; entre el mayor
	ld a,d			;a316
	or a			;a317
	jp z,angulo_3		;a318
	ld de,000ffh		;a31b
angulo_3:
	ld hl,0d6ffh		;a31e   ; la tabla del arcotangente
	add hl,de			;a321
	ld e,(hl)			;a322   ; la tabla del arcotangente
	pop af			;a323
	add a,e			;a324
	ret			;a325

; ----------------------------------------------------------------------
; ===== DERRIBADO =====
; ----------------------------------------------------------------------
se_estrella:		; el jugador se estrella
	call recibe_los_datos		;a326   ; recibe veinte bytes del otro MSX
pasa_de_nivel_el_otro:
	ld a,0d5h		;a329   ; se le dice al otro MSX
	ld (0d668h),a		;a32b   ; D5h: el jugador se ha estrellado
	call envia_los_datos		;a32e   ; envia veinte bytes al otro MSX
	ld a,(0d6f8h)		;a331   ; el nivel, menos uno
	inc a			;a334
	cp 00ah		;a335   ; ya era el ultimo
	jr z,fin_de_la_partida		;a337   ; escribe GAME OVER y los puntos
	ld (0d6f8h),a		;a339   ; el nivel, menos uno
pantalla_en_rojo:
	ld a,088h		;a33c   ; todo rojo
	ld d,018h		;a33e   ; toda la pantalla
	ld c,020h		;a340   ; 32 unidades por punto
	ld hl,02000h		;a342
	call rellena_un_rectangulo		;a345   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld a,0d0h		;a348   ; sin sprites
	ld hl,0d3abh		;a34a   ; la mira: linea
	ld (hl),a			;a34d   ; la mira: linea
	call espera_media_vuelta		;a34e   ; espera 128 interrupciones
	ld a,(0d80fh)		;a351   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;a354   ; con dos MSX se sigue jugando
	jp nz,prepara_el_nivel		;a355   ; prepara el nivel y empieza
	call espera_media_vuelta		;a358   ; espera 128 interrupciones
	call espera_media_vuelta		;a35b   ; espera 128 interrupciones
fin_de_la_partida:		; escribe GAME OVER y los puntos
	call calla_todo		;a35e   ; calla las tres voces
	ld a,0d0h		;a361   ; sin sprites
	ld (0d3abh),a		;a363   ; la mira: linea
	ld d,018h		;a366   ; toda la pantalla
	ld c,020h		;a368   ; 32 unidades por punto
	ld hl,00000h		;a36a
	ld a,000h		;a36d
	call rellena_un_rectangulo		;a36f   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	call marcos_de_colores		;a372   ; cinco marcos, uno dentro de otro
	ld c,009h		;a375   ; GAME OVER
	ld iy,0b90eh		;a377
	ld hl,00000h		;a37b
	ld (0d69ch),hl		;a37e   ; cuanto se inclina la letra
	ld hl,00002h		;a381   ; a doble tamano
	ld (0d694h),hl		;a384   ; cuanto se amplia la letra
	ld de,00038h		;a387
	ld hl,00038h		;a38a
	call escribe_ampliado		;a38d   ; escribe C letras ampliadas e inclinadas
	ld c,00bh		;a390   ; YOU SCORED
	ld de,00b20h		;a392
	call escribe_con_la_bios		;a395   ; escribe C letras de (IY) con las del MSX
	push iy		;a398
	push de			;a39a
	ld de,(0d6a9h)		;a39b   ; la puntuacion
	call cinco_cifras		;a39f   ; pasa DE a cinco cifras en texto
	ld iy,0d804h		;a3a2   ; las cifras del numero en texto
	ld c,005h		;a3a6   ; cinco cifras
	pop de			;a3a8
	call escribe_con_la_bios		;a3a9   ; escribe C letras de (IY) con las del MSX
	pop iy		;a3ac
	ld c,007h		;a3ae   ; POINTS
	call escribe_con_la_bios		;a3b0   ; escribe C letras de (IY) con las del MSX
	ld a,(0d80ah)		;a3b3   ; el piloto automatico; FFh, la demostracion
	cp 0ffh		;a3b6   ; era la demostracion
	jp z,fin_de_la_demostracion		;a3b8
	call espera_un_rato		;a3bb   ; espera, y con la barra vuelve a la portada
	call espera_un_rato		;a3be   ; espera, y con la barra vuelve a la portada
	call espera_un_rato		;a3c1   ; espera, y con la barra vuelve a la portada
	call espera_un_rato		;a3c4   ; espera, y con la barra vuelve a la portada
	jp inicio		;a3c7   ; empieza otra vez desde la portada
fin_de_la_demostracion:
	call espera_media_vuelta		;a3ca   ; espera 128 interrupciones
	jp inicio		;a3cd   ; empieza otra vez desde la portada
suma_lo_que_sobra:		; diez puntos por misil y uno por cada treinta balas
	ld bc,(0d6a0h)		;a3d0   ; los misiles que quedan
	ld e,00ah		;a3d4   ; diez por misil
	call multiplica_8		;a3d6   ; multiplica E por C; resultado en HL
	ld de,(0d6a9h)		;a3d9   ; la puntuacion
	add hl,de			;a3dd
	ld de,(0d69eh)		;a3de   ; las balas que quedan
	push hl			;a3e2
	ld hl,00000h		;a3e3
	ld bc,0001eh		;a3e6   ; treinta
	call divide		;a3e9   ; divide HL:DE entre BC; cociente en DE, resto en HL
	pop hl			;a3ec
	add hl,de			;a3ed
	ld (0d6a9h),hl		;a3ee   ; la puntuacion
	ret			;a3f1
marcos_de_colores:		; cinco marcos, uno dentro de otro
	ld a,00dh		;a3f2   ; el primero, magenta
	ld d,018h		;a3f4
	ld c,020h		;a3f6   ; 32 unidades por punto
	ld b,005h		;a3f8   ; cinco
	ld hl,02000h		;a3fa
marcos_de_colores_2:
	push af			;a3fd
	push bc			;a3fe
	push de			;a3ff
	push hl			;a400
	call rellena_un_rectangulo		;a401   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	pop hl			;a404
	ld de,00108h		;a405   ; una fila y una columna mas adentro
	add hl,de			;a408
	pop de			;a409
	pop bc			;a40a
	pop af			;a40b
	add a,003h		;a40c   ; el color siguiente
	dec c			;a40e   ; dos columnas menos
	dec c			;a40f
	dec d			;a410   ; y dos filas menos
	dec d			;a411
	djnz marcos_de_colores_2		;a412
	call 0c018h		;a414   ; un RET: hueco que quedo sin usar
	ret			;a417

; ----------------------------------------------------------------------
; ===== EL CANON =====
; ----------------------------------------------------------------------
dispara_el_canon:		; dispara el canon
	ld a,001h		;a418   ; empieza en 1
	ld (0d62fh),a		;a41a   ; se esta disparando el canon
	ld bc,(0d69eh)		;a41d   ; las balas que quedan
	dec bc			;a421
	ld a,0ffh		;a422   ; no le quedan
	cp b			;a424
	ret z			;a425
	ld (0d69eh),bc		;a426   ; las balas que quedan
	ld a,004h		;a42a   ; el ruido del canon
	call suena		;a42c   ; hace sonar el efecto A, de 0 a 4
	ld a,(0d3aeh)		;a42f   ; la mira: color
	cp 008h		;a432   ; no hay nadie en la mira
	jp nz,sale_la_bala		;a434
	ld iy,0c115h		;a437   ; la ficha del primer enemigo
	ld a,(iy+020h)		;a43b   ; a que distancia esta, byte alto
	cp 002h		;a43e   ; el primero esta a tiro
	jr c,le_da_al_enemigo		;a440
	ld iy,0c13ch		;a442   ; la ficha del segundo enemigo
	ld a,(iy+020h)		;a446   ; a que distancia esta, byte alto
	cp 002h		;a449   ; lo esta el segundo
	jr c,le_da_al_enemigo		;a44b
	ld iy,0c163h		;a44d   ; la ficha del tercer enemigo
le_da_al_enemigo:
	dec (iy+014h)		;a451   ; los impactos que aguanta
	ld hl,(0d6a9h)		;a454   ; la puntuacion
	ld de,00007h		;a457   ; siete puntos
	add hl,de			;a45a
	ld (0d6a9h),hl		;a45b   ; la puntuacion
	ld hl,0d6a5h		;a45e   ; los impactos dados con el canon
	inc (hl)			;a461   ; los impactos dados con el canon
	ld a,03ch		;a462   ; se le dice al otro MSX
	ld (0d631h),a		;a464   ; se ha alcanzado al otro con el canon
sale_la_bala:
	ld a,001h		;a467   ; una por cada ala
	and c			;a469
	ld hl,03d7ch		;a46a   ; desde abajo
	jp z,sale_la_otra_bala		;a46d
	ld (0d3afh),hl		;a470   ; la primera bala: linea y columna
	ret			;a473
sale_la_otra_bala:
	ld (0d3b3h),hl		;a474   ; la segunda bala: linea y columna
	ret			;a477
cae_derribado:		; el avion cae: el morro abajo y la pantalla roja
	ld a,(0c106h)		;a478   ; el cabeceo del jugador
	cp 0c0h		;a47b   ; ya cae en picado
	ret z			;a47d
	dec a			;a47e
	ld (0c106h),a		;a47f   ; el cabeceo del jugador
	ld a,009h		;a482   ; el piloto EJT, en rojo
	ld (0d3feh),a		;a484   ; el piloto EJT: color
	ld hl,02000h		;a487
	call lee_de_la_vram		;a48a   ; lee un byte de la VRAM
	cp 016h		;a48d   ; ya estaba
	ret z			;a48f
	ld a,016h		;a490   ; negro sobre rojo
	ld bc,01800h		;a492
	jp rellena_la_vram		;a495   ; rellena la VRAM sin que moleste la interrupcion
cambia_de_signo_bc:		; cambia de signo BC
	ld a,c			;a498
cambia_de_signo_ab:
	xor 0ffh		;a499
	ld c,a			;a49b   ; el byte bajo, invertido
	ld a,b			;a49c
	xor 0ffh		;a49d
	ld b,a			;a49f   ; el alto, tambien
	inc bc			;a4a0   ; y se suma uno
	ret			;a4a1

; ----------------------------------------------------------------------
; ===== LAS DEMAS TECLAS =====
; ----------------------------------------------------------------------
lee_las_teclas:		; lee las teclas de la cabina
	ld a,007h		;a4a2   ; la fila 7 del teclado
	call 00141h		;a4a4   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;a4a7   ; ninguna
	jp z,mira_los_numeros		;a4a9
	bit 4,a		;a4ac   ; STOP: pausa
	jp nz,mira_f5		;a4ae
	call calla_todo		;a4b1   ; calla las tres voces
	call espera_el_disparo		;a4b4   ; espera a que se pulse y se suelte
	jp prepara_el_sonido		;a4b7   ; prepara el PSG y otra vez el gancho
mira_f5:
	bit 1,a		;a4ba   ; F5
	jp z,cambia_de_arma		;a4bc   ; escribe CHANGE y cambia de arma
	bit 0,a		;a4bf
	bit 5,a		;a4c1   ; BS: las contramedidas
	call z,contramedidas		;a4c3   ; BS: la probabilidad del misil baja
mira_los_numeros:
	ld a,000h		;a4c6   ; la fila 0: del 0 al 7
	call 00141h		;a4c8   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;a4cb   ; ninguna
	call nz,cambia_la_respuesta		;a4cd   ; del 0 al 7: cuanto responde el mando
	ld a,006h		;a4d0   ; la fila 6
	call 00141h		;a4d2   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0ffh		;a4d5   ; ninguna
	jp z,mira_el_mando_2		;a4d7
	bit 5,a		;a4da   ; F1: otro blanco
	jp z,elige_otro_blanco		;a4dc   ; pasa al enemigo siguiente
	bit 6,a		;a4df   ; F2: el radar
	jp z,cambia_el_radar		;a4e1   ; cambia entre mirar hacia abajo y hacia arriba
	bit 7,a		;a4e4   ; F3: el piloto automatico
	call z,piloto_automatico		;a4e6   ; pone o quita el piloto automatico
mira_el_mando_2:
	ld a,002h		;a4e9   ; el gatillo del mando 2
	call 000d8h		;a4eb   ; BIOS GTTRIG - Returns current trigger status
	or a			;a4ee   ; otro blanco
	jp nz,elige_otro_blanco		;a4ef   ; pasa al enemigo siguiente
	call mira_el_disparo		;a4f2   ; la barra o el gatillo del mando 2; de paso, remueve el azar
	or a			;a4f5   ; la barra saca de la demostracion
	call nz,sale_de_la_demostracion		;a4f6   ; la demostracion se acaba y empieza una partida
	ld a,002h		;a4f9   ; la fila 2
	call 00141h		;a4fb   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 6,a		;a4fe   ; A: el posquemador
	jp z,posquemador		;a500   ; A: 14 mas de velocidad por 128 de combustible
	bit 0,a		;a503   ; los dos puntos de un teclado japones
	jp z,dedicatoria_escondida		;a505
	ld a,003h		;a508   ; la fila 3
	call 00141h		;a50a   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;a50d   ; C: el semiautomatico
	call z,semiautomatico		;a50f   ; pone o quita el modo semiautomatico
	ld a,008h		;a512   ; la fila 8
	call 00141h		;a514   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;a517   ; HOME: se acaba la partida
	call z,abandona_la_partida		;a519   ; HOME: se acaba la partida
	ret			;a51c
cambia_de_arma:		; escribe CHANGE y cambia de arma
	ld a,004h		;a51d   ; cuatro vueltas sin poder disparar
	ld (0d6a4h),a		;a51f   ; lo que dura el cartel CHANGE
	ld iy,0b29fh		;a522
	ld de,01208h		;a526
	ld c,009h		;a529   ; nueve letras
	call escribe_con_las_del_panel		;a52b   ; escribe C letras de (IY) con las del panel
pone_la_otra_arma:		; pone la otra arma
	ld a,(0d6a2h)		;a52e   ; el arma elegida: 0, canon; 1, misiles
	xor 001h		;a531   ; del canon a los misiles y al reves
	ld (0d6a2h),a		;a533   ; el arma elegida: 0, canon; 1, misiles
	cp 001h		;a536   ; los misiles
	jp nz,pone_el_canon		;a538
	ld iy,0b2b1h		;a53b
	jp escribe_el_arma		;a53f
pone_el_canon:
	ld iy,0b2a8h		;a542
escribe_el_arma:
	ld de,01308h		;a546
	ld c,009h		;a549
	jp escribe_con_las_del_panel		;a54b   ; escribe C letras de (IY) con las del panel
elige_otro_blanco:		; pasa al enemigo siguiente
	ld a,(0d80fh)		;a54e   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;a551   ; con dos MSX solo hay uno
	ret nz			;a552
	ld a,(0d6f8h)		;a553   ; el nivel, menos uno
	cp 001h		;a556   ; en el nivel 1 tambien
	ret c			;a558
	ld a,(0d6a1h)		;a559   ; lo que falta para que llegue el misil propio
	or a			;a55c   ; con un misil en el aire no se cambia
	ret nz			;a55d
	ld a,(0d6f8h)		;a55e   ; el nivel, menos uno
	cp 005h		;a561   ; tres, desde el nivel 6
	jp c,del_segundo_al_primero		;a563
	ld hl,(0d6fch)		;a566   ; el enemigo elegido como blanco
	ld de,0c13ch		;a569   ; la ficha del segundo enemigo
	or a			;a56c   ; sin acarreo, para restar
	sbc hl,de		;a56d
	ld a,000h		;a56f   ; ¿es cero?
	cp l			;a571
	jp nz,del_segundo_al_primero		;a572
	ld de,0c163h		;a575   ; la ficha del tercer enemigo
	jp blanco_elegido		;a578
del_segundo_al_primero:
	ld hl,(0d6fch)		;a57b   ; el enemigo elegido como blanco
	ld de,0c115h		;a57e   ; la ficha del primer enemigo
	or a			;a581   ; sin acarreo, para restar
	sbc hl,de		;a582
	ld a,000h		;a584   ; ¿es cero?
	cp l			;a586
	jr nz,blanco_elegido		;a587
	ld de,0c13ch		;a589   ; la ficha del segundo enemigo
blanco_elegido:
	ld (0d6fch),de		;a58c   ; el enemigo elegido como blanco
	ret			;a590
cambia_el_radar:		; cambia entre mirar hacia abajo y hacia arriba
	ld hl,(0d6cfh)		;a591   ; lo que abarca el radar: 006Eh, hacia abajo; 01D6h, hacia arriba
	bit 0,h		;a594   ; miraba hacia abajo
	jr z,radar_hacia_arriba		;a596
	ld hl,0006eh		;a598   ; hacia abajo
	ld iy,0b2bah		;a59b
	jp escribe_el_modo_del_radar		;a59f
radar_hacia_arriba:
	ld hl,001d6h		;a5a2   ; hacia arriba
	ld iy,0b2c3h		;a5a5
escribe_el_modo_del_radar:
	ld (0d6cfh),hl		;a5a9   ; lo que abarca el radar: 006Eh, hacia abajo; 01D6h, hacia arriba
	ld de,01408h		;a5ac
	ld c,009h		;a5af
	jp escribe_con_las_del_panel		;a5b1   ; escribe C letras de (IY) con las del panel
frena:		; frena una centesima parte
	ld de,(0c103h)		;a5b4   ; la velocidad del jugador
	ld hl,00000h		;a5b8
	ld bc,00064h		;a5bb   ; cien
	call divide		;a5be   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld hl,(0c103h)		;a5c1   ; la velocidad del jugador
	or a			;a5c4   ; sin acarreo, para restar
	sbc hl,de		;a5c5
	ld (0c103h),hl		;a5c7   ; la velocidad del jugador
	ret			;a5ca
cambia_la_respuesta:		; del 0 al 7: cuanto responde el mando
	ld b,000h		;a5cb
que_numero:
	srl a		;a5cd   ; entre 2
	jp nc,cambia_la_respuesta_2		;a5cf
	inc b			;a5d2
	jp que_numero		;a5d3
cambia_la_respuesta_2:
	ld a,b			;a5d6
	cp 008h		;a5d7   ; ninguna de esas
	ret nc			;a5d9
	inc a			;a5da   ; de 2 a 9 al primer toque
	inc a			;a5db
	ld (0d6cdh),a		;a5dc   ; cuanto gira el mando, al primer toque
	ld b,a			;a5df
	add a,a			;a5e0   ; por 2
	add a,b			;a5e1   ; y el triple si se mantiene
	ld (0d6ceh),a		;a5e2   ; cuanto gira el mando, si se mantiene
	ret			;a5e5
sale_de_la_demostracion:		; la demostracion se acaba y empieza una partida
	ld a,(0d80ah)		;a5e6   ; el piloto automatico; FFh, la demostracion
	cp 0ffh		;a5e9   ; no era la demostracion
	ret nz			;a5eb
	ld hl,00000h		;a5ec
	ld (0d6a9h),hl		;a5ef   ; la puntuacion
	ld a,l			;a5f2
	ld (0d6f8h),a		;a5f3   ; el nivel, menos uno
	ld (0d80ah),a		;a5f6   ; el piloto automatico; FFh, la demostracion
	jp prepara_el_nivel		;a5f9   ; prepara el nivel y empieza
dedicatoria_escondida:
	ld a,006h		;a5fc   ; la fila 6
	call 00141h		;a5fe   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;a601   ; sin CTRL, nada
	ret nz			;a603
	bit 0,a		;a604   ; y sin SHIFT, tampoco
	ret nz			;a606
	ld iy,0b269h		;a607
	ld c,009h		;a60b
	ld de,01508h		;a60d
	jp escribe_con_la_bios		;a610   ; escribe C letras de (IY) con las del MSX
piloto_automatico:		; pone o quita el piloto automatico
	ld a,(0d80ah)		;a613   ; el piloto automatico; FFh, la demostracion
	ld b,a			;a616
	and 07fh		;a617
	or a			;a619   ; en la demostracion no
	ret nz			;a61a
	ld a,b			;a61b
	add a,080h		;a61c   ; lo pone o lo quita
	ld (0d80ah),a		;a61e   ; el piloto automatico; FFh, la demostracion
	jp escribe_el_modo		;a621   ; MANUAL, SEMI-AUTO o AUTOPILOT
semiautomatico:		; pone o quita el modo semiautomatico
	ld a,(0d80ch)		;a624   ; el modo semiautomatico
	add a,080h		;a627   ; lo pone o lo quita
	ld (0d80ch),a		;a629   ; el modo semiautomatico
	ld hl,(0c103h)		;a62c   ; la velocidad del jugador
	ld (0d80dh),hl		;a62f   ; la velocidad que mantiene el modo semiautomatico
	jp escribe_el_modo		;a632   ; MANUAL, SEMI-AUTO o AUTOPILOT
abandona_la_partida:		; HOME: se acaba la partida
	ld a,(0d80fh)		;a635   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;a638   ; un solo MSX
	jp nz,abandona_entre_dos		;a639
	call suma_lo_que_sobra		;a63c   ; diez puntos por misil y uno por cada treinta balas
	ld a,0d0h		;a63f   ; sin sprites
	ld (0d3abh),a		;a641   ; la mira: linea
	jp fin_de_la_partida		;a644   ; escribe GAME OVER y los puntos
abandona_entre_dos:
	ld de,00014h		;a647   ; veinte puntos
	ld hl,(0d6a9h)		;a64a   ; la puntuacion
	add hl,de			;a64d
	ld (0d6a9h),hl		;a64e   ; la puntuacion
	jp pasa_de_nivel_el_otro		;a651

; ----------------------------------------------------------------------
; ===== EL MISIL PROPIO =====
; ----------------------------------------------------------------------
sigue_el_misil:		; lleva el misil hacia el blanco
	ld a,(0d6a1h)		;a654   ; lo que falta para que llegue el misil propio
	or a			;a657   ; no hay ninguno en el aire
	ret z			;a658
	ld hl,0d3d2h		;a659   ; el misil del jugador: color
	ld a,00ah		;a65c   ; amarillo oscuro
	ld (hl),a			;a65e   ; el misil del jugador: color
	ld iy,(0d6fch)		;a65f   ; el enemigo elegido como blanco
	ld hl,0d3abh		;a663   ; la mira: linea
	ld de,0d3d0h		;a666   ; el misil del jugador: columna
	ld a,(hl)			;a669   ; la mira: linea
	cp 0d1h		;a66a   ; el blanco no se ve
	jr z,tiembla_el_misil		;a66c
	ld a,(de)			;a66e
	cp 0c0h		;a66f   ; viene por la derecha
	jp c,misil_desde_la_izquierda		;a671
	sub 004h		;a674   ; cuatro columnas hacia dentro
	ld (de),a			;a676
	jp misil_arriba_o_abajo		;a677
misil_desde_la_izquierda:
	cp 040h		;a67a   ; viene por la izquierda
	jr nc,misil_arriba_o_abajo		;a67c
	add a,004h		;a67e
	ld (de),a			;a680
misil_arriba_o_abajo:
	dec de			;a681
	ld a,(de)			;a682
	cp (hl)			;a683
	jr nc,misil_arriba		;a684
	add a,003h		;a686   ; tres lineas mas abajo
	jp misil_a_los_lados		;a688
misil_arriba:
	sub 003h		;a68b   ; tres lineas mas arriba
misil_a_los_lados:
	ld (de),a			;a68d
	inc de			;a68e
	inc hl			;a68f
	ld a,(de)			;a690
	cp (hl)			;a691
	jr nc,misil_a_la_izquierda		;a692
	add a,003h		;a694   ; tres columnas a la derecha
	jp misil_apuntado		;a696
misil_a_la_izquierda:
	sub 003h		;a699   ; tres columnas a la izquierda
misil_apuntado:
	ld (de),a			;a69b
tiembla_el_misil:
	ex de,hl			;a69c
	call azar		;a69d   ; un numero al azar
	bit 7,a		;a6a0   ; una de cada dos veces
	jr nz,tiembla_el_misil_3		;a6a2
	bit 6,a		;a6a4   ; a un lado o al otro
	jr nz,tiembla_el_misil_2		;a6a6
	dec (hl)			;a6a8
	jp tiembla_el_misil_3		;a6a9
tiembla_el_misil_2:
	inc (hl)			;a6ac
tiembla_el_misil_3:
	dec hl			;a6ad
	bit 5,a		;a6ae   ; una de cada dos veces
	jr nz,llega_el_misil		;a6b0
	bit 4,a		;a6b2   ; arriba o abajo
	jr nz,tiembla_el_misil_4		;a6b4
	dec (hl)			;a6b6
	jp llega_el_misil		;a6b7
tiembla_el_misil_4:
	inc (hl)			;a6ba
llega_el_misil:
	ld hl,0d38ah		;a6bb   ; el sprite del misil
	ld de,03920h		;a6be
	ld bc,00020h		;a6c1   ; 32 bytes
	call copia_a_la_vram		;a6c4   ; copia a la VRAM sin que moleste la interrupcion
	ld a,(0d6a1h)		;a6c7   ; lo que falta para que llegue el misil propio
	dec a			;a6ca
	ld (0d6a1h),a		;a6cb   ; lo que falta para que llegue el misil propio
	jp z,quita_el_misil		;a6ce
	cp 001h		;a6d1   ; ha llegado
	ret nz			;a6d3
	call explota_el_misil		;a6d4   ; el misil explota
	ld hl,0d3abh		;a6d7   ; la mira: linea
	ld e,(iy+023h)		;a6da   ; que sprite usa
	ld d,000h		;a6dd
	add hl,de			;a6df
	ld a,(0d3cfh)		;a6e0   ; el misil del jugador: linea
	add a,003h		;a6e3   ; tiene que caer a tres lineas
	cp (hl)			;a6e5   ; la mira: linea
	ret c			;a6e6
	sub 005h		;a6e7
	cp (hl)			;a6e9
	ret nc			;a6ea
	inc hl			;a6eb
	ld a,(0d3d0h)		;a6ec   ; el misil del jugador: columna
	add a,003h		;a6ef   ; y a tres columnas
	cp (hl)			;a6f1
	ret c			;a6f2
	sub 005h		;a6f3
	cp (hl)			;a6f5
	ret nc			;a6f6
	push hl			;a6f7
	push de			;a6f8
	ld (iy+015h),002h		;a6f9   ; derribado
	ld hl,(0d6a9h)		;a6fd   ; la puntuacion
	ld de,00028h		;a700   ; cuarenta puntos
	add hl,de			;a703
	ld (0d6a9h),hl		;a704   ; la puntuacion
	pop de			;a707
	pop hl			;a708
	inc hl			;a709
	inc hl			;a70a
	ld a,006h		;a70b   ; en rojo
	ld (hl),a			;a70d
	ld (0d62dh),a		;a70e   ; se ha derribado al otro jugador con un misil
	jp fogonazo		;a711   ; enciende la pantalla un momento
explota_el_misil:		; el misil explota
	ld hl,0ba9bh		;a714
	ld de,03920h		;a717
	ld bc,00020h		;a71a   ; 32 bytes
	call copia_a_la_vram		;a71d   ; copia a la VRAM sin que moleste la interrupcion
	ld a,001h		;a720   ; la explosion
	call suena		;a722   ; hace sonar el efecto A, de 0 a 4
	jp 0c010h		;a725   ; un RET: hueco que quedo sin usar
quita_el_misil:
	ld a,0d1h		;a728   ; fuera de la pantalla
	ld hl,0d3cfh		;a72a   ; el misil del jugador: linea
	ld (hl),a			;a72d   ; el misil del jugador: linea
	call quita_el_fogonazo		;a72e   ; devuelve el color y los nombres
	jp franja_del_borde		;a731   ; cuatro lineas que separan el cielo del panel

; ----------------------------------------------------------------------
; ===== EL PILOTO AUTOMATICO =====
; ----------------------------------------------------------------------
vuela_solo:		; persigue al blanco, si esta puesto
	ld a,(0d80ah)		;a734   ; el piloto automatico; FFh, la demostracion
	or a			;a737   ; va a mano
	jp z,mantiene_la_velocidad		;a738   ; el semiautomatico mantiene la velocidad
	ld a,(0d6a1h)		;a73b   ; lo que falta para que llegue el misil propio
	or a			;a73e   ; con un misil en el aire se aparta
	jr z,persigue_al_blanco		;a73f
	ld hl,0d3abh		;a741   ; la mira: linea
	ld a,(hl)			;a744   ; la mira: linea
	cp 0d1h		;a745   ; no hay blanco
	jp z,persigue_al_blanco		;a747
	ld hl,0c105h		;a74a   ; el alabeo del jugador
	ld a,(hl)			;a74d   ; el alabeo del jugador
	cp 080h		;a74e   ; a que lado va inclinado
	jr nc,se_endereza		;a750
	dec (hl)			;a752   ; el alabeo del jugador
	dec (hl)			;a753   ; el alabeo del jugador
	ret			;a754
se_endereza:
	inc (hl)			;a755
	inc (hl)			;a756
	ret			;a757
persigue_al_blanco:
	ld iy,(0d6fch)		;a758   ; el enemigo elegido como blanco
	ld a,(iy+020h)		;a75c   ; a que distancia esta, byte alto
	cp 003h		;a75f   ; a menos de 768 se pone detras
	jr nc,persigue_al_blanco_2		;a761
	ld a,(0c102h)		;a763   ; el rumbo del jugador, en vueltas de 256
	ld c,(iy+000h)		;a766   ; su rumbo
	sub c			;a769
	add a,040h		;a76a
	bit 7,a		;a76c   ; el blanco se aleja
	jr z,persigue_al_blanco_2		;a76e
	ld a,(0c102h)		;a770   ; el rumbo del jugador, en vueltas de 256
	neg		;a773   ; cambia de signo
	jp cuanto_le_falta		;a775
persigue_al_blanco_2:
	ld a,(0c102h)		;a778   ; el rumbo del jugador, en vueltas de 256
cuanto_le_falta:
	ld c,(iy+01ch)		;a77b   ; en que direccion esta
	sub c			;a77e
	jr z,velocidad_del_blanco		;a77f
	bit 7,a		;a781   ; a que lado esta
	ld a,(0c105h)		;a783   ; el alabeo del jugador
	jr z,inclina_el_avion_2		;a786
	bit 7,a		;a788
	jr z,inclina_el_avion		;a78a
	cp 0e1h		;a78c   ; ya va bastante inclinado
	jr c,velocidad_del_blanco		;a78e
inclina_el_avion:
	ld c,007h		;a790   ; siete
	call resta_al_alabeo		;a792   ; inclina el avion al otro lado
	jp velocidad_del_blanco		;a795
inclina_el_avion_2:
	bit 7,a		;a798
	jp nz,inclina_el_avion_3		;a79a
	cp 020h		;a79d   ; ya va bastante inclinado
	jp nc,velocidad_del_blanco		;a79f
inclina_el_avion_3:
	ld c,007h		;a7a2   ; siete
	call suma_al_alabeo		;a7a4   ; inclina el avion
velocidad_del_blanco:
	ld hl,(0c103h)		;a7a7   ; la velocidad del jugador
	ld e,(iy+001h)		;a7aa   ; su velocidad, byte bajo
	ld d,(iy+002h)		;a7ad   ; su velocidad, byte alto
	ld a,(iy+020h)		;a7b0   ; a que distancia esta, byte alto
	cp 002h		;a7b3   ; de cerca, el canon
	ld a,(0d6a2h)		;a7b5   ; el arma elegida: 0, canon; 1, misiles
	jp nc,de_lejos_misiles		;a7b8
	or a			;a7bb   ; ya lo lleva puesto
	jp z,iguala_la_velocidad		;a7bc
	push de			;a7bf
	push hl			;a7c0
	push iy		;a7c1
	call cambia_de_arma		;a7c3   ; escribe CHANGE y cambia de arma
	call pone_la_otra_arma		;a7c6   ; pone la otra arma
	call cambia_de_arma		;a7c9   ; escribe CHANGE y cambia de arma
	pop iy		;a7cc
	pop hl			;a7ce
	pop de			;a7cf
	ret			;a7d0
de_lejos_misiles:
	cp 001h		;a7d1   ; ya los lleva puestos
	jp z,un_poco_mas_rapido		;a7d3
	ld a,(0d6a0h)		;a7d6   ; los misiles que quedan
	or a			;a7d9   ; no le quedan
	jp z,un_poco_mas_rapido		;a7da
	push de			;a7dd
	push hl			;a7de
	push iy		;a7df
	call cambia_de_arma		;a7e1   ; escribe CHANGE y cambia de arma
	call pone_la_otra_arma		;a7e4   ; pone la otra arma
	call cambia_de_arma		;a7e7   ; escribe CHANGE y cambia de arma
	pop iy		;a7ea
	pop hl			;a7ec
	pop de			;a7ed
un_poco_mas_rapido:
	push hl			;a7ee
	ld hl,00032h		;a7ef   ; cincuenta mas que el blanco
	add hl,de			;a7f2
	ex de,hl			;a7f3
	pop hl			;a7f4
iguala_la_velocidad:
	or a			;a7f5   ; sin acarreo, para restar
	sbc hl,de		;a7f6
	jp z,dispara_solo		;a7f8
	jp c,acelera_solo		;a7fb
	call frena		;a7fe   ; frena una centesima parte
	jp dispara_solo		;a801
acelera_solo:
	ld hl,(0c103h)		;a804   ; la velocidad del jugador
	ld de,00005h		;a807   ; de cinco en cinco
	add hl,de			;a80a
	ld (0c103h),hl		;a80b   ; la velocidad del jugador
dispara_solo:
	call dispara_en_la_demostracion		;a80e   ; en la demostracion tambien dispara
	ret			;a811
dispara_en_la_demostracion:		; en la demostracion tambien dispara
	ld a,(0d80ah)		;a812   ; el piloto automatico; FFh, la demostracion
	cp 0ffh		;a815   ; solo en la demostracion
	ret nz			;a817
	ld a,(0d6a2h)		;a818   ; el arma elegida: 0, canon; 1, misiles
	ld hl,0d3aeh		;a81b   ; la mira: color
	cp 001h		;a81e   ; con misiles
	jp z,lanza_en_la_demostracion		;a820
	ld a,(hl)			;a823
	cp 008h		;a824   ; no hay nadie en la mira
	ret nz			;a826
	ld a,004h		;a827   ; el ruido del canon
	call suena		;a829   ; hace sonar el efecto A, de 0 a 4
	call 0c008h		;a82c   ; un RET: hueco que quedo sin usar
	jp dispara_el_canon		;a82f   ; dispara el canon
lanza_en_la_demostracion:
	ld a,(hl)			;a832
	cp 008h		;a833   ; no hay blanco
	ret nz			;a835
	ld a,(0d6a3h)		;a836   ; el tiempo hasta el blanco
	cp 01eh		;a839   ; a menos de diez segundos
	jp nc,lanza_un_misil		;a83b   ; lanza un misil
	ret			;a83e
vibra_el_avion:		; entre 300 y 350 de velocidad, el avion tiembla
	ld de,(0c105h)		;a83f   ; el alabeo del jugador
	call azar		;a843   ; un numero al azar
	and 003h		;a846   ; un poco a un lado o a otro
	dec a			;a848
	jp nz,vibra_el_avion_2		;a849
	ld a,0feh		;a84c
vibra_el_avion_2:
	add a,e			;a84e
	ld (0c105h),a		;a84f   ; el alabeo del jugador
	ret			;a852
contramedidas:		; BS: la probabilidad del misil baja
	ld a,(0d402h)		;a853   ; el piloto ECM: color
	cp 00fh		;a856   ; ya se ha usado con este
	ret nz			;a858
	ld a,(0d637h)		;a859   ; lo que falta para que llegue el misil enemigo
	or a			;a85c   ; no viene ninguno
	ret z			;a85d
	ld a,(0d63ah)		;a85e   ; la probabilidad de que acierte el misil enemigo
	sub 020h		;a861   ; 32 menos: en el nivel 1, a cero
	jp nc,contramedidas_2		;a863
	ld a,001h		;a866   ; nunca llega aqui: la probabilidad no baja de 32
contramedidas_2:
	ld (0d63bh),a		;a868   ; la probabilidad que queda tras las maniobras
	ld a,00dh		;a86b   ; el piloto ECM, en magenta
	ld (0d402h),a		;a86d   ; el piloto ECM: color
	ret			;a870
mantiene_la_velocidad:		; el semiautomatico mantiene la velocidad
	ld a,(0d80ch)		;a871   ; el modo semiautomatico
	or a			;a874   ; no esta puesto
	ret z			;a875
	ld hl,(0c103h)		;a876   ; la velocidad del jugador
	ld de,(0d80dh)		;a879   ; la velocidad que mantiene el modo semiautomatico
	or a			;a87d   ; sin acarreo, para restar
	sbc hl,de		;a87e
	ret z			;a880
	jp nc,frena		;a881   ; frena una centesima parte
	ld hl,(0c103h)		;a884   ; la velocidad del jugador
	ld de,00005h		;a887   ; de cinco en cinco
	add hl,de			;a88a
	ld (0c103h),hl		;a88b   ; la velocidad del jugador
	ret			;a88e

; ----------------------------------------------------------------------
; ===== DOS MSX CON UN CABLE =====
; ----------------------------------------------------------------------
envia_los_datos:		; envia veinte bytes al otro MSX
	ld a,(0d80fh)		;a88f   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;a892   ; un solo MSX
	ret z			;a893
	ld b,014h		;a894   ; veinte
	ld ix,0d669h		;a896   ; los veinte bytes que se envian
	ld iy,0be6fh		;a89a
recoge_lo_que_se_envia:
	ld l,(iy+000h)		;a89e   ; la direccion, byte bajo
	ld h,(iy+001h)		;a8a1   ; la direccion, byte alto
	inc iy		;a8a4
	inc iy		;a8a6
	ld a,(hl)			;a8a8
	ld (ix+000h),a		;a8a9   ; el byte que viaja
	inc ix		;a8ac
	djnz recoge_lo_que_se_envia		;a8ae
	jp envia_por_el_cable		;a8b0
reparte_lo_recibido:		; coloca los veinte bytes que han llegado
	ld b,014h		;a8b3   ; 20 veces
	ld ix,0d67eh		;a8b5   ; los veinte bytes que se reciben
	ld iy,0be47h		;a8b9
	ld a,(ix+000h)		;a8bd   ; el byte que viaja
	cp 0b6h		;a8c0   ; no empieza por el saludo: no vale
	ret nz			;a8c2
reparte_lo_recibido_2:
	ld l,(iy+000h)		;a8c3   ; la direccion, byte bajo
	ld h,(iy+001h)		;a8c6   ; la direccion, byte alto
	inc iy		;a8c9
	inc iy		;a8cb
	ld a,(ix+000h)		;a8cd   ; el byte que viaja
	ld (hl),a			;a8d0
	inc ix		;a8d1
	djnz reparte_lo_recibido_2		;a8d3
	jp como_le_ha_ido_al_otro		;a8d5
envia_por_el_cable:
	ld a,0ffh		;a8d8   ; que la interrupcion no moleste
	ld (0d63dh),a		;a8da   ; la interrupcion no debe tocar la VRAM
	ld a,007h		;a8dd   ; el mezclador
	call 00096h		;a8df   ; BIOS RDPSG - Reads value from PSG-register
	set 6,a		;a8e2   ; el puerto A, de salida
	ld e,a			;a8e4
	ld a,007h		;a8e5   ; el mezclador
	call 00093h		;a8e7   ; BIOS WRTPSG - Writes data to PSG-register
	di			;a8ea
	call elige_el_puerto_2		;a8eb   ; el registro 14 mira al puerto 2
	ld a,0ffh		;a8ee   ; empieza en 255
	ld (0d693h),a		;a8f0   ; el reloj del cable entre los dos MSX
	ld a,007h		;a8f3
	call 00096h		;a8f5   ; BIOS RDPSG - Reads value from PSG-register
	res 6,a		;a8f8   ; y otra vez de entrada
	ld e,a			;a8fa
	ld a,007h		;a8fb   ; que voces suenan, y cual lleva ruido
	call 00093h		;a8fd   ; BIOS WRTPSG - Writes data to PSG-register
	di			;a900
espera_al_otro:
	ld a,00eh		;a901   ; lo que llega por el puerto 2
	call 00096h		;a903   ; BIOS RDPSG - Reads value from PSG-register
	bit 0,a		;a906   ; una linea arriba
	jr z,espera_al_otro		;a908
	bit 1,a		;a90a   ; y la otra abajo
	jr nz,espera_al_otro		;a90c
	call espera_corta		;a90e   ; ocho NOP: el ritmo del cable
	call espera_corta		;a911   ; ocho NOP: el ritmo del cable
	call espera_corta		;a914   ; ocho NOP: el ritmo del cable
	call espera_corta		;a917   ; ocho NOP: el ritmo del cable
	ld a,007h		;a91a
	call 00096h		;a91c   ; BIOS RDPSG - Reads value from PSG-register
	set 6,a		;a91f   ; el puerto, de salida
	ld e,a			;a921
	ld a,007h		;a922   ; que voces suenan, y cual lleva ruido
	call 00093h		;a924   ; BIOS WRTPSG - Writes data to PSG-register
	di			;a927
	ld a,00fh		;a928   ; todas las lineas arriba
	ld e,0ffh		;a92a
	call 00093h		;a92c   ; BIOS WRTPSG - Writes data to PSG-register
	di			;a92f
	ld hl,0d669h		;a930   ; los veinte bytes que se envian
	ld b,014h		;a933   ; veinte
	ld c,0f7h		;a935   ; un uno
	ld d,000h		;a937   ; un cero
envia_un_byte:
	push bc			;a939
	ld b,008h		;a93a   ; ocho bits
	ld a,(hl)			;a93c   ; los veinte bytes que se envian
envia_un_bit:
	push af			;a93d
	bit 7,a		;a93e   ; primero el mas alto
	jp nz,envia_un_uno		;a940
	ld e,d			;a943
	jp cambia_el_reloj		;a944
envia_un_uno:
	ld e,c			;a947
	jp cambia_el_reloj		;a948
cambia_el_reloj:
	ld a,(0d693h)		;a94b   ; el reloj del cable entre los dos MSX
	xor 0ffh		;a94e   ; cada bit cambia el reloj: asi sabe el otro que hay uno nuevo
	ld (0d693h),a		;a950   ; el reloj del cable entre los dos MSX
	and 008h		;a953
	or e			;a955
	ld e,a			;a956
	ld a,00fh		;a957   ; al puerto
	call 00093h		;a959   ; BIOS WRTPSG - Writes data to PSG-register
	di			;a95c
	pop af			;a95d
	add a,a			;a95e   ; por 2
	call espera_corta		;a95f   ; ocho NOP: el ritmo del cable
	call espera_corta		;a962   ; ocho NOP: el ritmo del cable
	call espera_corta		;a965   ; ocho NOP: el ritmo del cable
	dec b			;a968
	jp nz,envia_un_bit		;a969
	inc hl			;a96c
	pop bc			;a96d
	dec b			;a96e
	jp nz,envia_un_byte		;a96f
	ld a,00fh		;a972   ; se acabo: todo abajo
	ld e,000h		;a974
	call 00093h		;a976   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,000h		;a979   ; a cero
	ld (0d62fh),a		;a97b   ; se esta disparando el canon
	ld (0d63dh),a		;a97e   ; la interrupcion no debe tocar la VRAM
	ld (0d631h),a		;a981   ; se ha alcanzado al otro con el canon
	ret			;a984
recibe_los_datos:		; recibe veinte bytes del otro MSX
	ld a,(0d80fh)		;a985   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;a988   ; un solo MSX
	ret z			;a989
	ld hl,007ffh		;a98a   ; una espera que nadie descuenta
	ld (0d65bh),hl		;a98d   ; cuenta o punto de trabajo, X
	ld a,0ffh		;a990   ; empieza en 255
	ld (0d63dh),a		;a992   ; la interrupcion no debe tocar la VRAM
	ld (0d693h),a		;a995   ; el reloj del cable entre los dos MSX
	ld a,007h		;a998
	call 00096h		;a99a   ; BIOS RDPSG - Reads value from PSG-register
	set 6,a		;a99d   ; el puerto, de salida
	ld e,a			;a99f
	ld a,007h		;a9a0   ; que voces suenan, y cual lleva ruido
	call 00093h		;a9a2   ; BIOS WRTPSG - Writes data to PSG-register
	di			;a9a5
	ld a,00fh		;a9a6
	ld e,0f7h		;a9a8   ; estoy listo
	call 00093h		;a9aa   ; BIOS WRTPSG - Writes data to PSG-register
	di			;a9ad
	ld a,007h		;a9ae
	call 00096h		;a9b0   ; BIOS RDPSG - Reads value from PSG-register
	res 6,a		;a9b3   ; y de entrada
	ld e,a			;a9b5
	ld a,007h		;a9b6   ; que voces suenan, y cual lleva ruido
	call 00093h		;a9b8   ; BIOS WRTPSG - Writes data to PSG-register
	di			;a9bb
espera_el_primer_bit:
	ld a,00eh		;a9bc   ; lo que llega por el puerto 2
	call 00096h		;a9be   ; BIOS RDPSG - Reads value from PSG-register
	bit 0,a		;a9c1   ; todavia no
	jp z,espera_el_primer_bit		;a9c3
	call espera_corta		;a9c6   ; ocho NOP: el ritmo del cable
	ld bc,01400h		;a9c9   ; veinte bytes
	ld hl,0d67eh		;a9cc   ; los veinte bytes que se reciben
recibe_un_byte:
	push bc			;a9cf
	ld a,000h		;a9d0
	ld b,008h		;a9d2   ; ocho bits
espera_un_bit:
	push hl			;a9d4
	ld hl,(0d65bh)		;a9d5   ; cuenta o punto de trabajo, X
	ld de,00000h		;a9d8
	or a			;a9db   ; sin acarreo, para restar
	sbc hl,de		;a9dc
	pop hl			;a9de
	jp z,fin_de_la_recepcion		;a9df
	ld a,00eh		;a9e2   ; lo que llega
	call 00096h		;a9e4   ; BIOS RDPSG - Reads value from PSG-register
	ld de,(0d693h)		;a9e7   ; el reloj del cable entre los dos MSX
	ld d,a			;a9eb
	and 002h		;a9ec   ; la linea del reloj
	xor e			;a9ee
	bit 1,a		;a9ef   ; no ha cambiado
	jp z,espera_un_bit		;a9f1
	ld a,e			;a9f4
	xor 0ffh		;a9f5   ; ha cambiado: hay un bit
	ld (0d693h),a		;a9f7   ; el reloj del cable entre los dos MSX
	ld a,d			;a9fa
	bit 0,a		;a9fb   ; la linea de los datos
	jp nz,recibe_un_uno		;a9fd
	res 0,c		;aa00   ; un cero
	jp recibe_otro_bit		;aa02
recibe_un_uno:
	set 0,c		;aa05
recibe_otro_bit:
	dec b			;aa07
	jr z,byte_recibido		;aa08
	sla c		;aa0a   ; por 2
	jp espera_un_bit		;aa0c
byte_recibido:
	ld a,c			;aa0f
	ld (hl),a			;aa10   ; al buzon de lo recibido
	inc hl			;aa11
	pop bc			;aa12
	djnz recibe_un_byte		;aa13   ; hasta veinte
	push bc			;aa15
fin_de_la_recepcion:
	pop bc			;aa16
	ld a,007h		;aa17
	call 00096h		;aa19   ; BIOS RDPSG - Reads value from PSG-register
	set 6,a		;aa1c   ; el puerto, de salida
	ld e,a			;aa1e
	ld a,007h		;aa1f   ; que voces suenan, y cual lleva ruido
	call 00093h		;aa21   ; BIOS WRTPSG - Writes data to PSG-register
	di			;aa24
	ld a,00fh		;aa25
	ld e,000h		;aa27   ; todo abajo
	call 00093h		;aa29   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,000h		;aa2c   ; a cero
	ld (0d63dh),a		;aa2e   ; la interrupcion no debe tocar la VRAM
	jp reparte_lo_recibido		;aa31   ; coloca los veinte bytes que han llegado
espera_corta:		; ocho NOP: el ritmo del cable
	nop			;aa34   ; le da tiempo al chip de video
	nop			;aa35
	nop			;aa36
	nop			;aa37
	nop			;aa38
	nop			;aa39
	nop			;aa3a
	nop			;aa3b
	ret			;aa3c
elige_el_puerto_2:		; el registro 14 mira al puerto 2
	ld a,00fh		;aa3d
	call 00096h		;aa3f   ; BIOS RDPSG - Reads value from PSG-register
	and 0dfh		;aa42   ; el puerto 2, no el 1
	or 04ch		;aa44   ; y sus lineas de salida
	ld e,a			;aa46
	ld a,00fh		;aa47
	jp 00093h		;aa49   ; BIOS WRTPSG - Writes data to PSG-register
como_le_ha_ido_al_otro:
	ld a,(0d62eh)		;aa4c   ; el otro jugador nos ha derribado con un misil
	or a			;aa4f   ; nos ha dado con un misil
	jp nz,pasa_de_nivel_el_otro		;aa50
	ld a,(0c12ah)		;aa53   ; la cuenta de la explosion del primer enemigo
	cp 0d5h		;aa56   ; el otro no se ha estrellado
	ret nz			;aa58
	ld a,(0c112h)		;aa59   ; los impactos que aguanta el jugador; con el bit 7, derribado
	cp 010h		;aa5c   ; los puntos, solo si se sigue en vuelo
	call c,suma_lo_que_sobra		;aa5e   ; diez puntos por misil y uno por cada treinta balas
	ld a,(0d6f8h)		;aa61   ; el nivel, menos uno
	inc a			;aa64
	cp 00ah		;aa65   ; era el ultimo nivel
	jp z,fin_de_la_partida		;aa67   ; escribe GAME OVER y los puntos
	ld (0d6f8h),a		;aa6a   ; el nivel, menos uno
	jp prepara_el_nivel		;aa6d   ; prepara el nivel y empieza
posquemador:		; A: 14 mas de velocidad por 128 de combustible
	ld hl,(0d6abh)		;aa70   ; el combustible
	ld de,0ff80h		;aa73   ; 128 menos
	add hl,de			;aa76
	ld a,000h		;aa77   ; ¿es cero?
	cp h			;aa79
	jp z,sin_combustible		;aa7a
	ld (0d6abh),hl		;aa7d   ; el combustible
	ld hl,(0c103h)		;aa80   ; la velocidad del jugador
	ld de,0000eh		;aa83   ; 14 mas
	add hl,de			;aa86
	ld (0c103h),hl		;aa87   ; la velocidad del jugador
	ret			;aa8a
sin_combustible:
	ld a,0ffh		;aa8b   ; derribado
	ld (0c112h),a		;aa8d   ; los impactos que aguanta el jugador; con el bit 7, derribado
	ld a,00fh		;aa90   ; el piloto FUL, en blanco
	ld (0d406h),a		;aa92   ; el piloto FUL: color de la aguja
	ret			;aa95
espera_un_rato:		; espera, y con la barra vuelve a la portada
	ld bc,00000h		;aa96
espera_un_rato_2:
	ld a,000h		;aa99   ; el espacio
	call 000d8h		;aa9b   ; BIOS GTTRIG - Returns current trigger status
	or a			;aa9e
	jp nz,inicio		;aa9f   ; empieza otra vez desde la portada
	djnz espera_un_rato_2		;aaa2
	dec c			;aaa4
	jr nz,espera_un_rato_2		;aaa5
	ret			;aaa7

; ----------------------------------------------------------------------
; ===== UTILIDADES =====
; ----------------------------------------------------------------------
escribe_en_la_ram:		; escribe L letras del panel en la pantalla de RAM
	push de			;aaa8
	push bc			;aaa9
	ld h,008h		;aaaa   ; ocho lineas
	push hl			;aaac
	ld h,000h		;aaad
	ld l,(iy+000h)		;aaaf
	add hl,hl			;aab2   ; por ocho
	add hl,hl			;aab3
	add hl,hl			;aab4
	ld bc,0b24eh		;aab5
	add hl,bc			;aab8
	push hl			;aab9
	pop ix		;aaba
	pop hl			;aabc
	pop bc			;aabd
escribe_en_la_ram_2:
	push bc			;aabe
	push hl			;aabf
	call donde_cae_el_punto		;aac0   ; de (C, E) a la direccion y al bit
	ld a,(ix+000h)		;aac3
	ld (hl),a			;aac6
	pop hl			;aac7
	pop bc			;aac8
	inc ix		;aac9
	inc e			;aacb
	dec h			;aacc
	jp nz,escribe_en_la_ram_2		;aacd
	ld a,c			;aad0
	add a,008h		;aad1   ; la letra siguiente
	ld c,a			;aad3
	inc iy		;aad4
	pop de			;aad6
	dec l			;aad7
	jp nz,escribe_en_la_ram		;aad8   ; escribe L letras del panel en la pantalla de RAM
	ret			;aadb
divide:		; divide HL:DE entre BC; cociente en DE, resto en HL
	push ix		;aadc
	ld a,010h		;aade   ; dieciseis bits
divide_un_bit:
	sla e		;aae0   ; DE por 2
	rl d		;aae2
	rl l		;aae4
	rl h		;aae6
	push hl			;aae8
	or a			;aae9   ; sin acarreo, para restar
	sbc hl,bc		;aaea
	jr c,no_cabe		;aaec
	pop ix		;aaee
	inc e			;aaf0
	jp divide_otro_bit		;aaf1
no_cabe:
	pop hl			;aaf4
divide_otro_bit:
	dec a			;aaf5
	jp nz,divide_un_bit		;aaf6
	pop ix		;aaf9
	ret			;aafb
seis_dibujos:		; seis dibujos a doble tamano
	call amplia_un_dibujo		;aafc   ; amplia un caracter y lo gira en los cuatro cuartos
	ld a,005h		;aaff   ; otros cinco
seis_dibujos_2:
	push af			;ab01
	ld hl,00010h		;ab02
	add hl,de			;ab05
	ex de,hl			;ab06
	call amplia_un_dibujo		;ab07   ; amplia un caracter y lo gira en los cuatro cuartos
	pop af			;ab0a
	dec a			;ab0b
	jp nz,seis_dibujos_2		;ab0c
	ret			;ab0f
amplia_un_dibujo:		; amplia un caracter y lo gira en los cuatro cuartos
	ld hl,00008h		;ab10   ; los ocho bytes siguientes
	add hl,de			;ab13
	ex de,hl			;ab14
	call gira_un_caracter		;ab15   ; pasa ocho bytes de filas a columnas
	ld hl,00010h		;ab18   ; dieciseis mas alla
	add hl,de			;ab1b
	ex de,hl			;ab1c
	call gira_un_caracter		;ab1d   ; pasa ocho bytes de filas a columnas
	ld hl,0ffe8h		;ab20   ; veinticuatro atras
	add hl,de			;ab23
	ex de,hl			;ab24
	call gira_un_caracter		;ab25   ; pasa ocho bytes de filas a columnas
	ld hl,00010h		;ab28
	add hl,de			;ab2b
	ex de,hl			;ab2c
	jp gira_un_caracter		;ab2d   ; pasa ocho bytes de filas a columnas
gira_un_caracter:		; pasa ocho bytes de filas a columnas
	push de			;ab30
	ld l,080h		;ab31   ; el punto de la izquierda
gira_una_fila:
	ld h,001h		;ab33
gira_un_punto:
	ld a,(bc)			;ab35
	and h			;ab36
	jr z,gira_otro_punto		;ab37
	ld a,(de)			;ab39
	or l			;ab3a   ; enciende el punto girado
	ld (de),a			;ab3b
gira_otro_punto:
	inc de			;ab3c
	sla h		;ab3d
	jp nz,gira_un_punto		;ab3f
	pop de			;ab42
	push de			;ab43
	inc bc			;ab44
	srl l		;ab45   ; entre 2
	jp nz,gira_una_fila		;ab47
	pop de			;ab4a
	ret			;ab4b
cambia_de_signo_de:		; cambia de signo DE
	push af			;ab4c
	ld a,d			;ab4d   ; se invierten los dos bytes
	xor 0ffh		;ab4e
	ld d,a			;ab50
	ld a,e			;ab51
	xor 0ffh		;ab52
	ld e,a			;ab54
	inc de			;ab55   ; y se suma uno
	pop af			;ab56
	ret			;ab57
cambia_de_signo_hl:		; cambia de signo HL
	push af			;ab58
	ld a,h			;ab59   ; se invierten los dos bytes
	xor 0ffh		;ab5a
	ld h,a			;ab5c
	ld a,l			;ab5d
	xor 0ffh		;ab5e
	ld l,a			;ab60
	inc hl			;ab61   ; y se suma uno
	pop af			;ab62
	ret			;ab63
multiplica_16:		; multiplica HL por BC; resultado en BC:DE
	push hl			;ab64
	ld (0d6efh),bc		;ab65   ; el multiplicando
	ld bc,00000h		;ab69
	ld d,b			;ab6c
	ld e,b			;ab6d
	ld a,010h		;ab6e   ; dieciseis bits
multiplica_16_2:
	sla e		;ab70   ; DE por 2
	rl d		;ab72
	rl c		;ab74
	rl b		;ab76
	sla l		;ab78
	rl h		;ab7a
	jr nc,multiplica_16_4		;ab7c
	push hl			;ab7e
	ld hl,(0d6efh)		;ab7f   ; el multiplicando
	add hl,de			;ab82
	ex de,hl			;ab83
	jr nc,multiplica_16_3		;ab84
	inc bc			;ab86
multiplica_16_3:
	pop hl			;ab87
multiplica_16_4:
	dec a			;ab88
	jp nz,multiplica_16_2		;ab89
	pop hl			;ab8c
	ret			;ab8d
multiplica_8:		; multiplica E por C; resultado en HL
	push de			;ab8e
	ld hl,00000h		;ab8f
	ld b,000h		;ab92
	ld a,008h		;ab94   ; ocho bits
multiplica_8_2:
	sla l		;ab96   ; HL por 2
	rl h		;ab98
	sla e		;ab9a
	jr nc,multiplica_8_3		;ab9c
	add hl,bc			;ab9e
multiplica_8_3:
	dec a			;ab9f
	jp nz,multiplica_8_2		;aba0
	pop de			;aba3
	ret			;aba4
monta_las_tablas:		; monta el seno y el coseno de una vuelta entera
	ld de,0d42bh		;aba5   ; la tabla del seno, 256 entradas
	call cuarto_que_sube		;aba8   ; un cuarto de vuelta, subiendo
	call cuarto_que_baja		;abab   ; el mismo cuarto, al reves
	call cuarto_que_sube		;abae   ; un cuarto de vuelta, subiendo
	call cuarto_que_baja		;abb1   ; el mismo cuarto, al reves
	ld de,0d52bh		;abb4   ; la tabla del coseno, 256 entradas
	call cuarto_que_baja		;abb7   ; el mismo cuarto, al reves
	call cuarto_que_sube		;abba   ; un cuarto de vuelta, subiendo
	call cuarto_que_baja		;abbd   ; el mismo cuarto, al reves
	jp cuarto_que_sube		;abc0   ; un cuarto de vuelta, subiendo
cuarto_que_sube:		; un cuarto de vuelta, subiendo
	ld bc,00040h		;abc3
	ld hl,0b759h		;abc6
	ldir		;abc9   ; 64 bytes
	ret			;abcb
cuarto_que_baja:		; el mismo cuarto, al reves
	ld bc,00040h		;abcc
	ld hl,0b798h		;abcf
cuarto_que_baja_2:
	ldi		;abd2   ; los caracteres, de uno en uno
	dec hl			;abd4
	dec hl			;abd5
	jp pe,cuarto_que_baja_2		;abd6
	ret			;abd9
entre_ocho:		; divide BC entre ocho
	srl b		;abda   ; entre 2
	rr c		;abdc
	srl b		;abde   ; entre 2
	rr c		;abe0
	srl b		;abe2   ; entre 2
	rr c		;abe4
	ld a,c			;abe6
	ret			;abe7
cinco_cifras:		; pasa DE a cinco cifras en texto
	ld hl,00000h		;abe8
	ld bc,02710h		;abeb   ; las decenas de millar
	call divide		;abee   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld a,e			;abf1
	add a,030h		;abf2   ; a texto
	ld (0d804h),a		;abf4   ; las cifras del numero en texto
	ld d,h			;abf7
	ld e,l			;abf8
	ld hl,00000h		;abf9
	ld bc,003e8h		;abfc   ; los millares
	call divide		;abff   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld a,e			;ac02
	add a,030h		;ac03   ; a texto
	ld (0d805h),a		;ac05   ; las cifras del numero, desde los millares
tres_cifras:		; pasa HL a tres cifras en texto
	ld d,h			;ac08
	ld e,l			;ac09
	ld hl,00000h		;ac0a
	ld bc,00064h		;ac0d   ; las centenas
	call divide		;ac10   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld a,e			;ac13
	add a,030h		;ac14   ; a texto
	ld (0d806h),a		;ac16   ; las cifras del numero, desde las centenas
dos_cifras:		; pasa HL a dos cifras en texto
	ld d,h			;ac19
	ld e,l			;ac1a
	ld hl,00000h		;ac1b
	ld bc,0000ah		;ac1e   ; las decenas
	call divide		;ac21   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld a,e			;ac24
	add a,030h		;ac25   ; a texto
	ld (0d807h),a		;ac27   ; las cifras del numero, desde las decenas
	ld a,l			;ac2a
	add a,030h		;ac2b   ; y las unidades
	ld (0d808h),a		;ac2d   ; las cifras del numero: las unidades
	ret			;ac30
azar:		; un numero al azar
	push bc			;ac31
	push hl			;ac32
	ld hl,0d6e2h		;ac33   ; el ultimo byte del numero al azar
	ld b,005h		;ac36   ; los cinco bytes
azar_2:
	ld a,(hl)			;ac38   ; el ultimo byte del numero al azar
	dec hl			;ac39
	adc a,(hl)			;ac3a   ; cada uno con el siguiente
	ld (hl),a			;ac3b
	djnz azar_2		;ac3c
	ld hl,0d6e2h		;ac3e   ; el ultimo byte del numero al azar
	ld b,005h		;ac41   ; y luego suma uno al numero entero
azar_3:
	inc (hl)			;ac43   ; el ultimo byte del numero al azar
	dec hl			;ac44
	jr nz,azar_4		;ac45
	djnz azar_3		;ac47
azar_4:
	ld a,(0d6ddh)		;ac49   ; el numero al azar
	pop hl			;ac4c
sale_de_la_pantalla_de_nivel:
	pop bc			;ac4d
	ret			;ac4e

; ----------------------------------------------------------------------
; ===== LA PORTADA =====
; ----------------------------------------------------------------------
dibuja_la_portada:		; dibuja la portada y espera F1 o F2
	ld a,000h		;ac4f
	ld hl,00000h		;ac51
	ld c,020h		;ac54   ; 32 unidades por punto
	ld d,018h		;ac56   ; toda la pantalla
	call rellena_un_rectangulo		;ac58   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld a,0f4h		;ac5b   ; blanco sobre azul
	ld hl,02000h		;ac5d
	ld c,020h		;ac60   ; 32 unidades por punto
	ld d,018h		;ac62
	call rellena_un_rectangulo		;ac64   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld c,009h		;ac67
	ld d,002h		;ac69
	ld a,094h		;ac6b   ; el logotipo de Nexa, en rojo claro
	ld hl,02058h		;ac6d
	call rellena_un_rectangulo		;ac70   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld hl,0be97h		;ac73
	ld de,00058h		;ac76
	ld bc,00040h		;ac79
	call copia_a_la_vram		;ac7c   ; copia a la VRAM sin que moleste la interrupcion
	ld hl,0bed7h		;ac7f
	ld de,00158h		;ac82
	ld bc,00048h		;ac85
	call copia_a_la_vram		;ac88   ; copia a la VRAM sin que moleste la interrupcion
	ld c,00eh		;ac8b   ; ASCII PRESENTS
	ld iy,0bf1fh		;ac8d
	ld de,00348h		;ac91
	call escribe_con_la_bios		;ac94   ; escribe C letras de (IY) con las del MSX
	ld a,0a4h		;ac97   ; amarillo sobre azul
	ld c,012h		;ac99
	ld d,006h		;ac9b
	ld hl,02510h		;ac9d
	call rellena_un_rectangulo		;aca0   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld c,003h		;aca3   ; F16
	ld hl,00006h		;aca5   ; seis veces mas grande
	ld (0d694h),hl		;aca8   ; cuanto se amplia la letra
	ld hl,00010h		;acab
	ld de,00028h		;acae
	call escribe_ampliado		;acb1   ; escribe C letras ampliadas e inclinadas
	ld c,008h		;acb4   ; FIGHTING
	ld a,001h		;acb6   ; a su tamano, pero inclinado
	ld (0d694h),a		;acb8   ; cuanto se amplia la letra
	ld (0d69ch),a		;acbb   ; cuanto se inclina la letra
	ld hl,000a8h		;acbe
	ld de,00040h		;acc1
	call escribe_ampliado		;acc4   ; escribe C letras ampliadas e inclinadas
	ld c,006h		;acc7   ; FALCON
	ld hl,000a8h		;acc9
	ld de,00048h		;accc
	call escribe_ampliado		;accf   ; escribe C letras ampliadas e inclinadas
	ld c,00eh		;acd2   ; COPYRIGHT 1984
	ld iy,0bf3eh		;acd4
	ld de,00d50h		;acd8
	call escribe_con_la_bios		;acdb   ; escribe C letras de (IY) con las del MSX
	ld c,010h		;acde   ; NEXA CORPORATION
	ld de,00e40h		;ace0
	call escribe_con_la_bios		;ace3   ; escribe C letras de (IY) con las del MSX
	ld hl,0bf5ch		;ace6
	ld de,00d40h		;ace9
	ld bc,00008h		;acec   ; ocho lineas: un caracter
	call copia_a_la_vram		;acef   ; copia a la VRAM sin que moleste la interrupcion
	ld iy,0bf64h		;acf2
	ld c,018h		;acf6   ; PRESS F1 OR F2 FOR A ONE
	ld de,01020h		;acf8
	call escribe_con_la_bios		;acfb   ; escribe C letras de (IY) con las del MSX
	ld c,014h		;acfe   ; OR TWO MACHINE GAME.
	ld de,01130h		;ad00
	call escribe_con_la_bios		;ad03   ; escribe C letras de (IY) con las del MSX
	ld bc,00038h		;ad06
	ld hl,0bfach		;ad09
	ld de,01668h		;ad0c
	call copia_a_la_vram		;ad0f   ; copia a la VRAM sin que moleste la interrupcion
	call 0c000h		;ad12   ; gancho vacio: en C000h solo hay un RET
	ld bc,00000h		;ad15
	ld d,002h		;ad18   ; lo que aguanta la portada
espera_f1_o_f2:
	ld a,006h		;ad1a   ; la fila 6 del teclado
	push bc			;ad1c
	push de			;ad1d
	call 00141h		;ad1e   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	pop de			;ad21
	pop bc			;ad22
	bit 5,a		;ad23   ; F1: un solo MSX
	jp z,dibuja_la_cabina		;ad25   ; dibuja la cabina entera
	bit 6,a		;ad28   ; F2: dos
	jp z,pregunta_que_jugador		;ad2a   ; ARE YOU PLAYER 1 OR PLAYER 2
	djnz espera_f1_o_f2		;ad2d
	dec c			;ad2f
	jp nz,espera_f1_o_f2		;ad30
	dec d			;ad33
	jp nz,espera_f1_o_f2		;ad34
	jp dibuja_la_cabina		;ad37   ; dibuja la cabina entera
espera_media_vuelta:		; espera 128 interrupciones
	push af			;ad3a
	push bc			;ad3b
	ld a,(0d6e4h)		;ad3c   ; la cuenta de interrupciones
	add a,080h		;ad3f   ; 128
	ld b,a			;ad41
espera_media_vuelta_2:
	ld a,(0d6e4h)		;ad42   ; la cuenta de interrupciones
	cp b			;ad45
	jp nz,espera_media_vuelta_2		;ad46
	pop bc			;ad49
	pop af			;ad4a
	ret			;ad4b
tiempo_al_blanco:		; cuanto tardaria un misil en llegar
	ld iy,(0d6fch)		;ad4c   ; el enemigo elegido como blanco
	ld l,(iy+01fh)		;ad50   ; a que distancia esta, byte bajo
	ld h,(iy+020h)		;ad53   ; a que distancia esta, byte alto
	ld bc,00010h		;ad56   ; por dieciseis
	call multiplica_16		;ad59   ; multiplica HL por BC; resultado en BC:DE
	push de			;ad5c
	push bc			;ad5d
	ld a,(0c102h)		;ad5e   ; el rumbo del jugador, en vueltas de 256
	sub (iy+000h)		;ad61   ; su rumbo
	add a,040h		;ad64
	ld hl,003e8h		;ad66   ; 1.000, la velocidad del misil
	ld e,(iy+001h)		;ad69   ; su velocidad, byte bajo
	ld d,(iy+002h)		;ad6c   ; su velocidad, byte alto
	bit 7,a		;ad6f   ; viene o se va
	jr z,tiempo_al_blanco_2		;ad71
	add hl,de			;ad73
	jp tiempo_al_blanco_3		;ad74
tiempo_al_blanco_2:
	or a			;ad77   ; sin acarreo, para restar
	sbc hl,de		;ad78
tiempo_al_blanco_3:
	push hl			;ad7a
	pop bc			;ad7b
	pop hl			;ad7c
	pop de			;ad7d
	call divide		;ad7e   ; divide HL:DE entre BC; cociente en DE, resto en HL
	ld a,e			;ad81
	ld (0d6a3h),a		;ad82   ; el tiempo hasta el blanco
	ld a,d			;ad85
	or a			;ad86   ; cabe en un byte
	ret z			;ad87
	ld a,0ffh		;ad88   ; demasiado lejos
	ld (0d6a3h),a		;ad8a   ; el tiempo hasta el blanco
	ret			;ad8d
amplia_los_dibujos:		; amplia tres tamanos de cada postura
	ld bc,00040h		;ad8e   ; ocho caracteres
	push ix		;ad91
	pop hl			;ad93
	push iy		;ad94
	pop de			;ad96
	ldir		;ad97   ; 64 bytes
	push iy		;ad99
	pop bc			;ad9b
	call seis_dibujos		;ad9c   ; seis dibujos a doble tamano
	ld hl,00040h		;ad9f
	add hl,bc			;ada2
	push hl			;ada3
	ex de,hl			;ada4
	ld bc,00040h		;ada5
	push ix		;ada8
	pop hl			;adaa
	add hl,bc			;adab
	ldir		;adac   ; 64 bytes
	pop bc			;adae
	call seis_dibujos		;adaf   ; seis dibujos a doble tamano
	ld hl,00040h		;adb2
	add hl,bc			;adb5
	push hl			;adb6
	ex de,hl			;adb7
	ld bc,00040h		;adb8
	push ix		;adbb
	pop hl			;adbd
	add hl,bc			;adbe
	add hl,bc			;adbf
	ldir		;adc0   ; 64 bytes
	pop bc			;adc2
	jp seis_dibujos		;adc3   ; seis dibujos a doble tamano
escribe_los_puntos:		; escribe los puntos en el panel
	ld de,(0d6a9h)		;adc6   ; la puntuacion
	call cinco_cifras		;adca   ; pasa DE a cinco cifras en texto
	ld iy,0d804h		;adcd   ; las cifras del numero en texto
	ld de,01628h		;add1   ; tras SC:
	ld c,005h		;add4   ; cinco cifras
	jp escribe_con_la_bios		;add6   ; escribe C letras de (IY) con las del MSX

; ----------------------------------------------------------------------
; ===== ELEGIR NIVEL =====
; ----------------------------------------------------------------------
elige_el_nivel:		; la pantalla del nivel
	ld a,0d0h		;add9   ; sin sprites
	ld hl,0d3abh		;addb   ; la mira: linea
	ld (hl),a			;adde   ; la mira: linea
	ld c,020h		;addf   ; 32 unidades por punto
	ld hl,00000h		;ade1
	ld a,000h		;ade4
	ld d,010h		;ade6
	call rellena_un_rectangulo		;ade8   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld hl,02000h		;adeb
	ld d,010h		;adee
	ld c,020h		;adf0   ; 32 unidades por punto
	ld a,0f5h		;adf2   ; blanco sobre azul claro
	call rellena_un_rectangulo		;adf4   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	call aviones_del_nivel		;adf7   ; dibuja tantos aviones como hay que derribar
	ld c,00ch		;adfa
	ld d,005h		;adfc
	ld hl,02450h		;adfe
	ld a,0aah		;ae01   ; un recuadro amarillo
	call rellena_un_rectangulo		;ae03   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld a,0f4h		;ae06   ; y dentro, blanco sobre azul
	ld c,00ah		;ae08
	ld d,003h		;ae0a
	ld hl,02558h		;ae0c
	call rellena_un_rectangulo		;ae0f   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld a,000h		;ae12
	ld c,00ch		;ae14
	ld d,005h		;ae16
	ld hl,00450h		;ae18
	call rellena_un_rectangulo		;ae1b   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	ld a,001h		;ae1e   ; se empieza con los misiles
	ld (0d6a2h),a		;ae20   ; el arma elegida: 0, canon; 1, misiles
	ld iy,0ba45h		;ae23
	ld de,00660h		;ae27
	ld c,006h		;ae2a   ; LEVEL
	call escribe_con_la_bios		;ae2c   ; escribe C letras de (IY) con las del MSX
	ld b,0d0h		;ae2f   ; lo que aguanta
espera_en_el_nivel:
	push bc			;ae31
	ld hl,(0d6f8h)		;ae32   ; el nivel, menos uno
	ld h,000h		;ae35
	inc l			;ae37   ; en pantalla se cuenta desde uno
	call dos_cifras		;ae38   ; pasa HL a dos cifras en texto
	ld iy,0d807h		;ae3b   ; las cifras del numero, desde las decenas
	ld c,002h		;ae3f
	ld de,00690h		;ae41
	call escribe_con_la_bios		;ae44   ; escribe C letras de (IY) con las del MSX
	ld bc,00004h		;ae47
	ld hl,0d6ddh		;ae4a   ; el numero al azar
espera_en_el_nivel_2:
	ld a,000h		;ae4d   ; los cursores
	call 000d8h		;ae4f   ; BIOS GTTRIG - Returns current trigger status
	jp nz,sale_de_la_pantalla_de_nivel		;ae52
	inc (hl)			;ae55
	djnz espera_en_el_nivel_2		;ae56
	dec c			;ae58
	jp nz,espera_en_el_nivel_2		;ae59
	pop bc			;ae5c
	ld a,000h		;ae5d
	call 000d5h		;ae5f   ; BIOS GTSTCK - Returns the joystick status
	or a			;ae62   ; se ha movido el mando
	jp nz,mueve_el_nivel		;ae63
	djnz espera_en_el_nivel		;ae66
	ld a,(0d80ah)		;ae68   ; el piloto automatico; FFh, la demostracion
	or a			;ae6b   ; ya estaba puesto el piloto automatico
	ret nz			;ae6c
	ld bc,(0d6a9h)		;ae6d   ; la puntuacion
	ld hl,00000h		;ae71
	or a			;ae74   ; con dos MSX no hay demostracion
	sbc hl,bc		;ae75
	jp c,espera_en_el_nivel		;ae77
	ld a,(0d80fh)		;ae7a   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;ae7d   ; un solo MSX
	jp nz,espera_en_el_nivel		;ae7e
	ld a,0ffh		;ae81   ; nadie juega: la demostracion
	ld (0d80ah),a		;ae83   ; el piloto automatico; FFh, la demostracion
	ret			;ae86
mueve_el_nivel:
	cp 001h		;ae87   ; arriba
	jp z,sube_el_nivel		;ae89
	cp 005h		;ae8c   ; abajo
	jp nz,espera_en_el_nivel		;ae8e
	ld a,(0d80fh)		;ae91   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;ae94   ; un solo MSX
	jr nz,espera_en_el_nivel		;ae95
	ld a,(0d6f8h)		;ae97   ; el nivel, menos uno
	dec a			;ae9a
	cp 0ffh		;ae9b   ; del 1 al 10
	jp nz,nivel_nuevo		;ae9d
	ld a,009h		;aea0   ; empieza en 9
nivel_nuevo:
	ld (0d6f8h),a		;aea2   ; el nivel, menos uno
	jp elige_el_nivel		;aea5   ; la pantalla del nivel
sube_el_nivel:
	ld a,(0d80fh)		;aea8   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;aeab   ; un solo MSX
	jp nz,espera_en_el_nivel		;aeac
	ld a,(0d6f8h)		;aeaf   ; el nivel, menos uno
	inc a			;aeb2
	cp 00ah		;aeb3   ; del 10 al 1
	jp nz,nivel_nuevo		;aeb5
	ld a,000h		;aeb8
	jp nivel_nuevo		;aeba
amplia_los_grandes:		; amplia los dibujos grandes
	ld hl,0bac7h		;aebd
	ld de,0c78ah		;aec0   ; los dibujos grandes del enemigo cercano
	call amplia_un_grande		;aec3   ; amplia un dibujo grande seis veces
	ld hl,0bbc7h		;aec6
	ld de,0cb8ah		;aec9   ; los dibujos grandes, segunda postura
	call amplia_un_grande		;aecc   ; amplia un dibujo grande seis veces
	ld hl,0bcc7h		;aecf
	ld de,0cf8ah		;aed2   ; los dibujos grandes, tercera postura
	jp amplia_un_grande		;aed5   ; amplia un dibujo grande seis veces
amplia_un_grande:		; amplia un dibujo grande seis veces
	ld bc,00100h		;aed8   ; 256 bytes
	ldir		;aedb   ; 256 bytes
	ld b,d			;aedd
	ld c,e			;aede
	dec b			;aedf
	call gira_el_grande		;aee0   ; gira los cuatro cuartos
	call gira_el_grande		;aee3   ; gira los cuatro cuartos
	call gira_el_grande		;aee6   ; gira los cuatro cuartos
	call gira_el_grande		;aee9   ; gira los cuatro cuartos
	call gira_el_grande		;aeec   ; gira los cuatro cuartos
	call gira_el_grande		;aeef   ; gira los cuatro cuartos
	ret			;aef2
gira_el_grande:		; gira los cuatro cuartos
	ld hl,00020h		;aef3   ; el segundo cuarto de la primera mitad
	call gira_un_cuarto		;aef6
	ld hl,00060h		;aef9   ; el cuarto
	call gira_un_cuarto		;aefc
	ld hl,00000h		;aeff
	call gira_un_cuarto		;af02
	ld hl,00040h		;af05
	call gira_un_cuarto		;af08
	ld hl,00080h		;af0b
	add hl,de			;af0e   ; la postura siguiente, 128 bytes mas alla
	ex de,hl			;af0f
	ret			;af10
gira_un_cuarto:
	push de			;af11
	add hl,de			;af12
	ex de,hl			;af13
	call amplia_un_dibujo		;af14   ; amplia un caracter y lo gira en los cuatro cuartos
	pop de			;af17
	ret			;af18
escribe_ampliado:		; escribe C letras ampliadas e inclinadas
	ld (0d696h),hl		;af19   ; donde se dibuja la letra ampliada, Y
	ld hl,(0d694h)		;af1c   ; cuanto se amplia la letra
	add hl,hl			;af1f   ; por 8
	add hl,hl			;af20
	add hl,hl			;af21
	ld (0d69ah),hl		;af22   ; el salto hasta la letra siguiente
escribe_ampliado_2:
	push bc			;af25
	push de			;af26
	ld a,(iy+000h)		;af27
	inc iy		;af2a
	ld l,a			;af2c
	ld h,000h		;af2d
	add hl,hl			;af2f   ; por 8
	add hl,hl			;af30
	add hl,hl			;af31
	ld bc,(00004h)		;af32   ; las letras de la BIOS
	add hl,bc			;af36
	push hl			;af37
	pop ix		;af38
	ld (0d698h),de		;af3a   ; donde se dibuja la letra ampliada, X
	call amplia_una_letra		;af3e   ; amplia una letra
	ld hl,(0d696h)		;af41   ; donde se dibuja la letra ampliada, Y
	ld de,(0d69ah)		;af44   ; el salto hasta la letra siguiente
	add hl,de			;af48
	ld (0d696h),hl		;af49   ; donde se dibuja la letra ampliada, Y
	pop de			;af4c
	pop bc			;af4d
	dec c			;af4e
	jp nz,escribe_ampliado_2		;af4f
	ret			;af52
amplia_una_letra:		; amplia una letra
	ld b,008h		;af53   ; ocho lineas
	ld hl,(0d696h)		;af55   ; donde se dibuja la letra ampliada, Y
amplia_una_linea:
	push ix		;af58
	ld de,(0d694h)		;af5a   ; cuanto se amplia la letra
amplia_una_linea_2:
	ld a,(ix+000h)		;af5e
	push de			;af61
	ld c,008h		;af62   ; ocho columnas
	push hl			;af64
amplia_un_punto:
	push bc			;af65
	sla a		;af66
	call c,punto_ampliado		;af68   ; una raya del tamano elegido
	ld bc,(0d694h)		;af6b   ; cuanto se amplia la letra
	add hl,bc			;af6f
	pop bc			;af70
	dec c			;af71
	jr nz,amplia_un_punto		;af72
	ld hl,(0d698h)		;af74   ; donde se dibuja la letra ampliada, X
	inc hl			;af77
	ld (0d698h),hl		;af78   ; donde se dibuja la letra ampliada, X
	pop hl			;af7b
	or a			;af7c
	ld de,(0d69ch)		;af7d   ; cuanto se inclina la letra
	sbc hl,de		;af81
	pop de			;af83
	dec e			;af84
	jr nz,amplia_una_linea_2		;af85
	pop ix		;af87
	inc ix		;af89
	djnz amplia_una_linea		;af8b
	ret			;af8d
punto_ampliado:		; una raya del tamano elegido
	push af			;af8e
	push hl			;af8f
	push hl			;af90
	pop bc			;af91
	ld de,(0d698h)		;af92   ; donde se dibuja la letra ampliada, X
	ld a,(0d694h)		;af96   ; cuanto se amplia la letra
	inc a			;af99
punto_ampliado_2:
	push bc			;af9a
	push de			;af9b
	push af			;af9c
	call punto_directo_a_la_vram		;af9d   ; directo a la VRAM
	pop af			;afa0
	pop de			;afa1
	pop bc			;afa2
	inc bc			;afa3   ; una columna mas alla
	dec a			;afa4
	jr nz,punto_ampliado_2		;afa5
	pop hl			;afa7
	pop af			;afa8
	ret			;afa9
avion_de_perfil:		; dibuja un avion de perfil, de ocho por tres caracteres
	push hl			;afaa
	ld a,020h		;afab
	add a,h			;afad
	ld h,a			;afae
	ld c,008h		;afaf   ; ocho de ancho
	ld d,003h		;afb1   ; y tres de alto
	ld a,b			;afb3
	call rellena_un_rectangulo		;afb4   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	pop hl			;afb7
	push hl			;afb8
	ld c,008h		;afb9
	ld d,003h		;afbb
	ld a,000h		;afbd
	call rellena_un_rectangulo		;afbf   ; rellena un rectangulo: A, con que; C, ancho; D, alto en caracteres
	pop hl			;afc2
	push hl			;afc3
	ld bc,00008h		;afc4   ; ocho lineas: un caracter
	add hl,bc			;afc7
	ex de,hl			;afc8
	ld hl,0bdc7h		;afc9
	call copia_a_la_vram		;afcc   ; copia a la VRAM sin que moleste la interrupcion
	pop de			;afcf
	inc d			;afd0
	push de			;afd1
	ld hl,0bdcfh		;afd2
	ld bc,00038h		;afd5
	call copia_a_la_vram		;afd8   ; copia a la VRAM sin que moleste la interrupcion
	pop de			;afdb
	inc d			;afdc
	ld hl,0be07h		;afdd
	ld bc,00040h		;afe0
	jp copia_a_la_vram		;afe3   ; copia a la VRAM sin que moleste la interrupcion
aviones_del_nivel:		; dibuja tantos aviones como hay que derribar
	ld a,(0d80fh)		;afe6   ; 0, un solo MSX; 1 o 2, que jugador es este
	or a			;afe9   ; con dos MSX no salen
	ret nz			;afea
	ld hl,0ba3bh		;afeb
	ld de,(0d6f8h)		;afee   ; el nivel, menos uno
	ld d,000h		;aff2
	add hl,de			;aff4
	ld d,(hl)			;aff5
	ld a,e			;aff6
	ld e,002h		;aff7   ; uno a la vez
	cp 001h		;aff9   ; dos, desde el nivel 2
	jr c,aviones_del_nivel_2		;affb
	inc e			;affd
	dec d			;affe
	cp 005h		;afff   ; tres, desde el nivel 6
	jr c,aviones_del_nivel_2		;b001
	inc e			;b003
	dec d			;b004
aviones_del_nivel_2:
	ld hl,00900h		;b005
los_que_salen_de_entrada:
	dec e			;b008
	jr z,los_que_esperan		;b009
	ld b,015h		;b00b   ; estos, en negro
	push de			;b00d
	push hl			;b00e
	call avion_de_perfil		;b00f   ; dibuja un avion de perfil, de ocho por tres caracteres
	pop hl			;b012
	pop de			;b013
	ld a,040h		;b014   ; ocho caracteres a la derecha
	add a,l			;b016
	ld l,a			;b017
	jr los_que_salen_de_entrada		;b018
los_que_esperan:
	dec d			;b01a
	ret z			;b01b
	ld b,0f5h		;b01c   ; y los demas, en blanco
	push de			;b01e
	push hl			;b01f
	call avion_de_perfil		;b020   ; dibuja un avion de perfil, de ocho por tres caracteres
	pop hl			;b023
	pop de			;b024
	ld a,040h		;b025   ; ocho caracteres a la derecha
	add a,l			;b027
	ld l,a			;b028
	jr nc,los_que_esperan		;b029
	ld h,00ch		;b02b   ; en la fila de abajo
	jr los_que_esperan		;b02d
escribe_el_modo:		; MANUAL, SEMI-AUTO o AUTOPILOT
	ld iy,0b28dh		;b02f
	ld a,(0d80ah)		;b033   ; el piloto automatico; FFh, la demostracion
	or a			;b036   ; el automatico
	jr nz,escribe_el_modo_2		;b037
	ld iy,0b284h		;b039
	ld a,(0d80ch)		;b03d   ; el modo semiautomatico
	cp 000h		;b040   ; el semiautomatico
	jr nz,escribe_el_modo_2		;b042
	ld iy,0b27bh		;b044
escribe_el_modo_2:
	ld c,009h		;b048
	ld de,01108h		;b04a
	jp escribe_con_las_del_panel		;b04d   ; escribe C letras de (IY) con las del panel
pregunta_que_jugador:		; ARE YOU PLAYER 1 OR PLAYER 2
	ld de,01310h		;b050
	ld c,01ch		;b053   ; 28 letras
	call escribe_con_la_bios		;b055   ; escribe C letras de (IY) con las del MSX
espera_un_1_o_un_2:
	ld a,000h		;b058   ; la fila 0 del teclado
	call 00141h		;b05a   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;b05d   ; el 1
	jr z,es_el_jugador_1		;b05f
	bit 2,a		;b061   ; el 2
	jr nz,espera_un_1_o_un_2		;b063
	ld a,002h		;b065
	jr jugador_elegido		;b067
es_el_jugador_1:
	ld a,001h		;b069   ; empieza en 1
jugador_elegido:
	ld (0d80fh),a		;b06b   ; 0, un solo MSX; 1 o 2, que jugador es este
	jp dibuja_la_cabina		;b06e   ; dibuja la cabina entera

; ----------------------------------------------------------------------
; ===== EL SONIDO =====
; ----------------------------------------------------------------------
atiende_las_voces:		; avanza las tres voces
	ld de,0d63eh		;b071   ; el compas de cada voz
	ld iy,0d642h		;b074   ; cuantos compases dura cada paso del sonido
	ld ix,0d646h		;b078   ; que efecto suena en cada voz; FFh, ninguno
	ld hl,0d64ah		;b07c   ; la espera de cada voz
	ld c,000h		;b07f
	ld b,003h		;b081   ; tres voces
atiende_una_voz:
	ld a,(hl)			;b083   ; la espera de cada voz
	cp 0feh		;b084   ; quieta
	jr z,voz_siguiente		;b086
	ld a,(ix+000h)		;b088   ; que efecto suena en esta voz
	cp 0ffh		;b08b   ; callada
	jr z,voz_siguiente		;b08d
	ld a,(hl)			;b08f
	or a			;b090
	jr nz,espera_de_la_voz		;b091
	ld a,(de)			;b093
	inc a			;b094
	ld (de),a			;b095
	cp (iy+000h)		;b096   ; cuantos compases dura cada paso
	jr z,calla_la_voz		;b099
	call paso_del_sonido		;b09b   ; lee el paso siguiente de la voz
espera_de_la_voz:
	dec (hl)			;b09e
voz_siguiente:
	inc hl			;b09f
	inc ix		;b0a0
	inc iy		;b0a2
	inc de			;b0a4
	inc c			;b0a5
	dec b			;b0a6
	jr nz,atiende_una_voz		;b0a7
	ld a,006h		;b0a9   ; cada seis interrupciones
	ld (0d64eh),a		;b0ab   ; las interrupciones que faltan para atender el sonido
	ret			;b0ae
calla_la_voz:
	ld a,0ffh		;b0af   ; libre
	ld (ix+000h),a		;b0b1   ; que efecto suena en esta voz
	ld a,c			;b0b4
	add a,008h		;b0b5   ; su volumen
	ld e,000h		;b0b7   ; a cero
	call 00093h		;b0b9   ; BIOS WRTPSG - Writes data to PSG-register
	di			;b0bc
	jr voz_siguiente		;b0bd
pone_la_envolvente:		; volumen, envolvente y tono de la voz C
	push bc			;b0bf
	push de			;b0c0
	push hl			;b0c1
	ld b,000h		;b0c2
	ld hl,0d64fh		;b0c4   ; el volumen de cada voz
	add hl,bc			;b0c7
	ld a,(hl)			;b0c8   ; el volumen de cada voz
	ld e,a			;b0c9
	ld a,008h		;b0ca   ; su volumen
	add a,c			;b0cc
	call 00093h		;b0cd   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,0b264h		;b0d0
	add hl,bc			;b0d3   ; el que toca
	ld a,(hl)			;b0d4
	ld e,a			;b0d5
	ld a,00dh		;b0d6   ; la forma de la envolvente
	call 00093h		;b0d8   ; BIOS WRTPSG - Writes data to PSG-register
	di			;b0db
	ld hl,0b25ah		;b0dc
	add hl,bc			;b0df   ; el que toca
	ld a,(hl)			;b0e0
	cp 0ffh		;b0e1   ; sin tono
	jr z,envolvente_puesta		;b0e3
	ld e,a			;b0e5
	ld a,005h		;b0e6   ; el tono grueso de la voz C
	call 00093h		;b0e8   ; BIOS WRTPSG - Writes data to PSG-register
	di			;b0eb
	ld hl,0b25fh		;b0ec
	add hl,bc			;b0ef   ; el que toca
	ld a,(hl)			;b0f0
	ld e,a			;b0f1
	ld a,00ch		;b0f2   ; y el periodo de la envolvente
	call 00093h		;b0f4   ; BIOS WRTPSG - Writes data to PSG-register
	di			;b0f7
envolvente_puesta:
	pop hl			;b0f8
	pop de			;b0f9
	pop bc			;b0fa
	ret			;b0fb
paso_del_sonido:		; lee el paso siguiente de la voz
	push bc			;b0fc
	push de			;b0fd
	push hl			;b0fe
	ld a,000h		;b0ff
	ld b,a			;b101
	ld hl,0d653h		;b102   ; por que paso va cada voz
	add hl,bc			;b105
	inc (hl)			;b106   ; por que paso va cada voz
	ld a,(hl)			;b107   ; por que paso va cada voz
	ld e,a			;b108
	ld d,000h		;b109
	ld hl,0b246h		;b10b
	add hl,de			;b10e   ; el que toca
	ld a,(hl)			;b10f
	pop hl			;b110
	ld (hl),a			;b111
	push hl			;b112
	ld hl,0b241h		;b113
	add hl,de			;b116   ; el que toca
	ld a,(hl)			;b117
	push de			;b118
	ld e,a			;b119
	ld a,c			;b11a
	add a,c			;b11b   ; el registro de su tono
	call 00093h		;b11c   ; BIOS WRTPSG - Writes data to PSG-register
	di			;b11f
	pop de			;b120
	push af			;b121
	ld hl,0b23ch		;b122
	add hl,de			;b125   ; el que toca
	ld a,(hl)			;b126
	ld e,a			;b127
	pop af			;b128
	inc a			;b129
	call 00093h		;b12a   ; BIOS WRTPSG - Writes data to PSG-register
	di			;b12d
	pop hl			;b12e
	pop de			;b12f
	pop bc			;b130
	ld a,(de)			;b131
	or a			;b132   ; el primer paso lleva tambien la envolvente
	jr z,pone_la_envolvente		;b133   ; volumen, envolvente y tono de la voz C
	ret			;b135
calla_todo:		; calla las tres voces
	di			;b136
	ld a,0ffh		;b137
	ld ix,0d646h		;b139   ; que efecto suena en cada voz; FFh, ninguno
	ld (ix+000h),a		;b13d   ; el efecto de la voz A
	ld (ix+001h),a		;b140   ; el efecto de la voz B
	ld (ix+002h),a		;b143   ; el efecto de la voz C
	ld e,000h		;b146   ; volumen cero
	ld a,008h		;b148   ; la voz A
	call 00093h		;b14a   ; BIOS WRTPSG - Writes data to PSG-register
	di			;b14d
	ld a,009h		;b14e   ; la voz B
	ld e,000h		;b150
	call 00093h		;b152   ; BIOS WRTPSG - Writes data to PSG-register
	di			;b155
	ld a,00ah		;b156   ; la voz C
	ld e,000h		;b158
	call 00093h		;b15a   ; BIOS WRTPSG - Writes data to PSG-register
	ei			;b15d
	ret			;b15e
calla_un_efecto:		; calla el efecto A, si suena
	ld e,003h		;b15f   ; las tres voces
	ld hl,0d646h		;b161   ; que efecto suena en cada voz; FFh, ninguno
calla_un_efecto_2:
	cp (hl)			;b164   ; que efecto suena en cada voz; FFh, ninguno
	jr z,calla_un_efecto_3		;b165
	inc hl			;b167
	dec e			;b168
	jr nz,calla_un_efecto_2		;b169
	ret			;b16b
calla_un_efecto_3:
	ld a,003h		;b16c
	sub e			;b16e
	add a,008h		;b16f
	ld e,000h		;b171
	ld (hl),0ffh		;b173   ; libre
	di			;b175
	call 00093h		;b176   ; BIOS WRTPSG - Writes data to PSG-register
	ei			;b179
	ret			;b17a
suena:		; hace sonar el efecto A, de 0 a 4
	push hl			;b17b
	push de			;b17c
	push bc			;b17d
	push ix		;b17e
	push iy		;b180
	or a			;b182   ; el pitido va por su voz
	jr z,suena_el_pitido		;b183
	call cabe_en_la_voz_b		;b185
	jp suena_2		;b188
suena_el_pitido:
	call cabe_en_la_voz_a		;b18b
suena_2:
	cp 0ffh		;b18e   ; suena otro mas importante
	jr z,suena_3		;b190
	push af			;b192
	di			;b193
	ld d,000h		;b194
	ld hl,0d646h		;b196   ; que efecto suena en cada voz; FFh, ninguno
	add hl,de			;b199
	ld (hl),a			;b19a   ; que efecto suena en cada voz; FFh, ninguno
	ld hl,0d63eh		;b19b   ; el compas de cada voz
	add hl,de			;b19e
	ld a,0ffh		;b19f   ; empieza en el compas cero
	ld (hl),a			;b1a1   ; el compas de cada voz
	pop af			;b1a2
	ld c,a			;b1a3
	ld b,000h		;b1a4
	ld hl,0b24bh		;b1a6
	add hl,bc			;b1a9   ; el que toca
	ld a,(hl)			;b1aa
	ld hl,0d642h		;b1ab   ; cuantos compases dura cada paso del sonido
	add hl,de			;b1ae
	ld (hl),a			;b1af   ; cuantos compases dura cada paso del sonido
	ld hl,0d64ah		;b1b0   ; la espera de cada voz
	add hl,de			;b1b3
	ld a,000h		;b1b4   ; sin espera
	ld (hl),a			;b1b6   ; la espera de cada voz
	ld hl,0b250h		;b1b7
	add hl,bc			;b1ba   ; el que toca
	ld a,(hl)			;b1bb
	ld hl,0d64fh		;b1bc   ; el volumen de cada voz
	add hl,de			;b1bf
	ld (hl),a			;b1c0   ; el volumen de cada voz
	ld hl,0b255h		;b1c1
	add hl,bc			;b1c4   ; el que toca
	ld a,(hl)			;b1c5
	dec a			;b1c6   ; por que paso empieza
	ld hl,0d653h		;b1c7   ; por que paso va cada voz
	add hl,de			;b1ca
	ld (hl),a			;b1cb   ; por que paso va cada voz
	ei			;b1cc
suena_3:
	pop iy		;b1cd   ; todo como estaba
	pop ix		;b1cf
	pop bc			;b1d1
	pop de			;b1d2
	pop hl			;b1d3
	ret			;b1d4
prepara_el_sonido:		; prepara el PSG y otra vez el gancho
	call 00090h		;b1d5   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	call calla_todo		;b1d8   ; calla las tres voces
	di			;b1db
	ld hl,0fda2h		;b1dc
	ld de,084eah		;b1df
	ld a,d			;b1e2
	dec hl			;b1e3
	ld (hl),a			;b1e4
	ld a,e			;b1e5
	dec hl			;b1e6
	ld (hl),a			;b1e7
	ld a,0c3h		;b1e8   ; un JP
	dec hl			;b1ea
	ld (hl),a			;b1eb
	ei			;b1ec
	ld a,004h		;b1ed   ; empieza en 4
	ld (0d64eh),a		;b1ef   ; las interrupciones que faltan para atender el sonido
	ld a,007h		;b1f2
	call 00096h		;b1f4   ; BIOS RDPSG - Reads value from PSG-register
	and 0c0h		;b1f7   ; los puertos no se tocan
	or 00ch		;b1f9   ; tono en A y B, ruido en las tres
	ld e,a			;b1fb
	ld a,007h		;b1fc   ; que voces suenan, y cual lleva ruido
	call 00093h		;b1fe   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,010h		;b201
	ld a,00bh		;b203   ; el periodo de la envolvente, parte fina
	call 00093h		;b205   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,001h		;b208
	ld a,00ch		;b20a   ; periodo de la envolvente
	call 00093h		;b20c   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,009h		;b20f
	ld a,00dh		;b211   ; forma de la envolvente
	call 00093h		;b213   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,000h		;b216
	ld a,006h		;b218   ; el periodo del ruido
	call 00093h		;b21a   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;b21d
cabe_en_la_voz_a:
	ld hl,0d646h		;b21e   ; que efecto suena en cada voz; FFh, ninguno
	cp (hl)			;b221   ; que efecto suena en cada voz; FFh, ninguno
	jr z,si_cabe_en_la_a		;b222
	jr nc,no_cabe_en_la_a		;b224
si_cabe_en_la_a:
	ld e,000h		;b226
	ret			;b228
no_cabe_en_la_a:
	ld a,0ffh		;b229
	ld e,a			;b22b
	ret			;b22c
cabe_en_la_voz_b:
	ld hl,0d647h		;b22d   ; que efecto suena en la segunda voz
	cp (hl)			;b230   ; que efecto suena en la segunda voz
	jr z,si_cabe_en_la_b		;b231
	jr nc,no_cabe_en_la_b		;b233
si_cabe_en_la_b:
	ld e,001h		;b235
	ret			;b237
no_cabe_en_la_b:
	ld a,0ffh		;b238
	ld e,a			;b23a
	ret			;b23b

; ----------------------------------------------------------------------
; DATOS sonido_tono_grueso: Un byte por paso: el registro alto del tono
;   0xb23c..0xb241  (5 bytes)
DATA_sonido_tono_grueso:
	defb 001h,000h,001h,000h,05dh	; b23c

; ----------------------------------------------------------------------
; DATOS sonido_tono_fino: Un byte por paso: el registro bajo del tono
;   0xb241..0xb246  (5 bytes)
DATA_sonido_tono_fino:
	defb 040h,000h,000h,000h,000h	; b241

; ----------------------------------------------------------------------
; DATOS sonido_espera: Un byte por paso: cuanto dura
;   0xb246..0xb24b  (5 bytes)
DATA_sonido_espera:
	defb 003h,014h,005h,050h,005h	; b246

; ----------------------------------------------------------------------
; DATOS sonido_compas: Un byte por efecto: cuantos compases por paso
;   0xb24b..0xb250  (5 bytes)
DATA_sonido_compas:
	defb 001h,001h,001h,001h,001h	; b24b

; ----------------------------------------------------------------------
; DATOS sonido_volumen: Un byte por efecto: el volumen, o la envolvente
;   0xb250..0xb255  (5 bytes)
DATA_sonido_volumen:
	defb 00bh,00fh,01dh,019h,019h	; b250

; ----------------------------------------------------------------------
; DATOS sonido_primer_paso: Un byte por efecto: por que paso empieza
;   0xb255..0xb25a  (5 bytes)
DATA_sonido_primer_paso:
	defb 000h,001h,002h,003h,004h	; b255

; ----------------------------------------------------------------------
; DATOS sonido_tono_c: Un byte por efecto: el tono grueso de la voz C; FFh, no
;   se toca
;   0xb25a..0xb25f  (5 bytes)
DATA_sonido_tono_c:
	defb 0ffh,010h,001h,000h,05dh	; b25a

; ----------------------------------------------------------------------
; DATOS sonido_envolvente: Un byte por efecto: el periodo de la envolvente
;   0xb25f..0xb264  (5 bytes)
DATA_sonido_envolvente:
	defb 0ffh,030h,001h,045h,001h	; b25f

; ----------------------------------------------------------------------
; DATOS sonido_forma: Un byte por efecto: la forma de la envolvente
;   0xb264..0xb269  (5 bytes)
DATA_sonido_forma:
	defb 000h,009h,009h,00ch,009h	; b264

; ----------------------------------------------------------------------
; DATOS dedicatoria: I, un corazon y AK: sale con CTRL, SHIFT y los dos puntos
;   0xb269..0xb272  (9 bytes)
DATA_dedicatoria:
	defb 000h,049h,000h,081h,000h,041h,04bh,000h,000h	; b269  .I...AK..

; ----------------------------------------------------------------------
; DATOS sin_uso_2: Nueve espacios que no lee nadie
;   0xb272..0xb27b  (9 bytes)
DATA_sin_uso_2:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h	; b272           

; ----------------------------------------------------------------------
; DATOS texto_manual: MANUAL
;   0xb27b..0xb284  (9 bytes)
DATA_texto_manual:
	defb 00dh,001h,00eh,015h,001h,00ch,000h,000h,000h	; b27b  .........

; ----------------------------------------------------------------------
; DATOS texto_semiauto: SEMI-AUTO
;   0xb284..0xb28d  (9 bytes)
DATA_texto_semiauto:
	defb 013h,005h,00dh,009h,01bh,001h,015h,014h,00fh	; b284  .........

; ----------------------------------------------------------------------
; DATOS texto_autopilot: AUTOPILOT
;   0xb28d..0xb296  (9 bytes)
DATA_texto_autopilot:
	defb 001h,015h,014h,00fh,010h,009h,00ch,00fh,014h	; b28d  .........

; ----------------------------------------------------------------------
; DATOS texto_ready: READY
;   0xb296..0xb29f  (9 bytes)
DATA_texto_ready:
	defb 012h,005h,001h,004h,019h,000h,000h,000h,000h	; b296  .........

; ----------------------------------------------------------------------
; DATOS texto_change: CHANGE
;   0xb29f..0xb2a8  (9 bytes)
DATA_texto_change:
	defb 003h,008h,001h,00eh,007h,005h,000h,000h,000h	; b29f  .........

; ----------------------------------------------------------------------
; DATOS texto_canon: El canon de 20 milimetros: 20 MM GUN
;   0xb2a8..0xb2b1  (9 bytes)
DATA_texto_canon:
	defb 020h,01eh,000h,00dh,00dh,000h,007h,015h,00eh	; b2a8   ........

; ----------------------------------------------------------------------
; DATOS texto_missiles: MISSILES
;   0xb2b1..0xb2ba  (9 bytes)
DATA_texto_missiles:
	defb 00dh,009h,013h,013h,009h,00ch,005h,013h,000h	; b2b1  .........

; ----------------------------------------------------------------------
; DATOS texto_look_down: LOOK-DOWN
;   0xb2ba..0xb2c3  (9 bytes)
DATA_texto_look_down:
	defb 00ch,00fh,00fh,00bh,01bh,004h,00fh,017h,00eh	; b2ba  .........

; ----------------------------------------------------------------------
; DATOS texto_look_up: LOOK-UP
;   0xb2c3..0xb2cc  (9 bytes)
DATA_texto_look_up:
	defb 00ch,00fh,00fh,00bh,000h,01bh,000h,015h,010h	; b2c3  .........

; ----------------------------------------------------------------------
; DATOS texto_radar: RADAR
;   0xb2cc..0xb2d5  (9 bytes)
DATA_texto_radar:
	defb 012h,001h,004h,001h,012h,000h,000h,000h,000h	; b2cc  .........

; ----------------------------------------------------------------------
; DATOS texto_sc: SC: y seis espacios, la puntuacion
;   0xb2d5..0xb2de  (9 bytes)
DATA_texto_sc:
	defb 020h,053h,043h,03ah,020h,020h,020h,020h,020h	; b2d5   SC:     

; ----------------------------------------------------------------------
; DATOS letras_del_panel: Treinta caracteres de ocho bytes: el espacio, de la
;   A a la Z, el guion y dos mas
;   0xb2de..0xb3ce  (240 bytes)
DATA_letras_del_panel:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0fch,084h,084h,0fch,084h,084h,084h,000h	; b2de  ................
	defb 0f0h,090h,090h,0fch,084h,084h,0fch,000h,0fch,084h,080h,080h,080h,084h,0fch,000h	; b2ee  ................
	defb 0fch,024h,024h,024h,024h,024h,0fch,000h,0fch,080h,080h,0f0h,080h,080h,0fch,000h	; b2fe  .$$$$$..........
	defb 0fch,080h,080h,0f0h,080h,080h,080h,000h,0f8h,080h,080h,080h,084h,084h,0fch,000h	; b30e  ................
	defb 080h,080h,080h,0fch,084h,084h,084h,000h,038h,010h,010h,010h,010h,010h,038h,000h	; b31e  ........8.....8.
	defb 004h,004h,004h,004h,004h,084h,0fch,000h,090h,090h,090h,0fch,084h,084h,084h,000h	; b32e  ................
	defb 080h,080h,080h,080h,080h,080h,0fch,000h,0fch,0a4h,0a4h,0a4h,0a4h,084h,084h,000h	; b33e  ................
	defb 0e4h,0a4h,0a4h,0a4h,0a4h,0a4h,0bch,000h,0f8h,088h,0a8h,0a8h,0a8h,088h,0f8h,000h	; b34e  ................
	defb 0fch,084h,084h,0fch,080h,080h,080h,000h,0fch,084h,084h,084h,094h,094h,0fch,000h	; b35e  ................
	defb 0fch,084h,084h,0fch,090h,090h,090h,000h,0fch,080h,080h,0fch,004h,004h,0fch,000h	; b36e  ................
	defb 0fch,010h,010h,010h,010h,010h,010h,000h,084h,084h,084h,084h,084h,084h,0fch,000h	; b37e  ................
	defb 088h,088h,088h,088h,088h,050h,020h,000h,084h,084h,0a4h,0a4h,0a4h,0a4h,0fch,000h	; b38e  .....P .........
	defb 088h,088h,050h,020h,050h,088h,088h,000h,084h,084h,084h,0fch,020h,020h,020h,000h	; b39e  ..P P.......   .
	defb 0fch,004h,004h,0fch,080h,080h,0fch,000h,000h,000h,000h,0fch,000h,000h,000h,000h	; b3ae  ................
	defb 001h,003h,03bh,033h,023h,003h,07fh,0ffh,038h,07ch,0fah,0e2h,0e2h,044h,038h,000h	; b3be  ..;3#...8|...D8.

; ----------------------------------------------------------------------
; DATOS cifras_del_panel: Diez cifras de ocho bytes
;   0xb3ce..0xb41e  (80 bytes)
DATA_cifras_del_panel:
	defb 0fch,084h,084h,084h,084h,084h,0fch,000h,010h,010h,010h,010h,010h,010h,010h,000h	; b3ce  ................
	defb 0f8h,004h,004h,078h,080h,080h,0fch,000h,0fch,004h,004h,03ch,004h,004h,0fch,000h	; b3de  ...x.......<....
	defb 084h,084h,084h,0fch,004h,004h,004h,000h,0fch,080h,080h,0f8h,004h,004h,0f8h,000h	; b3ee  ................
	defb 080h,080h,080h,0fch,084h,084h,0fch,000h,0f8h,008h,008h,008h,008h,008h,008h,000h	; b3fe  ................
	defb 0fch,084h,084h,0fch,084h,084h,0fch,000h,0fch,084h,084h,0fch,004h,004h,004h,000h	; b40e  ................

; ----------------------------------------------------------------------
; DATOS signos_del_panel: Seis caracteres: flechas, el tornillo y la trama
;   0xb41e..0xb44e  (48 bytes)
DATA_signos_del_panel:
	defb 000h,018h,078h,0c0h,078h,018h,000h,000h,000h,018h,01eh,003h,01eh,018h,000h,000h	; b41e  ..x.x...........
	defb 001h,003h,002h,004h,004h,000h,000h,000h,082h,039h,04ch,055h,064h,039h,082h,055h	; b42e  .........9LUd9.U
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h,000h,000h,000h,000h,000h,000h,000h,000h	; b43e  .U.U.U.U........

; ----------------------------------------------------------------------
; DATOS letras_arm: Dos caracteres: ARM, en pequeno
;   0xb44e..0xb45e  (16 bytes)
DATA_letras_arm:
	defb 063h,092h,0f3h,092h,092h,000h,000h,000h,0dfh,055h,0d5h,095h,091h,000h,000h,000h	; b44e  c........U......

; ----------------------------------------------------------------------
; DATOS escala_de_altitud: Ciento tres numeros de tres cifras, de mayor a
;   menor
;   0xb45e..0xb593  (309 bytes)
DATA_escala_de_altitud:
	defb 03fh,03fh,03fh,030h,030h,03fh,030h,035h,03fh,031h,030h,03fh,031h,035h,03fh,032h	; b45e  ???00?05?10?15?2
	defb 030h,03fh,032h,035h,03fh,033h,030h,03fh,033h,035h,03fh,034h,030h,03fh,034h,035h	; b46e  0?25?30?35?40?45
	defb 03fh,035h,030h,03fh,035h,035h,03fh,036h,030h,03fh,036h,035h,03fh,037h,030h,03fh	; b47e  ?50?55?60?65?70?
	defb 037h,035h,03fh,038h,030h,03fh,038h,035h,03fh,039h,030h,03fh,039h,035h,03fh,031h	; b48e  75?80?85?90?95?1
	defb 030h,030h,031h,030h,035h,031h,031h,030h,031h,031h,035h,031h,032h,030h,031h,032h	; b49e  0010511011512012
	defb 035h,031h,033h,030h,031h,033h,035h,031h,034h,030h,031h,034h,035h,031h,035h,030h	; b4ae  5130135140145150
	defb 031h,035h,035h,031h,036h,030h,031h,036h,035h,031h,037h,030h,031h,037h,035h,031h	; b4be  1551601651701751
	defb 038h,030h,031h,038h,035h,031h,039h,030h,031h,039h,035h,032h,030h,030h,032h,030h	; b4ce  8018519019520020
	defb 035h,032h,031h,030h,032h,031h,035h,032h,032h,030h,032h,032h,035h,032h,033h,030h	; b4de  5210215220225230
	defb 032h,033h,035h,032h,034h,030h,032h,034h,035h,032h,035h,030h,032h,035h,035h,032h	; b4ee  2352402452502552
	defb 036h,030h,032h,036h,035h,032h,037h,030h,032h,037h,035h,032h,038h,030h,032h,038h	; b4fe  6026527027528028
	defb 035h,032h,039h,030h,032h,039h,035h,033h,030h,030h,033h,030h,035h,033h,031h,030h	; b50e  5290295300305310
	defb 033h,031h,035h,033h,032h,030h,033h,032h,035h,033h,033h,030h,033h,033h,035h,033h	; b51e  3153203253303353
	defb 034h,030h,033h,034h,035h,033h,035h,030h,033h,035h,035h,033h,036h,030h,033h,036h	; b52e  4034535035536036
	defb 035h,033h,037h,030h,033h,037h,035h,033h,038h,030h,033h,038h,035h,033h,039h,030h	; b53e  5370375380385390
	defb 033h,039h,035h,034h,030h,030h,034h,030h,035h,034h,031h,030h,034h,031h,035h,034h	; b54e  3954004054104154
	defb 032h,030h,034h,032h,035h,034h,033h,030h,034h,033h,035h,034h,034h,030h,034h,034h	; b55e  2042543043544044
	defb 035h,034h,035h,030h,034h,035h,035h,034h,036h,030h,034h,036h,035h,034h,037h,030h	; b56e  5450455460465470
	defb 034h,037h,035h,034h,038h,030h,034h,038h,035h,034h,039h,030h,035h,030h,030h,035h	; b57e  4754804854905005
	defb 030h,035h,035h,031h,030h	; b58e

; ----------------------------------------------------------------------
; DATOS escala_de_velocidad: Treinta y dos numeros de cuatro cifras
;   0xb593..0xb613  (128 bytes)
DATA_escala_de_velocidad:
	defb 03fh,03fh,03fh,03fh,03fh,03fh,030h,030h,03fh,03fh,035h,030h,03fh,031h,030h,030h	; b593  ??????00??50?100
	defb 03fh,031h,035h,030h,03fh,032h,030h,030h,03fh,032h,035h,030h,03fh,033h,030h,030h	; b5a3  ?150?200?250?300
	defb 03fh,033h,035h,030h,03fh,034h,030h,030h,03fh,034h,035h,030h,03fh,035h,030h,030h	; b5b3  ?350?400?450?500
	defb 03fh,035h,035h,030h,03fh,036h,030h,030h,03fh,036h,035h,030h,03fh,037h,030h,030h	; b5c3  ?550?600?650?700
	defb 03fh,037h,035h,030h,03fh,038h,030h,030h,03fh,038h,035h,030h,03fh,039h,030h,030h	; b5d3  ?750?800?850?900
	defb 03fh,039h,035h,030h,031h,030h,030h,030h,031h,030h,035h,030h,031h,031h,030h,030h	; b5e3  ?950100010501100
	defb 031h,031h,035h,030h,031h,032h,030h,030h,031h,032h,035h,030h,031h,033h,030h,030h	; b5f3  1150120012501300
	defb 031h,033h,035h,030h,031h,034h,030h,030h,031h,034h,035h,030h,031h,035h,030h,030h	; b603  1350140014501500

; ----------------------------------------------------------------------
; DATOS escala_del_rumbo: Cuarenta y dos numeros de tres cifras, de 340 a 20
;   0xb613..0xb691  (126 bytes)
DATA_escala_del_rumbo:
	defb 033h,035h,030h,033h,036h,030h,030h,031h,030h,030h,032h,030h,030h,033h,030h,030h	; b613  3503600100200300
	defb 034h,030h,030h,035h,030h,030h,036h,030h,030h,037h,030h,030h,038h,030h,030h,039h	; b623  4005006007008009
	defb 030h,031h,030h,030h,031h,031h,030h,031h,032h,030h,031h,033h,030h,031h,034h,030h	; b633  0100110120130140
	defb 031h,035h,030h,031h,036h,030h,031h,037h,030h,031h,038h,030h,031h,039h,030h,032h	; b643  1501601701801902
	defb 030h,030h,032h,031h,030h,032h,032h,030h,032h,033h,030h,032h,034h,030h,032h,035h	; b653  0021022023024025
	defb 030h,032h,036h,030h,032h,037h,030h,032h,038h,030h,032h,039h,030h,033h,030h,030h	; b663  0260270280290300
	defb 033h,031h,030h,033h,032h,030h,033h,033h,030h,033h,034h,030h,033h,035h,030h,033h	; b673  3103203303403503
	defb 036h,030h,030h,031h,030h,030h,032h,030h,030h,033h,030h,030h,034h,030h	; b683  60010020030040

; ----------------------------------------------------------------------
; DATOS puntos_de_un_byte: 80h, 40h, 20h... el punto de cada columna
;   0xb691..0xb699  (8 bytes)
DATA_puntos_de_un_byte:
	defb 080h,040h,020h,010h,008h,004h,002h,001h	; b691  .@ .....

; ----------------------------------------------------------------------
; DATOS enemigo_pequeno_1: Tres posturas, de 8 por 8 en cuatro tamanos
;   0xb699..0xb759  (192 bytes)
DATA_enemigo_pequeno_1:
	defb 000h,000h,000h,004h,004h,004h,004h,005h,0ffh,00eh,034h,000h,000h,000h,000h,000h	; b699  ..........4.....
	defb 000h,000h,000h,020h,020h,020h,020h,0a0h,0ffh,070h,02ch,000h,000h,000h,000h,000h	; b6a9  ...    ..p,.....
	defb 000h,000h,002h,003h,000h,000h,020h,031h,019h,007h,007h,007h,00ah,014h,020h,040h	; b6b9  ...... 1...... @
	defb 000h,002h,006h,008h,090h,074h,078h,0f0h,080h,000h,000h,000h,000h,000h,000h,000h	; b6c9  .....tx.........
	defb 000h,000h,000h,000h,001h,003h,007h,00fh,03fh,07bh,0e7h,008h,000h,000h,000h,000h	; b6d9  ........?{......
	defb 000h,000h,000h,000h,080h,0c0h,0e0h,0f0h,0fch,0deh,0e7h,010h,000h,000h,000h,000h	; b6e9  ................
	defb 000h,000h,000h,018h,01fh,00fh,00fh,00fh,007h,00fh,00eh,00ch,019h,018h,010h,000h	; b6f9  ................
	defb 000h,000h,000h,00eh,07ch,0f0h,0e0h,0c0h,090h,0f0h,0e0h,0c0h,080h,000h,000h,000h	; b709  ....|...........
	defb 000h,000h,000h,004h,004h,005h,0dfh,07fh,01fh,007h,003h,001h,001h,000h,000h,000h	; b719  ................
	defb 000h,000h,000h,020h,020h,0a0h,0fbh,0feh,0f8h,0e0h,0c0h,080h,080h,000h,000h,000h	; b729  ...  ...........
	defb 000h,000h,004h,002h,001h,023h,017h,00fh,01fh,01fh,03fh,078h,000h,000h,000h,000h	; b739  .....#....?x....
	defb 000h,010h,030h,0f0h,0f0h,0e0h,0e0h,0e0h,0e0h,0f0h,0f0h,078h,018h,000h,000h,000h	; b749  ..0........x....

; ----------------------------------------------------------------------
; DATOS tabla_del_seno: Sesenta y tres bytes: un cuarto de vuelta
;   0xb759..0xb798  (63 bytes)
DATA_tabla_del_seno:
	defb 000h,006h,00ch,012h,019h,01fh,025h,02bh,031h,038h,03eh,044h,04ah,050h,056h,05ch	; b759  ......%+18>DJPV\
	defb 062h,067h,06dh,073h,079h,07eh,084h,089h,08eh,093h,098h,09dh,0a2h,0a7h,0ach,0b0h	; b769  bgmsy~..........
	defb 0b5h,0b9h,0beh,0c1h,0c6h,0c9h,0ceh,0d1h,0d5h,0d8h,0dch,0dfh,0e2h,0e5h,0e7h,0eah	; b779  ................
	defb 0ech,0efh,0f1h,0f3h,0f5h,0f7h,0f8h,0fah,0fbh,0fch,0fdh,0feh,0ffh,0ffh,0ffh	; b789  ...............

; ----------------------------------------------------------------------
; DATOS final_del_seno: 255, el valor mas alto
;   0xb798..0xb799  (1 bytes)
DATA_final_del_seno:
	defb 0ffh	; b798

; ----------------------------------------------------------------------
; DATOS acelera_con_el_mando: Nueve bytes: lo que cambia la velocidad segun la
;   direccion del mando 2; con el bit 7, frena
;   0xb799..0xb7a2  (9 bytes)
DATA_acelera_con_el_mando:
	defb 000h,0feh,0ffh,000h,002h,005h,002h,000h,0ffh	; b799  .........

; ----------------------------------------------------------------------
; DATOS mira_del_canon_1: Cuatro caracteres, la parte de arriba del punto de
;   mira del canon
;   0xb7a2..0xb7c2  (32 bytes)
DATA_mira_del_canon_1:
	defb 000h,000h,003h,004h,008h,014h,022h,021h,01fh,0e1h,001h,001h,000h,000h,000h,000h	; b7a2  ......"!........
	defb 0f0h,00eh,001h,000h,000h,000h,000h,001h,000h,000h,080h,040h,020h,050h,088h,008h	; b7b2  ...........@ P..

; ----------------------------------------------------------------------
; DATOS mira_del_canon_2: Lado izquierdo
;   0xb7c2..0xb7da  (24 bytes)
DATA_mira_del_canon_2:
	defb 040h,040h,040h,080h,080h,080h,080h,0f0h,000h,000h,000h,000h,000h,000h,000h,001h	; b7c2  @@@.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b7d2  ........

; ----------------------------------------------------------------------
; DATOS mira_del_canon_3: Lado derecho
;   0xb7da..0xb7e2  (8 bytes)
DATA_mira_del_canon_3:
	defb 004h,004h,004h,002h,002h,002h,002h,01eh	; b7da  ........

; ----------------------------------------------------------------------
; DATOS mira_del_canon_4: Lado izquierdo, mas abajo
;   0xb7e2..0xb7fa  (24 bytes)
DATA_mira_del_canon_4:
	defb 080h,080h,080h,080h,040h,040h,040h,021h,000h,000h,000h,000h,000h,000h,000h,000h	; b7e2  ....@@@!........
	defb 000h,000h,000h,000h,000h,000h,000h,001h	; b7f2  ........

; ----------------------------------------------------------------------
; DATOS mira_del_canon_5: Lado derecho, mas abajo
;   0xb7fa..0xb802  (8 bytes)
DATA_mira_del_canon_5:
	defb 002h,002h,002h,002h,004h,004h,004h,008h	; b7fa  ........

; ----------------------------------------------------------------------
; DATOS mira_del_canon_6: Cuatro caracteres, la parte de abajo
;   0xb802..0xb822  (32 bytes)
DATA_mira_del_canon_6:
	defb 022h,014h,008h,004h,003h,000h,000h,000h,000h,000h,000h,001h,001h,0e1h,01fh,000h	; b802  "...............
	defb 000h,000h,000h,000h,001h,00eh,0f0h,000h,088h,050h,020h,040h,080h,000h,000h,000h	; b812  .........P @....

; ----------------------------------------------------------------------
; DATOS cuantas_veces_cada_angulo: El arcotangente comprimido: cuantas
;   entradas seguidas vale 0, 1, 2...
;   0xb822..0xb843  (33 bytes)
DATA_cuantas_veces_cada_angulo:
	defb 003h,006h,007h,006h,006h,007h,007h,006h,006h,007h,006h,007h,007h,007h,007h,007h	; b822  ................
	defb 008h,007h,008h,008h,008h,008h,009h,009h,009h,009h,00ah,00ah,00ah,00bh,00ch,00ch	; b832  ................
	defb 006h	; b842

; ----------------------------------------------------------------------
; DATOS esfera_1: La esfera del radar, primera fila
;   0xb843..0xb863  (32 bytes)
DATA_esfera_1:
	defb 000h,000h,003h,007h,00fh,01fh,03fh,03fh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b843  ......??........
	defb 0f8h,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,080h,0c0h,0e0h,0f0h,0f8h,0f8h	; b853  ................

; ----------------------------------------------------------------------
; DATOS esfera_2: Segunda fila
;   0xb863..0xb883  (32 bytes)
DATA_esfera_2:
	defb 07fh,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0e7h,0cfh,0dfh,0bfh,0bfh,0bfh	; b863  ................
	defb 0ffh,03fh,0cfh,0e7h,0f7h,0fbh,0fbh,0fbh,0fch,0fch,0fch,0feh,0feh,0feh,0feh,0feh	; b873  .?..............

; ----------------------------------------------------------------------
; DATOS esfera_3: Tercera fila
;   0xb883..0xb8a3  (32 bytes)
DATA_esfera_3:
	defb 0ffh,0ffh,0ffh,0ffh,07fh,07fh,07fh,03fh,0bfh,0bfh,0dfh,0cfh,0e7h,0f8h,0ffh,0ffh	; b883  .......?........
	defb 0fbh,0fbh,0f7h,0e7h,0cfh,03fh,0ffh,0ffh,0feh,0feh,0feh,0feh,0fch,0fch,0fch,0f8h	; b893  .....?..........

; ----------------------------------------------------------------------
; DATOS esfera_4: Cuarta fila
;   0xb8a3..0xb8c3  (32 bytes)
DATA_esfera_4:
	defb 03fh,01fh,00fh,007h,003h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,01fh,000h	; b8a3  ?...............
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0f0h,000h,0f8h,0f0h,0e0h,0c0h,080h,000h,000h,000h	; b8b3  ................

; ----------------------------------------------------------------------
; DATOS sprite_de_la_mira: Un circulo de 16 por 16
;   0xb8c3..0xb8e3  (32 bytes)
DATA_sprite_de_la_mira:
	defb 003h,00ch,010h,020h,040h,040h,080h,080h,080h,080h,040h,040h,020h,010h,00ch,003h	; b8c3  ... @@....@@ ...
	defb 0c0h,030h,008h,004h,002h,002h,001h,001h,001h,001h,002h,002h,004h,008h,030h,0c0h	; b8d3  .0............0.

; ----------------------------------------------------------------------
; DATOS firma: NEXA CORPORATION / F16 SIMULATOR / BY LES WATTS: no lo lee
;   nadie
;   0xb8e3..0xb90e  (43 bytes)
DATA_firma:
	defb 04eh,045h,058h,041h,020h,043h,04fh,052h,050h,04fh,052h,041h,054h,049h,04fh,04eh	; b8e3  NEXA CORPORATION
	defb 053h,046h,031h,036h,020h,053h,049h,04dh,055h,04ch,041h,054h,04fh,052h,042h,059h	; b8f3  SF16 SIMULATORBY
	defb 020h,020h,04ch,045h,053h,020h,057h,041h,054h,054h,053h	; b903    LES WATTS

; ----------------------------------------------------------------------
; DATOS texto_game_over: GAME OVER, YOU SCORED y POINTS
;   0xb90e..0xb929  (27 bytes)
DATA_texto_game_over:
	defb 047h,041h,04dh,045h,020h,04fh,056h,045h,052h,059h,04fh,055h,020h,053h,043h,04fh	; b90e  GAME OVERYOU SCO
	defb 052h,045h,044h,020h,020h,050h,04fh,049h,04eh,054h,053h	; b91e  RED  POINTS

; ----------------------------------------------------------------------
; DATOS enemigo_pequeno_2: Otras tres posturas
;   0xb929..0xb9e9  (192 bytes)
DATA_enemigo_pequeno_2:
	defb 000h,000h,000h,000h,000h,002h,002h,002h,01fh,003h,004h,000h,000h,000h,000h,000h	; b929  ................
	defb 000h,000h,000h,000h,000h,020h,020h,0a0h,0fch,060h,010h,000h,000h,000h,000h,000h	; b939  .....  ..`......
	defb 000h,000h,000h,000h,001h,000h,004h,003h,003h,005h,008h,000h,000h,000h,000h,000h	; b949  ................
	defb 000h,000h,000h,010h,020h,0c0h,0e0h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; b959  .... ...........
	defb 000h,000h,000h,000h,000h,001h,001h,003h,00fh,01eh,003h,000h,000h,000h,000h,000h	; b969  ................
	defb 000h,000h,000h,000h,000h,080h,080h,0c0h,0f0h,0b8h,0c0h,000h,000h,000h,000h,000h	; b979  ................
	defb 000h,000h,000h,000h,000h,006h,007h,003h,003h,003h,003h,006h,004h,000h,000h,000h	; b989  ................
	defb 000h,000h,000h,000h,000h,018h,0f0h,0e0h,0c0h,0f0h,060h,040h,000h,000h,000h,000h	; b999  ..........`@....
	defb 000h,000h,000h,000h,000h,002h,002h,01fh,007h,003h,001h,000h,000h,000h,000h,000h	; b9a9  ................
	defb 000h,000h,000h,000h,000h,040h,040h,0f8h,0e0h,0c0h,080h,000h,000h,000h,000h,000h	; b9b9  .....@@.........
	defb 000h,000h,000h,000h,002h,001h,009h,007h,007h,00fh,018h,000h,000h,000h,000h,000h	; b9c9  ................
	defb 000h,000h,000h,020h,060h,0c0h,0c0h,0c0h,0c0h,0e0h,060h,000h,000h,000h,000h,000h	; b9d9  ... `.....`.....

; ----------------------------------------------------------------------
; DATOS sprite_del_punto: Una cruz de tres puntos: el enemigo lejano
;   0xb9e9..0xba09  (32 bytes)
DATA_sprite_del_punto:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h	; b9e9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,080h,0c0h,080h,000h,000h,000h,000h,000h,000h	; b9f9  ................

; ----------------------------------------------------------------------
; DATOS altitud_maxima: Por nivel, hasta donde suben los enemigos
;   0xba09..0xba1d  (20 bytes)
DATA_altitud_maxima:
	defb 000h,007h,050h,007h,0a0h,007h,000h,008h,060h,008h,0b0h,008h,020h,009h,040h,00ah	; ba09  ..P.....`... .@.
	defb 060h,00bh,080h,00ch	; ba19

; ----------------------------------------------------------------------
; DATOS velocidad_maxima: Por nivel, a cuanto vuelan
;   0xba1d..0xba31  (20 bytes)
DATA_velocidad_maxima:
	defb 071h,002h,00dh,002h,03fh,002h,08ah,002h,058h,002h,026h,002h,071h,002h,0a3h,002h	; ba1d  q...?...X.&.q...
	defb 06ch,002h,0e4h,002h	; ba2d

; ----------------------------------------------------------------------
; DATOS misiles_por_nivel: Diez bytes
;   0xba31..0xba3b  (10 bytes)
DATA_misiles_por_nivel:
	defb 002h,003h,004h,004h,004h,004h,004h,006h,006h,006h	; ba31  ..........

; ----------------------------------------------------------------------
; DATOS aviones_por_nivel: Diez bytes: cuantos hay que derribar
;   0xba3b..0xba45  (10 bytes)
DATA_aviones_por_nivel:
	defb 002h,002h,003h,004h,005h,003h,004h,006h,007h,008h	; ba3b  ..........

; ----------------------------------------------------------------------
; DATOS texto_level: LEVEL
;   0xba45..0xba4b  (6 bytes)
DATA_texto_level:
	defb 04ch,045h,056h,045h,04ch,020h	; ba45

; ----------------------------------------------------------------------
; DATOS piloto_arriba: Tres caracteres
;   0xba4b..0xba63  (24 bytes)
DATA_piloto_arriba:
	defb 000h,000h,03fh,03fh,030h,030h,030h,030h,000h,000h,0ffh,0ffh,000h,000h,000h,000h	; ba4b  ..??0000........
	defb 001h,003h,0fbh,0f3h,003h,003h,003h,003h	; ba5b  ........

; ----------------------------------------------------------------------
; DATOS piloto_abajo: Otros tres
;   0xba63..0xba7b  (24 bytes)
DATA_piloto_abajo:
	defb 030h,030h,030h,030h,030h,020h,03fh,07fh,000h,000h,000h,000h,000h,000h,0ffh,0ffh	; ba63  00000 ?.........
	defb 003h,003h,003h,003h,003h,003h,0ffh,0ffh	; ba73  ........

; ----------------------------------------------------------------------
; DATOS sprite_de_los_destellos: Puntos sueltos sobre el enemigo que viene de
;   frente
;   0xba7b..0xba9b  (32 bytes)
DATA_sprite_de_los_destellos:
	defb 000h,000h,000h,009h,000h,002h,010h,002h,010h,002h,009h,000h,004h,000h,000h,000h	; ba7b  ................
	defb 000h,000h,000h,000h,010h,040h,088h,020h,080h,008h,020h,010h,080h,000h,000h,000h	; ba8b  .....@. .. .....

; ----------------------------------------------------------------------
; DATOS sprite_de_la_explosion: Un sprite de 16 por 16
;   0xba9b..0xbabb  (32 bytes)
DATA_sprite_de_la_explosion:
	defb 00ah,034h,049h,032h,0cah,015h,0a4h,0d1h,04ah,0b4h,0dbh,024h,04dh,032h,02ah,00dh	; ba9b  .4I2....J..$M2*.
	defb 0a0h,06ch,0d2h,02ah,0dbh,014h,069h,04ah,0b7h,04ah,056h,0adh,052h,054h,0bch,060h	; baab  .l.*..iJ.JV.RT.`

; ----------------------------------------------------------------------
; DATOS letras_de_los_pilotos: WRN, EJT, ECM y FUL
;   0xbabb..0xbac7  (12 bytes)
DATA_letras_de_los_pilotos:
	defb 017h,012h,00eh,005h,00ah,014h,005h,003h,00dh,006h,015h,00ch	; babb  ............

; ----------------------------------------------------------------------
; DATOS enemigo_grande_1: Dos posturas de 32 por 32
;   0xbac7..0xbbc7  (256 bytes)
DATA_enemigo_grande_1:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h	; bac7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,040h,040h,060h,020h,020h,011h,013h,01fh,0f7h	; bad7  .......@@`  ....
	defb 01fh,0f9h,00dh,00dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bae7  ................
	defb 0d3h,01bh,07dh,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; baf7  ..}.............
	defb 000h,000h,000h,000h,000h,000h,000h,002h,002h,006h,004h,004h,018h,0d8h,0f8h,0efh	; bb07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h	; bb17  ................
	defb 0cbh,0d8h,0beh,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb27  ................
	defb 0f8h,09fh,090h,090h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,007h,001h,000h	; bb47  ................
	defb 000h,000h,000h,000h,008h,00ch,004h,006h,002h,001h,001h,001h,007h,00fh,08fh,07fh	; bb57  ................
	defb 000h,000h,000h,000h,000h,001h,001h,003h,006h,00fh,009h,009h,010h,000h,000h,000h	; bb67  ................
	defb 037h,011h,03dh,06eh,0c4h,088h,0f0h,070h,020h,000h,080h,080h,000h,000h,000h,000h	; bb77  7.=n...p .......
	defb 000h,000h,000h,000h,000h,000h,001h,007h,00eh,01bh,0b3h,0e1h,034h,0b8h,090h,0e0h	; bb87  ............4...
	defb 000h,000h,000h,008h,070h,0c0h,0c0h,070h,030h,080h,080h,000h,000h,000h,000h,000h	; bb97  ....p..p0.......
	defb 080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bba7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbb7  ................

; ----------------------------------------------------------------------
; DATOS enemigo_grande_2: Otras dos
;   0xbbc7..0xbcc7  (256 bytes)
DATA_enemigo_grande_2:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbc7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,007h,007h,00fh,00fh,01fh	; bbd7  ................
	defb 000h,001h,003h,00fh,0ffh,06dh,068h,000h,003h,000h,000h,000h,000h,000h,000h,000h	; bbe7  .....mh.........
	defb 07fh,0ffh,0ffh,0fbh,083h,00fh,03fh,0feh,000h,000h,000h,000h,000h,000h,000h,000h	; bbf7  ......?.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,0e0h,0e0h,0f0h,0f0h,0f8h	; bc07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc17  ................
	defb 0feh,0ffh,0ffh,0dfh,0c1h,0f0h,0fch,07fh,000h,000h,000h,000h,000h,000h,000h,000h	; bc27  ................
	defb 000h,080h,0c0h,0f0h,0ffh,0b6h,016h,000h,0c0h,000h,000h,000h,000h,000h,000h,000h	; bc37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,077h,07fh,07fh,03fh,07fh,07fh,07fh	; bc57  .........w..?...
	defb 000h,000h,000h,000h,000h,001h,001h,003h,003h,007h,007h,00fh,00fh,00eh,006h,000h	; bc67  ................
	defb 03fh,07fh,07fh,0ffh,0fdh,0f8h,0f1h,0f9h,0dbh,082h,0e6h,044h,040h,000h,000h,000h	; bc77  ?..........D@...
	defb 000h,000h,000h,000h,000h,000h,001h,007h,01fh,07fh,0ffh,0ffh,0fdh,0f8h,0f0h,0fbh	; bc87  ................
	defb 000h,000h,000h,000h,01ch,07eh,0feh,0f8h,0e0h,0b8h,020h,080h,080h,030h,0e0h,080h	; bc97  .....~.... ..0..
	defb 0ffh,0ffh,0feh,0f8h,0f0h,0e0h,0e0h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h	; bca7  ................
	defb 080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcb7  ................

; ----------------------------------------------------------------------
; DATOS enemigo_grande_3: Otras dos
;   0xbcc7..0xbdc7  (256 bytes)
DATA_enemigo_grande_3:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,01fh,0ffh	; bcc7  ................
	defb 000h,000h,000h,000h,000h,020h,020h,010h,010h,010h,010h,01fh,07fh,0ffh,0ffh,0ffh	; bcd7  .....  .........
	defb 07fh,004h,00dh,00dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bce7  ................
	defb 0ffh,0bfh,09fh,09fh,09fh,00fh,003h,003h,003h,003h,001h,001h,000h,000h,000h,000h	; bcf7  ................
	defb 000h,000h,000h,000h,000h,004h,004h,008h,008h,008h,008h,0f8h,0feh,0ffh,0ffh,0ffh	; bd07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f8h,0ffh	; bd17  ................
	defb 0ffh,0fdh,0f9h,0f9h,0f9h,0f0h,0c0h,0c0h,0c0h,0c0h,080h,080h,000h,000h,000h,000h	; bd27  ................
	defb 0feh,020h,0b0h,0b0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd37  . ..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,002h,001h,000h,000h	; bd47  ................
	defb 000h,000h,000h,000h,000h,010h,008h,004h,004h,002h,003h,007h,00fh,09fh,07fh,03fh	; bd57  ...............?
	defb 000h,000h,000h,000h,001h,001h,003h,003h,007h,007h,00fh,01dh,018h,000h,000h,000h	; bd67  ................
	defb 03fh,07fh,07fh,0ffh,0ffh,0e6h,0e0h,0c0h,0e0h,070h,020h,080h,080h,000h,000h,000h	; bd77  ?........p .....
	defb 000h,000h,000h,000h,000h,000h,003h,00fh,01fh,07fh,0feh,0f8h,0f8h,0fch,0fch,0f8h	; bd87  ................
	defb 000h,000h,000h,018h,038h,0f0h,0e0h,0f0h,0a8h,0c0h,0e0h,040h,000h,000h,000h,000h	; bd97  ....8......@....
	defb 0f8h,0f8h,0f8h,0fch,0fch,01eh,007h,003h,000h,000h,000h,000h,000h,000h,000h,000h	; bda7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdb7  ................

; ----------------------------------------------------------------------
; DATOS avion_de_perfil_cola: Un caracter
;   0xbdc7..0xbdcf  (8 bytes)
DATA_avion_de_perfil_cola:
	defb 000h,000h,000h,000h,000h,020h,070h,0f8h	; bdc7  ..... p.

; ----------------------------------------------------------------------
; DATOS avion_de_perfil_centro: Siete caracteres
;   0xbdcf..0xbe07  (56 bytes)
DATA_avion_de_perfil_centro:
	defb 001h,000h,000h,000h,000h,000h,000h,003h,0fch,0beh,0efh,0c7h,0d7h,0b7h,0ffh,0ffh	; bdcf  ................
	defb 000h,000h,000h,080h,0c0h,0e0h,0ffh,0b5h,000h,000h,000h,000h,000h,000h,0ffh,0cbh	; bddf  ................
	defb 000h,000h,000h,000h,000h,000h,0ffh,055h,000h,000h,000h,000h,000h,000h,0eah,0f5h	; bdef  .......U........
	defb 000h,000h,000h,000h,000h,000h,000h,040h	; bdff  .......@

; ----------------------------------------------------------------------
; DATOS avion_de_perfil_abajo: Ocho caracteres
;   0xbe07..0xbe47  (64 bytes)
DATA_avion_de_perfil_abajo:
	defb 003h,003h,003h,01fh,0ffh,07dh,000h,000h,0ffh,0ffh,05fh,0f7h,0cfh,0bfh,00fh,000h	; be07  .....}...._.....
	defb 0ffh,0bfh,0b6h,0ffh,0ffh,0ffh,0fch,030h,0ffh,0fdh,0aah,0ffh,0ffh,070h,000h,000h	; be17  .......0.....p..
	defb 0fah,0dfh,0bfh,0ffh,0ffh,000h,000h,000h,0afh,0f7h,0efh,0dfh,0bfh,010h,000h,000h	; be27  ................
	defb 0fch,0ffh,0ffh,0ffh,0fch,000h,000h,000h,000h,0f0h,0ffh,0f0h,000h,000h,000h,000h	; be37  ................

; ----------------------------------------------------------------------
; DATOS lo_que_se_recibe: Veinte direcciones: donde va cada byte que llega
;   0xbe47..0xbe6f  (40 bytes)
DATA_lo_que_se_recibe:
	defb 02ch,0d6h,02eh,0d6h,030h,0d6h,0a6h,0d6h,037h,0d6h,016h,0c1h,017h,0c1h,018h,0c1h	; be47  ,...0...7.......
	defb 015h,0c1h,01ah,0c1h,01bh,0c1h,01eh,0c1h,01fh,0c1h,022h,0c1h,023h,0c1h,029h,0c1h	; be57  ..........".#.).
	defb 02ah,0c1h,032h,0d6h,065h,0d6h,019h,0c1h	; be67  *.2.e...

; ----------------------------------------------------------------------
; DATOS lo_que_se_envia: Veinte direcciones: de donde sale cada byte
;   0xbe6f..0xbe97  (40 bytes)
DATA_lo_que_se_envia:
	defb 02bh,0d6h,02dh,0d6h,02fh,0d6h,0a5h,0d6h,0a1h,0d6h,003h,0c1h,004h,0c1h,005h,0c1h	; be6f  +.-./...........
	defb 002h,0c1h,007h,0c1h,008h,0c1h,00bh,0c1h,00ch,0c1h,00fh,0c1h,010h,0c1h,012h,0c1h	; be7f  ................
	defb 068h,0d6h,031h,0d6h,064h,0d6h,006h,0c1h	; be8f  h.1.d...

; ----------------------------------------------------------------------
; DATOS logotipo_de_nexa_1: Ocho caracteres
;   0xbe97..0xbed7  (64 bytes)
DATA_logotipo_de_nexa_1:
	defb 03ch,03eh,03fh,01fh,00fh,007h,003h,001h,003h,003h,003h,083h,0c3h,0e3h,0f3h,0fbh	; be97  <>?.............
	defb 0c3h,0c3h,0c3h,0c3h,0c0h,0c0h,0c3h,0c3h,0ffh,0ffh,0ffh,0ffh,000h,000h,0ffh,0ffh	; bea7  ................
	defb 0feh,0ffh,0ffh,0ffh,001h,000h,0fch,0fch,000h,000h,080h,0c1h,0e0h,0f0h,078h,03ch	; beb7  ..............x<
	defb 03eh,07fh,0ffh,0e3h,0c1h,000h,000h,000h,000h,000h,080h,0c0h,0e0h,0f0h,078h,03ch	; bec7  >.............x<

; ----------------------------------------------------------------------
; DATOS logotipo_de_nexa_2: Nueve caracteres
;   0xbed7..0xbf1f  (72 bytes)
DATA_logotipo_de_nexa_2:
	defb 000h,020h,030h,038h,03ch,03ch,03ch,03ch,0ffh,07fh,03fh,01fh,00fh,007h,003h,001h	; bed7  . 08<<<<..?.....
	defb 0c3h,0c3h,0c0h,0c0h,0c3h,0c3h,0c3h,0c3h,0ffh,0ffh,000h,000h,0ffh,0ffh,0ffh,0ffh	; bee7  ................
	defb 0fch,0fch,000h,001h,0ffh,0ffh,0ffh,0feh,01eh,00fh,087h,0c3h,0c3h,080h,000h,000h	; bef7  ................
	defb 000h,001h,080h,0c0h,0e0h,0f0h,078h,03ch,01eh,0ffh,0ffh,07fh,001h,000h,000h,000h	; bf07  ......x<........
	defb 000h,000h,080h,0c0h,0e0h,0f0h,078h,03ch	; bf17  ......x<

; ----------------------------------------------------------------------
; DATOS texto_titulo: ASCII PRESENTS, F16, FIGHTING y FALCON
;   0xbf1f..0xbf3e  (31 bytes)
DATA_texto_titulo:
	defb 041h,053h,043h,049h,049h,020h,050h,052h,045h,053h,045h,04eh,054h,053h,046h,031h	; bf1f  ASCII PRESENTSF1
	defb 036h,046h,049h,047h,048h,054h,049h,04eh,047h,046h,041h,04ch,043h,04fh,04eh	; bf2f  6FIGHTINGFALCON

; ----------------------------------------------------------------------
; DATOS texto_copyright: COPYRIGHT 1984 y NEXA CORPORATION
;   0xbf3e..0xbf5c  (30 bytes)
DATA_texto_copyright:
	defb 043h,04fh,050h,059h,052h,049h,047h,048h,054h,020h,031h,039h,038h,034h,04eh,045h	; bf3e  COPYRIGHT 1984NE
	defb 058h,041h,020h,043h,04fh,052h,050h,04fh,052h,041h,054h,049h,04fh,04eh	; bf4e  XA CORPORATION

; ----------------------------------------------------------------------
; DATOS signo_de_copyright: Un caracter
;   0xbf5c..0xbf64  (8 bytes)
DATA_signo_de_copyright:
	defb 07ch,082h,0bah,0a2h,0bah,082h,07ch,000h	; bf5c  |.....|.

; ----------------------------------------------------------------------
; DATOS texto_pulsa: PRESS F1 OR F2... y ARE YOU PLAYER 1 OR PLAYER 2
;   0xbf64..0xbfac  (72 bytes)
DATA_texto_pulsa:
	defb 050h,052h,045h,053h,053h,020h,046h,031h,020h,04fh,052h,020h,046h,032h,020h,046h	; bf64  PRESS F1 OR F2 F
	defb 04fh,052h,020h,041h,020h,04fh,04eh,045h,04fh,052h,020h,054h,057h,04fh,020h,04dh	; bf74  OR A ONEOR TWO M
	defb 041h,043h,048h,049h,04eh,045h,020h,047h,041h,04dh,045h,02eh,041h,052h,045h,020h	; bf84  ACHINE GAME.ARE 
	defb 059h,04fh,055h,020h,050h,04ch,041h,059h,045h,052h,020h,031h,020h,04fh,052h,020h	; bf94  YOU PLAYER 1 OR 
	defb 050h,04ch,041h,059h,045h,052h,020h,032h	; bfa4  PLAYER 2

; ----------------------------------------------------------------------
; DATOS texto_by_les_watts: Siete caracteres en pequeno: by LES WATTS
;   0xbfac..0xbfe4  (56 bytes)
DATA_texto_by_les_watts:
	defb 080h,080h,0e5h,0a5h,0e7h,001h,007h,000h,004h,004h,004h,004h,007h,000h,000h,000h	; bfac  ................
	defb 039h,021h,031h,020h,039h,000h,000h,000h,0c1h,001h,0c1h,041h,0c1h,000h,000h,000h	; bfbc  9!1 9......A....
	defb 013h,012h,053h,052h,0f2h,000h,000h,000h,09eh,084h,084h,084h,084h,000h,000h,000h	; bfcc  ..SR............
	defb 0f7h,044h,047h,041h,047h,000h,000h,000h	; bfdc  .DGAG...

; ----------------------------------------------------------------------
; DATOS relleno: Ceros
;   0xbfe4..0xc000  (28 bytes)
DATA_relleno:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfe4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bff4  ............
