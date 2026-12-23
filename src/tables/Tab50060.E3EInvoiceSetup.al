table 50060 "E3 E-Invoice Setup"
{
    Caption = 'Mindcurve E-Invoice Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Integer)
        {
            Caption = 'Primary Key';
        }
        field(2; "Integration Mode"; Option)
        {
            Caption = 'Integration Mode';
            OptionMembers = Sandbox,Production;
        }
        field(3; "Integration Enabled"; Boolean)
        {
            Caption = 'Integration Enabled';
        }
        field(4; "Auto Sync Enabled"; Boolean)
        {
            Caption = 'Auto Sync Enabled';
        }
        field(5; "Show Payload"; Boolean)
        {
            Caption = 'Show Payload';
        }
        field(6; "User GSTN"; Code[20])
        {
            Caption = 'User GSTN';
        }
        field(7; "User ID"; Text[250])
        {
            Caption = 'User ID';
        }
        field(8; "Password"; Text[100])
        {
            Caption = 'Password';
            ExtendedDatatype = Masked;
        }
        field(9; "Base URL"; Text[250])
        {
            Caption = 'Base URL';

            trigger OnValidate()
            begin
                "Generate E-Invoice API" := OperationUrl('generate');
                "Cancel E-Invoice API" := OperationUrl('cancel');
                "Get E-Invoice by IRN API" := OperationUrl('GETIRN');
                "Generate E-Waybill by IRN API" := OperationUrl('generate_ewaybill');
                "Get E-Waybill Details API" := OperationUrl('GETEWAYBILLBYIRN');
                "Get E-Invoice Details API" := OperationUrl('GetIRNByDocDetails');
            end;
        }
        field(10; "Authentication API"; Text[250])
        {
            Caption = 'Authentication API';
        }
        field(11; "Generate E-Invoice API"; Text[250])
        {
            Caption = 'Generate E-Invoice API';
        }
        field(12; "Cancel E-Invoice API"; Text[250])
        {
            Caption = 'Cancel E-Invoice API';
        }
        field(13; "Get E-Invoice by IRN API"; Text[250])
        {
            Caption = 'Get E-Invoice by IRN API';
        }
        field(14; "Generate E-Waybill by IRN API"; Text[250])
        {
            Caption = 'Generate E-Waybill by IRN API';
        }
        field(15; "Get E-Waybill Details API"; Text[250])
        {
            Caption = 'Get E-Waybill Details API';
        }
        field(16; "Get E-Invoice Details API"; Text[250])
        {
            Caption = 'Get E-Invoice Details API';
        }
        field(17; "Save Request"; Boolean)
        {
            Caption = 'Save Request';
        }
        field(18; "Save Path"; Text[250])
        {
            Caption = 'Save Path';
        }
        field(19; "Demo City"; Text[50])
        {
            Caption = 'Demo City';
        }
        field(20; "Demo Post Code"; Code[10])
        {
            Caption = 'Demo Post Code';
        }
        field(21; "Demo GSTIN"; Code[16])
        {
            Caption = 'Demo GSTIN';
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    local procedure OperationUrl(Operation: Text): Text[250]
    var
        Separator: Text[1];
        Url: Text;
    begin
        if "Base URL" = '' then
            exit('');
        Separator := '?';
        if "Base URL".Contains('?') then
            Separator := '&';
        Url := "Base URL" + Separator + 'type=' + Operation;
        if StrLen(Url) > MaxStrLen("Base URL") then
            Error('The operation URL exceeds 250 characters.');
        exit(CopyStr(Url, 1, MaxStrLen("Base URL")));
    end;
}
