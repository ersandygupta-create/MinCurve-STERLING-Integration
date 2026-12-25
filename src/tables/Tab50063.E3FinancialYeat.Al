table 50100 "E3 Financial Year"
{
    Caption = 'Financial Year';
    DataClassification = CustomerContent;
    LookupPageId = "E3 Financial Year List";
    DrillDownPageId = "E3 Financial Year List";

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;

            trigger OnValidate()
            begin
                if ("Starting Date" = 0D) and ("Ending Date" = 0D) then
                    TryParseDatesFromCode();
            end;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(3; "Starting Date"; Date)
        {
            Caption = 'Starting Date';

            trigger OnValidate()
            begin
                if ("Ending Date" <> 0D) and ("Starting Date" > "Ending Date") then
                    FieldError("Starting Date", 'must not be later than Ending Date.');
            end;
        }
        field(4; "Ending Date"; Date)
        {
            Caption = 'Ending Date';

            trigger OnValidate()
            begin
                if ("Starting Date" <> 0D) and ("Ending Date" < "Starting Date") then
                    FieldError("Ending Date", 'must not be earlier than Starting Date.');
            end;
        }
        field(5; Closed; Boolean)
        {
            Caption = 'Closed';
        }
        field(6; Blocked; Boolean)
        {
            Caption = 'Blocked';
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
        key(StartDateKey; "Starting Date")
        {
        }
    }

    local procedure TryParseDatesFromCode()
    var
        StartYear: Integer;
        EndYear: Integer;
        HyphenPos: Integer;
        StartYearText: Text;
        EndYearText: Text;
    begin
        HyphenPos := StrPos(Code, '-');
        if HyphenPos = 0 then
            exit;

        StartYearText := CopyStr(Code, 1, HyphenPos - 1);
        EndYearText := CopyStr(Code, HyphenPos + 1);

        if Evaluate(StartYear, StartYearText) and Evaluate(EndYear, EndYearText) then begin
            if (StrLen(EndYearText) = 2) and (StartYear >= 1000) then
                EndYear := (StartYear div 100) * 100 + EndYear;

            if (EndYear = StartYear + 1) and (StartYear >= 1900) then begin
                "Starting Date" := DMY2Date(1, 4, StartYear);
                "Ending Date" := DMY2Date(31, 3, EndYear);
                if Description = '' then
                    Description := StrSubstNo('FY %1', Code);
            end;
        end;
    end;
}
