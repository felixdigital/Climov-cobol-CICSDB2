       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROERROR.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *MAPAS
       COPY CLIMAP.

      *VARIABLES
       01 I PIC 9(2).
       01 WS-LINEA1.
          05 WS-LINEA1-MSG PIC X(25) VALUE "ERROR!!! CODIGO DE ERROR ".
          05 WS-LINEA1-COD PIC 9(8).
       01 WS-LINEA2.
          05 WS-LINEA2-MSG PIC X(13) VALUE "TRANSACCION: ".
          05 WS-LINEA2-TRN PIC X(4).
       01 WS-LINEA3.
           05 WS-LINEA3-MSG PIC X(9) VALUE "RECURSO: ".
           05 WS-LINEA3-REC PIC X(8).
       01 WS-LINEA4.
           05 WS-LINEA4-MSG PIC X(7) VALUE "FECHA: ".
           05 WS-LINEA4-FECHA PIC X(10).
           05 FILLER PIC X VALUE SPACE.
           05 WS-LINEA4-HORA PIC X(8).

      *FECHAS
       01 WS-FECHA-ABS PIC S9(15) COMP-3.
       01 WS-DIA-SEM PIC S9(8) COMP.
       01 WS-FECHA.
          05 WS-DIA PIC 9(2).
          05 FILLER PIC X.
          05 WS-MES PIC 9(2).
          05 FILLER PIC X.
          05 WS-ANIO PIC 9(4).
          05 FILLER PIC X.
       01 WS-HORA PIC  X(08).

       LINKAGE SECTION.
       01 DFHCOMMAREA.
          05 WS-ERRORES.
             10 WS-COD-ERROR PIC 9(8).
             10 WS-DESCRIPCION PIC X(20).
             10 WS-TRANSACCION PIC X(4).
             10 WS-RECURSO PIC X(8).

       PROCEDURE DIVISION.

           MOVE 1 TO I
           PERFORM UNTIL I > 15
             MOVE SPACES TO MOVTOO(I)
             ADD 1 TO I
           END-PERFORM

           EXEC CICS ASKTIME
                ABSTIME(WS-FECHA-ABS)
           END-EXEC

           EXEC CICS FORMATTIME
                ABSTIME(WS-FECHA-ABS)
                DAYOFWEEK(WS-DIA-SEM)
                DATESEP('-') DDMMYYYY(WS-FECHA)
                TIME(WS-HORA) TIMESEP(':')
           END-EXEC

           MOVE WS-COD-ERROR TO WS-LINEA1-COD.
           MOVE WS-LINEA1 TO MOVTOO(1).

           MOVE WS-TRANSACCION TO WS-LINEA2-TRN.
           MOVE WS-LINEA2 TO MOVTOO(2).

           MOVE WS-RECURSO TO WS-LINEA3-REC.
           MOVE WS-LINEA3 TO MOVTOO(3).

           MOVE WS-FECHA TO WS-LINEA4-FECHA.
           MOVE WS-HORA TO WS-LINEA4-HORA.
           MOVE WS-LINEA4 TO MOVTOO(4).

           EXEC CICS SEND
              MAPSET('CLIMAP')
              MAP('CLIMAP3')
              MAPONLY
              FREEKB
           END-EXEC

           EXEC CICS SEND
                MAPSET('CLIMAP')
                MAP('CLIMAP3')
                DATAONLY
                FREEKB
           END-EXEC.

           EXEC CICS RETURN
                TRANSID(' ')
           END-EXEC.

           GOBACK.

       END PROGRAM PROERROR.
