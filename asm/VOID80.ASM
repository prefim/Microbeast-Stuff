; VOID80 - SPACE COMBAT IN SOLID 3D FOR THE RC2014, CP/M 2.2 AND PUTTY
LEDPORT	EQU	0
BTNPORT	EQU	0
VTOP	EQU	1
	ORG	100H
	LXI	H,0
	DAD	SP
	SHLD	OLDSP
	LXI	SP,STACK
	LHLD	1
	LXI	D,3
	DAD	D
	SHLD	VRST+1
	DAD	D
	SHLD	VRIN+1
	DAD	D
	SHLD	VROT+1
	LXI	H,VLMSG
	CALL	VLED
	MVI	A,0FFH
	STA	IDLE
	LXI	H,LNEW
	MVI	C,0
	CALL	MBF
	LXI	H,LOLD
	MVI	C,0FFH
	CALL	MBF
	CALL	F_MAIN
	LXI	H,SLED
	CALL	VLED
	LXI	H,SBYE
	CALL	PUTS
	XRA	A
	DB	0,0
	LHLD	OLDSP
	SPHL
	RET
SBYE:	DB	27,']R',27,'[0m',27,'[2J',27,'[H',27,'[?25h',0
F_abs_:
	LHLD	X_abs__a
	MOV	A,H
	ORA	A
	JP	L1
	LHLD	X_abs__a
	CALL	NEGH
	RET
L1:
	LHLD	X_abs__a
	RET
	RET
F_bar:
	LHLD	X_bar_k
	LXI	D,A_hb
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	XCHG
	LHLD	X_bar_v
	XCHG
	CALL	CMPHD
	JNZ	L2
	RET
L2:
	LHLD	X_bar_v
	PUSH	H
	LHLD	X_bar_k
	LXI	D,A_hb
	DAD	D
	POP	D
	MOV	M,E
	LHLD	X_bar_r
	XCHG
	LHLD	X_bar_c
	XCHG
	CALL	AT
	LHLD	X_bar_col
	CALL	PAP
	LXI	H,0
	SHLD	X_bar_i
L3:
	LHLD	X_bar_i
	LXI	D,8
	CALL	CMPS
	JNC	L4
	LHLD	X_bar_i
	XCHG
	LHLD	X_bar_v
	XCHG
	CALL	CMPHD
	JNZ	L6
	LXI	H,238
	CALL	PAP
L6:
	LXI	H,32
	CALL	PUTCH
L5:
	LHLD	X_bar_i
	INX	H
	SHLD	X_bar_i
	JMP	L3
L4:
	RET
F_proj:
L7:
	LHLD	X_proj_z
	LXI	D,2048
	CALL	CMPS
	JC	L8
	LHLD	X_proj_x
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	SHLD	X_proj_x
	LHLD	X_proj_y
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	SHLD	X_proj_y
	LHLD	X_proj_z
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	SHLD	X_proj_z
	JMP	L7
L8:
L9:
	LHLD	X_proj_z
	LXI	D,256
	CALL	CMPS
	JC	L10
	LHLD	X_proj_x
	CALL	ASR1
	SHLD	X_proj_x
	LHLD	X_proj_y
	CALL	ASR1
	SHLD	X_proj_y
	LHLD	X_proj_z
	CALL	ASR1
	SHLD	X_proj_z
	JMP	L9
L10:
L11:
	LHLD	X_proj_z
	LXI	D,128
	CALL	CMPS
	JNC	L12
	LHLD	X_proj_x
	DAD	H
	SHLD	X_proj_x
	LHLD	X_proj_y
	DAD	H
	SHLD	X_proj_y
	LHLD	X_proj_z
	DAD	H
	SHLD	X_proj_z
	JMP	L11
L12:
	LHLD	X_proj_z
	LXI	D,A_RECZ
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	SHLD	X_proj_t
	LHLD	X_proj_x
	XCHG
	LHLD	X_proj_t
	XCHG
	CALL	MULSH
	CALL	ASR1
	SHLD	V_qx
	LHLD	X_proj_y
	XCHG
	LHLD	X_proj_t
	XCHG
	CALL	MULSH
	CALL	ASR1
	SHLD	V_qy
	LHLD	V_qx
	LXI	D,200
	XCHG
	CALL	CMPS
	JNC	L13
	LXI	H,200
	SHLD	V_qx
L13:
	LHLD	V_qx
	LXI	D,65336
	CALL	CMPS
	JNC	L14
	LXI	H,65336
	SHLD	V_qx
L14:
	LHLD	V_qy
	LXI	D,200
	XCHG
	CALL	CMPS
	JNC	L15
	LXI	H,200
	SHLD	V_qy
L15:
	LHLD	V_qy
	LXI	D,65336
	CALL	CMPS
	JNC	L16
	LXI	H,65336
	SHLD	V_qy
L16:
	LHLD	V_qx
	LXI	D,40
	DAD	D
	SHLD	V_qx
	LXI	H,17
	XCHG
	LHLD	V_qy
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	V_qy
	RET
F_plot:
	LHLD	X_plot_x
	MOV	A,H
	ORA	A
	JM	L17
	LHLD	X_plot_x
	LXI	D,80
	CALL	CMPS
	JNC	L17
	LHLD	X_plot_y
	MOV	A,H
	ORA	A
	JM	L17
	LHLD	X_plot_y
	LXI	D,34
	CALL	CMPS
	JNC	L17
	LHLD	X_plot_x
	MOV	A,L
	STA	V_ha
	LHLD	X_plot_x
	INX	H
	MOV	A,L
	STA	V_hb1
	LHLD	X_plot_y
	MOV	A,L
	STA	V_hy
	LHLD	X_plot_c
	LXI	D,17
	CALL	MULHD
	MOV	A,L
	STA	V_polc
	CALL	SPAN
L17:
	RET
F_mark:
	LHLD	X_mark_x
	MOV	A,H
	ORA	A
	JM	L19
	LHLD	X_mark_x
	LXI	D,79
	XCHG
	CALL	CMPS
	JC	L19
	LHLD	X_mark_y
	MOV	A,H
	ORA	A
	JM	L19
	LHLD	X_mark_y
	LXI	D,33
	XCHG
	CALL	CMPS
	JNC	L18
L19:
	RET
L18:
	LHLD	X_mark_y
	CALL	ASR1
	LXI	D,80
	CALL	MULHD
	XCHG
	LHLD	X_mark_x
	XCHG
	DAD	D
	SHLD	X_mark_k
	LHLD	X_mark_k
	LXI	D,A_vb
	DAD	D
	MOV	A,M
	CPI	0
	JZ	L21
	LHLD	X_mark_k
	LXI	D,A_vb
	DAD	D
	MOV	A,M
	CPI	224
	JC	L20
	LHLD	X_mark_k
	LXI	D,A_vb
	DAD	D
	MOV	A,M
	CPI	240
	JNC	L20
L21:
	LXI	H,224
	XCHG
	LHLD	X_mark_g
	XCHG
	DAD	D
	PUSH	H
	LHLD	X_mark_k
	LXI	D,A_vb
	DAD	D
	POP	D
	MOV	M,E
	JMP	L22
L20:
	LHLD	X_mark_x
	SHLD	X_plot_x
	LHLD	X_mark_y
	SHLD	X_plot_y
	LHLD	X_mark_c
	SHLD	X_plot_c
	CALL	F_plot
L22:
	RET
F_setm:
	LHLD	X_setm_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	V_m3
	LHLD	X_setm_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	V_m4
	LHLD	X_setm_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	V_m5
	LHLD	X_setm_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	V_m6
	LHLD	X_setm_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	V_m7
	LHLD	X_setm_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	V_m8
	LHLD	V_m4
	XCHG
	LHLD	V_m8
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	V_m5
	XCHG
	LHLD	V_m7
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	V_m0
	LHLD	V_m5
	XCHG
	LHLD	V_m6
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	V_m3
	XCHG
	LHLD	V_m8
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	V_m1
	LHLD	V_m3
	XCHG
	LHLD	V_m7
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	V_m4
	XCHG
	LHLD	V_m6
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	V_m2
	RET
F_tidy:
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_tidy_a
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_tidy_b
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_tidy_c
	LXI	H,16129
	PUSH	H
	LHLD	X_tidy_a
	XCHG
	LHLD	X_tidy_a
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_tidy_b
	XCHG
	LHLD	X_tidy_b
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_tidy_c
	XCHG
	LHLD	X_tidy_c
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	MOV	L,H
	MOV	A,H
	RLC
	SBB	A
	MOV	H,A
	SHLD	X_tidy_e
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_tidy_e
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_tidy_e
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_tidy_e
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_tidy_p
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_tidy_q
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_tidy_r
	LXI	H,16129
	PUSH	H
	LHLD	X_tidy_p
	XCHG
	LHLD	X_tidy_p
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_tidy_q
	XCHG
	LHLD	X_tidy_q
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_tidy_r
	XCHG
	LHLD	X_tidy_r
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	MOV	L,H
	MOV	A,H
	RLC
	SBB	A
	MOV	H,A
	SHLD	X_tidy_e
	LHLD	X_tidy_a
	XCHG
	LHLD	X_tidy_p
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_tidy_b
	XCHG
	LHLD	X_tidy_q
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_tidy_c
	XCHG
	LHLD	X_tidy_r
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_tidy_d
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_tidy_e
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_tidy_d
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_tidy_e
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_tidy_d
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_tidy_e
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_tidy_d
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_tidy_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	RET
F_turn:
	LHLD	V_roll
	MOV	A,H
	ORA	L
	JZ	L23
	LHLD	X_turn_x
	PUSH	H
	LHLD	X_turn_y
	XCHG
	LHLD	V_roll
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_turn_x
	LHLD	X_turn_x
	XCHG
	LHLD	V_roll
	XCHG
	CALL	MULSH
	XCHG
	LHLD	X_turn_y
	XCHG
	DAD	D
	SHLD	X_turn_y
L23:
	LHLD	V_pitch
	MOV	A,H
	ORA	L
	JZ	L24
	LHLD	X_turn_y
	PUSH	H
	LHLD	X_turn_z
	XCHG
	LHLD	V_pitch
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_turn_y
	LHLD	X_turn_y
	XCHG
	LHLD	V_pitch
	XCHG
	CALL	MULSH
	XCHG
	LHLD	X_turn_z
	XCHG
	DAD	D
	SHLD	X_turn_z
L24:
	LHLD	V_yaw
	MOV	A,H
	ORA	L
	JZ	L25
	LHLD	X_turn_x
	PUSH	H
	LHLD	X_turn_z
	XCHG
	LHLD	V_yaw
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_turn_x
	LHLD	X_turn_x
	XCHG
	LHLD	V_yaw
	XCHG
	CALL	MULSH
	XCHG
	LHLD	X_turn_z
	XCHG
	DAD	D
	SHLD	X_turn_z
L25:
	LHLD	X_turn_x
	SHLD	V_tx
	LHLD	X_turn_y
	SHLD	V_ty
	LHLD	X_turn_z
	SHLD	V_tz
	RET
F_spin:
	LHLD	X_spin_a
	SHLD	X_spin_m
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_spin_p
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_spin_q
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_spin_r
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_spin_b
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_spin_c
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_spin_d
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_spin_q
	XCHG
	LHLD	X_spin_d
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_spin_r
	XCHG
	LHLD	X_spin_c
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	XCHG
	LHLD	X_spin_m
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_spin_r
	XCHG
	LHLD	X_spin_b
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_spin_p
	XCHG
	LHLD	X_spin_d
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	XCHG
	LHLD	X_spin_m
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_spin_p
	XCHG
	LHLD	X_spin_c
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_spin_q
	XCHG
	LHLD	X_spin_b
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	XCHG
	LHLD	X_spin_m
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_spin_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	RET
F_nod:
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_nod_p
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_nod_q
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_nod_r
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_nod_a
	XCHG
	CALL	MULSH
	XCHG
	LHLD	X_nod_p
	XCHG
	DAD	D
	PUSH	H
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_nod_a
	XCHG
	CALL	MULSH
	XCHG
	LHLD	X_nod_q
	XCHG
	DAD	D
	PUSH	H
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_nod_a
	XCHG
	CALL	MULSH
	XCHG
	LHLD	X_nod_r
	XCHG
	DAD	D
	PUSH	H
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_nod_p
	XCHG
	LHLD	X_nod_a
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_nod_q
	XCHG
	LHLD	X_nod_a
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_nod_r
	XCHG
	LHLD	X_nod_a
	XCHG
	CALL	MULSH
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_nod_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	RET
F_dists:
	LHLD	X_dists_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_abs__a
	CALL	F_abs_
	SHLD	X_dists_a
	LHLD	X_dists_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_abs__a
	CALL	F_abs_
	SHLD	X_dists_b
	LHLD	X_dists_b
	XCHG
	LHLD	X_dists_a
	XCHG
	XCHG
	CALL	CMPS
	JNC	L26
	LHLD	X_dists_b
	SHLD	X_dists_a
L26:
	LHLD	X_dists_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_abs__a
	CALL	F_abs_
	SHLD	X_dists_b
	LHLD	X_dists_b
	XCHG
	LHLD	X_dists_a
	XCHG
	XCHG
	CALL	CMPS
	JNC	L27
	LHLD	X_dists_b
	SHLD	X_dists_a
L27:
	LHLD	X_dists_a
	RET
	RET
F_draw:
	LHLD	X_draw_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_draw_x0
	LHLD	X_draw_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_draw_y0
	LHLD	X_draw_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_draw_z0
	LHLD	X_draw_z0
	LXI	D,100
	CALL	CMPS
	JNC	L28
	RET
L28:
	LHLD	X_draw_i
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	SHLD	X_draw_t
	LHLD	X_draw_x0
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,65236
	DAD	D
	XCHG
	LHLD	X_draw_z0
	XCHG
	XCHG
	CALL	CMPS
	JNC	L29
	RET
L29:
	LHLD	X_draw_y0
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,65236
	DAD	D
	XCHG
	LHLD	X_draw_z0
	XCHG
	XCHG
	CALL	CMPS
	JNC	L30
	RET
L30:
	LHLD	X_draw_z0
	PUSH	H
	LHLD	X_draw_t
	DAD	H
	LXI	D,A_FAR
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	XCHG
	CALL	CMPS
	JNC	L31
	LHLD	X_draw_x0
	SHLD	X_proj_x
	LHLD	X_draw_y0
	SHLD	X_proj_y
	LHLD	X_draw_z0
	SHLD	X_proj_z
	CALL	F_proj
	LHLD	V_qx
	SHLD	X_mark_x
	LHLD	V_qy
	SHLD	X_mark_y
	LXI	H,11
	SHLD	X_mark_g
	LXI	H,10
	SHLD	X_mark_c
	CALL	F_mark
	RET
L31:
	LHLD	X_draw_i
	SHLD	X_setm_i
	CALL	F_setm
	LHLD	X_draw_t
	DAD	H
	LXI	D,A_SCL
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_draw_big
	LHLD	X_draw_t
	DAD	H
	LXI	D,A_VS
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_draw_v
	LHLD	X_draw_t
	DAD	H
	LXI	D,A_VN
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_draw_n
	LXI	H,0
	SHLD	X_draw_k
L32:
	LHLD	X_draw_k
	XCHG
	LHLD	X_draw_n
	XCHG
	CALL	CMPS
	JNC	L33
	LHLD	X_draw_v
	XCHG
	LHLD	X_draw_k
	XCHG
	DAD	D
	LXI	D,A_MX
	DAD	D
	MOV	A,M
	MOV	L,A
	RLC
	SBB	A
	MOV	H,A
	SHLD	X_draw_a
	LHLD	X_draw_v
	XCHG
	LHLD	X_draw_k
	XCHG
	DAD	D
	LXI	D,A_MY
	DAD	D
	MOV	A,M
	MOV	L,A
	RLC
	SBB	A
	MOV	H,A
	SHLD	X_draw_b
	LHLD	X_draw_v
	XCHG
	LHLD	X_draw_k
	XCHG
	DAD	D
	LXI	D,A_MZ
	DAD	D
	MOV	A,M
	MOV	L,A
	RLC
	SBB	A
	MOV	H,A
	SHLD	X_draw_c
	LHLD	X_draw_a
	XCHG
	LHLD	V_m0
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_draw_b
	XCHG
	LHLD	V_m3
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_draw_c
	XCHG
	LHLD	V_m6
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	SHLD	X_draw_x
	LHLD	X_draw_a
	XCHG
	LHLD	V_m1
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_draw_b
	XCHG
	LHLD	V_m4
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_draw_c
	XCHG
	LHLD	V_m7
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	SHLD	X_draw_y
	LHLD	X_draw_a
	XCHG
	LHLD	V_m2
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_draw_b
	XCHG
	LHLD	V_m5
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_draw_c
	XCHG
	LHLD	V_m8
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	SHLD	X_draw_z
	LHLD	X_draw_big
	LXI	D,2
	CALL	CMPHD
	JNZ	L35
	LHLD	X_draw_x
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	SHLD	X_draw_x
	LHLD	X_draw_y
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	SHLD	X_draw_y
	LHLD	X_draw_z
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	SHLD	X_draw_z
	JMP	L36
L35:
	LHLD	X_draw_big
	LXI	D,1
	CALL	CMPHD
	JNZ	L37
	LHLD	X_draw_x
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	SHLD	X_draw_x
	LHLD	X_draw_y
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	SHLD	X_draw_y
	LHLD	X_draw_z
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	SHLD	X_draw_z
	JMP	L38
L37:
	LHLD	X_draw_x
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_draw_x
	LHLD	X_draw_y
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_draw_y
	LHLD	X_draw_z
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_draw_z
L38:
L36:
	LHLD	X_draw_z
	XCHG
	LHLD	X_draw_z0
	XCHG
	DAD	D
	SHLD	X_draw_z
	LHLD	X_draw_z
	PUSH	H
	LHLD	X_draw_k
	DAD	H
	LXI	D,A_vz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_draw_z
	LXI	D,16
	CALL	CMPS
	JC	L39
	LHLD	X_draw_x
	XCHG
	LHLD	X_draw_x0
	XCHG
	DAD	D
	PUSH	H
	LHLD	X_draw_y
	XCHG
	LHLD	X_draw_y0
	XCHG
	DAD	D
	PUSH	H
	LHLD	X_draw_z
	PUSH	H
	POP	H
	SHLD	X_proj_z
	POP	H
	SHLD	X_proj_y
	POP	H
	SHLD	X_proj_x
	CALL	F_proj
	LHLD	V_qx
	PUSH	H
	LHLD	X_draw_k
	DAD	H
	LXI	D,A_wx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_qy
	PUSH	H
	LHLD	X_draw_k
	DAD	H
	LXI	D,A_wy
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L39:
L34:
	LHLD	X_draw_k
	INX	H
	SHLD	X_draw_k
	JMP	L32
L33:
	LHLD	X_draw_big
	SHLD	X_draw_s
	LHLD	X_draw_x0
	SHLD	X_draw_x
	LHLD	X_draw_y0
	SHLD	X_draw_y
	LHLD	X_draw_z0
	SHLD	X_draw_z
L40:
	LHLD	X_draw_x
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,73
	XCHG
	CALL	CMPS
	JC	L42
	LHLD	X_draw_y
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,73
	XCHG
	CALL	CMPS
	JC	L42
	LHLD	X_draw_z
	LXI	D,73
	XCHG
	CALL	CMPS
	JNC	L41
L42:
	LHLD	X_draw_x
	CALL	ASR1
	SHLD	X_draw_x
	LHLD	X_draw_y
	CALL	ASR1
	SHLD	X_draw_y
	LHLD	X_draw_z
	CALL	ASR1
	SHLD	X_draw_z
	LHLD	X_draw_s
	INX	H
	SHLD	X_draw_s
	JMP	L40
L41:
	LHLD	X_draw_x
	XCHG
	LHLD	V_m0
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_draw_y
	XCHG
	LHLD	V_m1
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_draw_z
	XCHG
	LHLD	V_m2
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	CALL	NEGH
	SHLD	X_draw_a
	LHLD	X_draw_x
	XCHG
	LHLD	V_m3
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_draw_y
	XCHG
	LHLD	V_m4
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_draw_z
	XCHG
	LHLD	V_m5
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	CALL	NEGH
	SHLD	X_draw_b
	LHLD	X_draw_x
	XCHG
	LHLD	V_m6
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_draw_y
	XCHG
	LHLD	V_m7
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_draw_z
	XCHG
	LHLD	V_m8
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	CALL	NEGH
	SHLD	X_draw_c
	LHLD	A_nx+8
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_draw_x
	LHLD	A_ny+8
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_draw_y
	LHLD	A_nz+8
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_draw_z
	LHLD	X_draw_x
	XCHG
	LHLD	V_m0
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_draw_y
	XCHG
	LHLD	V_m1
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_draw_z
	XCHG
	LHLD	V_m2
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_draw_d
	LHLD	X_draw_x
	XCHG
	LHLD	V_m3
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_draw_y
	XCHG
	LHLD	V_m4
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_draw_z
	XCHG
	LHLD	V_m5
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_draw_e
	LHLD	X_draw_x
	XCHG
	LHLD	V_m6
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_draw_y
	XCHG
	LHLD	V_m7
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_draw_z
	XCHG
	LHLD	V_m8
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_draw_g
	LHLD	X_draw_t
	DAD	H
	LXI	D,A_FS
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_draw_f
	LHLD	X_draw_t
	DAD	H
	LXI	D,A_FN
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_draw_f
	XCHG
	DAD	D
	SHLD	X_draw_n
L43:
	LHLD	X_draw_f
	XCHG
	LHLD	X_draw_n
	XCHG
	CALL	CMPS
	JNC	L44
	LHLD	X_draw_f
	LXI	D,A_FX
	DAD	D
	MOV	A,M
	MOV	L,A
	RLC
	SBB	A
	MOV	H,A
	SHLD	X_draw_p
	LHLD	X_draw_f
	LXI	D,A_FY
	DAD	D
	MOV	A,M
	MOV	L,A
	RLC
	SBB	A
	MOV	H,A
	SHLD	X_draw_q
	LHLD	X_draw_f
	LXI	D,A_FZ
	DAD	D
	MOV	A,M
	MOV	L,A
	RLC
	SBB	A
	MOV	H,A
	SHLD	X_draw_r
	LHLD	X_draw_f
	LXI	D,A_FD
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	SHLD	X_draw_h
	LHLD	X_draw_s
	XCHG
	LHLD	X_draw_big
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	XCHG
	LHLD	X_draw_big
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_draw_k
L45:
	LHLD	X_draw_k
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L46
	LHLD	X_draw_h
	CALL	ASR1
	SHLD	X_draw_h
	LHLD	X_draw_k
	DCX	H
	SHLD	X_draw_k
	JMP	L45
L46:
L47:
	LHLD	X_draw_k
	MOV	A,H
	ORA	A
	JP	L48
	LHLD	X_draw_h
	DAD	H
	SHLD	X_draw_h
	LHLD	X_draw_k
	INX	H
	SHLD	X_draw_k
	JMP	L47
L48:
	LHLD	X_draw_p
	XCHG
	LHLD	X_draw_a
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_draw_q
	XCHG
	LHLD	X_draw_b
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_draw_r
	XCHG
	LHLD	X_draw_c
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	XCHG
	LHLD	X_draw_h
	XCHG
	XCHG
	CALL	CMPS
	JNC	L49
	LHLD	X_draw_f
	DAD	H
	LXI	D,A_FI
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_draw_v
	LHLD	X_draw_f
	LXI	D,A_FK
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	SHLD	X_draw_m
	LXI	H,0
	SHLD	X_draw_k
L50:
	LHLD	X_draw_k
	XCHG
	LHLD	X_draw_m
	XCHG
	CALL	CMPS
	JNC	L51
	LHLD	X_draw_v
	XCHG
	LHLD	X_draw_k
	XCHG
	DAD	D
	LXI	D,A_FL
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	SHLD	X_draw_j
	LHLD	X_draw_j
	DAD	H
	LXI	D,A_vz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,16
	CALL	CMPS
	JNC	L52
	JMP	L51
L52:
	LHLD	X_draw_j
	DAD	H
	LXI	D,A_wx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_draw_k
	DAD	H
	LXI	D,A_pxa
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_draw_j
	DAD	H
	LXI	D,A_wy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_draw_k
	DAD	H
	LXI	D,A_pya
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_draw_k
	INX	H
	SHLD	X_draw_k
	JMP	L50
L51:
	LHLD	X_draw_k
	XCHG
	LHLD	X_draw_m
	XCHG
	CALL	CMPHD
	JNZ	L53
	LHLD	X_draw_f
	LXI	D,A_FC
	DAD	D
	MOV	A,M
	ORA	A
	JZ	L54
	LHLD	X_draw_m
	PUSH	H
	LHLD	X_draw_f
	LXI	D,A_FC
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	XCHG
	POP	H
	CALL	POLY
	JMP	L55
L54:
	LHLD	X_draw_p
	XCHG
	LHLD	X_draw_d
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_draw_q
	XCHG
	LHLD	X_draw_e
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_draw_r
	XCHG
	LHLD	X_draw_g
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_draw_k
	LHLD	X_draw_k
	LXI	D,127
	XCHG
	CALL	CMPS
	JNC	L56
	LXI	H,127
	SHLD	X_draw_k
L56:
	LHLD	X_draw_t
	LXI	D,2
	CALL	CMPHD
	JNZ	L57
	LHLD	X_draw_m
	PUSH	H
	LHLD	X_draw_k
	LXI	D,128
	DAD	D
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	LXI	D,A_ROK
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	XCHG
	POP	H
	CALL	POLY
	JMP	L58
L57:
	LHLD	X_draw_m
	PUSH	H
	LHLD	X_draw_k
	LXI	D,128
	DAD	D
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	LXI	D,A_LV
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	PUSH	H
	LHLD	X_draw_t
	DAD	H
	LXI	D,A_RAMP
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	DAD	D
	XCHG
	POP	H
	CALL	POLY
L58:
L55:
L53:
L49:
	LHLD	X_draw_f
	INX	H
	SHLD	X_draw_f
	JMP	L43
L44:
	RET
F_star:
	LXI	H,76
	CALL	RND
	LXI	D,65498
	DAD	D
	SHLD	X_star_a
	LXI	H,32
	CALL	RND
	LXI	D,65520
	DAD	D
	SHLD	X_star_b
	LXI	H,24
	CALL	RND
	LXI	D,9
	DAD	D
	SHLD	X_star_c
	LHLD	X_star_a
	XCHG
	LHLD	X_star_c
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_star_i
	DAD	H
	LXI	D,A_sx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_star_b
	XCHG
	LHLD	X_star_c
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_star_i
	DAD	H
	LXI	D,A_sy
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_star_c
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	PUSH	H
	LHLD	X_star_i
	DAD	H
	LXI	D,A_sz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	RET
F_stars:
	LXI	H,0
	SHLD	X_stars_i
L59:
	LHLD	X_stars_i
	LXI	D,10
	CALL	CMPS
	JNC	L60
	LHLD	X_stars_i
	DAD	H
	LXI	D,A_sx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_stars_i
	DAD	H
	LXI	D,A_sy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_stars_i
	DAD	H
	LXI	D,A_sz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	POP	H
	SHLD	X_turn_z
	POP	H
	SHLD	X_turn_y
	POP	H
	SHLD	X_turn_x
	CALL	F_turn
	LHLD	V_tx
	PUSH	H
	LHLD	X_stars_i
	DAD	H
	LXI	D,A_sx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_ty
	PUSH	H
	LHLD	X_stars_i
	DAD	H
	LXI	D,A_sy
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_tz
	XCHG
	LHLD	V_speed
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	LXI	D,65530
	DAD	D
	PUSH	H
	LHLD	X_stars_i
	DAD	H
	LXI	D,A_sz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_stars_i
	DAD	H
	LXI	D,A_sz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,60
	CALL	CMPS
	JNC	L62
	LHLD	X_stars_i
	SHLD	X_star_i
	CALL	F_star
L62:
	LHLD	X_stars_i
	DAD	H
	LXI	D,A_sx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_stars_i
	DAD	H
	LXI	D,A_sy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_stars_i
	DAD	H
	LXI	D,A_sz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	POP	H
	SHLD	X_proj_z
	POP	H
	SHLD	X_proj_y
	POP	H
	SHLD	X_proj_x
	CALL	F_proj
	LHLD	V_qx
	MOV	A,H
	ORA	A
	JM	L64
	LHLD	V_qx
	LXI	D,79
	XCHG
	CALL	CMPS
	JC	L64
	LHLD	V_qy
	MOV	A,H
	ORA	A
	JM	L64
	LHLD	V_qy
	LXI	D,33
	XCHG
	CALL	CMPS
	JNC	L63
L64:
	LHLD	X_stars_i
	SHLD	X_star_i
	CALL	F_star
	JMP	L65
L63:
	LHLD	V_qy
	CALL	ASR1
	LXI	D,80
	CALL	MULHD
	XCHG
	LHLD	V_qx
	XCHG
	DAD	D
	SHLD	X_stars_k
	LHLD	X_stars_k
	LXI	D,A_vb
	DAD	D
	MOV	A,M
	CPI	0
	JNZ	L66
	LXI	H,224
	PUSH	H
	LHLD	X_stars_k
	LXI	D,A_vb
	DAD	D
	POP	D
	MOV	M,E
L66:
L65:
L61:
	LHLD	X_stars_i
	INX	H
	SHLD	X_stars_i
	JMP	L59
L60:
	RET
F_world:
	LHLD	A_rx+8
	PUSH	H
	LHLD	A_ry+8
	PUSH	H
	LHLD	A_rz+8
	PUSH	H
	POP	H
	SHLD	X_turn_z
	POP	H
	SHLD	X_turn_y
	POP	H
	SHLD	X_turn_x
	CALL	F_turn
	LHLD	V_tx
	SHLD	A_rx+8
	LHLD	V_ty
	SHLD	A_ry+8
	LHLD	V_tz
	SHLD	A_rz+8
	LHLD	A_nx+8
	PUSH	H
	LHLD	A_ny+8
	PUSH	H
	LHLD	A_nz+8
	PUSH	H
	POP	H
	SHLD	X_turn_z
	POP	H
	SHLD	X_turn_y
	POP	H
	SHLD	X_turn_x
	CALL	F_turn
	LHLD	V_tx
	SHLD	A_nx+8
	LHLD	V_ty
	SHLD	A_ny+8
	LHLD	V_tz
	SHLD	A_nz+8
	LXI	H,4
	SHLD	X_tidy_i
	CALL	F_tidy
	LHLD	A_rz+8
	SHLD	V_plz
	LHLD	V_plz
	LXI	D,4000
	CALL	CMPS
	JNC	L67
	RET
L67:
	LHLD	A_rx+8
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	PUSH	H
	LHLD	A_ry+8
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	PUSH	H
	LHLD	V_plz
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	PUSH	H
	POP	H
	SHLD	X_proj_z
	POP	H
	SHLD	X_proj_y
	POP	H
	SHLD	X_proj_x
	CALL	F_proj
	LHLD	V_qx
	LXI	D,65526
	CALL	CMPS
	JC	L69
	LHLD	V_qx
	LXI	D,90
	XCHG
	CALL	CMPS
	JC	L69
	LHLD	V_qy
	LXI	D,65526
	CALL	CMPS
	JC	L69
	LHLD	V_qy
	LXI	D,44
	XCHG
	CALL	CMPS
	JNC	L68
L69:
	RET
L68:
	LXI	H,65527
	SHLD	X_world_i
L70:
	LHLD	X_world_i
	LXI	D,10
	CALL	CMPS
	JNC	L71
	LHLD	V_qy
	XCHG
	LHLD	X_world_i
	XCHG
	DAD	D
	SHLD	X_world_y
	LHLD	X_world_y
	MOV	A,H
	ORA	A
	JM	L73
	LHLD	X_world_y
	LXI	D,34
	CALL	CMPS
	JNC	L73
	LHLD	X_world_i
	LXI	D,9
	DAD	D
	DAD	H
	LXI	D,A_HW
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_world_h
	LHLD	V_qx
	XCHG
	LHLD	X_world_h
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_world_a
	LHLD	V_qx
	XCHG
	LHLD	X_world_h
	XCHG
	DAD	D
	INX	H
	SHLD	X_world_b
	LHLD	X_world_i
	LXI	D,9
	DAD	D
	DAD	H
	LXI	D,A_HT
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_world_a
	XCHG
	DAD	D
	SHLD	X_world_c
	LHLD	X_world_a
	MOV	A,H
	ORA	A
	JP	L74
	LXI	H,0
	SHLD	X_world_a
L74:
	LHLD	X_world_b
	LXI	D,80
	XCHG
	CALL	CMPS
	JNC	L75
	LXI	H,80
	SHLD	X_world_b
L75:
	LHLD	X_world_c
	MOV	A,H
	ORA	A
	JP	L76
	LXI	H,0
	SHLD	X_world_c
L76:
	LHLD	X_world_c
	LXI	D,80
	XCHG
	CALL	CMPS
	JNC	L77
	LXI	H,80
	SHLD	X_world_c
L77:
	LHLD	X_world_y
	MOV	A,L
	STA	V_hy
	LHLD	X_world_a
	XCHG
	LHLD	X_world_c
	XCHG
	CALL	CMPS
	JNC	L78
	LHLD	X_world_a
	MOV	A,L
	STA	V_ha
	LHLD	X_world_c
	MOV	A,L
	STA	V_hb1
	MVI	A,221
	STA	V_polc
	CALL	SPAN
L78:
	LHLD	X_world_c
	XCHG
	LHLD	X_world_b
	XCHG
	CALL	CMPS
	JNC	L79
	LHLD	X_world_c
	MOV	A,L
	STA	V_ha
	LHLD	X_world_b
	MOV	A,L
	STA	V_hb1
	MVI	A,204
	STA	V_polc
	CALL	SPAN
L79:
L73:
L72:
	LHLD	X_world_i
	INX	H
	SHLD	X_world_i
	JMP	L70
L71:
	RET
F_far:
	LXI	H,100
	CALL	RND
	LXI	D,65486
	DAD	D
	SHLD	X_far_a
	LHLD	X_far_a
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	RET
	RET
F_fresh:
	CALL	F_far
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	CALL	F_far
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,100
	CALL	RND
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	LXI	D,3800
	DAD	D
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,0
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,0
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,49280
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,0
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,16256
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,0
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,0
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_flee
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_level
	DAD	H
	LXI	D,12
	DAD	D
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_ene
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,8
	CALL	RND
	LXI	D,12
	DAD	D
	XCHG
	LHLD	V_level
	XCHG
	DAD	D
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_ovel
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_boss
	MOV	A,H
	ORA	L
	JZ	L80
	LHLD	X_fresh_i
	LXI	D,1
	CALL	CMPHD
	JNZ	L80
	LXI	H,75
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_ene
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,26
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_ovel
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,40
	SHLD	V_note
	LXI	H,16
	SHLD	V_told
L80:
	LHLD	X_fresh_i
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	CPI	2
	JNZ	L81
	LXI	H,6
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_ene
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,8
	CALL	RND
	LXI	D,5
	DAD	D
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_ovel
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,0
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,16256
	PUSH	H
	LHLD	X_fresh_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L81:
	RET
F_say:
	LHLD	X_say_n
	XCHG
	LHLD	V_fx
	XCHG
	XCHG
	CALL	CMPS
	JNC	L82
	LHLD	X_say_n
	SHLD	V_fx
L82:
	RET
F_noises:
	LHLD	V_fx
	MOV	A,H
	ORA	L
	JZ	L83
	LHLD	V_fx
	CALL	SND
	LXI	H,0
	SHLD	V_fx
	JMP	L84
L83:
	LHLD	V_lock
	MOV	A,H
	ORA	L
	JZ	L85
	LHLD	V_tick
	LXI	D,3
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JNZ	L85
	LXI	H,8
	CALL	SND
	JMP	L86
L85:
	LHLD	V_mt
	MOV	A,H
	ORA	L
	JZ	L87
	LHLD	V_mt
	DAD	H
	DAD	H
	LXI	D,12
	DAD	D
	LXI	D,500
	CALL	BEEP
	JMP	L88
L87:
	LHLD	V_jump
	MOV	A,H
	ORA	L
	JZ	L89
	LHLD	V_jump
	DAD	H
	DAD	H
	LXI	D,20
	DAD	D
	LXI	D,700
	CALL	BEEP
L89:
L88:
L86:
L84:
	LHLD	V_jing
	MOV	A,H
	ORA	L
	JZ	L90
	LHLD	V_bt
	MOV	A,H
	ORA	L
	JNZ	L90
	LHLD	V_jing
	CALL	SND
	LXI	H,0
	SHLD	V_jing
L90:
	RET
F_paint:
	LHLD	V_bt
	MOV	A,H
	ORA	L
	JZ	L91
	LXI	H,14
	XCHG
	LHLD	V_bt
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	CALL	ASR1
	LXI	D,2
	DAD	D
	CALL	RUMB
L91:
	CALL	FLUSH
	LXI	H,0
	CALL	RUMB
	RET
F_brief:
	LXI	H,0
	CALL	CAP
	LHLD	X_brief_k
	LXI	D,1
	CALL	CMPHD
	JNZ	L92
	LXI	H,T0
	CALL	PUTS
	JMP	L93
L92:
	LHLD	X_brief_k
	LXI	D,2
	CALL	CMPHD
	JNZ	L94
	LXI	H,T1
	CALL	PUTS
	JMP	L95
L94:
	LHLD	X_brief_k
	LXI	D,3
	CALL	CMPHD
	JNZ	L96
	LXI	H,T2
	CALL	PUTS
	JMP	L97
L96:
	LHLD	X_brief_k
	LXI	D,4
	CALL	CMPHD
	JNZ	L98
	LXI	H,T3
	CALL	PUTS
	JMP	L99
L98:
	LHLD	X_brief_k
	LXI	D,5
	CALL	CMPHD
	JNZ	L100
	LXI	H,T4
	CALL	PUTS
	JMP	L101
L100:
	LHLD	X_brief_k
	LXI	D,6
	CALL	CMPHD
	JNZ	L102
	LXI	H,T5
	CALL	PUTS
	JMP	L103
L102:
	LHLD	X_brief_k
	LXI	D,7
	CALL	CMPHD
	JNZ	L104
	LXI	H,T6
	CALL	PUTS
	JMP	L105
L104:
	LHLD	X_brief_k
	LXI	D,8
	CALL	CMPHD
	JNZ	L106
	LXI	H,T7
	CALL	PUTS
	JMP	L107
L106:
	LHLD	X_brief_k
	LXI	D,9
	CALL	CMPHD
	JNZ	L108
	LXI	H,T8
	CALL	PUTS
	JMP	L109
L108:
	LHLD	X_brief_k
	LXI	D,10
	CALL	CMPHD
	JNZ	L110
	LXI	H,T9
	CALL	PUTS
	JMP	L111
L110:
	LHLD	X_brief_k
	LXI	D,11
	CALL	CMPHD
	JNZ	L112
	LXI	H,T10
	CALL	PUTS
	JMP	L113
L112:
	LHLD	X_brief_k
	LXI	D,12
	CALL	CMPHD
	JNZ	L114
	LXI	H,T11
	CALL	PUTS
	JMP	L115
L114:
	LHLD	X_brief_k
	LXI	D,13
	CALL	CMPHD
	JNZ	L116
	LXI	H,T12
	CALL	PUTS
	JMP	L117
L116:
	LHLD	X_brief_k
	LXI	D,14
	CALL	CMPHD
	JNZ	L118
	LXI	H,T13
	CALL	PUTS
	JMP	L119
L118:
	LHLD	X_brief_k
	LXI	D,15
	CALL	CMPHD
	JNZ	L120
	LXI	H,T14
	CALL	PUTS
	JMP	L121
L120:
	LHLD	X_brief_k
	LXI	D,16
	CALL	CMPHD
	JNZ	L122
	LXI	H,T15
	CALL	PUTS
	JMP	L123
L122:
	LHLD	X_brief_k
	LXI	D,17
	CALL	CMPHD
	JNZ	L124
	LXI	H,T16
	CALL	PUTS
	JMP	L125
L124:
	LHLD	X_brief_k
	LXI	D,18
	CALL	CMPHD
	JNZ	L126
	LXI	H,T17
	CALL	PUTS
	JMP	L127
L126:
	LHLD	X_brief_k
	LXI	D,19
	CALL	CMPHD
	JNZ	L128
	LXI	H,T18
	CALL	PUTS
	JMP	L129
L128:
	LHLD	X_brief_k
	LXI	D,20
	CALL	CMPHD
	JNZ	L130
	LXI	H,T19
	CALL	PUTS
	LHLD	V_kills
	SHLD	X_brief_a
	LHLD	X_brief_a
	LXI	D,99
	XCHG
	CALL	CMPS
	JNC	L131
	LXI	H,99
	SHLD	X_brief_a
L131:
	LHLD	X_brief_a
	CALL	NUM2
	LXI	H,T20
	CALL	PUTS
	JMP	L132
L130:
	LHLD	X_brief_k
	LXI	D,21
	CALL	CMPHD
	JNZ	L133
	LXI	H,T21
	CALL	PUTS
L133:
L132:
L129:
L127:
L125:
L123:
L121:
L119:
L117:
L115:
L113:
L111:
L109:
L107:
L105:
L103:
L101:
L99:
L97:
L95:
L93:
	CALL	CAPX
	CALL	LEDGO
	RET
F_dials:
	LHLD	V_told
	MOV	A,H
	ORA	L
	JZ	L134
	LHLD	V_told
	LXI	D,6
	CALL	CMPHD
	JNZ	L135
	LHLD	V_tick
	LXI	D,4
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L134
L135:
	LHLD	V_told
	SHLD	X_brief_k
	CALL	F_brief
	RET
L134:
	LXI	H,0
	CALL	CAP
	LHLD	V_lock
	MOV	A,H
	ORA	L
	JZ	L136
	LHLD	V_tick
	LXI	D,2
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L136
	LXI	H,T22
	CALL	PUTS
	JMP	L137
L136:
	LXI	H,T23
	CALL	PUTS
L137:
	LHLD	V_shield
	LXI	D,10
	CALL	FMUL
	LXI	D,63
	DAD	D
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	LXI	D,5
	CALL	LBAR
	LXI	H,T24
	CALL	PUTS
	LHLD	V_energy
	LXI	D,7
	DAD	D
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	LXI	D,4
	CALL	LBAR
	LXI	H,T25
	CALL	PUTS
	LHLD	V_heat
	LXI	D,6
	CALL	FMUL
	LXI	D,32
	DAD	D
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	LXI	D,3
	CALL	LBAR
	LXI	H,T26
	CALL	PUTS
	LHLD	V_kills
	SHLD	X_dials_a
	LHLD	X_dials_a
	LXI	D,99
	XCHG
	CALL	CMPS
	JNC	L138
	LXI	H,99
	SHLD	X_dials_a
L138:
	LHLD	X_dials_a
	CALL	NUM2
	LXI	H,T27
	CALL	PUTS
	LXI	H,48
	XCHG
	LHLD	V_missiles
	XCHG
	DAD	D
	CALL	PUTCH
	CALL	CAPX
	CALL	LEDGO
	RET
F_rush:
	LXI	H,0
	CALL	CAP
	LXI	H,0
	SHLD	X_rush_i
L139:
	LHLD	X_rush_i
	LXI	D,24
	CALL	CMPS
	JNC	L140
	LHLD	X_rush_i
	XCHG
	LHLD	X_rush_f
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	LXI	D,3
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L142
	LXI	H,32
	CALL	PUTCH
	JMP	L143
L142:
	LXI	H,62
	CALL	PUTCH
L143:
L141:
	LHLD	X_rush_i
	INX	H
	SHLD	X_rush_i
	JMP	L139
L140:
	CALL	CAPX
	CALL	LEDGO
	RET
F_hurt:
	LXI	H,1
	SHLD	V_flash
	LXI	H,5
	SHLD	X_say_n
	CALL	F_say
	LHLD	V_shield
	XCHG
	LHLD	X_hurt_n
	XCHG
	CALL	CMPS
	JC	L144
	LHLD	V_shield
	XCHG
	LHLD	X_hurt_n
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	V_shield
	RET
L144:
	LHLD	X_hurt_n
	XCHG
	LHLD	V_shield
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_hurt_n
	LXI	H,0
	SHLD	V_shield
	LHLD	V_energy
	XCHG
	LHLD	X_hurt_n
	XCHG
	XCHG
	CALL	CMPS
	JNC	L145
	LHLD	V_energy
	XCHG
	LHLD	X_hurt_n
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	V_energy
	JMP	L146
L145:
	LXI	H,0
	SHLD	V_energy
L146:
	RET
F_pilot:
	LHLD	X_pilot_i
	SHLD	X_setm_i
	CALL	F_setm
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	NEGH
	SHLD	X_pilot_x
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	NEGH
	SHLD	X_pilot_y
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	NEGH
	SHLD	X_pilot_z
	LXI	H,0
	SHLD	X_pilot_n
L147:
	LHLD	X_pilot_x
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,73
	XCHG
	CALL	CMPS
	JC	L149
	LHLD	X_pilot_y
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,73
	XCHG
	CALL	CMPS
	JC	L149
	LHLD	X_pilot_z
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,73
	XCHG
	CALL	CMPS
	JNC	L148
L149:
	LHLD	X_pilot_x
	CALL	ASR1
	SHLD	X_pilot_x
	LHLD	X_pilot_y
	CALL	ASR1
	SHLD	X_pilot_y
	LHLD	X_pilot_z
	CALL	ASR1
	SHLD	X_pilot_z
	JMP	L147
L148:
	LHLD	X_pilot_x
	XCHG
	LHLD	V_m6
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_pilot_y
	XCHG
	LHLD	V_m7
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_pilot_z
	XCHG
	LHLD	V_m8
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_pilot_f
	LHLD	X_pilot_x
	XCHG
	LHLD	V_m3
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_pilot_y
	XCHG
	LHLD	V_m4
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_pilot_z
	XCHG
	LHLD	V_m5
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_pilot_u
	LHLD	X_pilot_x
	XCHG
	LHLD	V_m0
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_pilot_y
	XCHG
	LHLD	V_m1
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_pilot_z
	XCHG
	LHLD	V_m2
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_pilot_s
	LHLD	X_pilot_i
	SHLD	X_dists_i
	CALL	F_dists
	SHLD	X_pilot_d
	LXI	H,0
	SHLD	X_dists_i
	CALL	F_dists
	LXI	D,1700
	CALL	CMPS
	JNC	L150
	LXI	H,12
	PUSH	H
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_flee
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	JMP	L151
L150:
	LHLD	X_pilot_d
	LXI	D,2500
	CALL	CMPS
	JNC	L152
	LXI	H,120
	CALL	RND
	MOV	A,H
	ORA	L
	JNZ	L152
	LXI	H,20
	CALL	RND
	LXI	D,30
	DAD	D
	PUSH	H
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_flee
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L152:
L151:
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_flee
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JZ	L153
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_flee
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DCX	H
	PUSH	H
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_flee
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_pilot_u
	CALL	NEGH
	SHLD	X_pilot_u
	LHLD	X_pilot_s
	CALL	NEGH
	SHLD	X_pilot_s
	JMP	L154
L153:
	LHLD	X_pilot_d
	LXI	D,1000
	CALL	CMPS
	JNC	L155
	LXI	H,16
	CALL	RND
	LXI	D,24
	DAD	D
	PUSH	H
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_flee
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	JMP	L156
L155:
	LHLD	X_pilot_f
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L157
	LHLD	X_pilot_u
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,14
	CALL	CMPS
	JNC	L157
	LHLD	X_pilot_s
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,14
	CALL	CMPS
	JNC	L157
	LHLD	X_pilot_d
	LXI	D,4500
	CALL	CMPS
	JNC	L157
	LXI	H,3
	SHLD	V_lock
L157:
L156:
L154:
	LHLD	X_pilot_f
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L158
	LHLD	X_pilot_d
	LXI	D,4500
	CALL	CMPS
	JNC	L158
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_flee
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JNZ	L158
	LHLD	X_pilot_u
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,9
	CALL	CMPS
	JNC	L158
	LHLD	X_pilot_s
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,9
	CALL	CMPS
	JNC	L158
	LXI	H,4
	CALL	RND
	MOV	A,H
	ORA	L
	JNZ	L158
	LHLD	X_pilot_i
	INX	H
	SHLD	V_foe
	LXI	H,4
	SHLD	X_say_n
	CALL	F_say
	LXI	H,2
	CALL	RND
	MOV	A,H
	ORA	L
	JZ	L159
	LXI	H,3
	XCHG
	LHLD	V_level
	XCHG
	DAD	D
	SHLD	X_hurt_n
	CALL	F_hurt
L159:
L158:
	LHLD	X_pilot_f
	MOV	A,H
	ORA	A
	JP	L160
	LHLD	X_pilot_u
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,6
	CALL	CMPS
	JNC	L160
	LXI	H,20
	SHLD	X_pilot_u
L160:
	LHLD	X_pilot_u
	LXI	D,4
	XCHG
	CALL	CMPS
	JNC	L161
	LHLD	X_pilot_i
	SHLD	X_nod_i
	LXI	H,7
	SHLD	X_nod_a
	CALL	F_nod
L161:
	LHLD	X_pilot_u
	LXI	D,65532
	CALL	CMPS
	JNC	L162
	LHLD	X_pilot_i
	SHLD	X_nod_i
	LXI	H,65529
	SHLD	X_nod_a
	CALL	F_nod
L162:
	LXI	H,0
	SHLD	X_pilot_a
	LHLD	X_pilot_s
	LXI	D,4
	XCHG
	CALL	CMPS
	JNC	L163
	LXI	H,7
	SHLD	X_pilot_a
L163:
	LHLD	X_pilot_s
	LXI	D,65532
	CALL	CMPS
	JNC	L164
	LXI	H,65529
	SHLD	X_pilot_a
L164:
	LHLD	X_pilot_a
	MOV	A,H
	ORA	L
	JZ	L165
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	V_m0
	XCHG
	LHLD	X_pilot_a
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	V_m1
	XCHG
	LHLD	X_pilot_a
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	V_m2
	XCHG
	LHLD	X_pilot_a
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_pilot_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_pilot_i
	SHLD	X_spin_i
	LHLD	X_pilot_a
	SHLD	X_spin_a
	CALL	F_spin
L165:
	RET
F_burst:
	LHLD	X_burst_x
	SHLD	V_bx
	LHLD	X_burst_y
	SHLD	V_by
	LXI	H,14
	SHLD	V_bt
	LXI	H,0
	SHLD	X_burst_i
L166:
	LHLD	X_burst_i
	LXI	D,28
	CALL	CMPS
	JNC	L167
	LXI	H,31
	CALL	RND
	LXI	D,65521
	DAD	D
	PUSH	H
	LHLD	X_burst_i
	DAD	H
	LXI	D,A_ex
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,25
	CALL	RND
	LXI	D,65524
	DAD	D
	PUSH	H
	LHLD	X_burst_i
	DAD	H
	LXI	D,A_ey
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L168:
	LHLD	X_burst_i
	INX	H
	SHLD	X_burst_i
	JMP	L166
L167:
	RET
F_welcome:
	LXI	H,0
	SHLD	X_setm_i
	CALL	F_setm
	LHLD	A_ox+0
	CALL	NEGH
	SHLD	X_welcome_x
	LHLD	A_oy+0
	CALL	NEGH
	SHLD	X_welcome_y
	LHLD	A_oz+0
	CALL	NEGH
	SHLD	X_welcome_z
L169:
	LHLD	X_welcome_x
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,73
	XCHG
	CALL	CMPS
	JC	L171
	LHLD	X_welcome_y
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,73
	XCHG
	CALL	CMPS
	JC	L171
	LHLD	X_welcome_z
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,73
	XCHG
	CALL	CMPS
	JNC	L170
L171:
	LHLD	X_welcome_x
	CALL	ASR1
	SHLD	X_welcome_x
	LHLD	X_welcome_y
	CALL	ASR1
	SHLD	X_welcome_y
	LHLD	X_welcome_z
	CALL	ASR1
	SHLD	X_welcome_z
	JMP	L169
L170:
	LHLD	X_welcome_x
	XCHG
	LHLD	V_m6
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_welcome_y
	XCHG
	LHLD	V_m7
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_welcome_z
	XCHG
	LHLD	V_m8
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_welcome_f
	LHLD	X_welcome_x
	XCHG
	LHLD	V_m3
	XCHG
	CALL	FMUL
	PUSH	H
	LHLD	X_welcome_y
	XCHG
	LHLD	V_m4
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_welcome_z
	XCHG
	LHLD	V_m5
	XCHG
	CALL	FMUL
	XCHG
	POP	H
	DAD	D
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	SHLD	X_welcome_u
	LHLD	X_welcome_f
	MOV	A,H
	ORA	A
	JP	L172
	LHLD	X_welcome_u
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,6
	CALL	CMPS
	JNC	L172
	LXI	H,20
	SHLD	X_welcome_u
L172:
	LHLD	X_welcome_u
	LXI	D,2
	XCHG
	CALL	CMPS
	JNC	L173
	LXI	H,0
	SHLD	X_nod_i
	LXI	H,5
	SHLD	X_nod_a
	CALL	F_nod
L173:
	LHLD	X_welcome_u
	LXI	D,65534
	CALL	CMPS
	JNC	L174
	LXI	H,0
	SHLD	X_nod_i
	LXI	H,65531
	SHLD	X_nod_a
	CALL	F_nod
L174:
	LXI	H,0
	SHLD	X_spin_i
	LXI	H,5
	SHLD	X_spin_a
	CALL	F_spin
	RET
F_boom:
	LHLD	X_boom_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,60
	XCHG
	CALL	CMPS
	JNC	L175
	LHLD	X_boom_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_boom_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_boom_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	POP	H
	SHLD	X_proj_z
	POP	H
	SHLD	X_proj_y
	POP	H
	SHLD	X_proj_x
	CALL	F_proj
	LHLD	V_qx
	SHLD	X_burst_x
	LHLD	V_qy
	SHLD	X_burst_y
	CALL	F_burst
L175:
	LXI	H,14
	SHLD	X_say_n
	CALL	F_say
	LXI	H,60
	CALL	RND
	LXI	D,50
	DAD	D
	PUSH	H
	LHLD	X_boom_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_boom_i
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	CPI	1
	JNZ	L176
	LXI	H,100
	CALL	RND
	LXI	D,100
	DAD	D
	PUSH	H
	LXI	H,8
	XCHG
	LHLD	V_level
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_boom_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,3
	XCHG
	LHLD	X_boom_i
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_boom_a
	LHLD	X_boom_a
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JZ	L177
	LHLD	X_boom_a
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,100
	CALL	CMPS
	JNC	L177
	LXI	H,100
	CALL	RND
	LXI	D,100
	DAD	D
	PUSH	H
	LHLD	X_boom_a
	DAD	H
	LXI	D,A_dead
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L177:
L176:
	RET
F_move:
	LHLD	X_move_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	POP	H
	SHLD	X_turn_z
	POP	H
	SHLD	X_turn_y
	POP	H
	SHLD	X_turn_x
	CALL	F_turn
	LHLD	V_tx
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_ty
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_tz
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_move_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	POP	H
	SHLD	X_turn_z
	POP	H
	SHLD	X_turn_y
	POP	H
	SHLD	X_turn_x
	CALL	F_turn
	LHLD	V_tx
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_rx
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_ty
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ry
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_tz
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_rz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_move_i
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	CPI	1
	JNZ	L178
	LHLD	X_move_i
	SHLD	X_pilot_i
	CALL	F_pilot
	JMP	L179
L178:
	LHLD	X_move_i
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	CPI	0
	JNZ	L180
	CALL	F_welcome
	JMP	L181
L180:
	LHLD	X_move_i
	SHLD	X_spin_i
	LXI	H,11
	SHLD	X_spin_a
	CALL	F_spin
	LHLD	X_move_i
	SHLD	X_nod_i
	LXI	H,5
	SHLD	X_nod_a
	CALL	F_nod
L181:
L179:
	LHLD	X_move_i
	SHLD	X_tidy_i
	CALL	F_tidy
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ovel
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_move_a
	LHLD	X_move_i
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	CPI	1
	JNZ	L182
	LHLD	X_move_i
	SHLD	X_dists_i
	CALL	F_dists
	LXI	D,4500
	XCHG
	CALL	CMPS
	JNC	L182
	LXI	H,60
	SHLD	X_move_a
L182:
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_nx
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	XCHG
	LHLD	X_move_a
	XCHG
	CALL	FMUL
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ny
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	XCHG
	LHLD	X_move_a
	XCHG
	CALL	FMUL
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DAD	H
	SBB	A
	MOV	L,H
	MOV	H,A
	XCHG
	LHLD	X_move_a
	XCHG
	CALL	FMUL
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	POP	H
	DAD	D
	PUSH	H
	POP	H
	SHLD	X_turn_z
	POP	H
	SHLD	X_turn_y
	POP	H
	SHLD	X_turn_x
	CALL	F_turn
	LHLD	V_tx
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_ty
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_tz
	PUSH	H
	LHLD	V_speed
	DAD	H
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_move_i
	SHLD	X_dists_i
	CALL	F_dists
	SHLD	X_move_d
	LHLD	X_move_d
	LXI	D,14000
	XCHG
	CALL	CMPS
	JNC	L183
	LHLD	X_move_i
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	ORA	A
	JZ	L184
	LHLD	X_move_i
	SHLD	X_fresh_i
	CALL	F_fresh
	JMP	L185
L184:
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L185:
L183:
	LHLD	X_move_i
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	ORA	A
	JZ	L186
	LHLD	X_move_d
	LXI	D,190
	CALL	CMPS
	JNC	L187
	LXI	H,20
	SHLD	X_hurt_n
	CALL	F_hurt
	LHLD	X_move_i
	SHLD	X_boom_i
	CALL	F_boom
L187:
	JMP	L188
L186:
	LHLD	X_move_d
	LXI	D,900
	CALL	CMPS
	JNC	L189
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L190
	LHLD	X_move_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,54536
	CALL	CMPS
	JNC	L190
	LHLD	V_speed
	LXI	D,16
	XCHG
	CALL	CMPS
	JNC	L191
	LXI	H,7
	SHLD	V_told
	LXI	H,4
	SHLD	V_note
	JMP	L192
L191:
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,190
	XCHG
	CALL	CMPS
	JC	L194
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,190
	XCHG
	CALL	CMPS
	JNC	L193
L194:
	LXI	H,8
	SHLD	V_told
	LXI	H,4
	SHLD	V_note
L193:
L192:
	JMP	L195
L190:
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L196
	LXI	H,8
	SHLD	V_told
	LXI	H,4
	SHLD	V_note
L196:
L195:
	LHLD	X_move_d
	LXI	D,560
	CALL	CMPS
	JNC	L197
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L198
	LHLD	X_move_i
	DAD	H
	LXI	D,A_nz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,54536
	CALL	CMPS
	JNC	L198
	LHLD	V_speed
	LXI	D,16
	XCHG
	CALL	CMPS
	JC	L198
	LHLD	X_move_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,200
	CALL	CMPS
	JNC	L198
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_abs__a
	CALL	F_abs_
	LXI	D,200
	CALL	CMPS
	JNC	L198
	LXI	H,1
	SHLD	V_docked
	JMP	L199
L198:
	LHLD	X_move_d
	LXI	D,430
	CALL	CMPS
	JNC	L200
	LXI	H,8
	SHLD	X_hurt_n
	CALL	F_hurt
	LXI	H,0
	SHLD	V_speed
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L201
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,260
	DAD	D
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	JMP	L202
L201:
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,65276
	DAD	D
	PUSH	H
	LHLD	X_move_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L202:
L200:
L199:
L197:
L189:
L188:
	RET
F_earn:
	LHLD	V_cash
	XCHG
	LHLD	X_earn_n
	XCHG
	DAD	D
	SHLD	V_cash
	LHLD	V_cash
	LXI	D,30000
	XCHG
	CALL	CMPS
	JNC	L203
	LXI	H,30000
	SHLD	V_cash
L203:
	RET
F_bagged:
	LHLD	V_kills
	LXI	D,1000
	CALL	CMPS
	JNC	L204
	LHLD	V_kills
	INX	H
	SHLD	V_kills
L204:
	LHLD	V_level
	DAD	H
	DAD	H
	DAD	H
	LXI	D,30
	DAD	D
	SHLD	X_earn_n
	CALL	F_earn
	LXI	H,40
	SHLD	V_note
	LXI	H,1
	SHLD	V_told
	LXI	H,9
	SHLD	V_jing
	LHLD	V_job
	LXI	D,2
	CALL	CMPHD
	JNZ	L205
	LHLD	V_cur
	XCHG
	LHLD	V_jobat
	XCHG
	CALL	CMPHD
	JNZ	L205
	LXI	H,3
	SHLD	V_job
	LXI	H,15
	SHLD	V_told
L205:
	LHLD	V_boss
	MOV	A,H
	ORA	L
	JZ	L206
	LHLD	X_bagged_i
	LXI	D,1
	CALL	CMPHD
	JNZ	L206
	LXI	H,0
	SHLD	V_boss
	LXI	H,6
	SHLD	V_tale
	LXI	H,90
	SHLD	V_note
	LXI	H,17
	SHLD	V_told
	LXI	H,10
	SHLD	V_jing
	LXI	H,1000
	SHLD	X_earn_n
	CALL	F_earn
L206:
	RET
F_shoot:
	LHLD	V_heat
	LXI	D,7
	DAD	D
	PUSH	H
	LHLD	V_cooler
	DAD	H
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	V_heat
	LXI	H,1
	SHLD	V_zap
	LXI	H,1
	SHLD	X_say_n
	CALL	F_say
	LXI	H,65535
	SHLD	X_shoot_b
	LXI	H,6000
	SHLD	X_shoot_d
	LXI	H,1
	SHLD	X_shoot_i
L207:
	LHLD	X_shoot_i
	LXI	D,4
	CALL	CMPS
	JNC	L208
	LHLD	X_shoot_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JNZ	L210
	LHLD	X_shoot_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,60
	XCHG
	CALL	CMPS
	JNC	L210
	LHLD	X_shoot_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_shoot_d
	XCHG
	CALL	CMPS
	JNC	L210
	LHLD	X_shoot_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	LXI	D,150
	DAD	D
	SHLD	X_shoot_a
	LHLD	X_shoot_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_abs__a
	CALL	F_abs_
	XCHG
	LHLD	X_shoot_a
	XCHG
	CALL	CMPS
	JNC	L211
	LHLD	X_shoot_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_abs__a
	CALL	F_abs_
	XCHG
	LHLD	X_shoot_a
	XCHG
	CALL	CMPS
	JNC	L211
	LHLD	X_shoot_i
	SHLD	X_shoot_b
	LHLD	X_shoot_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_shoot_d
L211:
L210:
L209:
	LHLD	X_shoot_i
	INX	H
	SHLD	X_shoot_i
	JMP	L207
L208:
	LHLD	X_shoot_b
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L212
	LHLD	X_shoot_b
	SHLD	V_hitat
	LHLD	V_laser
	DAD	H
	LXI	D,A_GUN
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_shoot_a
	LHLD	X_shoot_b
	DAD	H
	LXI	D,A_ene
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_shoot_a
	XCHG
	XCHG
	CALL	CMPS
	JNC	L213
	LHLD	X_shoot_b
	DAD	H
	LXI	D,A_ene
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_shoot_a
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_shoot_b
	DAD	H
	LXI	D,A_ene
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,2
	SHLD	X_say_n
	CALL	F_say
	LHLD	X_shoot_b
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	CPI	1
	JNZ	L214
	LXI	H,4
	CALL	RND
	MOV	A,H
	ORA	L
	JNZ	L214
	LXI	H,10
	PUSH	H
	LHLD	X_shoot_b
	DAD	H
	LXI	D,A_flee
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L214:
	JMP	L215
L213:
	LHLD	X_shoot_b
	SHLD	X_boom_i
	CALL	F_boom
	LHLD	X_shoot_b
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	CPI	1
	JNZ	L216
	LHLD	X_shoot_b
	SHLD	X_bagged_i
	CALL	F_bagged
	JMP	L217
L216:
	LXI	H,5
	SHLD	X_earn_n
	CALL	F_earn
	LXI	H,40
	SHLD	V_note
	LXI	H,2
	SHLD	V_told
L217:
L215:
L212:
	RET
F_tri:
	LHLD	X_tri_a
	SHLD	A_pxa+0
	LHLD	X_tri_b
	SHLD	A_pya+0
	LHLD	X_tri_c
	SHLD	A_pxa+2
	LHLD	X_tri_d
	SHLD	A_pya+2
	LHLD	X_tri_e
	SHLD	A_pxa+4
	LHLD	X_tri_f
	SHLD	A_pya+4
	LXI	H,3
	XCHG
	LHLD	X_tri_k
	XCHG
	CALL	POLY
	RET
F_effects:
	LHLD	V_zap
	MOV	A,H
	ORA	L
	JZ	L218
	LXI	H,8
	SHLD	X_tri_a
	LXI	H,33
	SHLD	X_tri_b
	LXI	H,15
	SHLD	X_tri_c
	LXI	H,33
	SHLD	X_tri_d
	LXI	H,40
	SHLD	X_tri_e
	LXI	H,17
	SHLD	X_tri_f
	LXI	H,187
	SHLD	X_tri_k
	CALL	F_tri
	LXI	H,64
	SHLD	X_tri_a
	LXI	H,33
	SHLD	X_tri_b
	LXI	H,71
	SHLD	X_tri_c
	LXI	H,33
	SHLD	X_tri_d
	LXI	H,40
	SHLD	X_tri_e
	LXI	H,17
	SHLD	X_tri_f
	LXI	H,187
	SHLD	X_tri_k
	CALL	F_tri
	LXI	H,0
	SHLD	V_zap
L218:
	LHLD	V_mt
	MOV	A,H
	ORA	L
	JZ	L219
	LHLD	V_mb
	SHLD	X_effects_i
	LHLD	V_mt
	DCX	H
	SHLD	V_mt
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JZ	L220
	LXI	H,0
	SHLD	V_mt
	JMP	L221
L220:
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,100
	XCHG
	CALL	CMPS
	JNC	L222
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	POP	H
	SHLD	X_proj_z
	POP	H
	SHLD	X_proj_y
	POP	H
	SHLD	X_proj_x
	CALL	F_proj
	LHLD	V_mt
	SHLD	X_effects_k
	LXI	H,40
	XCHG
	LHLD	V_qx
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	XCHG
	LHLD	X_effects_k
	XCHG
	CALL	FMUL
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	LHLD	V_qx
	XCHG
	DAD	D
	PUSH	H
	LXI	H,33
	XCHG
	LHLD	V_qy
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	XCHG
	LHLD	X_effects_k
	XCHG
	CALL	FMUL
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	LHLD	V_qy
	XCHG
	DAD	D
	PUSH	H
	LXI	H,6
	PUSH	H
	LXI	H,14
	PUSH	H
	POP	H
	SHLD	X_mark_c
	POP	H
	SHLD	X_mark_g
	POP	H
	SHLD	X_mark_y
	POP	H
	SHLD	X_mark_x
	CALL	F_mark
	LXI	H,40
	XCHG
	LHLD	V_qx
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_effects_k
	INX	H
	XCHG
	POP	H
	CALL	FMUL
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	LHLD	V_qx
	XCHG
	DAD	D
	PUSH	H
	LXI	H,33
	XCHG
	LHLD	V_qy
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_effects_k
	INX	H
	XCHG
	POP	H
	CALL	FMUL
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	LHLD	V_qy
	XCHG
	DAD	D
	PUSH	H
	LXI	H,2
	PUSH	H
	LXI	H,11
	PUSH	H
	POP	H
	SHLD	X_mark_c
	POP	H
	SHLD	X_mark_g
	POP	H
	SHLD	X_mark_y
	POP	H
	SHLD	X_mark_x
	CALL	F_mark
L222:
L221:
	LHLD	V_mt
	MOV	A,H
	ORA	L
	JNZ	L223
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JNZ	L223
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_ene
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,30
	XCHG
	CALL	CMPS
	JNC	L224
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_ene
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,65506
	DAD	D
	PUSH	H
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_ene
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LXI	H,20
	PUSH	H
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_flee
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_qx
	SHLD	X_burst_x
	LHLD	V_qy
	SHLD	X_burst_y
	CALL	F_burst
	JMP	L225
L224:
	LHLD	X_effects_i
	SHLD	X_boom_i
	CALL	F_boom
	LHLD	X_effects_i
	SHLD	X_bagged_i
	CALL	F_bagged
L225:
L223:
L219:
	LHLD	V_foe
	MOV	A,H
	ORA	L
	JZ	L226
	LHLD	V_foe
	DCX	H
	SHLD	X_effects_i
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,60
	XCHG
	CALL	CMPS
	JNC	L227
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	POP	H
	SHLD	X_proj_z
	POP	H
	SHLD	X_proj_y
	POP	H
	SHLD	X_proj_x
	CALL	F_proj
	LHLD	V_qx
	LXI	D,65496
	DAD	D
	DAD	H
	LXI	D,40
	DAD	D
	SHLD	X_effects_a
	LHLD	V_qx
	PUSH	H
	LHLD	V_qy
	PUSH	H
	LXI	H,20
	CALL	RND
	LXI	D,30
	DAD	D
	PUSH	H
	LXI	H,33
	PUSH	H
	LXI	H,20
	CALL	RND
	LXI	D,34
	DAD	D
	PUSH	H
	LXI	H,33
	PUSH	H
	LXI	H,187
	PUSH	H
	POP	H
	SHLD	X_tri_k
	POP	H
	SHLD	X_tri_f
	POP	H
	SHLD	X_tri_e
	POP	H
	SHLD	X_tri_d
	POP	H
	SHLD	X_tri_c
	POP	H
	SHLD	X_tri_b
	POP	H
	SHLD	X_tri_a
	CALL	F_tri
L227:
	LXI	H,0
	SHLD	V_foe
L226:
	LHLD	V_bt
	MOV	A,H
	ORA	L
	JZ	L228
	LXI	H,15
	XCHG
	LHLD	V_bt
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_effects_r
	LHLD	X_effects_r
	LXI	D,4
	CALL	CMPS
	JNC	L229
	LHLD	X_effects_r
	INX	H
	INX	H
	SHLD	X_effects_a
	LHLD	V_bx
	XCHG
	LHLD	X_effects_a
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	DCX	H
	DCX	H
	PUSH	H
	LHLD	V_by
	PUSH	H
	LHLD	V_bx
	XCHG
	LHLD	X_effects_a
	XCHG
	DAD	D
	INX	H
	INX	H
	PUSH	H
	LHLD	V_by
	PUSH	H
	LHLD	V_bx
	PUSH	H
	LHLD	V_by
	XCHG
	LHLD	X_effects_a
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LXI	H,255
	PUSH	H
	POP	H
	SHLD	X_tri_k
	POP	H
	SHLD	X_tri_f
	POP	H
	SHLD	X_tri_e
	POP	H
	SHLD	X_tri_d
	POP	H
	SHLD	X_tri_c
	POP	H
	SHLD	X_tri_b
	POP	H
	SHLD	X_tri_a
	CALL	F_tri
	LHLD	V_bx
	XCHG
	LHLD	X_effects_a
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	DCX	H
	DCX	H
	PUSH	H
	LHLD	V_by
	INX	H
	PUSH	H
	LHLD	V_bx
	XCHG
	LHLD	X_effects_a
	XCHG
	DAD	D
	INX	H
	INX	H
	PUSH	H
	LHLD	V_by
	INX	H
	PUSH	H
	LHLD	V_bx
	PUSH	H
	LHLD	V_by
	XCHG
	LHLD	X_effects_a
	XCHG
	DAD	D
	PUSH	H
	LXI	H,187
	PUSH	H
	POP	H
	SHLD	X_tri_k
	POP	H
	SHLD	X_tri_f
	POP	H
	SHLD	X_tri_e
	POP	H
	SHLD	X_tri_d
	POP	H
	SHLD	X_tri_c
	POP	H
	SHLD	X_tri_b
	POP	H
	SHLD	X_tri_a
	CALL	F_tri
L229:
	LXI	H,0
	SHLD	X_effects_i
L230:
	LHLD	X_effects_i
	LXI	D,28
	CALL	CMPS
	JNC	L231
	LHLD	X_effects_i
	LXI	D,3
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	XCHG
	LHLD	X_effects_r
	XCHG
	DAD	D
	LXI	D,A_BURN
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	SHLD	X_effects_a
	LHLD	X_effects_a
	MOV	A,H
	ORA	L
	JZ	L233
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_ex
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_effects_r
	XCHG
	CALL	FMUL
	SHLD	X_effects_x
	LHLD	X_effects_i
	DAD	H
	LXI	D,A_ey
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_effects_r
	XCHG
	CALL	FMUL
	SHLD	X_effects_y
	LHLD	X_effects_i
	LXI	D,16
	CALL	CMPS
	JNC	L234
	LHLD	X_effects_x
	CALL	ASR1
	SHLD	X_effects_x
	LHLD	X_effects_y
	CALL	ASR1
	SHLD	X_effects_y
L234:
	LHLD	X_effects_x
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	LHLD	V_bx
	XCHG
	DAD	D
	PUSH	H
	LHLD	X_effects_y
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	LHLD	V_by
	XCHG
	DAD	D
	PUSH	H
	LHLD	X_effects_a
	PUSH	H
	LXI	H,11
	PUSH	H
	POP	H
	SHLD	X_mark_c
	POP	H
	SHLD	X_mark_g
	POP	H
	SHLD	X_mark_y
	POP	H
	SHLD	X_mark_x
	CALL	F_mark
L233:
L232:
	LHLD	X_effects_i
	INX	H
	SHLD	X_effects_i
	JMP	L230
L231:
	LHLD	V_bt
	DCX	H
	SHLD	V_bt
L228:
	LHLD	V_hitat
	MOV	A,H
	ORA	L
	JZ	L235
	LXI	H,0
	SHLD	X_effects_i
L236:
	LHLD	X_effects_i
	LXI	D,5
	CALL	CMPS
	JNC	L237
	LXI	H,9
	CALL	RND
	LXI	D,36
	DAD	D
	PUSH	H
	LXI	H,7
	CALL	RND
	LXI	D,14
	DAD	D
	PUSH	H
	LXI	H,5
	CALL	RND
	LXI	D,1
	DAD	D
	PUSH	H
	LXI	H,15
	PUSH	H
	POP	H
	SHLD	X_mark_c
	POP	H
	SHLD	X_mark_g
	POP	H
	SHLD	X_mark_y
	POP	H
	SHLD	X_mark_x
	CALL	F_mark
L238:
	LHLD	X_effects_i
	INX	H
	SHLD	X_effects_i
	JMP	L236
L237:
	LXI	H,0
	SHLD	V_hitat
L235:
	LXI	H,35
	SHLD	X_mark_x
	LXI	H,17
	SHLD	X_mark_y
	LXI	H,9
	SHLD	X_mark_g
	LXI	H,10
	SHLD	X_mark_c
	CALL	F_mark
	LXI	H,36
	SHLD	X_mark_x
	LXI	H,17
	SHLD	X_mark_y
	LXI	H,9
	SHLD	X_mark_g
	LXI	H,10
	SHLD	X_mark_c
	CALL	F_mark
	LXI	H,44
	SHLD	X_mark_x
	LXI	H,17
	SHLD	X_mark_y
	LXI	H,9
	SHLD	X_mark_g
	LXI	H,10
	SHLD	X_mark_c
	CALL	F_mark
	LXI	H,45
	SHLD	X_mark_x
	LXI	H,17
	SHLD	X_mark_y
	LXI	H,9
	SHLD	X_mark_g
	LXI	H,10
	SHLD	X_mark_c
	CALL	F_mark
	LXI	H,40
	SHLD	X_mark_x
	LXI	H,13
	SHLD	X_mark_y
	LXI	H,10
	SHLD	X_mark_g
	LXI	H,10
	SHLD	X_mark_c
	CALL	F_mark
	LXI	H,40
	SHLD	X_mark_x
	LXI	H,21
	SHLD	X_mark_y
	LXI	H,10
	SHLD	X_mark_g
	LXI	H,10
	SHLD	X_mark_c
	CALL	F_mark
	RET
F_scene:
	CALL	CLR
	CALL	F_world
	LXI	H,0
	SHLD	X_scene_i
L239:
	LHLD	X_scene_i
	LXI	D,4
	CALL	CMPS
	JNC	L240
	LHLD	X_scene_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_scene_i
	DAD	H
	LXI	D,A_done
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L241:
	LHLD	X_scene_i
	INX	H
	SHLD	X_scene_i
	JMP	L239
L240:
	LXI	H,0
	SHLD	X_scene_k
L242:
	LHLD	X_scene_k
	LXI	D,4
	CALL	CMPS
	JNC	L243
	LXI	H,65535
	SHLD	X_scene_b
	LXI	H,0
	SHLD	X_scene_d
	LXI	H,0
	SHLD	X_scene_i
L245:
	LHLD	X_scene_i
	LXI	D,4
	CALL	CMPS
	JNC	L246
	LHLD	X_scene_i
	DAD	H
	LXI	D,A_done
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JNZ	L248
	LHLD	X_scene_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_scene_d
	XCHG
	XCHG
	CALL	CMPS
	JNC	L248
	LHLD	X_scene_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_scene_d
	LHLD	X_scene_i
	SHLD	X_scene_b
L248:
L247:
	LHLD	X_scene_i
	INX	H
	SHLD	X_scene_i
	JMP	L245
L246:
	LHLD	X_scene_b
	MOV	A,H
	ORA	A
	JP	L249
	JMP	L243
L249:
	LXI	H,1
	PUSH	H
	LHLD	X_scene_b
	DAD	H
	LXI	D,A_done
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_scene_b
	SHLD	X_draw_i
	CALL	F_draw
L244:
	LHLD	X_scene_k
	INX	H
	SHLD	X_scene_k
	JMP	L242
L243:
	RET
F_blip:
	LHLD	X_blip_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JZ	L250
	LXI	H,0
	RET
L250:
	LHLD	X_blip_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	L,H
	MOV	A,H
	RLC
	SBB	A
	MOV	H,A
	CALL	ASR1
	SHLD	X_blip_a
	LHLD	X_blip_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	L,H
	MOV	A,H
	RLC
	SBB	A
	MOV	H,A
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	SHLD	X_blip_b
	LHLD	X_blip_a
	LXI	D,11
	XCHG
	CALL	CMPS
	JNC	L251
	LXI	H,11
	SHLD	X_blip_a
L251:
	LHLD	X_blip_a
	LXI	D,65525
	CALL	CMPS
	JNC	L252
	LXI	H,65525
	SHLD	X_blip_a
L252:
	LHLD	X_blip_b
	LXI	D,2
	XCHG
	CALL	CMPS
	JNC	L253
	LXI	H,2
	SHLD	X_blip_b
L253:
	LHLD	X_blip_b
	LXI	D,65534
	CALL	CMPS
	JNC	L254
	LXI	H,65534
	SHLD	X_blip_b
L254:
	LXI	H,22
	XCHG
	LHLD	X_blip_b
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	LXI	D,80
	CALL	MULHD
	LXI	D,40
	DAD	D
	XCHG
	LHLD	X_blip_a
	XCHG
	DAD	D
	RET
	RET
F_grid:
	LXI	H,0
	SHLD	X_grid_r
L255:
	LHLD	X_grid_p
	LXI	D,80
	CALL	CMPS
	JC	L256
	LHLD	X_grid_p
	LXI	D,65456
	DAD	D
	SHLD	X_grid_p
	LHLD	X_grid_r
	INX	H
	SHLD	X_grid_r
	JMP	L255
L256:
	LHLD	X_grid_r
	XCHG
	LHLD	X_grid_p
	XCHG
	CALL	AT
	RET
F_scan:
	LXI	H,0
	SHLD	X_scan_i
L257:
	LHLD	X_scan_i
	LXI	D,4
	CALL	CMPS
	JNC	L258
	LHLD	X_scan_i
	SHLD	X_blip_i
	CALL	F_blip
	SHLD	X_scan_p
	LXI	H,111
	SHLD	X_scan_k
	LHLD	X_scan_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,500
	XCHG
	CALL	CMPS
	JNC	L260
	LXI	H,94
	SHLD	X_scan_k
L260:
	LHLD	X_scan_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,65036
	CALL	CMPS
	JNC	L261
	LXI	H,118
	SHLD	X_scan_k
L261:
	LHLD	X_scan_p
	PUSH	H
	LHLD	X_scan_i
	DAD	H
	LXI	D,A_bp
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	CALL	CMPHD
	JNZ	L263
	LHLD	X_scan_k
	PUSH	H
	LHLD	X_scan_i
	LXI	D,A_bk
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	XCHG
	POP	H
	CALL	CMPHD
	JZ	L262
L263:
	LXI	H,17
	CALL	PAP
	LXI	H,24
	CALL	INK
	LHLD	X_scan_i
	DAD	H
	LXI	D,A_bp
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JZ	L264
	LHLD	X_scan_i
	DAD	H
	LXI	D,A_bp
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_grid_p
	CALL	F_grid
	LHLD	X_scan_i
	DAD	H
	LXI	D,A_bp
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,1800
	CALL	CMPHD
	JNZ	L265
	LXI	H,43
	CALL	PUTCH
	JMP	L266
L265:
	LXI	H,32
	CALL	PUTCH
L266:
L264:
	LHLD	X_scan_p
	MOV	A,H
	ORA	L
	JZ	L267
	LHLD	X_scan_p
	SHLD	X_grid_p
	CALL	F_grid
	LHLD	X_scan_i
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	LXI	D,A_BC
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	CALL	INK
	LHLD	X_scan_k
	CALL	PUTCH
L267:
	LHLD	X_scan_p
	PUSH	H
	LHLD	X_scan_i
	DAD	H
	LXI	D,A_bp
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_scan_k
	PUSH	H
	LHLD	X_scan_i
	LXI	D,A_bk
	DAD	D
	POP	D
	MOV	M,E
L262:
L259:
	LHLD	X_scan_i
	INX	H
	SHLD	X_scan_i
	JMP	L257
L258:
	RET
F_words:
	LHLD	X_words_k
	MOV	A,H
	ORA	L
	JNZ	L268
	LXI	H,T28
	CALL	PUTS
L268:
	LHLD	X_words_k
	LXI	D,1
	CALL	CMPHD
	JNZ	L269
	LXI	H,T29
	CALL	PUTS
L269:
	LHLD	X_words_k
	LXI	D,2
	CALL	CMPHD
	JNZ	L270
	LXI	H,T30
	CALL	PUTS
L270:
	LHLD	X_words_k
	LXI	D,3
	CALL	CMPHD
	JNZ	L271
	LXI	H,T31
	CALL	PUTS
L271:
	LHLD	X_words_k
	LXI	D,4
	CALL	CMPHD
	JNZ	L272
	LXI	H,T32
	CALL	PUTS
L272:
	LHLD	X_words_k
	LXI	D,5
	CALL	CMPHD
	JNZ	L273
	LXI	H,T33
	CALL	PUTS
L273:
	LHLD	X_words_k
	LXI	D,6
	CALL	CMPHD
	JNZ	L274
	LXI	H,T34
	CALL	PUTS
L274:
	LHLD	X_words_k
	LXI	D,7
	CALL	CMPHD
	JNZ	L275
	LXI	H,T35
	CALL	PUTS
L275:
	LHLD	X_words_k
	LXI	D,8
	CALL	CMPHD
	JNZ	L276
	LXI	H,T36
	CALL	PUTS
L276:
	LHLD	X_words_k
	LXI	D,9
	CALL	CMPHD
	JNZ	L277
	LXI	H,T37
	CALL	PUTS
L277:
	LHLD	X_words_k
	LXI	D,10
	CALL	CMPHD
	JNZ	L278
	LXI	H,T38
	CALL	PUTS
L278:
	LHLD	X_words_k
	LXI	D,11
	CALL	CMPHD
	JNZ	L279
	LXI	H,T39
	CALL	PUTS
L279:
	LHLD	X_words_k
	LXI	D,12
	CALL	CMPHD
	JNZ	L280
	LXI	H,T40
	CALL	PUTS
L280:
	LHLD	X_words_k
	LXI	D,13
	CALL	CMPHD
	JNZ	L281
	LXI	H,T41
	CALL	PUTS
L281:
	LHLD	X_words_k
	LXI	D,14
	CALL	CMPHD
	JNZ	L282
	LXI	H,T42
	CALL	PUTS
L282:
	LHLD	X_words_k
	LXI	D,15
	CALL	CMPHD
	JNZ	L283
	LXI	H,T43
	CALL	PUTS
L283:
	LHLD	X_words_k
	LXI	D,16
	CALL	CMPHD
	JNZ	L284
	LXI	H,T44
	CALL	PUTS
L284:
	LHLD	X_words_k
	LXI	D,17
	CALL	CMPHD
	JNZ	L285
	LXI	H,T45
	CALL	PUTS
L285:
	LHLD	X_words_k
	LXI	D,18
	CALL	CMPHD
	JNZ	L286
	LXI	H,T46
	CALL	PUTS
L286:
	LHLD	X_words_k
	LXI	D,19
	CALL	CMPHD
	JNZ	L287
	LXI	H,T47
	CALL	PUTS
L287:
	RET
F_gauges:
	LXI	H,0
	PUSH	H
	LXI	H,19
	PUSH	H
	LXI	H,11
	PUSH	H
	LHLD	V_shield
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	PUSH	H
	LXI	H,39
	PUSH	H
	POP	H
	SHLD	X_bar_col
	POP	H
	SHLD	X_bar_v
	POP	H
	SHLD	X_bar_c
	POP	H
	SHLD	X_bar_r
	POP	H
	SHLD	X_bar_k
	CALL	F_bar
	LXI	H,34
	SHLD	X_gauges_a
	LHLD	V_energy
	LXI	D,24
	CALL	CMPS
	JNC	L288
	LXI	H,160
	SHLD	X_gauges_a
L288:
	LXI	H,1
	PUSH	H
	LXI	H,20
	PUSH	H
	LXI	H,11
	PUSH	H
	LHLD	V_energy
	LXI	D,7
	DAD	D
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	PUSH	H
	LHLD	X_gauges_a
	PUSH	H
	POP	H
	SHLD	X_bar_col
	POP	H
	SHLD	X_bar_v
	POP	H
	SHLD	X_bar_c
	POP	H
	SHLD	X_bar_r
	POP	H
	SHLD	X_bar_k
	CALL	F_bar
	LXI	H,214
	SHLD	X_gauges_a
	LHLD	V_heat
	LXI	D,40
	XCHG
	CALL	CMPS
	JNC	L289
	LXI	H,196
	SHLD	X_gauges_a
L289:
	LXI	H,2
	PUSH	H
	LXI	H,21
	PUSH	H
	LXI	H,11
	PUSH	H
	LHLD	V_heat
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	PUSH	H
	LHLD	X_gauges_a
	PUSH	H
	POP	H
	SHLD	X_bar_col
	POP	H
	SHLD	X_bar_v
	POP	H
	SHLD	X_bar_c
	POP	H
	SHLD	X_bar_r
	POP	H
	SHLD	X_bar_k
	CALL	F_bar
	LXI	H,3
	PUSH	H
	LXI	H,22
	PUSH	H
	LXI	H,11
	PUSH	H
	LHLD	V_speed
	CALL	ASR1
	CALL	ASR1
	PUSH	H
	LXI	H,45
	PUSH	H
	POP	H
	SHLD	X_bar_col
	POP	H
	SHLD	X_bar_v
	POP	H
	SHLD	X_bar_c
	POP	H
	SHLD	X_bar_r
	POP	H
	SHLD	X_bar_k
	CALL	F_bar
	LHLD	V_missiles
	XCHG
	LHLD	V_hk
	XCHG
	CALL	CMPHD
	JNZ	L291
	LHLD	V_cash
	XCHG
	LHLD	V_hc
	XCHG
	CALL	CMPHD
	JNZ	L291
	LHLD	V_fuel
	XCHG
	LHLD	V_hl
	XCHG
	CALL	CMPHD
	JZ	L290
L291:
	LHLD	V_missiles
	SHLD	V_hk
	LHLD	V_cash
	SHLD	V_hc
	LHLD	V_fuel
	SHLD	V_hl
	LXI	H,235
	CALL	PAP
	LXI	H,255
	CALL	INK
	LXI	H,19
	LXI	D,69
	CALL	AT
	LHLD	V_cash
	CALL	NUM
	LXI	H,20
	LXI	D,69
	CALL	AT
	LHLD	V_fuel
	CALL	NUM2
	LXI	H,21
	LXI	D,69
	CALL	AT
	LHLD	V_missiles
	CALL	NUM2
L290:
	LHLD	V_told
	XCHG
	LHLD	V_hn
	XCHG
	CALL	CMPHD
	JZ	L292
	LHLD	V_told
	SHLD	V_hn
	LXI	H,18
	LXI	D,26
	CALL	AT
	LXI	H,233
	CALL	PAP
	LXI	H,226
	CALL	INK
	LHLD	V_told
	SHLD	X_words_k
	CALL	F_words
L292:
	LXI	H,0
	SHLD	X_gauges_a
	LHLD	V_roll
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L293
	LXI	H,1
	SHLD	X_gauges_a
L293:
	LHLD	V_roll
	MOV	A,H
	ORA	A
	JP	L294
	LXI	H,2
	SHLD	X_gauges_a
L294:
	LHLD	V_pitch
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L295
	LHLD	X_gauges_a
	LXI	D,4
	DAD	D
	SHLD	X_gauges_a
L295:
	LHLD	V_pitch
	MOV	A,H
	ORA	A
	JP	L296
	LHLD	X_gauges_a
	LXI	D,8
	DAD	D
	SHLD	X_gauges_a
L296:
	LHLD	X_gauges_a
	XCHG
	LHLD	V_hr
	XCHG
	CALL	CMPHD
	JZ	L297
	LHLD	X_gauges_a
	SHLD	V_hr
	LXI	H,22
	LXI	D,69
	CALL	AT
	LXI	H,235
	CALL	PAP
	LXI	H,226
	CALL	INK
	LHLD	V_roll
	MOV	A,H
	ORA	A
	JP	L298
	LXI	H,60
	CALL	PUTCH
	JMP	L299
L298:
	LXI	H,32
	CALL	PUTCH
L299:
	LHLD	V_pitch
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L300
	LXI	H,94
	CALL	PUTCH
	JMP	L301
L300:
	LHLD	V_pitch
	MOV	A,H
	ORA	A
	JP	L302
	LXI	H,118
	CALL	PUTCH
	JMP	L303
L302:
	LXI	H,45
	CALL	PUTCH
L303:
L301:
	LHLD	V_roll
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L304
	LXI	H,62
	CALL	PUTCH
	JMP	L305
L304:
	LXI	H,32
	CALL	PUTCH
L305:
L297:
	LHLD	V_flash
	XCHG
	LHLD	V_hf
	XCHG
	CALL	CMPHD
	JZ	L306
	LHLD	V_flash
	SHLD	V_hf
	LHLD	V_flash
	MOV	A,H
	ORA	L
	JZ	L307
	LXI	H,T48
	CALL	PUTS
	JMP	L308
L307:
	LXI	H,T49
	CALL	PUTS
L308:
L306:
	LXI	H,0
	SHLD	V_flash
	LXI	H,0
	SHLD	X_gauges_a
	LHLD	V_energy
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L309
	LXI	H,128
	SHLD	X_gauges_a
L309:
	LHLD	V_energy
	LXI	D,16
	XCHG
	CALL	CMPS
	JNC	L310
	LXI	H,192
	SHLD	X_gauges_a
L310:
	LHLD	V_energy
	LXI	D,32
	XCHG
	CALL	CMPS
	JNC	L311
	LXI	H,224
	SHLD	X_gauges_a
L311:
	LHLD	V_energy
	LXI	D,48
	XCHG
	CALL	CMPS
	JNC	L312
	LXI	H,240
	SHLD	X_gauges_a
L312:
	LHLD	V_heat
	LXI	D,8
	XCHG
	CALL	CMPS
	JNC	L313
	LHLD	X_gauges_a
	INX	H
	SHLD	X_gauges_a
L313:
	LHLD	V_heat
	LXI	D,20
	XCHG
	CALL	CMPS
	JNC	L314
	LHLD	X_gauges_a
	INX	H
	INX	H
	SHLD	X_gauges_a
L314:
	LHLD	V_heat
	LXI	D,34
	XCHG
	CALL	CMPS
	JNC	L315
	LHLD	X_gauges_a
	LXI	D,4
	DAD	D
	SHLD	X_gauges_a
L315:
	LHLD	V_heat
	LXI	D,48
	XCHG
	CALL	CMPS
	JNC	L316
	LHLD	X_gauges_a
	LXI	D,8
	DAD	D
	SHLD	X_gauges_a
L316:
	LHLD	V_lock
	MOV	A,H
	ORA	L
	JZ	L317
	LHLD	V_lock
	DCX	H
	SHLD	V_lock
	LXI	H,0
	SHLD	X_gauges_a
	LHLD	V_tick
	LXI	D,1
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L318
	LXI	H,255
	SHLD	X_gauges_a
L318:
L317:
	LHLD	X_gauges_a
	CALL	OUTP
	RET
F_panel:
	LXI	H,18
	SHLD	X_panel_r
L319:
	LHLD	X_panel_r
	LXI	D,25
	CALL	CMPS
	JNC	L320
	LHLD	X_panel_r
	LXI	D,1
	CALL	AT
	LXI	H,235
	CALL	PAP
	LXI	H,T50
	CALL	PUTS
L321:
	LHLD	X_panel_r
	INX	H
	SHLD	X_panel_r
	JMP	L319
L320:
	LXI	H,17
	CALL	PAP
	LXI	H,20
	SHLD	X_panel_r
L322:
	LHLD	X_panel_r
	LXI	D,25
	CALL	CMPS
	JNC	L323
	LHLD	X_panel_r
	LXI	D,28
	CALL	AT
	LXI	H,T51
	CALL	PUTS
L324:
	LHLD	X_panel_r
	INX	H
	SHLD	X_panel_r
	JMP	L322
L323:
	LXI	H,22
	LXI	D,40
	CALL	AT
	LXI	H,24
	CALL	INK
	LXI	H,43
	CALL	PUTCH
	LXI	H,235
	CALL	PAP
	LXI	H,51
	CALL	INK
	LXI	H,19
	LXI	D,3
	CALL	AT
	LXI	H,T52
	CALL	PUTS
	LXI	H,20
	LXI	D,3
	CALL	AT
	LXI	H,T53
	CALL	PUTS
	LXI	H,21
	LXI	D,3
	CALL	AT
	LXI	H,T54
	CALL	PUTS
	LXI	H,22
	LXI	D,3
	CALL	AT
	LXI	H,T55
	CALL	PUTS
	LXI	H,19
	LXI	D,58
	CALL	AT
	LXI	H,T56
	CALL	PUTS
	LXI	H,20
	LXI	D,58
	CALL	AT
	LXI	H,T57
	CALL	PUTS
	LXI	H,21
	LXI	D,58
	CALL	AT
	LXI	H,T58
	CALL	PUTS
	LXI	H,22
	LXI	D,58
	CALL	AT
	LXI	H,T59
	CALL	PUTS
	LXI	H,244
	CALL	INK
	LXI	H,24
	LXI	D,3
	CALL	AT
	LXI	H,T60
	CALL	PUTS
	LXI	H,24
	LXI	D,58
	CALL	AT
	LXI	H,T61
	CALL	PUTS
	LXI	H,0
	SHLD	X_panel_i
L325:
	LHLD	X_panel_i
	LXI	D,6
	CALL	CMPS
	JNC	L326
	LXI	H,99
	PUSH	H
	LHLD	X_panel_i
	LXI	D,A_hb
	DAD	D
	POP	D
	MOV	M,E
L327:
	LHLD	X_panel_i
	INX	H
	SHLD	X_panel_i
	JMP	L325
L326:
	LXI	H,0
	SHLD	X_panel_i
L328:
	LHLD	X_panel_i
	LXI	D,4
	CALL	CMPS
	JNC	L329
	LXI	H,0
	PUSH	H
	LHLD	X_panel_i
	DAD	H
	LXI	D,A_bp
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L330:
	LHLD	X_panel_i
	INX	H
	SHLD	X_panel_i
	JMP	L328
L329:
	LXI	H,65535
	SHLD	V_hk
	LXI	H,99
	SHLD	V_hn
	LXI	H,99
	SHLD	V_hr
	LXI	H,9
	SHLD	V_hf
	RET
F_colours:
	LXI	H,T62
	CALL	PUTS
	LHLD	X_colours_k
	MOV	A,H
	ORA	L
	JZ	L331
	LXI	H,T63
	CALL	PUTS
	JMP	L332
L331:
	LXI	H,T64
	CALL	PUTS
L332:
	RET
F_blank:
	LXI	H,T65
	CALL	PUTS
	LXI	H,0
	SHLD	X_blank_i
L333:
	LHLD	X_blank_i
	LXI	D,1360
	CALL	CMPS
	JNC	L334
	LXI	H,0
	PUSH	H
	LHLD	X_blank_i
	LXI	D,A_sb
	DAD	D
	POP	D
	MOV	M,E
L335:
	LHLD	X_blank_i
	INX	H
	SHLD	X_blank_i
	JMP	L333
L334:
	RET
F_sunset:
	LXI	H,57936
	SHLD	A_nx+8
	LXI	H,9200
	SHLD	A_ny+8
	LXI	H,54536
	SHLD	A_nz+8
	LXI	H,3400
	SHLD	A_rx+8
	LXI	H,2400
	SHLD	A_ry+8
	LXI	H,15400
	SHLD	A_rz+8
	LXI	H,0
	SHLD	X_sunset_i
L336:
	LHLD	X_sunset_i
	LXI	D,12
	CALL	CMPS
	JNC	L337
	LXI	H,4
	SHLD	X_tidy_i
	CALL	F_tidy
L338:
	LHLD	X_sunset_i
	INX	H
	SHLD	X_sunset_i
	JMP	L336
L337:
	RET
F_intro:
	CALL	F_blank
	LXI	H,0
	SHLD	X_colours_k
	CALL	F_colours
	LXI	H,19
	LXI	D,33
	CALL	AT
	LXI	H,51
	CALL	INK
	LXI	H,T66
	CALL	PUTS
	LXI	H,21
	LXI	D,23
	CALL	AT
	LXI	H,250
	CALL	INK
	LXI	H,T67
	CALL	PUTS
	LXI	H,22
	LXI	D,24
	CALL	AT
	LXI	H,244
	CALL	INK
	LXI	H,T68
	CALL	PUTS
	LXI	H,24
	LXI	D,21
	CALL	AT
	LXI	H,226
	CALL	INK
	LXI	H,T69
	CALL	PUTS
	LXI	H,3
	MOV	A,L
	STA	A_typ+0
	LXI	H,0
	SHLD	A_ox+0
	LXI	H,0
	SHLD	A_oy+0
	LXI	H,4000
	SHLD	A_oz+0
	LXI	H,0
	SHLD	A_nx+0
	LXI	H,0
	SHLD	A_ny+0
	LXI	H,49280
	SHLD	A_nz+0
	LXI	H,0
	SHLD	A_rx+0
	LXI	H,16256
	SHLD	A_ry+0
	LXI	H,0
	SHLD	A_rz+0
	LXI	H,0
	SHLD	V_roll
	LXI	H,0
	SHLD	V_pitch
	LXI	H,0
	SHLD	V_yaw
	LXI	H,24
	SHLD	V_speed
	CALL	F_sunset
	LXI	H,0
	SHLD	X_intro_i
L339:
	LHLD	X_intro_i
	LXI	D,10
	CALL	CMPS
	JNC	L340
	LHLD	X_intro_i
	SHLD	X_star_i
	CALL	F_star
L341:
	LHLD	X_intro_i
	INX	H
	SHLD	X_intro_i
	JMP	L339
L340:
	LXI	H,21
	SHLD	X_brief_k
	CALL	F_brief
	LXI	H,0
	SHLD	X_intro_n
L342:
	LXI	H,1
	MOV	A,H
	ORA	L
	JZ	L343
	CALL	STIR
	CALL	CLR
	LHLD	A_oz+0
	LXI	D,380
	XCHG
	CALL	CMPS
	JNC	L344
	LHLD	A_oz+0
	PUSH	H
	LHLD	A_oz+0
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	LXI	D,65532
	DAD	D
	SHLD	A_oz+0
L344:
	LXI	H,0
	SHLD	X_spin_i
	LXI	H,8
	SHLD	X_spin_a
	CALL	F_spin
	LXI	H,0
	SHLD	X_nod_i
	LXI	H,6
	SHLD	X_nod_a
	CALL	F_nod
	LXI	H,0
	SHLD	X_tidy_i
	CALL	F_tidy
	LXI	H,0
	SHLD	X_draw_i
	CALL	F_draw
	CALL	F_stars
	CALL	FLUSH
	LHLD	X_intro_n
	INX	H
	SHLD	X_intro_n
	LHLD	X_intro_n
	CALL	ASR1
	LXI	D,15
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	LXI	D,A_SCANL
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	CALL	OUTP
	CALL	KEY
	SHLD	X_intro_k
	LHLD	X_intro_k
	LXI	D,32
	CALL	CMPHD
	JNZ	L345
	LXI	H,1
	RET
L345:
	LHLD	X_intro_k
	LXI	D,81
	CALL	CMPHD
	JNZ	L346
	LXI	H,0
	RET
L346:
	LHLD	X_intro_k
	LXI	D,67
	CALL	CMPHD
	JNZ	L347
	LXI	H,2
	RET
L347:
	CALL	INP
	LXI	D,1
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L348
	LXI	H,1
	RET
L348:
	JMP	L342
L343:
	RET
F_push:
	LHLD	X_push_a
	MOV	A,H
	ORA	L
	JNZ	L349
	LHLD	X_push_d
	DAD	H
	DAD	H
	RET
L349:
	LHLD	X_push_d
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L350
	LHLD	X_push_a
	LXI	D,6
	DAD	D
	RET
L350:
	LHLD	X_push_a
	LXI	D,65530
	DAD	D
	RET
	RET
F_launch:
	LXI	H,11
	SHLD	V_told
	LXI	H,10
	SHLD	V_note
	LHLD	V_missiles
	MOV	A,H
	ORA	L
	JZ	L352
	LHLD	V_mt
	MOV	A,H
	ORA	L
	JZ	L351
L352:
	RET
L351:
	LXI	H,9000
	SHLD	X_launch_d
	LXI	H,1
	SHLD	X_launch_i
L353:
	LHLD	X_launch_i
	LXI	D,3
	CALL	CMPS
	JNC	L354
	LHLD	X_launch_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JNZ	L356
	LHLD	X_launch_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,100
	XCHG
	CALL	CMPS
	JNC	L356
	LHLD	X_launch_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_launch_d
	XCHG
	CALL	CMPS
	JNC	L356
	LHLD	X_launch_i
	DAD	H
	LXI	D,A_ox
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_abs__a
	CALL	F_abs_
	PUSH	H
	LHLD	X_launch_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	CALL	CMPS
	JNC	L356
	LHLD	X_launch_i
	DAD	H
	LXI	D,A_oy
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_abs__a
	CALL	F_abs_
	PUSH	H
	LHLD	X_launch_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	CALL	CMPS
	JNC	L356
	LHLD	X_launch_i
	DAD	H
	LXI	D,A_oz
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_launch_d
	LHLD	X_launch_i
	SHLD	V_mb
	LXI	H,8
	SHLD	V_mt
L356:
L355:
	LHLD	X_launch_i
	INX	H
	SHLD	X_launch_i
	JMP	L353
L354:
	LHLD	V_mt
	MOV	A,H
	ORA	L
	JZ	L357
	LHLD	V_missiles
	DCX	H
	SHLD	V_missiles
	LXI	H,10
	SHLD	V_told
	LXI	H,6
	SHLD	X_say_n
	CALL	F_say
L357:
	RET
F_steer:
	LHLD	X_steer_k
	LXI	D,1
	CALL	CMPHD
	JZ	L359
	LHLD	X_steer_k
	LXI	D,87
	CALL	CMPHD
	JNZ	L358
L359:
	LHLD	V_pitch
	SHLD	X_push_a
	LXI	H,65535
	SHLD	X_push_d
	CALL	F_push
	SHLD	V_pitch
L358:
	LHLD	X_steer_k
	LXI	D,2
	CALL	CMPHD
	JZ	L361
	LHLD	X_steer_k
	LXI	D,83
	CALL	CMPHD
	JNZ	L360
L361:
	LHLD	V_pitch
	SHLD	X_push_a
	LXI	H,1
	SHLD	X_push_d
	CALL	F_push
	SHLD	V_pitch
L360:
	LHLD	X_steer_k
	LXI	D,3
	CALL	CMPHD
	JZ	L363
	LHLD	X_steer_k
	LXI	D,68
	CALL	CMPHD
	JNZ	L362
L363:
	LHLD	V_roll
	SHLD	X_push_a
	LXI	H,1
	SHLD	X_push_d
	CALL	F_push
	SHLD	V_roll
L362:
	LHLD	X_steer_k
	LXI	D,4
	CALL	CMPHD
	JZ	L365
	LHLD	X_steer_k
	LXI	D,65
	CALL	CMPHD
	JNZ	L364
L365:
	LHLD	V_roll
	SHLD	X_push_a
	LXI	H,65535
	SHLD	X_push_d
	CALL	F_push
	SHLD	V_roll
L364:
	LHLD	X_steer_k
	LXI	D,90
	CALL	CMPHD
	JZ	L367
	LHLD	X_steer_k
	LXI	D,44
	CALL	CMPHD
	JNZ	L366
L367:
	LXI	H,65532
	SHLD	V_yaw
L366:
	LHLD	X_steer_k
	LXI	D,88
	CALL	CMPHD
	JZ	L369
	LHLD	X_steer_k
	LXI	D,46
	CALL	CMPHD
	JNZ	L368
L369:
	LXI	H,4
	SHLD	V_yaw
L368:
	LHLD	X_steer_k
	LXI	D,43
	CALL	CMPHD
	JZ	L371
	LHLD	X_steer_k
	LXI	D,61
	CALL	CMPHD
	JNZ	L370
L371:
	LHLD	V_speed
	LXI	D,4
	DAD	D
	SHLD	V_speed
L370:
	LHLD	X_steer_k
	LXI	D,45
	CALL	CMPHD
	JNZ	L372
	LHLD	V_speed
	LXI	D,65532
	DAD	D
	SHLD	V_speed
L372:
	LHLD	X_steer_k
	LXI	D,32
	CALL	CMPHD
	JNZ	L373
	LXI	H,1
	SHLD	V_want
L373:
	RET
F_drift:
	LHLD	X_drift_a
	LXI	D,3
	XCHG
	CALL	CMPS
	JNC	L374
	LHLD	X_drift_a
	DCX	H
	DCX	H
	DCX	H
	RET
L374:
	LHLD	X_drift_a
	LXI	D,65533
	CALL	CMPS
	JNC	L375
	LHLD	X_drift_a
	INX	H
	INX	H
	INX	H
	RET
L375:
	LXI	H,0
	RET
	RET
F_space:
	LHLD	V_cur
	DAD	H
	LXI	D,A_DNG
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	V_level
	LXI	H,0
	SHLD	V_roll
	LXI	H,0
	SHLD	V_pitch
	LXI	H,0
	SHLD	V_yaw
	LXI	H,0
	SHLD	V_foe
	LXI	H,0
	SHLD	V_zap
	LXI	H,0
	SHLD	V_bt
	LXI	H,0
	SHLD	V_mt
	LXI	H,0
	SHLD	V_hitat
	LXI	H,0
	SHLD	V_flash
	LXI	H,0
	SHLD	V_note
	LXI	H,0
	SHLD	V_told
	LXI	H,0
	SHLD	V_jump
	LXI	H,0
	SHLD	V_docked
	LXI	H,0
	SHLD	V_fx
	LXI	H,0
	SHLD	V_jing
	LXI	H,16
	SHLD	V_speed
	CALL	F_sunset
	LXI	H,0
	MOV	A,L
	STA	A_typ+0
	LXI	H,1
	MOV	A,L
	STA	A_typ+1
	LXI	H,1
	MOV	A,L
	STA	A_typ+2
	LXI	H,2
	MOV	A,L
	STA	A_typ+3
	LXI	H,0
	SHLD	X_space_i
L376:
	LHLD	X_space_i
	LXI	D,4
	CALL	CMPS
	JNC	L377
	LHLD	X_space_i
	SHLD	X_fresh_i
	CALL	F_fresh
	LXI	H,0
	PUSH	H
	LHLD	X_space_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L378:
	LHLD	X_space_i
	INX	H
	SHLD	X_space_i
	JMP	L376
L377:
	LXI	H,0
	SHLD	A_ovel+0
	LXI	H,0
	SHLD	A_ox+0
	LXI	H,0
	SHLD	A_oy+0
	LHLD	X_space_k
	MOV	A,H
	ORA	L
	JZ	L379
	CALL	F_far
	CALL	ASR1
	SHLD	A_ox+0
	CALL	F_far
	CALL	ASR1
	SHLD	A_oy+0
	LXI	H,9500
	SHLD	A_oz+0
	JMP	L380
L379:
	LXI	H,64236
	SHLD	A_oz+0
	LXI	H,16256
	SHLD	A_nz+0
L380:
	LXI	H,0
	SHLD	V_lock
	LXI	H,0
	SHLD	V_boss
	LHLD	V_cur
	LXI	D,7
	CALL	CMPHD
	JNZ	L381
	LHLD	V_tale
	LXI	D,5
	CALL	CMPHD
	JNZ	L381
	LXI	H,1
	SHLD	V_boss
L381:
	LXI	H,60
	CALL	RND
	LXI	D,70
	DAD	D
	PUSH	H
	LHLD	V_level
	DAD	H
	DAD	H
	DAD	H
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	A_dead+2
	LXI	H,200
	SHLD	A_dead+4
	LXI	H,0
	SHLD	X_space_i
L382:
	LHLD	X_space_i
	LXI	D,10
	CALL	CMPS
	JNC	L383
	LHLD	X_space_i
	SHLD	X_star_i
	CALL	F_star
L384:
	LHLD	X_space_i
	INX	H
	SHLD	X_space_i
	JMP	L382
L383:
	RET
F_tunnel:
	LXI	H,0
	SHLD	X_tunnel_f
L385:
	LHLD	X_tunnel_f
	XCHG
	LHLD	X_tunnel_n
	XCHG
	CALL	CMPS
	JNC	L386
	CALL	CLR
	LXI	H,0
	SHLD	X_tunnel_k
L388:
	LHLD	X_tunnel_k
	LXI	D,6
	CALL	CMPS
	JNC	L389
	LXI	H,6
	XCHG
	LHLD	X_tunnel_k
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	LXI	D,9
	CALL	MULHD
	PUSH	H
	LHLD	X_tunnel_n
	XCHG
	LHLD	X_tunnel_f
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	LXI	D,3
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	LXI	D,2
	CALL	MULHD
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_tunnel_a
	LHLD	X_tunnel_a
	LXI	D,3
	CALL	MULHD
	CALL	ASR1
	CALL	ASR1
	SHLD	X_tunnel_b
	LHLD	X_tunnel_a
	LXI	D,1
	XCHG
	CALL	CMPS
	JNC	L391
	LXI	H,40
	XCHG
	LHLD	X_tunnel_a
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	A_pxa+0
	LXI	H,17
	XCHG
	LHLD	X_tunnel_b
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	A_pya+0
	LXI	H,40
	XCHG
	LHLD	X_tunnel_a
	XCHG
	DAD	D
	SHLD	A_pxa+2
	LXI	H,17
	XCHG
	LHLD	X_tunnel_b
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	A_pya+2
	LXI	H,40
	XCHG
	LHLD	X_tunnel_a
	XCHG
	DAD	D
	SHLD	A_pxa+4
	LXI	H,17
	XCHG
	LHLD	X_tunnel_b
	XCHG
	DAD	D
	SHLD	A_pya+4
	LXI	H,40
	XCHG
	LHLD	X_tunnel_a
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	A_pxa+6
	LXI	H,17
	XCHG
	LHLD	X_tunnel_b
	XCHG
	DAD	D
	SHLD	A_pya+6
	LHLD	X_tunnel_f
	CALL	ASR1
	CALL	ASR1
	XCHG
	LHLD	X_tunnel_k
	XCHG
	DAD	D
	LXI	D,3
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	INX	H
	SHLD	X_tunnel_c
	LHLD	X_tunnel_k
	LXI	D,5
	CALL	CMPHD
	JNZ	L392
	LXI	H,0
	SHLD	X_tunnel_c
L392:
	LXI	H,4
	PUSH	H
	LHLD	X_tunnel_c
	LXI	D,17
	CALL	MULHD
	XCHG
	POP	H
	CALL	POLY
L391:
L390:
	LHLD	X_tunnel_k
	INX	H
	SHLD	X_tunnel_k
	JMP	L388
L389:
	CALL	FLUSH
	LHLD	X_tunnel_f
	SHLD	X_rush_f
	CALL	F_rush
	LXI	H,90
	PUSH	H
	LHLD	X_tunnel_f
	DAD	H
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	LXI	D,900
	CALL	BEEP
L387:
	LHLD	X_tunnel_f
	INX	H
	SHLD	X_tunnel_f
	JMP	L385
L386:
	RET
F_reach:
	LHLD	X_reach_a
	DAD	H
	LXI	D,A_SPX
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_reach_b
	DAD	H
	LXI	D,A_SPX
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_abs__a
	CALL	F_abs_
	SHLD	X_reach_x
	LHLD	X_reach_a
	DAD	H
	LXI	D,A_SPY
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_reach_b
	DAD	H
	LXI	D,A_SPY
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_abs__a
	CALL	F_abs_
	DAD	H
	SHLD	X_reach_y
	LHLD	X_reach_y
	XCHG
	LHLD	X_reach_x
	XCHG
	XCHG
	CALL	CMPS
	JNC	L393
	LHLD	X_reach_x
	SHLD	X_reach_c
	LHLD	X_reach_y
	SHLD	X_reach_x
	LHLD	X_reach_c
	SHLD	X_reach_y
L393:
	LHLD	X_reach_y
	CALL	ASR1
	XCHG
	LHLD	X_reach_x
	XCHG
	DAD	D
	RET
	RET
F_skies:
	LHLD	V_cur
	LXI	D,3
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	SHLD	X_skies_k
	LHLD	X_skies_k
	MOV	A,H
	ORA	L
	JNZ	L394
	LXI	H,T70
	CALL	PUTS
L394:
	LHLD	X_skies_k
	LXI	D,1
	CALL	CMPHD
	JNZ	L395
	LXI	H,T71
	CALL	PUTS
L395:
	LHLD	X_skies_k
	LXI	D,2
	CALL	CMPHD
	JNZ	L396
	LXI	H,T72
	CALL	PUTS
L396:
	LHLD	X_skies_k
	LXI	D,3
	CALL	CMPHD
	JNZ	L397
	LXI	H,T73
	CALL	PUTS
L397:
	RET
F_cockpit:
	CALL	F_blank
	LXI	H,1
	SHLD	X_colours_k
	CALL	F_colours
	CALL	F_skies
	CALL	F_panel
	RET
F_alone:
	LHLD	A_dead+2
	MOV	A,H
	ORA	L
	JZ	L398
	LHLD	A_dead+4
	MOV	A,H
	ORA	L
	JZ	L398
	LXI	H,1
	RET
L398:
	LXI	H,0
	RET
	RET
F_fly:
	CALL	F_cockpit
	LXI	H,0
	SHLD	X_space_k
	CALL	F_space
	LXI	H,14
	SHLD	X_tunnel_n
	CALL	F_tunnel
	LXI	H,64
	SHLD	V_shield
	LXI	H,64
	SHLD	V_energy
	LXI	H,0
	SHLD	V_heat
	LXI	H,0
	SHLD	V_tick
L399:
	LHLD	V_energy
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L400
	LHLD	V_tick
	INX	H
	SHLD	V_tick
	CALL	STIR
	LXI	H,0
	SHLD	V_want
L401:
	LXI	H,1
	MOV	A,H
	ORA	L
	JZ	L402
	CALL	KEY
	SHLD	X_fly_k
	LHLD	X_fly_k
	MOV	A,H
	ORA	L
	JNZ	L403
	JMP	L402
L403:
	LHLD	X_fly_k
	LXI	D,81
	CALL	CMPHD
	JNZ	L404
	LXI	H,18
	LXI	D,26
	CALL	AT
	LXI	H,233
	CALL	PAP
	LXI	H,196
	CALL	INK
	LXI	H,12
	SHLD	X_words_k
	CALL	F_words
	LXI	H,12
	SHLD	X_brief_k
	CALL	F_brief
	LXI	H,99
	SHLD	V_hn
	LXI	H,0
	SHLD	X_fly_k
L405:
	LHLD	X_fly_k
	MOV	A,H
	ORA	L
	JNZ	L406
	CALL	KEY
	SHLD	X_fly_k
	JMP	L405
L406:
	LHLD	X_fly_k
	LXI	D,89
	CALL	CMPHD
	JNZ	L407
	LXI	H,0
	RET
L407:
	JMP	L402
L404:
	LHLD	X_fly_k
	LXI	D,80
	CALL	CMPHD
	JNZ	L408
	LXI	H,18
	LXI	D,26
	CALL	AT
	LXI	H,233
	CALL	PAP
	LXI	H,226
	CALL	INK
	LXI	H,5
	SHLD	X_words_k
	CALL	F_words
	LXI	H,5
	SHLD	X_brief_k
	CALL	F_brief
	LXI	H,99
	SHLD	V_hn
L409:
	CALL	KEY
	MOV	A,H
	ORA	L
	JNZ	L410
	CALL	STIR
	JMP	L409
L410:
	JMP	L402
L408:
	LHLD	X_fly_k
	LXI	D,77
	CALL	CMPHD
	JNZ	L411
	CALL	F_launch
L411:
	LHLD	X_fly_k
	LXI	D,71
	CALL	CMPHD
	JNZ	L412
	CALL	F_chart
	CALL	F_cockpit
	JMP	L402
L412:
	LHLD	X_fly_k
	LXI	D,72
	CALL	CMPHD
	JNZ	L413
	LHLD	V_jump
	MOV	A,H
	ORA	L
	JNZ	L413
	LHLD	V_dest
	XCHG
	LHLD	V_cur
	XCHG
	CALL	CMPHD
	JZ	L414
	LHLD	V_cur
	SHLD	X_reach_a
	LHLD	V_dest
	SHLD	X_reach_b
	CALL	F_reach
	XCHG
	LHLD	V_fuel
	XCHG
	XCHG
	CALL	CMPS
	JC	L414
	LXI	H,16
	SHLD	V_jump
	JMP	L415
L414:
	LXI	H,9
	SHLD	V_told
	LXI	H,12
	SHLD	V_note
L415:
L413:
	LHLD	X_fly_k
	LXI	D,70
	CALL	CMPHD
	JNZ	L416
	LXI	H,0
	SHLD	X_dists_i
	CALL	F_dists
	SHLD	X_fly_d
	CALL	F_alone
	MOV	A,H
	ORA	L
	JZ	L418
	LHLD	X_fly_d
	LXI	D,2600
	CALL	CMPS
	JNC	L417
L418:
	LXI	H,13
	SHLD	V_told
	LXI	H,8
	SHLD	V_note
	JMP	L419
L417:
	LHLD	A_oz+0
	LXI	D,64836
	DAD	D
	SHLD	A_oz+0
	LHLD	A_oz+6
	LXI	D,64836
	DAD	D
	SHLD	A_oz+6
L419:
L416:
	LHLD	X_fly_k
	LXI	D,67
	CALL	CMPHD
	JNZ	L420
	LXI	H,14
	SHLD	V_told
	LXI	H,10
	SHLD	V_note
	LHLD	V_autodock
	MOV	A,H
	ORA	L
	JZ	L421
	CALL	F_alone
	MOV	A,H
	ORA	L
	JZ	L421
	LXI	H,0
	SHLD	X_dists_i
	CALL	F_dists
	LXI	D,6000
	CALL	CMPS
	JNC	L421
	LXI	H,1
	SHLD	V_docked
L421:
L420:
	LHLD	X_fly_k
	LXI	D,86
	CALL	CMPHD
	JNZ	L422
	LXI	H,1
	XCHG
	LHLD	V_mute
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	V_mute
	LHLD	V_mute
	MOV	A,H
	ORA	L
	JNZ	L423
	LXI	H,1
	JMP	L424
L423:
	LXI	H,0
L424:
	LXI	D,18
	DAD	D
	SHLD	V_told
	LXI	H,12
	SHLD	V_note
L422:
	LHLD	X_fly_k
	SHLD	X_steer_k
	CALL	F_steer
	JMP	L401
L402:
	CALL	INP
	SHLD	X_fly_k
	LHLD	X_fly_k
	LXI	D,128
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L425
	LXI	H,4
	SHLD	X_steer_k
	CALL	F_steer
L425:
	LHLD	X_fly_k
	LXI	D,64
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L426
	LXI	H,3
	SHLD	X_steer_k
	CALL	F_steer
L426:
	LHLD	X_fly_k
	LXI	D,32
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L427
	LXI	H,1
	SHLD	X_steer_k
	CALL	F_steer
L427:
	LHLD	X_fly_k
	LXI	D,16
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L428
	LXI	H,2
	SHLD	X_steer_k
	CALL	F_steer
L428:
	LHLD	X_fly_k
	LXI	D,8
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L429
	LXI	H,45
	SHLD	X_steer_k
	CALL	F_steer
L429:
	LHLD	X_fly_k
	LXI	D,4
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L430
	LXI	H,43
	SHLD	X_steer_k
	CALL	F_steer
L430:
	LHLD	X_fly_k
	LXI	D,2
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L431
	LHLD	V_mt
	MOV	A,H
	ORA	L
	JNZ	L431
	LHLD	V_missiles
	MOV	A,H
	ORA	L
	JZ	L431
	CALL	F_launch
L431:
	LHLD	X_fly_k
	LXI	D,1
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L432
	LXI	H,1
	SHLD	V_want
L432:
	LHLD	V_roll
	LXI	D,20
	XCHG
	CALL	CMPS
	JNC	L433
	LXI	H,20
	SHLD	V_roll
L433:
	LHLD	V_roll
	LXI	D,65516
	CALL	CMPS
	JNC	L434
	LXI	H,65516
	SHLD	V_roll
L434:
	LHLD	V_pitch
	LXI	D,14
	XCHG
	CALL	CMPS
	JNC	L435
	LXI	H,14
	SHLD	V_pitch
L435:
	LHLD	V_pitch
	LXI	D,65522
	CALL	CMPS
	JNC	L436
	LXI	H,65522
	SHLD	V_pitch
L436:
	LHLD	V_speed
	MOV	A,H
	ORA	A
	JP	L437
	LXI	H,0
	SHLD	V_speed
L437:
	LHLD	V_speed
	LXI	D,32
	XCHG
	CALL	CMPS
	JNC	L438
	LXI	H,32
	SHLD	V_speed
L438:
	LXI	H,0
	SHLD	X_fly_i
L439:
	LHLD	X_fly_i
	LXI	D,4
	CALL	CMPS
	JNC	L440
	LHLD	X_fly_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JZ	L442
	LHLD	X_fly_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DCX	H
	PUSH	H
	LHLD	X_fly_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_fly_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JNZ	L443
	LHLD	X_fly_i
	LXI	D,A_typ
	DAD	D
	MOV	A,M
	CPI	1
	JNZ	L444
	LHLD	V_level
	LXI	D,4
	CALL	CMPS
	JNC	L446
	LXI	H,3
	XCHG
	LHLD	X_fly_i
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	DAD	H
	LXI	D,A_dead
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JZ	L445
L446:
	LXI	H,0
	SHLD	X_dists_i
	CALL	F_dists
	LXI	D,1800
	CALL	CMPS
	JNC	L444
L445:
	LXI	H,40
	PUSH	H
	LHLD	X_fly_i
	DAD	H
	LXI	D,A_dead
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	JMP	L447
L444:
	LHLD	X_fly_i
	SHLD	X_fresh_i
	CALL	F_fresh
L447:
L443:
	JMP	L448
L442:
	LHLD	X_fly_i
	SHLD	X_move_i
	CALL	F_move
L448:
L441:
	LHLD	X_fly_i
	INX	H
	SHLD	X_fly_i
	JMP	L439
L440:
	LHLD	V_docked
	MOV	A,H
	ORA	L
	JZ	L449
	LXI	H,12
	SHLD	X_tunnel_n
	CALL	F_tunnel
	LXI	H,1
	RET
L449:
	LHLD	V_want
	MOV	A,H
	ORA	L
	JZ	L450
	LHLD	V_heat
	LXI	D,56
	CALL	CMPS
	JNC	L451
	CALL	F_shoot
	JMP	L452
L451:
	LXI	H,4
	SHLD	V_told
	LXI	H,12
	SHLD	V_note
	LXI	H,3
	SHLD	X_say_n
	CALL	F_say
L452:
L450:
	CALL	F_scene
	CALL	F_effects
	CALL	F_stars
	CALL	F_paint
	CALL	F_noises
	LHLD	V_heat
	LXI	D,1
	XCHG
	CALL	CMPS
	JNC	L453
	LHLD	V_heat
	DCX	H
	DCX	H
	SHLD	V_heat
L453:
	LHLD	V_tick
	LXI	D,3
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JNZ	L454
	LHLD	V_shield
	LXI	D,64
	CALL	CMPS
	JNC	L454
	LHLD	V_shield
	INX	H
	XCHG
	LHLD	V_boost
	XCHG
	DAD	D
	SHLD	V_shield
L454:
	LHLD	V_tick
	LXI	D,15
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JNZ	L455
	LHLD	V_energy
	LXI	D,64
	CALL	CMPS
	JNC	L455
	LHLD	V_energy
	INX	H
	SHLD	V_energy
L455:
	LHLD	V_jump
	MOV	A,H
	ORA	L
	JZ	L456
	LHLD	V_jump
	DCX	H
	SHLD	V_jump
	LXI	H,3
	SHLD	V_told
	LXI	H,2
	SHLD	V_note
	LHLD	V_jump
	MOV	A,H
	ORA	L
	JNZ	L457
	LHLD	V_fuel
	PUSH	H
	LHLD	V_cur
	SHLD	X_reach_a
	LHLD	V_dest
	SHLD	X_reach_b
	CALL	F_reach
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	V_fuel
	LHLD	V_dest
	SHLD	V_cur
	LXI	H,0
	SHLD	X_colours_k
	CALL	F_colours
	LXI	H,26
	SHLD	X_tunnel_n
	CALL	F_tunnel
	LXI	H,1
	SHLD	X_colours_k
	CALL	F_colours
	CALL	F_market
	CALL	F_skies
	LXI	H,1
	SHLD	X_space_k
	CALL	F_space
L457:
L456:
	LHLD	V_shield
	MOV	A,H
	ORA	L
	JNZ	L458
	LHLD	V_note
	MOV	A,H
	ORA	L
	JNZ	L458
	LXI	H,6
	SHLD	V_told
	LXI	H,10
	SHLD	V_note
	LXI	H,7
	SHLD	X_say_n
	CALL	F_say
L458:
	LHLD	V_note
	MOV	A,H
	ORA	L
	JZ	L459
	LHLD	V_note
	DCX	H
	SHLD	V_note
	JMP	L460
L459:
	LXI	H,0
	SHLD	V_told
L460:
	CALL	F_gauges
	LHLD	V_tick
	LXI	D,1
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L461
	CALL	F_scan
	JMP	L462
L461:
	CALL	F_dials
L462:
	LHLD	V_roll
	SHLD	X_drift_a
	CALL	F_drift
	SHLD	V_roll
	LHLD	V_pitch
	SHLD	X_drift_a
	CALL	F_drift
	SHLD	V_pitch
	LXI	H,0
	SHLD	V_yaw
	JMP	L399
L400:
	LXI	H,20
	SHLD	X_brief_k
	CALL	F_brief
	LXI	H,0
	SHLD	V_fx
	LXI	H,0
	SHLD	V_jing
	LXI	H,0
	SHLD	V_lock
	LXI	H,0
	SHLD	V_mt
	LXI	H,0
	SHLD	V_jump
	LXI	H,40
	SHLD	X_burst_x
	LXI	H,17
	SHLD	X_burst_y
	CALL	F_burst
L463:
	LHLD	V_bt
	MOV	A,H
	ORA	L
	JZ	L464
	CALL	CLR
	CALL	F_effects
	CALL	F_stars
	CALL	F_paint
	CALL	F_noises
	JMP	L463
L464:
	LXI	H,11
	CALL	SND
	LXI	H,0
	CALL	OUTP
	LXI	H,18
	LXI	D,26
	CALL	AT
	LXI	H,233
	CALL	PAP
	LXI	H,196
	CALL	INK
	LXI	H,T74
	CALL	PUTS
	LXI	H,T49
	CALL	PUTS
L465:
	LXI	H,1
	MOV	A,H
	ORA	L
	JZ	L466
	CALL	CLR
	CALL	F_stars
	CALL	FLUSH
	CALL	KEY
	SHLD	X_fly_k
	LHLD	X_fly_k
	LXI	D,32
	CALL	CMPHD
	JZ	L468
	LHLD	X_fly_k
	LXI	D,81
	CALL	CMPHD
	JZ	L468
	CALL	INP
	LXI	D,1
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L467
L468:
	LXI	H,0
	RET
L467:
	JMP	L465
L466:
	RET
F_menukey:
	CALL	KEY
	SHLD	X_menukey_k
	CALL	INP
	SHLD	X_menukey_b
	LXI	H,255
	XCHG
	LHLD	V_lastb
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	XCHG
	LHLD	X_menukey_b
	XCHG
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	SHLD	X_menukey_a
	LHLD	X_menukey_b
	SHLD	V_lastb
	LHLD	X_menukey_a
	LXI	D,128
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L469
	LXI	H,4
	SHLD	X_menukey_k
L469:
	LHLD	X_menukey_a
	LXI	D,64
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L470
	LXI	H,3
	SHLD	X_menukey_k
L470:
	LHLD	X_menukey_a
	LXI	D,32
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L471
	LXI	H,1
	SHLD	X_menukey_k
L471:
	LHLD	X_menukey_a
	LXI	D,16
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L472
	LXI	H,2
	SHLD	X_menukey_k
L472:
	LHLD	X_menukey_a
	LXI	D,1
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L473
	LXI	H,32
	SHLD	X_menukey_k
L473:
	LHLD	X_menukey_k
	RET
	RET
F_market:
	LXI	H,0
	SHLD	X_market_g
L474:
	LHLD	X_market_g
	LXI	D,8
	CALL	CMPS
	JNC	L475
	LHLD	X_market_g
	DAD	H
	LXI	D,A_BASEP
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_market_a
	LHLD	X_market_g
	DAD	H
	DAD	H
	PUSH	H
	LHLD	V_cur
	DAD	H
	LXI	D,A_ECO
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	DAD	D
	DAD	H
	LXI	D,A_ADJ
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_market_b
	LHLD	X_market_a
	XCHG
	LHLD	X_market_b
	XCHG
	DAD	D
	PUSH	H
	LHLD	X_market_a
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	INX	H
	INX	H
	INX	H
	CALL	RND
	XCHG
	POP	H
	DAD	D
	PUSH	H
	LHLD	X_market_a
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	PUSH	H
	LHLD	X_market_g
	DAD	H
	LXI	D,A_pr
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_market_b
	MOV	A,H
	ORA	A
	JP	L477
	LXI	H,18
	CALL	RND
	LXI	D,12
	DAD	D
	PUSH	H
	LHLD	X_market_g
	DAD	H
	LXI	D,A_stk
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	JMP	L478
L477:
	LXI	H,7
	CALL	RND
	PUSH	H
	LHLD	X_market_g
	DAD	H
	LXI	D,A_stk
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L478:
L476:
	LHLD	X_market_g
	INX	H
	SHLD	X_market_g
	JMP	L474
L475:
	RET
F_sysname:
	LHLD	X_sysname_k
	MOV	A,H
	ORA	L
	JNZ	L479
	LXI	H,T75
	CALL	PUTS
L479:
	LHLD	X_sysname_k
	LXI	D,1
	CALL	CMPHD
	JNZ	L480
	LXI	H,T76
	CALL	PUTS
L480:
	LHLD	X_sysname_k
	LXI	D,2
	CALL	CMPHD
	JNZ	L481
	LXI	H,T77
	CALL	PUTS
L481:
	LHLD	X_sysname_k
	LXI	D,3
	CALL	CMPHD
	JNZ	L482
	LXI	H,T78
	CALL	PUTS
L482:
	LHLD	X_sysname_k
	LXI	D,4
	CALL	CMPHD
	JNZ	L483
	LXI	H,T79
	CALL	PUTS
L483:
	LHLD	X_sysname_k
	LXI	D,5
	CALL	CMPHD
	JNZ	L484
	LXI	H,T80
	CALL	PUTS
L484:
	LHLD	X_sysname_k
	LXI	D,6
	CALL	CMPHD
	JNZ	L485
	LXI	H,T81
	CALL	PUTS
L485:
	LHLD	X_sysname_k
	LXI	D,7
	CALL	CMPHD
	JNZ	L486
	LXI	H,T82
	CALL	PUTS
L486:
	LHLD	X_sysname_k
	LXI	D,8
	CALL	CMPHD
	JNZ	L487
	LXI	H,T83
	CALL	PUTS
L487:
	LHLD	X_sysname_k
	LXI	D,9
	CALL	CMPHD
	JNZ	L488
	LXI	H,T84
	CALL	PUTS
L488:
	LHLD	X_sysname_k
	LXI	D,10
	CALL	CMPHD
	JNZ	L489
	LXI	H,T85
	CALL	PUTS
L489:
	LHLD	X_sysname_k
	LXI	D,11
	CALL	CMPHD
	JNZ	L490
	LXI	H,T86
	CALL	PUTS
L490:
	RET
F_econame:
	LHLD	X_econame_k
	MOV	A,H
	ORA	L
	JNZ	L491
	LXI	H,T87
	CALL	PUTS
L491:
	LHLD	X_econame_k
	LXI	D,1
	CALL	CMPHD
	JNZ	L492
	LXI	H,T88
	CALL	PUTS
L492:
	LHLD	X_econame_k
	LXI	D,2
	CALL	CMPHD
	JNZ	L493
	LXI	H,T89
	CALL	PUTS
L493:
	LHLD	X_econame_k
	LXI	D,3
	CALL	CMPHD
	JNZ	L494
	LXI	H,T90
	CALL	PUTS
L494:
	RET
F_story:
	LHLD	X_story_k
	MOV	A,H
	ORA	L
	JNZ	L495
	LXI	H,T91
	CALL	PUTS
L495:
	LHLD	X_story_k
	LXI	D,1
	CALL	CMPHD
	JNZ	L496
	LXI	H,T92
	CALL	PUTS
L496:
	LHLD	X_story_k
	LXI	D,2
	CALL	CMPHD
	JNZ	L497
	LXI	H,T93
	CALL	PUTS
L497:
	LHLD	X_story_k
	LXI	D,3
	CALL	CMPHD
	JNZ	L498
	LXI	H,T94
	CALL	PUTS
L498:
	LHLD	X_story_k
	LXI	D,4
	CALL	CMPHD
	JNZ	L499
	LXI	H,T95
	CALL	PUTS
L499:
	LHLD	X_story_k
	LXI	D,5
	CALL	CMPHD
	JNZ	L500
	LXI	H,T96
	CALL	PUTS
L500:
	LHLD	X_story_k
	LXI	D,6
	CALL	CMPHD
	JNZ	L501
	LXI	H,T97
	CALL	PUTS
L501:
	LHLD	X_story_k
	LXI	D,7
	CALL	CMPHD
	JNZ	L502
	LXI	H,T98
	CALL	PUTS
L502:
	LHLD	X_story_k
	LXI	D,8
	CALL	CMPHD
	JNZ	L503
	LXI	H,T99
	CALL	PUTS
L503:
	LHLD	X_story_k
	LXI	D,9
	CALL	CMPHD
	JNZ	L504
	LXI	H,T100
	CALL	PUTS
L504:
	LHLD	X_story_k
	LXI	D,10
	CALL	CMPHD
	JNZ	L505
	LXI	H,T101
	CALL	PUTS
L505:
	LHLD	X_story_k
	LXI	D,11
	CALL	CMPHD
	JNZ	L506
	LXI	H,T102
	CALL	PUTS
L506:
	RET
F_rank:
	LHLD	V_kills
	LXI	D,3
	CALL	CMPS
	JNC	L507
	LXI	H,T103
	CALL	PUTS
	JMP	L508
L507:
	LHLD	V_kills
	LXI	D,10
	CALL	CMPS
	JNC	L509
	LXI	H,T104
	CALL	PUTS
	JMP	L510
L509:
	LHLD	V_kills
	LXI	D,25
	CALL	CMPS
	JNC	L511
	LXI	H,T105
	CALL	PUTS
	JMP	L512
L511:
	LHLD	V_kills
	LXI	D,50
	CALL	CMPS
	JNC	L513
	LXI	H,T106
	CALL	PUTS
	JMP	L514
L513:
	LHLD	V_kills
	LXI	D,100
	CALL	CMPS
	JNC	L515
	LXI	H,T107
	CALL	PUTS
	JMP	L516
L515:
	LXI	H,T108
	CALL	PUTS
L516:
L514:
L512:
L510:
L508:
	RET
F_purse:
	LXI	H,24
	LXI	D,3
	CALL	AT
	LXI	H,16
	CALL	PAP
	LXI	H,250
	CALL	INK
	LXI	H,T109
	CALL	PUTS
	LXI	H,226
	CALL	INK
	LHLD	V_cash
	CALL	NUM
	LXI	H,250
	CALL	INK
	LXI	H,T110
	CALL	PUTS
	LXI	H,226
	CALL	INK
	LXI	H,0
	SHLD	X_purse_a
	LXI	H,0
	SHLD	X_purse_g
L517:
	LHLD	X_purse_g
	LXI	D,8
	CALL	CMPS
	JNC	L518
	LHLD	X_purse_g
	DAD	H
	LXI	D,A_own
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_purse_a
	XCHG
	DAD	D
	SHLD	X_purse_a
L519:
	LHLD	X_purse_g
	INX	H
	SHLD	X_purse_g
	JMP	L517
L518:
	LHLD	X_purse_a
	SHLD	V_used
	LHLD	X_purse_a
	CALL	NUM2
	LXI	H,47
	CALL	PUTCH
	LHLD	V_hold
	CALL	NUM2
	LXI	H,250
	CALL	INK
	LXI	H,T111
	CALL	PUTS
	LXI	H,226
	CALL	INK
	LHLD	V_fuel
	CALL	NUM2
	LXI	H,T112
	CALL	PUTS
	LXI	H,0
	CALL	CAP
	LXI	H,T113
	CALL	PUTS
	LHLD	V_cash
	CALL	NUM
	LXI	H,T114
	CALL	PUTS
	LHLD	V_fuel
	CALL	NUM2
	LXI	H,T115
	CALL	PUTS
	LHLD	V_used
	CALL	NUM2
	CALL	CAPX
	CALL	LEDGO
	RET
F_parade:
	LXI	H,3
	MOV	A,L
	STA	A_typ+0
	LHLD	X_parade_z
	SHLD	A_oz+0
	LXI	H,225
	SHLD	A_ox+0
	LXI	H,0
	SHLD	A_oy+0
	LXI	H,0
	SHLD	X_spin_i
	LXI	H,7
	SHLD	X_spin_a
	CALL	F_spin
	LXI	H,0
	SHLD	X_nod_i
	LXI	H,5
	SHLD	X_nod_a
	CALL	F_nod
	LXI	H,0
	SHLD	X_tidy_i
	CALL	F_tidy
	CALL	CLR
	LXI	H,0
	SHLD	X_draw_i
	CALL	F_draw
	CALL	FLUSH
	RET
F_pose:
	LXI	H,9000
	SHLD	A_nx+0
	LXI	H,0
	SHLD	A_ny+0
	LXI	H,52036
	SHLD	A_nz+0
	LXI	H,0
	SHLD	A_rx+0
	LXI	H,16256
	SHLD	A_ry+0
	LXI	H,0
	SHLD	A_rz+0
	LXI	H,0
	SHLD	V_roll
	LXI	H,0
	SHLD	V_pitch
	LXI	H,0
	SHLD	V_yaw
	CALL	F_sunset
	RET
F_goods:
	LXI	H,6
	XCHG
	LHLD	X_goods_g
	XCHG
	DAD	D
	LXI	D,3
	CALL	AT
	LXI	H,16
	CALL	PAP
	LXI	H,250
	CALL	INK
	LHLD	X_goods_k
	MOV	A,H
	ORA	L
	JZ	L520
	LXI	H,226
	CALL	INK
	LXI	H,62
	CALL	PUTCH
	JMP	L521
L520:
	LXI	H,32
	CALL	PUTCH
L521:
	LHLD	X_goods_g
	MOV	A,H
	ORA	L
	JNZ	L522
	LXI	H,T116
	CALL	PUTS
L522:
	LHLD	X_goods_g
	LXI	D,1
	CALL	CMPHD
	JNZ	L523
	LXI	H,T117
	CALL	PUTS
L523:
	LHLD	X_goods_g
	LXI	D,2
	CALL	CMPHD
	JNZ	L524
	LXI	H,T118
	CALL	PUTS
L524:
	LHLD	X_goods_g
	LXI	D,3
	CALL	CMPHD
	JNZ	L525
	LXI	H,T119
	CALL	PUTS
L525:
	LHLD	X_goods_g
	LXI	D,4
	CALL	CMPHD
	JNZ	L526
	LXI	H,T120
	CALL	PUTS
L526:
	LHLD	X_goods_g
	LXI	D,5
	CALL	CMPHD
	JNZ	L527
	LXI	H,T121
	CALL	PUTS
L527:
	LHLD	X_goods_g
	LXI	D,6
	CALL	CMPHD
	JNZ	L528
	LXI	H,T122
	CALL	PUTS
L528:
	LHLD	X_goods_g
	LXI	D,7
	CALL	CMPHD
	JNZ	L529
	LXI	H,T123
	CALL	PUTS
L529:
	LXI	H,T20
	CALL	PUTS
	LHLD	X_goods_g
	DAD	H
	LXI	D,A_pr
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	NUM
	LXI	H,T124
	CALL	PUTS
	LHLD	X_goods_g
	DAD	H
	LXI	D,A_stk
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	NUM2
	LXI	H,T125
	CALL	PUTS
	LHLD	X_goods_g
	DAD	H
	LXI	D,A_own
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JZ	L530
	LXI	H,46
	CALL	INK
L530:
	LHLD	X_goods_g
	DAD	H
	LXI	D,A_own
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	NUM2
	RET
F_trade:
	CALL	F_blank
	LXI	H,0
	SHLD	X_colours_k
	CALL	F_colours
	LXI	H,2
	LXI	D,3
	CALL	AT
	LXI	H,51
	CALL	INK
	LXI	H,T126
	CALL	PUTS
	LHLD	V_cur
	SHLD	X_sysname_k
	CALL	F_sysname
	LXI	H,4
	LXI	D,3
	CALL	AT
	LXI	H,244
	CALL	INK
	LXI	H,T127
	CALL	PUTS
	LXI	H,16
	LXI	D,3
	CALL	AT
	LXI	H,T128
	CALL	PUTS
	LXI	H,17
	LXI	D,3
	CALL	AT
	LXI	H,T129
	CALL	PUTS
	LXI	H,0
	SHLD	X_trade_c
	LXI	H,0
	SHLD	X_trade_i
L531:
	LHLD	X_trade_i
	LXI	D,8
	CALL	CMPS
	JNC	L532
	LHLD	X_trade_i
	PUSH	H
	LHLD	X_trade_i
	MOV	A,H
	ORA	L
	JNZ	L534
	LXI	H,1
	JMP	L535
L534:
	LXI	H,0
L535:
	PUSH	H
	POP	H
	SHLD	X_goods_k
	POP	H
	SHLD	X_goods_g
	CALL	F_goods
L533:
	LHLD	X_trade_i
	INX	H
	SHLD	X_trade_i
	JMP	L531
L532:
	CALL	F_purse
	CALL	F_pose
L536:
	LXI	H,1
	MOV	A,H
	ORA	L
	JZ	L537
	CALL	STIR
	CALL	F_menukey
	SHLD	X_trade_k
	LHLD	X_trade_c
	SHLD	X_trade_g
	LHLD	X_trade_k
	LXI	D,1
	CALL	CMPHD
	JNZ	L538
	LHLD	X_trade_c
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L538
	LHLD	X_trade_c
	DCX	H
	SHLD	X_trade_c
L538:
	LHLD	X_trade_k
	LXI	D,2
	CALL	CMPHD
	JNZ	L539
	LHLD	X_trade_c
	LXI	D,7
	CALL	CMPS
	JNC	L539
	LHLD	X_trade_c
	INX	H
	SHLD	X_trade_c
L539:
	LHLD	X_trade_g
	XCHG
	LHLD	X_trade_c
	XCHG
	CALL	CMPHD
	JZ	L540
	LHLD	X_trade_g
	SHLD	X_goods_g
	LXI	H,0
	SHLD	X_goods_k
	CALL	F_goods
	LHLD	X_trade_c
	SHLD	X_goods_g
	LXI	H,1
	SHLD	X_goods_k
	CALL	F_goods
L540:
	LHLD	X_trade_k
	LXI	D,3
	CALL	CMPHD
	JNZ	L541
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_stk
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JZ	L541
	LHLD	V_cash
	PUSH	H
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_pr
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	CALL	CMPS
	JC	L541
	LHLD	V_used
	XCHG
	LHLD	V_hold
	XCHG
	CALL	CMPS
	JNC	L541
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_stk
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DCX	H
	PUSH	H
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_stk
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_own
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	INX	H
	PUSH	H
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_own
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	V_cash
	PUSH	H
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_pr
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	V_cash
	LXI	H,12
	CALL	SND
	LHLD	X_trade_c
	SHLD	X_goods_g
	LXI	H,1
	SHLD	X_goods_k
	CALL	F_goods
	CALL	F_purse
L541:
	LHLD	X_trade_k
	LXI	D,4
	CALL	CMPHD
	JNZ	L542
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_own
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	MOV	A,H
	ORA	L
	JZ	L542
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_own
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	DCX	H
	PUSH	H
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_own
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_stk
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,99
	CALL	CMPS
	JNC	L543
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_stk
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	INX	H
	PUSH	H
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_stk
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L543:
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_pr
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_trade_c
	DAD	H
	LXI	D,A_pr
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_earn_n
	CALL	F_earn
	LXI	H,13
	CALL	SND
	LHLD	X_trade_c
	SHLD	X_goods_g
	LXI	H,1
	SHLD	X_goods_k
	CALL	F_goods
	CALL	F_purse
L542:
	LHLD	X_trade_k
	LXI	D,32
	CALL	CMPHD
	JZ	L545
	LHLD	X_trade_k
	LXI	D,13
	CALL	CMPHD
	JNZ	L544
L545:
	RET
L544:
	LXI	H,640
	SHLD	X_parade_z
	CALL	F_parade
	JMP	L536
L537:
	RET
F_price:
	LHLD	X_price_g
	MOV	A,H
	ORA	L
	JNZ	L546
	LXI	H,2
	RET
L546:
	LHLD	X_price_g
	LXI	D,1
	CALL	CMPHD
	JNZ	L547
	LXI	H,60
	RET
L547:
	LHLD	X_price_g
	LXI	D,2
	CALL	CMPHD
	JNZ	L548
	LXI	H,500
	RET
L548:
	LHLD	X_price_g
	LXI	D,3
	CALL	CMPHD
	JNZ	L549
	LHLD	V_laser
	MOV	A,H
	ORA	L
	JZ	L550
	LXI	H,3000
	RET
L550:
	LXI	H,900
	RET
L549:
	LHLD	X_price_g
	LXI	D,4
	CALL	CMPHD
	JNZ	L551
	LXI	H,700
	RET
L551:
	LHLD	X_price_g
	LXI	D,5
	CALL	CMPHD
	JNZ	L552
	LXI	H,1500
	RET
L552:
	LXI	H,1000
	RET
	RET
F_fitted:
	LHLD	X_fitted_g
	MOV	A,H
	ORA	L
	JNZ	L553
	LHLD	V_fuel
	LXI	D,30
	CALL	CMPS
	JC	L554
	LXI	H,1
	JMP	L555
L554:
	LXI	H,0
L555:
	RET
L553:
	LHLD	X_fitted_g
	LXI	D,1
	CALL	CMPHD
	JNZ	L556
	LHLD	V_missiles
	LXI	D,4
	CALL	CMPS
	JC	L557
	LXI	H,1
	JMP	L558
L557:
	LXI	H,0
L558:
	RET
L556:
	LHLD	X_fitted_g
	LXI	D,2
	CALL	CMPHD
	JNZ	L559
	LHLD	V_hold
	LXI	D,40
	CALL	CMPS
	JC	L560
	LXI	H,1
	JMP	L561
L560:
	LXI	H,0
L561:
	RET
L559:
	LHLD	X_fitted_g
	LXI	D,3
	CALL	CMPHD
	JNZ	L562
	LHLD	V_laser
	LXI	D,2
	CALL	CMPS
	JC	L563
	LXI	H,1
	JMP	L564
L563:
	LXI	H,0
L564:
	RET
L562:
	LHLD	X_fitted_g
	LXI	D,4
	CALL	CMPHD
	JNZ	L565
	LHLD	V_cooler
	LXI	D,1
	CALL	CMPS
	JC	L566
	LXI	H,1
	JMP	L567
L566:
	LXI	H,0
L567:
	RET
L565:
	LHLD	X_fitted_g
	LXI	D,5
	CALL	CMPHD
	JNZ	L568
	LHLD	V_boost
	LXI	D,1
	CALL	CMPS
	JC	L569
	LXI	H,1
	JMP	L570
L569:
	LXI	H,0
L570:
	RET
L568:
	LHLD	V_autodock
	LXI	D,1
	CALL	CMPS
	JC	L571
	LXI	H,1
	JMP	L572
L571:
	LXI	H,0
L572:
	RET
	RET
F_part:
	LXI	H,6
	XCHG
	LHLD	X_part_g
	XCHG
	DAD	D
	LXI	D,3
	CALL	AT
	LXI	H,16
	CALL	PAP
	LXI	H,250
	CALL	INK
	LHLD	X_part_k
	MOV	A,H
	ORA	L
	JZ	L573
	LXI	H,226
	CALL	INK
	LXI	H,62
	CALL	PUTCH
	JMP	L574
L573:
	LXI	H,32
	CALL	PUTCH
L574:
	LHLD	X_part_g
	MOV	A,H
	ORA	L
	JNZ	L575
	LXI	H,T130
	CALL	PUTS
L575:
	LHLD	X_part_g
	LXI	D,1
	CALL	CMPHD
	JNZ	L576
	LXI	H,T131
	CALL	PUTS
L576:
	LHLD	X_part_g
	LXI	D,2
	CALL	CMPHD
	JNZ	L577
	LXI	H,T132
	CALL	PUTS
L577:
	LHLD	X_part_g
	LXI	D,3
	CALL	CMPHD
	JNZ	L578
	LXI	H,T133
	CALL	PUTS
L578:
	LHLD	X_part_g
	LXI	D,4
	CALL	CMPHD
	JNZ	L579
	LXI	H,T134
	CALL	PUTS
L579:
	LHLD	X_part_g
	LXI	D,5
	CALL	CMPHD
	JNZ	L580
	LXI	H,T135
	CALL	PUTS
L580:
	LHLD	X_part_g
	LXI	D,6
	CALL	CMPHD
	JNZ	L581
	LXI	H,T136
	CALL	PUTS
L581:
	LXI	H,T20
	CALL	PUTS
	LHLD	X_part_g
	SHLD	X_fitted_g
	CALL	F_fitted
	MOV	A,H
	ORA	L
	JZ	L582
	LXI	H,46
	CALL	INK
	LXI	H,T137
	CALL	PUTS
	JMP	L583
L582:
	LHLD	X_part_g
	SHLD	X_price_g
	CALL	F_price
	CALL	NUM
L583:
	RET
F_yard:
	CALL	F_blank
	LXI	H,0
	SHLD	X_colours_k
	CALL	F_colours
	LXI	H,2
	LXI	D,3
	CALL	AT
	LXI	H,51
	CALL	INK
	LXI	H,T138
	CALL	PUTS
	LHLD	V_cur
	SHLD	X_sysname_k
	CALL	F_sysname
	LXI	H,4
	LXI	D,3
	CALL	AT
	LXI	H,244
	CALL	INK
	LXI	H,T139
	CALL	PUTS
	LXI	H,16
	LXI	D,3
	CALL	AT
	LXI	H,T140
	CALL	PUTS
	LXI	H,17
	LXI	D,3
	CALL	AT
	LXI	H,T129
	CALL	PUTS
	LXI	H,0
	SHLD	X_yard_c
	LXI	H,0
	SHLD	X_yard_i
L584:
	LHLD	X_yard_i
	LXI	D,7
	CALL	CMPS
	JNC	L585
	LHLD	X_yard_i
	PUSH	H
	LHLD	X_yard_i
	MOV	A,H
	ORA	L
	JNZ	L587
	LXI	H,1
	JMP	L588
L587:
	LXI	H,0
L588:
	PUSH	H
	POP	H
	SHLD	X_part_k
	POP	H
	SHLD	X_part_g
	CALL	F_part
L586:
	LHLD	X_yard_i
	INX	H
	SHLD	X_yard_i
	JMP	L584
L585:
	CALL	F_purse
	CALL	F_pose
L589:
	LXI	H,1
	MOV	A,H
	ORA	L
	JZ	L590
	CALL	STIR
	CALL	F_menukey
	SHLD	X_yard_k
	LHLD	X_yard_c
	SHLD	X_yard_g
	LHLD	X_yard_k
	LXI	D,1
	CALL	CMPHD
	JNZ	L591
	LHLD	X_yard_c
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L591
	LHLD	X_yard_c
	DCX	H
	SHLD	X_yard_c
L591:
	LHLD	X_yard_k
	LXI	D,2
	CALL	CMPHD
	JNZ	L592
	LHLD	X_yard_c
	LXI	D,6
	CALL	CMPS
	JNC	L592
	LHLD	X_yard_c
	INX	H
	SHLD	X_yard_c
L592:
	LHLD	X_yard_g
	XCHG
	LHLD	X_yard_c
	XCHG
	CALL	CMPHD
	JZ	L593
	LHLD	X_yard_g
	SHLD	X_part_g
	LXI	H,0
	SHLD	X_part_k
	CALL	F_part
	LHLD	X_yard_c
	SHLD	X_part_g
	LXI	H,1
	SHLD	X_part_k
	CALL	F_part
L593:
	LHLD	X_yard_k
	LXI	D,3
	CALL	CMPHD
	JNZ	L594
	LHLD	X_yard_c
	SHLD	X_fitted_g
	CALL	F_fitted
	MOV	A,H
	ORA	L
	JNZ	L594
	LHLD	X_yard_c
	SHLD	X_price_g
	CALL	F_price
	SHLD	X_yard_a
	LHLD	V_cash
	XCHG
	LHLD	X_yard_a
	XCHG
	CALL	CMPS
	JC	L595
	LHLD	V_cash
	XCHG
	LHLD	X_yard_a
	XCHG
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	V_cash
	LXI	H,12
	CALL	SND
	LHLD	X_yard_c
	MOV	A,H
	ORA	L
	JNZ	L596
	LHLD	V_fuel
	INX	H
	SHLD	V_fuel
L596:
	LHLD	X_yard_c
	LXI	D,1
	CALL	CMPHD
	JNZ	L597
	LHLD	V_missiles
	INX	H
	SHLD	V_missiles
L597:
	LHLD	X_yard_c
	LXI	D,2
	CALL	CMPHD
	JNZ	L598
	LXI	H,40
	SHLD	V_hold
L598:
	LHLD	X_yard_c
	LXI	D,3
	CALL	CMPHD
	JNZ	L599
	LHLD	V_laser
	INX	H
	SHLD	V_laser
L599:
	LHLD	X_yard_c
	LXI	D,4
	CALL	CMPHD
	JNZ	L600
	LXI	H,1
	SHLD	V_cooler
L600:
	LHLD	X_yard_c
	LXI	D,5
	CALL	CMPHD
	JNZ	L601
	LXI	H,1
	SHLD	V_boost
L601:
	LHLD	X_yard_c
	LXI	D,6
	CALL	CMPHD
	JNZ	L602
	LXI	H,1
	SHLD	V_autodock
L602:
	LHLD	X_yard_c
	SHLD	X_part_g
	LXI	H,1
	SHLD	X_part_k
	CALL	F_part
	CALL	F_purse
L595:
L594:
	LHLD	X_yard_k
	LXI	D,32
	CALL	CMPHD
	JZ	L604
	LHLD	X_yard_k
	LXI	D,13
	CALL	CMPHD
	JNZ	L603
L604:
	RET
L603:
	LXI	H,640
	SHLD	X_parade_z
	CALL	F_parade
	JMP	L589
L590:
	RET
F_pin:
	LXI	H,244
	SHLD	X_pin_a
	LHLD	V_cur
	SHLD	X_reach_a
	LHLD	X_pin_k
	SHLD	X_reach_b
	CALL	F_reach
	XCHG
	LHLD	V_fuel
	XCHG
	XCHG
	CALL	CMPS
	JC	L605
	LXI	H,46
	SHLD	X_pin_a
L605:
	LHLD	X_pin_k
	XCHG
	LHLD	V_cur
	XCHG
	CALL	CMPHD
	JNZ	L606
	LXI	H,51
	SHLD	X_pin_a
L606:
	LHLD	X_pin_k
	XCHG
	LHLD	X_pin_d
	XCHG
	CALL	CMPHD
	JNZ	L607
	LXI	H,226
	SHLD	X_pin_a
L607:
	LHLD	X_pin_a
	CALL	INK
	LHLD	X_pin_k
	DAD	H
	LXI	D,A_SPY
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_pin_k
	DAD	H
	LXI	D,A_SPX
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	CALL	AT
	LHLD	X_pin_k
	XCHG
	LHLD	V_cur
	XCHG
	CALL	CMPHD
	JNZ	L608
	LXI	H,64
	CALL	PUTCH
	JMP	L609
L608:
	LXI	H,42
	CALL	PUTCH
L609:
	LXI	H,32
	CALL	PUTCH
	LHLD	X_pin_k
	SHLD	X_sysname_k
	CALL	F_sysname
	RET
F_about:
	LXI	H,20
	LXI	D,3
	CALL	AT
	LXI	H,226
	CALL	INK
	LHLD	X_about_k
	SHLD	X_sysname_k
	CALL	F_sysname
	LXI	H,250
	CALL	INK
	LXI	H,T20
	CALL	PUTS
	LHLD	X_about_k
	DAD	H
	LXI	D,A_ECO
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_econame_k
	CALL	F_econame
	LXI	H,T141
	CALL	PUTS
	LHLD	X_about_k
	DAD	H
	LXI	D,A_DNG
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_about_a
	LXI	H,0
	SHLD	X_about_i
L610:
	LHLD	X_about_i
	LXI	D,8
	CALL	CMPS
	JNC	L611
	LXI	H,238
	CALL	INK
	LHLD	X_about_i
	XCHG
	LHLD	X_about_a
	XCHG
	CALL	CMPS
	JNC	L613
	LXI	H,196
	CALL	INK
L613:
	LXI	H,42
	CALL	PUTCH
L612:
	LHLD	X_about_i
	INX	H
	SHLD	X_about_i
	JMP	L610
L611:
	LXI	H,250
	CALL	INK
	LXI	H,T142
	CALL	PUTS
	LHLD	V_cur
	SHLD	X_reach_a
	LHLD	X_about_k
	SHLD	X_reach_b
	CALL	F_reach
	SHLD	X_about_a
	LXI	H,46
	CALL	INK
	LHLD	X_about_a
	XCHG
	LHLD	V_fuel
	XCHG
	XCHG
	CALL	CMPS
	JNC	L614
	LXI	H,196
	CALL	INK
L614:
	LHLD	X_about_a
	CALL	NUM2
	LXI	H,250
	CALL	INK
	LXI	H,T143
	CALL	PUTS
	LHLD	V_fuel
	CALL	NUM2
	LXI	H,T50
	CALL	PUTS
	LXI	H,21
	LXI	D,3
	CALL	AT
	LXI	H,244
	CALL	INK
	LHLD	X_about_k
	SHLD	X_story_k
	CALL	F_story
	LXI	H,T50
	CALL	PUTS
	LXI	H,0
	CALL	CAP
	LXI	H,T144
	CALL	PUTS
	LXI	H,0
	CALL	CAP
	LHLD	X_about_k
	SHLD	X_sysname_k
	CALL	F_sysname
	LXI	H,10
	CALL	CAP
	LXI	H,T145
	CALL	PUTS
	LHLD	X_about_a
	CALL	NUM2
	LXI	H,T143
	CALL	PUTS
	LHLD	V_fuel
	CALL	NUM2
	CALL	CAPX
	CALL	LEDGO
	RET
F_chart:
	CALL	F_blank
	LXI	H,1
	LXI	D,3
	CALL	AT
	LXI	H,51
	CALL	INK
	LXI	H,T146
	CALL	PUTS
	LXI	H,0
	SHLD	X_chart_i
L615:
	LHLD	X_chart_i
	LXI	D,12
	CALL	CMPS
	JNC	L616
	LHLD	X_chart_i
	SHLD	X_pin_k
	LHLD	V_dest
	SHLD	X_pin_d
	CALL	F_pin
L617:
	LHLD	X_chart_i
	INX	H
	SHLD	X_chart_i
	JMP	L615
L616:
	LXI	H,23
	LXI	D,3
	CALL	AT
	LXI	H,244
	CALL	INK
	LXI	H,T147
	CALL	PUTS
	LHLD	V_dest
	SHLD	X_about_k
	CALL	F_about
L618:
	LXI	H,1
	MOV	A,H
	ORA	L
	JZ	L619
	CALL	STIR
	CALL	F_menukey
	SHLD	X_chart_k
	LHLD	V_dest
	SHLD	X_chart_g
	LHLD	X_chart_k
	LXI	D,1
	CALL	CMPHD
	JZ	L621
	LHLD	X_chart_k
	LXI	D,4
	CALL	CMPHD
	JNZ	L620
L621:
	LHLD	V_dest
	DCX	H
	SHLD	V_dest
	LHLD	V_dest
	MOV	A,H
	ORA	A
	JP	L622
	LXI	H,11
	SHLD	V_dest
L622:
L620:
	LHLD	X_chart_k
	LXI	D,2
	CALL	CMPHD
	JZ	L624
	LHLD	X_chart_k
	LXI	D,3
	CALL	CMPHD
	JNZ	L623
L624:
	LHLD	V_dest
	INX	H
	SHLD	V_dest
	LHLD	V_dest
	LXI	D,11
	XCHG
	CALL	CMPS
	JNC	L625
	LXI	H,0
	SHLD	V_dest
L625:
L623:
	LHLD	X_chart_g
	XCHG
	LHLD	V_dest
	XCHG
	CALL	CMPHD
	JZ	L626
	LHLD	X_chart_g
	SHLD	X_pin_k
	LHLD	V_dest
	SHLD	X_pin_d
	CALL	F_pin
	LHLD	V_dest
	SHLD	X_pin_k
	LHLD	V_dest
	SHLD	X_pin_d
	CALL	F_pin
	LHLD	V_dest
	SHLD	X_about_k
	CALL	F_about
L626:
	LHLD	X_chart_k
	LXI	D,32
	CALL	CMPHD
	JZ	L628
	LHLD	X_chart_k
	LXI	D,13
	CALL	CMPHD
	JNZ	L627
L628:
	RET
L627:
	JMP	L618
L619:
	RET
F_lobby:
	CALL	F_blank
	LXI	H,0
	SHLD	X_colours_k
	CALL	F_colours
	LXI	H,2
	LXI	D,3
	CALL	AT
	LXI	H,51
	CALL	INK
	LXI	H,T148
	CALL	PUTS
	LHLD	V_cur
	SHLD	X_sysname_k
	CALL	F_sysname
	LXI	H,3
	LXI	D,3
	CALL	AT
	LXI	H,244
	CALL	INK
	LHLD	V_cur
	SHLD	X_story_k
	CALL	F_story
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,250
	CALL	INK
	LHLD	V_cur
	DAD	H
	LXI	D,A_ECO
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_econame_k
	CALL	F_econame
	LXI	H,7
	LXI	D,3
	CALL	AT
	LXI	H,226
	CALL	INK
	LXI	H,T149
	CALL	PUTS
	LXI	H,8
	LXI	D,3
	CALL	AT
	LXI	H,T150
	CALL	PUTS
	LXI	H,9
	LXI	D,3
	CALL	AT
	LXI	H,T151
	CALL	PUTS
	LXI	H,10
	LXI	D,3
	CALL	AT
	LXI	H,T152
	CALL	PUTS
	LHLD	V_news
	MOV	A,H
	ORA	L
	JZ	L629
	LXI	H,196
	CALL	INK
	LXI	H,T153
	CALL	PUTS
	LXI	H,226
	CALL	INK
L629:
	LXI	H,11
	LXI	D,3
	CALL	AT
	LXI	H,T154
	CALL	PUTS
	LXI	H,12
	LXI	D,3
	CALL	AT
	LXI	H,T155
	CALL	PUTS
	LXI	H,13
	LXI	D,3
	CALL	AT
	LXI	H,T156
	CALL	PUTS
	LXI	H,15
	LXI	D,3
	CALL	AT
	LXI	H,250
	CALL	INK
	LXI	H,T157
	CALL	PUTS
	LXI	H,46
	CALL	INK
	CALL	F_rank
	LXI	H,250
	CALL	INK
	LXI	H,T158
	CALL	PUTS
	LXI	H,46
	CALL	INK
	LHLD	V_kills
	CALL	NUM
	LXI	H,16
	LXI	D,3
	CALL	AT
	LXI	H,250
	CALL	INK
	LXI	H,T159
	CALL	PUTS
	LXI	H,46
	CALL	INK
	LHLD	V_dest
	XCHG
	LHLD	V_cur
	XCHG
	CALL	CMPHD
	JNZ	L630
	LXI	H,T160
	CALL	PUTS
	JMP	L631
L630:
	LHLD	V_dest
	SHLD	X_sysname_k
	CALL	F_sysname
L631:
	CALL	F_purse
	CALL	F_pose
	RET
F_lesson:
	CALL	F_blank
	LXI	H,2
	LXI	D,3
	CALL	AT
	LXI	H,51
	CALL	INK
	LXI	H,T161
	CALL	PUTS
	LXI	H,250
	CALL	INK
	LXI	H,4
	LXI	D,3
	CALL	AT
	LXI	H,T162
	CALL	PUTS
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,T163
	CALL	PUTS
	LXI	H,6
	LXI	D,3
	CALL	AT
	LXI	H,T164
	CALL	PUTS
	LXI	H,7
	LXI	D,3
	CALL	AT
	LXI	H,T165
	CALL	PUTS
	LXI	H,8
	LXI	D,3
	CALL	AT
	LXI	H,T166
	CALL	PUTS
	LXI	H,9
	LXI	D,3
	CALL	AT
	LXI	H,T167
	CALL	PUTS
	LXI	H,10
	LXI	D,3
	CALL	AT
	LXI	H,T168
	CALL	PUTS
	LXI	H,11
	LXI	D,3
	CALL	AT
	LXI	H,T169
	CALL	PUTS
	LXI	H,12
	LXI	D,3
	CALL	AT
	LXI	H,T170
	CALL	PUTS
	LXI	H,226
	CALL	INK
	LXI	H,14
	LXI	D,3
	CALL	AT
	LXI	H,T171
	CALL	PUTS
	LXI	H,15
	LXI	D,3
	CALL	AT
	LXI	H,T172
	CALL	PUTS
	LXI	H,17
	LXI	D,3
	CALL	AT
	LXI	H,T173
	CALL	PUTS
	LXI	H,244
	CALL	INK
	LXI	H,20
	LXI	D,3
	CALL	AT
	LXI	H,T174
	CALL	PUTS
	LXI	H,23
	LXI	D,3
	CALL	AT
	LXI	H,T175
	CALL	PUTS
L632:
	CALL	KEY
	MOV	A,H
	ORA	L
	JNZ	L633
	CALL	STIR
	JMP	L632
L633:
	RET
F_prize:
	LHLD	V_job
	LXI	D,1
	CALL	CMPHD
	JNZ	L634
	LHLD	V_jobat
	DAD	H
	LXI	D,A_DNG
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,35
	CALL	MULHD
	LXI	D,50
	DAD	D
	RET
L634:
	LHLD	V_jobat
	DAD	H
	LXI	D,A_DNG
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,60
	CALL	MULHD
	LXI	D,120
	DAD	D
	RET
	RET
F_arrived:
	LXI	H,0
	SHLD	V_news
	LXI	H,0
	SHLD	V_paid
	LHLD	V_job
	LXI	D,1
	CALL	CMPHD
	JNZ	L637
	LHLD	V_jobat
	XCHG
	LHLD	V_cur
	XCHG
	CALL	CMPHD
	JZ	L636
L637:
	LHLD	V_job
	LXI	D,3
	CALL	CMPHD
	JNZ	L635
L636:
	CALL	F_prize
	SHLD	V_paid
	LXI	H,9
	CALL	SND
	LHLD	V_paid
	SHLD	X_earn_n
	CALL	F_earn
	LXI	H,0
	SHLD	V_job
	LXI	H,1
	SHLD	V_news
L635:
	LHLD	V_tale
	LXI	D,7
	CALL	CMPS
	JNC	L638
	LHLD	V_tale
	LXI	D,5
	CALL	CMPHD
	JZ	L638
	LHLD	V_tale
	DAD	H
	LXI	D,A_TALE
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	V_cur
	XCHG
	CALL	CMPHD
	JNZ	L638
	LHLD	V_tale
	INX	H
	SHLD	V_tale
	LXI	H,2
	SHLD	V_news
	LXI	H,10
	CALL	SND
	LHLD	V_tale
	LXI	D,7
	CALL	CMPS
	JNC	L639
	LXI	H,150
	SHLD	X_earn_n
	CALL	F_earn
	JMP	L640
L639:
	LXI	H,5000
	SHLD	X_earn_n
	CALL	F_earn
L640:
L638:
	LXI	H,2
	CALL	RND
	LXI	D,1
	DAD	D
	SHLD	V_offer
	LXI	H,12
	CALL	RND
	SHLD	V_offat
L641:
	LHLD	V_offat
	XCHG
	LHLD	V_cur
	XCHG
	CALL	CMPHD
	JZ	L643
	LHLD	V_cur
	SHLD	X_reach_a
	LHLD	V_offat
	SHLD	X_reach_b
	CALL	F_reach
	LXI	D,30
	XCHG
	CALL	CMPS
	JC	L643
	LHLD	V_offer
	LXI	D,2
	CALL	CMPHD
	JNZ	L642
	LHLD	V_offat
	DAD	H
	LXI	D,A_DNG
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,3
	CALL	CMPS
	JNC	L642
L643:
	LXI	H,12
	CALL	RND
	SHLD	V_offat
	JMP	L641
L642:
	RET
F_tell:
	LHLD	X_tell_k
	MOV	A,H
	ORA	L
	JNZ	L644
	LXI	H,T176
	CALL	PUTS
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,T177
	CALL	PUTS
L644:
	LHLD	X_tell_k
	LXI	D,1
	CALL	CMPHD
	JNZ	L645
	LXI	H,T178
	CALL	PUTS
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,T179
	CALL	PUTS
	LXI	H,6
	LXI	D,3
	CALL	AT
	LXI	H,T180
	CALL	PUTS
L645:
	LHLD	X_tell_k
	LXI	D,2
	CALL	CMPHD
	JNZ	L646
	LXI	H,T181
	CALL	PUTS
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,T182
	CALL	PUTS
	LXI	H,6
	LXI	D,3
	CALL	AT
	LXI	H,T183
	CALL	PUTS
L646:
	LHLD	X_tell_k
	LXI	D,3
	CALL	CMPHD
	JNZ	L647
	LXI	H,T184
	CALL	PUTS
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,T185
	CALL	PUTS
	LXI	H,6
	LXI	D,3
	CALL	AT
	LXI	H,T186
	CALL	PUTS
L647:
	LHLD	X_tell_k
	LXI	D,4
	CALL	CMPHD
	JNZ	L648
	LXI	H,T187
	CALL	PUTS
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,T188
	CALL	PUTS
	LXI	H,6
	LXI	D,3
	CALL	AT
	LXI	H,T189
	CALL	PUTS
L648:
	LHLD	X_tell_k
	LXI	D,5
	CALL	CMPHD
	JNZ	L649
	LXI	H,T190
	CALL	PUTS
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,T191
	CALL	PUTS
	LXI	H,6
	LXI	D,3
	CALL	AT
	LXI	H,T192
	CALL	PUTS
L649:
	LHLD	X_tell_k
	LXI	D,6
	CALL	CMPHD
	JNZ	L650
	LXI	H,T193
	CALL	PUTS
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,T194
	CALL	PUTS
L650:
	LHLD	X_tell_k
	LXI	D,7
	CALL	CMPHD
	JNZ	L651
	LXI	H,T195
	CALL	PUTS
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,T196
	CALL	PUTS
	LXI	H,6
	LXI	D,3
	CALL	AT
	LXI	H,T197
	CALL	PUTS
L651:
	RET
F_chore:
	LHLD	X_chore_j
	LXI	D,1
	CALL	CMPHD
	JNZ	L652
	LXI	H,T198
	CALL	PUTS
	JMP	L653
L652:
	LXI	H,T199
	CALL	PUTS
L653:
	LHLD	X_chore_w
	SHLD	X_sysname_k
	CALL	F_sysname
	RET
F_jobs:
	CALL	F_blank
	LXI	H,0
	SHLD	X_colours_k
	CALL	F_colours
	LXI	H,2
	LXI	D,3
	CALL	AT
	LXI	H,51
	CALL	INK
	LXI	H,T200
	CALL	PUTS
	LXI	H,4
	LXI	D,3
	CALL	AT
	LXI	H,250
	CALL	INK
	LHLD	V_news
	LXI	D,2
	CALL	CMPHD
	JNZ	L654
	LXI	H,226
	CALL	INK
L654:
	LHLD	V_tale
	SHLD	X_tell_k
	CALL	F_tell
	LXI	H,9
	LXI	D,3
	CALL	AT
	LXI	H,51
	CALL	INK
	LXI	H,T201
	CALL	PUTS
	LXI	H,10
	LXI	D,3
	CALL	AT
	LXI	H,250
	CALL	INK
	LHLD	V_paid
	MOV	A,H
	ORA	L
	JZ	L655
	LXI	H,46
	CALL	INK
	LXI	H,T202
	CALL	PUTS
	LHLD	V_paid
	CALL	NUM
	JMP	L656
L655:
	LHLD	V_job
	MOV	A,H
	ORA	L
	JZ	L657
	LHLD	V_job
	SHLD	X_chore_j
	LHLD	V_jobat
	SHLD	X_chore_w
	CALL	F_chore
	LXI	H,11
	LXI	D,3
	CALL	AT
	LXI	H,46
	CALL	INK
	LXI	H,T203
	CALL	PUTS
	CALL	F_prize
	CALL	NUM
	JMP	L658
L657:
	LXI	H,T204
	CALL	PUTS
L658:
L656:
	LXI	H,13
	LXI	D,3
	CALL	AT
	LXI	H,51
	CALL	INK
	LXI	H,T205
	CALL	PUTS
	LXI	H,14
	LXI	D,3
	CALL	AT
	LXI	H,250
	CALL	INK
	LHLD	V_job
	MOV	A,H
	ORA	L
	JNZ	L659
	LHLD	V_offer
	MOV	A,H
	ORA	L
	JZ	L659
	LHLD	V_offer
	SHLD	X_chore_j
	LHLD	V_offat
	SHLD	X_chore_w
	CALL	F_chore
	LXI	H,15
	LXI	D,3
	CALL	AT
	LXI	H,226
	CALL	INK
	LXI	H,T206
	CALL	PUTS
	JMP	L660
L659:
	LXI	H,T207
	CALL	PUTS
L660:
	LXI	H,17
	LXI	D,3
	CALL	AT
	LXI	H,244
	CALL	INK
	LXI	H,T129
	CALL	PUTS
	CALL	F_purse
	LXI	H,0
	SHLD	V_news
	CALL	F_pose
L661:
	LXI	H,1
	MOV	A,H
	ORA	L
	JZ	L662
	CALL	STIR
	CALL	F_menukey
	SHLD	X_jobs_k
	LHLD	X_jobs_k
	LXI	D,65
	CALL	CMPHD
	JNZ	L663
	LHLD	V_job
	MOV	A,H
	ORA	L
	JNZ	L663
	LHLD	V_offer
	MOV	A,H
	ORA	L
	JZ	L663
	LHLD	V_offer
	SHLD	V_job
	LHLD	V_offat
	SHLD	V_jobat
	LHLD	V_offat
	SHLD	V_dest
	LXI	H,0
	SHLD	V_offer
	LXI	H,0
	SHLD	V_paid
	LXI	H,15
	LXI	D,3
	CALL	AT
	LXI	H,16
	CALL	PAP
	LXI	H,46
	CALL	INK
	LXI	H,T208
	CALL	PUTS
L663:
	LHLD	X_jobs_k
	LXI	D,32
	CALL	CMPHD
	JZ	L665
	LHLD	X_jobs_k
	LXI	D,13
	CALL	CMPHD
	JNZ	L664
L665:
	RET
L664:
	LXI	H,640
	SHLD	X_parade_z
	CALL	F_parade
	JMP	L661
L662:
	RET
F_crc:
	LHLD	V_chk
	DAD	H
	SHLD	X_crc_h
	LHLD	X_crc_b
	MOV	A,H
	ORA	L
	JZ	L666
	LHLD	X_crc_h
	INX	H
	SHLD	X_crc_h
L666:
	LHLD	X_crc_h
	LXI	D,256
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L667
	LHLD	X_crc_h
	LXI	D,255
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	LXI	D,29
	MOV	A,L
	XRA	E
	MOV	L,A
	MOV	A,H
	XRA	D
	MOV	H,A
	SHLD	X_crc_h
L667:
	LHLD	X_crc_h
	SHLD	V_chk
	RET
F_put:
L668:
	LHLD	X_put_n
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L669
	LHLD	X_put_v
	LXI	D,1
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	SHLD	X_put_b
	LHLD	X_put_v
	CALL	ASR1
	SHLD	X_put_v
	LHLD	X_put_b
	SHLD	X_crc_b
	CALL	F_crc
	LHLD	X_put_b
	MOV	A,H
	ORA	L
	JZ	L670
	LHLD	V_ci
	DAD	H
	LXI	D,A_cd
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	V_cw
	XCHG
	DAD	D
	PUSH	H
	LHLD	V_ci
	DAD	H
	LXI	D,A_cd
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L670:
	LHLD	V_cw
	DAD	H
	SHLD	V_cw
	LHLD	V_cw
	LXI	D,32
	CALL	CMPHD
	JNZ	L671
	LXI	H,1
	SHLD	V_cw
	LHLD	V_ci
	INX	H
	SHLD	V_ci
L671:
	LHLD	X_put_n
	DCX	H
	SHLD	X_put_n
	JMP	L668
L669:
	RET
F_get:
	LXI	H,0
	SHLD	X_get_v
	LXI	H,1
	SHLD	X_get_w
L672:
	LHLD	X_get_n
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L673
	LXI	H,0
	SHLD	X_get_b
	LHLD	V_ci
	DAD	H
	LXI	D,A_cd
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	V_cw
	XCHG
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	MOV	A,H
	ORA	L
	JZ	L674
	LXI	H,1
	SHLD	X_get_b
	LHLD	X_get_v
	XCHG
	LHLD	X_get_w
	XCHG
	DAD	D
	SHLD	X_get_v
L674:
	LHLD	X_get_b
	SHLD	X_crc_b
	CALL	F_crc
	LHLD	X_get_w
	DAD	H
	SHLD	X_get_w
	LHLD	V_cw
	DAD	H
	SHLD	V_cw
	LHLD	V_cw
	LXI	D,32
	CALL	CMPHD
	JNZ	L675
	LXI	H,1
	SHLD	V_cw
	LHLD	V_ci
	INX	H
	SHLD	V_ci
L675:
	LHLD	X_get_n
	DCX	H
	SHLD	X_get_n
	JMP	L672
L673:
	LHLD	X_get_v
	RET
	RET
F_rewind:
	LXI	H,0
	SHLD	V_ci
	LXI	H,1
	SHLD	V_cw
	LXI	H,90
	SHLD	V_chk
	RET
F_save:
	LHLD	V_cash
	SHLD	X_save_a
	LXI	H,0
	SHLD	X_save_g
L676:
	LHLD	X_save_g
	LXI	D,8
	CALL	CMPS
	JNC	L677
	LXI	H,0
	SHLD	X_save_i
L679:
	LHLD	X_save_i
	PUSH	H
	LHLD	X_save_g
	DAD	H
	LXI	D,A_own
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	POP	H
	CALL	CMPS
	JNC	L680
	LHLD	X_save_g
	DAD	H
	LXI	D,A_pr
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	XCHG
	LHLD	X_save_a
	XCHG
	DAD	D
	PUSH	H
	LHLD	X_save_g
	DAD	H
	LXI	D,A_pr
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	CALL	ASR1
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	SHLD	X_save_a
	LHLD	X_save_a
	LXI	D,30000
	XCHG
	CALL	CMPS
	JNC	L682
	LXI	H,30000
	SHLD	X_save_a
L682:
L681:
	LHLD	X_save_i
	INX	H
	SHLD	X_save_i
	JMP	L679
L680:
L678:
	LHLD	X_save_g
	INX	H
	SHLD	X_save_g
	JMP	L676
L677:
	LXI	H,0
	SHLD	X_save_i
L683:
	LHLD	X_save_i
	LXI	D,12
	CALL	CMPS
	JNC	L684
	LXI	H,0
	PUSH	H
	LHLD	X_save_i
	DAD	H
	LXI	D,A_cd
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L685:
	LHLD	X_save_i
	INX	H
	SHLD	X_save_i
	JMP	L683
L684:
	CALL	F_rewind
	LHLD	X_save_a
	SHLD	X_put_v
	LXI	H,15
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_kills
	SHLD	X_put_v
	LXI	H,10
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_cur
	SHLD	X_put_v
	LXI	H,4
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_fuel
	SHLD	X_put_v
	LXI	H,5
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_missiles
	SHLD	X_put_v
	LXI	H,3
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_hold
	LXI	D,20
	XCHG
	CALL	CMPS
	JNC	L686
	LXI	H,1
	JMP	L687
L686:
	LXI	H,0
L687:
	SHLD	X_put_v
	LXI	H,1
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_laser
	SHLD	X_put_v
	LXI	H,2
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_cooler
	SHLD	X_put_v
	LXI	H,1
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_boost
	SHLD	X_put_v
	LXI	H,1
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_autodock
	SHLD	X_put_v
	LXI	H,1
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_tale
	SHLD	X_put_v
	LXI	H,3
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_job
	SHLD	X_put_v
	LXI	H,2
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_jobat
	SHLD	X_put_v
	LXI	H,4
	SHLD	X_put_n
	CALL	F_put
	LHLD	V_chk
	SHLD	X_put_v
	LXI	H,8
	SHLD	X_put_n
	CALL	F_put
	CALL	F_blank
	LXI	H,3
	LXI	D,3
	CALL	AT
	LXI	H,51
	CALL	INK
	LXI	H,T209
	CALL	PUTS
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,250
	CALL	INK
	LXI	H,T210
	CALL	PUTS
	LXI	H,8
	LXI	D,10
	CALL	AT
	LXI	H,226
	CALL	INK
	LXI	H,13
	SHLD	X_save_p
	LXI	H,0
	SHLD	X_save_i
L688:
	LHLD	X_save_i
	LXI	D,12
	CALL	CMPS
	JNC	L689
	LHLD	X_save_i
	DAD	H
	LXI	D,A_cd
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	PUSH	H
	LHLD	X_save_i
	DAD	H
	XCHG
	LHLD	X_save_p
	XCHG
	DAD	D
	XCHG
	LHLD	X_save_i
	XCHG
	DAD	D
	LXI	D,7
	DAD	D
	LXI	D,31
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	XCHG
	POP	H
	MOV	A,L
	XRA	E
	MOV	L,A
	MOV	A,H
	XRA	D
	MOV	H,A
	SHLD	X_save_p
	LHLD	X_save_p
	LXI	D,A_ABC
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	CALL	PUTCH
	LHLD	X_save_i
	LXI	D,3
	CALL	CMPHD
	JZ	L692
	LHLD	X_save_i
	LXI	D,7
	CALL	CMPHD
	JNZ	L691
L692:
	LXI	H,32
	CALL	PUTCH
	LXI	H,32
	CALL	PUTCH
L691:
L690:
	LHLD	X_save_i
	INX	H
	SHLD	X_save_i
	JMP	L688
L689:
	LXI	H,11
	LXI	D,3
	CALL	AT
	LXI	H,250
	CALL	INK
	LXI	H,T211
	CALL	PUTS
	LXI	H,12
	LXI	D,3
	CALL	AT
	LXI	H,T212
	CALL	PUTS
	LXI	H,15
	LXI	D,3
	CALL	AT
	LXI	H,244
	CALL	INK
	LXI	H,T213
	CALL	PUTS
L693:
	CALL	KEY
	MOV	A,H
	ORA	L
	JNZ	L694
	CALL	STIR
	JMP	L693
L694:
	RET
F_load:
	CALL	F_blank
	LXI	H,3
	LXI	D,3
	CALL	AT
	LXI	H,51
	CALL	INK
	LXI	H,T214
	CALL	PUTS
	LXI	H,5
	LXI	D,3
	CALL	AT
	LXI	H,250
	CALL	INK
	LXI	H,T215
	CALL	PUTS
	LXI	H,0
	SHLD	X_load_n
L695:
	LXI	H,1
	MOV	A,H
	ORA	L
	JZ	L696
	LXI	H,8
	LXI	D,10
	CALL	AT
	LXI	H,226
	CALL	INK
	LXI	H,0
	SHLD	X_load_i
L697:
	LHLD	X_load_i
	LXI	D,12
	CALL	CMPS
	JNC	L698
	LHLD	X_load_i
	XCHG
	LHLD	X_load_n
	XCHG
	CALL	CMPS
	JNC	L700
	LHLD	X_load_i
	DAD	H
	LXI	D,A_cd
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	LXI	D,A_ABC
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	CALL	PUTCH
	JMP	L701
L700:
	LXI	H,45
	CALL	PUTCH
L701:
	LHLD	X_load_i
	LXI	D,3
	CALL	CMPHD
	JZ	L703
	LHLD	X_load_i
	LXI	D,7
	CALL	CMPHD
	JNZ	L702
L703:
	LXI	H,32
	CALL	PUTCH
	LXI	H,32
	CALL	PUTCH
L702:
L699:
	LHLD	X_load_i
	INX	H
	SHLD	X_load_i
	JMP	L697
L698:
	LHLD	X_load_n
	LXI	D,12
	CALL	CMPHD
	JNZ	L704
	JMP	L696
L704:
	LXI	H,0
	SHLD	X_load_k
L705:
	LHLD	X_load_k
	MOV	A,H
	ORA	L
	JNZ	L706
	CALL	STIR
	CALL	KEY
	SHLD	X_load_k
	JMP	L705
L706:
	LHLD	X_load_k
	LXI	D,13
	CALL	CMPHD
	JNZ	L707
	LXI	H,0
	RET
L707:
	LHLD	X_load_k
	LXI	D,8
	CALL	CMPHD
	JZ	L709
	LHLD	X_load_k
	LXI	D,95
	CALL	CMPHD
	JNZ	L708
L709:
	LHLD	X_load_n
	LXI	D,0
	XCHG
	CALL	CMPS
	JNC	L708
	LHLD	X_load_n
	DCX	H
	SHLD	X_load_n
L708:
	LXI	H,0
	SHLD	X_load_i
L710:
	LHLD	X_load_i
	LXI	D,32
	CALL	CMPS
	JNC	L711
	LHLD	X_load_i
	LXI	D,A_ABC
	DAD	D
	MOV	A,M
	MOV	L,A
	MVI	H,0
	XCHG
	LHLD	X_load_k
	XCHG
	CALL	CMPHD
	JNZ	L713
	LHLD	X_load_i
	PUSH	H
	LHLD	X_load_n
	DAD	H
	LXI	D,A_cd
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_load_n
	INX	H
	SHLD	X_load_n
	JMP	L711
L713:
L712:
	LHLD	X_load_i
	INX	H
	SHLD	X_load_i
	JMP	L710
L711:
	JMP	L695
L696:
	LXI	H,13
	SHLD	X_load_p
	LXI	H,0
	SHLD	X_load_i
L714:
	LHLD	X_load_i
	LXI	D,12
	CALL	CMPS
	JNC	L715
	LHLD	X_load_i
	DAD	H
	LXI	D,A_cd
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	SHLD	X_load_k
	LHLD	X_load_i
	DAD	H
	XCHG
	LHLD	X_load_p
	XCHG
	DAD	D
	XCHG
	LHLD	X_load_i
	XCHG
	DAD	D
	LXI	D,7
	DAD	D
	LXI	D,31
	MOV	A,L
	ANA	E
	MOV	L,A
	MOV	A,H
	ANA	D
	MOV	H,A
	XCHG
	LHLD	X_load_k
	XCHG
	MOV	A,L
	XRA	E
	MOV	L,A
	MOV	A,H
	XRA	D
	MOV	H,A
	PUSH	H
	LHLD	X_load_i
	DAD	H
	LXI	D,A_cd
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
	LHLD	X_load_k
	SHLD	X_load_p
L716:
	LHLD	X_load_i
	INX	H
	SHLD	X_load_i
	JMP	L714
L715:
	CALL	F_rewind
	LXI	H,15
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_cash
	LXI	H,10
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_kills
	LXI	H,4
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_cur
	LXI	H,5
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_fuel
	LXI	H,3
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_missiles
	LXI	H,20
	SHLD	V_hold
	LXI	H,1
	SHLD	X_get_n
	CALL	F_get
	MOV	A,H
	ORA	L
	JZ	L717
	LXI	H,40
	SHLD	V_hold
L717:
	LXI	H,2
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_laser
	LXI	H,1
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_cooler
	LXI	H,1
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_boost
	LXI	H,1
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_autodock
	LXI	H,3
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_tale
	LXI	H,2
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_job
	LXI	H,4
	SHLD	X_get_n
	CALL	F_get
	SHLD	V_jobat
	LHLD	V_chk
	SHLD	X_load_k
	LXI	H,8
	SHLD	X_get_n
	CALL	F_get
	SHLD	X_load_n
	LHLD	X_load_n
	XCHG
	LHLD	X_load_k
	XCHG
	CALL	CMPHD
	JNZ	L718
	LHLD	V_cur
	LXI	D,12
	CALL	CMPS
	JNC	L718
	LHLD	V_jobat
	LXI	D,12
	CALL	CMPS
	JNC	L718
	LHLD	V_laser
	LXI	D,3
	CALL	CMPS
	JNC	L718
	LHLD	V_fuel
	LXI	D,31
	CALL	CMPS
	JNC	L718
	LHLD	V_missiles
	LXI	D,5
	CALL	CMPS
	JNC	L718
	LHLD	V_cash
	LXI	D,30000
	XCHG
	CALL	CMPS
	JC	L718
	LXI	H,1
	RET
L718:
	LXI	H,11
	LXI	D,3
	CALL	AT
	LXI	H,196
	CALL	INK
	LXI	H,T216
	CALL	PUTS
L719:
	CALL	KEY
	MOV	A,H
	ORA	L
	JNZ	L720
	CALL	STIR
	JMP	L719
L720:
	LXI	H,0
	RET
	RET
F_dock:
	CALL	F_lobby
L721:
	LXI	H,1
	MOV	A,H
	ORA	L
	JZ	L722
	CALL	STIR
	CALL	F_menukey
	SHLD	X_dock_k
	LHLD	X_dock_k
	LXI	D,49
	CALL	CMPHD
	JNZ	L723
	CALL	F_trade
	CALL	F_lobby
L723:
	LHLD	X_dock_k
	LXI	D,50
	CALL	CMPHD
	JNZ	L724
	CALL	F_yard
	CALL	F_lobby
L724:
	LHLD	X_dock_k
	LXI	D,51
	CALL	CMPHD
	JNZ	L725
	CALL	F_chart
	CALL	F_lobby
L725:
	LHLD	X_dock_k
	LXI	D,52
	CALL	CMPHD
	JNZ	L726
	CALL	F_jobs
	CALL	F_lobby
L726:
	LHLD	X_dock_k
	LXI	D,53
	CALL	CMPHD
	JNZ	L727
	CALL	F_save
	CALL	F_lobby
L727:
	LHLD	X_dock_k
	LXI	D,54
	CALL	CMPHD
	JNZ	L728
	CALL	F_lesson
	CALL	F_lobby
L728:
	LHLD	X_dock_k
	LXI	D,32
	CALL	CMPHD
	JNZ	L729
	LXI	H,1
	RET
L729:
	LHLD	X_dock_k
	LXI	D,81
	CALL	CMPHD
	JNZ	L730
	LXI	H,0
	RET
L730:
	LXI	H,640
	SHLD	X_parade_z
	CALL	F_parade
	JMP	L721
L722:
	RET
F_newgame:
	LXI	H,150
	SHLD	V_cash
	LXI	H,0
	SHLD	V_kills
	LXI	H,20
	SHLD	V_fuel
	LXI	H,2
	SHLD	V_missiles
	LXI	H,20
	SHLD	V_hold
	LXI	H,0
	SHLD	V_laser
	LXI	H,0
	SHLD	V_cooler
	LXI	H,0
	SHLD	V_boost
	LXI	H,0
	SHLD	V_autodock
	LXI	H,0
	SHLD	V_cur
	LXI	H,0
	SHLD	V_tale
	LXI	H,0
	SHLD	V_job
	LXI	H,0
	SHLD	V_jobat
	RET
F_main:
L731:
	LXI	H,1
	MOV	A,H
	ORA	L
	JZ	L732
	CALL	F_intro
	SHLD	X_main_k
	LHLD	X_main_k
	MOV	A,H
	ORA	L
	JNZ	L733
	RET
L733:
L734:
	CALL	INP
	MOV	A,H
	ORA	L
	JZ	L735
	CALL	STIR
	JMP	L734
L735:
	CALL	F_newgame
	LHLD	X_main_k
	LXI	D,2
	CALL	CMPHD
	JNZ	L736
	CALL	F_load
	MOV	A,H
	ORA	L
	JNZ	L737
	JMP	L731
L737:
L736:
	LHLD	V_cur
	SHLD	V_dest
	LXI	H,0
	SHLD	X_main_g
L738:
	LHLD	X_main_g
	LXI	D,8
	CALL	CMPS
	JNC	L739
	LXI	H,0
	PUSH	H
	LHLD	X_main_g
	DAD	H
	LXI	D,A_own
	DAD	D
	POP	D
	MOV	M,E
	INX	H
	MOV	M,D
L740:
	LHLD	X_main_g
	INX	H
	SHLD	X_main_g
	JMP	L738
L739:
	CALL	F_market
L741:
	LXI	H,1
	MOV	A,H
	ORA	L
	JZ	L742
	CALL	F_arrived
	CALL	F_dock
	MOV	A,H
	ORA	L
	JNZ	L743
	JMP	L742
L743:
L744:
	CALL	INP
	MOV	A,H
	ORA	L
	JZ	L745
	CALL	STIR
	JMP	L744
L745:
	CALL	F_fly
	MOV	A,H
	ORA	L
	JNZ	L746
	JMP	L742
L746:
L747:
	CALL	INP
	MOV	A,H
	ORA	L
	JZ	L748
	CALL	STIR
	JMP	L747
L748:
	JMP	L741
L742:
	JMP	L731
L732:
	RET
; ---------------- HAND WRITTEN ROUTINES ----------------
NEGH:	MOV	A,L
	CMA
	MOV	L,A
	MOV	A,H
	CMA
	MOV	H,A
	INX	H
	RET
ASR1:	MOV	A,H
	RAL
	MOV	A,H
	RAR
	MOV	H,A
	MOV	A,L
	RAR
	MOV	L,A
	RET
CMPHD:	MOV	A,H
	CMP	D
	RNZ
	MOV	A,L
	CMP	E
	RET
; SIGNED COMPARE: CARRY IF HL < DE
CMPS:	MOV	A,D
	XRI	80H
	MOV	D,A
	MOV	A,H
	XRI	80H
	CMP	D
	RNZ
	MOV	A,L
	CMP	E
	RET
; HL = LOW 16 BITS OF HL * DE
MULHD:	MOV	B,H
	MOV	C,L
	LXI	H,0
MH1:	MOV	A,D
	ORA	E
	RZ
	MOV	A,D
	RAR
	MOV	D,A
	MOV	A,E
	RAR
	MOV	E,A
	JNC	MH2
	DAD	B
MH2:	MOV	A,C
	ADD	A
	MOV	C,A
	MOV	A,B
	ADC	A
	MOV	B,A
	JMP	MH1
; HL = HL * DE FOR SMALL SIGNED NUMBERS, BY QUARTER SQUARES
FMUL:	PUSH	H
	PUSH	D
	DAD	D
	CALL	SQR
	POP	D
	XTHL
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	CALL	SQR
	XCHG
	POP	H
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	RET
SQR:	MOV	A,H
	ORA	A
	CM	NEGH
	DAD	H
	LXI	D,SQT
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
	RET
; HL = HL * DE / 128, DE FROM -127 TO 127
MULSH:	MOV	A,H
	XRA	D
	PUSH	PSW
	MOV	A,D
	ORA	A
	JP	MS0
	XRA	A
	SUB	E
	MOV	E,A
MS0:	MOV	C,E
	MOV	A,H
	ORA	A
	CM	NEGH
	XCHG
	LXI	H,0
	MVI	B,7
MS1:	MOV	A,C
	RRC
	MOV	C,A
	JNC	MS2
	DAD	D
	JMP	MS3
MS2:	ORA	A
MS3:	MOV	A,H
	RAR
	MOV	H,A
	MOV	A,L
	RAR
	MOV	L,A
	DCR	B
	JNZ	MS1
	POP	PSW
	RP
	JMP	NEGH
; HL = HL / DE TOWARDS ZERO, DE POSITIVE
DIVHD:	MOV	A,H
	ORA	A
	PUSH	PSW
	CM	NEGH
	MOV	A,D
	ORA	A
	JNZ	DV0
	MOV	A,E
	ORA	A
	JM	DV0
	XRA	A
	MVI	B,16
DF1:	DAD	H
	RAL
	CMP	E
	JC	DF2
	SUB	E
	INR	L
DF2:	DCR	B
	JNZ	DF1
	POP	PSW
	RP
	JMP	NEGH
DV0:	MOV	B,H
	MOV	C,L
	LXI	H,0
	MVI	A,16
	STA	DVC
DV1:	MOV	A,C
	ADD	A
	MOV	C,A
	MOV	A,B
	ADC	A
	MOV	B,A
	MOV	A,L
	ADC	A
	MOV	L,A
	MOV	A,H
	ADC	A
	MOV	H,A
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	JNC	DV2
	DAD	D
	JMP	DV3
DV2:	INR	C
DV3:	LDA	DVC
	DCR	A
	STA	DVC
	JNZ	DV1
	MOV	H,B
	MOV	L,C
	POP	PSW
	RP
	JMP	NEGH
; RANDOM NUMBER BELOW HL (1-255)
RND:	MOV	B,L
	LHLD	SEED
	MVI	C,8
RN1:	MOV	A,H
	ORA	A
	RAR
	MOV	H,A
	MOV	A,L
	RAR
	MOV	L,A
	JNC	RN2
	MOV	A,H
	XRI	0B4H
	MOV	H,A
RN2:	DCR	C
	JNZ	RN1
	SHLD	SEED
	MOV	A,L
RN3:	CMP	B
	JC	RN4
	SUB	B
	JMP	RN3
RN4:	MOV	L,A
	MVI	H,0
	RET
; STIR THE SEED
STIR:	LHLD	SEED
	INX	H
	MOV	A,H
	ORA	L
	JNZ	SI1
	INX	H
SI1:	SHLD	SEED
	RET
; ---------------- DRAWING INTO THE VIEW BUFFER ----------------
CLR:	LXI	H,VB
	MVI	B,170
	XRA	A
CL1:	MOV	M,A
	INX	H
	MOV	M,A
	INX	H
	MOV	M,A
	INX	H
	MOV	M,A
	INX	H
	MOV	M,A
	INX	H
	MOV	M,A
	INX	H
	MOV	M,A
	INX	H
	MOV	M,A
	INX	H
	DCR	B
	JNZ	CL1
	RET
; ROW V_HY FROM V_HA UP TO BUT NOT INCLUDING V_HB1, COLOURS V_POLC
SPAN:	LDA	V_HA
	MOV	B,A
	LDA	V_HB1
	MOV	C,A
	LDA	V_HY
SPANF:	MOV	E,A
	MOV	A,C
	SUB	B
	RC
	RZ
	MOV	C,A
	MOV	A,E
	ANI	1
	STA	SPODD
	MOV	A,E
	ANI	0FEH
	MOV	E,A
	MVI	D,0
	LXI	H,ROWA
	DAD	D
	MOV	A,M
	ADD	B
	MOV	E,A
	INX	H
	MOV	A,M
	ACI	0
	MOV	D,A
	XCHG
	LDA	SPODD
	ORA	A
	LDA	V_POLC
	JNZ	SF2
	ANI	0F0H
	MOV	B,A
SF1:	MOV	A,M
	ANI	0FH
	ORA	B
	MOV	M,A
	INX	H
	DCR	C
	JNZ	SF1
	RET
SF2:	ANI	0FH
	MOV	B,A
SF3:	MOV	A,M
	ANI	0F0H
	ORA	B
	MOV	M,A
	INX	H
	DCR	C
	JNZ	SF3
	RET
; FILL THE CONVEX POLYGON IN A_PXA A_PYA: HL = CORNERS, DE = COLOURS
POLY:	MOV	A,E
	STA	V_POLC
	MOV	A,L
	STA	PN
; CLOSE THE LOOP
	DAD	H
	XCHG
	LXI	H,A_PXA
	DAD	D
	PUSH	D
	XCHG
	LHLD	A_PXA
	XCHG
	MOV	M,E
	INX	H
	MOV	M,D
	POP	D
	LXI	H,A_PYA
	DAD	D
	XCHG
	LHLD	A_PYA
	XCHG
	MOV	M,E
	INX	H
	MOV	M,D
; TOP AND BOTTOM ROWS
	LDA	PN
	MOV	B,A
	MVI	D,33
	MVI	E,0
	LXI	H,A_PYA
PO1:	MOV	C,M
	INX	H
	MOV	A,M
	INX	H
	ORA	A
	JM	PO2
	JNZ	PO3
	MOV	A,C
	CPI	34
	JC	PO4
PO3:	MVI	A,33
	JMP	PO4
PO2:	XRA	A
PO4:	CMP	D
	JNC	PO5
	MOV	D,A
PO5:	CMP	E
	JC	PO6
	MOV	E,A
PO6:	DCR	B
	JNZ	PO1
	MOV	A,D
	STA	PTOP
	MOV	A,E
	SUB	D
	INR	A
	STA	PROWS
	MOV	B,A
; EMPTY THOSE ROWS
	MOV	A,D
	CALL	PAIRA
PO7:	MVI	M,80
	INX	H
	MVI	M,0
	INX	H
	DCR	B
	JNZ	PO7
; WALK THE EDGES
	LXI	H,A_PXA
	SHLD	EPX
	LXI	H,A_PYA
	SHLD	EPY
PO8:	CALL	EDGE
	LHLD	EPX
	INX	H
	INX	H
	SHLD	EPX
	LHLD	EPY
	INX	H
	INX	H
	SHLD	EPY
	LDA	PN
	DCR	A
	STA	PN
	JNZ	PO8
; FILL
	LDA	PTOP
	CALL	PAIRA
PO9:	MOV	B,M
	INX	H
	MOV	C,M
	INX	H
	PUSH	H
	LDA	PTOP
	CALL	SPANF
	POP	H
	LDA	PTOP
	INR	A
	STA	PTOP
	LDA	PROWS
	DCR	A
	STA	PROWS
	JNZ	PO9
	RET
; HL = PAIRS + 2 * A
PAIRA:	ADD	A
	MOV	L,A
	MVI	H,0
	PUSH	D
	LXI	D,PAIRS
	DAD	D
	POP	D
	RET
; ONE EDGE, FROM THE POINT AT EPX EPY TO THE NEXT
EDGE:	LHLD	EPY
	MOV	E,M
	INX	H
	MOV	D,M
	INX	H
	MOV	C,M
	INX	H
	MOV	B,M
	XCHG
	SHLD	EY0
	MOV	H,B
	MOV	L,C
	SHLD	EY1
	LHLD	EPX
	MOV	E,M
	INX	H
	MOV	D,M
	INX	H
	MOV	C,M
	INX	H
	MOV	B,M
	XCHG
	SHLD	EX0
	MOV	H,B
	MOV	L,C
	SHLD	EX1
	LHLD	EY0
	XCHG
	LHLD	EY1
	CALL	CMPS
	JNC	ED1
; GOING UP: SWAP ENDS
	LHLD	EY0
	XCHG
	LHLD	EY1
	SHLD	EY0
	XCHG
	SHLD	EY1
	LHLD	EX0
	XCHG
	LHLD	EX1
	SHLD	EX0
	XCHG
	SHLD	EX1
ED1:	LHLD	EY1
	MOV	A,H
	ORA	A
	RM
	LHLD	EY0
	LXI	D,34
	CALL	CMPS
	RNC
	LHLD	EY0
	XCHG
	LHLD	EY1
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	ORA	L
	JNZ	ED2
; FLAT EDGE: JUST ITS TWO ENDS
	LHLD	EX1
	CALL	X64
	LXI	D,0
	MVI	A,1
	STA	ECNT
	CALL	EWALK
	LHLD	EX0
	CALL	X64
	LXI	D,0
	MVI	A,1
	STA	ECNT
	JMP	EWALK
ED2:	PUSH	H
	LHLD	EX0
	XCHG
	LHLD	EX1
	MOV	A,L
	SUB	E
	MOV	L,A
	MOV	A,H
	SBB	D
	MOV	H,A
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	POP	D
	CALL	DIVHD
	SHLD	ESLO
	LHLD	EX0
	CALL	X64
	SHLD	EXX
	LHLD	EY0
	MOV	A,H
	ORA	A
	JP	ED3
; STARTS ABOVE THE VIEW: SKIP DOWN TO ROW 0
	CALL	NEGH
	XCHG
	LHLD	ESLO
	CALL	MULHD
	XCHG
	LHLD	EXX
	DAD	D
	SHLD	EXX
	LXI	H,0
	SHLD	EY0
ED3:	LHLD	EY1
	LXI	D,33
	CALL	CMPS
	JC	ED4
	LXI	H,33
ED4:	LDA	EY0
	MOV	E,A
	MOV	A,L
	SUB	E
	INR	A
	STA	ECNT
	LHLD	ESLO
	XCHG
	LHLD	EXX
; WALK ECNT ROWS FROM ROW EY0: HL = X * 64, DE = STEP
EWALK:	XCHG
	SHLD	ESTP
	XCHG
	PUSH	H
	LDA	EY0
	CALL	PAIRA
	XTHL
	XCHG
	LHLD	ESTP
	XCHG
EW1:	MOV	A,H
	ORA	A
	JM	EW2
	CPI	14H
	JNC	EW3
	PUSH	H
	DAD	H
	DAD	H
	MOV	A,H
	POP	H
	MOV	C,A
	INR	A
	MOV	B,A
	JMP	EW4
EW2:	LXI	B,0
	JMP	EW4
EW3:	LXI	B,5050H
EW4:	XTHL
	MOV	A,C
	CMP	M
	JNC	EW5
	MOV	M,C
EW5:	INX	H
	MOV	A,B
	CMP	M
	JC	EW6
	MOV	M,B
EW6:	INX	H
	XTHL
	DAD	D
	LDA	ECNT
	DCR	A
	STA	ECNT
	JNZ	EW1
	POP	H
	RET
; HL = HL * 64 + 32
X64:	DAD	H
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	DAD	H
	LXI	D,32
	DAD	D
	RET
; ---------------- SEND WHAT CHANGED TO THE SCREEN ----------------
FLUSH:	MVI	A,0FFH
	STA	CINK
	STA	CPAP
	LXI	H,VB
	LXI	D,SB
	XRA	A
	STA	FROW
FL1:	MVI	B,80
	MVI	A,0FFH
	STA	FCUR
FL2:	LDAX	D
	CMP	M
	JNZ	FL4
FL3:	INX	H
	INX	D
	DCR	B
	JNZ	FL2
FL9:	LDA	FROW
	INR	A
	STA	FROW
	CPI	17
	JNZ	FL1
	RET
FL4:	MVI	A,80
	SUB	B
	STA	FX
	MOV	A,M
	STA	FV
	MVI	C,0
FL5:	LDA	FV
	CMP	M
	JNZ	FL6
	STAX	D
	INX	H
	INX	D
	INR	C
	DCR	B
	JNZ	FL5
FL6:	PUSH	H
	PUSH	D
	PUSH	B
	CALL	FEMIT
	POP	B
	POP	D
	POP	H
	MOV	A,B
	ORA	A
	JNZ	FL2
	JMP	FL9
; SHOW C CELLS OF VALUE FV AT COLUMN FX
FEMIT:	LDA	FX
	MOV	E,A
	LDA	FCUR
	CMP	E
	JZ	FE1
	PUSH	B
	INR	E
	LDA	FROW
	ADI	VTOP
	MOV	D,A
	CALL	GOTOXY
	POP	B
FE1:	LDA	FX
	ADD	C
	STA	FCUR
	LDA	FV
	ANI	15
	MOV	E,A
	LDA	FV
	RRC
	RRC
	RRC
	RRC
	ANI	15
	MOV	D,A
; CELLS E0-EF ARE CHARACTERS ON BLACK
	LDA	FV
	ANI	0F0H
	CPI	0E0H
	JNZ	FE0
	MVI	D,0
	LXI	H,GINK
	DAD	D
	MOV	D,M
	LDA	CINK
	CMP	D
	MOV	A,D
	CNZ	SETINK
	LDA	CPAP
	ORA	A
	MVI	A,0
	CNZ	SETPAP
	MVI	D,0
	LXI	H,GCHS
	DAD	D
	DAD	D
	JMP	FE9
; D = TOP COLOUR, E = BOTTOM COLOUR
FE0:	MOV	A,D
	CMP	E
	JNZ	FE2
	LDA	CPAP
	CMP	D
	MOV	A,D
	CNZ	SETPAP
	LXI	H,GSPACE
	JMP	FE9
FE2:	LDA	CPAP
	CMP	E
	JNZ	FE3
	LDA	CINK
	CMP	D
	MOV	A,D
	CNZ	SETINK
	JMP	FE8
FE3:	CMP	D
	JNZ	FE4
	LDA	CINK
	CMP	E
	MOV	A,E
	CNZ	SETINK
	LXI	H,GLOWER
	JMP	FE9
FE4:	LDA	CINK
	CMP	D
	MOV	A,D
	CNZ	SETINK
	MOV	A,E
	CALL	SETPAP
FE8:	LXI	H,GUPPER
FE9:	PUSH	H
	CALL	PUTS
	POP	H
	DCR	C
	RZ
	MOV	A,C
	CPI	3
	JNC	FE10
FE11:	PUSH	H
	CALL	PUTS
	POP	H
	DCR	C
	JNZ	FE11
	RET
; REPEAT THE LAST CHARACTER C TIMES
FE10:	LXI	H,SCSI
	CALL	PUTS
	MOV	A,C
	CALL	PR2
	MVI	A,'b'
	JMP	PUTC
; COLOUR A FOR INK OR PAPER. KEEPS BC DE
SETINK:	STA	CINK
	PUSH	B
	PUSH	D
	MOV	B,A
	LXI	H,SCSI
	CALL	PUTS
	JMP	SE2
SETPAP:	STA	CPAP
	PUSH	B
	PUSH	D
	MOV	B,A
	LXI	H,SCSI
	CALL	PUTS
	MOV	A,B
	CPI	8
	LXI	H,PAPS
	JC	SE3
	MVI	A,'1'
	CALL	PUTC
	JMP	SE3
SE2:	LXI	H,INKS
SE3:	MOV	A,B
	ADD	A
	MOV	E,A
	MVI	D,0
	DAD	D
	MOV	A,M
	CALL	PUTC
	INX	H
	MOV	A,M
	CALL	PUTC
	MVI	A,'m'
	CALL	PUTC
	POP	D
	POP	B
	RET
; ---------------- TEXT ----------------
; PRINT A. KEEPS EVERYTHING BUT A
PUTC:	PUSH	B
	PUSH	D
	PUSH	H
	MOV	C,A
	CALL	VCOV
	POP	H
	POP	D
	POP	B
	RET
PUTCH:	MOV	A,L
	JMP	PUTC
PUTS:	MOV	A,M
	ORA	A
	RZ
	CALL	PUTC
	INX	H
	JMP	PUTS
PR3:	MVI	C,'0'-1
P31:	INR	C
	SUI	100
	JNC	P31
	ADI	100
	PUSH	PSW
	MOV	A,C
	CALL	PUTC
	POP	PSW
PR2:	MVI	C,'0'-1
P21:	INR	C
	SUI	10
	JNC	P21
	ADI	58
	PUSH	PSW
	MOV	A,C
	CALL	PUTC
	POP	PSW
	JMP	PUTC
GOTOXY:	MVI	A,27
	CALL	PUTC
	MVI	A,'['
	CALL	PUTC
	MOV	A,D
	CALL	PR2
	MVI	A,59
	CALL	PUTC
	MOV	A,E
	CALL	PR2
	MVI	A,'H'
	JMP	PUTC
; ROW HL COLUMN DE
AT:	MOV	D,L
	JMP	GOTOXY
INK:	MOV	E,L
	LXI	H,SINK
	JMP	PA1
PAP:	MOV	E,L
	LXI	H,SPAP
PA1:	CALL	PUTS
	MOV	A,E
	CALL	PR3
	MVI	A,'m'
	JMP	PUTC
NUM2:	MOV	A,L
	JMP	PR2
; HL AS FIVE DIGITS
NUM:	LXI	D,TENS
	MVI	B,5
NU1:	PUSH	B
	XCHG
	MOV	C,M
	INX	H
	MOV	B,M
	INX	H
	XCHG
	MVI	A,'0'-1
NU2:	INR	A
	DAD	B
	JC	NU2
	PUSH	PSW
	MOV	A,L
	SUB	C
	MOV	L,A
	MOV	A,H
	SBB	B
	MOV	H,A
	POP	PSW
	CALL	PUTC
	POP	B
	DCR	B
	JNZ	NU1
	RET
TENS:	DW	0-10000,0-1000,0-100,0-10,0-1
; ---------------- KEYS AND THE I/O BOARD ----------------
; 0 = NONE, 1-4 = UP DOWN RIGHT LEFT, ELSE THE CHARACTER IN CAPITALS
KEY:	CALL	VCONST
	LXI	H,0
	ORA	A
	RZ
	CALL	VCONIN
	ANI	7FH
	CPI	27
	JNZ	KY2
	CALL	VCONIN
	ANI	7FH
	CPI	'['
	JZ	KY1
	CPI	'O'
	JNZ	KY2
KY1:	CALL	VCONIN
	ANI	7FH
	SUI	'A'-1
	CPI	5
	JC	KY3
	XRA	A
	JMP	KY3
KY2:	CPI	'a'
	JC	KY3
	ANI	5FH
KY3:	MOV	L,A
	MVI	H,0
	RET
INP:	MVI	A,0FFH
	LXI	H,IDLE
	XRA	M
	MOV	L,A
	MVI	H,0
	RET
OUTP:	MOV	A,L
	DB	0,0
	RET
; ---------------- MICROBEAST CONSOLE ----------------
; TALKS STRAIGHT TO THE SERIAL CHIP, SO THE LED DISPLAY DOES NOT SLOW IT DOWN
; KEYS COME FROM PUTTY OR FROM THE MICROBEAST KEYBOARD
VRST:	JMP	0
VRIN:	JMP	0
VROT:	JMP	0
VCONST:	LDA	VKQ
	ORA	A
	JNZ	VYES
	IN	25H
	ANI	1
	JNZ	VYES
VKST:	LXI	H,VRST
VKEY:	LDA	3
	PUSH	PSW
	MVI	A,1
	STA	3
	CALL	VPCHL
	MOV	C,A
	POP	PSW
	STA	3
	MOV	A,C
	ORA	A
	RET
VPCHL:	PCHL
VYES:	MVI	A,0FFH
	ORA	A
	RET
VCONIN:	LDA	VKQ
	ORA	A
	JNZ	VQ
	IN	25H
	ANI	1
	JZ	VK
	IN	20H
	RET
VK:	CALL	VKST
	JZ	VCONIN
	LXI	H,VRIN
	CALL	VKEY
; ARROW KEYS BECOME ESC [ LETTER, AS PUTTY SENDS THEM. THEY ARE 81H TO 84H IN FIRMWARE 1.8.
; OLDER ONES COUNT FROM 80H, WITH LEFT BEFORE RIGHT, AND HAVE NO TIMER ROUTINE AT FDBB
	CPI	80H
	RC
	CPI	85H
	RNC
	MOV	C,A
	LDA	0FDBBH
	CPI	0C3H
	MOV	A,C
	JZ	VKN
	INR	A
	CPI	83H
	JC	VKN
	XRI	7
VKN:	SUI	40H
	STA	VKL
	MVI	A,2
	STA	VKQ
	MVI	A,27
	RET
VQ:	DCR	A
	STA	VKQ
	LDA	VKL
	RZ
	MVI	A,'['
	RET
VCONO:	IN	25H
	ANI	20H
	JZ	VCONO
	MOV	A,C
	OUT	20H
	RET
; SHOW A LINE OF TEXT ON THE LED DISPLAY ONLY
VLED:	LDA	3
	PUSH	PSW
	MVI	A,42H
	STA	3
VL1:	MOV	A,M
	ORA	A
	JZ	VL2
	INX	H
	PUSH	H
	MOV	C,A
	CALL	VROT
	POP	H
	JMP	VL1
VL2:	POP	PSW
	STA	3
	RET
VKQ:	DB	0
VKL:	DB	0
VLMSG:	DB	13,'         VOID80        ',0
SCSI:	DB	27,'[',0
SINK:	DB	27,'[38;5;',0
SPAP:	DB	27,'[48;5;',0
GSPACE:	DB	' ',0
; STAR, FIRE, FIRE, SPARK, SPARK, EMBER, WHITE HOT, ASH, (SPARE), SIGHTS, SIGHTS, FAR SHIP
GCHS:	DB	'.',0,'*',0,'*',0,',',0,'`',0,'.',0,'+',0,'.',0
	DB	':',0,'-',0,'|',0,'*',0,'.',0,'.',0,'.',0,'.',0
GINK:	DB	14,15,11,15,11,15,14,8,11,10,10,10,14,14,14,14
GUPPER:	DB	0E2H,96H,80H,0
GLOWER:	DB	0E2H,96H,84H,0
INKS:	DB	'30313233343536379091929394959697'
PAPS:	DB	'40414243444546470001020304050607'
IDLE:	DB	0
SEED:	DW	0ACE1H
DVC:	DB	0
SPODD:	DB	0
PN:	DB	0
PTOP:	DB	0
PROWS:	DB	0
EPX:	DW	0
EPY:	DW	0
EX0:	DW	0
EX1:	DW	0
EY0:	DW	0
EY1:	DW	0
ESLO:	DW	0
EXX:	DW	0
ESTP:	DW	0
ECNT:	DB	0
CINK:	DB	0
CPAP:	DB	0
FROW:	DB	0
FCUR:	DB	0
FX:	DB	0
FV:	DB	0

; ---------------- MICROBEAST SPEAKER ----------------
; ONE BIT, ON THE SERIAL CHIP'S SPARE OUTPUT. TIME IS COUNTED IN UNITS OF 100 CLOCKS (12.5 MICROSECONDS)
; SND: PLAY EFFECT NUMBER L. EACH PART IS PERIOD, CHANGE, LENGTH (WORD), NOISE. PERIOD 0 ENDS
SND:	LDA	V_mute
	ORA	A
	RNZ
	DAD	H
	LXI	D,SNDT
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
	XCHG
SN1:	MOV	A,M
	ORA	A
	RZ
	STA	SPER
	INX	H
	MOV	A,M
	STA	SDEL
	INX	H
	MOV	E,M
	INX	H
	MOV	D,M
	INX	H
	MOV	A,M
	STA	SNOI
	INX	H
	PUSH	H
	CALL	PLAY
	POP	H
	JMP	SN1
; BEEP: PERIOD HL, LENGTH DE.  BUZZ: THE SAME WITH NOISE
BUZZ:	MVI	A,1
	JMP	BZ1
BEEP:	XRA	A
BZ1:	STA	SNOI
	LDA	V_mute
	ORA	A
	RNZ
	MOV	A,L
	STA	SPER
	XRA	A
	STA	SDEL
PLAY:	DI
	IN	24H
	STA	SOLD
	ANI	0F7H
	STA	SBAS
	LHLD	SLFS
PY1:	MVI	A,0
SPER	EQU	$-1
	MOV	B,A
PY2:	MVI	C,5
PY3:	DCR	C
	JNZ	PY3
	NOP
	DCR	B
	JNZ	PY2
	LDA	SNOI
	ORA	A
	JZ	PY5
; NOISE: A SHIFT REGISTER PICKS THE NEXT LEVEL
	DAD	H
	JNC	PY4
	MOV	A,L
	XRI	2DH
	MOV	L,A
PY4:	MOV	A,H
	ANI	8
	JMP	PY6
PY5:	LDA	SLEV
	XRI	8
	STA	SLEV
PY6:	MOV	C,A
	LDA	SBAS
	ORA	C
	OUT	24H
; USE UP THE TIME, INCLUDING ABOUT 2 UNITS SPENT HERE
	LDA	SPER
	ADI	2
	MOV	C,A
	MOV	A,E
	SUB	C
	MOV	E,A
	MOV	A,D
	SBI	0
	MOV	D,A
	JC	PY7
	LDA	SDEL
	MOV	C,A
	LDA	SPER
	ADD	C
	STA	SPER
	CPI	4
	JNC	PY1
PY7:	SHLD	SLFS
	LDA	SOLD
	OUT	24H
	EI
	RET
SDEL:	DB	0
SNOI:	DB	0
SLEV:	DB	0
SOLD:	DB	0
SBAS:	DB	0
SLFS:	DW	0ACE1H
; RUMB: L = CHARACTERS PER CHANGE OF THE SPEAKER, 0 STOPS. USES THE TIME SPENT WAITING FOR THE SERIAL CHIP
RUMB:	LDA	V_mute
	ORA	A
	JNZ	CAPX
	MOV	A,L
	STA	RNUM
	ORA	A
	JZ	CAPX
	MVI	A,1
	STA	RCNT
	LXI	H,RUMC
	SHLD	VCOV+1
	RET
RUMC:	LXI	H,RCNT
	DCR	M
	JNZ	VCONO
	LDA	RNUM
	MOV	M,A
	LHLD	SLFS
	DAD	H
	JNC	RU1
	MOV	A,L
	XRI	2DH
	MOV	L,A
RU1:	SHLD	SLFS
	IN	24H
	ANI	0F7H
	MOV	B,A
	MOV	A,H
	ANI	8
	ORA	B
	OUT	24H
	JMP	VCONO
RNUM:	DB	0
RCNT:	DB	0
; ---------------- LED DISPLAY ----------------
; CAP: TEXT PRINTED FROM NOW ON GOES TO THE LED PICTURE AT COLUMN L. CAPX: BACK TO THE SCREEN
CAP:	MOV	A,L
	STA	LCOL
	LXI	H,LEDCH
	SHLD	VCOV+1
	RET
CAPX:	LXI	H,VCONO
	SHLD	VCOV+1
	RET
MBF:	MVI	B,48
MB1:	MOV	M,C
	INX	H
	DCR	B
	JNZ	MB1
	RET
VCOV:	JMP	VCONO
LEDCH:	MOV	A,C
	CPI	60H
	JC	LC1
	SUI	20H
LC1:	SUI	20H
	RC
	MOV	L,A
	MVI	H,0
	DAD	H
	LXI	D,LFONT
	DAD	D
	MOV	E,M
	INX	H
	MOV	D,M
; PUT PATTERN DE IN THE NEXT COLUMN
LPUT:	LDA	LCOL
	CPI	24
	RNC
	MOV	L,A
	INR	A
	STA	LCOL
	MVI	H,0
	DAD	H
	LXI	B,LNEW
	DAD	B
	MOV	M,E
	INX	H
	MOV	M,D
	RET
; BAR OF DE CHARACTERS, HL HALF CHARACTERS LIT
LBAR:	MOV	H,E
LB1:	LXI	D,8
	MOV	A,L
	ORA	A
	JZ	LB3
	LXI	D,2170H
	DCR	L
	JZ	LB3
	LXI	D,3FFFH
	DCR	L
LB3:	PUSH	H
	CALL	LPUT
	POP	H
	DCR	H
	JNZ	LB1
	RET
; SEND THE CHARACTERS THAT CHANGED
LEDGO:	LDA	2
	CPI	0EAH
	RNZ
	LXI	H,LNEW
	LXI	D,LOLD
	MVI	B,0
LG1:	LDAX	D
	CMP	M
	JNZ	LG2
	INX	D
	INX	H
	LDAX	D
	CMP	M
	DCX	D
	DCX	H
	JZ	LG3
LG2:	PUSH	B
	PUSH	D
	PUSH	H
	MOV	A,M
	STAX	D
	MOV	C,A
	INX	H
	INX	D
	MOV	A,M
	STAX	D
	MOV	H,A
	MOV	L,C
	MOV	A,B
	CALL	0FDD6H
	POP	H
	POP	D
	POP	B
LG3:	INX	H
	INX	H
	INX	D
	INX	D
	INR	B
	MOV	A,B
	CPI	24
	JNZ	LG1
	RET
LCOL:	DB	0
SLED:	DB	13,'************************',13,'                        ',13,0
SNDT:
	DW	SD0
	DW	SD1
	DW	SD2
	DW	SD3
	DW	SD4
	DW	SD5
	DW	SD6
	DW	SD7
	DW	SD8
	DW	SD9
	DW	SD10
	DW	SD11
	DW	SD12
	DW	SD13
	DW	SD14
SD0:
	DB	0
SD1:
	DB	10,1,138,2,0
	DB	0
SD2:
	DB	10,2,164,1,0
	DB	5,1,74,1,1
	DB	0
SD3:
	DB	150,0,132,3,1
	DB	0
SD4:
	DB	46,255,132,3,0
	DB	0
SD5:
	DB	20,5,20,5,1
	DB	0
SD6:
	DB	8,1,188,2,1
	DB	60,255,20,5,0
	DB	0
SD7:
	DB	30,0,188,2,0
	DB	44,0,32,3,0
	DB	0
SD8:
	DB	26,0,164,1,0
	DB	0
SD9:
	DB	36,0,240,10,0
	DB	28,0,240,10,0
	DB	24,0,240,10,0
	DB	17,0,224,21,0
	DB	0
SD10:
	DB	49,0,32,28,0
	DB	49,0,192,18,0
	DB	49,0,192,18,0
	DB	36,0,128,37,0
	DB	38,0,32,28,0
	DB	36,0,32,28,0
	DB	28,0,0,75,0
	DB	0
SD11:
	DB	20,1,128,62,0
	DB	200,0,112,23,1
	DB	0
SD12:
	DB	28,0,64,6,0
	DB	21,0,240,10,0
	DB	0
SD13:
	DB	21,0,64,6,0
	DB	28,0,240,10,0
	DB	0
SD14:
	DB	16,3,108,7,1
	DB	0
LFONT:
	DW	0,18688,514,4814,4845,11748,2905,512
	DW	3072,8448,16320,4800,8192,192,16384,9216
	DW	9279,1030,219,143,230,2153,253,5121
	DW	255,239,64,8704,3136,200,8576,20611
	DW	699,247,4751,57,4623,121,113,189
	DW	246,4617,30,3184,56,1334,2358,63
	DW	243,2111,2291,237,4609,62,9264,10294
	DW	11520,238,9225,57,2304,15,10240,8

A_MX:
	DB	52,26,230,204,230,26,96,48,208,160,208,48
	DB	96,48,208,160,208,48,52,26,230,204,230,26
	DB	0,58,198,0,0,0,37,209,7,58,163,88
	DB	239,218,90,186,29,8,0,66,190,84,172,0
	DB	26,230,30,226,0
A_MY:
	DB	0,45,45,0,211,211,0,83,83,0,173,173
	DB	0,83,83,0,173,173,0,45,45,0,211,211
	DB	0,0,0,26,230,0,0,43,176,76,240,200
	DB	65,182,33,29,194,27,4,250,250,2,2,30
	DB	22,22,236,236,232
A_MZ:
	DB	78,78,78,78,78,78,30,30,30,30,30,30
	DB	226,226,226,226,226,226,178,178,178,178,178,178
	DB	84,212,212,216,216,198,84,73,58,44,24,9
	DB	250,235,212,202,178,191,112,236,236,192,192,230
	DB	184,184,184,184,10
A_FX:
	DB	0,86,86,0,170,170,0,110,110,0,146,146
	DB	0,86,86,0,170,170,0,0,52,52,204,204
	DB	25,25,231,231,226,14,71,107,195,224,152,184
	DB	182,29,10,121,17,155,101,9,249,186,29,239
	DB	109,45,147,211,48,208,48,36,208,220,41,18
	DB	215,238,0,0,0
A_FY:
	DB	0,50,206,100,50,206,156,64,192,127,64,192
	DB	129,50,206,100,50,206,156,0,113,143,113,143
	DB	71,185,71,185,228,56,200,6,217,121,72,104
	DB	159,133,130,18,115,206,215,108,105,205,25,14
	DB	39,142,39,142,115,115,138,135,138,135,120,2
	DB	120,2,125,0,129
A_FZ:
	DB	127,79,79,79,79,79,79,0,0,0,0,0
	DB	0,177,177,177,177,177,177,129,24,24,24,24
	DB	154,154,154,154,120,113,90,68,104,22,11,2
	DB	35,244,241,35,206,197,191,190,185,163,135,131
	DB	52,31,52,31,22,22,254,7,254,7,2,130
	DB	2,130,234,129,250
A_FD:
	DB	78,84,84,84,84,84,84,83,83,83,83,83
	DB	83,84,84,84,84,84,84,78,16,16,16,16
	DB	47,47,47,47,71,79,80,76,69,65,69,63
	DB	73,74,73,78,59,69,83,57,58,66,69,66
	DB	47,24,47,24,23,23,31,24,31,24,28,75
	DB	28,75,34,72,23
A_FI:
	DW	0,6,10,14,18,22,26,30,34,38,42,46
	DW	50,54,58,62,66,70,74,78,84,87,90,93
	DW	96,99,102,105,108,111,114,117,120,123,126,129
	DW	132,135,138,141,144,147,150,153,156,159,162,165
	DW	168,171,174,177,180,183,186,189,192,195,198,201
	DW	204,207,210,213,217
A_FK:
	DB	6,4,4,4,4,4,4,4,4,4,4,4
	DB	4,4,4,4,4,4,4,6,3,3,3,3
	DB	3,3,3,3,3,3,3,3,3,3,3,3
	DB	3,3,3,3,3,3,3,3,3,3,3,3
	DB	3,3,3,3,3,3,3,3,3,3,3,3
	DB	3,3,3,4,3
A_FC:
	DB	255,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,187
	DB	0,187,0,187,0
A_FL:
	DB	4,5,0,1,2,3,7,1,0,6,6,0
	DB	5,11,8,2,1,7,9,3,2,8,10,4
	DB	3,9,11,5,4,10,7,6,12,13,17,12
	DB	6,11,8,7,13,14,9,8,14,15,10,9
	DB	15,16,11,10,16,17,13,12,18,19,23,18
	DB	12,17,14,13,19,20,15,14,20,21,16,15
	DB	21,22,17,16,22,23,20,19,18,23,22,21
	DB	3,0,1,1,0,4,2,0,3,4,0,2
	DB	3,1,5,5,1,4,5,2,3,4,2,5
	DB	2,0,1,1,0,3,5,0,2,3,0,5
	DB	2,1,4,6,1,3,4,1,9,9,1,6
	DB	7,2,4,5,2,10,10,2,7,8,3,5
	DB	6,3,8,7,4,9,8,5,10,11,6,8
	DB	9,6,11,10,7,9,11,8,10,10,9,11
	DB	3,0,1,1,0,10,2,0,4,10,0,2
	DB	5,0,3,4,0,5,3,1,8,8,1,10
	DB	9,2,4,10,2,9,5,3,6,6,3,8
	DB	7,4,5,9,4,7,7,5,6,9,7,6
	DB	8,9,8,10
A_VS:
	DW	0,24,30,42
A_VN:
	DW	24,6,12,11
A_FS:
	DW	0,20,28,48
A_FN:
	DW	20,8,20,17
A_LV:
	DB	17,17,17,17,17,18,34,34,35,51,51,52
	DB	68,69,85,85
A_SCL:
	DW	2,1,1,0
A_RAMP:
	DW	85,0,85,0
A_FAR:
	DW	14000,5200,5200,9000
A_BC:
	DB	51,196,250,51
A_RECZ:
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,0,0,0,0
	DB	0,0,0,0,0,0,0,0,126,125,124,123
	DB	122,121,120,119,118,117,116,116,115,114,113,112
	DB	112,111,110,109,108,108,107,106,106,105,104,104
	DB	103,102,102,101,100,100,99,98,98,97,97,96
	DB	96,95,94,94,93,93,92,92,91,91,90,90
	DB	89,89,88,88,87,87,86,86,85,85,84,84
	DB	84,83,83,82,82,81,81,81,80,80,79,79
	DB	79,78,78,77,77,77,76,76,76,75,75,75
	DB	74,74,73,73,73,72,72,72,72,71,71,71
	DB	70,70,70,69,69,69,68,68,68,68,67,67
	DB	67,66,66,66,66,65,65,65,65,64,64,64
	DB	64,63,63,63
A_HW:
	DW	3,5,6,7,8,9,9,9,9,9,9,9
	DW	9,9,8,7,6,5,3
A_HT:
	DW	4,6,7,9,10,11,11,11,11,11,11,11
	DW	11,11,10,9,7,6,4
A_BURN:
	DB	6,6,6,1,1,1,1,2,2,2,3,2
	DB	4,3,4,5,4,7,7,7
A_SCANL:
	DB	128,192,96,48,24,12,6,3,1,3,6,12
	DB	24,48,96,192
A_ROK:
	DB	17,17,17,17,22,22,102,98,98,34,34,39
	DB	39,119,115,131
A_TALE:
	DW	3,5,4,6,8,99,11,99
A_CHASE:
	DB	24,36,66,129
A_ABC:
	DB	65,66,67,68,69,70,71,72,74,75,76,77
	DB	78,80,81,82,83,84,85,86,87,88,89,90
	DB	50,51,52,53,54,55,56,57
A_GUN:
	DW	3,5,9
A_SPX:
	DW	8,20,16,32,38,30,50,52,46,64,62,68
A_SPY:
	DW	9,5,15,10,4,17,12,6,18,9,16,3
A_ECO:
	DW	0,0,1,3,2,1,3,2,0,2,1,0
A_DNG:
	DW	1,2,3,2,3,4,3,6,5,5,8,7
A_BASEP:
	DW	14,28,20,44,70,90,130,180
A_ADJ:
	DW	65529,5,4,7,65524,14,4,8,8,65527,8,3
	DW	6,65522,65532,10,20,16,65514,65530,18,24,4,65510
	DW	36,26,10,65496,30,65490,10,28
SQT:
	DW	0,0,1,2,4,6,9,12,16,20,25,30
	DW	36,42,49,56,64,72,81,90,100,110,121,132
	DW	144,156,169,182,196,210,225,240,256,272,289,306
	DW	324,342,361,380,400,420,441,462,484,506,529,552
	DW	576,600,625,650,676,702,729,756,784,812,841,870
	DW	900,930,961,992,1024,1056,1089,1122,1156,1190,1225,1260
	DW	1296,1332,1369,1406,1444,1482,1521,1560,1600,1640,1681,1722
	DW	1764,1806,1849,1892,1936,1980,2025,2070,2116,2162,2209,2256
	DW	2304,2352,2401,2450,2500,2550,2601,2652,2704,2756,2809,2862
	DW	2916,2970,3025,3080,3136,3192,3249,3306,3364,3422,3481,3540
	DW	3600,3660,3721,3782,3844,3906,3969,4032,4096,4160,4225,4290
	DW	4356,4422,4489,4556,4624,4692,4761,4830,4900,4970,5041,5112
	DW	5184,5256,5329,5402,5476,5550,5625,5700,5776,5852,5929,6006
	DW	6084,6162,6241,6320,6400,6480,6561,6642,6724,6806,6889,6972
	DW	7056,7140,7225,7310,7396,7482,7569,7656,7744,7832,7921,8010
	DW	8100,8190,8281,8372,8464,8556,8649,8742,8836,8930,9025,9120
	DW	9216,9312,9409,9506,9604,9702,9801,9900,10000,10100,10201,10302
	DW	10404,10506,10609,10712,10816,10920,11025,11130,11236,11342,11449,11556
	DW	11664,11772,11881,11990,12100,12210,12321,12432,12544,12656,12769,12882
	DW	12996,13110,13225,13340,13456,13572,13689,13806,13924,14042,14161,14280
	DW	14400,14520,14641,14762,14884,15006,15129,15252,15376,15500,15625,15750
	DW	15876,16002,16129,16256,16384,16512,16641,16770,16900,17030,17161,17292
	DW	17424,17556,17689,17822,17956,18090,18225,18360,18496,18632,18769,18906
	DW	19044,19182,19321,19460,19600,19740,19881,20022,20164,20306,20449,20592
	DW	20736,20880,21025,21170,21316,21462,21609,21756,21904,22052,22201,22350
ROWA:
	DW	VB+0
	DW	VB+80
	DW	VB+160
	DW	VB+240
	DW	VB+320
	DW	VB+400
	DW	VB+480
	DW	VB+560
	DW	VB+640
	DW	VB+720
	DW	VB+800
	DW	VB+880
	DW	VB+960
	DW	VB+1040
	DW	VB+1120
	DW	VB+1200
	DW	VB+1280
T0:
	DB	32,32,32,80,73,82,65,84,69,32,68,69,83,84,82,79
	DB	89,69,68,33,32,32,32,32,0
T1:
	DB	32,32,32,32,65,83,84,69,82,79,73,68,32,67,76,69
	DB	65,82,69,68,32,32,32,32,0
T2:
	DB	32,32,72,89,80,69,82,68,82,73,86,69,32,67,72,65
	DB	82,71,73,78,71,32,32,32,0
T3:
	DB	32,32,42,32,76,65,83,69,82,32,79,86,69,82,72,69
	DB	65,84,69,68,32,42,32,32,0
T4:
	DB	32,32,32,32,32,32,32,42,32,80,65,85,83,69,68,32
	DB	42,32,32,32,32,32,32,32,0
T5:
	DB	32,32,83,72,73,69,76,68,83,32,68,79,87,78,33,32
	DB	69,86,65,68,69,33,32,32,0
T6:
	DB	32,32,32,83,76,79,87,32,68,79,87,78,32,84,79,32
	DB	68,79,67,75,32,32,32,32,0
T7:
	DB	32,32,32,32,76,73,78,69,32,85,80,32,84,72,69,32
	DB	66,65,89,32,32,32,32,32,0
T8:
	DB	32,32,32,32,32,32,79,85,84,32,79,70,32,82,65,78
	DB	71,69,32,32,32,32,32,32,0
T9:
	DB	32,32,32,32,32,77,73,83,83,73,76,69,32,65,87,65
	DB	89,33,32,32,32,32,32,32,0
T10:
	DB	32,32,32,32,32,32,32,78,79,32,84,65,82,71,69,84
	DB	32,32,32,32,32,32,32,32,0
T11:
	DB	32,65,66,65,78,68,79,78,32,83,72,73,80,63,32,32
	DB	89,32,61,32,89,69,83,32,0
T12:
	DB	32,32,32,32,32,83,72,73,80,83,32,78,69,65,82,66
	DB	89,32,32,32,32,32,32,32,0
T13:
	DB	32,32,67,79,77,80,85,84,69,82,32,78,79,84,32,82
	DB	69,65,68,89,32,32,32,32,0
T14:
	DB	32,32,66,79,85,78,84,89,33,32,78,79,87,32,71,79
	DB	32,68,79,67,75,32,32,32,0
T15:
	DB	32,42,32,84,72,69,32,82,69,68,32,83,72,82,73,75
	DB	69,32,72,69,82,69,32,42,0
T16:
	DB	32,32,32,82,69,68,32,83,72,82,73,75,69,32,78,79
	DB	32,77,79,82,69,32,32,32,0
T17:
	DB	32,32,32,32,32,32,32,83,79,85,78,68,32,79,70,70
	DB	32,32,32,32,32,32,32,32,0
T18:
	DB	32,32,32,32,32,32,32,83,79,85,78,68,32,79,78,32
	DB	32,32,32,32,32,32,32,32,0
T19:
	DB	32,32,32,83,72,73,80,32,76,79,83,84,32,32,75,73
	DB	76,76,83,32,0
T20:
	DB	32,32,0
T21:
	DB	86,79,73,68,32,56,48,32,32,45,32,32,80,82,69,83
	DB	83,32,83,80,65,67,69,32,0
T22:
	DB	32,0
T23:
	DB	83,0
T24:
	DB	32,69,0
T25:
	DB	32,76,0
T26:
	DB	32,75,0
T27:
	DB	32,77,0
T28:
	DB	32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32
	DB	32,32,32,32,32,32,32,32,32,32,32,32,32,32,0
T29:
	DB	32,32,32,80,73,82,65,84,69,32,68,69,83,84,82,79
	DB	89,69,68,33,32,66,79,85,78,84,89,32,32,32,0
T30:
	DB	32,32,32,32,32,32,32,65,83,84,69,82,79,73,68,32
	DB	67,76,69,65,82,69,68,32,32,32,32,32,32,32,0
T31:
	DB	32,32,32,72,89,80,69,82,68,82,73,86,69,32,67,72
	DB	65,82,71,73,78,71,46,46,46,32,32,32,32,32,0
T32:
	DB	32,32,32,32,32,32,32,76,65,83,69,82,32,79,86,69
	DB	82,72,69,65,84,69,68,32,32,32,32,32,32,32,0
T33:
	DB	32,42,32,80,65,85,83,69,68,32,45,32,80,82,69,83
	DB	83,32,65,78,89,32,75,69,89,32,42,32,32,32,0
T34:
	DB	32,32,32,32,32,83,72,73,69,76,68,83,32,68,79,87
	DB	78,33,32,69,86,65,68,69,33,32,32,32,32,32,0
T35:
	DB	32,32,32,32,83,76,79,87,32,68,79,87,78,32,84,79
	DB	32,68,79,67,75,32,32,40,32,45,32,41,32,32,0
T36:
	DB	32,32,76,73,78,69,32,85,80,32,87,73,84,72,32,84
	DB	72,69,32,89,69,76,76,79,87,32,66,65,89,32,0
T37:
	DB	32,32,32,32,79,85,84,32,79,70,32,82,65,78,71,69
	DB	32,45,32,71,32,67,72,65,82,84,32,32,32,32,0
T38:
	DB	32,32,32,32,32,32,32,32,77,73,83,83,73,76,69,32
	DB	65,87,65,89,33,32,32,32,32,32,32,32,32,32,0
T39:
	DB	32,32,32,78,79,32,84,65,82,71,69,84,32,70,79,82
	DB	32,65,32,77,73,83,83,73,76,69,32,32,32,32,0
T40:
	DB	32,65,66,65,78,68,79,78,32,83,72,73,80,63,32,32
	DB	89,32,61,32,89,69,83,32,32,32,32,32,32,32,0
T41:
	DB	32,32,32,67,65,78,78,79,84,32,83,75,73,80,58,32
	DB	83,72,73,80,83,32,78,69,65,82,66,89,32,32,0
T42:
	DB	32,32,32,68,79,67,75,73,78,71,32,67,79,77,80,85
	DB	84,69,82,32,78,79,84,32,82,69,65,68,89,32,0
T43:
	DB	32,32,66,79,85,78,84,89,32,69,65,82,78,69,68,33
	DB	32,78,79,87,32,71,79,32,68,79,67,75,32,32,0
T44:
	DB	32,32,42,32,84,72,69,32,82,69,68,32,83,72,82,73
	DB	75,69,32,73,83,32,72,69,82,69,32,42,32,32,0
T45:
	DB	32,32,84,72,69,32,82,69,68,32,83,72,82,73,75,69
	DB	32,73,83,32,78,79,32,77,79,82,69,33,32,32,0
T46:
	DB	32,32,32,32,32,32,32,32,32,32,83,79,85,78,68,32
	DB	79,70,70,32,32,32,32,32,32,32,32,32,32,32,0
T47:
	DB	32,32,32,32,32,32,32,32,32,32,83,79,85,78,68,32
	DB	79,78,32,32,32,32,32,32,32,32,32,32,32,32,0
T48:
	DB	27,93,80,48,51,56,48,48,48,48,0
T49:
	DB	27,93,80,48,48,48,48,48,48,48,0
T50:
	DB	27,91,75,0
T51:
	DB	32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32
	DB	32,32,32,32,32,32,32,32,32,0
T52:
	DB	83,72,73,69,76,68,0
T53:
	DB	69,78,69,82,71,89,0
T54:
	DB	76,65,83,69,82,0
T55:
	DB	83,80,69,69,68,0
T56:
	DB	67,82,69,68,73,84,83,0
T57:
	DB	70,85,69,76,0
T58:
	DB	77,73,83,83,73,76,69,83,0
T59:
	DB	72,69,76,77,0
T60:
	DB	83,80,65,67,69,32,70,73,82,69,32,32,77,32,77,73
	DB	83,83,73,76,69,0
T61:
	DB	72,32,74,85,77,80,32,71,32,67,72,65,82,84,32,70
	DB	32,70,65,83,84,0
T62:
	DB	27,93,80,48,48,48,48,48,48,48,27,93,80,54,51,48
	DB	51,52,51,99,27,93,80,55,53,97,54,48,54,99,27,93
	DB	80,56,56,99,57,52,97,48,27,93,80,57,98,56,99,48
	DB	99,99,27,93,80,65,101,56,102,48,102,102,27,93,80,66
	DB	102,102,51,48,50,48,27,93,80,67,49,54,50,56,53,99
	DB	27,93,80,68,51,99,55,56,99,56,27,93,80,69,102,102
	DB	102,102,102,102,27,93,80,70,102,102,100,48,52,48,0
T63:
	DB	27,93,80,49,52,48,49,52,48,56,27,93,80,50,55,56
	DB	50,52,49,48,27,93,80,51,98,48,51,99,49,56,27,93
	DB	80,52,101,48,54,56,50,56,27,93,80,53,102,102,97,56
	DB	54,48,0
T64:
	DB	27,93,80,49,49,48,51,56,52,56,27,93,80,50,49,56
	DB	53,97,55,48,27,93,80,51,50,52,56,52,97,48,27,93
	DB	80,52,52,99,98,52,100,52,27,93,80,53,97,56,101,99
	DB	102,102,0
T65:
	DB	27,91,48,109,27,91,50,74,27,91,63,50,53,108,0
T66:
	DB	86,32,79,32,73,32,68,32,32,32,56,32,48,0
T67:
	DB	84,82,65,68,69,32,32,42,32,32,70,73,71,72,84,32
	DB	32,42,32,32,69,88,80,76,79,82,69,32,32,42,32,32
	DB	83,85,82,86,73,86,69,0
T68:
	DB	83,79,76,73,68,32,51,68,44,32,76,73,86,69,32,79
	DB	78,32,65,32,90,56,48,44,32,68,79,87,78,32,65,32
	DB	87,73,82,69,0
T69:
	DB	83,80,65,67,69,32,78,69,87,32,71,65,77,69,32,32
	DB	32,67,32,83,65,86,69,32,67,79,68,69,32,32,32,81
	DB	32,81,85,73,84,0
T70:
	DB	27,93,80,67,49,54,50,56,53,99,27,93,80,68,51,99
	DB	55,56,99,56,0
T71:
	DB	27,93,80,67,52,99,50,52,49,48,27,93,80,68,99,56
	DB	55,56,51,56,0
T72:
	DB	27,93,80,67,49,52,52,52,50,48,27,93,80,68,53,48
	DB	97,56,53,56,0
T73:
	DB	27,93,80,67,51,99,49,99,53,52,27,93,80,68,97,56
	DB	54,56,99,56,0
T74:
	DB	32,32,89,79,85,82,32,83,72,73,80,32,73,83,32,76
	DB	79,83,84,32,45,32,83,80,65,67,69,32,32,32,0
T75:
	DB	65,82,68,69,78,32,32,32,0
T76:
	DB	84,65,76,76,79,87,32,32,0
T77:
	DB	66,82,65,67,75,32,32,32,0
T78:
	DB	77,73,82,82,65,32,32,32,0
T79:
	DB	75,69,83,84,79,78,32,32,0
T80:
	DB	72,65,76,68,69,82,32,32,0
T81:
	DB	81,85,73,76,76,32,32,32,0
T82:
	DB	86,69,83,75,32,32,32,32,0
T83:
	DB	83,65,66,76,69,32,32,32,0
T84:
	DB	78,79,86,73,75,32,32,32,0
T85:
	DB	68,82,69,88,69,76,32,32,0
T86:
	DB	76,65,83,84,32,76,65,77,80,0
T87:
	DB	70,65,82,77,73,78,71,32,32,32,0
T88:
	DB	77,73,78,73,78,71,32,32,32,32,0
T89:
	DB	73,78,68,85,83,84,82,89,32,32,0
T90:
	DB	72,73,71,72,32,84,69,67,72,32,0
T91:
	DB	71,114,101,101,110,32,102,105,101,108,100,115,32,97,110,100
	DB	32,104,111,110,101,115,116,32,112,114,105,99,101,115,46,0
T92:
	DB	73,116,32,115,109,101,108,108,115,32,111,102,32,115,104,101
	DB	101,112,44,32,101,118,101,110,32,105,110,32,111,114,98,105
	DB	116,46,0
T93:
	DB	65,32,119,111,114,108,100,32,98,101,105,110,103,32,115,111
	DB	108,100,32,98,121,32,116,104,101,32,98,117,99,107,101,116
	DB	46,0
T94:
	DB	71,108,97,115,115,32,99,105,116,105,101,115,46,32,69,118
	DB	101,114,121,111,110,101,32,105,115,32,112,111,108,105,116,101
	DB	46,0
T95:
	DB	84,104,101,32,102,111,117,110,100,114,105,101,115,32,110,101
	DB	118,101,114,32,103,111,32,113,117,105,101,116,46,0
T96:
	DB	79,108,100,32,109,105,110,101,115,44,32,111,108,100,101,114
	DB	32,103,114,117,100,103,101,115,46,0
T97:
	DB	84,104,101,121,32,119,114,105,116,101,32,112,111,101,109,115
	DB	32,97,98,111,117,116,32,99,111,109,112,105,108,101,114,115
	DB	46,0
T98:
	DB	76,111,99,107,32,121,111,117,114,32,104,111,108,100,46,32
	DB	67,111,117,110,116,32,121,111,117,114,32,102,105,110,103,101
	DB	114,115,46,0
T99:
	DB	78,111,32,115,117,110,32,116,111,32,115,112,101,97,107,32
	DB	111,102,46,32,71,111,111,100,32,119,104,105,115,107,121,46
	DB	0
T100:
	DB	83,104,105,112,115,32,97,114,101,32,98,117,105,108,116,32
	DB	104,101,114,101,44,32,97,110,100,32,115,116,111,108,101,110
	DB	46,0
T101:
	DB	80,105,114,97,116,101,115,32,99,111,109,101,32,104,101,114
	DB	101,32,116,111,32,114,101,116,105,114,101,46,0
T102:
	DB	84,104,101,32,101,110,100,32,111,102,32,116,104,101,32,99
	DB	104,97,114,116,46,32,87,101,108,99,111,109,101,46,0
T103:
	DB	82,79,79,75,73,69,32,0
T104:
	DB	83,67,79,85,84,32,32,0
T105:
	DB	80,73,76,79,84,32,32,0
T106:
	DB	72,85,78,84,69,82,32,0
T107:
	DB	65,67,69,32,32,32,32,0
T108:
	DB	76,69,71,69,78,68,32,0
T109:
	DB	67,82,69,68,73,84,83,32,0
T110:
	DB	32,32,32,72,79,76,68,32,0
T111:
	DB	32,32,32,70,85,69,76,32,0
T112:
	DB	47,51,48,0
T113:
	DB	67,82,32,0
T114:
	DB	32,70,85,69,76,32,0
T115:
	DB	32,72,79,76,68,32,0
T116:
	DB	71,82,65,73,78,32,32,32,32,0
T117:
	DB	87,72,73,83,75,89,32,32,32,0
T118:
	DB	79,82,69,32,32,32,32,32,32,0
T119:
	DB	77,69,84,65,76,83,32,32,32,0
T120:
	DB	77,65,67,72,73,78,69,83,32,0
T121:
	DB	77,69,68,73,67,73,78,69,32,0
T122:
	DB	67,79,77,80,85,84,69,82,83,0
T123:
	DB	71,69,77,83,32,32,32,32,32,0
T124:
	DB	32,32,32,0
T125:
	DB	32,32,32,32,32,0
T126:
	DB	84,82,65,68,69,32,65,84,32,0
T127:
	DB	32,71,79,79,68,83,32,32,32,32,32,32,80,82,73,67
	DB	69,32,32,32,72,69,82,69,32,32,32,65,66,79,65,82
	DB	68,0
T128:
	DB	85,80,32,68,79,87,78,32,67,72,79,79,83,69,32,32
	DB	32,82,73,71,72,84,32,66,85,89,32,32,32,76,69,70
	DB	84,32,83,69,76,76,0
T129:
	DB	83,80,65,67,69,32,87,72,69,78,32,68,79,78,69,0
T130:
	DB	70,85,69,76,44,32,79,78,69,32,85,78,73,84,32,32
	DB	32,32,32,32,0
T131:
	DB	72,79,77,73,78,71,32,77,73,83,83,73,76,69,32,32
	DB	32,32,32,32,0
T132:
	DB	66,73,71,71,69,82,32,72,79,76,68,32,40,52,48,41
	DB	32,32,32,32,0
T133:
	DB	83,84,82,79,78,71,69,82,32,76,65,83,69,82,32,32
	DB	32,32,32,32,0
T134:
	DB	76,65,83,69,82,32,67,79,79,76,73,78,71,32,32,32
	DB	32,32,32,32,0
T135:
	DB	83,72,73,69,76,68,32,66,79,79,83,84,69,82,32,32
	DB	32,32,32,32,0
T136:
	DB	68,79,67,75,73,78,71,32,67,79,77,80,85,84,69,82
	DB	32,40,67,41,0
T137:
	DB	70,85,76,76,32,0
T138:
	DB	83,72,73,80,89,65,82,68,32,65,84,32,0
T139:
	DB	32,70,73,84,84,73,78,71,32,32,32,32,32,32,32,32
	DB	32,32,32,32,32,32,32,80,82,73,67,69,0
T140:
	DB	85,80,32,68,79,87,78,32,67,72,79,79,83,69,32,32
	DB	32,82,73,71,72,84,32,66,85,89,0
T141:
	DB	32,68,65,78,71,69,82,32,0
T142:
	DB	32,32,70,85,69,76,32,78,69,69,68,69,68,32,0
T143:
	DB	32,79,70,32,0
T144:
	DB	32,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32
	DB	32,32,32,32,32,32,32,32,0
T145:
	DB	78,69,69,68,83,32,0
T146:
	DB	83,84,65,82,32,67,72,65,82,84,32,32,32,32,64,32
	DB	89,79,85,32,65,82,69,32,72,69,82,69,32,32,32,32
	DB	71,82,69,69,78,32,73,78,32,82,65,78,71,69,0
T147:
	DB	65,82,82,79,87,83,32,67,72,79,79,83,69,32,32,32
	DB	83,80,65,67,69,32,83,69,84,83,32,84,72,69,32,67
	DB	79,85,82,83,69,44,32,84,72,69,78,32,80,82,69,83
	DB	83,32,72,32,73,78,32,70,76,73,71,72,84,0
T148:
	DB	68,79,67,75,69,68,32,65,84,32,0
T149:
	DB	49,32,32,84,82,65,68,69,32,71,79,79,68,83,0
T150:
	DB	50,32,32,83,72,73,80,89,65,82,68,0
T151:
	DB	51,32,32,83,84,65,82,32,67,72,65,82,84,0
T152:
	DB	52,32,32,74,79,66,83,32,65,78,68,32,78,69,87,83
	DB	0
T153:
	DB	32,32,33,0
T154:
	DB	53,32,32,83,65,86,69,32,67,79,68,69,0
T155:
	DB	54,32,32,70,76,89,73,78,71,32,76,69,83,83,79,78
	DB	0
T156:
	DB	83,80,65,67,69,32,32,76,65,85,78,67,72,0
T157:
	DB	82,65,84,73,78,71,32,0
T158:
	DB	32,75,73,76,76,83,32,0
T159:
	DB	67,79,85,82,83,69,32,0
T160:
	DB	78,79,78,69,32,83,69,84,0
T161:
	DB	70,76,89,73,78,71,32,76,69,83,83,79,78,0
T162:
	DB	65,82,82,79,87,83,32,79,82,32,87,65,83,68,32,32
	DB	32,82,79,76,76,44,32,68,73,86,69,32,65,78,68,32
	DB	67,76,73,77,66,0
T163:
	DB	90,32,65,78,68,32,88,32,32,32,32,32,32,32,32,32
	DB	32,82,85,68,68,69,82,44,32,70,79,82,32,70,73,78
	DB	69,32,65,73,77,73,78,71,0
T164:
	DB	43,32,65,78,68,32,45,32,32,32,32,32,32,32,32,32
	DB	32,83,80,69,69,68,0
T165:
	DB	83,80,65,67,69,32,32,32,32,32,32,32,32,32,32,32
	DB	32,70,73,82,69,32,76,65,83,69,82,83,44,32,87,65
	DB	84,67,72,32,84,72,69,32,72,69,65,84,0
T166:
	DB	77,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32
	DB	32,72,79,77,73,78,71,32,77,73,83,83,73,76,69,0
T167:
	DB	71,32,84,72,69,78,32,72,32,32,32,32,32,32,32,32
	DB	32,67,72,79,79,83,69,32,65,32,83,84,65,82,44,32
	DB	84,72,69,78,32,74,85,77,80,32,84,79,32,73,84,0
T168:
	DB	70,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32
	DB	32,70,65,83,84,32,70,79,82,87,65,82,68,32,87,72
	DB	69,78,32,78,79,66,79,68,89,32,73,83,32,78,69,65
	DB	82,0
T169:
	DB	67,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32
	DB	32,68,79,67,75,73,78,71,32,67,79,77,80,85,84,69
	DB	82,44,32,73,70,32,89,79,85,32,72,65,86,69,32,79
	DB	78,69,0
T170:
	DB	80,32,65,78,68,32,81,32,32,32,32,32,32,32,32,32
	DB	32,80,65,85,83,69,44,32,81,85,73,84,0
T171:
	DB	84,79,32,68,79,67,75,58,32,80,79,73,78,84,32,65
	DB	84,32,84,72,69,32,83,84,65,84,73,79,78,39,83,32
	DB	89,69,76,76,79,87,32,66,65,89,44,32,83,76,79,87
	DB	32,84,79,32,72,65,76,70,0
T172:
	DB	83,80,69,69,68,32,79,82,32,76,69,83,83,44,32,65
	DB	78,68,32,70,76,89,32,83,84,82,65,73,71,72,84,32
	DB	73,78,46,0
T173:
	DB	83,67,65,78,78,69,82,58,32,89,79,85,32,65,82,69
	DB	32,43,44,32,65,72,69,65,68,32,73,83,32,85,80,46
	DB	32,94,32,73,83,32,65,66,79,86,69,32,89,79,85,44
	DB	32,86,32,66,69,76,79,87,46,0
T174:
	DB	86,32,32,32,32,32,32,32,32,32,32,32,32,32,32,32
	DB	32,83,79,85,78,68,32,79,78,32,79,82,32,79,70,70
	DB	0
T175:
	DB	80,82,69,83,83,32,65,78,89,32,75,69,89,0
T176:
	DB	65,110,32,111,108,100,32,101,110,103,105,110,101,101,114,32
	DB	97,116,32,77,73,82,82,65,32,105,115,32,97,115,107,105
	DB	110,103,32,102,111,114,0
T177:
	DB	97,32,112,105,108,111,116,32,119,104,111,32,99,97,110,32
	DB	107,101,101,112,32,97,32,115,101,99,114,101,116,46,0
T178:
	DB	80,114,111,102,101,115,115,111,114,32,87,114,101,110,58,32
	DB	39,84,104,101,32,103,114,101,97,116,32,108,97,109,112,32
	DB	97,116,32,116,104,101,0
T179:
	DB	101,100,103,101,32,111,102,32,116,104,101,32,99,104,97,114
	DB	116,32,104,97,115,32,103,111,110,101,32,100,97,114,107,46
	DB	32,70,101,116,99,104,0
T180:
	DB	109,121,32,108,101,110,115,32,102,114,111,109,32,116,104,101
	DB	32,109,105,110,101,114,115,32,97,116,32,72,65,76,68,69
	DB	82,46,39,0
T181:
	DB	84,104,101,32,109,105,110,101,114,115,32,104,97,110,100,32
	DB	111,118,101,114,32,97,32,99,114,97,116,101,46,32,73,116
	DB	32,104,117,109,115,46,0
T182:
	DB	39,71,101,116,32,105,116,32,109,111,117,110,116,101,100,32
	DB	97,116,32,116,104,101,32,75,69,83,84,79,78,32,102,111
	DB	117,110,100,114,121,46,0
T183:
	DB	65,110,100,32,119,97,116,99,104,32,121,111,117,114,32,98
	DB	97,99,107,46,32,79,116,104,101,114,115,32,97,115,107,101
	DB	100,46,39,0
T184:
	DB	84,104,101,32,102,111,117,110,100,114,121,32,115,101,116,115
	DB	32,116,104,101,32,108,101,110,115,32,105,110,32,115,116,101
	DB	101,108,46,0
T185:
	DB	39,84,104,101,32,119,97,121,32,116,104,101,114,101,32,105
	DB	115,32,108,111,115,116,46,32,84,104,101,32,112,111,101,116
	DB	115,32,97,116,0
T186:
	DB	81,85,73,76,76,32,109,105,103,104,116,32,115,116,105,108
	DB	108,32,107,110,111,119,32,116,104,101,32,111,108,100,32,114
	DB	111,117,116,101,46,39,0
T187:
	DB	84,104,101,121,32,107,110,111,119,32,105,116,44,32,98,117
	DB	116,32,111,110,108,121,32,97,115,32,97,32,115,111,110,103
	DB	44,32,97,110,100,0
T188:
	DB	116,104,101,32,108,97,115,116,32,118,101,114,115,101,32,105
	DB	115,32,109,105,115,115,105,110,103,46,32,65,110,32,111,108
	DB	100,0
T189:
	DB	107,101,101,112,101,114,32,97,116,32,83,65,66,76,69,32
	DB	117,115,101,100,32,116,111,32,115,105,110,103,32,105,116,46
	DB	0
T190:
	DB	84,104,101,32,107,101,101,112,101,114,32,115,105,110,103,115
	DB	32,105,116,32,111,110,99,101,46,32,39,83,104,101,32,119
	DB	97,110,116,115,0
T191:
	DB	116,104,97,116,32,108,101,110,115,44,32,116,104,101,32,82
	DB	69,68,32,83,72,82,73,75,69,46,32,83,104,101,32,119
	DB	97,105,116,115,0
T192:
	DB	110,101,97,114,32,86,69,83,75,46,32,89,111,117,32,109
	DB	117,115,116,32,115,101,116,116,108,101,32,105,116,32,116,104
	DB	101,114,101,46,39,0
T193:
	DB	84,104,101,32,82,101,100,32,83,104,114,105,107,101,32,105
	DB	115,32,103,111,110,101,32,97,110,100,32,116,104,101,32,114
	DB	111,97,100,32,105,115,0
T194:
	DB	111,112,101,110,46,32,84,97,107,101,32,116,104,101,32,108
	DB	101,110,115,32,116,111,32,76,65,83,84,32,76,65,77,80
	DB	46,0
T195:
	DB	89,111,117,32,115,101,116,32,116,104,101,32,108,101,110,115
	DB	32,97,110,100,32,116,104,114,111,119,32,116,104,101,32,115
	DB	119,105,116,99,104,46,0
T196:
	DB	76,105,103,104,116,32,112,111,117,114,115,32,111,117,116,32
	DB	97,99,114,111,115,115,32,116,119,101,108,118,101,32,115,116
	DB	97,114,115,46,0
T197:
	DB	84,104,101,121,32,119,105,108,108,32,116,101,108,108,32,116
	DB	104,105,115,32,111,110,101,32,102,111,114,32,121,101,97,114
	DB	115,46,0
T198:
	DB	67,65,82,82,89,32,65,32,80,65,82,67,69,76,32,84
	DB	79,32,0
T199:
	DB	83,72,79,79,84,32,68,79,87,78,32,65,32,80,73,82
	DB	65,84,69,32,78,69,65,82,32,0
T200:
	DB	74,79,66,83,32,65,78,68,32,78,69,87,83,0
T201:
	DB	89,79,85,82,32,74,79,66,0
T202:
	DB	68,79,78,69,46,32,89,79,85,32,87,69,82,69,32,80
	DB	65,73,68,32,0
T203:
	DB	80,65,89,83,32,0
T204:
	DB	78,79,78,69,0
T205:
	DB	79,78,32,79,70,70,69,82,32,72,69,82,69,0
T206:
	DB	65,32,84,79,32,65,67,67,69,80,84,0
T207:
	DB	78,79,84,72,73,78,71,32,70,79,82,32,89,79,85,32
	DB	74,85,83,84,32,78,79,87,0
T208:
	DB	65,67,67,69,80,84,69,68,44,32,65,78,68,32,67,79
	DB	85,82,83,69,32,83,69,84,0
T209:
	DB	83,65,86,69,32,67,79,68,69,0
T210:
	DB	87,82,73,84,69,32,84,72,73,83,32,68,79,87,78,44
	DB	32,79,82,32,67,79,80,89,32,73,84,32,87,73,84,72
	DB	32,84,72,69,32,77,79,85,83,69,58,0
T211:
	DB	80,82,69,83,83,32,67,32,79,78,32,84,72,69,32,84
	DB	73,84,76,69,32,83,67,82,69,69,78,32,84,79,32,67
	DB	79,77,69,32,66,65,67,75,32,84,79,32,84,72,73,83
	DB	32,77,79,77,69,78,84,46,0
T212:
	DB	65,78,89,32,67,65,82,71,79,32,65,66,79,65,82,68
	DB	32,73,83,32,67,79,85,78,84,69,68,32,65,83,32,83
	DB	79,76,68,32,65,84,32,84,79,68,65,89,39,83,32,80
	DB	82,73,67,69,83,32,72,69,82,69,46,0
T213:
	DB	80,82,69,83,83,32,65,78,89,32,75,69,89,32,84,79
	DB	32,67,65,82,82,89,32,79,78,32,80,76,65,89,73,78
	DB	71,0
T214:
	DB	69,78,84,69,82,32,89,79,85,82,32,83,65,86,69,32
	DB	67,79,68,69,0
T215:
	DB	49,50,32,76,69,84,84,69,82,83,32,65,78,68,32,78
	DB	85,77,66,69,82,83,46,32,66,65,67,75,83,80,65,67
	DB	69,32,67,79,82,82,69,67,84,83,44,32,69,78,84,69
	DB	82,32,71,73,86,69,83,32,85,80,46,0
T216:
	DB	84,72,65,84,32,67,79,68,69,32,73,83,32,78,79,84
	DB	32,82,73,71,72,84,46,32,67,72,69,67,75,32,73,84
	DB	32,65,78,68,32,84,82,89,32,65,71,65,73,78,46,32
	DB	80,82,69,83,83,32,65,78,89,32,75,69,89,46,0
V_qx:	DW	0
V_qy:	DW	0
V_tx:	DW	0
V_ty:	DW	0
V_tz:	DW	0
V_m0:	DW	0
V_m1:	DW	0
V_m2:	DW	0
V_m3:	DW	0
V_m4:	DW	0
V_m5:	DW	0
V_m6:	DW	0
V_m7:	DW	0
V_m8:	DW	0
V_roll:	DW	0
V_pitch:	DW	0
V_yaw:	DW	0
V_speed:	DW	0
V_shield:	DW	0
V_energy:	DW	0
V_heat:	DW	0
V_kills:	DW	0
V_cash:	DW	0
V_level:	DW	0
V_note:	DW	0
V_told:	DW	0
V_foe:	DW	0
V_zap:	DW	0
V_bt:	DW	0
V_bx:	DW	0
V_by:	DW	0
V_hitat:	DW	0
V_flash:	DW	0
V_tick:	DW	0
V_plz:	DW	0
V_want:	DW	0
V_missiles:	DW	0
V_fuel:	DW	0
V_cur:	DW	0
V_dest:	DW	0
V_docked:	DW	0
V_jump:	DW	0
V_mt:	DW	0
V_mb:	DW	0
V_laser:	DW	0
V_cooler:	DW	0
V_boost:	DW	0
V_autodock:	DW	0
V_tale:	DW	0
V_job:	DW	0
V_jobat:	DW	0
V_offer:	DW	0
V_offat:	DW	0
V_news:	DW	0
V_paid:	DW	0
V_boss:	DW	0
V_lock:	DW	0
V_ci:	DW	0
V_cw:	DW	0
V_chk:	DW	0
V_lastb:	DW	0
V_hold:	DW	0
V_used:	DW	0
V_hk:	DW	0
V_hn:	DW	0
V_hr:	DW	0
V_hf:	DW	0
V_hc:	DW	0
V_hl:	DW	0
V_ha:	DB	0
V_hb1:	DB	0
V_hy:	DB	0
V_polc:	DB	0
V_fx:	DW	0
V_jing:	DW	0
V_mute:	DW	0
X_abs__a:	DW	0
X_bar_v:	DW	0
X_bar_k:	DW	0
X_bar_c:	DW	0
X_bar_r:	DW	0
X_bar_col:	DW	0
X_bar_i:	DW	0
X_proj_z:	DW	0
X_proj_x:	DW	0
X_proj_y:	DW	0
X_proj_t:	DW	0
X_plot_x:	DW	0
X_plot_y:	DW	0
X_plot_c:	DW	0
X_mark_x:	DW	0
X_mark_y:	DW	0
X_mark_k:	DW	0
X_mark_g:	DW	0
X_mark_c:	DW	0
X_setm_i:	DW	0
X_tidy_a:	DW	0
X_tidy_i:	DW	0
X_tidy_b:	DW	0
X_tidy_c:	DW	0
X_tidy_e:	DW	0
X_tidy_p:	DW	0
X_tidy_q:	DW	0
X_tidy_r:	DW	0
X_tidy_d:	DW	0
X_turn_x:	DW	0
X_turn_y:	DW	0
X_turn_z:	DW	0
X_spin_m:	DW	0
X_spin_a:	DW	0
X_spin_p:	DW	0
X_spin_i:	DW	0
X_spin_q:	DW	0
X_spin_r:	DW	0
X_spin_b:	DW	0
X_spin_c:	DW	0
X_spin_d:	DW	0
X_nod_p:	DW	0
X_nod_i:	DW	0
X_nod_q:	DW	0
X_nod_r:	DW	0
X_nod_a:	DW	0
X_dists_a:	DW	0
X_dists_i:	DW	0
X_dists_b:	DW	0
X_draw_x0:	DW	0
X_draw_i:	DW	0
X_draw_y0:	DW	0
X_draw_z0:	DW	0
X_draw_t:	DW	0
X_draw_big:	DW	0
X_draw_v:	DW	0
X_draw_n:	DW	0
X_draw_k:	DW	0
X_draw_a:	DW	0
X_draw_b:	DW	0
X_draw_c:	DW	0
X_draw_x:	DW	0
X_draw_y:	DW	0
X_draw_z:	DW	0
X_draw_s:	DW	0
X_draw_d:	DW	0
X_draw_e:	DW	0
X_draw_g:	DW	0
X_draw_f:	DW	0
X_draw_p:	DW	0
X_draw_q:	DW	0
X_draw_r:	DW	0
X_draw_h:	DW	0
X_draw_m:	DW	0
X_draw_j:	DW	0
X_star_a:	DW	0
X_star_b:	DW	0
X_star_c:	DW	0
X_star_i:	DW	0
X_stars_i:	DW	0
X_stars_k:	DW	0
X_world_i:	DW	0
X_world_y:	DW	0
X_world_h:	DW	0
X_world_a:	DW	0
X_world_b:	DW	0
X_world_c:	DW	0
X_far_a:	DW	0
X_fresh_i:	DW	0
X_say_n:	DW	0
X_brief_k:	DW	0
X_brief_a:	DW	0
X_dials_a:	DW	0
X_rush_i:	DW	0
X_rush_f:	DW	0
X_hurt_n:	DW	0
X_pilot_i:	DW	0
X_pilot_x:	DW	0
X_pilot_y:	DW	0
X_pilot_z:	DW	0
X_pilot_n:	DW	0
X_pilot_f:	DW	0
X_pilot_u:	DW	0
X_pilot_s:	DW	0
X_pilot_d:	DW	0
X_pilot_a:	DW	0
X_burst_x:	DW	0
X_burst_y:	DW	0
X_burst_i:	DW	0
X_welcome_x:	DW	0
X_welcome_y:	DW	0
X_welcome_z:	DW	0
X_welcome_f:	DW	0
X_welcome_u:	DW	0
X_boom_i:	DW	0
X_boom_a:	DW	0
X_move_i:	DW	0
X_move_a:	DW	0
X_move_d:	DW	0
X_earn_n:	DW	0
X_bagged_i:	DW	0
X_shoot_b:	DW	0
X_shoot_d:	DW	0
X_shoot_i:	DW	0
X_shoot_a:	DW	0
X_tri_a:	DW	0
X_tri_b:	DW	0
X_tri_c:	DW	0
X_tri_d:	DW	0
X_tri_e:	DW	0
X_tri_f:	DW	0
X_tri_k:	DW	0
X_effects_i:	DW	0
X_effects_k:	DW	0
X_effects_a:	DW	0
X_effects_r:	DW	0
X_effects_x:	DW	0
X_effects_y:	DW	0
X_scene_i:	DW	0
X_scene_k:	DW	0
X_scene_b:	DW	0
X_scene_d:	DW	0
X_blip_i:	DW	0
X_blip_a:	DW	0
X_blip_b:	DW	0
X_grid_r:	DW	0
X_grid_p:	DW	0
X_scan_i:	DW	0
X_scan_p:	DW	0
X_scan_k:	DW	0
X_words_k:	DW	0
X_gauges_a:	DW	0
X_panel_r:	DW	0
X_panel_i:	DW	0
X_colours_k:	DW	0
X_blank_i:	DW	0
X_sunset_i:	DW	0
X_intro_i:	DW	0
X_intro_n:	DW	0
X_intro_k:	DW	0
X_push_a:	DW	0
X_push_d:	DW	0
X_launch_d:	DW	0
X_launch_i:	DW	0
X_steer_k:	DW	0
X_drift_a:	DW	0
X_space_i:	DW	0
X_space_k:	DW	0
X_tunnel_f:	DW	0
X_tunnel_n:	DW	0
X_tunnel_k:	DW	0
X_tunnel_a:	DW	0
X_tunnel_b:	DW	0
X_tunnel_c:	DW	0
X_reach_x:	DW	0
X_reach_a:	DW	0
X_reach_b:	DW	0
X_reach_y:	DW	0
X_reach_c:	DW	0
X_skies_k:	DW	0
X_fly_k:	DW	0
X_fly_d:	DW	0
X_fly_i:	DW	0
X_menukey_k:	DW	0
X_menukey_b:	DW	0
X_menukey_a:	DW	0
X_market_g:	DW	0
X_market_a:	DW	0
X_market_b:	DW	0
X_sysname_k:	DW	0
X_econame_k:	DW	0
X_story_k:	DW	0
X_purse_a:	DW	0
X_purse_g:	DW	0
X_parade_z:	DW	0
X_goods_g:	DW	0
X_goods_k:	DW	0
X_trade_c:	DW	0
X_trade_i:	DW	0
X_trade_k:	DW	0
X_trade_g:	DW	0
X_price_g:	DW	0
X_fitted_g:	DW	0
X_part_g:	DW	0
X_part_k:	DW	0
X_yard_c:	DW	0
X_yard_i:	DW	0
X_yard_k:	DW	0
X_yard_g:	DW	0
X_yard_a:	DW	0
X_pin_a:	DW	0
X_pin_k:	DW	0
X_pin_d:	DW	0
X_about_k:	DW	0
X_about_a:	DW	0
X_about_i:	DW	0
X_chart_i:	DW	0
X_chart_k:	DW	0
X_chart_g:	DW	0
X_tell_k:	DW	0
X_chore_j:	DW	0
X_chore_w:	DW	0
X_jobs_k:	DW	0
X_crc_h:	DW	0
X_crc_b:	DW	0
X_put_n:	DW	0
X_put_b:	DW	0
X_put_v:	DW	0
X_get_v:	DW	0
X_get_w:	DW	0
X_get_n:	DW	0
X_get_b:	DW	0
X_save_a:	DW	0
X_save_g:	DW	0
X_save_i:	DW	0
X_save_p:	DW	0
X_load_n:	DW	0
X_load_i:	DW	0
X_load_k:	DW	0
X_load_p:	DW	0
X_dock_k:	DW	0
X_main_k:	DW	0
X_main_g:	DW	0
PAIRS:	DS	70
A_ox:	DS	8
A_oy:	DS	8
A_oz:	DS	8
A_nx:	DS	10
A_ny:	DS	10
A_nz:	DS	10
A_rx:	DS	10
A_ry:	DS	10
A_rz:	DS	10
A_typ:	DS	4
A_ene:	DS	8
A_ovel:	DS	8
A_flee:	DS	8
A_dead:	DS	8
A_done:	DS	8
A_sx:	DS	20
A_sy:	DS	20
A_sz:	DS	20
A_vz:	DS	48
A_wx:	DS	48
A_wy:	DS	48
A_ex:	DS	56
A_ey:	DS	56
A_cd:	DS	24
A_pr:	DS	16
A_stk:	DS	16
A_own:	DS	16
A_pxa:	DS	20
A_pya:	DS	20
A_hb:	DS	8
A_bp:	DS	8
A_bk:	DS	4
VB:
A_vb:	DS	1360
SB:
A_sb:	DS	1360
LNEW:	DS	48
LOLD:	DS	48
OLDSP:	DS	2
	DS	200
STACK:	DS	2
	END	100H