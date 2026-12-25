pageextension 50066 "Posted Purch Receipt Card Ext" extends "Posted Purchase Receipt"
{
    layout
    {
        addbefore("Quote No.")
        {
            field("Posting Description"; Rec."Posting Description")
            {
                ApplicationArea = All;
                Editable = false;
                Caption = 'Posting Description';
                ToolTip = 'Specifies a posting description of the order.';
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
                    CapitalizationLine: Record "E3 Capitalization Line";
                    VoucherType: Record "E3 Voucher Type Master";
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
}
