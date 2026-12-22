page 50228 "E3 Posted Budgets"
{
    Caption = 'Posted Budgets';
    PageType = List;
    SourceTable = "E3 Budget Header";
    SourceTableView = sorting("Entry No.") order(descending) where(Status = const(Posted));
    ApplicationArea = All;
    UsageCategory = History;
    CardPageId = "E3 Budget Card";
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            repeater(Budgets)
            {
                field("Document No."; Rec."Document No.")
                {
                    ToolTip = 'Identifies the posted budget.';
                }
                field("Financial Year"; Rec."Financial Year")
                {
                    ToolTip = 'Specifies the financial year.';
                }
                field("Week No."; Rec."Week No.")
                {
                    ToolTip = 'Specifies the budget week number.';
                }
                field("Week Start"; Rec."Week Start")
                {
                    ToolTip = 'Specifies the first day of the budget week.';
                }
                field("Week End"; Rec."Week End")
                {
                    ToolTip = 'Specifies the last day of the budget week.';
                }
                field("Total Budget"; Rec."Total Budget")
                {
                    ToolTip = 'Shows the total budget amount.';
                }
                field("Total Processed"; Rec."Total Processed")
                {
                    ToolTip = 'Shows the amount processed against the budget.';
                }
                field("Total Remaining"; Rec."Total Remaining")
                {
                    ToolTip = 'Shows the remaining budget amount.';
                }
                field("Posted At"; Rec."Posted At")
                {
                    ToolTip = 'Specifies when the budget was posted.';
                }
                field("Posted By"; Rec."Posted By")
                {
                    ToolTip = 'Specifies who posted the budget.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ReopenBudget)
            {
                AccessByPermission = tabledata "E3 Budget Header" = M;
                Caption = 'Reopen Budget';
                Image = ReOpen;
                ToolTip = 'Reopens the selected posted budget for revision.';

                trigger OnAction()
                var
                    BudgetHeader: Record "E3 Budget Header";
                begin
                    BudgetHeader := Rec;
                    BudgetHeader.ReopenBudget();
                    CurrPage.Update(false);
                    Page.Run(Page::"E3 Budget Card", BudgetHeader);
                end;
            }
        }
        area(Promoted)
        {
            actionref(ReopenBudget_Promoted; ReopenBudget)
            {
            }
        }
    }
}

