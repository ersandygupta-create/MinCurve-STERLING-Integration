page 50224 "E3 Budget Lines"
{
    Caption = 'Budget Lines';
    PageType = ListPart;
    SourceTable = "E3 Budget Line";
    ApplicationArea = All;
    DelayedInsert = true;
    PopulateAllFields = true;
    SourceTableView = sorting("Document No.");

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the system-assigned line entry number.';
                }
                field("Document No."; Rec."Document No.")
                {
                    Editable = false;
                    ToolTip = 'Specifies the parent budget document number.';
                }
                field("Week No."; Rec."Week No.")
                {
                    ToolTip = 'Specifies the week number from the parent budget.';
                }
                field("Unit Code"; Rec."Unit Code")
                {
                    ToolTip = 'Specifies the Global Dimension 1 value for the unit.';
                }
                field("Line Ref. No."; Rec."Line Ref. No.")
                {
                    ToolTip = 'Specifies the reference generated from the document number and unit code.';
                }
                field("Original Budget Amount"; Rec."Original Budget Amount")
                {
                    ToolTip = 'Specifies the amount originally budgeted for the unit.';
                }
                field("Revision"; Rec."Revision")
                {
                    ToolTip = 'Specifies the budget revision number.';
                }
                field("Budget Amount"; Rec."Budget Amount")
                {
                    ToolTip = 'Specifies the current budget amount for the unit.';
                }
                field("Processed Amount"; Rec."Processed Amount")
                {
                    Editable = false;
                    ToolTip = 'Specifies the amount recorded by the processing routine.';
                }
                field("Remaining Budget"; Rec."Remaining Budget")
                {
                    ToolTip = 'Specifies the budget amount less the processed amount.';
                }
                field("Utilization %"; Rec."Utilization %")
                {
                    ToolTip = 'Specifies the percentage of the budget that has been processed.';
                }
                field("Check"; Rec."Check")
                {
                    ToolTip = 'Specifies whether the processed amount exceeds the budget.';
                }
                field("Documents Processed"; Rec."Documents Processed")
                {
                    Editable = false;
                    ToolTip = 'Specifies the number of documents recorded by the processing routine.';
                }
            }
        }
    }
}
