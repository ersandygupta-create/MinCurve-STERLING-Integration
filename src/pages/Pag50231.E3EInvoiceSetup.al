page 50231 "E3 E-Invoice Setup"
{
    Caption = 'Mindcurve e-Invoice Setup';
    PageType = Card;
    SourceTable = "E3 E-Invoice Setup";
    ApplicationArea = All;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Integration Enabled"; Rec."Integration Enabled")
                {
                }
                field("Integration Mode"; Rec."Integration Mode")
                {
                }
                field("User Name"; Rec."User ID")
                {
                }
                field(Password; Rec.Password)
                {
                    ExtendedDatatype = Masked;
                }
                field("Auto Sync Enabled"; Rec."Auto Sync Enabled")
                {
                }
                field("Show Payload"; Rec."Show Payload")
                {
                }
            }
            group(API)
            {
                Caption = 'API';
                field("Base URL"; Rec."Base URL")
                {
                }
                field("Generate E-Invoice API"; Rec."Generate E-Invoice API")
                {
                }
                field("Cancel E-Invoice API"; Rec."Cancel E-Invoice API")
                {
                }
                field("Get E-Invoice by IRN API"; Rec."Get E-Invoice by IRN API")
                {
                }
                field("Generate E-Waybill by IRN API"; Rec."Generate E-Waybill by IRN API")
                {
                }
                field("Get E-Waybill Details API"; Rec."Get E-Waybill Details API")
                {
                }
                field("Get E-Invoice Details API"; Rec."Get E-Invoice Details API")
                {
                }
            }
            group(Other)
            {
                field("Save Request"; Rec."Save Request")
                {
                }
                field("Save Path"; Rec."Save Path")
                {
                }
            }
            group(Demo)
            {
                field("Demo GSTIN"; Rec."Demo GSTIN")
                {
                    ApplicationArea = All;
                }
                field("Demo City"; Rec."Demo City")
                {
                    ApplicationArea = All;
                }
                field("Demo Post Code"; Rec."Demo Post Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
    }
}

