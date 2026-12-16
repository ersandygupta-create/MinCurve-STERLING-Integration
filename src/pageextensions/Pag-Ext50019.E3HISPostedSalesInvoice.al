pageextension 50019 "E3 HIS Posted Sales Invoice" extends "Posted Sales Invoice"
{
    layout
    {
        addlast(General)
        {
            field("E3 RCM"; Rec."E3 RCM")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the RCM field.';
            }
        }
        addlast(FactBoxes)
        {
            part(E3EInvoiceQR; "E3 E-Invoice QR FactBox")
            {
                ApplicationArea = All;
                AccessByPermission = tabledata "E3 e-Invoice Log" = R;
                SubPageLink = "Document Type" = const(Invoice), "Document No." = field("No.");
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
                AccessByPermission = codeunit "E3 E-Invoice Management" = X;
                Caption = 'Generate e-Invoice';
                Image = CreateElectronicReminder;
                ToolTip = 'Requests an IRN and signed QR code for this posted sales invoice.';

                trigger OnAction()
                var
                    Management: Codeunit "E3 E-Invoice Management";
                begin
                    if Management.GenerateSalesInvoice(Rec) then begin
                        Rec.CalcFields("QR Code");
                        if Rec."QR Code".HasValue() then
                            Message('Generated the IRN and QR image for invoice %1.', Rec."No.")
                        else
                            Message('Generated the IRN for invoice %1. See e-Invoice Logs for the QR image issue.', Rec."No.");
                    end else
                        Message('Generation failed for invoice %1. See e-Invoice Logs for details.', Rec."No.");
                    CurrPage.Update(false);
                end;
            }
            action(E3CreateQRCodeImage)
            {
                ApplicationArea = All;
                AccessByPermission = codeunit "E3 E-Invoice Management" = X;
                Caption = 'Create QR Image';
                Image = Picture;
                ToolTip = 'Creates the FactBox image from an existing signed QR code saved in the e-invoice log.';

                trigger OnAction()
                var
                    Management: Codeunit "E3 E-Invoice Management";
                begin
                    Management.CreatePostedInvoiceQRImage(Rec."No.");
                    Rec.Get(Rec."No.");
                    CurrPage.Update(false);
                end;
            }
            action(E3ShowEInvoiceLogs)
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
