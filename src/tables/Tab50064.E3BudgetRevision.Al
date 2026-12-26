table 50064 "E3 Budget Revision"
{
    Caption = 'Budget Revision';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            DataClassification = CustomerContent;
            TableRelation = "E3 Budget Header"."Document No.";
        }
        field(2; "Revision No."; Integer)
        {
            Caption = 'Revision No.';
            DataClassification = SystemMetadata;
        }
        field(3; "Revision Date"; DateTime)
        {
            Caption = 'Revision Date';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        field(4; "Revision By"; Code[50])
        {
            Caption = 'Revision By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Document No.", "Revision No.")
        {
            Clustered = true;
        }
    }
}
