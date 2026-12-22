page 50219 "E3 Voucher Type List"
{
    PageType = List;
    SourceTable = "E3 Voucher Type Master";
    ApplicationArea = All;
    UsageCategory = Lists;
    Caption = 'Voucher Type List';

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Code; Rec.Code)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the voucher type code.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the voucher type description.';
                }
                field("Entry Type"; Rec."Entry Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the voucher entry type.';
                }
                field("Capex Order"; Rec."Capex Order")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the voucher type is for a Capex order.';
                }
                field("Order Nos."; Rec."Order Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the order number series.';
                }
                field("Purchase Return Order Nos."; Rec."Purchase Return Order Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the purchase return order number series.';
                }
                field("Purchase Invoice Nos."; Rec."Purchase Invoice Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the purchase invoice number series.';
                }
                field("Purchase Credit Nos."; Rec."Purchase Credit Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the purchase credit number series.';
                }
                field("Responsibility Center"; Rec."Responsibility Center")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the responsibility center.';
                }
                field("Advance Document Nos."; Rec."Advance Document Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the advance document number series.';
                }
                field("Finance Doc. No."; Rec."Finance Doc. No.")
                {
                    ApplicationArea = all;
                }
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