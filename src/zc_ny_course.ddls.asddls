@EndUserText.label: 'Course (Projection)'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true


define root view entity ZC_NY_COURSE
  as projection on ZI_NY_COURSE
{

  key CourseId,

      @UI.identification: [{ position: 20 }]
      CourseName,

      _Modules : redirected to composition child ZC_NY_MODULE
}
