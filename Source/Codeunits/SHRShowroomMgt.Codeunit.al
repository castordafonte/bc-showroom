codeunit 88900 "SHR Showroom Mgt."
{
    var
        AlphanumericTxt: Label 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', Locked = true;
        ObjectTypesTxt: Label 'Page,Report,Codeunit,Query,XMLport,Table', Locked = true;
        ObjectTypeViewTxt: Label 'WHERE(Object Type=CONST(%1))', Locked = true, Comment = '%1 = Object type';
        BufferWordsTxt: Label 'BUFFER,BUF,TEMP,TMP,TEMPORARY,STAGING,CACHE', Locked = true;

    /// <summary>
    /// Reads the fields of the table of the line from the metadata (type, length, primary key, relation) and creates one
    /// Showroom Field per field. Existing field lines are replaced. Fields that cannot hold generated values get the Skip rule.
    /// </summary>
    procedure LoadFields(var ShowroomTable: Record "SHR Showroom Table")
    var
        ShowroomField: Record "SHR Showroom Field";
        "Field": Record "Field";
    begin
        // On a new subpage line the key is not known yet; the fields are loaded on demand later.
        if (ShowroomTable."Showroom Code" = '') or (ShowroomTable."Line No." = 0) then
            exit;
        ShowroomField.SetRange("Showroom Code", ShowroomTable."Showroom Code");
        ShowroomField.SetRange("Line No.", ShowroomTable."Line No.");
        ShowroomField.DeleteAll();
        if ShowroomTable."Table ID" = 0 then
            exit;
        Field.SetRange(TableNo, ShowroomTable."Table ID");
        Field.SetRange(Class, Field.Class::Normal);
        Field.SetRange(ObsoleteState, Field.ObsoleteState::No);
        // System fields (SystemId, SystemCreatedAt...) are filled by the platform.
        Field.SetFilter("No.", '<%1', 2000000000);
        if Field.FindSet() then
            repeat
                ShowroomField.Init();
                ShowroomField."Showroom Code" := ShowroomTable."Showroom Code";
                ShowroomField."Line No." := ShowroomTable."Line No.";
                ShowroomField."Field No." := Field."No.";
                ShowroomField."Table ID" := Field.TableNo;
                ShowroomField."Field Name" := Field.FieldName;
                ShowroomField."Field Caption" := Field."Field Caption";
                ShowroomField."Field Type" := Field."Type Name";
                if Field.Type in[Field.Type::Code, Field.Type::Text] then
                    ShowroomField.Length := Field.Len;
                ShowroomField."In Primary Key" := Field.IsPartOfPrimaryKey;
                if Field.RelationTableNo <> 0 then begin
                    ShowroomField."Related Table ID" := Field.RelationTableNo;
                    ShowroomField."Related Table Name" := CopyStr(GetTableName(Field.RelationTableNo), 1, MaxStrLen(ShowroomField."Related Table Name"));
                    ShowroomField."Related Field No." := Field.RelationFieldNo;
                end;
                if not IsGeneratedType(Field) then
                    ShowroomField.Rule := ShowroomField.Rule::Skip;
                ApplyObjectRelationRule(ShowroomField);
                if ShowroomTable."Setup Table" and ShowroomField."In Primary Key" then
                    ShowroomField.Rule := ShowroomField.Rule::Skip;
                ShowroomField.Insert();
            until Field.Next() = 0;
    end;

    /// <summary>
    /// A reference to the object list is only valid for one object type, which the metadata does not give. It is taken from
    /// the field name (Page ID, Table ID...); when the name does not tell it, or the reference is to the field list, the field
    /// is skipped.
    /// </summary>
    local procedure ApplyObjectRelationRule(var ShowroomField: Record "SHR Showroom Field")
    var
        TypeName: Text;
    begin
        case ShowroomField."Related Table ID" of
            Database::Field:
                ShowroomField.Rule := ShowroomField.Rule::Skip;
            Database::AllObj, Database::AllObjWithCaption:
                begin
                    TypeName := GetObjectTypeName(ShowroomField."Field Name");
                    if TypeName = '' then
                        ShowroomField.Rule := ShowroomField.Rule::Skip
                    else
                        ShowroomField."Relation Filter" := StrSubstNo(ObjectTypeViewTxt, TypeName);
                end;
        end;
    end;

    local procedure GetObjectTypeName(FieldName: Text): Text
    var
        TypeName: Text;
    begin
        foreach TypeName in ObjectTypesTxt.Split(',') do
            if UpperCase(FieldName).Contains(UpperCase(TypeName)) then
                exit(TypeName);
        exit('');
    end;

    /// <summary>
    /// Skips the primary key fields of a setup table, whose single record has a blank key, and sets them back to Auto otherwise.
    /// </summary>
    procedure ApplySetupKeyRule(ShowroomTable: Record "SHR Showroom Table")
    var
        ShowroomField: Record "SHR Showroom Field";
    begin
        ShowroomField.SetRange("Showroom Code", ShowroomTable."Showroom Code");
        ShowroomField.SetRange("Line No.", ShowroomTable."Line No.");
        ShowroomField.SetRange("In Primary Key", true);
        if ShowroomTable."Setup Table" then
            ShowroomField.ModifyAll(Rule, ShowroomField.Rule::Skip)
        else begin
            ShowroomField.SetRange(Rule, ShowroomField.Rule::Skip);
            ShowroomField.ModifyAll(Rule, ShowroomField.Rule::Auto);
        end;
    end;

    /// <summary>
    /// Returns true for tables that hold a single setup record: their primary key is one Code field named Primary Key, PK or Key.
    /// </summary>
    procedure IsSetupTable(TableId: Integer): Boolean var
        "Field": Record "Field";
        KeyName: Text;
    begin
        if TableId = 0 then
            exit(false);
        Field.SetRange(TableNo, TableId);
        Field.SetRange(IsPartOfPrimaryKey, true);
        if Field.Count() <> 1 then
            exit(false);
        Field.FindFirst();
        if Field.Type <> Field.Type::Code then
            exit(false);
        KeyName := UpperCase(DelChr(Field.FieldName, '=', ' ._-'));
        exit(KeyName in['PRIMARYKEY', 'PK', 'KEY', 'SETUPKEY']);
    end;

    /// <summary>
    /// Loads the fields of the line when it has none yet, for example when the line was created in a subpage before it had a key.
    /// </summary>
    procedure EnsureFields(var ShowroomTable: Record "SHR Showroom Table")
    var
        ShowroomField: Record "SHR Showroom Field";
    begin
        ShowroomField.SetRange("Showroom Code", ShowroomTable."Showroom Code");
        ShowroomField.SetRange("Line No.", ShowroomTable."Line No.");
        if ShowroomField.IsEmpty() then
            LoadFields(ShowroomTable);
    end;

    /// <summary>
    /// Adds one line per table of the extension of the showroom, in table ID order, with the default record count.
    /// Tables already in the showroom are kept, and buffer tables are left out. Returns the number of lines added.
    /// </summary>
    procedure AddExtensionTables(Showroom: Record "SHR Showroom") Added: Integer
    var
        TableMetadata: Record "Table Metadata";
        ShowroomTable: Record "SHR Showroom Table";
    begin
        if IsNullGuid(Showroom."App ID") then
            exit(0);
        TableMetadata.SetRange("App ID", Showroom."App ID");
        TableMetadata.SetRange(TableType, TableMetadata.TableType::Normal);
        TableMetadata.SetRange(ObsoleteState, TableMetadata.ObsoleteState::No);
        if TableMetadata.FindSet() then
            repeat
                ShowroomTable.SetRange("Showroom Code", Showroom.Code);
                ShowroomTable.SetRange("Table ID", TableMetadata.ID);
                if ShowroomTable.IsEmpty() and not IsBufferTable(TableMetadata) then begin
                    ShowroomTable.Reset();
                    ShowroomTable.Init();
                    ShowroomTable."Showroom Code" := Showroom.Code;
                    ShowroomTable."Line No." := ShowroomTable.GetNextLineNo();
                    ShowroomTable.Insert(true);
                    ShowroomTable.Validate("Table ID", TableMetadata.ID);
                    ShowroomTable.Modify(true);
                    Added += 1;
                end;
                ShowroomTable.Reset();
            until TableMetadata.Next() = 0;
        SortByDependencies(Showroom.Code);
    end;

    /// <summary>
    /// Proposes the data level of a table: Setup for setup tables, Transactional when its primary key has a number or an option
    /// (lines, entries, documents by type), and Master Data for the rest (tables keyed by a code, such as items or vehicles).
    /// </summary>
    procedure ProposeDataLevel(TableId: Integer; IsSetup: Boolean): Enum "SHR Data Level" var
        "Field": Record "Field";
    begin
        if IsSetup then
            exit(Enum::"SHR Data Level"::Setup);
        Field.SetRange(TableNo, TableId);
        Field.SetRange(IsPartOfPrimaryKey, true);
        Field.SetFilter(Type, '%1|%2|%3', Field.Type::Integer, Field.Type::BigInteger, Field.Type::Option);
        if not Field.IsEmpty() then
            exit(Enum::"SHR Data Level"::Transactional);
        exit(Enum::"SHR Data Level"::Master);
    end;

    /// <summary>
    /// Sets the generation order of the tables of the showroom so that every table comes after the tables of the showroom that its
    /// fields refer to. Among the tables that are ready, setup goes first, then master data, then transactions, then the line order.
    /// Tables that refer to each other keep that same priority.
    /// </summary>
    procedure SortByDependencies(ShowroomCode: Code[20])
    var
        ShowroomTable: Record "SHR Showroom Table";
        TableByLine: Dictionary of[Integer, Integer];
        LevelByLine: Dictionary of[Integer, Integer];
        Lines: List of[Integer];
        Placed: List of[Integer];
        BestLine: Integer;
        Position: Integer;
    begin
        ShowroomTable.SetRange("Showroom Code", ShowroomCode);
        if ShowroomTable.FindSet() then
            repeat
                Lines.Add(ShowroomTable."Line No.");
                TableByLine.Add(ShowroomTable."Line No.", ShowroomTable."Table ID");
                LevelByLine.Add(ShowroomTable."Line No.", ShowroomTable."Data Level".AsInteger());
            until ShowroomTable.Next() = 0;
        while Placed.Count() < Lines.Count() do begin
            // First the tables whose parents are all placed; when only a cycle is left, any of its tables.
            BestLine := FindNextLine(ShowroomCode, Lines, Placed, TableByLine, LevelByLine, true);
            if BestLine = 0 then
                BestLine := FindNextLine(ShowroomCode, Lines, Placed, TableByLine, LevelByLine, false);
            Placed.Add(BestLine);
            Position += 1;
            ShowroomTable.Get(ShowroomCode, BestLine);
            if ShowroomTable."Generation Order" <> Position then begin
                ShowroomTable."Generation Order" := Position;
                ShowroomTable.Modify();
            end;
        end;
    end;

    local procedure FindNextLine(ShowroomCode: Code[20]; Lines: List of[Integer]; Placed: List of[Integer]; TableByLine: Dictionary of[Integer, Integer]; LevelByLine: Dictionary of[Integer, Integer]; OnlyReady: Boolean) BestLine: Integer
    var
        LineNo: Integer;
    begin
        foreach LineNo in Lines do
            if not Placed.Contains(LineNo) then
                if not OnlyReady or not DependsOnUnplaced(ShowroomCode, LineNo, Lines, Placed, TableByLine) then
                    if IsBetterCandidate(LineNo, BestLine, LevelByLine) then
                        BestLine := LineNo;
    end;

    local procedure DependsOnUnplaced(ShowroomCode: Code[20]; LineNo: Integer; Lines: List of[Integer]; Placed: List of[Integer]; TableByLine: Dictionary of[Integer, Integer]): Boolean var
        ShowroomField: Record "SHR Showroom Field";
        OtherLine: Integer;
    begin
        ShowroomField.SetRange("Showroom Code", ShowroomCode);
        ShowroomField.SetRange("Line No.", LineNo);
        ShowroomField.SetFilter("Related Table ID", '<>%1&<>%2', 0, TableByLine.Get(LineNo));
        ShowroomField.SetFilter(Rule, '<>%1', ShowroomField.Rule::Skip);
        if ShowroomField.FindSet() then
            repeat
                foreach OtherLine in Lines do
                    if (OtherLine <> LineNo) and not Placed.Contains(OtherLine) then
                        if TableByLine.Get(OtherLine) = ShowroomField."Related Table ID" then
                            exit(true);
            until ShowroomField.Next() = 0;
        exit(false);
    end;

    local procedure IsBetterCandidate(LineNo: Integer; BestLine: Integer; LevelByLine: Dictionary of[Integer, Integer]): Boolean
    begin
        if BestLine = 0 then
            exit(true);
        if LevelByLine.Get(LineNo) <> LevelByLine.Get(BestLine) then
            exit(LevelByLine.Get(LineNo) < LevelByLine.Get(BestLine));
        exit(LineNo < BestLine);
    end;

    /// <summary>
    /// Deletes the records that the showroom created, newest first so that lines go before their headers, with their OnDelete
    /// triggers. Records that no longer exist are ignored. Returns the number of records deleted.
    /// </summary>
    procedure DeleteGeneratedData(Showroom: Record "SHR Showroom") Deleted: Integer
    var
        GeneratedRecord: Record "SHR Generated Record";
        ShowroomTable: Record "SHR Showroom Table";
        RecRef: RecordRef;
    begin
        GeneratedRecord.SetRange("Showroom Code", Showroom.Code);
        GeneratedRecord.Ascending(false);
        if GeneratedRecord.FindSet() then
            repeat
                RecRef.Open(GeneratedRecord."Table ID");
                if RecRef.GetBySystemId(GeneratedRecord."Record System ID") then begin
                    RecRef.Delete(true);
                    Deleted += 1;
                end;
                RecRef.Close();
            until GeneratedRecord.Next() = 0;
        GeneratedRecord.DeleteAll();
        ShowroomTable.SetRange("Showroom Code", Showroom.Code);
        ShowroomTable.ModifyAll("Records Inserted", 0);
    end;

    /// <summary>
    /// Lets the user choose an installed extension that is not from Microsoft. Returns false when the user cancels.
    /// </summary>
    procedure SelectExtension(var AppId: Guid; var AppName: Text[250]): Boolean var
        InstalledApp: Record "NAV App Installed App";
        TempNameValueBuffer: Record "Name/Value Buffer" temporary;
        NameValueLookup: Page "Name/Value Lookup";
    begin
        InstalledApp.SetFilter(Publisher, '<>%1', 'Microsoft');
        InstalledApp.SetCurrentKey(Name);
        if InstalledApp.FindSet() then
            repeat
                NameValueLookup.AddItem(CopyStr(InstalledApp.Name, 1, 250), CopyStr(InstalledApp.Publisher, 1, 250));
            until InstalledApp.Next() = 0;
        NameValueLookup.LookupMode(true);
        if NameValueLookup.RunModal() <> Action::LookupOK then
            exit(false);
        NameValueLookup.GetRecord(TempNameValueBuffer);
        InstalledApp.SetRange(Name, TempNameValueBuffer.Name);
        InstalledApp.SetRange(Publisher, TempNameValueBuffer.Value);
        if not InstalledApp.FindFirst() then
            exit(false);
        AppId := InstalledApp."App ID";
        AppName := InstalledApp.Name;
        exit(true);
    end;

    /// <summary>
    /// Builds a showroom code from the extension name: its letters and digits in upper case, up to 20 characters.
    /// When a showroom with that code already exists, a number is added at the end. Returns blank for a blank name.
    /// </summary>
    procedure GetCodeFromExtension(AppName: Text) NewCode: Code[20]
    var
        Showroom: Record "SHR Showroom";
        BaseCode: Text;
        Suffix: Text;
        Counter: Integer;
    begin
        BaseCode := UpperCase(AppName);
        BaseCode := DelChr(BaseCode, '=', DelChr(BaseCode, '=', AlphanumericTxt));
        if BaseCode = '' then
            exit('');
        NewCode := CopyStr(BaseCode, 1, MaxStrLen(NewCode));
        Counter := 1;
        while Showroom.Get(NewCode) do begin
            Counter += 1;
            Suffix := Format(Counter);
            NewCode := CopyStr(CopyStr(BaseCode, 1, MaxStrLen(NewCode) - StrLen(Suffix)) + Suffix, 1, MaxStrLen(NewCode));
        end;
    end;

    /// <summary>
    /// Returns true for tables used to load or process data, such as buffers and staging tables, whose name or caption
    /// has a word like Buffer, Temp or Staging. Their records are created by code, so they are not filled with demo data.
    /// </summary>
    procedure IsBufferTable(TableMetadata: Record "Table Metadata"): Boolean var
        BufferWords: List of[Text];
        Word: Text;
    begin
        BufferWords := BufferWordsTxt.Split(',');
        foreach Word in UpperCase(TableMetadata.Name + ' ' + TableMetadata.Caption).Split(' ', '.', '-', '_', '/', '(', ')') do
            if BufferWords.Contains(Word) then
                exit(true);
        exit(false);
    end;

    procedure GetTableName(TableId: Integer): Text var
        TableMetadata: Record "Table Metadata";
    begin
        if TableMetadata.Get(TableId) then
            exit(TableMetadata.Name);
        exit('');
    end;

    local procedure IsGeneratedType("Field": Record "Field"): Boolean
    begin
        exit(not(Field.Type in[Field.Type::BLOB, Field.Type::Media, Field.Type::MediaSet, Field.Type::RecordID, Field.Type::TableFilter, Field.Type::DateFormula, Field.Type::Duration]));
    end;
}
