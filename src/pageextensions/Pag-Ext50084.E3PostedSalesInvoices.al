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
            action(E3GenerateEInvoice)
            {
                ApplicationArea = All;
                Caption = 'Generate e-Invoice';
                Image = CreateElectronicReminder;
                ToolTip = 'Request an IRN for each selected posted sales invoice.';

                trigger OnAction()
                var
                    Invoice: Record "Sales Invoice Header";
                    Log: Record "E3 e-Invoice Log";
                    Management: Codeunit "E3 E-Invoice Management";
                    SelectedCount: Integer;
                    GeneratedCount: Integer;
                    LastError: Text;
                begin
                    CurrPage.SetSelectionFilter(Invoice);
                    if not Invoice.FindSet() then
                        exit;

                    repeat
                        SelectedCount += 1;
                        Clear(Management);
                        ClearLastError();
                        Management.SetSalesInvoice(Invoice);
                        if Management.Run() then begin
                            Log.SetRange("Document Type", Log."Document Type"::Invoice);
                            Log.SetRange("Document No.", Invoice."No.");
                            if Log.FindLast() then
                                if Log."IRN Status" = Log."IRN Status"::Generated then
                                    GeneratedCount += 1
                                else
                                    LastError := StrSubstNo('%1: %2', Invoice."No.", Log."Process/Error Message");
                        end else
                            LastError := StrSubstNo('%1: %2', Invoice."No.", GetLastErrorText());
                    until Invoice.Next() = 0;

                    if LastError = '' then
                        Message('Generated e-invoices for %1 of %2 selected invoices.', GeneratedCount, SelectedCount)
                    else
                        Message('Generated e-invoices for %1 of %2 selected invoices. Last issue: %3', GeneratedCount, SelectedCount, LastError);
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
}
