page 50223 "E3 Budget Card"
{
    Caption = 'Budget Card';
    PageType = Card;
    SourceTable = "E3 Budget Header";
    ApplicationArea = All;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the system-assigned entry number.';
                }
                field("Document No."; Rec."Document No.")
                {
                    AssistEdit = true;
                    ToolTip = 'Specifies the budget document number.';

                    trigger OnAssistEdit()
                    begin
                        if Rec.AssistEdit(xRec) then
                            CurrPage.Update(true);
                    end;

                    trigger OnValidate()
                    begin
                        if (Rec."Entry No." = 0) and (Rec."Document No." <> '') then
                            CurrPage.SaveRecord();
                    end;
                }
                field("Financial Year"; Rec."Financial Year")
                {
                    ToolTip = 'Specifies the financial year for the budget.';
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
                field("Release Date"; Rec."Release Date")
                {
                    ToolTip = 'Specifies the Saturday release date for the budget.';
                }
                field("Status"; Rec."Status")
                {
                    ToolTip = 'Specifies the approval status of the budget.';
                }
            }
            part(BudgetLines; "E3 Budget Lines")
            {
                Caption = 'Budget Lines';
                SubPageLink = "Document No." = field("Document No.");
                UpdatePropagation = Both;
            }
            group(Totals)
            {
                Caption = 'Totals';

                field("Total Budget"; Rec."Total Budget")
                {
                    ToolTip = 'Specifies the sum of budget amounts across all lines.';
                }
                field("Total Processed"; Rec."Total Processed")
                {
                    ToolTip = 'Specifies the sum of processed amounts across all lines.';
                }
                field("Total Remaining"; Rec."Total Remaining")
                {
                    ToolTip = 'Specifies the sum of remaining amounts across all lines.';
                }
            }
        }
    }
}
