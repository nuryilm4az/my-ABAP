*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZCOURSE.........................................*
DATA:  BEGIN OF STATUS_ZCOURSE                       .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZCOURSE                       .
CONTROLS: TCTRL_ZCOURSE
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZCOURSE                       .
TABLES: ZCOURSE                        .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
