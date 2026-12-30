tableextension 50055 "Bank Account" extends "Bank Account"
{
    fields
    {
        field(50050; "Opening Balance"; Decimal)
        {
            CalcFormula = sum("Bank Account Ledger Entry"."Amount (LCY)" where("Bank Account No." = field("No."),
                       "Posting Date" = field("Opening Filter"),
                       "Global Dimension 1 Code" = field("Global Dimension 1 Filter"),
                       "Global Dimension 2 Code" = field("Global Dimension 2 Filter")));

            Caption = 'Opening Balance';
            FieldClass = FlowField;
            Editable = false;

        }
        field(50051; "Opening Filter"; Date)
        {
            Caption = 'Opening Filter';
            FieldClass = FlowFilter;

        }
        field(50052; "Server Code"; Text[30])
        {
            Caption = 'Server Code';
            DataClassification = CustomerContent;
        }
        field(50053; "Client Code"; Text[30])
        {
            Caption = 'Client Code';
            DataClassification = CustomerContent;
        }
        field(50054; "Client Code 1"; Text[30])
        {
            Caption = 'Client Code 1';
            DataClassification = CustomerContent;
        }

        modify("Date Filter")
        {
            trigger OnAfterValidate()
            begin
                SETRANGE("Opening Filter", CLOSINGDATE(GETRANGEMIN("Date Filter") - 1));
            end;
        }
    }
    trigger OnBeforeRename()
    begin
        if (Rec."No." <> xRec."No.") and (xRec."No." <> '') then
            Error('You cannot modify the Bank No.');
    end;

    trigger OnBeforeInsert()
    var
        UserSetup: Record "User Setup";
    begin
        if not UserSetup.Get(UserId()) then
            Error('User Setup is not configured for user %1.', UserId());

        if not UserSetup."Bank Account Insert" then
            Error(
                'You do not have permission to create a new Bank Account. ' +
                'Please contact your administrator.');
    end;

    trigger OnBeforeModify()
    var
        UserSetup: Record "User Setup";
    begin
        if not UserSetup.Get(UserId()) then
            Error('User Setup is not configured for user %1.', UserId());

        if not UserSetup."Bank Account Modify" then
            Error(
                'You do not have permission to modify Bank Account %1. ' +
                'Please contact your administrator.',
                Rec."No.");
    end;

    trigger OnBeforeDelete()
    var
        UserSetup: Record "User Setup";
    begin
        if not UserSetup.Get(UserId()) then
            Error('User Setup is not configured for user %1.', UserId());

        if not UserSetup."Bank Account Delete" then
            Error(
                'You do not have permission to delete Bank Account %1. ' +
                'Please contact your administrator.',
                Rec."No.");
    end;

}

