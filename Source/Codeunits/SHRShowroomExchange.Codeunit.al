codeunit 88902 "SHR Showroom Exchange"
{
    var
        ShowroomMgt: Codeunit "SHR Showroom Mgt.";
        DataGenerator: Codeunit "SHR Data Generator";
        DataFileNameTxt: Label 'showroom-data.json', Locked = true;
        JsonFilterTxt: Label 'JSON files (*.json)|*.json', Locked = true;
        TemplateDialogTxt: Label 'Download Showroom template', Comment = 'ESP="Descargar plantilla Showroom"';
        ImportDialogTxt: Label 'Import Showroom data', Comment = 'ESP="Importar datos Showroom"';
        InvalidFileErr: Label 'The file is not a valid Showroom data file. Choose a file created from the template that the Export Template action downloads.', Comment = 'ESP="El fichero no es un fichero de datos Showroom válido. Elija un fichero creado a partir de la plantilla que descarga la acción Exportar plantilla."';
        TableNotFoundErr: Label 'The table %1 (%2) does not exist in this environment. Install the extension that adds it, or remove the table from the file and import it again.', Comment = 'ESP="La tabla %1 (%2) no existe en este entorno. Instale la extensión que la añade, o quite la tabla del fichero e impórtelo de nuevo.", %1 = Table ID, %2 = Table name';
        PromptFileNameTxt: Label 'showroom-prompt.md', Locked = true;
        PromptFilterTxt: Label 'Markdown files (*.md)|*.md', Locked = true;
        PromptDialogTxt: Label 'Download AI instructions', Comment = 'ESP="Descargar instrucciones IA"';
        PromptTitleTxt: Label 'Generate demo data with Showroom', Comment = 'ESP="Generar datos de prueba con Showroom"';
        PromptInstructionsTitleTxt: Label 'Instructions', Comment = 'ESP="Instrucciones"';
        PromptIntroTxt: Label 'You are working in a Business Central AL extension. Fill in the records arrays of the file showroom-data.json with realistic demo data for every table it lists, so that Showroom can import them into Business Central.', Comment = 'ESP="Estás trabajando en una extensión AL de Business Central. Rellena los arrays records del fichero showroom-data.json con datos de prueba realistas para todas las tablas que contiene, de modo que Showroom pueda importarlos en Business Central."';
        PromptUseCaseTxt: Label '- Read the useCase of the showroom and of each table, and the source code of the extension (tables, pages and codeunits) to understand the business domain. Generate the data a real customer of this extension would have: coherent names, codes, dates and amounts, in the language of the users, with the variety a demo needs. Do not write placeholders such as Test 1 or Lorem ipsum.', Comment = 'ESP="- Lee el useCase del showroom y de cada tabla, y el código fuente de la extensión (tablas, páginas y codeunits) para entender el dominio de negocio. Genera los datos que tendría un cliente real de esta extensión: nombres, códigos, fechas e importes coherentes, en el idioma de los usuarios y con la variedad que necesita una demo. No escribas textos de relleno como Prueba 1 o Lorem ipsum."';
        PromptStructureTxt: Label '- Each table lists its fields with name, caption, type, length, inPrimaryKey, relatedTableId, optionMembers and hint. Create exactly recordCount objects in records for every table, keyed by the field name. Write every value as text: Code and Text within length (Code in upper case), dates as YYYY-MM-DD, date-times as YYYY-MM-DDTHH:MM:SS, decimals with a dot and no thousands separator, booleans as true or false, options by name from optionMembers. Follow the hint of each field when there is one.', Comment = 'ESP="- Cada tabla enumera sus campos con name, caption, type, length, inPrimaryKey, relatedTableId, optionMembers y hint. Crea exactamente recordCount objetos en records para cada tabla, con el name del campo como clave. Escribe todos los valores como texto: Code y Text sin superar length (Code en mayúsculas), fechas como AAAA-MM-DD, fechas-hora como AAAA-MM-DDTHH:MM:SS, decimales con punto y sin separador de miles, booleanos como true o false, opciones por su nombre de optionMembers. Sigue el hint de cada campo cuando lo haya."';
        PromptRulesTxt: Label '- Do not write fields with rule Skip. Fields with rule Fixed Value or Value List are written by Showroom from fixedValue, so leave them out too. Fields with inPrimaryKey true must form a unique combination in every record. Fill the fields the extension needs for the record to work (look at TestField, NotBlank and the pages); leave out fields that are calculated or filled by code.', Comment = 'ESP="- No escribas los campos con rule Skip. Los campos con rule Fixed Value o Value List los escribe Showroom a partir de fixedValue, así que déjalos fuera también. Los campos con inPrimaryKey true deben formar una combinación única en cada registro. Rellena los campos que la extensión necesita para que el registro funcione (mira los TestField, NotBlank y las páginas); deja fuera los campos calculados o que rellena el código."';
        PromptBufferTxt: Label '- Leave records empty for tables whose records are created by the code of the extension and are not data a user enters: buffer, temporary, staging, cache, log, journal posting or queue tables, usually named with Buffer, Temp, Tmp, Staging, Cache or Log, or with TableType = Temporary. Write [] in their records and mention them in your summary, even if their recordCount is higher.', Comment = 'ESP="- Deja vacíos los registros de las tablas cuyos registros crea el código de la extensión y que no son datos que introduce un usuario: tablas de buffer, temporales, de staging, de caché, de log, de registro de diarios o de colas, normalmente con Buffer, Temp, Tmp, Staging, Cache o Log en el nombre, o con TableType = Temporary. Escribe [] en sus records y menciónalas en tu resumen, aunque su recordCount sea mayor."';
        PromptSetupTxt: Label '- A table with setupTable true holds a single setup record: create exactly one record and leave its primary key out. If the record already exists in the company, Showroom only fills its blank fields.', Comment = 'ESP="- Una tabla con setupTable true contiene un único registro de configuración: crea exactamente un registro y deja fuera su clave primaria. Si el registro ya existe en la empresa, Showroom solo rellena sus campos vacíos."';
        PromptRelationsTxt: Label '- A field with relatedTableId must hold a value that exists in that table. When the related table is another table of this file, use the key values of the records you create for it, and keep parents before children. When it is a standard table (customers, items, posting groups, dimensions...), only write a value if you are sure it exists in the target company; otherwise leave the field out and Showroom will pick an existing record of that table on import. Respect relationFilter when a field has one, and check the TableRelation of the field in the source code: when it is filtered by another field of the record (for example a journal batch filtered by its journal template), write values that belong together.', Comment = 'ESP="- Un campo con relatedTableId debe contener un valor que exista en esa tabla. Cuando la tabla relacionada es otra tabla de este fichero, usa los valores de clave de los registros que creas para ella, y mantén los padres antes que los hijos. Cuando es una tabla estándar (clientes, productos, grupos contables, dimensiones...), escribe un valor solo si estás seguro de que existe en la empresa de destino; si no, deja el campo fuera y Showroom elegirá un registro existente de esa tabla al importar. Respeta relationFilter cuando un campo lo tenga, y revisa la TableRelation del campo en el código fuente: cuando está filtrada por otro campo del registro (por ejemplo una sección de diario filtrada por su libro de diario), escribe valores que vayan juntos."';
        PromptToolsTxt: Label '- To read the source code, use the search and file tools of your editor instead of shell commands such as rg, grep or findstr, which may not be available on this computer.', Comment = 'ESP="- Para leer el código fuente, usa las herramientas de búsqueda y de ficheros de tu editor en lugar de comandos de terminal como rg, grep o findstr, que pueden no estar disponibles en este equipo."';
        PromptOutputTxt: Label '- Keep schemaVersion, code, tables, lineNo, tableId and the fields sections unchanged. Remove the _help section, write the result into showroom-data.json and finish with a short summary of the records you created per table.', Comment = 'ESP="- Mantén sin cambios schemaVersion, code, tables, lineNo, tableId y las secciones fields. Elimina la sección _help, escribe el resultado en showroom-data.json y termina con un resumen breve de los registros creados por tabla."';
        TemplateHelpRecordsTxt: Label 'One object per record, exactly recordCount per table, keyed by field name. Values as text: Code/Text within length, dates YYYY-MM-DD, date-times YYYY-MM-DDTHH:MM:SS, decimals with a dot, booleans true/false, options by name from optionMembers.', Locked = true;
        TemplateHelpRulesTxt: Label 'rule Skip: not written. rule Fixed Value: Showroom writes fixedValue. rule Value List: Showroom picks one of the values of fixedValue separated by |. Leave both out. inPrimaryKey true: the combination must be unique; records whose key already exists are skipped on import. setupTable true: exactly one record, without primary key.', Locked = true;
        PromptRangesTxt: Label '- Use dates between startingDate and endingDate and decimal values (amounts, prices, quantities) between minAmount and maxAmount, unless the hint of a field or the business logic asks for something else. A blank startingDate or endingDate means the current year. An end date (End Date, Fecha Fin, Valid To...) must always be later than the start date of the same record.', Comment = 'ESP="- Usa fechas entre startingDate y endingDate y valores decimales (importes, precios, cantidades) entre minAmount y maxAmount, salvo que el hint de un campo o la lógica de negocio pidan otra cosa. Un startingDate o endingDate en blanco significa el año en curso. Una fecha de fin (End Date, Fecha Fin, Valid To...) debe ser siempre posterior a la fecha de inicio del mismo registro."';
        TemplateHelpOrderTxt: Label 'Tables are listed in generation order: every table comes after the tables its fields refer to. dataLevel is Setup, Master or Transactional.', Locked = true;
        TemplateHelpRelationsTxt: Label 'A field with relatedTableId must hold a value that exists in that table and matches relationFilter: a key of a record created in this file, or leave it out so that Showroom picks an existing record on import.', Locked = true;

    /// <summary>
    /// Downloads the showroom as JSON: its tables with the metadata of their fields, the record count of each one and empty records arrays.
    /// </summary>
    procedure ExportTemplate(Showroom: Record "SHR Showroom")
    begin
        // Parents before children in the file, which is also the order the AI must follow.
        ShowroomMgt.SortByDependencies(Showroom.Code);
        Commit();
        DownloadJson(ShowroomToJson(Showroom, true), TemplateDialogTxt, DataFileNameTxt);
    end;

    /// <summary>
    /// Downloads the Markdown instructions that ask an AI coding assistant to fill in the records of the template.
    /// </summary>
    procedure ExportPrompt()
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        FileName: Text;
    begin
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(GetTemplatePrompt());
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        FileName := PromptFileNameTxt;
        DownloadFromStream(InStr, PromptDialogTxt, '', PromptFilterTxt, FileName);
    end;

    /// <summary>
    /// Returns the Markdown prompt that asks an AI coding assistant to fill in the template for any AL extension.
    /// </summary>
    procedure GetTemplatePrompt(): Text var
        TypeHelper: Codeunit "Type Helper";
        NewLine: Text;
    begin
        NewLine := TypeHelper.CRLFSeparator();
        exit('# ' + PromptTitleTxt + NewLine + NewLine + PromptIntroTxt + NewLine + NewLine + '## ' + PromptInstructionsTitleTxt + NewLine + NewLine + PromptUseCaseTxt + NewLine + PromptStructureTxt + NewLine + PromptRulesTxt + NewLine + PromptSetupTxt + NewLine + PromptBufferTxt + NewLine + PromptRangesTxt + NewLine + PromptRelationsTxt + NewLine + PromptToolsTxt + NewLine + PromptOutputTxt);
    end;

    /// <summary>
    /// Asks for a JSON file created from a Showroom template and inserts its records. The showroom is created when it does not
    /// exist in this environment. Returns the showroom code and the number of records inserted, or blank if the user cancels.
    /// </summary>
    procedure ImportData(var Inserted: Integer; var Failed: Integer): Code[20]var
        ShowroomJson: JsonObject;
        InStr: InStream;
        FileName: Text;
    begin
        if not UploadIntoStream(ImportDialogTxt, '', JsonFilterTxt, FileName, InStr) then
            exit('');
        if not ShowroomJson.ReadFrom(InStr) then
            Error(InvalidFileErr);
        exit(JsonToShowroom(ShowroomJson, Inserted, Failed));
    end;

    procedure ShowroomToJson(Showroom: Record "SHR Showroom"; WithHelp: Boolean) ShowroomJson: JsonObject
    var
        ShowroomTable: Record "SHR Showroom Table";
        HelpJson: JsonObject;
        TablesJson: JsonArray;
    begin
        if WithHelp then begin
            HelpJson.Add('records', TemplateHelpRecordsTxt);
            HelpJson.Add('rules', TemplateHelpRulesTxt);
            HelpJson.Add('relations', TemplateHelpRelationsTxt);
            HelpJson.Add('order', TemplateHelpOrderTxt);
            ShowroomJson.Add('_help', HelpJson);
        end;
        ShowroomJson.Add('schemaVersion', 1);
        ShowroomJson.Add('code', Showroom.Code);
        ShowroomJson.Add('description', Showroom.Description);
        ShowroomJson.Add('useCase', Showroom."Use Case");
        ShowroomJson.Add('appId', Format(Showroom."App ID", 0, 4));
        ShowroomJson.Add('appName', Showroom."App Name");
        ShowroomJson.Add('validateFields', Showroom."Validate Fields");
        ShowroomJson.Add('fillMissingRelations', Showroom."Fill Missing Relations");
        ShowroomJson.Add('startingDate', DateToText(Showroom."Starting Date"));
        ShowroomJson.Add('endingDate', DateToText(Showroom."Ending Date"));
        ShowroomJson.Add('minAmount', Showroom."Min. Amount");
        ShowroomJson.Add('maxAmount', Showroom."Max. Amount");
        ShowroomTable.SetCurrentKey("Showroom Code", "Generation Order");
        ShowroomTable.SetRange("Showroom Code", Showroom.Code);
        if ShowroomTable.FindSet() then
            repeat
                TablesJson.Add(TableToJson(ShowroomTable));
            until ShowroomTable.Next() = 0;
        ShowroomJson.Add('tables', TablesJson);
    end;

    local procedure TableToJson(var ShowroomTable: Record "SHR Showroom Table") TableJson: JsonObject
    var
        ShowroomField: Record "SHR Showroom Field";
        RecRef: RecordRef;
        FieldsJson: JsonArray;
        RecordsJson: JsonArray;
    begin
        ShowroomMgt.EnsureFields(ShowroomTable);
        TableJson.Add('lineNo', ShowroomTable."Line No.");
        TableJson.Add('tableId', ShowroomTable."Table ID");
        TableJson.Add('name', ShowroomMgt.GetTableName(ShowroomTable."Table ID"));
        TableJson.Add('caption', ShowroomTable."Table Caption");
        TableJson.Add('recordCount', ShowroomTable."Record Count");
        TableJson.Add('setupTable', ShowroomTable."Setup Table");
        TableJson.Add('dataLevel', Format(ShowroomTable."Data Level", 0, 9));
        TableJson.Add('useCase', ShowroomTable."Use Case");
        if ShowroomTable."Table ID" <> 0 then
            RecRef.Open(ShowroomTable."Table ID");
        ShowroomField.SetRange("Showroom Code", ShowroomTable."Showroom Code");
        ShowroomField.SetRange("Line No.", ShowroomTable."Line No.");
        if ShowroomField.FindSet() then
            repeat
                FieldsJson.Add(FieldToJson(ShowroomField, RecRef));
            until ShowroomField.Next() = 0;
        TableJson.Add('fields', FieldsJson);
        TableJson.Add('records', RecordsJson);
    end;

    local procedure FieldToJson(ShowroomField: Record "SHR Showroom Field"; var RecRef: RecordRef) FieldJson: JsonObject
    var
        FldRef: FieldRef;
        OptionsJson: JsonArray;
        Index: Integer;
    begin
        FieldJson.Add('fieldNo', ShowroomField."Field No.");
        FieldJson.Add('name', ShowroomField."Field Name");
        FieldJson.Add('caption', ShowroomField."Field Caption");
        FieldJson.Add('type', ShowroomField."Field Type");
        if ShowroomField.Length <> 0 then
            FieldJson.Add('length', ShowroomField.Length);
        FieldJson.Add('inPrimaryKey', ShowroomField."In Primary Key");
        if ShowroomField."Related Table ID" <> 0 then begin
            FieldJson.Add('relatedTableId', ShowroomField."Related Table ID");
            FieldJson.Add('relatedTableName', ShowroomField."Related Table Name");
        end;
        if (RecRef.Number() <> 0) and RecRef.FieldExist(ShowroomField."Field No.") then begin
            FldRef := RecRef.Field(ShowroomField."Field No.");
            if FldRef.Type() = FieldType::Option then begin
                for Index := 1 to FldRef.EnumValueCount() do
                    OptionsJson.Add(FldRef.GetEnumValueName(Index));
                FieldJson.Add('optionMembers', OptionsJson);
            end;
        end;
        FieldJson.Add('rule', Format(ShowroomField.Rule, 0, 9));
        FieldJson.Add('fixedValue', ShowroomField."Fixed Value");
        FieldJson.Add('hint', ShowroomField.Hint);
        if ShowroomField."Relation Filter" <> '' then
            FieldJson.Add('relationFilter', ShowroomField."Relation Filter");
    end;

    procedure JsonToShowroom(ShowroomJson: JsonObject; var Inserted: Integer; var Failed: Integer): Code[20]var
        Showroom: Record "SHR Showroom";
        TableToken: JsonToken;
        ShowroomCode: Code[20];
        AppId: Guid;
    begin
        ShowroomCode := CopyStr(UpperCase(GetText(ShowroomJson, 'code')), 1, MaxStrLen(ShowroomCode));
        if ShowroomCode = '' then
            Error(InvalidFileErr);
        // A showroom that already exists keeps its own definition; the file only brings the records.
        if not Showroom.Get(ShowroomCode) then begin
            Showroom.Init();
            Showroom.Code := ShowroomCode;
            Showroom.Description := CopyStr(GetText(ShowroomJson, 'description'), 1, MaxStrLen(Showroom.Description));
            Showroom."Use Case" := CopyStr(GetText(ShowroomJson, 'useCase'), 1, MaxStrLen(Showroom."Use Case"));
            if Evaluate(AppId, GetText(ShowroomJson, 'appId')) then
                Showroom."App ID" := AppId;
            Showroom."App Name" := CopyStr(GetText(ShowroomJson, 'appName'), 1, MaxStrLen(Showroom."App Name"));
            Showroom."Validate Fields" := GetBoolean(ShowroomJson, 'validateFields');
            Showroom."Fill Missing Relations" := GetBoolean(ShowroomJson, 'fillMissingRelations');
            Showroom."Starting Date" := TextToDate(GetText(ShowroomJson, 'startingDate'));
            Showroom."Ending Date" := TextToDate(GetText(ShowroomJson, 'endingDate'));
            Showroom."Min. Amount" := GetDecimal(ShowroomJson, 'minAmount');
            Showroom."Max. Amount" := GetDecimal(ShowroomJson, 'maxAmount');
            Showroom.Insert(true);
        end;
        Randomize();
        DataGenerator.StartLog(ShowroomCode);
        Inserted := 0;
        foreach TableToken in GetArray(ShowroomJson, 'tables') do
            Inserted += JsonToTable(Showroom, TableToken.AsObject());
        Failed := DataGenerator.GetErrorCount();
        Showroom.MarkGenerated();
        exit(ShowroomCode);
    end;

    local procedure JsonToTable(Showroom: Record "SHR Showroom"; TableJson: JsonObject) Inserted: Integer
    var
        ShowroomTable: Record "SHR Showroom Table";
        TableMetadata: Record "Table Metadata";
        FieldToken: JsonToken;
        TableId: Integer;
    begin
        TableId := GetInteger(TableJson, 'tableId');
        if not TableMetadata.Get(TableId) then
            Error(TableNotFoundErr, TableId, GetText(TableJson, 'name'));
        ShowroomTable.SetRange("Showroom Code", Showroom.Code);
        ShowroomTable.SetRange("Table ID", TableId);
        if not ShowroomTable.FindFirst() then begin
            ShowroomTable.Reset();
            ShowroomTable.Init();
            ShowroomTable."Showroom Code" := Showroom.Code;
            ShowroomTable."Line No." := GetInteger(TableJson, 'lineNo');
            if ShowroomTable."Line No." = 0 then
                ShowroomTable."Line No." := ShowroomTable.GetNextLineNo();
            ShowroomTable.Insert(true);
            ShowroomTable.Validate("Table ID", TableId);
            if TableJson.Contains('setupTable') then
                ShowroomTable.Validate("Setup Table", GetBoolean(TableJson, 'setupTable'));
            if (GetInteger(TableJson, 'recordCount') > 0) and not ShowroomTable."Setup Table" then
                ShowroomTable."Record Count" := GetInteger(TableJson, 'recordCount');
            ShowroomTable."Use Case" := CopyStr(GetText(TableJson, 'useCase'), 1, MaxStrLen(ShowroomTable."Use Case"));
            ApplyDataLevel(ShowroomTable, GetText(TableJson, 'dataLevel'));
            ShowroomTable.Modify(true);
            // The fields come from the metadata of this environment; the file only brings the rules, fixed values and hints.
            foreach FieldToken in GetArray(TableJson, 'fields') do
                ApplyFieldConfig(ShowroomTable, FieldToken.AsObject());
        end;
        ShowroomMgt.EnsureFields(ShowroomTable);
        Inserted := InsertRecords(Showroom, ShowroomTable, GetArray(TableJson, 'records'));
        ShowroomTable."Records Inserted" := Inserted;
        ShowroomTable.Modify();
    end;

    local procedure ApplyFieldConfig(ShowroomTable: Record "SHR Showroom Table"; FieldJson: JsonObject)
    var
        ShowroomField: Record "SHR Showroom Field";
        Rule: Enum "SHR Generation Rule";
        RuleName: Text;
        Index: Integer;
    begin
        if not ShowroomField.Get(ShowroomTable."Showroom Code", ShowroomTable."Line No.", GetInteger(FieldJson, 'fieldNo')) then
            exit;
        RuleName := GetText(FieldJson, 'rule');
        foreach Index in Rule.Ordinals() do
            if Format(Enum::"SHR Generation Rule".FromInteger(Index), 0, 9) = RuleName then
                ShowroomField.Rule := Enum::"SHR Generation Rule".FromInteger(Index);
        ShowroomField."Fixed Value" := CopyStr(GetText(FieldJson, 'fixedValue'), 1, MaxStrLen(ShowroomField."Fixed Value"));
        ShowroomField.Hint := CopyStr(GetText(FieldJson, 'hint'), 1, MaxStrLen(ShowroomField.Hint));
        ShowroomField."Relation Filter" := CopyStr(GetText(FieldJson, 'relationFilter'), 1, MaxStrLen(ShowroomField."Relation Filter"));
        ShowroomField.Modify();
    end;

    local procedure InsertRecords(Showroom: Record "SHR Showroom"; ShowroomTable: Record "SHR Showroom Table"; RecordsJson: JsonArray) Inserted: Integer
    var
        ShowroomField: Record "SHR Showroom Field";
        RecRef: RecordRef;
        RecordToken: JsonToken;
        RecordNo: Integer;
        Existing: Boolean;
    begin
        ShowroomField.SetRange("Showroom Code", ShowroomTable."Showroom Code");
        ShowroomField.SetRange("Line No.", ShowroomTable."Line No.");
        ShowroomField.SetFilter(Rule, '<>%1', ShowroomField.Rule::Skip);
        RecRef.Open(ShowroomTable."Table ID");
        foreach RecordToken in RecordsJson do begin
            RecordNo += 1;
            DataGenerator.SetLogContext(ShowroomTable, RecordNo);
            // A setup table holds one record: the first record of the file creates it or completes its blank fields.
            Existing := false;
            if ShowroomTable."Setup Table" then
                Existing := RecRef.FindFirst();
            if not Existing then
                RecRef.Init();
            FillFromJson(Showroom, RecRef, ShowroomField, RecordToken.AsObject(), Existing);
            if Existing then begin
                RecRef.Modify(Showroom."Validate Fields");
                Inserted += 1;
            end else if not DataGenerator.PrimaryKeyExists(RecRef) then begin
            // Importing the same file twice must not fail: records that already exist are skipped.
                RecRef.Insert(Showroom."Validate Fields");
                DataGenerator.TrackInserted(RecRef);
                Inserted += 1;
            end;
            if ShowroomTable."Setup Table" then
                break;
        end;
        RecRef.Close();
    end;

    local procedure FillFromJson(Showroom: Record "SHR Showroom"; var RecRef: RecordRef; var ShowroomField: Record "SHR Showroom Field"; RecordJson: JsonObject; OnlyBlank: Boolean)
    var
        FldRef: FieldRef;
        ValueToken: JsonToken;
        ValueText: Text;
        HasValue: Boolean;
    begin
        if not ShowroomField.FindSet() then
            exit;
        repeat
            case ShowroomField.Rule of
                ShowroomField.Rule::"Fixed Value": begin
                    ValueText := ShowroomField."Fixed Value";
                    HasValue := true;
                end;
                ShowroomField.Rule::"Value List": begin
                    ValueText := DataGenerator.PickFromList(ShowroomField."Fixed Value");
                    HasValue := true;
                end;
                else
                    begin
                        HasValue := RecordJson.Get(ShowroomField."Field Name", ValueToken);
                        if HasValue then
                            ValueText := TokenToText(ValueToken);
                    end;
            end;
            if HasValue and RecRef.FieldExist(ShowroomField."Field No.") then begin
                FldRef := RecRef.Field(ShowroomField."Field No.");
                if not OnlyBlank or DataGenerator.IsBlank(FldRef) then
                    // Primary key fields are never validated: their OnValidate often checks number series or forbids manual numbers.
                    // Only the values written by the AI fall back to an existing related record; fixed and listed values are logged.
                    DataGenerator.ApplyTextValue(RecRef, ShowroomField, ValueText, Showroom."Validate Fields" and not ShowroomField."In Primary Key", Showroom."Fill Missing Relations" and (ShowroomField.Rule = ShowroomField.Rule::Auto));
            end else
                // The instructions ask to leave out the references to standard tables that are unknown to the writer of the file.
                if not HasValue and Showroom."Fill Missing Relations" and (ShowroomField.Rule = ShowroomField.Rule::Auto) and not ShowroomField."In Primary Key" and RecRef.FieldExist(ShowroomField."Field No.") then
                    DataGenerator.FillBlankRelation(RecRef, ShowroomField, Showroom."Validate Fields");
        until ShowroomField.Next() = 0;
    end;

    local procedure DownloadJson(Json: JsonObject; DialogTitle: Text; FileName: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
    begin
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        Json.WriteTo(OutStr);
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        DownloadFromStream(InStr, DialogTitle, '', JsonFilterTxt, FileName);
    end;

    local procedure ApplyDataLevel(var ShowroomTable: Record "SHR Showroom Table"; LevelName: Text)
    var
        Level: Enum "SHR Data Level";
        Ordinal: Integer;
    begin
        foreach Ordinal in Level.Ordinals() do
            if Format(Enum::"SHR Data Level".FromInteger(Ordinal), 0, 9) = LevelName then
                ShowroomTable."Data Level" := Enum::"SHR Data Level".FromInteger(Ordinal);
    end;

    local procedure DateToText(DateValue: Date): Text
    begin
        if DateValue = 0D then
            exit('');
        exit(Format(DateValue, 0, 9));
    end;

    local procedure TextToDate(DateText: Text) DateValue: Date
    begin
        if not Evaluate(DateValue, DateText, 9) then
            DateValue := 0D;
    end;

    local procedure GetDecimal(JObject: JsonObject; KeyName: Text): Decimal var
        JToken: JsonToken;
    begin
        if JObject.Get(KeyName, JToken) then
            if JToken.IsValue() then
                if not JToken.AsValue().IsNull() then
                    exit(JToken.AsValue().AsDecimal());
        exit(0);
    end;

    local procedure TokenToText(JToken: JsonToken): Text
    begin
        if not JToken.IsValue() then
            exit('');
        if JToken.AsValue().IsNull() then
            exit('');
        exit(JToken.AsValue().AsText());
    end;

    local procedure GetText(JObject: JsonObject; KeyName: Text): Text var
        JToken: JsonToken;
    begin
        if JObject.Get(KeyName, JToken) then
            exit(TokenToText(JToken));
        exit('');
    end;

    local procedure GetInteger(JObject: JsonObject; KeyName: Text): Integer var
        JToken: JsonToken;
    begin
        if JObject.Get(KeyName, JToken) then
            if JToken.IsValue() then
                if not JToken.AsValue().IsNull() then
                    exit(JToken.AsValue().AsInteger());
        exit(0);
    end;

    local procedure GetBoolean(JObject: JsonObject; KeyName: Text): Boolean var
        JToken: JsonToken;
    begin
        if JObject.Get(KeyName, JToken) then
            if JToken.IsValue() then
                if not JToken.AsValue().IsNull() then
                    exit(JToken.AsValue().AsBoolean());
        exit(false);
    end;

    local procedure GetArray(JObject: JsonObject; KeyName: Text) Result: JsonArray
    var
        JToken: JsonToken;
    begin
        if JObject.Get(KeyName, JToken) then
            if JToken.IsArray() then
                Result := JToken.AsArray();
    end;
}
