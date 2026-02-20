@EndUserText.label: 'Course (Interface)'
@AccessControl.authorizationCheck: #NOT_REQUIRED
//@ObjectModel.compositionRoot: true

@UI.headerInfo: {
  typeName: 'Course',
  typeNamePlural: 'Courses',
  title: { value: 'CourseName' },
  description: { value: 'CourseId' }
}


define root view entity ZI_NY_COURSE
  as select from zcourse
   composition [0..*] of ZI_NY_MODULE as _Modules 
{
  key courseid    as CourseId,
      coursename  as CourseName,

  /* Composition to child */
 _Modules 
}
 