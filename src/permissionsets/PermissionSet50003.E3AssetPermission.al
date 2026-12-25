permissionset 50003 "E3 Asset Management"
{
    Assignable = true;
    Caption = 'HIS Permission Sets', MaxLength = 30;
    Permissions =
        table "E3 Asset Group Header" = X,
        tabledata "E3 Asset Group Header" = RIMD,
        table "E3 Asset Group Line" = X,
        tabledata "E3 Asset Group Line" = RIMD,
        tabledata "Dimension Value" = R,
        tabledata "FA Subclass" = R,
        tabledata "No. Series" = R,
        page "E3 Asset Group List" = X,
        page "E3 Asset Group Card" = X,
        page "E3 Asset Group Lines" = X,
        table "E3 Capitalization Line" = X,
        tabledata "E3 Capitalization Line" = RIMD,
        page "E3 Capitalization Lines" = X,
        table "E3 Fixed Asset Transfer" = X,
        tabledata "E3 Fixed Asset Transfer" = RIMD,
        page "E3 Asset Transfer" = X;
}
