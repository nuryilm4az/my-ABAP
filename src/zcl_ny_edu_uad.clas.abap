class ZCL_NY_EDU_UAD definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_USMD_SSW_DYNAMIC_AGT_SELECT .

  types:
    BEGIN OF ty_s_dynag ,
        usmd_agent_type  TYPE usmd_agent_type,
        usmd_agent_value TYPE usmd_agent_value,
        usmd_agent_group TYPE usmd_agent_group,
      END OF ty_s_dynag .
  types:
    ty_t_dynag TYPE STANDARD TABLE OF ty_s_dynag .
protected section.
private section.

  methods READ_CR_OBJECTLIST
    importing
      !IO_MODEL type ref to IF_USMD_MODEL_EXT
      !IV_CREQUEST_ID type USMD_CREQUEST
    returning
      value(RT_OBJLIST) type USMD_T_CREQUEST_ENTITY .
  methods READ_INSTRUCTORS
    importing
      !IV_CR_NUMBER type USMD_CREQUEST
    exporting
      !ET_INSTID type ZINST_TABLE
    returning
      value(RT_INSTID) type ZINST_TABLE .
  methods GET_AGENTS_FROM_BRF
    importing
      !IV_CREQUEST_APPSTEP type USMD_CREQUEST_APPSTEP
      !IV_CREQUEST_TYPE type USMD_CREQUEST_TYPE
      !IV_INSTID type ZINSTRUCTORID
    exporting
      !ET_AGENT_VALUES type TY_T_DYNAG .
  methods READ_CREQUEST_DATA
    importing
      !IV_MODEL type USMD_MODEL
      !IV_CR_ID type USMD_CREQUEST
    exporting
      !EO_GOV_API type ref to CL_USMD_GOV_API
    changing
      !CS_CR_ATTRIBUTES type USMD_S_CREQUEST
      !CV_MODEL type USMD_MODEL
      !CV_CR_TYPE_PROCESS type USMD_PROCESS
    returning
      value(RT_CR_DATA) type USMD_TS_ENTITY_DATA_ALL .
*  methods READ_CREQUEST_DATA .
ENDCLASS.



CLASS ZCL_NY_EDU_UAD IMPLEMENTATION.


  METHOD get_agents_from_brf.
    CONSTANTS:lv_function_id TYPE if_fdt_types=>id VALUE '000C292C36471FE0BED7704C3F56D14F'.
    DATA:lv_timestamp             TYPE timestamp,
         lt_name_value            TYPE abap_parmbind_tab,
         ls_name_value            TYPE abap_parmbind,
         lr_data                  TYPE REF TO data,
         lx_fdt                   TYPE REF TO cx_fdt,
         la_usmd_crequest_appstep TYPE if_fdt_types=>element_text,
         la_usmd_crequest_type    TYPE if_fdt_types=>element_text,
         la_zinstructorid         TYPE if_fdt_types=>element_text.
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
    ls_name_value-name = 'USMD_CREQUEST_APPSTEP'.
    la_USMD_CREQUEST_APPSTEP = iv_crequest_appstep.
    GET REFERENCE OF la_USMD_CREQUEST_APPSTEP INTO lr_data.
    ls_name_value-value = lr_data.
    INSERT ls_name_value INTO TABLE lt_name_value.
    CLEAR ls_name_value.
****************************************************************************************************
    ls_name_value-name = 'USMD_CREQUEST_TYPE'.
    la_USMD_CREQUEST_TYPE = iv_crequest_type.
    GET REFERENCE OF la_USMD_CREQUEST_TYPE INTO lr_data.
    ls_name_value-value = lr_data.
    INSERT ls_name_value INTO TABLE lt_name_value.
    CLEAR ls_name_value.
****************************************************************************************************
    ls_name_value-name = 'ZINSTRUCTORID'.
    la_ZINSTRUCTORID = iv_instid.
    GET REFERENCE OF la_ZINSTRUCTORID INTO lr_data.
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

    et_agent_values = CORRESPONDING #(  <la_any> ).

  ENDMETHOD.


METHOD if_usmd_ssw_dynamic_agt_select~get_dynamic_agents.

  TYPES: BEGIN OF type_zinst_user,
           zinstid TYPE zinstructorid,
           agent   TYPE usmd_agent_value,
         END OF type_zinst_user.

  DATA: ls_user_agent_group TYPE usmd_s_user_agent_group.
  DATA: ls_user_agent       TYPE usmd_s_user_agent.
  DATA: ls_material         TYPE /mdgmm/_s_mm_pp_material.
  DATA: it_instid            TYPE zinst_table.
  DATA ls_non_user_agent_group TYPE             usmd_s_non_user_agent_group.
  DATA: lt_instid_user       TYPE STANDARD TABLE OF type_zinst_user.
  DATA: ls_instid_user       TYPE type_zinst_user.
  DATA: ls_message     TYPE usmd_s_message,
        iv_instid      TYPE zinstructorid,
        lt_brf_result  TYPE ty_t_dynag,
        ls_crequest    TYPE usmd_s_crequest,
        lv_model       TYPE usmd_model,
        lv_cr_process  TYPE usmd_process,
        lt_cr_data     TYPE usmd_ts_entity_data_all,
        lt_supp_data   TYPE REF TO data,
        lv_description TYPE usmd_txtlg,
        lv_text        TYPE usmd_txtlg,
        lv_username    TYPE zinstructorid,
        lt_parts       TYPE STANDARD TABLE OF string,
        lv_lines       TYPE i.

  FIELD-SYMBOLS:
    <ls_brf_result> TYPE ty_s_dynag,
    <lt_supp_data>  TYPE SORTED TABLE,
    <ls_supp_data>  TYPE any,
    <lv_fno>        TYPE any..

  IF iv_service_name = 'ZNY_EDU_UAD'.
    .

    CALL METHOD read_instructors
      EXPORTING
        iv_cr_number = iv_cr_number
      IMPORTING
        et_instid    = it_instid.

    cl_usmd_crequest_util=>get_cr_type_by_cr(
      EXPORTING
        i_crequest           = iv_cr_number                 " Change Request
      RECEIVING
        e_cr_type            = DATA(lv_cr_type)                 " Type of Change Request.
).

    CLEAR ct_user_agent_group.

    DESCRIBE TABLE it_instid LINES DATA(instid_line).

*        READ TABLE ct_user_agent_group ASSIGNING FIELD-SYMBOL(<ls_user_agent_group>) WITH KEY step_type = '7'.
*
*        IF <ls_user_agent_group> IS ASSIGNED.
*
*          CLEAR <ls_user_agent_group>-agent_group.
*          CLEAR <ls_user_agent_group>-user_agent.

    IF instid_line EQ 1.

      READ TABLE it_instid INTO DATA(ls_instid) INDEX 1.

      ASSIGN COMPONENT 'zzinstid' OF STRUCTURE ls_instid TO FIELD-SYMBOL(<lv_instid>).
      IF sy-subrc EQ 0 AND <lv_instid> IS ASSIGNED.
        iv_instid = <lv_instid>.
      ENDIF.

      CALL METHOD get_agents_from_brf
        EXPORTING
          iv_crequest_type    = lv_cr_type
          iv_crequest_appstep = cv_new_step
          iv_instid           = iv_instid
        IMPORTING
          et_agent_values     = lt_brf_result.

      CHECK NOT lt_brf_result IS INITIAL.
      ls_user_agent_group-step_type = '7'.
      ls_user_agent_group-agent_group = lt_brf_result[ 1 ]-usmd_agent_group.
      APPEND INITIAL LINE TO ls_user_agent_group-user_agent ASSIGNING FIELD-SYMBOL(<ls_user_agent>).
      IF <ls_user_agent> IS ASSIGNED.
        <ls_user_agent>-user_type = lt_brf_result[ 1 ]-usmd_agent_type.
        <ls_user_agent>-user_value = lt_brf_result[ 1 ]-usmd_agent_value.
        "<ls_user_agent_group>-agent_group = lt_brf_result[ 1 ]-usmd_agent_group.
*        ENDIF.
      ENDIF.
      APPEND ls_user_agent_group TO ct_user_agent_group.
      CLEAR ls_user_agent_group.

      ls_non_user_agent_group-agent_group    = '900'.
      ls_non_user_agent_group-process_pattern = '02'.
      ls_non_user_agent_group-service_name = 'ZNY_SYS_DUMMY_AGENT'.
      APPEND ls_non_user_agent_group TO ct_non_user_agent_group.

    ELSE.

      LOOP AT it_instid INTO ls_instid.

        ASSIGN COMPONENT 'zzinstid' OF STRUCTURE ls_instid TO <lv_instid>.
        IF sy-subrc EQ 0 AND <lv_instid> IS ASSIGNED.
          iv_instid = <lv_instid>.
        ENDIF.

        CALL METHOD get_agents_from_brf
          EXPORTING
            iv_crequest_type    = lv_cr_type
            iv_crequest_appstep = cv_new_step
            iv_instid           = iv_instid
          IMPORTING
            et_agent_values     = lt_brf_result.

        CHECK NOT lt_brf_result IS INITIAL.
        ls_user_agent_group-step_type = '7'.
        ls_user_agent_group-agent_group = lt_brf_result[ 1 ]-usmd_agent_group.
        APPEND INITIAL LINE TO ls_user_agent_group-user_agent ASSIGNING <ls_user_agent>.
        IF <ls_user_agent> IS ASSIGNED.
*        APPEND INITIAL LINE TO <ls_user_agent_group>-user_agent ASSIGNING FIELD-SYMBOL(<ls_user_agent>).
*        IF <ls_user_agent> IS ASSIGNED.
          <ls_user_agent>-user_type = lt_brf_result[ 1 ]-usmd_agent_type.
          <ls_user_agent>-user_value = lt_brf_result[ 1 ]-usmd_agent_value.
          "<ls_user_agent_group>-agent_group = lt_brf_result[ 1 ]-usmd_agent_group.
*        ENDIF.
        ENDIF.
        APPEND ls_user_agent_group TO ct_user_agent_group.
        CLEAR ls_user_agent_group.
      ENDLOOP.
    ENDIF.

  ELSEIF iv_service_name = 'ZNY_EDU_UAD_FU'.

    cl_usmd_crequest_util=>get_model_by_cr(
      EXPORTING
        i_crequest = iv_cr_number
      IMPORTING
        e_model    = DATA(cv_model)
    ).

    CALL METHOD read_crequest_data
      EXPORTING
        iv_model           = cv_model
        iv_cr_id           = iv_cr_number
      CHANGING
        cs_cr_attributes   = ls_crequest
        cv_model           = lv_model
        cv_cr_type_process = lv_cr_process
      RECEIVING
        rt_cr_data         = lt_cr_data.

    CLEAR lv_cr_type.

    cl_usmd_crequest_util=>get_cr_type_by_cr(
  EXPORTING
    i_crequest           = iv_cr_number                 " Change Request
  RECEIVING
    e_cr_type            = lv_cr_type                 " Type of Change Request.
).

    ASSIGN COMPONENT 'USMD_CREQ_TEXT' OF STRUCTURE ls_crequest TO FIELD-SYMBOL(<lv_text>).

    lv_text = <lv_text>.

    SPLIT lv_text AT space INTO TABLE lt_parts.
    DELETE lt_parts WHERE table_line IS INITIAL.

*          DESCRIBE TABLE lt_parts LINES lv_lines.

*          IF lv_lines > 0.
    READ TABLE lt_parts INDEX 11 INTO lv_username.
*          ENDIF.

    CALL METHOD get_agents_from_brf
      EXPORTING
        iv_crequest_type    = lv_cr_type
        iv_crequest_appstep = cv_new_step
        iv_instid           = lv_username
      IMPORTING
        et_agent_values     = lt_brf_result.

    CLEAR ct_user_agent_group.
    CHECK NOT lt_brf_result IS INITIAL.
    ls_user_agent_group-step_type = '2'.
    ls_user_agent_group-agent_group = lt_brf_result[ 1 ]-usmd_agent_group.
    APPEND INITIAL LINE TO ls_user_agent_group-user_agent ASSIGNING <ls_user_agent>.
    IF <ls_user_agent> IS ASSIGNED.
*        APPEND INITIAL LINE TO <ls_user_agent_group>-user_agent ASSIGNING FIELD-SYMBOL(<ls_user_agent>).
*        IF <ls_user_agent> IS ASSIGNED.
      <ls_user_agent>-user_type = lt_brf_result[ 1 ]-usmd_agent_type.
      <ls_user_agent>-user_value = lt_brf_result[ 1 ]-usmd_agent_value.
      "<ls_user_agent_group>-agent_group = lt_brf_result[ 1 ]-usmd_agent_group.
*        ENDIF.
    ENDIF.
    APPEND ls_user_agent_group TO ct_user_agent_group.
    CLEAR ls_user_agent_group.
  ENDIF.

ENDMETHOD.


  METHOD read_crequest_data.

    DATA: lo_gov_api   TYPE REF TO if_usmd_gov_api,
          lo_cx_root   TYPE REF TO cx_root,
          lv_exception TYPE        string.

    cl_usmd_gov_api=>get_instance(
           EXPORTING
             iv_model_name = iv_model
           RECEIVING
             ro_gov_api    = lo_gov_api
         ).

    IF lo_gov_api IS BOUND.
      lo_gov_api->if_usmd_gov_api_cr_data~get_crequest_data(
        EXPORTING
          iv_crequest_id          = iv_cr_id
        IMPORTING
          et_entity_data_inactive = rt_cr_data
      ).

      cs_cr_attributes = lo_gov_api->if_usmd_gov_api_cr_data~get_crequest_attributes( iv_crequest_id = iv_cr_id  ).

    ENDIF.
  ENDMETHOD.


  METHOD read_cr_objectlist.
    DATA lt_sel  TYPE usmd_ts_sel.
    DATA ls_sel  TYPE usmd_s_sel.

    ls_sel-sign      = 'I'.
    ls_sel-option    = 'EQ'.
    ls_sel-fieldname = usmd0_cs_fld-crequest.
    ls_sel-low       = iv_crequest_id.
    INSERT ls_sel INTO TABLE lt_sel.

    CALL METHOD io_model->read_char_value
      EXPORTING
        i_fieldname       = usmd0_cs_fld-crequest
        it_sel            = lt_sel
        if_use_edtn_slice = abap_false
      IMPORTING
        et_data           = rt_objlist.
  ENDMETHOD.


  METHOD read_instructors.
    DATA:
      lr_model       TYPE REF TO if_usmd_model_ext,
      lt_sel         TYPE usmd_ts_sel,
      ls_sel         TYPE usmd_s_sel,
      lv_werks       TYPE zinstructorid,
      lt_data_entity TYPE usmd_ts_data_entity,
      ls_data_entity TYPE LINE OF usmd_ts_data_entity,
      lr_data        TYPE REF TO data.

    FIELD-SYMBOLS:
      <lt_data> TYPE SORTED TABLE,
      <ls_data> TYPE any.

    CALL METHOD cl_usmd_model_ext=>get_instance
      EXPORTING
        i_usmd_model = if_mdg_bp_constants=>gc_bp_model
      IMPORTING
        eo_instance  = lr_model.

    CALL METHOD lr_model->create_data_reference
      EXPORTING
        i_fieldname = 'BP_HEADER'
        i_struct    = lr_model->gc_struct_key_attr
        if_table    = abap_true
        i_tabtype   = lr_model->gc_tabtype_sorted
      IMPORTING
        er_data     = lr_data.

    ASSIGN lr_data->* TO <lt_data>.

    CLEAR lt_sel.
    ls_sel-fieldname = if_mdg_bp_constants=>gc_bp_model_entity-bp.
    ls_sel-sign   = 'I'.
    ls_sel-option = 'EQ'.
    .
    INSERT ls_sel INTO TABLE lt_sel.
    ls_sel-fieldname = usmd0_cs_fld-crequest.
    ls_sel-low       = iv_cr_number.
    INSERT ls_sel INTO TABLE lt_sel.
    CALL METHOD lr_model->read_char_value
      EXPORTING
        i_fieldname       = 'BP_HEADER'
        it_sel            = lt_sel
        i_readmode        = if_usmd_model_ext=>gc_readmode_default
        if_use_edtn_slice = abap_false
      IMPORTING
        et_data           = <lt_data>.

    CALL METHOD lr_model->read_entity_data_all
      EXPORTING
        i_fieldname    = 'BP_HEADER'
        if_active      = ' '
        i_crequest     = iv_cr_number
      IMPORTING
        et_data_entity = lt_data_entity.

    LOOP AT lt_data_entity INTO ls_data_entity WHERE usmd_entity_cont = 'ZNYCOURSE'.
      ASSIGN ls_data_entity-r_t_data->* TO <lt_data>.
      LOOP AT <lt_data> ASSIGNING <ls_data>.             "#EC CI_NESTED
        ASSIGN COMPONENT 'ZZINSTID' OF STRUCTURE <ls_data> TO FIELD-SYMBOL(<any>).
        APPEND <any> TO et_instid.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
