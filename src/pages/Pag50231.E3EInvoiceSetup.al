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
        area(Content)
        {
            group("General")
            {
                field("Integration Enabled"; Rec."Integration Enabled")
                {
                    ApplicationArea = All;
                }
                field("Integration Mode"; Rec."Integration Mode")
                {
                    ApplicationArea = All;
                }
                field("Auto Generate E-Invoice"; Rec."Auto Generate E-Invoice")
                {
                    ApplicationArea = All;
                }
                field("E-Waybill by IRN Enabled"; Rec."E-Waybill by IRN Enabled")
                {
                    ApplicationArea = All;
                }
                field("Show Schema Messsage"; Rec."Show Schema Messsage")
                {
                    ApplicationArea = All;
                }
                field("Save Request And Response"; Rec."Save Request And Response")
                {
                    ApplicationArea = All;
                }
            }
            group("E-Invoice APIs")
            {
                field("User ID"; Rec."User ID")
                {
                    ApplicationArea = All;
                }
                field("Password"; Rec."Password")
                {
                    ApplicationArea = All;
                }
                field("Host"; Rec."Host")
                {
                    ApplicationArea = All;
                }
                field("Group Line Items"; Rec."Group Line Items")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field("Authentication API"; Rec."Authentication API")
                {
                    ApplicationArea = All;
                }
                field("Generate IRN API"; Rec."Generate IRN API")
                {
                    ApplicationArea = All;
                }
                field("Cancel IRN API"; Rec."Cancel IRN API")
                {
                    ApplicationArea = All;
                }
                field("Get Invoice by IRN API"; Rec."Get Invoice by IRN API")
                {
                    ApplicationArea = All;
                }
                field("E-Invoice by Doc. Details API"; Rec."E-Invoice by Doc. Details API")
                {
                    ApplicationArea = All;
                }
            }
            group("E-Waybill APIs")
            {
                field("Generate E-Waybill by IRN API"; Rec."Generate E-Waybill by IRN API")
                {
                    ApplicationArea = All;
                }
                field("Get E-Waybill Details API"; Rec."Get E-Waybill Details API")
                {
                    ApplicationArea = All;
                }
            }
            group("Demo")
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

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get('') then begin
            Rec.Init();
            Rec."Primary Key" := '';
            Rec.Insert(true);
        end;
        Rec.SetRange("Primary Key", '');
    end;
}

