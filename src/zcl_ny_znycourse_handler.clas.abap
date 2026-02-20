class ZCL_NY_ZNYCOURSE_HANDLER definition
  public
  inheriting from CL_MDG_BS_ECC_HANDLER
  create public .

public section.

  methods IF_MDG_BS_BP_ACCESS_HANDLER~CHECK_AUTHORITY_MASS_BY_ENTITY
    redefinition .
  methods IF_MDG_BS_BP_ACCESS_HANDLER~CHECK_FLAGS_DELE_BLOCK
    redefinition .
  methods IF_MDG_BS_BP_ACCESS_HANDLER~GET_OBJECT_DATA_BY_ENTITY
    redefinition .
  methods IF_MDG_BS_BP_ACCESS_HANDLER~MAP_DATA_2STA
    redefinition .
  methods IF_MDG_BS_BP_ACCESS_HANDLER~READ_OBJECT_DATA
    redefinition .
  methods IF_MDG_BS_BP_ACCESS_HANDLER~SAVE_ADDITIONAL_OBJECT_DATA
    redefinition .
  methods IF_MDG_BS_BP_ACCESS_HANDLER~SORT_ENTITIES
    redefinition .
  methods IF_MDG_BS_BP_ACCESS_HANDLER~MAP_DATA_2API
    redefinition .
protected section.
private section.
ENDCLASS.



CLASS ZCL_NY_ZNYCOURSE_HANDLER IMPLEMENTATION.


  METHOD if_mdg_bs_bp_access_handler~check_authority_mass_by_entity.
    IF iv_entity = 'ZNYCOURSE'.

      ef_check_executed = abap_true.

      CLEAR: et_message, et_key_no_auth.

    ELSE.

      "this entity type is handled by a different handler class!

      RETURN.

    ENDIF.
  ENDMETHOD.


  METHOD if_mdg_bs_bp_access_handler~check_flags_dele_block.

    IF iv_entity EQ 'ZNYCOURSE'.

      FIELD-SYMBOLS: <fs_data>  TYPE any,
                     <fs_xdele> TYPE any.

      LOOP AT it_data ASSIGNING <fs_data>.
        ASSIGN COMPONENT 'XDELE' OF STRUCTURE <fs_data> TO <fs_xdele>.
      ENDLOOP.


      IF <fs_xdele> IS ASSIGNED AND <fs_xdele> = 'X'.

        READ TABLE ct_return INTO DATA(ls_return)
             WITH KEY type   = 'W'
                      id     = 'MDG_BS_BP_CHECK'
                      number = '060'.

        IF sy-subrc = 0.

          DATA ls_message TYPE bapiret2.
          ls_message-type = 'W'.
          ls_message-id = 'ZEA_MESSAGES'.
          ls_message-number = '012'.

          APPEND ls_message TO ct_return.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.


 METHOD if_mdg_bs_bp_access_handler~get_object_data_by_entity.
   CONSTANTS: lc_entity_znycourse TYPE usmd_entity VALUE 'ZNYCOURSE'.

   DATA: lt_znycourse TYPE SORTED TABLE OF ztny_znycourse WITH UNIQUE KEY bp_header client courseid moduleid.
   DATA: lr_data TYPE REF TO data.

   FIELD-SYMBOLS: <lt_ztny_znycourse> TYPE ANY TABLE.
   IF iv_entity = lc_entity_znycourse.

     SELECT * FROM ztny_znycourse WHERE bp_header = @iv_partner
     INTO TABLE @lt_znycourse.

     IF sy-subrc = 0.

       CREATE DATA lr_data LIKE lt_znycourse.
       ASSIGN lr_data->* TO <lt_ztny_znycourse>.

       IF <lt_ztny_znycourse> IS ASSIGNED.
         <lt_ztny_znycourse> = lt_znycourse.

         er_data = lr_data.
       ENDIF.
     ENDIF.
   ENDIF.
 ENDMETHOD.


METHOD if_mdg_bs_bp_access_handler~map_data_2api.

  CONSTANTS lc_entity_znycourse TYPE usmd_entity VALUE 'ZNYCOURSE'.

  FIELD-SYMBOLS:
    <fs_zzattr1>   TYPE zcourseid,
    <fs_zzattr5>   TYPE zinstructorid,
    <fs_zzattr6>   TYPE zinstructorname,
    <fs_zzattr7>   TYPE zdescription,
    <fs_zzattr8>   TYPE zmoduleid,
    <fs_zzattr9>   TYPE zmodulename,
    <ft_znycourse> TYPE STANDARD TABLE,
    <fs_znycourse> TYPE zny_s_znycourse.


  IF iv_entity = lc_entity_znycourse.

    ASSIGN COMPONENT 'ZCRSID'    OF STRUCTURE is_data TO <fs_zzattr1>.
    ASSIGN COMPONENT 'ZZINSTID'  OF STRUCTURE is_data TO <fs_zzattr5>.
    ASSIGN COMPONENT 'ZZINSTNM'  OF STRUCTURE is_data TO <fs_zzattr6>.
    ASSIGN COMPONENT 'ZZMDLDESC' OF STRUCTURE is_data TO <fs_zzattr7>.
    ASSIGN COMPONENT 'ZMDLID'    OF STRUCTURE is_data TO <fs_zzattr8>.
    ASSIGN COMPONENT 'ZZMDLNM'   OF STRUCTURE is_data TO <fs_zzattr9>.

    IF <fs_zzattr1> IS ASSIGNED
       AND <fs_zzattr5> IS ASSIGNED
       AND <fs_zzattr6> IS ASSIGNED
       AND <fs_zzattr7> IS ASSIGNED
       AND <fs_zzattr8> IS ASSIGNED
       AND <fs_zzattr9> IS ASSIGNED.

      ASSIGN COMPONENT 'ZNY_ZNYCOURSE' OF STRUCTURE cs_data_ext
        TO <ft_znycourse> CASTING TYPE zny_t_znycourse.

      IF <ft_znycourse> IS ASSIGNED.

        DATA(ls_znycourse) = VALUE zny_s_znycourse(
courseid   = <fs_zzattr1>
moduleid = <fs_zzattr8>
instructorid    = <fs_zzattr5>
instructorname  = <fs_zzattr6>
description    = <fs_zzattr7>
modulename = <fs_zzattr9>
).
        INSERT ls_znycourse INTO TABLE <ft_znycourse>.


      ENDIF.
    ENDIF.

  ENDIF.

ENDMETHOD.


  METHOD if_mdg_bs_bp_access_handler~map_data_2sta.
    DATA: ls_attr_str TYPE zxx_s_bp_pp_znycourse,
          ls_data     TYPE ztny_znycourse.

    IF iv_entity = 'ZNYCOURSE'.

      LOOP AT is_data INTO ls_data.

        ASSIGN COMPONENT 'BP_HEADER' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_partner_id>).
        IF <lv_partner_id> IS ASSIGNED.
          ASSIGN COMPONENT 'COURSEID' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr1>).
          ASSIGN COMPONENT 'MODULEID' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr2>).
          ASSIGN COMPONENT 'INSTRUCTORID' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr5>).
          ASSIGN COMPONENT 'INSTRUCTORNAME' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr6>).
          ASSIGN COMPONENT 'DESCRIPTION' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr7>).
          ASSIGN COMPONENT 'MODULENAME' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr9>).
          IF <lv_attr1> IS ASSIGNED
            AND <lv_attr2> IS ASSIGNED
             AND <lv_attr5> IS ASSIGNED
             AND <lv_attr6> IS ASSIGNED
             AND <lv_attr7> IS ASSIGNED
             AND <lv_attr9> IS ASSIGNED.
            ls_attr_str-bp_header = <lv_partner_id>.
            ls_attr_str-zcrsid = <lv_attr1>.
            ls_attr_str-zmdlid = <lv_attr2>.
            ls_attr_str-zzinstid = <lv_attr5>.
            ls_attr_str-zzinstnm = <lv_attr6>.
            ls_attr_str-zzmdldesc = <lv_attr7>.
            ls_attr_str-zzmdlnm = <lv_attr9>.
            INSERT ls_attr_str INTO TABLE ct_data.
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.


  METHOD if_mdg_bs_bp_access_handler~read_object_data.
*CALL METHOD SUPER->IF_MDG_BS_BP_ACCESS_HANDLER~READ_OBJECT_DATA
*  EXPORTING
*    IT_IDLIST   =
**    iv_read_all =
*    .
  ENDMETHOD.


  METHOD if_mdg_bs_bp_access_handler~save_additional_object_data.
    DATA: ls_znycourse TYPE ztny_znycourse,
          lt_znycourse TYPE SORTED TABLE OF ztny_znycourse WITH UNIQUE KEY bp_header courseid moduleid.


    ASSIGN COMPONENT 'PARTNER-HEADER-OBJECT_INSTANCE-bpartner' OF STRUCTURE is_data TO FIELD-SYMBOL(<lv_bp_id>).
    IF <lv_bp_id> IS ASSIGNED.


      ASSIGN COMPONENT 'ZNY_ZNYCOURSE' OF STRUCTURE is_data TO FIELD-SYMBOL(<fs_znycourse>).
      IF <fs_znycourse> IS ASSIGNED.

        LOOP AT <fs_znycourse> ASSIGNING FIELD-SYMBOL(<ls_znycourse>).

          ASSIGN COMPONENT 'COURSEID' OF STRUCTURE <ls_znycourse> TO FIELD-SYMBOL(<lv_attr1>).
          ASSIGN COMPONENT 'MODULEID' OF STRUCTURE <ls_znycourse> TO FIELD-SYMBOL(<lv_attr2>).
          ASSIGN COMPONENT 'INSTRUCTORID' OF STRUCTURE <ls_znycourse> TO FIELD-SYMBOL(<lv_attr3>).
          ASSIGN COMPONENT 'INSTRUCTORNAME' OF STRUCTURE <ls_znycourse> TO FIELD-SYMBOL(<lv_attr4>).
          ASSIGN COMPONENT 'DESCRIPTION' OF STRUCTURE <ls_znycourse> TO FIELD-SYMBOL(<lv_attr5>).
          ASSIGN COMPONENT 'MODULENAME' OF STRUCTURE <ls_znycourse> TO FIELD-SYMBOL(<lv_attr6>).

          IF <lv_attr1> IS ASSIGNED AND <lv_attr2> IS ASSIGNED AND <lv_attr3> IS ASSIGNED
   AND <lv_attr4> IS ASSIGNED
   AND <lv_attr5> IS ASSIGNED
   AND <lv_attr6> IS ASSIGNED.

            ls_znycourse-client = sy-mandt.
            ls_znycourse-bp_header = <lv_bp_id>.
            ls_znycourse-courseid = <lv_attr1>.
            ls_znycourse-moduleid = <lv_attr2>.
            ls_znycourse-instructorid = <lv_attr3>.
            ls_znycourse-instructorname = <lv_attr4>.
            ls_znycourse-description = <lv_attr5>.
            ls_znycourse-modulename = <lv_attr6>
            .
            MODIFY ztny_znycourse FROM ls_znycourse.

          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDIF.
  ENDMETHOD.


  METHOD if_mdg_bs_bp_access_handler~sort_entities.
    CONSTANTS: lc_entity_znycourse TYPE usmd_entity VALUE 'ZNYCOURSE'.
    LOOP AT it_entities_all INTO DATA(lv_entity).
      IF lv_entity = lc_entity_znycourse.
        APPEND lv_entity TO ct_entities.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
