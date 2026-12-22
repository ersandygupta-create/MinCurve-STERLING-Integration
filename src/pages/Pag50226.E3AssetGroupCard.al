page 50226 "E3 Asset Group Card"
{
    Caption = 'Asset Group Card';
    PageType = Card;
    SourceTable = "E3 Asset Group Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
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
            part(AssetGroupLines; "E3 Asset Group Lines")
            {
                Caption = 'Lines';
                SubPageLink = Code = field(Code);
            }
        }
    }
}
