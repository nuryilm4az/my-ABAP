*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZINSTRUCTOR.....................................*
DATA:  BEGIN OF STATUS_ZINSTRUCTOR                   .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZINSTRUCTOR                   .
CONTROLS: TCTRL_ZINSTRUCTOR
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZINSTRUCTOR                   .
TABLES: ZINSTRUCTOR                    .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
