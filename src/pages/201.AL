page 50400 "CustomJsonApi"
{
    PageType = API;
    APIPublisher = 'myCompany';
    APIGroup = 'custom';
    APIVersion = 'v2.0';
    EntityName = 'itemRequest';
    EntitySetName = 'itemRequests';
    SourceTable = "CustomApiBuffer";
    SourceTableTemporary = true;
    InsertAllowed = true;
    ModifyAllowed = false;
    DeleteAllowed = false;
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(itemNo; Rec."Item No.") { ApplicationArea = All; }
                field(quantity; Rec.Quantity) { ApplicationArea = All; }
                field(status; Rec.Status) { ApplicationArea = All; }
                field(errorMessage; Rec."Error Message") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Item: Record Item;
    begin
        // 1. Initialise status tracking fields
        Rec.Status := Rec.Status::Success;
        Rec."Error Message" := 'Processed successfully.';

        // 2. Perform Row-Level Validations
        if Rec."Item No." = '' then begin
            Rec.Status := Rec.Status::Failed;
            Rec."Error Message" := 'Item No. cannot be blank.';
        end else if not Item.Get(Rec."Item No.") then begin
            Rec.Status := Rec.Status::Failed;
            Rec."Error Message" := StrSubstNo('Item %1 does not exist in Business Central.', Rec."Item No.");
        end else if Rec.Quantity <= 0 then begin
            Rec.Status := Rec.Status::Failed;
            Rec."Error Message" := 'Quantity must be greater than zero.';
        end;

        // 3. Run Business Logic (Only if validations passed)
        if Rec.Status = Rec.Status::Success then begin
            // Using a TryFunction wrapper ensures unexpected system exceptions (e.g. locks) are caught gracefully
            if not ProcessBusinessLogic(Rec."Item No.", Rec.Quantity) then begin
                Rec.Status := Rec.Status::Failed;
                Rec."Error Message" := GetLastErrorText();
            end;
        end;

        // Return TRUE so the temporary record is safely written to the memory buffer
        // and serialized back into the JSON response body.
        exit(true);
    end;

    [TryFunction]
    local procedure ProcessBusinessLogic(TargetItemNo: Code[20]; TargetQty: Decimal)
    begin
        // -- INSERT YOUR ACTUAL PROCESSING LOGIC HERE --
        // Example: Create a journal line, update inventory, or build a sales order document.
        // If anything triggers an Error() inside here, the [TryFunction] catches it safely.
    end;
}