pageextension 50015 "E3 HIS Purch. Invoice Subform" extends "Purch. Invoice Subform"
{
    layout
    {
        addafter("Qty. to Assign")
        {
            field("GST Reverse Charge"; Rec."GST Reverse Charge")
            {
                ApplicationArea = All;
                Editable = TRUE;
                ToolTip = 'Specifies the value of the GST Reverse Charge field.';
            }
        }
        addafter("Unit of Measure Code")
        {
            field("Pack Size"; Rec."Pack Size")
            {
                Caption = 'Pack Size';
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Pack Size field.';
            }
        }
    }
    actions
    {
        addafter(GetReceiptLines)
        {
            action(GetCapitalizationLines)
            {
                ApplicationArea = All;
                Caption = 'Get Capitalization Lines';
                Image = Receipt;
                Ellipsis = true;
                ToolTip = 'Add the reference assets from selected capitalization lines as fixed asset lines.';

                trigger OnAction()
                var
                    PurchaseHeader: Record "Purchase Header";
                    CapitalizationLine: Record "E3 Capitalization Line";
                    GetCapitalization: Codeunit "E3 Get Capitalization Lines";
                    CapitalizationPicker: Page "E3 Get Capitalization Lines";
                begin
                    PurchaseHeader.Get(Rec."Document Type", Rec."Document No.");
                    PurchaseHeader.TestStatusOpen();
                    PurchaseHeader.TestField("Buy-from Vendor No.");
                    CapitalizationLine.SetRange("Vendor Code", PurchaseHeader."Buy-from Vendor No.");
                    CapitalizationLine.SetRange("Get Capitalization Line", false);
                    CapitalizationLine.SetFilter("Reference Asset No.", '<>%1', '');
                    CapitalizationPicker.SetTableView(CapitalizationLine);
                    CapitalizationPicker.LookupMode(true);
                    if CapitalizationPicker.RunModal() <> Action::LookupOK then
                        exit;

                    CapitalizationPicker.GetSelection(CapitalizationLine);
                    GetCapitalization.ImportSelection(PurchaseHeader, CapitalizationLine);
                    RedistributeTotalsOnAfterValidate();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

