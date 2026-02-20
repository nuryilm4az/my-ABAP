@EndUserText.label: 'Instructor (Interface)'
@AccessControl.authorizationCheck: #CHECK
define root view entity ZI_NY_INSTRUCTOR
  as select from zinstructor
{
  key instructorid   as InstructorId,
      instructorname as InstructorName

  /* Optional reverse navigation (not composition) */
  // association [0..*] to ZI_Module as _Modules
  //   on $projection.InstructorId = _Modules.InstructorId
}
