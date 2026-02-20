@EndUserText.label: 'Module (Interface)'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity ZI_NY_MODULE
  as select from zmodule
  association to parent ZI_NY_COURSE       as _Course
    on $projection.CourseId = _Course.CourseId
  association [0..1] to ZI_NY_INSTRUCTOR  as _Instructor
    on $projection.InstructorId = _Instructor.InstructorId
{
  key moduleid as ModuleId,


  key courseid as CourseId,

  modulename  as ModuleName,
  description as Description,

  
  instructorid as InstructorId,

  _Course,
  _Instructor
}
