@UI.headerInfo: {
  typeName:       'Course',
  typeNamePlural: 'Courses',
  title:          { value: 'coursename' }
}
define root view entity ZC_COURSE
  as select from zcourse
  composition [0..*] of ZC_MODULE as _Modules
{
  key courseid,
      @UI.lineItem: [{ position: 10 }]
      coursename,

      // Optional: show dates/status as fields too
      // @UI.lineItem: [{ position: 30 }]
      // startdate,
      // enddate,
      // status,

      _Modules
}
