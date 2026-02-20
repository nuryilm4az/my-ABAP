class ZCL_NY_EDU_SYS definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_USMD_SSW_SYST_METHOD_CALLER .
protected section.
private section.
ENDCLASS.



CLASS ZCL_NY_EDU_SYS IMPLEMENTATION.


METHOD if_usmd_ssw_syst_method_caller~call_system_method.

  CASE iv_service_name.
    WHEN 'ZNY_SYS_DUMMY_AGENT'.
      ev_action = '03'.
  ENDCASE.

ENDMETHOD.
ENDCLASS.
