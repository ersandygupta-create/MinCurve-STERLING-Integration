table 50062 "E3 FY Year"
{
    Caption = 'Financial Year';
    DataClassification = CustomerContent;
    LookupPageId = "E3 FY Year List";
    DrillDownPageId = "E3 FY Year List";

    fields
    {
        field(1; Code; Code[10])
        {
            Caption = 'Code';
            NotBlank = true;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
    }

    keys
    {
        key(PK; Code)
        {
            Clustered = true;
        }
    }
}