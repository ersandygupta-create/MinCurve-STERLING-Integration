page 50230 "E3 Get Capitalization Lines"
{
    Caption = 'Get Capitalization Lines';
    PageType = List;
    SourceTable = "E3 Capitalization Line";
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Receipt No."; Rec."Receipt No.") { }
                field("GRN Line No."; Rec."GRN Line No.") { }
                field("Split Sequence"; Rec."Split Sequence") { }
                field("Item No."; Rec."Item No.") { }
                field(Description; Rec.Description) { }
                field(Quantity; Rec.Quantity) { }
                field("Reference Asset No."; Rec."Reference Asset No.") { }
            }
        }
    }

    procedure GetSelection(var CapitalizationLine: Record "E3 Capitalization Line")
    begin
        CurrPage.SetSelectionFilter(CapitalizationLine);
    end;
}
