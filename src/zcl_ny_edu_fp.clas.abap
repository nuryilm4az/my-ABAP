class ZCL_NY_EDU_FP definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_EX_USMD_ACC_FLD_PROP_CDS .
protected section.
private section.
ENDCLASS.



CLASS ZCL_NY_EDU_FP IMPLEMENTATION.


METHOD if_ex_usmd_acc_fld_prop_cds~is_field_prop_hidden_supported.
  RETURN.
ENDMETHOD.


METHOD if_ex_usmd_acc_fld_prop_cds~modify_entity_properties.

  IF i_entity = 'ZNYCOURSE' AND io_context->mv_crequest_type = 'ZNYBPEDU'.

    cf_read_only = abap_true.

  ENDIF.

  IF i_entity = 'ZNYEDU' AND io_context->mv_crequest_type = 'ZNYFU2'.

    cf_read_only = abap_true.

  ENDIF.
ENDMETHOD.


METHOD if_ex_usmd_acc_fld_prop_cds~modify_fld_prop_attr.

  IF iv_creq_type = 'ZNYFU2'.

    IF iv_entity = 'ZNYCOURSE'.
      LOOP AT ct_fld_prop ASSIGNING FIELD-SYMBOL(<cs_fld_prop>).
        IF <cs_fld_prop> IS ASSIGNED.
          ASSIGN COMPONENT 'USMD_FP-ZZMDLDESC' OF STRUCTURE <cs_fld_prop> TO FIELD-SYMBOL(<fs_moduledesc>).
          ASSIGN COMPONENT 'USMD_FP-ZMDLID' OF STRUCTURE <cs_fld_prop> TO FIELD-SYMBOL(<fs_moduleid>).
          ASSIGN COMPONENT 'USMD_FP-ZZINSTID' OF STRUCTURE <cs_fld_prop> TO FIELD-SYMBOL(<fs_instid>).
          ASSIGN COMPONENT 'USMD_FP-ZZINSTNM' OF STRUCTURE <cs_fld_prop> TO FIELD-SYMBOL(<fs_instnm>).
          ASSIGN COMPONENT 'USMD_FP-ZZMDLNM' OF STRUCTURE <cs_fld_prop> TO FIELD-SYMBOL(<fs_modulename>).
          IF <fs_moduledesc> IS ASSIGNED AND <fs_moduleid> IS ASSIGNED
            AND <fs_instid> IS ASSIGNED AND <fs_instnm> IS ASSIGNED
            AND <fs_instnm> IS ASSIGNED.
            <fs_moduledesc> = if_usmd_fld_prop_const=>required .
            <fs_moduleid> = if_usmd_fld_prop_const=>read_only.
            <fs_instid> = if_usmd_fld_prop_const=>read_only.
            <fs_instnm> = if_usmd_fld_prop_const=>read_only.
            <fs_modulename> = if_usmd_fld_prop_const=>read_only.
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDIF.
ENDMETHOD.
ENDCLASS.
