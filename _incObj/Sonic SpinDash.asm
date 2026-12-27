; ---------------------------------------------------------------------------
; Subroutine to make Sonic perform a Spin Dash
; ---------------------------------------------------------------------------

Sonic_SpinDash:
		btst	#0,spindash_flag(a0)	; Är Spin Dash redan aktiv?
		bne.s	loc_1AC8E		; Om ja, hoppa till laddningsloopen
		cmpi.b	#id_Duck,obAnim(a0)	; Duckar Sonic just nu?
		bne.s	locret_1AC8C		; Om nej, avsluta
		move.b	(v_jpadpress2).w,d0	; Läs av nya knapptryck
		andi.b	#btnABC,d0		; Tryckte spelaren på A, B eller C?
		beq.s	locret_1AC8C		; Om nej, avsluta

		; Starta Spin Dash!
		move.b	#id_SpinDash,obAnim(a0)	; Byt till Spin Dash-animationen
		move.w	#sfx_Roll,d0		; Spela rull-ljudet
		jsr	(QueueSound2).l
		addq.l	#4,sp			; Hoppa över resten av Sonic_MdNormal denna frame
		bset	#0,spindash_flag(a0)	; Markera att Spin Dash är igång
		move.w	#0,spindash_counter(a0)	; Nollställ laddningsmätaren

loc_1AC8E:
		; När man släpper Ner-knappen skjuts Sonic iväg
		move.b	(v_jpadhold2).w,d0
		btst	#bitDn,d0		; Håller spelaren fortfarande Ner?
		bne.s	loc_1AD30		; Om ja, fortsätt ladda

		; Avfyra Spin Dash!
		move.b	#$E,obHeight(a0)
		move.b	#7,obWidth(a0)
		move.b	#id_Roll,obAnim(a0)
		addq.w	#5,obY(a0)
		bclr	#0,spindash_flag(a0)	; Stäng av Spin Dash-flaggan

		; Räkna ut hastigheten baserat på laddningen
		moveq	#0,d0
		move.b	spindash_counter(a0),d0
		add.w	d0,d0
		move.w	SpinDashSpeeds(pc,d0.w),obInertia(a0)

		; Sätt kamerafördröjning (lag) så kameran hinner med
		move.w	obInertia(a0),d0
		subi.w	#$800,d0
		add.w	d0,d0
		andi.w	#$1F00,d0
		neg.w	d0
		addi.w	#$2000,d0
		move.w	d0,(v_cameralag).w

		btst	#status_xflip_bit,obStatus(a0)	; Tittar Sonic åt vänster?
		beq.s	loc_1ACF4
		neg.w	obInertia(a0)		; Vänd farten åt vänster

loc_1ACF4:
		bset	#status_rolling_bit,obStatus(a0) ; Sätt Sonic i rull-läge
		move.w	#sfx_Teleport,d0	; Spela dash-ljudet
		jsr	(QueueSound2).l
		bra.s	loc_1AD78

loc_1AD30:
		; Minska laddningen sakta varje frame om man inte pumpar knappen
		tst.w	spindash_counter(a0)
		beq.s	loc_1AD48
		move.w	spindash_counter(a0),d0
		lsr.w	#5,d0
		sub.w	d0,spindash_counter(a0)
		bcc.s	loc_1AD48
		move.w	#0,spindash_counter(a0)

loc_1AD48:
		; Öka laddningen vid nytt tryck på A/B/C
		move.b	(v_jpadpress2).w,d0
		andi.b	#btnABC,d0
		beq.s	loc_1AD78
		move.w	#(id_SpinDash<<8),obAnim(a0) ; Starta om animationen från bild 0
		move.w	#sfx_Roll,d0
		jsr	(QueueSound2).l
		addi.w	#$200,spindash_counter(a0)
		cmpi.w	#$800,spindash_counter(a0) ; Maxladdning = $800
		blo.s	loc_1AD78
		move.w	#$800,spindash_counter(a0)

loc_1AD78:
		addq.l	#4,sp
		cmpi.w	#$60,(v_lookshift).w
		beq.s	loc_1AD8C
		bcc.s	loc_1AD88
		addq.w	#4,(v_lookshift).w

loc_1AD88:
		subq.w	#2,(v_lookshift).w

loc_1AD8C:
		bsr.w	Sonic_LevelBound
		bsr.w	Sonic_AnglePos
locret_1AC8C:
		rts

SpinDashSpeeds:
		dc.w  $800, $880, $900, $980, $A00, $A80, $B00, $B80, $C00
