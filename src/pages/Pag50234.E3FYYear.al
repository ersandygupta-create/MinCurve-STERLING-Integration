page 50290 "E3 FY Year List"
{
    PageType = List;
    SourceTable = "E3 FY Year";
    Caption = 'Financial Years';
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Code; Rec.Code)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a value code field.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a value description field.';
                }
            }
        }
    }
}