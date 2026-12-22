page 50232 "E3 e-Invoice Logs"
{
    Caption = 'Mindcurve e-Invoice Logs';
    PageType = List;
    SourceTable = "E3 e-Invoice Log";
    ApplicationArea = All;
    UsageCategory = History;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                }
                field("Document Type"; Rec."Document Type")
                {
                    ApplicationArea = All;
                }
                field("GSTIN"; Rec."GSTIN")
                {
                    ApplicationArea = All;
                }
                field("Sync Date Time"; Rec."Sync Date Time")
                {
                    ApplicationArea = All;
                }
                field("IRN Status"; Rec."IRN Status") { ApplicationArea = All; }
                field(IRN; Rec.IRN) { ApplicationArea = All; }
                field("Acknowledgment Number"; Rec."Acknowledgment Number") { ApplicationArea = All; }
                field("Acknowledgment Date"; Rec."Acknowledgment Date") { ApplicationArea = All; }
                field("Process/Error Message"; Rec."Process/Error Message")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ShowRequest)
            {
                ApplicationArea = All;
                Caption = 'Show Request Json';
                trigger OnAction()
                var
                    JsonStream: InStream;
                    JsonText: Text;
                    JsonLine: Text;
                begin
                    Rec.CalcFields("Request Json");
                    if not Rec."Request Json".HasValue() then begin
                        Message('No request JSON is available.');
                        exit;
                    end;
                    Rec."Request Json".CreateInStream(JsonStream, TextEncoding::UTF8);
                    while not JsonStream.EOS() do begin
                        JsonStream.ReadText(JsonLine);
                        JsonText += JsonLine;
                    end;
                    Message('%1', JsonText);
                end;
            }
            action(ShowResponse)
            {
                ApplicationArea = All;
                Caption = 'Show Response Json';
                trigger OnAction()
                var
                    JsonStream: InStream;
                    JsonText: Text;
                    JsonLine: Text;
                begin
                    Rec.CalcFields("Response Json");
                    if not Rec."Response Json".HasValue() then begin
                        Message('No response JSON is available.');
                        exit;
                    end;
                    Rec."Response Json".CreateInStream(JsonStream, TextEncoding::UTF8);
                    while not JsonStream.EOS() do begin
                        JsonStream.ReadText(JsonLine);
                        JsonText += JsonLine;
                    end;
                    Message('%1', JsonText);
                end;
            }
        }
    }
}


