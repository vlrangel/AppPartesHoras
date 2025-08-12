pageextension 50512 JobJournalEx extends "Job Journal" //201
{
    layout
    {
        addafter("Line Type")
        {

            field("Entry Type"; Rec."Entry Type")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Entry Type field.';
            }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}