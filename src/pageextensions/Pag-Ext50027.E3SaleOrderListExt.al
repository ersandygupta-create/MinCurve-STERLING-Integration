pageextension 50027 "E3 Sale Order List" extends "Sales Order List"
{
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        UserSetup.Get(UserId());

        if not UserSetup."Sales Order" then
            Error('You do not have permission to open Sales Order.');

        if UserSetup.Get(UserId) then
            if UserSetup."Sales Resp. Ctr. Filter" <> '' then
                Rec.SetFilter(
                    "Responsibility Center",
                    UserSetup."Sales Resp. Ctr. Filter");
    end;
}