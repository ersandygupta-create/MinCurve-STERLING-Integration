codeunit 50100 "CustomJsonApiMgt"
{
    procedure ProcessJsonRequest(JsonInput: Text): Text
    var
        InputObject: JsonObject;
        InputToken: JsonToken;
        RecordArray: JsonArray;
        RecordToken: JsonToken;
        RecordObject: JsonObject;

        // Target extraction variables
        ItemNo: Text;
        Quantity: Decimal;

        // Response building variables
        ResponseObject: JsonObject;
        ResultArray: JsonArray;
        SingleResultObject: JsonObject;
        ResponseText: Text;
    begin
        // 1. Parse the main wrapper object
        if not InputObject.ReadFrom(JsonInput) then begin
            ResponseObject.Add('status', 'ERROR');
            ResponseObject.Add('message', 'Invalid root JSON object wrapper.');
            ResponseObject.WriteTo(ResponseText);
            exit(ResponseText);
        end;

        // 2. Extract the "records" array
        if not InputObject.Get('records', InputToken) or not InputToken.IsArray() then begin
            ResponseObject.Add('status', 'ERROR');
            ResponseObject.Add('message', 'Could not find a valid "records" array.');
            ResponseObject.WriteTo(ResponseText);
            exit(ResponseText);
        end;

        RecordArray := InputToken.AsArray();

        // 3. Loop through each record in the array
        foreach RecordToken in RecordArray do begin
            RecordObject := RecordToken.AsObject();

            // Safely clear and extract fields
            ItemNo := '';
            Quantity := 0;
            Clear(SingleResultObject);

            if RecordObject.Get('itemNo', InputToken) then
                ItemNo := InputToken.AsValue().AsText();

            if RecordObject.Get('quantity', InputToken) then
                Quantity := InputToken.AsValue().AsDecimal();

            // -- INSERT YOUR BUSINESS LOGIC HERE FOR EACH RECORD --
            // Example: Create a sales line or journal line for ItemNo with Quantity

            // 4. Build a status tracking object for this specific record
            SingleResultObject.Add('itemNo', ItemNo);
            SingleResultObject.Add('status', 'SUCCESS');
            SingleResultObject.Add('message', 'Processed successfully.');

            ResultArray.Add(SingleResultObject);
        end;

        // 5. Wrap all individual results into the final response object
        ResponseObject.Add('status', 'COMPLETED');
        ResponseObject.Add('results', ResultArray);

        ResponseObject.WriteTo(ResponseText);
        exit(ResponseText);
    end;
}