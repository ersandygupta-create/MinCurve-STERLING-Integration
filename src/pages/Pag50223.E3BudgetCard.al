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
                Editable = BudgetEditable;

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
                    Editable = false;
                    ToolTip = 'Specifies the current status of the budget.';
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
            part(BudgetLines; "E3 Budget Lines")
            {
                Caption = 'Budget Lines';
                SubPageLink = "Document No." = field("Document No.");
                UpdatePropagation = Both;
                //  Editable = BudgetEditable;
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

    actions
    {
        area(Processing)
        {
            group(ReopenDoc)
            {
                Caption = 'Reopen';
                Image = ReOpen;
                action(Open)
                {
                    Caption = 'ReOpen';
                    Image = ReOpen;
                    ToolTip = 'Reopen Document';
                    trigger OnAction()
                    var
                        ReopenConfirmQst: Label 'Do you want to reopen this budget?';
                    begin
                        if Rec.Status = Rec.Status::Open then
                            exit;

                        if not Confirm(ReopenConfirmQst, false) then
                            exit;

                        Rec.Validate(Status, Rec.Status::Open);
                        Rec.Modify(true);
                        LogBudgetRevision(rec."Document No.");
                        CurrPage.Update(false);
                    end;
                }
            }
            group(RequestApproval)
            {
                Caption = 'Request Approval';
                Image = Approval;
                action(SendApproval)
                {
                    Caption = 'Send Approval Request';
                    Image = SendApprovalRequest;
                    Enabled = RevisionBudget;
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedOnly = true;
                    ToolTip = 'Sends the budget to the approvers configured in the Budget Approval Workflow.';

                    trigger OnAction()
                    begin
                        CurrPage.SaveRecord();
                        BudgetApproval.SendApprovalRequest(Rec);
                        Rec.Get(Rec."Entry No.");
                        CurrPage.Update(false);
                    end;
                }
                action(CancelApproval)
                {
                    Caption = 'Cancel Approval Request';
                    Image = CancelApprovalRequest;
                    Enabled = BudgetPendingApproval;
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedOnly = true;
                    ToolTip = 'Cancels the current approval request and reopens the budget.';

                    trigger OnAction()
                    begin
                        BudgetApproval.CancelApprovalRequest(Rec);
                        Rec.Get(Rec."Entry No.");
                        CurrPage.Update(false);
                    end;
                }
                action(ApprovalEntries)
                {
                    Caption = 'Approval Entries';
                    Image = Approvals;
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedOnly = true;
                    Enabled = Rec."Entry No." <> 0;
                    ToolTip = 'Shows the approval entries for this budget.';

                    trigger OnAction()
                    var
                        ApprovalEntry: Record "Approval Entry";
                    begin
                        ApprovalEntry.SetRange("Table ID", Database::"E3 Budget Header");
                        ApprovalEntry.SetRange("Record ID to Approve", Rec.RecordId());
                        Page.Run(Page::"Approval Entries", ApprovalEntry);
                    end;
                }
            }
        }
    }
    procedure LogBudgetRevision(DocumentNo: Code[20])
    var
        BudgetRevision: Record "E3 Budget Revision";
        NextRevisionNo: Integer;
    begin
        BudgetRevision.SetRange("Document No.", DocumentNo);
        if BudgetRevision.FindLast() then
            NextRevisionNo := BudgetRevision."Revision No." + 1
        else
            NextRevisionNo := 1;

        BudgetRevision.Init();
        BudgetRevision."Document No." := DocumentNo;
        BudgetRevision."Revision No." := NextRevisionNo;
        BudgetRevision."Revision Date" := CurrentDateTime();
        BudgetRevision."Revision By" := CopyStr(UserId(), 1, MaxStrLen(BudgetRevision."Revision By"));
        BudgetRevision.Insert(true);
    end;


    trigger OnAfterGetCurrRecord()
    var
        BudgetLine: Record "E3 Budget Line";
    begin
        RevisionBudget := true;
        if Rec.Status in [Rec.Status::Open, Rec.Status::Created,
        rec.Status::" ", rec.Status::Rejected] then
            BudgetEditable := true;
        BudgetLine.Reset();
        BudgetLine.SetRange("Document No.", Rec."Document No.");
        if Not BudgetLine.IsEmpty() then begin
            BudgetEditable := BudgetLine.CanEditBudget(rec."Document No.");
            RevisionBudget := BudgetLine.CanReviseBudget(rec."Document No.");

        end;

    end;

    var
        BudgetApproval: Codeunit "E3 Budget Approval Mgmt.";
        BudgetEditable: Boolean;
        BudgetPendingApproval: Boolean;
        RevisionBudget: Boolean;
}
