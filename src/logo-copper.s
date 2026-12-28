; Native console ASCII text, with six genuinely distinct 12-bit RGB
; colours. An OS user Copper list temporarily changes pen 3 only over
; the six Topaz 8 text rows, then restores the original console pen.
; No custom screen, bitplane or font is needed.
IBActiveWindow equ 52                ; Library + View on Kickstart 1.x
WinTopEdge     equ 6
WinTitle       equ 32
WinScreen      equ 46
WinBorderTop   equ 55
VPColorMap     equ 4
VPUserCopper   equ 20
VPHeight       equ 26
AllocMem       equ -198
FreeMem        equ -210
LockIBase      equ -414
UnlockIBase    equ -420
ViewPortAddress equ -300
MakeScreen     equ -378
RethinkDisplay equ -390
WaitTOF        equ -270
CBump          equ -366
CMove          equ -372
CWait          equ -378
FreeCopList    equ -546
GetRGB4        equ -582
UCopperInit    equ -594

InstallLogoCopper:
        movem.l d2-d7/a2-a6,-(sp)
        ; Read the editable RGB table; missing/invalid data leaves ASCII.
        move.l  DosBase,a6
        lea     PaletteFile(pc),a0
        move.l  a0,d1
        move.l  #1005,d2
        jsr     DOSOpen(a6)
        tst.l   d0
        beq.w   .done
        move.l  d0,d7
        move.l  d0,d1
        lea     LogoPalette,a0
        move.l  a0,d2
        moveq   #12,d3
        jsr     DOSRead(a6)
        move.l  d0,d6
        move.l  d7,d1
        jsr     DOSClose(a6)
        cmpi.l  #12,d6
        bne.w   .done
        lea     LogoPalette,a0
        moveq   #5,d0
.valid:
        cmpi.w  #$0fff,(a0)+
        bhi.w   .done
        dbra    d0,.valid

        move.l  4.w,a6
        lea     GfxName(pc),a1
        moveq   #0,d0
        jsr     OpenLibrary(a6)
        move.l  d0,LogoGfxBase
        beq.w   .done
        move.l  4.w,a6
        lea     IntName(pc),a1
        moveq   #0,d0
        jsr     OpenLibrary(a6)
        move.l  d0,LogoIntBase
        beq.w   .failed

        ; Only attach to our own newly opened standard console window.
        move.l  d0,a6
        moveq   #0,d0
        jsr     LockIBase(a6)
        move.l  d0,d6
        move.l  IBActiveWindow(a6),d0
        beq.w   .notOurs
        move.l  d0,a3
        move.l  WinTitle(a3),d0
        beq.w   .notOurs
        move.l  d0,a0
        lea     LogoTitle(pc),a1
.name:
        move.b  (a1)+,d0
        cmp.b   (a0)+,d0
        bne.w   .notOurs
        tst.b   d0
        bne.s   .name
        move.l  WinScreen(a3),LogoScreen
        moveq   #0,d4
        move.w  WinTopEdge(a3),d4
        moveq   #0,d0
        move.b  WinBorderTop(a3),d0
        add.w   d0,d4
        move.l  d6,a0
        jsr     UnlockIBase(a6)
        move.l  a3,a0
        jsr     ViewPortAddress(a6)
        tst.l   d0
        beq.w   .failed
        move.l  d0,a4
        move.l  a4,LogoVP
        tst.l   VPUserCopper(a4)
        bne.w   .failed              ; never disturb another user list
        cmpi.w  #8,d4
        blo.w   .failed
        move.w  d4,d0
        addi.w  #54,d0
        cmp.w   VPHeight(a4),d0
        bhs.w   .failed

        move.l  LogoGfxBase,a6
        move.l  VPColorMap(a4),a0
        moveq   #3,d0
        jsr     GetRGB4(a6)
        tst.l   d0
        bmi.w   .failed
        move.w  d0,OriginalPen

        move.l  4.w,a6
        moveq   #12,d0
        move.l  #$10001,d1           ; MEMF_PUBLIC | MEMF_CLEAR
        jsr     AllocMem(a6)
        move.l  d0,LogoList
        beq.w   .failed
        move.l  d0,a2
        move.l  LogoGfxBase,a6
        move.l  a2,a0
        moveq   #20,d0
        jsr     UCopperInit(a6)
        tst.l   4(a2)
        beq.w   .failed
        lea     LogoPalette,a3
        moveq   #5,d5
.band:
        bsr.s   LogoWait
        moveq   #0,d1
        move.w  (a3)+,d1
        bsr.s   LogoMove
        addi.w  #9,d4                ; Topaz 8 plus console line spacing
        dbra    d5,.band
        bsr.s   LogoWait
        moveq   #0,d1
        move.w  OriginalPen,d1
        bsr.s   LogoMove
        ; CEND macro terminator.
        move.l  a2,a1
        move.l  #10000,d0
        move.l  #255,d1
        jsr     CWait(a6)
        move.l  a2,a1
        jsr     CBump(a6)

        move.l  a2,VPUserCopper(a4)
        st      LogoAttached
        bsr.s   RebuildDisplay
        bra.s   .done
.notOurs:
        move.l  d6,a0
        jsr     UnlockIBase(a6)
.failed:
        bsr.w   RemoveLogoCopper
.done:
        movem.l (sp)+,d2-d7/a2-a6
        rts

LogoWait:
        move.l  a2,a1
        moveq   #0,d0
        move.w  d4,d0
        moveq   #0,d1
        jsr     CWait(a6)
        move.l  a2,a1
        jsr     CBump(a6)
        rts

LogoMove:
        move.l  a2,a1
        move.l  #$dff186,d0
        jsr     CMove(a6)
        move.l  a2,a1
        jsr     CBump(a6)
        rts

RebuildDisplay:
        move.l  LogoIntBase,a6
        move.l  LogoScreen,a0
        jsr     MakeScreen(a6)
        jsr     RethinkDisplay(a6)
        move.l  LogoGfxBase,a6
        jsr     WaitTOF(a6)
        jsr     WaitTOF(a6)
        rts

RemoveLogoCopper:
        movem.l d2-d7/a2-a6,-(sp)
        tst.b   LogoAttached
        beq.s   .free
        move.l  LogoVP,a0
        move.l  LogoList,d0
        cmp.l   VPUserCopper(a0),d0
        bne.s   .free
        clr.l   VPUserCopper(a0)
        bsr.s   RebuildDisplay
.free:
        clr.b   LogoAttached
        move.l  LogoList,d0
        beq.s   .libraries
        move.l  d0,a2
        move.l  4(a2),d0
        beq.s   .freeTop
        move.l  LogoGfxBase,a6
        move.l  d0,a0
        jsr     FreeCopList(a6)
.freeTop:
        move.l  4.w,a6
        move.l  a2,a1
        moveq   #12,d0
        jsr     FreeMem(a6)
        clr.l   LogoList
.libraries:
        move.l  4.w,a6
        move.l  LogoIntBase,d0
        beq.s   .gfx
        move.l  d0,a1
        jsr     CloseLibrary(a6)
        clr.l   LogoIntBase
.gfx:
        move.l  LogoGfxBase,d0
        beq.s   .end
        move.l  d0,a1
        jsr     CloseLibrary(a6)
        clr.l   LogoGfxBase
.end:
        movem.l (sp)+,d2-d7/a2-a6
        rts

GfxName:     dc.b "graphics.library",0
IntName:     dc.b "intuition.library",0
LogoTitle:   dc.b "Fenzie-Demodisk-2026",0
PaletteFile: dc.b "Fenzie-Demodisk-2026:Logo.rgb",0
        even
