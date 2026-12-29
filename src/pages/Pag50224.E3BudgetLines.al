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
                    Editable = IsEdit;
                }
                field("Document No."; Rec."Document No.")
                {
                    Editable = false;
                    ToolTip = 'Specifies the parent budget document number.';
                }
                field("Week No."; Rec."Week No.")
                {
                    ToolTip = 'Specifies the week number from the parent budget.';
                    Editable = IsEdit;
                }
                field("Unit Code"; Rec."Unit Code")
                {
                    ToolTip = 'Specifies the Global Dimension 1 value for the unit.';
                    Editable = IsEdit;
                }
                field("Line Ref. No."; Rec."Line Ref. No.")
                {
                    Editable = IsEdit;
                    ToolTip = 'Specifies the reference generated from the document number and unit code.';
                }
                field("Original Budget Amount"; Rec."Original Budget Amount")
                {
                    ToolTip = 'Specifies the amount originally budgeted for the unit.';
                    Editable = IsEdit;
                }
                field("Revision"; Rec."Revision")
                {
                    ToolTip = 'Specifies the budget revision amount.';
                    Editable = IsRivision;
                }
                field("Budget Amount"; Rec."Budget Amount")
                {
                    ToolTip = 'Specifies the current budget amount for the unit.';
                    Editable = IsEdit;
                }
                field("Processed Amount"; Rec."Processed Amount")
                {
                    Editable = false;
                    ToolTip = 'Specifies the amount recorded by the processing routine.';
                }
                field("Remaining Budget"; Rec."Remaining Budget")
                {
                    ToolTip = 'Specifies the budget amount less the processed amount.';
                    Editable = IsEdit;
                }
                field("Utilization %"; Rec."Utilization %")
                {
                    Editable = IsEdit;
                    ToolTip = 'Specifies the percentage of the budget that has been processed.';
                }
                field("Check"; Rec."Check")
                {
                    Editable = IsEdit;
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
    actions
    {
        area(Processing)
        {
            action(ViewUtilizationLog)
            {
                ApplicationArea = All;
                Caption = 'Utilization Log';
                Image = Ledger;
                ToolTip = 'View settled budget utilization entries for this budget line.';

                trigger OnAction()
                var
                    BudgetUtilizationLogPage: Page "E3 Budget Utilization Log";
                begin
                    if (Rec."Document No." = '') or (Rec."Entry No." = 0) then
                        exit;

                    BudgetUtilizationLogPage.SetBudgetLineFilter(Rec."Document No.", Rec."Entry No.");
                    BudgetUtilizationLogPage.Run();
                end;
            }
        }
    }
    trigger OnAfterGetCurrRecord()
    var
        BudgetRevision: Record "E3 Budget Revision";
    begin
        IsEdit := true;
        IsRivision := true;
        IsEdit := Rec.CanEditBudget(Rec."Document No.");
        IsRivision := Rec.CanReviseBudget(Rec."Document No.");
    end;

    var
        IsEdit: Boolean;
        IsRivision: Boolean;
}
