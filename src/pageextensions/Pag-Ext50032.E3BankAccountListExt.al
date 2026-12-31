pageextension 50032 "E3 Bank Account List Ext" extends "Bank Account List"
{
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        if not UserSetup.Get(UserId()) then
            Error('User Setup is not configured for user %1.', UserId());

        if not UserSetup."Bank Account View" then
            Error(
                'You do not have permission to view Bank Account records. ' +
                'Please contact your administrator.');
    end;
}