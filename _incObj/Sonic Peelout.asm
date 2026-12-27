; ---------------------------------------------------------------------------
; Subroutine to make Sonic perform a Super Peel-Out
; ---------------------------------------------------------------------------

Sonic_Peelout:
		btst	#1,spindash_flag(a0)	; Är Peel-Out redan aktiv?
		bne.s	Sonic_PeeloutCharge	; Om ja, hoppa till laddningsloopen
		cmpi.b	#id_LookUp,obAnim(a0)	; Tittar Sonic uppåt just nu?
		bne.s	Sonic_Peelout_Return	; Om nej, avsluta
		move.b	(v_jpadpress2).w,d0	; Läs av nya knapptryck
		andi.b	#btnABC,d0		; Tryckte spelaren på A, B eller C?
		beq.s	Sonic_Peelout_Return	; Om nej, avsluta

		; Starta Peel-Out!
		move.b	#id_Run,obAnim(a0)	; Byt till spring-animationen
		move.w	#sfx_Roll,d0		; Spela uppladdningsljudet
		jsr	(QueueSound2).l
		addq.l	#4,sp			; Hoppa över resten av Sonic_MdNormal denna frame
		bset	#1,spindash_flag(a0)	; Markera bit 1 = Peel-Out aktiv
		move.w	#0,spindash_counter(a0)	; Nollställ laddningsmätaren

Sonic_PeeloutCharge:
		move.b	(v_jpadhold2).w,d0
		btst	#bitUp,d0		; Håller spelaren fortfarande Upp?
		bne.s	.charging		; Om ja, fortsätt ladda

		; Spelaren släppte Upp! Kolla om den är fulladdad ($600)
		bclr	#1,spindash_flag(a0)	; Stäng av Peel-Out-flaggan
		cmpi.w	#$600,spindash_counter(a0)
		blo.s	.notcharged		; Om inte fulladdad, avbryt utan fart

		; Avfyra Super Peel-Out!
		move.w	#$C00,obInertia(a0)	; Ge Sonic toppfart ($C00)
		tst.b	(v_shoes).w		; Har Sonic Speed Shoes?
		beq.s	.noshoes
		move.w	#$1000,obInertia(a0)	; Ännu högre fart med Speed Shoes ($1000)
.noshoes:
		; Sätt kamerafördröjning (lag) så kameran hinner med
		move.w	obInertia(a0),d0
		subi.w	#$800,d0
		add.w	d0,d0
		andi.w	#$1F00,d0
		neg.w	d0
		addi.w	#$2000,d0
		move.w	d0,(v_cameralag).w

		btst	#status_xflip_bit,obStatus(a0)	; Tittar Sonic åt vänster?
		beq.s	.facingright
		neg.w	obInertia(a0)		; Vänd farten åt vänster
.facingright:
		move.w	#sfx_Teleport,d0	; Spela dash-ljudet
		jsr	(QueueSound2).l
		bra.s	.cleanup

.notcharged:
		move.w	#0,obInertia(a0)
		bra.s	.cleanup

.charging:
		; Ladda upp automatiskt varje frame så länge Upp hålls inne
		cmpi.w	#$600,spindash_counter(a0)
		bhs.s	.cleanup
		addi.w	#$40,spindash_counter(a0)

.cleanup:
		addq.l	#4,sp
		cmpi.w	#$60,(v_lookshift).w
		beq.s	.resetdone
		bcc.s	.resetdown
		addq.w	#4,(v_lookshift).w
		bra.s	.resetdone
.resetdown:
		subq.w	#2,(v_lookshift).w
.resetdone:
		bsr.w	Sonic_LevelBound
		bsr.w	Sonic_AnglePos
Sonic_Peelout_Return:
		rts
