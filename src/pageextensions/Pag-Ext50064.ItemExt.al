pageextension 50064 "Item Ext" extends "Item Card"
{
    layout
    {
        addlast(Content)
        {
            group(AssetsAttributes)
            {
                Caption = 'Assets Attributes';

                field("Capitalisation Type"; Rec."Capitalisation Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the capitalisation type for the item.';
                }
                field("Assets Group Code"; Rec."Assets Group Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the asset group code for the item.';
                }
                field("Assets Group"; Rec."Assets Group")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the asset group name for the item.';
                }
            }
        }
    }
    actions
    {
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Rec.TestField("Base Unit of Measure");
        exit(true);
    end;

}