class ZCL_NY_EDU_PWF definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_USMD_SSW_DYNAMIC_AGT_SELECT .
  interfaces IF_USMD_SSW_PARA_RSLT_HANDLER .
protected section.
private section.
ENDCLASS.



CLASS ZCL_NY_EDU_PWF IMPLEMENTATION.


 METHOD if_usmd_ssw_para_rslt_handler~handle_parallel_result.

   CONSTANTS: lc_reject    TYPE usmd_crequest_action  VALUE '04'.
   CONSTANTS: c_mergestep   TYPE usmd_crequest_appstep VALUE '30'.
   CONSTANTS: c_approve     TYPE usmd_crequest_action  VALUE '03'.


   DATA: lv_mergestep TYPE usmd_crequest_appstep,
         lv_is_spare  TYPE abap_bool.

   DATA: ls_step_action TYPE usmd_s_step_action.
   DATA: lt_step_action TYPE usmd_t_step_action.
   DATA: lv_merge_action_r TYPE usmd_crequest_action.
   DATA: lv_merge_action_a TYPE usmd_crequest_action.

   FIELD-SYMBOLS:
                  <ls_st_action> TYPE usmd_s_step_action.


   DATA(lv_crequest_type) = cl_usmd_crequest_util=>get_cr_type_by_cr( i_crequest = iv_cr_number ).
   CLEAR: ev_merge_action, ev_merge_step, et_message, lv_mergestep.

   "==============================================================


   LOOP AT  it_step_action INTO ls_step_action.
     IF ls_step_action-step EQ '99'.
       APPEND ls_step_action TO lt_step_action.
     ELSE.
       ls_step_action-step = '99'.
       ls_step_action-action = '04'.
       APPEND ls_step_action TO lt_step_action.
     ENDIF.
   ENDLOOP.

   "==============================================================

   LOOP AT it_step_action INTO ls_step_action.
     CASE ls_step_action-action.

       WHEN c_approve.
         lv_merge_action_a = c_approve.

       WHEN lc_reject.
         lv_merge_action_r = lc_reject.
     ENDCASE.
   ENDLOOP.

   IF lv_merge_action_r IS NOT INITIAL.

     ev_merge_action = lc_reject.

   ELSE.
     ev_merge_action = c_approve.
   ENDIF.

   " in this case, no steward rejects, the result is to approve
   CASE iv_service_name.
     WHEN 'ZNY_EDU_PWF'.
       lv_mergestep    = c_mergestep.

     WHEN OTHERS.
   ENDCASE.

   ev_merge_step = lv_mergestep.

 ENDMETHOD.
ENDCLASS.
