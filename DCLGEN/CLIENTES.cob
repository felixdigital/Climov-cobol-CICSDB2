      ******************************************************************
      * DCLGEN TABLE(CLIENTES)                                         *
      *        LIBRARY(FELIX.DB2.DCLGEN(CLIENTES))                     *
      *        ACTION(REPLACE)                                         *
      *        LANGUAGE(COBOL)                                         *
      *        NAMES(TC-)                                              *
      *        STRUCTURE(TC-CLIENTES)                                  *
      *        QUOTE                                                   *
      *        DBCSDELIM(NO)                                           *
      *        COLSUFFIX(YES)                                          *
      * ... IS THE DCLGEN COMMAND THAT MADE THE FOLLOWING STATEMENTS   *
      ******************************************************************
           EXEC SQL DECLARE CLIENTES TABLE 
           ( CUENTA                         INTEGER NOT NULL, 
             NOMBRE                         CHAR(35) NOT NULL, 
             DIRECCION                      CHAR(35) NOT NULL, 
             POBLACION                      CHAR(25) NOT NULL, 
             CP                             CHAR(5) NOT NULL, 
             CIUDAD                         CHAR(10) NOT NULL, 
             TELEFONO                       CHAR(10) NOT NULL, 
             SALDO                          DECIMAL(14, 2) NOT NULL, 
             ULTMOV                         DATE NOT NULL, 
             VIGENTE                        CHAR(1) NOT NULL 
           ) END-EXEC. 
      ******************************************************************
      * COBOL DECLARATION FOR TABLE CLIENTES                           *
      ******************************************************************
       01  TC-CLIENTES. 
           10 TC-CUENTA            PIC S9(9) USAGE COMP. 
           10 TC-NOMBRE            PIC X(35). 
           10 TC-DIRECCION         PIC X(35). 
           10 TC-POBLACION         PIC X(25). 
           10 TC-CP                PIC X(5). 
           10 TC-CIUDAD            PIC X(10). 
           10 TC-TELEFONO          PIC X(10). 
           10 TC-SALDO             PIC S9(12)V9(2) USAGE COMP-3. 
           10 TC-ULTMOV            PIC X(10). 
           10 TC-VIGENTE           PIC X(1). 
      ******************************************************************
      * THE NUMBER OF COLUMNS DESCRIBED BY THIS DECLARATION IS 10      *
      ******************************************************************
