permissionset 50002 "E3 Budget Permission"
{
    Assignable = true;
    Caption = 'Budget Management', MaxLength = 30;

    Permissions =
        table "E3 Budget Header" = X,
        tabledata "E3 Budget Header" = RIMD,
        table "E3 Budget Line" = X,
        tabledata "E3 Budget Line" = RIMD,
        tabledata "Dimension Value" = R,
        tabledata "Purchases & Payables Setup" = R,
        codeunit "No. Series" = X,
        table "E3 Budget Utilization Log" = X,
        tabledata "E3 Budget Utilization Log" = RIMD,
        codeunit "E3 Budget Approval Mgmt." = X,
        page "E3 Budget List" = X,
        page "E3 Budget Card" = X,
        page "E3 Budget Lines" = X,
        tabledata "E3 FY Year" = RIMD,
        table "E3 FY Year" = X,
        page "E3 FY Year List" = X,
        table "E3 Financial Year" = X,
        tabledata "E3 Financial Year" = RIMD,
        table "E3 Budget Revision" = X,
        tabledata "E3 Budget Revision" = RIMD,
        page "E3 Financial Year List" = X;

}
