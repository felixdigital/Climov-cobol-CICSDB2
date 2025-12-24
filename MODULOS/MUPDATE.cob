       IDENTIFICATION DIVISION.
       PROGRAM-ID. MUPDATE.

       ENVIRONMENT DIVISION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * SQLDA,SQLCA Y DCLGEN
           EXEC SQL INCLUDE SQLDA END-EXEC.
           EXEC SQL INCLUDE SQLCA END-EXEC.
           EXEC SQL INCLUDE CLIENTES END-EXEC.

      *COPY DEL MAPA
       COPY CLIMAP.

      *RESPUESTA MAPA
       01 WS-RESP PIC S9(8) COMP.

       LINKAGE SECTION.
       01 DFHCOMMAREA.
          05 MENSAJE PIC X(30).
          05 CUENTA PIC 9(5).

       PROCEDURE DIVISION.

           EXEC CICS RECEIVE
                MAPSET('CLIMAP')
                MAP('CLIMAP2')
                INTO(CLIMAP2I)
                RESP(WS-RESP)
           END-EXEC.

           IF WS-RESP = DFHRESP(NORMAL)

              MOVE CUENTA TO TC-CUENTA

              EXEC SQL
                   SELECT NOMBRE,
                            DIRECCION,
                            POBLACION,
                            CP,
                            CIUDAD,
                            TELEFONO
                   INTO :TC-NOMBRE,
                            :TC-DIRECCION,
                            :TC-POBLACION,
                            :TC-CP,
                            :TC-CIUDAD,
                            :TC-TELEFONO
                   FROM CLIENTES
                   WHERE CUENTA = :TC-CUENTA
              END-EXEC

              IF NOMBREL > 0  AND NOMBREI NOT = SPACES
                 MOVE NOMBREI TO TC-NOMBRE
              END-IF

              IF DIRL > 0  AND DIRI NOT = SPACES
                 MOVE DIRI TO TC-DIRECCION
              END-IF

              IF POBLAL > 0  AND POBLAI NOT = SPACES
                 MOVE POBLAI TO TC-POBLACION
              END-IF

              IF CPOSTL > 0   AND CPOSTI NOT = SPACES
                 MOVE CPOSTI TO TC-CP
              END-IF

              IF CIUDADL > 0  AND CIUDADI NOT = SPACES
                 MOVE CIUDADI TO TC-CIUDAD
              END-IF

              IF TELEFL > 0  AND TELEFI NOT = SPACES
                 MOVE TELEFI TO TC-TELEFONO
              END-IF

              EXEC SQL
                   UPDATE CLIENTES
                          SET NOMBRE = :TC-NOMBRE,
                              DIRECCION = :TC-DIRECCION,
                              POBLACION = :TC-POBLACION,
                              CP = :TC-CP,
                              CIUDAD = :TC-CIUDAD,
                              TELEFONO = : TC-TELEFONO
                          WHERE CUENTA = :TC-CUENTA
              END-EXEC

              IF SQLCODE = 0
                 MOVE "REGISTRO ACTUALIZADO" TO MENSAJE
              ELSE
                 MOVE SQLCODE TO MENSAJE
              END-IF

           ELSE

             MOVE "REGISTRO SIN CAMBIOS" TO MENSAJE

           END-IF.

           GOBACK.

       END PROGRAM MUPDATE.
