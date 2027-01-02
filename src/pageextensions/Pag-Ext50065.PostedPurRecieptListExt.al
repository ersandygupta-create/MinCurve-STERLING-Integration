pageextension 50065 "Posted Pur Receipt List Ext" extends "Posted Purchase Receipts"
{
    layout
    {
        addafter("Location Code")
        {
            field("Vendor Invoice No."; Rec."Vendor Invoice No.")
            {
                ApplicationArea = All;
                Caption = 'Challan No.';
                ToolTip = 'Challan No.';
            }
            field("Posting Description"; Rec."Posting Description")
            {
                ApplicationArea = All;
                Editable = false;
                Caption = 'Posting Description';
                ToolTip = 'Specifies a posting description of the order.';
            }
            field("Capitalization Lines Created"; Rec."Capitalization Lines Created")
            {
                ApplicationArea = All;
                ToolTip = 'Shows whether capitalization lines have been created for this posted receipt.';
            }

        }

    }
    actions
    {
        addlast(Processing)
        {
            action(StartCapitalizationProcess)
            {
                ApplicationArea = All;
                Caption = 'Start Capitalization Process';
                Image = FixedAssets;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                AccessByPermission = tabledata "E3 Capitalization Line" = I;
                ToolTip = 'Create capitalization lines for the current posted purchase receipt and open the lines.';

                trigger OnAction()
                var
                    VoucherType: Record "E3 Voucher Type Master";
                    CapitalizationLine: Record "E3 Capitalization Line";
                    StartCapitalization: Codeunit "E3 Start Capitalization";

                begin
                    VoucherType.Reset();
                    VoucherType.SetRange(Code, rec."Voucher Type");
                    VoucherType.SetRange("Capex Order", true);
                    if VoucherType.IsEmpty() then
                        Error('Capex Order is false on Voucher Type %1', Rec."Voucher Type");
                    StartCapitalization.CreateLines(Rec, CapitalizationLine);
                    Page.Run(Page::"E3 Capitalization Lines", CapitalizationLine);
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        if UserSetup.Get(UserId) then
            if UserSetup."Purchase Resp. Ctr. Filter" <> '' then
                Rec.SetFilter(
                    "Responsibility Center",
                    UserSetup."Purchase Resp. Ctr. Filter");
    end;
}
