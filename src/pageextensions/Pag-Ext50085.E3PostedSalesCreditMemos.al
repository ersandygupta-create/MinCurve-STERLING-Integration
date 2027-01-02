pageextension 50085 "E3 Posted Sales Credit Memos" extends "Posted Sales Credit Memos"
{
    actions
    {
        addlast(Processing)
        {
            action(E3GenerateEInvoice)
            {
                ApplicationArea = All;
                Caption = 'Generate IRN (MindCurve)';
                Image = CreateElectronicReminder;
                ToolTip = 'Request an IRN for the current posted sales credit memo.';

                trigger OnAction()
                var
                    Management: Codeunit "E3 E-Invoice Management";
                begin
                    if Management.GenerateSalesCreditMemo(Rec) then
                        Message('Generated the e-invoice for credit memo %1.', Rec."No.")
                    else
                        Message('Generation failed for credit memo %1. See e-Invoice Logs for details.', Rec."No.");
                end;
            }
            action(E3ShowEInvoiceLog)
            {
                ApplicationArea = All;
                Caption = 'e-Invoice Logs';
                Image = ElectronicNumber;
                RunObject = page "E3 e-Invoice Logs";
                RunPageLink = "Document Type" = const("Credit Memo"), "Document No." = field("No.");
            }
        }
    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        if UserSetup.Get(UserId) then
            if UserSetup."Sales Resp. Ctr. Filter" <> '' then
                Rec.SetFilter(
                    "Responsibility Center",
                    UserSetup."Sales Resp. Ctr. Filter");
    end;
}
