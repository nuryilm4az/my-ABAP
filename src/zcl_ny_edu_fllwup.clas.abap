class ZCL_NY_EDU_FLLWUP definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_USMD_SSW_SYST_METHOD_CALLER .

  methods CREATE_CREQUEST
    importing
      !IV_BP_HEADER type BU_PARTNER
      !IT_ZNYCOURSE type ZNY_T_ZNYCOURSE
      !IV_CR_NUMBER type USMD_CREQUEST
    exporting
      !EV_CREQUEST type USMD_CREQUEST .
  PROTECTED SECTION.
private section.

  methods READ_ZNYCOURSE
    importing
      !IV_CR_NUMBER type USMD_CREQUEST
      !EV_BP_HEADER type BU_PARTNER
    returning
      value(RT_ZNYCOURSE) type ZNY_T_ZNYCOURSE .
  methods READ_BP_HEADER
    importing
      !IV_CR_NUMBER type USMD_CREQUEST
      !IO_MODEL type ref to IF_USMD_MODEL_EXT
    exporting
      !EV_BP_HEADER type BU_PARTNER .
ENDCLASS.



CLASS ZCL_NY_EDU_FLLWUP IMPLEMENTATION.


  METHOD create_crequest.
    DATA:
      lo_gov_api           TYPE REF TO if_usmd_gov_api,
      lv_crequest_id       TYPE usmd_crequest,              "Change Request ID
      lr_bp_key_str        TYPE REF TO data,                "Entity Carrier - key structure
      lr_bp_key_tab        TYPE REF TO data,                "Entity Carrier - key table
      lr_bp_data_str       TYPE REF TO data,
      lr_bp_data_tab       TYPE REF TO data,
      lr_znyedu_key_str    TYPE REF TO data,
      lr_znyedu_key_tab    TYPE REF TO data,
      lr_znycourse_key_str TYPE REF TO data,
      lr_znycourse_key_tab TYPE REF TO data,
      ls_entity            TYPE usmd_gov_api_s_ent_tabl,
      lt_entity            TYPE usmd_gov_api_ts_ent_tabl,
      lv_timestamp         TYPE timestamp,
      lt_messages          TYPE usmd_t_message,
      lv_description       TYPE usmd_txtlg,
      lt_znyedu            TYPE ztny_znyedu.


    FIELD-SYMBOLS:
      <ls_bp_key>        TYPE any,
      <lt_bp_key>        TYPE ANY TABLE,
      <ls_bp_data>       TYPE any,
      <lt_bp_data>       TYPE ANY TABLE,
      <lt_znyedu_key>    TYPE ANY TABLE,
      <lt_znycourse_key> TYPE ANY TABLE,
      <ls_znyedu_key>    TYPE any,
      <ls_znycourse_key> TYPE any,
      <value>            TYPE any,
      <valuem>           TYPE any,
      <instid>           TYPE any,
      <courseid>         TYPE any,
      <moduleid>         TYPE any.

*--------Getting MDG Governance API-------------

    TRY.
        lo_gov_api = cl_usmd_gov_api=>get_instance( iv_model_name = 'BP' ).
        lo_gov_api->refresh_buffers( ).
      CATCH cx_usmd_gov_api_core_error cx_usmd_gov_api.
    ENDTRY.

*--------Getting key and attribute structure reference of BP_HEADER-------------

    TRY.
        lo_gov_api->create_data_reference(
         EXPORTING iv_entity_name = 'BP_HEADER'
         iv_struct = lo_gov_api->gc_struct_key
         IMPORTING er_structure = lr_bp_key_str
         er_table = lr_bp_key_tab ).

      CATCH cx_usmd_gov_api_entity_lock cx_usmd_gov_api cx_usmd_cr_root_no_cr_typ_4_cr.
    ENDTRY.

    TRY.
        lo_gov_api->create_data_reference(
         EXPORTING iv_entity_name = 'BP_HEADER'
         iv_struct = lo_gov_api->gc_struct_key_attr
         IMPORTING er_structure = lr_bp_data_str
         er_table = lr_bp_data_tab ).
      CATCH  cx_usmd_gov_api_entity_lock cx_usmd_gov_api cx_usmd_cr_root_no_cr_typ_4_cr.
    ENDTRY.

    ASSIGN lr_bp_key_str->*  TO <ls_bp_key>.
    ASSIGN lr_bp_key_tab->*  TO <lt_bp_key>.
    ASSIGN lr_bp_data_str->* TO <ls_bp_data>.
    ASSIGN lr_bp_data_tab->* TO <lt_bp_data>.


    ASSIGN COMPONENT 'BP_HEADER' OF STRUCTURE <ls_bp_key> TO <value>.
    IF sy-subrc EQ 0.
      <value> = iv_bp_header.
    ENDIF.
    INSERT <ls_bp_key> INTO TABLE <lt_bp_key>.


*--------Creating one follow-up per ModuleID-------------

    LOOP AT it_znycourse INTO DATA(ls_znycourse).

      lv_description = `FU CR For Course ` && |{ ls_znycourse-courseid }| &&  ` For Module ` && |{ ls_znycourse-moduleid }| &&  ` As Instructor ` && |{ ls_znycourse-instructorid }|.

      lv_crequest_id = lo_gov_api->create_crequest(
                           iv_crequest_type = 'ZNYFU2'
                           iv_description   = lv_description ).

      lo_gov_api->enqueue_crequest(
        EXPORTING
          iv_crequest_id =  lv_crequest_id ).

*--------Enqueue BP_HEADER-------------

      lo_gov_api->enqueue_entity(
        EXPORTING
          iv_crequest_id = lv_crequest_id                 " Change Request
          iv_entity_name = 'BP_HEADER'                 " Entity Type of Storage and Use Type 1
          it_data        = <lt_bp_key> ).

*--------Creating key reference for ZNYEDU------------

      lo_gov_api->create_data_reference(
        EXPORTING
          iv_entity_name = 'ZNYEDU'                 " Entity Type
          iv_struct      = lo_gov_api->gc_struct_key_attr                                " Type of Data Structure

        IMPORTING
          er_structure   = lr_znyedu_key_str                                     " Structure
          er_table       = lr_znyedu_key_tab ).

      ASSIGN lr_znyedu_key_str->* TO <ls_znyedu_key>.
      ASSIGN lr_znyedu_key_tab->* TO <lt_znyedu_key>.

*--------Creating key reference for ZNYCOURSE------------

      lo_gov_api->create_data_reference(
       EXPORTING
        iv_entity_name = 'ZNYCOURSE'                 " Entity Type
        iv_struct      = lo_gov_api->gc_struct_key_attr                                " Type of Data Structure

        IMPORTING
        er_structure   = lr_znycourse_key_str                                     " Structure
        er_table       = lr_znycourse_key_tab                               " Sorted Table (Unique key)
        ).
      ASSIGN lr_znycourse_key_str->* TO <ls_znycourse_key>.
      ASSIGN lr_znycourse_key_tab->* TO <lt_znycourse_key>.

*--------Filling znyedu key table-------------

      ASSIGN COMPONENT 'BP_HEADER' OF STRUCTURE <ls_znyedu_key> TO <valuem>.
      IF sy-subrc EQ 0. <valuem> = iv_bp_header. ENDIF.
      ASSIGN COMPONENT 'ZCRSID' OF STRUCTURE <ls_znyedu_key> TO <courseid>.
      IF sy-subrc EQ 0.
        <courseid> = ls_znycourse-courseid.
      ENDIF.
      INSERT <ls_znyedu_key> INTO TABLE <lt_znyedu_key>.

      CLEAR <courseid>.
      CLEAR <valuem>.

*--------Filling znycourse key table-------------

      ASSIGN COMPONENT 'BP_HEADER' OF STRUCTURE <ls_znycourse_key> TO <valuem>.
      IF sy-subrc EQ 0. <valuem> = iv_bp_header. ENDIF.
      ASSIGN COMPONENT 'ZCRSID' OF STRUCTURE <ls_znycourse_key> TO <courseid>.
      ASSIGN COMPONENT 'ZMDLID' OF STRUCTURE <ls_znycourse_key> TO <moduleid>.
      ASSIGN COMPONENT 'ZZINSTID' OF STRUCTURE <ls_znycourse_key> TO <instid>.
      ASSIGN COMPONENT 'ZZINSTNM' OF STRUCTURE <ls_znycourse_key> TO FIELD-SYMBOL(<instnm>).
      ASSIGN COMPONENT 'ZZMDLNM' OF STRUCTURE <ls_znycourse_key> TO FIELD-SYMBOL(<modulename>).
      ASSIGN COMPONENT 'ZZMDLDESC' OF STRUCTURE <ls_znycourse_key> TO FIELD-SYMBOL(<mdldesc>).
      IF <courseid> IS ASSIGNED AND <moduleid> IS ASSIGNED
        AND <instid> IS ASSIGNED AND <instnm> IS ASSIGNED
        AND <modulename> IS ASSIGNED AND <mdldesc> IS ASSIGNED.

        <courseid> = ls_znycourse-courseid.
        <moduleid> = ls_znycourse-moduleid.
        <instid> = ls_znycourse-instructorid.
        <instnm> = ls_znycourse-instructorname.
        <modulename> = ls_znycourse-modulename.
        <mdldesc> = ls_znycourse-description.

      ENDIF.
      INSERT <ls_znycourse_key> INTO TABLE <lt_znycourse_key>.


*      TRY.
*          lo_gov_api->write_entity(
*            EXPORTING
*              iv_crequest_id = lv_crequest_id                 " Change Request
*              iv_entity_name = 'BP_HEADER'                 " Entity Type
*              it_data        = <lt_bp_key>                 " Entity Keys and Attributes
*          ).
*        CATCH cx_usmd_gov_api_entity_write INTO DATA(lt_error_5).
*      ENDTRY.

*--------Writing ZNYEDU data to CR-------------

*      TRY.
*          lo_gov_api->write_entity(
*           EXPORTING
*             iv_crequest_id = lv_crequest_id
*             iv_entity_name = 'ZNYEDU'                 " Entity Type
*             it_data        = <lt_znyedu_key>                 " Entity Keys and Attributes
*         ).
*        CATCH cx_usmd_gov_api_entity_write INTO DATA(lt_error_3).
*      ENDTRY.
*
*      lo_gov_api->save( i_mode = if_usmd_ui_services=>gc_save_mode_draft_no_check ).

*--------Writing ZNYCOURSE data to CR-------------

      TRY.
          lo_gov_api->write_entity(
           EXPORTING
             iv_crequest_id = lv_crequest_id
             iv_entity_name = 'ZNYCOURSE'                 " Entity Type
             it_data        = <lt_znycourse_key>                 " Entity Keys and Attributes
         ).
        CATCH cx_usmd_gov_api_entity_write INTO DATA(lt_error_4).
      ENDTRY.

      lo_gov_api->save( i_mode = if_usmd_ui_services=>gc_save_mode_draft_no_check ).

*--------Writing BP_HEADER Data to CR-------------

*      TRY.
*          lo_gov_api->write_entity(
*            EXPORTING
*              iv_crequest_id = lv_crequest_id                 " Change Request
*              iv_entity_name = 'BP_HEADER'                 " Entity Type
*              it_data        = <lt_bp_key>                 " Entity Keys and Attributes
*          ).
*        CATCH cx_usmd_gov_api_entity_write INTO DATA(lt_error_5).
*      ENDTRY.
*
*      TRY.
*          lo_gov_api->check_crequest_data( iv_crequest_id = lv_crequest_id  ).
*          ls_entity-entity = 'BP_HEADER'.
*          ls_entity-tabl = lr_bp_key_tab.
*          INSERT ls_entity INTO TABLE lt_entity.
*
*        CATCH cx_usmd_gov_api_core_error cx_usmd_gov_api.
*
*      ENDTRY.
*
*      TRY.
*          lo_gov_api->save( i_mode = if_usmd_ui_services=>gc_save_mode_draft_no_check ).

*--------Unlock-------------

      lo_gov_api->dequeue_entity(
 iv_crequest_id =  lv_crequest_id                " Change Request
 iv_entity_name =  'BP_HEADER'                 " Entity
 it_data        =   <lt_bp_key>

 ).
      lo_gov_api->dequeue_crequest( EXPORTING iv_crequest_id = lv_crequest_id ).

*--------Start Workflow-------------

      TRY.
          lo_gov_api->if_usmd_gov_api_process~start_workflow(
          EXPORTING iv_crequest_id = lv_crequest_id ).
        CATCH cx_usmd_gov_api_core_error INTO DATA(lt_error).

      ENDTRY.

      COMMIT WORK AND WAIT.

      ev_crequest = lv_crequest_id.

    ENDLOOP.
  ENDMETHOD.


  METHOD if_usmd_ssw_syst_method_caller~call_system_method.

    DATA:
      lt_message      TYPE usmd_t_message,
*    lo_gov_api      TYPE REF TO if_usmd_gov_api,
      lo_crequest_api TYPE REF TO if_usmd_crequest_api,
      lt_attribute    TYPE usmd_ts_fieldname,
      ls_attribute    TYPE usmd_fieldname,
      lt_instid       TYPE zinst_table,
      it_znycourse    TYPE zny_t_znycourse,
      ls_znycourse    TYPE zny_t_znycourse,
      lt_instid_dummy TYPE zinst_table,
      lv_bp_header    TYPE bu_partner,
      lr_bp_key_str   TYPE REF TO data,                "Entity Carrier - key structure
      lr_bp_attr_str  TYPE REF TO data,                "Entity Carrier - key structure
      lr_bp_key_tab   TYPE REF TO data,                "Entity Carrier - key table
      lr_bp_attr_tab  TYPE REF TO data,
      ls_entity       TYPE usmd_gov_api_s_ent_tabl,
      lt_entity       TYPE usmd_gov_api_ts_ent_tabl,                "Entity Carrier - key table
      lv_timestamp    TYPE timestamp,
      lt_messages     TYPE usmd_t_message,
      lt_endata       TYPE usmd_ts_entity_data_all,
      lv_description  TYPE usmd_txtlg,
      lo_model        TYPE REF TO if_usmd_model_ext,
      lt_data_entity  TYPE usmd_ts_data_entity,
      ls_data_entity  TYPE LINE OF usmd_ts_data_entity,
      lv_cr_number    TYPE usmd_crequest,
      ls_bpkey        TYPE REF TO data.



*  ls_material     type /mdgmm/_s_mm_pp_material.


    FIELD-SYMBOLS: <lt_data>       TYPE any,
                   <lt_table>      TYPE ANY TABLE,
                   <ls_bp_key>     TYPE any,
                   <lt_bp_key>     TYPE ANY TABLE,
                   <ls_bp_data>    TYPE any,
                   <lt_bp_data>    TYPE ANY TABLE,
                   <lt_znyedu_key> TYPE ANY TABLE,
                   <lt_endata_fld> TYPE ANY TABLE,
                   <fs_t_key>      TYPE ANY TABLE.


    CLEAR ev_action.
    CLEAR et_message.


    CASE iv_service_name.
      WHEN 'ZNY_EDU_FLLWUP'.

*      cl_usmd_app_context=>get_context( )->get_attributes(
*       IMPORTING
*        ev_crequest_id    =   lv_cr_number
*       ).


        CALL METHOD cl_usmd_model_ext=>get_instance
          EXPORTING
            i_usmd_model = if_mdg_bp_constants=>gc_bp_model
          IMPORTING
            eo_instance  = lo_model.

        CALL METHOD read_bp_header
          EXPORTING
            io_model     = lo_model
            iv_cr_number = iv_cr_number
          IMPORTING
            ev_bp_header = lv_bp_header.

        it_znycourse     = me->read_znycourse( iv_cr_number = iv_cr_number
                                       ev_bp_header = lv_bp_header ).

        CALL METHOD create_crequest
          EXPORTING
            iv_bp_header = lv_bp_header
            it_znycourse = it_znycourse
            iv_cr_number = iv_cr_number
          IMPORTING
            ev_crequest  = DATA(lv_crequest).

        IF lt_message[] IS NOT INITIAL.
          et_message[] = lt_message[].
          RETURN.
        ENDIF.
    ENDCASE.

  ENDMETHOD.


  METHOD read_bp_header.

    FIELD-SYMBOLS:
    <lt_data_ent> TYPE ANY TABLE.
    FIELD-SYMBOLS <lt_datas> TYPE ANY TABLE.

    DATA:
    lt_entity_filter TYPE usmd_t_entity.

    CLEAR ev_bp_header.

    cl_usmd_model_ext=>get_instance( EXPORTING i_usmd_model = 'BP'
                                                 IMPORTING eo_instance  = DATA(lo_model2) ).
    IF lo_model2 IS BOUND.
      lo_model2->if_usmd_model_cr_ext~get_cr_objectlist( EXPORTING i_crequest = iv_cr_number
                                                        IMPORTING et_key_all = DATA(lt_key_all) ).
      READ TABLE lt_key_all ASSIGNING FIELD-SYMBOL(<ls_key_all>) WITH KEY entity = 'BP_HEADER' .


      IF <ls_key_all> IS ASSIGNED.
        ASSIGN <ls_key_all>-r_data->* TO <lt_datas>.
        IF sy-subrc EQ 0 AND <lt_datas> IS ASSIGNED.
          LOOP AT <lt_datas> ASSIGNING FIELD-SYMBOL(<ls_data_ent>).
            ASSIGN COMPONENT 'BP_HEADER' OF STRUCTURE <ls_data_ent> TO FIELD-SYMBOL(<lv_bp_header>).
            IF sy-subrc EQ 0 AND <lv_bp_header> IS ASSIGNED.
              ev_bp_header = <lv_bp_header>.
            ENDIF.
          ENDLOOP.
        ENDIF.






      ENDIF.
    ENDIF.


  ENDMETHOD.


  METHOD read_znycourse.
    DATA:
      lo_gov_api       TYPE REF TO if_usmd_gov_api,
      lt_it_key_edu    TYPE SORTED TABLE OF zxx_s_bp_pp_znyedu
                          WITH UNIQUE KEY bp_header zcrsid,
      lt_data_edu      TYPE SORTED TABLE OF zxx_s_bp_pp_znyedu
                          WITH UNIQUE KEY bp_header zcrsid,
      lt_it_key_course TYPE SORTED TABLE OF zxx_s_bp_pp_znycourse
                          WITH UNIQUE KEY bp_header zcrsid zmdlid,
      lt_data_course   TYPE SORTED TABLE OF zxx_s_bp_pp_znycourse
                          WITH UNIQUE KEY bp_header zcrsid zmdlid,
      ls_it_key_edu    LIKE LINE OF lt_it_key_edu,
      ls_it_key_course LIKE LINE OF lt_it_key_course,
      ls_data_edu      LIKE LINE OF lt_data_edu,
      ls_data_course   LIKE LINE OF lt_data_course,
      rs_znycourse     TYPE LINE OF zny_t_znycourse.

    FIELD-SYMBOLS:
      <fs_courseid> TYPE zcourseid,
      <fs_moduleid> TYPE zmoduleid.

*------------- Get Keys and Read entity ZNYEDU ---------------

    ls_it_key_edu-bp_header = ev_bp_header.
    INSERT ls_it_key_edu INTO TABLE lt_it_key_edu.

    TRY.
        lo_gov_api = cl_usmd_gov_api=>get_instance( iv_model_name = 'BP' ).
        lo_gov_api->refresh_buffers( ).
      CATCH cx_usmd_gov_api_core_error cx_usmd_gov_api.
    ENDTRY.

    lo_gov_api->read_entity(
EXPORTING
  iv_crequest_id   =  iv_cr_number
  iv_entity_name   =  'ZNYEDU'
  it_key           =  lt_it_key_edu
IMPORTING
  et_data          =   lt_data_edu
).

*------------- Get Keys and Read entity ZNYCOURSE ---------------

    LOOP AT lt_data_edu INTO ls_data_edu.

      ASSIGN COMPONENT 'ZCRSID' OF STRUCTURE ls_data_edu TO <fs_courseid>.

      ls_it_key_course-bp_header = ev_bp_header.
      ls_it_key_course-zcrsid = <fs_courseid>.

      CLEAR lt_it_key_course.

      INSERT ls_it_key_course INTO TABLE lt_it_key_course.

      lo_gov_api->read_entity(
  EXPORTING
    iv_crequest_id   =  iv_cr_number
    iv_entity_name   =  'ZNYCOURSE'
    it_key           =  lt_it_key_course
  IMPORTING
    et_data          =   lt_data_course
  ).

*------------- Fill Table RT_ZNYCOURSE for Exporting ---------------

      LOOP AT lt_data_course INTO ls_data_course.

        ASSIGN COMPONENT 'ZCRSID' OF STRUCTURE ls_data_course TO FIELD-SYMBOL(<zcrsid>).
        ASSIGN COMPONENT 'ZMDLID' OF STRUCTURE ls_data_course TO FIELD-SYMBOL(<zmdlid>).
        ASSIGN COMPONENT 'ZZINSTID' OF STRUCTURE ls_data_course TO FIELD-SYMBOL(<zzinstid>).
        ASSIGN COMPONENT 'ZZINSTNM' OF STRUCTURE ls_data_course TO FIELD-SYMBOL(<zzinstnm>).
        ASSIGN COMPONENT 'ZZMDLDESC' OF STRUCTURE ls_data_course TO FIELD-SYMBOL(<zzmdldesc>).
        ASSIGN COMPONENT 'ZZMDLNM' OF STRUCTURE ls_data_course TO FIELD-SYMBOL(<zzmdlnm>).

        rs_znycourse-courseid = <zcrsid>.
        rs_znycourse-moduleid = <zmdlid>.
        rs_znycourse-instructorid = <zzinstid>.
        rs_znycourse-instructorname = <zzinstnm>.
        rs_znycourse-description = <zzmdldesc>.
        rs_znycourse-modulename = <zzmdlnm>.

        INSERT rs_znycourse INTO TABLE rt_znycourse.

      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
