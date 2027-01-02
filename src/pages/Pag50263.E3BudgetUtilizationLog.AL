page 50262 "E3 Budget Utilization Log"
{
    PageType = List;
    SourceTable = "E3 Budget Utilization Log";
    Caption = 'Budget Utilization Log';
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the entry number of the budget utilization log record.';
                }
                field("Budget Document No."; Rec."Budget Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the budget document number associated with this utilization entry.';
                }
                field("Budget Line Entry No."; Rec."Budget Line Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the budget line entry number associated with this utilization entry.';
                }
                field("Unit Code"; Rec."Unit Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unit or responsibility center code.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the payment or settlement document number.';
                }
                field("Vendor Ledger Entry No."; Rec."Vendor Ledger Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the vendor ledger entry number that settled the budget.';
                }
                field("Amount Settled"; Rec."Amount Settled")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the settled amount applied against the budget line.';
                }
            }
        }
    }

    var
        BudgetDocNoFilter: Code[20];
        BudgetLineEntryNoFilter: Integer;
        HasFilter: Boolean;

    procedure SetBudgetLineFilter(BudgetDocNo: Code[20]; BudgetLineEntryNo: Integer)
    begin
        BudgetDocNoFilter := BudgetDocNo;
        BudgetLineEntryNoFilter := BudgetLineEntryNo;
        HasFilter := true;
        ApplyLogFilter();
    end;

    trigger OnOpenPage()
    begin
        if HasFilter then
            ApplyLogFilter();
    end;

    local procedure ApplyLogFilter()
    begin
        Rec.Reset();
        Rec.SetRange("Budget Document No.", BudgetDocNoFilter);
        Rec.SetRange("Budget Line Entry No.", BudgetLineEntryNoFilter);
    end;
}
