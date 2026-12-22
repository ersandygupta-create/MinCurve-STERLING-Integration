pageextension 50078 "E3 Payment Journal" extends "Payment Journal"
{
    layout
    {
        addafter("Bal. Account No.")
        {
            field("Purchase Order No."; Rec."Purchase Order No.")
            {
                ApplicationArea = All;
                //Editable = IsEditable;
                ToolTip = 'Purchase Order No.';
                Caption = 'Purchase Order No.';
            }

            field("Document No"; Rec."Document No")
            {
                ToolTip = 'Advance Document No.';
                ApplicationArea = All;
                //Editable = IsEditable;
                Caption = 'Advance Document No.';
                // trigger OnValidate()
                // begin
                //     if Rec."Document No" <> '' then
                //         restrict := true;
                // end;
            }
        }
    }

    actions
    {
        addafter("Void &All Checks")
        {
            action("Axis Print Check")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Multiple Vendor Check Print A';
                Image = Report;
                RunObject = report "Axis Bank Check_M";
                RunPageMode = Edit;
            }
            action("Check Print Check")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Check Print H';
                Image = Report;
                RunObject = report "Bank Check H";
                RunPageMode = Edit;
            }

        }
    }
}