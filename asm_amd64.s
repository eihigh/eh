#include "textflag.h"
#include "funcdata.h"
#include "go_asm.h"

TEXT ·waserror(SB),NOSPLIT|NOFRAME,$0
	NO_LOCAL_POINTERS
	MOVQ	cp+0(FP), DI
	MOVQ	SP, checkpoint_sp(DI)
	MOVQ	BP, checkpoint_bp(DI)
	MOVQ	DX, checkpoint_ctxt(DI)
	MOVQ	(SP), AX
	MOVQ	AX, checkpoint_pc(DI)
	MOVQ	(BP), AX
	MOVQ	AX, checkpoint_probe(DI)
	MOVB	$0, ret+8(FP)
	RET

TEXT ·raise(SB),NOSPLIT|NOFRAME,$0
	NO_LOCAL_POINTERS
	MOVQ	cp+0(FP), DI
	MOVQ	checkpoint_sp(DI), SP
	MOVQ	checkpoint_bp(DI), BP
	MOVQ	checkpoint_ctxt(DI), DX
	MOVQ	checkpoint_pc(DI), AX
	MOVQ	AX, (SP)
	MOVB	$1, ret+8(FP)
	RET

TEXT ·getbp(SB),NOSPLIT|NOFRAME,$0
	NO_LOCAL_POINTERS
	MOVQ	skip+0(FP), DI
	MOVQ	BP, AX
loop:
	CMPQ	DI, $0
	JBE	end
	MOVQ	(AX), AX
	DECQ	DI
	JMP	loop
end:
	MOVQ	AX, ret+8(FP)
	RET
