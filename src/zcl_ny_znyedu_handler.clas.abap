CLASS zcl_ny_znyedu_handler DEFINITION
  PUBLIC
  INHERITING FROM cl_mdg_bs_ecc_handler
  CREATE PUBLIC .

  PUBLIC SECTION.

    METHODS if_mdg_bs_bp_access_handler~check_authority_mass_by_entity
        REDEFINITION .
    METHODS if_mdg_bs_bp_access_handler~check_flags_dele_block
        REDEFINITION .
    METHODS if_mdg_bs_bp_access_handler~get_object_data_by_entity
        REDEFINITION .
    METHODS if_mdg_bs_bp_access_handler~map_data_2sta
        REDEFINITION .
    METHODS if_mdg_bs_bp_access_handler~read_object_data
        REDEFINITION .
    METHODS if_mdg_bs_bp_access_handler~save_additional_object_data
        REDEFINITION .
    METHODS if_mdg_bs_bp_access_handler~sort_entities
        REDEFINITION .
    METHODS if_mdg_bs_bp_access_handler~map_data_2api
        REDEFINITION .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_NY_ZNYEDU_HANDLER IMPLEMENTATION.


  METHOD if_mdg_bs_bp_access_handler~check_authority_mass_by_entity.
    IF iv_entity = 'ZNYEDU'.

      ef_check_executed = abap_true.

      CLEAR: et_message, et_key_no_auth.

    ELSE.

      "this entity type is handled by a different handler class!

      RETURN.

    ENDIF.

  ENDMETHOD.


  METHOD if_mdg_bs_bp_access_handler~check_flags_dele_block.

    IF iv_entity EQ 'ZNYEDU'.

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

   CONSTANTS: lc_entity_znyedu TYPE usmd_entity VALUE 'ZNYEDU'.

   DATA: lt_znyedu TYPE SORTED TABLE OF ztny_znyedu WITH UNIQUE KEY bp_header client courseid.
   DATA: lr_data TYPE REF TO data.

   FIELD-SYMBOLS: <lt_ztny_znyedu> TYPE ANY TABLE.
   IF iv_entity = lc_entity_znyedu.

     SELECT * FROM ztny_znyedu WHERE bp_header = @iv_partner
     INTO TABLE @lt_znyedu.

     IF sy-subrc = 0.

       CREATE DATA lr_data LIKE lt_znyedu.
       ASSIGN lr_data->* TO <lt_ztny_znyedu>.

       IF <lt_ztny_znyedu> IS ASSIGNED.
         <lt_ztny_znyedu> = lt_znyedu.

         er_data = lr_data.
       ENDIF.
     ENDIF.
   ENDIF.
 ENDMETHOD.


  METHOD if_mdg_bs_bp_access_handler~map_data_2api.
    CONSTANTS: lc_entity_znyedu TYPE usmd_entity VALUE 'ZNYEDU'.
    FIELD-SYMBOLS: <fs_zzattr1>     TYPE zcourseid,
                   <fs_zzattr2>     TYPE zcoursename,
                   <fs_zzattr3>     TYPE zstatus,
                   <fs_zzattr4>     TYPE dats,
                   <fs_zzattr5>     TYPE zinstructorid,
                   <fs_zzattr6>     TYPE zinstructorname,
                   <fs_zzattr7>     TYPE zdescription,
                   <fs_zzattr8>     TYPE zmoduleid,
                   <fs_zzattr9>     TYPE zmodulename,
                   <fs_zzattr10>    TYPE dats,
                   <fs_zzattr11>    TYPE zstudent,
                   <ft_znyedu>      TYPE STANDARD TABLE,
                   <fs_znyedu>      TYPE zny_s_znyedu,

                   <fs_zzattr1_db>  TYPE zcourseid,
                   <fs_zzattr2_db>  TYPE zcoursename,
                   <fs_zzattr3_db>  TYPE zstatus,
                   <fs_zzattr4_db>  TYPE dats,
                   <fs_zzattr5_db>  TYPE zinstructorid,
                   <fs_zzattr6_db>  TYPE zinstructorname,
                   <fs_zzattr7_db>  TYPE zdescription,
                   <fs_zzattr8_db>  TYPE zmoduleid,
                   <fs_zzattr9_db>  TYPE zmodulename,
                   <fs_zzattr10_db> TYPE dats,
                   <fs_zzattr11_db> TYPE zstudent.
    IF iv_entity = lc_entity_znyedu.

      ASSIGN COMPONENT 'ZCRSID' OF STRUCTURE is_data TO <fs_zzattr1>.
      ASSIGN COMPONENT 'ZZCRSNM' OF STRUCTURE is_data TO <fs_zzattr2>.
      ASSIGN COMPONENT 'ZZCRSSTAT' OF STRUCTURE is_data TO <fs_zzattr3>.
      ASSIGN COMPONENT 'ZZENDDATE' OF STRUCTURE is_data TO <fs_zzattr4>.
      ASSIGN COMPONENT 'ZZSTDATE' OF STRUCTURE is_data TO <fs_zzattr10>.
      ASSIGN COMPONENT 'ZZSTDNM' OF STRUCTURE is_data TO <fs_zzattr11>.
      IF <fs_zzattr1> IS ASSIGNED
        AND <fs_zzattr2> IS ASSIGNED
        AND <fs_zzattr3> IS ASSIGNED
         AND <fs_zzattr4> IS ASSIGNED
         AND <fs_zzattr10> IS ASSIGNED
         AND <fs_zzattr11> IS ASSIGNED.

        ASSIGN COMPONENT 'ZNY_ZNYEDU' OF STRUCTURE cs_data_ext
      TO <ft_znyedu> CASTING TYPE zny_t_znyedu.

        IF <ft_znyedu> IS ASSIGNED.
          DATA(ls_znyedu) = VALUE zny_s_znyedu(
  courseid   = <fs_zzattr1>
  coursename = <fs_zzattr2>
  status = <fs_zzattr3>
  enddate    = <fs_zzattr4>
  startdate  = <fs_zzattr10>
  student    = <fs_zzattr11>
).
          INSERT ls_znyedu INTO TABLE <ft_znyedu>.
        ENDIF.
      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD if_mdg_bs_bp_access_handler~map_data_2sta.
    DATA: ls_attr_str   TYPE zxx_s_bp_pp_znyedu,
          lv_partner_id TYPE bu_partner,
          ls_data       TYPE ztny_znyedu.

    IF iv_entity = 'ZNYEDU'.

      LOOP AT is_data INTO ls_data.

        ASSIGN COMPONENT 'BP_HEADER' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_partner_id>).
        IF <lv_partner_id> IS ASSIGNED.
          ASSIGN COMPONENT 'COURSEID' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr1>).
          ASSIGN COMPONENT 'COURSENAME' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr2>).
          ASSIGN COMPONENT 'STATUS' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr3>).
          ASSIGN COMPONENT 'ENDDATE' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr4>).
          ASSIGN COMPONENT 'STARTDATE' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr10>).
          ASSIGN COMPONENT 'STUDENT' OF STRUCTURE ls_data TO FIELD-SYMBOL(<lv_attr11>).
          IF <lv_attr1> IS ASSIGNED
             AND <lv_attr2> IS ASSIGNED
             AND <lv_attr3> IS ASSIGNED
             AND <lv_attr4> IS ASSIGNED
             AND <lv_attr10> IS ASSIGNED
             AND <lv_attr11> IS ASSIGNED.
            ls_attr_str-bp_header = <lv_partner_id>.
            ls_attr_str-zcrsid = <lv_attr1>.
            ls_attr_str-zzcrsnm = <lv_attr2>.
            ls_attr_str-zzcrsstat = <lv_attr3>.
            ls_attr_str-zzenddate = <lv_attr4>.
            ls_attr_str-zzstdate = <lv_attr10>.
            ls_attr_str-zzstdnm = <lv_attr11>.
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
    DATA: ls_znyedu TYPE ztny_znyedu,
          lt_znyedu TYPE SORTED TABLE OF ztny_znyedu WITH UNIQUE KEY bp_header courseid.

    FIELD-SYMBOLS:
                   <lv_courseid> TYPE zcourseid.

    ASSIGN COMPONENT 'PARTNER-HEADER-OBJECT_INSTANCE-bpartner' OF STRUCTURE is_data TO FIELD-SYMBOL(<lv_bp_id>).
    IF <lv_bp_id> IS ASSIGNED.


      ASSIGN COMPONENT 'ZNY_ZNYEDU' OF STRUCTURE is_data TO FIELD-SYMBOL(<fs_znyedu>).
      IF <fs_znyedu> IS ASSIGNED.

        LOOP AT <fs_znyedu> ASSIGNING FIELD-SYMBOL(<ls_znyedu>).

          ASSIGN COMPONENT 'COURSEID' OF STRUCTURE <ls_znyedu> TO FIELD-SYMBOL(<lv_attr1>).
          ASSIGN COMPONENT 'COURSENAME' OF STRUCTURE <ls_znyedu> TO FIELD-SYMBOL(<lv_attr2>).
          ASSIGN COMPONENT 'STATUS' OF STRUCTURE <ls_znyedu> TO FIELD-SYMBOL(<lv_attr3>).
          ASSIGN COMPONENT 'ENDDATE' OF STRUCTURE <ls_znyedu> TO FIELD-SYMBOL(<lv_attr4>).
          ASSIGN COMPONENT 'STARTDATE' OF STRUCTURE <ls_znyedu> TO FIELD-SYMBOL(<lv_attr10>).
          ASSIGN COMPONENT 'STUDENT' OF STRUCTURE <ls_znyedu> TO FIELD-SYMBOL(<lv_attr11>).

          IF <lv_attr1> IS ASSIGNED AND <lv_attr2> IS ASSIGNED AND <lv_attr3> IS ASSIGNED
   AND <lv_attr4> IS ASSIGNED
   AND <lv_attr10> IS ASSIGNED
   AND <lv_attr11> IS ASSIGNED.

            ls_znyedu-client = sy-mandt.
            ls_znyedu-bp_header = <lv_bp_id>.
            ls_znyedu-courseid = <lv_attr1>.
            ls_znyedu-coursename = <lv_attr2>.
            ls_znyedu-status = <lv_attr3>.
            ls_znyedu-startdate = <lv_attr10>.
            ls_znyedu-student = <lv_attr11>.
            ls_znyedu-enddate = <lv_attr4>.

            MODIFY ztny_znyedu FROM ls_znyedu.

          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDIF.
*


*
*        ASSIGN COMPONENT 'ZNY_ZNYEDU-COURSEID' OF STRUCTURE is_data TO FIELD-SYMBOL(<lv_attr1>).
*        ASSIGN COMPONENT 'ZNY_ZNYEDU-COURSENAME' OF STRUCTURE is_data TO FIELD-SYMBOL(<lv_attr2>).
*        ASSIGN COMPONENT 'ZNY_ZNYEDU-STATUS' OF STRUCTURE is_data TO FIELD-SYMBOL(<lv_attr3>).
*        ASSIGN COMPONENT 'ZNY_ZNYEDU-ENDDATE' OF STRUCTURE is_data TO FIELD-SYMBOL(<lv_attr4>).
*        ASSIGN COMPONENT 'ZNY_ZNYEDU-STARTDATE' OF STRUCTURE is_data TO FIELD-SYMBOL(<lv_attr10>).
*        ASSIGN COMPONENT 'ZNY_ZNYEDU-STUDENT' OF STRUCTURE is_data TO FIELD-SYMBOL(<lv_attr11>).

*          ASSIGN COMPONENT 'PARTNER-HEADER-OBJECT_INSTANCE-bpartner' OF STRUCTURE is_data TO FIELD-SYMBOL(<lv_bp_id>).



  ENDMETHOD.


  METHOD if_mdg_bs_bp_access_handler~sort_entities.

    CONSTANTS: lc_entity_znyedu TYPE usmd_entity VALUE 'ZNYEDU'.

    LOOP AT it_entities_all INTO DATA(lv_entity).

      IF lv_entity = lc_entity_znyedu.

        APPEND lv_entity TO ct_entities.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
