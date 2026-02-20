@Metadata.allowExtensions:true
define view entity ZC_MODULE
  as select from zmodule
  association to parent ZC_COURSE as _Course
    on $projection.courseid = _Course.courseid
  association to ZC_INSTRUCTOR as _Instructor
    on $projection.instructorid = _Instructor.instructorid
{
  key moduleid,
  key courseid,
      modulename,
      description,
      instructorid,
      _Course,
      _Instructor
}

