permissionset 50004 "E3 E-Invoice"
{
    Assignable = true;
    Caption = 'Mindcurve e-Invoice', MaxLength = 30;
    Permissions =
        tabledata "E3 E-Invoice Setup" = RIMD,
        tabledata "E3 e-Invoice Log" = RIMD,
        table "E3 E-Invoice Setup" = X,
        table "E3 e-Invoice Log" = X,
        page "E3 E-Invoice Setup" = X,
        page "E3 e-Invoice Logs" = X;
}

