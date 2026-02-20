@EndUserText.label: 'Module (Projection)'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions:true
define view entity ZC_NY_MODULE
  as projection on ZI_NY_MODULE
{
  @UI.lineItem:       [{ position: 10 }]
  @UI.identification: [{ position: 10 }]
  key ModuleId,

     @Consumption.valueHelpDefinition: [{
    entity: { name: 'ZI_NY_COURSE', element: 'CourseId' }
  }] 
  key CourseId,

  @UI.lineItem:       [{ position: 20 }]
  @UI.identification: [{ position: 20 }]
  ModuleName,

  @UI.lineItem:       [{ position: 30 }]
  @UI.identification: [{ position: 30 }]
  Description,

@Consumption.valueHelpDefinition: [{
    entity: { name: 'ZI_NY_INSTRUCTOR', element: 'InstructorId' }
  }]
  @UI.lineItem:       [{ position: 40 }]
  @UI.identification: [{ position: 40 }]
  InstructorId,

  /* Parent navigation */
  _Course : redirected to parent ZC_NY_COURSE,

  /* Master association */
  _Instructor : redirected to ZC_NY_INSTRUCTOR
}
