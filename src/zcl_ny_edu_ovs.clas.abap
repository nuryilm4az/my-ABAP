class ZCL_NY_EDU_OVS definition
  public
  final
  create public .

public section.

  interfaces IF_FPM_GUIBB_OVS .
protected section.
private section.
ENDCLASS.



CLASS ZCL_NY_EDU_OVS IMPLEMENTATION.


  METHOD if_fpm_guibb_ovs~handle_phase_0.

*    CALL METHOD super->if_fpm_guibb_ovs~handle_phase_0
*      EXPORTING
*        iv_field_name   = iv_field_name
*        io_ovs_callback = io_ovs_callback.

    DATA: lt_label  TYPE wdr_name_value_list,
          lt_column TYPE wdr_name_value_list,
          ls_column TYPE wdr_name_value,
          ls_label  TYPE wdr_name_value.

    ls_column-name = 'DESCSHORT'.
    ls_column-value = 'Name'.
    ls_column-type = 'g'.

    APPEND ls_column TO lt_column.

    ls_column-name = 'DESCLONG'.
    ls_column-value = 'Description'.
    ls_column-type = 'g'.

    APPEND ls_column TO lt_column.

    ls_label-name = 'DESCSHORT'.
    ls_label-value = 'Name'.
    ls_label-type = 'g'.

    APPEND ls_label TO lt_label.

    ls_label-name = 'DESCLONG'.
    ls_label-value = 'Description'.
    ls_label-type = 'g'.

    APPEND ls_label TO lt_label.

    io_ovs_callback->set_configuration(
      window_title                  =  'Course Selection'                             " Search Window Title
      group_header                  = 'Course'                             " Obsolete
      label_texts                   = lt_label                           " Overwrites ABAP Dictionary Texts of Labels
       table_header                  = 'Course'                             " The header text of the output table
      column_texts                  = lt_column                         " Overwrites ABAP Dictionary Texts of Table Column Headings
*      col_count                     =                               " Obsolete; no longer evaluated
*      row_count                     =                               " Obsolete; no longer evaluated
*      table_multi_select            =                               " 'X' to enable multiple selection for the output table
*      show_max_number_of_rows_input =                               " 'X' to show the maximum number of search results input
*      default_max_number_of_rows    = co_default_max_number_of_rows " The default value for the max. number of search results; >=1
    ).

  ENDMETHOD.


  METHOD if_fpm_guibb_ovs~handle_phase_1.

    DATA: ls_course  TYPE zcourse.

    io_ovs_callback->set_input_structure(
      input                      = ls_course
      display_values_immediately = abap_true
                                            ).

  ENDMETHOD.


  METHOD if_fpm_guibb_ovs~handle_phase_2.

    DATA: lt_course TYPE TABLE OF zcourse,
          ls_selopt TYPE selopt,
          lt_selopt TYPE TABLE OF selopt.

    FIELD-SYMBOLS: <ls_course> TYPE zcourse.

    ASSIGN io_ovs_callback->query_parameters->* TO <ls_course>.

    ls_selopt-low = <ls_course>-courseid.
    ls_selopt-option = usmd0_cs_ra-option_cp.
    ls_selopt-sign = usmd0_cs_ra-sign_i.

    APPEND ls_selopt TO lt_selopt.

    IF ls_selopt-low IS INITIAL.
      SELECT courseid, coursename FROM zcourse INTO TABLE @lt_course.
    ELSE.
      SELECT courseid, coursename FROM zcourse INTO TABLE @lt_course WHERE courseid IN @lt_selopt.
    ENDIF.

    IF iv_field_name = 'ZCRSID'.

      io_ovs_callback->set_output_table(
          EXPORTING
                output = lt_course
                ).

    ENDIF.
  ENDMETHOD.


  METHOD if_fpm_guibb_ovs~handle_phase_3.

    FIELD-SYMBOLS: <ls_selection> TYPE zcourse.

    ASSIGN io_ovs_callback->selection->* TO <ls_selection>.

    io_ovs_callback->context_element->set_attribute(
      EXPORTING
        value = <ls_selection>-courseid
        name = 'ZCRSID'
        ).

    io_ovs_callback->context_element->set_attribute(
      EXPORTING
        value = <ls_selection>-coursename
        name = 'ZZCRSNM'
                      ).


    eo_fpm_event = cl_fpm_event=>create_by_id(
                     iv_event_id    = if_fpm_constants=>gc_event-refresh                                          " ID of the FPM Event
*                     io_event_data  =                                           " Property Bag
*                     iv_action_type = if_fpm_constants=>gc_action_type-standard " FPM: Defines the FPM Event Action Type
                   ).
  ENDMETHOD.


  method IF_FPM_GUIBB_OVS~HANDLE_PHASE_VALUE_SUGGEST.
  endmethod.
ENDCLASS.
