class ZCL_FPM_ZNYEDU definition
  public
  inheriting from CL_BS_BP_GUIBB_LIST
  create public .

public section.

  methods IF_FPM_GUIBB_LIST~GET_DEFINITION
    redefinition .
  methods IF_FPM_GUIBB_LIST~PROCESS_EVENT
    redefinition .
protected section.

  data GV_ASSIGNMENT_STATUS type ABAP_BOOL .
private section.
ENDCLASS.



CLASS ZCL_FPM_ZNYEDU IMPLEMENTATION.


  METHOD if_fpm_guibb_list~get_definition.
    CALL METHOD super->if_fpm_guibb_list~get_definition
      IMPORTING
        eo_field_catalog         = eo_field_catalog
        et_field_description     = et_field_description
        et_action_definition     = et_action_definition
        et_special_groups        = et_special_groups
        es_message               = es_message
        ev_additional_error_info = ev_additional_error_info
        et_dnd_definition        = et_dnd_definition
        et_row_actions           = et_row_actions
        es_options               = es_options.
    INSERT VALUE fpmgb_s_actiondef( id = 'ZCREATE_COURSE' ) INTO TABLE et_action_definition.

    READ TABLE et_field_description ASSIGNING FIELD-SYMBOL(<fs_field_description>) WITH KEY name = 'ZCRSID'.
    IF <fs_field_description> IS ASSIGNED.
      <fs_field_description>-ovs_name = 'ZCL_NY_EDU_OVS'.
    ENDIF.

  ENDMETHOD.


  METHOD if_fpm_guibb_list~process_event.



    DATA: ls_attributes  TYPE zxx_s_bp_pp_znyedu,
          ls_module_attr TYPE zxx_s_bp_pp_znycourse.

    CALL METHOD super->if_fpm_guibb_list~process_event
      EXPORTING
        io_event            = io_event
        iv_raised_by_own_ui = iv_raised_by_own_ui
        iv_lead_index       = iv_lead_index
        iv_event_index      = iv_event_index
        it_selected_lines   = it_selected_lines
        io_ui_info          = io_ui_info
      IMPORTING
        ev_result           = ev_result
        et_messages         = et_messages.

    DATA(lv_event) = io_event->mv_event_id.

    CASE lv_event.
      WHEN 'ZCREATE_COURSE'.
*        DATA(lo_my_entity) = me->mo_entity.
*        IF lo_my_entity IS BOUND.
*          CHECK lo_my_entity->alive( ) = abap_true.
*          DATA(lr_course_id) = lo_my_entity->get_property( iv_attr_name = 'ZCRSID' ).
*          ASSIGN lr_course_id->* TO FIELD-SYMBOL(<lv_course_id>).
*
*          lo_my_entity->get_properties(
*            IMPORTING
*              es_attributes = ls_attributes
*          ).
*
*
*          IF <lv_course_id> IS ASSIGNED.
*            IF <lv_course_id> = '1111'.
*
*              lo_my_entity->is_create_rel_entity_allowed(
*                EXPORTING
*                  iv_relation_name = 'ZNYEDU2ZMDLID_Rel'                 " Relation Name
**                  iv_filter        =
**                  iv_child_name    =                  " External Name of Object
*                RECEIVING
*                  rv_is_allowed    = DATA(is_creation_allowed)
*              ).
*              TRY.
*                  DATA(lo_bol_module) = lo_my_entity->create_related_entity(
*                                          iv_relation_name = 'ZNYEDU2ZMDLID_Rel'                 " Relation Name
*                                          iv_child_name = 'ZMDLID'
*                                        ).
*
*                CATCH cx_crm_genil_duplicate_rel INTO DATA(lx_dupl). " Defect Class: Duplicate Entry 1:1 Relationship
*                CATCH cx_crm_genil_model_error.   " Fehler beim Zugriff auf Objektmodell
*              ENDTRY.
*              IF lo_bol_module IS BOUND.
*
*                ls_module_attr = CORRESPONDING #( ls_attributes ).
*
*                ls_module_attr-zmdlid = '1111'.
*
*                lo_bol_module->is_locked(
**      EXPORTING
**        iv_lock_mode =
*                  RECEIVING
*                    rv_locked    = DATA(is_locked)
*                ).
*
*                IF is_locked = abap_false.
*                  lo_bol_module->lock(
**         EXPORTING
**           iv_reread    = abap_false
**           iv_lock_mode =
*                    RECEIVING
*                      rv_success   = DATA(success)                 " Logische Variable
*                  ).
*                ENDIF.
*
*                lo_bol_module->set_properties( is_attributes = ls_module_attr ).
*
*              ENDIF.
*
*              FREE lo_bol_module.
*              TRY.
*
*                  lo_bol_module = lo_my_entity->create_related_entity(
*                                          iv_relation_name = 'ZNYEDU2ZMDLID_Rel'                 " Relation Name
*                                          iv_child_name = 'ZMDLID'
*                                        ).
*
*                CATCH cx_crm_genil_duplicate_rel INTO lx_dupl. " Defect Class: Duplicate Entry 1:1 Relationship
*                CATCH cx_crm_genil_model_error.   " Fehler beim Zugriff auf Objektmodell
*              ENDTRY.
*
*              IF lo_bol_module IS BOUND.
*
*                ls_module_attr = CORRESPONDING #( ls_attributes ).
*
*                ls_module_attr-zmdlid = '2222'.
*
*                lo_bol_module->set_properties( is_attributes = ls_module_attr ).
*
*              ENDIF.
*
*              DATA(is_alive) = lo_bol_module->alive( ).
*
*              cl_crm_bol_core=>get_instance( )->modify( ).
*
*
*            ENDIF.
*          ENDIF.
*        ELSE.
*
*        ENDIF.
    ENDCASE.
  ENDMETHOD.
ENDCLASS.
