pageextension 50511 JobSetupCard extends "Jobs Setup" //463
{
    layout
    {
        addafter("Document No. Is Job No.")
        {

            field("Activar Standar"; rec."Apply Not Standard")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Activar Standar field.';
            }

            field("Journal Template Name"; Rec."Journal Template Name")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Journal Template Name field.';
            }
            field("Journal Batch Name"; Rec."Journal Batch Name")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Journal Batch Name field.';
            }
            field("Aplicar Tipo"; Rec."Aplicar Tipo")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Aplicar Tipo field.';
            }
        }
        addlast(Numbering)
        {

            field("Calendario Oficial"; Rec."Calendario Oficial")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Calendario Oficial field.', Comment = '%';
            }
        }
    }

}
