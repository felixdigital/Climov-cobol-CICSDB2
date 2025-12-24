       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGRA01.

       ENVIRONMENT DIVISION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * SQLDA,SQLCA Y DCLGEN
           EXEC SQL INCLUDE SQLDA END-EXEC.
           EXEC SQL INCLUDE SQLCA END-EXEC.
           EXEC SQL INCLUDE CLIENTES END-EXEC.
           EXEC SQL INCLUDE MOVIMIE END-EXEC.

      *COPY DEL MAPA
       COPY CLIMAP.

      *COPY TECLAS
       COPY DFHAID.

      *COPY BMS
       COPY DFHBMSCA.

      *COMMAREA
       01 WS-COMMAREA.
          05 CA-INICIO PIC X(1) VALUE SPACE.

       01 WS-COMMAREA-ACT.
          05 WS-MENSAJE-ACT PIC X(30).
          05 WS-CUENTA-ACT PIC 9(5).

      *RESPUESTA MAPA
       01 WS-RESP PIC S9(8) COMP.

      *TEST

      *ERROR
       01 WS-ERRORES.
          05 WS-RESP-DIS PIC 9(8).
          05 WS-DESCRIPCION PIC X(20).
          05 WS-TRANSACCION PIC X(4).
          05 WS-RECURSO PIC X(8).

      *PAGINACION
       01 REGISTROS-PAGINA PIC 9(2) VALUE 3.
       01 REGISTROS PIC S9(5) COMP.
       01 PAGINAS-COMPLETAS PIC 9(5) VALUE 0.
       01 ULTIMA-PAGINA PIC 9(2) VALUE 0.
       01 TOTAL-PAGINAS PIC 9(5).
       01 PAGINA-ACTUAL PIC 9(5).
       01 REGISTRO-ACTUAL PIC S9(5) COMP VALUE 0.
       01 REGISTRO-FINAL PIC 9(5) VALUE 0.
       01 EXPR PIC 9(5) VALUE 0.

      *VARIABLES
       01 I PIC 9(5) VALUE 0.
       01 SALDO PIC ZZZ,ZZZ,ZZZ.9(2).
       01 WS-PROT PIC X(1) VALUE X'60'.
       01 WS-FLAG PIC 9.
       01 WS-FLAG-TR PIC 9.
       01 WS-MENSAJE.
          10 WS-OK PIC X(17) VALUE 'CUENTA CORRECTA: '.
          10 WS-CUENTA PIC 9(5).
       01 WS-FIN PIC X(18) VALUE 'FIN DE TRANSACCION'.

       01 WS-TITULO-MOV.
          05 FILLER PIC X(10) VALUE 'FECHA'.
          05 FILLER PIC X(2) VALUE SPACES.
          05 FILLER PIC X(20) VALUE 'CONCEPTO'.
          05 FILLER PIC X(2) VALUE SPACES.
          05 FILLER PIC X(10) VALUE 'REFERENCIA'.
          05 FILLER PIC X(2) VALUE SPACES.
          05 FILLER PIC X(8) VALUE 'TIPO'.
          05 FILLER PIC X(2) VALUE SPACES.
          05 FILLER PIC X(11) VALUE 'IMPORTE'.

       01 WS-LINEA-MOV.
          05 L-FECHA PIC X(10).
          05 FILLER PIC X(2) VALUE SPACES.
          05 L-CONCEPTO PIC X(20).
          05 FILLER PIC X(2) VALUE SPACES.
          05 L-REFERENCIA PIC X(10).
          05 FILLER PIC X(2) VALUE SPACES.
          05 L-TIPO PIC X(8).
          05 FILLER PIC X(2) VALUE SPACES.
          05 L-IMPORTE  PIC Z(9).Z(2).

       PROCEDURE DIVISION.

           IF EIBCALEN = 0
              MOVE LOW-VALUES TO CLIMAP1O
              PERFORM MAPA-MAPONLY
              PERFORM RETORNO-TRANS
              GOBACK
           END-IF.

           EVALUATE TRUE
                WHEN EIBAID = DFHPF3
                     MOVE WS-FIN TO MENSAJEO
                     PERFORM MAPA-DATAONLY
                     PERFORM FIN-TRANS
                WHEN EIBAID = DFHPF4
                     PERFORM ACTUALIZAR
                WHEN EIBAID = DFHPF5
                     PERFORM TRANSACCION
                WHEN EIBAID = DFHPF7
                     PERFORM RETROCEDER
                WHEN EIBAID = DFHPF8
                     PERFORM AVANZAR
                WHEN EIBAID = DFHPF12
                     MOVE 0 TO WS-FLAG
                     MOVE LOW-VALUES TO CLIMAP1O
                     PERFORM MAPA-MAPONLY
                     PERFORM RETORNO-TRANS
                WHEN OTHER
                     CONTINUE
           END-EVALUATE.

           PERFORM MAPA-RECEIVE.

           IF WS-RESP = DFHRESP(MAPFAIL)
              PERFORM  MAPA-FALLO
              GOBACK
           ELSE
              PERFORM MAPA-OK
              GOBACK
           END-IF.

      *---------------------------------------------------------
       FIN-TRANS.
      *---------------------------------------------------------
           EXEC CICS RETURN
                TRANSID(' ')
           END-EXEC.
      *---------------------------------------------------------
       RETORNO-TRANS.
      *---------------------------------------------------------
           EXEC CICS RETURN
                TRANSID(EIBTRNID)
                COMMAREA(WS-COMMAREA)
                LENGTH(LENGTH OF WS-COMMAREA)
           END-EXEC.
      *---------------------------------------------------------
       MAPA-RECEIVE.
      *---------------------------------------------------------
           EXEC CICS RECEIVE
                MAPSET('CLIMAP')
                MAP('CLIMAP1')
                INTO(CLIMAP1I)
                RESP(WS-RESP)
           END-EXEC.
      *---------------------------------------------------------
       MAPA-MAPONLY.
      *---------------------------------------------------------
           EXEC CICS SEND
                MAPSET('CLIMAP')
                MAP('CLIMAP1')
                MAPONLY
                ERASE
                FREEKB
           END-EXEC.
      *---------------------------------------------------------
       MAPA-DATAONLY.
      *---------------------------------------------------------
           EXEC CICS SEND
                MAPSET('CLIMAP')
                MAP('CLIMAP1')
                DATAONLY
                FREEKB
           END-EXEC.

      *---------------------------------------------------------
       MAPA-OK.
      *---------------------------------------------------------
           IF CUENTAO IS NUMERIC

               MOVE CUENTAO TO WS-CUENTA
               MOVE WS-CUENTA TO TC-CUENTA

               IF WS-CUENTA > 0

                  EXEC SQL
                       SELECT *
                             INTO :TC-CUENTA,
                                  :TC-NOMBRE,
                                  :TC-DIRECCION,
                                  :TC-POBLACION,
                                  :TC-CP,
                                  :TC-CIUDAD,
                                  :TC-TELEFONO,
                                  :TC-SALDO,
                                  :TC-ULTMOV,
                                  :TC-VIGENTE
                       FROM CLIENTES WHERE CUENTA = :TC-CUENTA
                  END-EXEC

                  MOVE 0 TO WS-FLAG
                  MOVE 0 TO WS-FLAG-TR
                  MOVE 1 TO PAGINA-ACTUAL

                  IF SQLCODE = 0

                     MOVE WS-MENSAJE TO MENSAJEO
                     MOVE WS-PROT TO CUENTAA
                     MOVE 1 TO WS-FLAG

                     MOVE TC-NOMBRE TO NOMBREO
                     MOVE TC-DIRECCION TO DIRO
                     MOVE TC-POBLACION TO POBLAO
                     MOVE TC-CP TO CPOSTO
                     MOVE TC-CIUDAD TO CIUDADO
                     MOVE TC-TELEFONO TO TELEFO
                     MOVE TC-SALDO TO SALDO
                     MOVE SALDO TO SALDOO
                     MOVE TC-ULTMOV TO ULTMOVO
                     MOVE TC-VIGENTE TO VIGENTEO

                     EXEC CICS SEND
                        MAPSET('CLIMAP')
                        MAP('CLIMAP2')
                        MAPONLY
                        FREEKB
                     END-EXEC

                     EXEC CICS SEND
                       MAPSET('CLIMAP')
                       MAP('CLIMAP2')
                       DATAONLY
                       FREEKB
                     END-EXEC

                  END-IF

                  IF SQLCODE = 100
                    MOVE "CUENTA NO ENCONTRADA" TO MENSAJEO
                  END-IF

                  IF SQLCODE < 0

                     INITIALIZE MENSAJEO
                     MOVE SQLCODE TO WS-RESP-DIS
                     MOVE EIBTRNID TO WS-TRANSACCION
                     MOVE "DATABASE" TO WS-RECURSO

                     EXEC CICS XCTL
                          PROGRAM('PROERROR')
                          COMMAREA(WS-ERRORES)
                          LENGTH(LENGTH OF WS-ERRORES)
                     END-EXEC

                  END-IF
               ELSE
                  MOVE "CUENTA INVALIDA" TO MENSAJEO
               END-IF
           ELSE
               IF WS-FLAG = 1
                   CONTINUE
               ELSE
                   MOVE "CUENTA INVALIDA" TO MENSAJEO
               END-IF
           END-IF.

           MOVE LOW-VALUES TO CUENTAO.
           PERFORM MAPA-DATAONLY.
           PERFORM RETORNO-TRANS.

      *---------------------------------------------------------
       MAPA-FALLO.
      *---------------------------------------------------------
           MOVE "OPCION INVALIDA" TO MENSAJEO.

           PERFORM MAPA-DATAONLY.
           PERFORM RETORNO-TRANS.

      *---------------------------------------------------------
       ACTUALIZAR.
      *---------------------------------------------------------
           IF WS-FLAG = 1 AND WS-FLAG-TR = 0

              MOVE WS-CUENTA TO WS-CUENTA-ACT

              EXEC CICS LINK
                  PROGRAM('MUPDATE')
                  COMMAREA(WS-COMMAREA-ACT)
                  LENGTH(LENGTH OF WS-COMMAREA-ACT)
                  RESP(WS-RESP)
              END-EXEC

              IF WS-RESP = DFHRESP(NORMAL)
                MOVE WS-MENSAJE-ACT TO MENSAJEO
              ELSE
                MOVE "MODULO NO ENCONTRADO" TO MENSAJEO
              END-IF

           ELSE
              MOVE "OPCION NO VALIDA" TO MENSAJEO
           END-IF.

           PERFORM MAPA-DATAONLY.
           PERFORM RETORNO-TRANS.

      *----------------------------------------------------------
       TRANSACCION.
      *----------------------------------------------------------
           IF WS-FLAG = 1

      * OPCIONES
             MOVE 1 TO WS-FLAG-TR
             MOVE "F3=SALIR   F7=RETROCEDER" TO MSG1O
             MOVE "F8=AVANZAR    F12=LIMPIAR PANTALLA" TO MSG2O

      * ENCABEZADO
              MOVE WS-TITULO-MOV TO MOVTOO(1)
              MOVE 2 TO I
              PERFORM UNTIL I > 15
                MOVE SPACES TO MOVTOO(I)
                ADD 1 TO I
              END-PERFORM

      * TOTAL DE REGISTROS

              EXEC SQL
                   SELECT COUNT(*)
                   INTO :REGISTROS
                   FROM MOVIMIENTOS
                   WHERE CLIENTE = :TC-CUENTA
              END-EXEC

      * ESTABLECER PAGINACION
              COMPUTE PAGINAS-COMPLETAS = REGISTROS / REGISTROS-PAGINA
              COMPUTE ULTIMA-PAGINA =
                       FUNCTION MOD(REGISTROS, REGISTROS-PAGINA)

               IF ULTIMA-PAGINA > 0
                  COMPUTE TOTAL-PAGINAS = PAGINAS-COMPLETAS + 1
               ELSE
                  COMPUTE TOTAL-PAGINAS  = PAGINAS-COMPLETAS
               END-IF

      * PAGINA

              COMPUTE PAGINA-ACTUAL =  PAGINA-ACTUAL - 1
              COMPUTE REGISTRO-ACTUAL = PAGINA-ACTUAL * REGISTROS-PAGINA

              EXEC SQL
                  DECLARE CSR-MOVIMIENTOS CURSOR FOR

                            SELECT * FROM MOVIMIENTOS
                            WHERE CLIENTE = :TC-CUENTA
                            AND CODIGO > :REGISTRO-ACTUAL
                            FETCH FIRST 3 ROWS ONLY
              END-EXEC

              EXEC SQL OPEN CSR-MOVIMIENTOS END-EXEC

              ADD 1 TO PAGINA-ACTUAL
              MOVE 1 TO I

              PERFORM UNTIL SQLCODE NOT = 0

                  EXEC SQL
                       FETCH CSR-MOVIMIENTOS
                             INTO :TM-CODIGO,
                                  :TM-FECHA,
                                  :TM-CONCEPTO,
                                  :TM-REFERENCIA,
                                  :TM-TIPO,
                                  :TM-IMPORTE,
                                  :TM-CLIENTE
                  END-EXEC

                  IF SQLCODE = 0

                     MOVE TM-FECHA TO L-FECHA
                     MOVE TM-CONCEPTO TO L-CONCEPTO
                     MOVE TM-REFERENCIA TO L-REFERENCIA
                     MOVE TM-TIPO TO L-TIPO
                     MOVE TM-IMPORTE TO L-IMPORTE

                     COMPUTE EXPR =  I + 1

                     MOVE WS-LINEA-MOV TO MOVTOO(EXPR)
                  END-IF

                  ADD 1 TO I

               END-PERFORM

               EXEC SQL CLOSE CSR-MOVIMIENTOS END-EXEC

      * ENVIAR MAPA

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
               END-EXEC

           ELSE
                MOVE "OPCION NO VALIDA" TO MENSAJEO
           END-IF.

           PERFORM MAPA-DATAONLY.
           PERFORM RETORNO-TRANS.

      *----------------------------------------------------------
       AVANZAR.
      *----------------------------------------------------------
           IF WS-FLAG = 1 AND WS-FLAG-TR = 1
             IF PAGINA-ACTUAL < TOTAL-PAGINAS
                ADD 1 TO PAGINA-ACTUAL

                INITIALIZE MENSAJEO
                STRING
                   PAGINA-ACTUAL DELIMITED BY SIZE
                   " DE " DELIMITED BY SIZE
                   TOTAL-PAGINAS DELIMITED BY SIZE
                   INTO MENSAJEO
                END-STRING

                PERFORM TRANSACCION
             END-IF
           END-IF.

           PERFORM MAPA-DATAONLY.
           PERFORM RETORNO-TRANS.

      *----------------------------------------------------------
       RETROCEDER.
      *----------------------------------------------------------
           IF WS-FLAG = 1 AND WS-FLAG-TR = 1
              IF  PAGINA-ACTUAL > 1
                  SUBTRACT 1 FROM PAGINA-ACTUAL

                  INITIALIZE MENSAJEO
                  STRING
                     PAGINA-ACTUAL DELIMITED BY SIZE
                     " DE " DELIMITED BY SIZE
                     TOTAL-PAGINAS DELIMITED BY SIZE
                     INTO MENSAJEO
                  END-STRING

                  PERFORM TRANSACCION
              END-IF
           END-IF

           PERFORM MAPA-DATAONLY.
           PERFORM RETORNO-TRANS.

