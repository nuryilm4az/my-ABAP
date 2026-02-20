class ZCL_GUIBB_LIST_ZNYCOURSE definition
  public
  inheriting from CL_BS_BP_GUIBB_LIST
  final
  create public .

public section.

  methods IF_FPM_GUIBB_LIST~GET_DATA
    redefinition .
protected section.
private section.
ENDCLASS.



CLASS ZCL_GUIBB_LIST_ZNYCOURSE IMPLEMENTATION.


  METHOD if_fpm_guibb_list~get_data.

    DATA: lo_line_mode  TYPE REF TO cl_salv_itab_editor_line_mode,
          lo_itab_mode  TYPE REF TO cl_salv_itab_editor_key_mode,
          lo_gov_api    TYPE REF TO if_usmd_gov_api,
          lo_cx_root    TYPE REF TO cx_root,
          lv_exception  TYPE        string,
          ls_crequest   TYPE usmd_cr_ts_root,
          lv_moduleid   TYPE zmoduleid,
          lv_text       TYPE usmd_txtlg,
          lt_parts      TYPE STANDARD TABLE OF string,
          lv_lines      TYPE i,
          lr_model_ext  TYPE REF TO if_usmd_model_ext,
          lt_crequest   TYPE usmd_cr_ts_root,
          lv_keep_index TYPE sy-tabix.

    super->if_fpm_guibb_list~get_data(
      EXPORTING
        iv_eventid                = iv_eventid                 " ID of the FPM Event
        it_selected_fields        = it_selected_fields                       " Selected(Used) Fields
        iv_raised_by_own_ui       = iv_raised_by_own_ui                      " Data element for domain BOOLE: TRUE (='X') and FALSE (=' ')
        iv_visible_rows           = iv_visible_rows
        iv_edit_mode              = iv_edit_mode                             " FPM: Edit Mode
        io_extended_ctrl          = io_extended_ctrl                         " Provides extended List ATS specific configuration options
      IMPORTING
        et_messages               = et_messages                              " FPMGB Messages (T100 & Plaintext)
        ev_data_changed           = ev_data_changed                          " Boolean Variable (X=True, -=False, Space=Unknown)
        ev_field_usage_changed    = ev_field_usage_changed                   " Boolean Variable (X=True, -=False, Space=Unknown)
        ev_action_usage_changed   = ev_action_usage_changed                  " Boolean Variable (X=True, -=False, Space=Unknown)
        ev_selected_lines_changed = ev_selected_lines_changed                " Boolean Variable (X=True, -=False, Space=Unknown)
        ev_dnd_attr_changed       = ev_dnd_attr_changed                      " Data element for domain BOOLE: TRUE (='X') and FALSE (=' ')
        eo_itab_change_log        = eo_itab_change_log                       " Change log for internal tables
      CHANGING
        ct_data                   = ct_data
        ct_field_usage            = ct_field_usage               " Field Usage
        ct_action_usage           = ct_action_usage                " Action Definition
        ct_selected_lines         = ct_selected_lines                 " Repository Infosystem: Tabix
        cv_lead_index             = cv_lead_index              " Index of Internal Tables
        cv_first_visible_row      = cv_first_visible_row
        cs_additional_info        =   cs_additional_info                  " Additinal info on the GUIBB table
        ct_dnd_attributes         =   ct_dnd_attributes                   " Drag and Drop Attributes Definition
    ).


    cl_usmd_app_context=>get_context(
      RECEIVING
        eo_context = DATA(lo_context)                 " Application Context
    ).
    IF lo_context IS BOUND.
      lo_context->get_attributes(
        IMPORTING
          ev_crequest_id    = DATA(lv_cr_id)                  " Change Request
          ev_crequest_type  = DATA(lv_crtype)          ).
    ENDIF.
    IF lv_crtype = 'ZNYFU2'.


*----------------get module id----------------

      cl_usmd_model_ext=>get_instance(
        EXPORTING
          i_usmd_model =  'BP'                " Data model
        IMPORTING
          eo_instance  = lr_model_ext                 " MDM Data Model for Access from Non-SAP Standard
*    et_message   =                  " Messages
      ).

      lr_model_ext->read_char_value(
        EXPORTING
          i_fieldname       = usmd0_cs_fld-crequest                     " Field Name
          it_sel            = VALUE usmd_ts_sel( ( fieldname = usmd0_cs_fld-crequest sign = usmd0_cs_ra-sign_i option = usmd0_cs_ra-option_eq low = lv_cr_id ) )
          IMPORTING
            et_data           = lt_crequest
*    et_message        =                     " Messages
      ).

      LOOP AT lt_crequest ASSIGNING FIELD-SYMBOL(<ls_crequest>).
        IF <ls_crequest> IS ASSIGNED.
*
          ASSIGN COMPONENT 'USMD_CREQ_TEXT' OF STRUCTURE <ls_crequest> TO FIELD-SYMBOL(<lv_text>).
          IF <lv_text> IS ASSIGNED.
*
            lv_text = <lv_text>.

            SPLIT lv_text AT space INTO TABLE lt_parts.
            DELETE lt_parts WHERE table_line IS INITIAL.

            READ TABLE lt_parts INDEX 8 INTO lv_moduleid.
          ENDIF.
        ENDIF.
      ENDLOOP.

*-------------------assign REF values of current module FU-------------

      LOOP AT ct_data ASSIGNING FIELD-SYMBOL(<ls_data>).
        ASSIGN COMPONENT 'ZMDLID' OF STRUCTURE <ls_data> TO FIELD-SYMBOL(<fs_zmdlid>).
        IF <fs_zmdlid> IS ASSIGNED.
          IF <fs_zmdlid> <> lv_moduleid.
            ASSIGN COMPONENT 'FPM_BOL_GUIBB_REF_0000000021' OF STRUCTURE <ls_data> TO FIELD-SYMBOL(<lv_ref>).
            IF <lv_ref> IS ASSIGNED.
              <lv_ref> = abap_true.
            ENDIF.
          ELSEIF <fs_zmdlid> = lv_moduleid.
            ASSIGN COMPONENT 'FPM_BOL_GUIBB_REF_0000000021' OF STRUCTURE <ls_data> TO <lv_ref>.
            IF <lv_ref> IS ASSIGNED.
              <lv_ref> = abap_false.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDLOOP.



*-------------------decide lines to be deleted--------------

*
*      CLEAR lv_keep_index.
*
*      LOOP AT ct_data ASSIGNING FIELD-SYMBOL(<ls_data>).
*        ASSIGN COMPONENT 'ZMDLID' OF STRUCTURE <ls_data> TO FIELD-SYMBOL(<fs_zmdlid>).
*        IF <fs_zmdlid> IS ASSIGNED.
*          IF <fs_zmdlid> = lv_moduleid.
*            lv_keep_index = sy-tabix.
*            EXIT.
*          ENDIF.
*        ENDIF.
*      ENDLOOP.

*-------------------edit lines--------------

*      IF ct_data IS NOT INITIAL.
*
*        CREATE OBJECT lo_itab_mode
*          EXPORTING
*            it_key_name                =
*            i_ui_can_change_key_fields =
*          .
**        CATCH cx_salv_illegal_key_fields. " illegal definition of key fields
*
*        CREATE OBJECT lo_line_mode.
*
*        lo_itab_mode->start_recording( it_data = ct_data ).
*
*        lo_line_mode->start_recording(
*          CHANGING
*            ct_data = ct_data ).
*
*        IF lv_keep_index > 0.
*
*          lv_lines = lines( ct_data ).
*
*          DO lv_lines TIMES.
*            DATA(lv_idx) = lv_lines - sy-index + 1.
*
*            IF lv_idx <> lv_keep_index.
*
*              TRY.
*                  lo_line_mode->delete_line(
*                    EXPORTING
*                      i_index    = lv_idx
*               RECEIVING
*                 r_sy_subrc = DATA(lr_sy_subrc)                " Return Value of ABAP Statements
*                  ).
*
*                CATCH cx_salv_edt_contract_violation INTO DATA(lcx_salv).
*
*              ENDTRY.
*            ENDIF.
*          ENDDO.
*          ev_data_changed = abap_true.
*
*          lo_itab_mode->stop_recording( ).
*
*          lo_line_mode->set_new_data( it_data = ct_data ).
*          eo_itab_change_log = lo_line_mode.
*
*
*        ENDIF.
*      ENDIF.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
