tableextension 50601 JobJournalLine extends "Job Journal Line"
{
    fields
    {
        // Add changes to table fields here
        field(50000; "Time Sheet No.1"; Code[20])
        {
            Caption = 'Time Sheet No.';
            TableRelation = "Time Sheet Header";
        }
    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;
}