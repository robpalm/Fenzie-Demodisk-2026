; Native 68000 AmigaDOS collection menu (Kickstart 1.3+).
; The original demos are separate HUNK executables, loaded on demand.
; Their Refined entry points return to the caller, so they can be unloaded
; before the next selection. No Workbench commands need to be distributed.
        section menu,code
OpenLibrary equ -552
CloseLibrary equ -414
DOSOpen equ -30
DOSClose equ -36
DOSRead equ -42
DOSWrite equ -48
DOSLock equ -84
DOSUnlock equ -90
DOSCurrentDir equ -126
DOSLoadSeg equ -150
DOSUnLoadSeg equ -156

Start:
        movem.l d2-d7/a2-a6,-(sp)
        move.l  4.w,a6
        lea     DosName(pc),a1
        moveq   #0,d0
        jsr     OpenLibrary(a6)
        tst.l   d0
        beq.w   Failure
        move.l  d0,DosBase
        move.l  d0,a6
        bsr.w   OpenConsole
        beq.w   CloseDosFailure
DrawMenu:
        lea     ClearText(pc),a0
        moveq   #1,d3
        bsr.w   Print
        ; The decoration, date list and instructions are read anew from an
        ; editable plain-ASCII file, independent of the launcher binary.
        lea     MenuFile(pc),a0
        bsr.w   DisplayTextFile
        tst.l   d0
        bmi.s   .noMenu
        bsr.w   InstallLogoCopper
        bra.s   .showStatus
.noMenu:
        lea     MissingMenu(pc),a0
        moveq   #MissingMenuEnd-MissingMenu,d3
        bsr.w   Print
.showStatus:
        move.l  MenuStatus,d0
        clr.l   MenuStatus
        cmpi.l  #1,d0
        beq.w   LoadFailed
        cmpi.l  #2,d0
        beq.w   DemoFailed
ReadChoice:
        move.l  Console,d1
        lea     InputBuffer,a0
        move.l  a0,d2
        moveq   #32,d3
        jsr     DOSRead(a6)
        tst.l   d0
        ble.w   Quit
        lea     InputBuffer,a0
        moveq   #0,d4                  ; number
        moveq   #0,d5                  ; Director flag
        moveq   #0,d6                  ; number of digits
        moveq   #0,d7                  ; suffix present
        subq.w  #1,d0
.parse:
        moveq   #0,d1
        move.b  (a0)+,d1
        cmpi.b  #10,d1
        beq.s   .finish
        cmpi.b  #13,d1
        beq.s   .finish
        cmpi.b  #' ',d1
        beq.s   .next
        andi.b  #$df,d1
        cmpi.b  #'Q',d1
        bne.s   .suffix
        tst.w   d6
        beq.w   Quit
        bra.w   InvalidChoice
.suffix:
        cmpi.b  #'D',d1
        bne.s   .refined
        tst.w   d6
        beq.w   InvalidChoice
        moveq   #1,d5
        moveq   #1,d7
        bra.s   .next
.refined:
        cmpi.b  #'R',d1
        bne.s   .digit
        tst.w   d6
        beq.w   ShowReadme
        moveq   #1,d7
        bra.s   .next
.digit:
        ; Re-read the unchanged byte because uppercasing also affects digits.
        move.b  -1(a0),d1
        cmpi.b  #'0',d1
        blo.w   InvalidChoice
        cmpi.b  #'9',d1
        bhi.w   InvalidChoice
        tst.w   d7
        bne.w   InvalidChoice
        cmpi.w  #2,d6
        bhs.w   InvalidChoice
        sub.b   #'0',d1
        mulu    #10,d4
        andi.w  #$ff,d1
        add.w   d1,d4
        addq.w  #1,d6
.next:
        dbra    d0,.parse
.finish:
        tst.w   d4
        beq.w   InvalidChoice
        cmpi.w  #DemoCount,d4
        bhi.w   InvalidChoice
        subq.w  #1,d4
        lsl.w   #2,d4
        lea     RefinedPaths,a0
        tst.b   d5
        beq.s   .path
        lea     DirectorPaths,a0
.path:
        move.l  0(a0,d4.w),d1
        beq.w   NoDirectors
        ; Move the current directory to the selected variant so Kickstart
        ; 1.x demos find their adjacent runtime packs by relative name.
        moveq   #-2,d2
        jsr     DOSLock(a6)
        tst.l   d0
        beq.w   LoadFailed
        move.l  d0,d1
        jsr     DOSCurrentDir(a6)
        move.l  d0,PreviousDir
        ; Release the menu window while the demo runs. In particular,
        ; function keys used by music demos must not enter the menu's
        ; DOS console input buffer. Opening again gives a fresh handle.
        bsr.w   CloseConsole
        lea     DemoName(pc),a0
        move.l  a0,d1
        jsr     DOSLoadSeg(a6)
        tst.l   d0
        beq.s   .restoreFailed
        move.l  d0,DemoSeg
        lsl.l   #2,d0
        move.l  d0,a1
        addq.l  #4,a1                  ; skip first segment link
        movem.l d2-d7/a2-a6,-(sp)
        lea     EmptyArgs(pc),a0
        moveq   #1,d0                  ; empty AmigaDOS command line: LF
        jsr     (a1)
        movem.l (sp)+,d2-d7/a2-a6
        move.l  d0,DemoResult
        move.l  DemoSeg,d1
        jsr     DOSUnLoadSeg(a6)
        bsr.w   RestoreDir
        tst.l   DemoResult
        beq.s   .reopen
        move.l  #2,MenuStatus
        bra.s   .reopen
.restoreFailed:
        bsr.w   RestoreDir
        move.l  #1,MenuStatus
.reopen:
        bsr.w   OpenConsole
        beq.w   CloseDosFailure
        bra.w   DrawMenu

ShowReadme:
        ; The same console is reused, without the menu's logo palette.
        bsr.w   RemoveLogoCopper
        lea     ClearText(pc),a0
        moveq   #1,d3
        bsr.w   Print
        lea     ReadmeFile(pc),a0
        bsr.w   DisplayTextFile
        tst.l   d0
        bpl.s   .wait
        lea     MissingReadme(pc),a0
        moveq   #MissingReadmeEnd-MissingReadme,d3
        bsr.w   Print
.wait:
        lea     ReadmePrompt(pc),a0
        moveq   #ReadmePromptEnd-ReadmePrompt,d3
        bsr.w   Print
        move.l  Console,d1
        lea     InputBuffer,a0
        move.l  a0,d2
        moveq   #32,d3
        jsr     DOSRead(a6)
        tst.l   d0
        ble.w   Quit
        bra.w   DrawMenu

; Stream an external console-text file to the current window.
; Return 0 on success or -1 on open/read failure.
DisplayTextFile:
        move.l  a0,d1
        move.l  #1005,d2
        jsr     DOSOpen(a6)
        tst.l   d0
        beq.s   .missing
        move.l  d0,d7
.read:
        move.l  d7,d1
        lea     MenuBuffer,a0
        move.l  a0,d2
        move.l  #512,d3
        jsr     DOSRead(a6)
        tst.l   d0
        ble.s   .close
        move.l  d0,d3
        lea     MenuBuffer,a0
        bsr.w   Print
        bra.s   .read
.close:
        move.l  d0,d6
        move.l  d7,d1
        jsr     DOSClose(a6)
        move.l  d6,d0
        rts
.missing:
        moveq   #-1,d0
        rts

RestoreDir:
        move.l  PreviousDir,d1
        jsr     DOSCurrentDir(a6)
        move.l  d0,d1
        beq.s   .done
        jsr     DOSUnlock(a6)
.done:
        rts

InvalidChoice:
        lea     InvalidText(pc),a0
        moveq   #InvalidTextEnd-InvalidText,d3
        bra.s   ErrorPrompt
NoDirectors:
        lea     NoDirectorText(pc),a0
        moveq   #NoDirectorEnd-NoDirectorText,d3
        bra.s   ErrorPrompt
LoadFailed:
        lea     LoadFailedText(pc),a0
        moveq   #LoadFailedEnd-LoadFailedText,d3
        bra.s   ErrorPrompt
DemoFailed:
        lea     DemoFailedText(pc),a0
        moveq   #DemoFailedEnd-DemoFailedText,d3
ErrorPrompt:
        bsr.s   Print
        bra.w   ReadChoice
Print:
        move.l  Console,d1
        move.l  a0,d2
        jsr     DOSWrite(a6)
        rts
OpenConsole:
        lea     ConsoleName(pc),a0
        move.l  a0,d1
        move.l  #1006,d2
        jsr     DOSOpen(a6)
        move.l  d0,Console
        tst.l   d0
        rts
CloseConsole:
        bsr.w   RemoveLogoCopper
        move.l  Console,d1
        beq.s   .done
        jsr     DOSClose(a6)
        clr.l   Console
.done:
        rts
Quit:
        bsr.s   CloseConsole
        moveq   #0,d7
        bra.s   CloseDos
CloseDosFailure:
        moveq   #20,d7
CloseDos:
        move.l  4.w,a6
        move.l  DosBase,a1
        jsr     CloseLibrary(a6)
        move.l  d7,d0
        bra.s   Return
Failure:
        moveq   #20,d0
Return:
        movem.l (sp)+,d2-d7/a2-a6
        rts

DosName: dc.b "dos.library",0
ConsoleName: dc.b "CON:0/0/640/256/Fenzie-Demodisk-2026",0
DemoName: dc.b "Demo",0
MenuFile: dc.b "Fenzie-Demodisk-2026:Menu.txt",0
ReadmeFile: dc.b "Fenzie-Demodisk-2026:Readme.txt",0
ReadmePrompt: dc.b 10,27,"[33m   Press RETURN to return to the menu.",27,"[31m"
ReadmePromptEnd:
MissingReadme: dc.b "Readme.txt missing.",10
MissingReadmeEnd:
ClearText: dc.b 12
MissingMenu: dc.b "Menu.txt missing. Enter demo number, D for Directors or Q: "
MissingMenuEnd:
EmptyArgs: dc.b 10,0
InvalidText: dc.b "Invalid selection. Try again: "
InvalidTextEnd:
NoDirectorText: dc.b "No Director's Cut for this demo. Try again: "
NoDirectorEnd:
LoadFailedText: dc.b "Could not load demo. Try again: "
LoadFailedEnd:
DemoFailedText: dc.b "Demo returned an error. Select another: "
DemoFailedEnd:
        even

        include "src/logo-copper.s"

        section menu_data,data
        include "build/menu-data.i"

        section menu_state,bss
DosBase:     ds.l 1
Console:     ds.l 1
PreviousDir: ds.l 1
DemoSeg:     ds.l 1
DemoResult:  ds.l 1
MenuStatus:  ds.l 1
InputBuffer: ds.b 32
MenuBuffer:  ds.b 512
        even

LogoGfxBase: ds.l 1
LogoIntBase: ds.l 1
LogoVP:      ds.l 1
LogoScreen:  ds.l 1
LogoList:    ds.l 1
LogoPalette: ds.w 6
OriginalPen: ds.w 1
LogoAttached: ds.b 1
        even
