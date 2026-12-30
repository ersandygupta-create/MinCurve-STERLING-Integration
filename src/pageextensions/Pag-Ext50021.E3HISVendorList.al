pageextension 50021 "E3 HIS Vendor List" extends "Vendor List"
{
    layout
    {
        addafter(Name)
        {
            field("P.A.N. No."; Rec."P.A.N. No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the P.A.N. No. field.';
            }
            field("GST Registration No."; Rec."GST Registration No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the GST Registration No. field.';
            }
            field("MSME Type"; Rec."E3 MSME Type")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the MSME Type field.';
            }
            field("MSME No."; Rec."E3 MSME No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the MSME No. field.';
            }
            field("Type Of Enterprises"; Rec."Type Of Enterprises")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Type Of Enterprises field.';
            }
            field("Activity Type"; Rec."Activity Type")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Activity Type field.';
            }
        }
    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
        ResponsibilityCenter: Record "Responsibility Center";
    begin
        if not UserSetup.Get(UserId()) then
            exit;
        if not UserSetup."Vendor View" then
            Error('You are not authorized to view Vendor records. Please contact your administrator.');

        if UserSetup."Purchase Resp. Ctr. Filter" = '' then
            exit;

        if not ResponsibilityCenter.Get(UserSetup."Purchase Resp. Ctr. Filter") then
            exit;

        if ResponsibilityCenter."Global Dimension 1 Code" <> '' then
            Rec.SetRange(
                "Global Dimension 1 Filter",
                ResponsibilityCenter."Global Dimension 1 Code");
    end;
}
