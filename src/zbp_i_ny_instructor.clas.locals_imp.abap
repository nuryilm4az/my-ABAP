CLASS lhc_ZI_NY_INSTRUCTOR DEFINITION
  INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations
      FOR INSTANCE AUTHORIZATION
      IMPORTING
        keys REQUEST requested_authorizations
      FOR Instructor
      RESULT result.
ENDCLASS.

CLASS lhc_ZI_NY_INSTRUCTOR IMPLEMENTATION.

  METHOD get_instance_authorizations.

    "Başlangıç için: herkes update & delete yapabilsin
    result = VALUE #(
      FOR key IN keys
      (
        %tky    = key-%tky
        %update = if_abap_behv=>mk-on
        %delete = if_abap_behv=>mk-on
      )
    ).

  ENDMETHOD.

ENDCLASS.
