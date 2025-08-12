tableextension 50511 JobSetup extends "Jobs Setup" //315
{
    fields
    {
        field(50100; "Apply Not Standard"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50101; "Aplicar Tipo"; Enum "Tipo Linea Proyecto")
        {
            DataClassification = ToBeClassified;
        }
        field(50102; "Journal Template Name"; Code[10])
        {
            Caption = 'Journal Template Name';
            TableRelation = "Job Journal Template";
        }
        field(50103; "Journal Batch Name"; Code[10])
        {
            Caption = 'Journal Batch Name';
            TableRelation = "Job Journal Batch".Name WHERE("Journal Template Name" = FIELD("Journal Template Name"));
        }
        field(50104; "Calendario Oficial"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Base Calendar".Code;
        }
    }

    var
        myInt: Integer;
}