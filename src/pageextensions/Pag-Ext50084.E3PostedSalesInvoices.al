pageextension 50084 "E3 Posted Sales Invoices" extends "Posted Sales Invoices"
{
    layout
    {
        addafter("No.")
        {
            field("E3 IRN Status"; Rec."IRN Status")
            {
                ApplicationArea = All;
                ToolTip = 'Shows the IRN status recorded in the e-invoice log.';
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action("Generate e-Invoice")
            {
                Caption = 'Generate e-Invoice';
                Image = CreateElectronicReminder;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = All;

                trigger OnAction()
                var
                    eInvoice: Codeunit 50040;
                    PostedInvoice: Record "Sales Invoice Header";
                    EInvoiceLog: Record "E3 e-Invoice Log";
                    LastIssue: Text;
                    LastCallStack: Text;
                    TotalRecToProcess: Integer;
                    NoOfRecProcessed: Integer;
                    Win: Dialog;
                    ProcessingMsg: Label 'Processing #1################################';
                begin
                    CurrPage.SETSELECTIONFILTER(SalesInvHeader);
                    IF SalesInvHeader.FINDSET THEN BEGIN
                        if GuiAllowed() then
                            Win.Open(ProcessingMsg);
                        TotalRecToProcess := SalesInvHeader.COUNT;
                        REPEAT
                            if GuiAllowed() then
                                Win.Update(1, SalesInvHeader."No.");
                            CLEAR(eInvoice);
                            ClearLastError();
                            eInvoice.SetSalesInvHeader(SalesInvHeader);
                            if eInvoice.Run() then begin
                                PostedInvoice.Get(SalesInvHeader."No.");
                                if PostedInvoice."IRN Hash" <> '' then
                                    NoOfRecProcessed += 1
                                else begin
                                    Clear(LastCallStack);
                                    EInvoiceLog.SetRange("Document Type", EInvoiceLog."Document Type"::Invoice);
                                    EInvoiceLog.SetRange("Document No.", SalesInvHeader."No.");
                                    if EInvoiceLog.FindLast() and (EInvoiceLog."Error Message" <> '') then
                                        LastIssue := StrSubstNo('%1: %2', SalesInvHeader."No.", EInvoiceLog."Error Message")
                                    else
                                        LastIssue := StrSubstNo('%1: No IRN was saved. Check the e-invoice log.', SalesInvHeader."No.");
                                end;
                            end else begin
                                LastIssue := StrSubstNo('%1: %2', SalesInvHeader."No.", GetLastErrorText());
                                LastCallStack := GetLastErrorCallStack();
                            end;
                        UNTIL SalesInvHeader.NEXT = 0;
                        if GuiAllowed() then
                            Win.Close();
                        if LastIssue = '' then
                            Message('Generated IRNs for %1 of %2 selected invoices.', NoOfRecProcessed, TotalRecToProcess)
                        else if LastCallStack = '' then
                            Message('Generated IRNs for %1 of %2 selected invoices. Last issue: %3', NoOfRecProcessed, TotalRecToProcess, LastIssue)
                        else
                            Message('Generated IRNs for %1 of %2 selected invoices. Last issue: %3\AL call stack:\%4', NoOfRecProcessed, TotalRecToProcess, LastIssue, LastCallStack);
                    END;
                end;
            }
            action(E3ShowEInvoiceLog)
            {
                ApplicationArea = All;
                Caption = 'e-Invoice Logs';
                Image = ElectronicNumber;
                RunObject = page "E3 e-Invoice Logs";
                RunPageLink = "Document Type" = const(Invoice), "Document No." = field("No.");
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

    var
        SalesInvHeader: Record "Sales Invoice Header";
}
