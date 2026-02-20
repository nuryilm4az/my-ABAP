class ZCL_NY_FEEDER_PLANT2CREASON definition
  public
  final
  create public .

public section.

  interfaces IF_FPM_GUIBB .
  interfaces IF_FPM_GUIBB_FORM .

  types:
    BEGIN OF ty_s_reason ,
        sel_plnt    TYPE zplant_reason_de,
        usmd_reason TYPE usmd_reason,
      END OF ty_s_reason .
  types:
    ty_t_reason TYPE STANDARD TABLE OF ty_s_reason .

  data ADD_EVENT type ABAP_BOOL .
  class-data GT_RESULT type TY_T_REASON .

  methods GET_REASON_FROM_BRF
    importing
      !IV_PLANT type ZPLANT_REASON_DE optional
      !IV_CR_TYPE type USMD_CREQUEST_TYPE
    exporting
      !ET_REASON type TY_T_REASON
      !EV_REASON type USMD_REASON .
protected section.
private section.
ENDCLASS.



CLASS ZCL_NY_FEEDER_PLANT2CREASON IMPLEMENTATION.


  METHOD get_reason_from_brf.
    CONSTANTS:lv_function_id TYPE if_fdt_types=>id VALUE '000C292C36471FE183972050411D9155'.
    DATA:lv_timestamp          TYPE timestamp,
         lt_name_value         TYPE abap_parmbind_tab,
         ls_name_value         TYPE abap_parmbind,
         lr_data               TYPE REF TO data,
         lx_fdt                TYPE REF TO cx_fdt,
         la_usmd_crequest_type TYPE if_fdt_types=>element_text.
    FIELD-SYMBOLS <la_any> TYPE any.
****************************************************************************************************
* All method calls within one processing cycle calling the same function must use the same timestamp.
* For subsequent calls of the same function, we recommend to use the same timestamp for all calls.
* This is to improve the system performance.
****************************************************************************************************
* If you are using structures or tables without DDIC binding, you have to declare the respective types
* by yourself. Insert the according data type at the respective source code line.
****************************************************************************************************
    GET TIME STAMP FIELD lv_timestamp.
****************************************************************************************************
* Process a function without recording trace data, passing context data objects via a name/value table.
****************************************************************************************************
* Prepare function processing:
****************************************************************************************************
    ls_name_value-name = 'USMD_CREQUEST_TYPE'.
    la_USMD_CREQUEST_TYPE = iv_cr_type.
    GET REFERENCE OF la_USMD_CREQUEST_TYPE INTO lr_data.
    ls_name_value-value = lr_data.
    INSERT ls_name_value INTO TABLE lt_name_value.
    CLEAR ls_name_value.
****************************************************************************************************
* Create the data to store the result value after processing the function
* You can skip the following call, if you already have
* a variable for the result. Please replace also the parameter
* EA_RESULT in the method call CL_FDT_FUNCTION_PROCESS=>PROCESS
* with the desired variable.
****************************************************************************************************
    cl_fdt_function_process=>get_data_object_reference( EXPORTING iv_function_id      = lv_function_id
                                                                  iv_data_object      = '_V_RESULT'
                                                                  iv_timestamp        = lv_timestamp
                                                                  iv_trace_generation = abap_false
                                                        IMPORTING er_data             = lr_data ).
    ASSIGN lr_data->* TO <la_any>.
    TRY.
        cl_fdt_function_process=>process( EXPORTING iv_function_id = lv_function_id
                                                    iv_timestamp   = lv_timestamp
                                          IMPORTING ea_result      = <la_any>
                                          CHANGING  ct_name_value  = lt_name_value ).
      CATCH cx_fdt INTO lx_fdt.
****************************************************************************************************
* You can check CX_FDT->MT_MESSAGE for error handling.
****************************************************************************************************
    ENDTRY.

    et_reason = CORRESPONDING #( <la_any> ).

  ENDMETHOD.


  method IF_FPM_GUIBB_FORM~CHECK_CONFIG.
  endmethod.


  method IF_FPM_GUIBB_FORM~FLUSH.
  endmethod.


  METHOD if_fpm_guibb_form~get_data.

    DATA: ls_data    TYPE zny_s_plant2creason,
          lv_plant   TYPE zplant_reason_de,
          lo_context TYPE REF TO if_usmd_app_context,
          lv_reason  TYPE usmd_reason,
          lv_key     TYPE string,
          ls_result  TYPE ty_s_reason.

    "get the CR Type

    IF io_event->mv_event_id = 'ZSELECT'.

      lo_context = cl_usmd_app_context=>get_context( ).

      IF lo_context IS BOUND.

        lo_context->get_attributes(
          IMPORTING
            ev_crequest_type = DATA(lv_cr_type)
        ).

        "fetch the seleced plant

        MOVE-CORRESPONDING cs_data TO ls_data.

        lv_plant = ls_data-zplant_reason.


        "get brf result table into class attribute.

        IF gt_result IS INITIAL.
          CALL METHOD get_reason_from_brf
            EXPORTING
              iv_cr_type = lv_cr_type                 " Type of Change Request
            IMPORTING
              et_reason  = gt_result.
        ENDIF.

        "fill in the event data with CR reason to be read
        "in CR Header feeder class

        lv_key = CONV string( io_event->mv_event_id ).

        READ TABLE gt_result INTO ls_result WITH KEY sel_plnt = lv_plant.

        io_event->mo_event_data->set_value(
          iv_key   = lv_key
          iv_value = ls_result-usmd_reason
        ).
      ENDIF.
    ENDIF.

  ENDMETHOD.


  method IF_FPM_GUIBB_FORM~GET_DEFAULT_CONFIG.
  endmethod.


  METHOD if_fpm_guibb_form~get_definition.

    DATA ls_action_defn TYPE fpmgb_s_actiondef.

    "add the custom fields to field catalog

    eo_field_catalog ?= cl_abap_structdescr=>describe_by_name( p_name = 'ZNY_S_PLANT2CREASON' ).

    "define a new action that will be triggered by plant selection

    ls_action_defn-enabled = abap_true.
    ls_action_defn-id = 'ZSELECT'.
    ls_action_defn-text = 'ZSELECT'.
    APPEND ls_action_defn TO et_action_definition.

  ENDMETHOD.


  METHOD if_fpm_guibb_form~process_event.

  ENDMETHOD.


  METHOD if_fpm_guibb~get_parameter_list.
  ENDMETHOD.


  method IF_FPM_GUIBB~INITIALIZE.
  endmethod.
ENDCLASS.
