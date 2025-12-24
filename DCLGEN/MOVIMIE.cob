      ******************************************************************
      * DCLGEN TABLE(MOVIMIENTOS)                                      *
      *        LIBRARY(FELIX.DB2.DCLGEN(MOVIMIE))                      *
      *        ACTION(REPLACE)                                         *
      *        LANGUAGE(COBOL)                                         *
      *        NAMES(TM-)                                              *
      *        STRUCTURE(TM-MOVIMIENTOS)                               *
      *        QUOTE                                                   *
      *        DBCSDELIM(NO)                                           *
      *        COLSUFFIX(YES)                                          *
      * ... IS THE DCLGEN COMMAND THAT MADE THE FOLLOWING STATEMENTS   *
      ******************************************************************
           EXEC SQL DECLARE MOVIMIENTOS TABLE 
           ( CODIGO                         INTEGER NOT NULL, 
             FECHA                          DATE NOT NULL, 
             CONCEPTO                       CHAR(20) NOT NULL, 
             REFERENCIA                     CHAR(10) NOT NULL, 
             TIPO                           CHAR(8) NOT NULL, 
             IMPORTE                        DECIMAL(11, 2) NOT NULL, 
             CLIENTE                        INTEGER NOT NULL 
           ) END-EXEC. 
      ******************************************************************
      * COBOL DECLARATION FOR TABLE MOVIMIENTOS                        *
      ******************************************************************
       01  TM-MOVIMIENTOS. 
           10 TM-CODIGO            PIC S9(9) USAGE COMP. 
           10 TM-FECHA             PIC X(10). 
           10 TM-CONCEPTO          PIC X(20). 
           10 TM-REFERENCIA        PIC X(10). 
           10 TM-TIPO              PIC X(8). 
           10 TM-IMPORTE           PIC S9(9)V9(2) USAGE COMP-3. 
           10 TM-CLIENTE           PIC S9(9) USAGE COMP. 
      ******************************************************************
      * THE NUMBER OF COLUMNS DESCRIBED BY THIS DECLARATION IS 7       *
      ******************************************************************
