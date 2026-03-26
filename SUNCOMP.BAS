' SUNCOMP.BAS - Sun comparison
' Marco da Venezia, 1987

DECLARE SUB CaricaDati ()
DECLARE SUB MostraMenu ()
DECLARE SUB DisegnaConfronto (n!)
DECLARE SUB Continua ()
DECLARE SUB BlinkMessage (riga!, colonna!, testo$)
DECLARE FUNCTION GetStellaColore! (testo$)
DECLARE SUB ContaStelle (TotStelle!)

DIM SHARED TotStelle

ContaStelle TotStelle

' --- Dichiarazioni di Strutture e Variabili Globali ---
TYPE Astro
    Nome    AS STRING * 25
    RSol    AS STRING * 10
    diam    AS STRING * 15
    colore  AS STRING * 20
    Magn    AS STRING * 5
    Note    AS STRING * 60
END TYPE

DIM SHARED Elenco(0 TO TotStelle) AS Astro

CaricaDati

RANDOMIZE TIMER

DO
    MostraMenu
    VIEW PRINT 49 TO 49
    INPUT "Inserisci un numero progressivo o nulla per uscire: ", n
    VIEW PRINT
    IF n > 0 AND n <= TotStelle THEN
        DisegnaConfronto n
    ELSE
        EXIT DO
    END IF
LOOP

WIDTH 80, 25
CLS
END

SUB BlinkMessage (riga, colonna, testo$)

    ' Conversione riga/colonna  pixel
    x = (colonna - 1) * 8
    y = (riga - 1) * 16

    ' Dimensioni del testo
    L = LEN(testo$)
    w = 8 * L
    h = 16

    ' Margini per font BIOS in SCREEN 12
    x0 = x - 0
    y0 = y - 0
    x1 = x + w + 0
    y1 = y + h + 0

    DIM area(1 TO (x1 - x0 + 1) * (y1 - y0 + 1) * 2) AS INTEGER

    GET (x0, y0)-(x1, y1), area

    t0! = TIMER
    stato = 0

    DO
        k$ = INKEY$
        IF k$ <> "" THEN EXIT DO

        IF TIMER - t0! > .5 THEN
            IF stato = 0 THEN
                LOCATE riga, colonna
                PRINT testo$;
                stato = 1
            ELSE
                PUT (x0, y0), area, PSET
                stato = 0
            END IF
            t0! = TIMER
        END IF
    LOOP

    ' Ripristina definitivamente
    PUT (x0, y0), area, PSET

END SUB

SUB CaricaDati
    OPEN "stars.csv" FOR INPUT AS #1
    LINE INPUT #1, i$ ' Salta intestazione
    FOR i = 1 TO TotStelle
        INPUT #1, Elenco(i).Nome, Elenco(i).RSol, Elenco(i).diam, Elenco(i).colore, Elenco(i).Magn, Elenco(i).Note
    NEXT
    CLOSE #1
END SUB

SUB ContaStelle (TotStelle)
    OPEN "stars.csv" FOR INPUT AS #1
    LINE INPUT #1, i$ ' Salta intestazione
    WHILE NOT EOF(1)
        LINE INPUT #1, i$
        i = i + 1
    WEND
    CLOSE #1
    TotStelle = i
END SUB

SUB Continua
    COLOR 7
    mex$ = "Premi un tasto per tornare al menu"
    BlinkMessage 29, 2, mex$
END SUB

SUB DisegnaConfronto (n)

    SCREEN 12
    xDisplay = 640
    yDisplay = 480
    yc = yDisplay \ 2 + 8
    dSun = 1
    dStar = VAL(Elenco(n).RSol)
    scala = (dSun + dStar) / (yDisplay - 48)
    rSun = dSun / 2 / scala
    rStar = dStar / 2 / scala

    IF rSun > 1 THEN
        xx = (xDisplay - 2 * rSun - 2 * rStar) \ 3
        xStar = xx + rStar
        xSun = xStar + rStar + xx + rSun
    ELSE
        rSun = 1
        rStar = rSun * dStar / dSun
        ' Per il Sole a destra:
        xSun = xDisplay * 7 \ 8
        xStar = xSun - rStar - xDisplay \ 8
        ' Per il Sole a sinistra:
        ' xSun = xDisplay \ 8
        ' xStar = 2 * xSun + rStar
    END IF

    CIRCLE (xSun, yc), rSun, 14
    PAINT (xSun, yc), 14

    colore = GetStellaColore(Elenco(n).colore)
    CIRCLE (xStar, yc), rStar, colore
    IF xStar < 1 THEN xStarC = 1 ELSE xStarC = xStar
    PAINT (xStarC, yc), colore
   
    IF INSTR(Elenco(n).Nome, "Saturno") THEN
        FOR rAnelli = 1.3 TO 2.3 STEP .1
            CIRCLE (xStar, yc), rStar * rAnelli, 11, , , .35
        NEXT
        CIRCLE (xStar, yc), rStar, colore, 0, 3.14159
        PAINT (xStar, yc - rStar \ 2), colore
    END IF

    IF INSTR(Elenco(n).Nome, "Giove") THEN
        'PAINT (xStar, yc), "°±²Û", 0 ' cercare maschera bande turbolente

        ' Bande turbolente
        FOR i = 1 TO rStar ^ 2
            ' Punto casuale dentro il cerchio
            bx = INT(RND * (2 * rStar + 1)) - rStar
            by = INT(RND * (2 * rStar + 1)) - rStar
            IF bx * bx + by * by < rStar * rStar * .9 THEN
                col = INT(RND * 14) + 1
                LINE (xStar + bx - 1, yc + by)-(xStar + bx + 1, yc + by), col
            END IF
        NEXT
     
        ' Grande Macchia Rossa
        CIRCLE (xStar + rStar \ 2, yc + rStar \ 2), rStar \ 4, 4, , , .5
        PAINT (xStar + rStar \ 2, yc + rStar \ 2), 4, 4

    END IF

    COLOR colore
    LOCATE 1, 1: PRINT RTRIM$(Elenco(n).Nome); " - Ré: "; RTRIM$(Elenco(n).RSol); " ("; RTRIM$(Elenco(n).diam); " Km) - Cl: "; RTRIM$(Elenco(n).colore); " - Mag: "; Elenco(n).Magn;
    LOCATE 2, 1: PRINT "NOTE: "; LEFT$(Elenco(n).Note, 78);

    LOCATE 1 + yc / 16, 2 + (xSun + rSun) / 8: COLOR 14: PRINT "Sole";
   
    Continua

END SUB

FUNCTION GetStellaColore (testo$)
    t$ = LCASE$(testo$)
    c = 7 ' Bianco default
    IF INSTR(t$, "azzurr") THEN c = 11
    IF INSTR(t$, "blu") THEN c = 9
    IF INSTR(t$, "ross") THEN c = 12
    IF INSTR(t$, "giall") THEN c = 14
    IF INSTR(t$, "arancio") THEN c = 6
    IF INSTR(t$, "grigio") THEN c = 8
    IF INSTR(t$, "bianc") THEN c = 15
    GetStellaColore = c
END FUNCTION

SUB MostraMenu
   
    SCREEN 0
    WIDTH 80, 50
    VIEW PRINT
    CLS
    PRINT "CONFRONTO DIMENSIONALE DEL SOLE CON STELLE NOTE E PIANETI"
    PRINT STRING$(80, "-")
    
    DO
        riga = 3: colonna = 1
        FOR i = 1 TO TotStelle
            LOCATE riga, colonna
            PRINT USING "###"; i;
            PRINT ". " + LEFT$(Elenco(i).Nome, 18)
            riga = riga + 1
            IF riga > 47 THEN
                riga = 3: colonna = colonna + 26
            END IF
            IF i = TotStelle AND TotStelle <= 135 THEN EXIT DO
            IF i MOD 135 = 0 OR i = TotStelle THEN
                LOCATE 49, 1, 1: PRINT "Premi Enter per scorrere o Esc per immettere ";
                k$ = INPUT$(1)
                IF k$ = CHR$(27) THEN EXIT DO
                riga = 3: colonna = 1
            END IF
        NEXT i
    LOOP

    LOCATE 48, 1: PRINT STRING$(80, "-");
    
END SUB

