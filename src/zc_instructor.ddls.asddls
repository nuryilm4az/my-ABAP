define view entity ZC_INSTRUCTOR
  as select from zinstructor
{
  key instructorid,
      @UI.lineItem: [{ position: 10 }]
      instructorname
}
