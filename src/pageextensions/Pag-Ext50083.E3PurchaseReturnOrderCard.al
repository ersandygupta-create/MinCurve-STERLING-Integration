pageextension 50094 "E3 Purchase Return Order Ext" extends "Purchase Return Order"
{
    layout
    {
        modify("Buy-from Vendor No.")
        {
            Editable = Rec."Buy-from Vendor No." = '';
        }
        modify("Buy-from Vendor Name")
        {
            Editable = Rec."Buy-from Vendor Name" = '';
        }
        addbefore("No.")
        {
            field("Voucher Type"; Rec."Voucher Type")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies a value Voucher Type';
            }
        }
    }
}
