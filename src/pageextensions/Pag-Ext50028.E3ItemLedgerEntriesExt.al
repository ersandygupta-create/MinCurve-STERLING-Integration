pageextension 50028 "E3 Item Ledger Entry Ext" extends "Item Ledger Entries"
{
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        if not UserSetup.Get(UserId()) then
            exit;

        if not UserSetup."Item Ledger View" then
            Error('You do not have permission to open Item Ledger Entries. Please contact your administrator.');
    end;
}