page 50227 "E3 Asset Group Lines"
{
    Caption = 'Asset Group Lines';
    PageType = ListPart;
    SourceTable = "E3 Asset Group Line";
    ApplicationArea = All;
    DelayedInsert = true;
    PopulateAllFields = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the asset group code.';
                    Editable = false;
                }
                field("Description"; Rec."Description")
                {
                    ToolTip = 'Specifies the description.';
                }
                field("Default Assets Name"; Rec."Default Assets Name")
                {
                    ToolTip = 'Specifies the default name for assets.';
                }
                field("Unit Code"; Rec."Unit Code")
                {
                    ToolTip = 'Specifies the Global Dimension 1 value for the unit.';
                }
                field("No. Sequence"; Rec."No. Sequence")
                {
                    ToolTip = 'Specifies the number series for the group and unit.';
                }
                field("FA Sub Class"; Rec."FA Sub Class")
                {
                    ToolTip = 'Specifies the fixed asset subclass.';
                }
                field("Depreciation Years"; Rec."Depreciation Years")
                {
                    ToolTip = 'Specifies the depreciation period in years.';
                }
                field("Depreciation Method"; Rec."Depreciation Method")
                {
                    ToolTip = 'Specifies the depreciation method for the group and unit.';
                }
                field("Depreciation %"; Rec."Depreciation %")
                {
                    ToolTip = 'Specifies the depreciation percentage.';
                }
                field("FA Class Code"; Rec."FA Class Code")
                {
                    ApplicationArea = All;
                    Caption = 'FA Class Code';
                    ToolTip = 'Specifies the class that the fixed asset belongs to.';
                }

                field("Depreciation Book Code"; Rec."Depreciation Book Code")
                {
                    ApplicationArea = All;
                    Caption = 'Depreciation Book Code';
                    ToolTip = 'Specifies the code for the depreciation book to which the line will be posted if you have selected Fixed Asset in the Type field for this line.';
                }

                field("FA Posting Group"; Rec."FA Posting Group")
                {
                    ApplicationArea = All;
                    Caption = 'FA Posting Group';
                    ToolTip = 'Specifies which posting group is used for the depreciation book when posting fixed asset transactions.';
                }

                field("Gen. Prod. Posting Group"; Rec."Gen. Prod. Posting Group")
                {
                    ApplicationArea = All;
                    Caption = 'Gen. Prod. Posting Group';
                    ToolTip = 'Specifies the general product posting group.';
                }
                field("Lookup Key"; Rec.GetLookupKey())
                {
                    ToolTip = 'Shows the group code and unit code together for reference.';
                    Caption = 'Key';
                    Editable = false;
                }
            }
        }
    }
}
