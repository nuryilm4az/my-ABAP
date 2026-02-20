@EndUserText.label: 'Instructor (Projection)'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: ['InstructorId']
define root view entity ZC_NY_INSTRUCTOR
  as projection on ZI_NY_INSTRUCTOR
{
  @UI.lineItem:       [{ position: 10 }]
  @UI.identification: [{ position: 10 }]
  key InstructorId,

  @UI.lineItem:       [{ position: 20 }]
  @UI.identification: [{ position: 20 }]
  InstructorName
}
