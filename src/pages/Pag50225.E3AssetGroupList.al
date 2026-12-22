page 50225 "E3 Asset Group List"
{
    Caption = 'Asset Groups';
    PageType = List;
    SourceTable = "E3 Asset Group Header";
    CardPageId = "E3 Asset Group Card";
    ApplicationArea = All;
    UsageCategory = Administration;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Groups)
            {
                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the asset group code.';
                }
                field("Description"; Rec."Description")
                {
                    ToolTip = 'Specifies the description.';
                }
                field("Default Assets Name"; Rec."Default Assets Name")
                {
                    ToolTip = 'Specifies the default name for assets.';
                }
            }
        }
    }
}
