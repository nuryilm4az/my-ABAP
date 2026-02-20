
*CLASS lhc_ZI_NY_COURSE DEFINITION INHERITING FROM cl_abap_behavior_handler.
*  PRIVATE SECTION.
**    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
**      IMPORTING keys REQUEST requested_authorizations FOR Courses
**      RESULT result.
*ENDCLASS.
*
*
*CLASS lhc_ZI_NY_COURSE IMPLEMENTATION.
**  METHOD get_instance_authorizations.
**
**  result = VALUE #(
**    FOR key IN keys
**    (
**      %tky    = key-%tky
**      %update = if_abap_behv=>mk-on
**      %delete = if_abap_behv=>mk-on
**    )
**  ).
**
**ENDMETHOD.
*
*ENDCLASS.
