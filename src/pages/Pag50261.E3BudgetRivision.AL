page 50261 "E3 Budget Revision List"
{
    Caption = 'Budget Revisions';
    PageType = List;
    SourceTable = "E3 Budget Revision";
    UsageCategory = History;
    ApplicationArea = All;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the budget document number.';
                }
                field("Revision No."; Rec."Revision No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the sequential revision number for the budget document.';
                }
                field("Revision Date"; Rec."Revision Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date and time when the revision was recorded.';
                }
                field("Revision By"; Rec."Revision By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the user ID who created the revision.';
                }
            }
        }
    }
}
