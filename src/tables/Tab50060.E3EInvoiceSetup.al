table 50060 "E3 E-Invoice Setup"
{
    Caption = 'Mindcurve E-Invoice Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Integration Enabled"; Boolean)
        {
            Caption = 'Integration Enabled';
        }
        field(3; "Auto Generate E-Invoice"; Boolean)
        {
            Caption = 'Auto Generate E-Invoice';
        }
        field(4; "Show Schema Messsage"; Boolean)
        {
            Caption = 'Show Schema Messsage';
        }
        field(5; "Save Request And Response"; Boolean)
        {
            Caption = 'Save Request And Response';
        }
        field(6; "Integration Mode"; Option)
        {
            Caption = 'Integration Mode';
            OptionMembers = " ",Sandbox,Production;
        }
        field(10; "User ID"; Text[150])
        {
            Caption = 'User ID';
        }
        field(11; "Password"; Text[50])
        {
            Caption = 'Password';
            ExtendedDatatype = Masked;
        }
        field(12; "Demo Post Code"; Code[6])
        {
            Caption = 'Demo Post Code';
        }
        field(13; "Demo City"; Text[50])
        {
            Caption = 'Demo City';
        }
        field(14; "Demo GSTIN"; Code[15])
        {
            Caption = 'Demo GSTIN';
        }
        field(15; "Host"; Text[150])
        {
            Caption = 'Host';
        }
        field(16; "Generate IRN API"; Text[250])
        {
            Caption = 'Generate IRN API';
        }
        field(17; "Cancel IRN API"; Text[250])
        {
            Caption = 'Cancel IRN API';
        }
        field(18; "Get Invoice by IRN API"; Text[250])
        {
            Caption = 'Get Invoice by IRN API';
        }
        field(19; "Generate E-Waybill by IRN API"; Text[250])
        {
            Caption = 'Generate E-Waybill by IRN API';
        }
        field(20; "Get E-Waybill Details API"; Text[250])
        {
            Caption = 'Get E-Waybill Details API';
        }
        field(21; "E-Invoice by Doc. Details API"; Text[250])
        {
            Caption = 'E-Invoice by Doc. Details API';
        }
        field(22; "Authentication API"; Text[250])
        {
            Caption = 'Authentication API';
        }
        field(25; "E-Waybill by IRN Enabled"; Boolean)
        {
            Caption = 'E-Waybill by IRN Enabled';
        }
        field(26; "Group Line Items"; Boolean)
        {
            Caption = 'Group Line Items';
        }
    }
    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}

