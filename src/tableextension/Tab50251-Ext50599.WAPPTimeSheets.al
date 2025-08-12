tableextension 50599 "WAPP TimeSheets" extends "WAPP TimeSheets" //50251
{
    fields
    {
        field(50000; "Fines De Semana"; Boolean)
        {
            DataClassification = ToBeClassified;
            //se considera findes de semana si o no
        }
        field(50001; Festivos; Boolean)
        {
            DataClassification = ToBeClassified;
            //considerar festivos si o no
        }

    }

}