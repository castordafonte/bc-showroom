codeunit 88901 "SHR Data Generator"
{
    var
        ShowroomMgt: Codeunit "SHR Showroom Mgt.";
        CompanionCache: Dictionary of[Text, Integer];
        DatePartnerCache: Dictionary of[Text, Integer];
        GeneratedIds: Dictionary of [Integer, List of [Guid]];
        LogShowroomCode: Code[20];
        LogTableCaption: Text[249];
        LogTableId: Integer;
        LogRecordNo: Integer;
        ErrorCount: Integer;
        MaxAttempts: Integer;
        FirstDate: Date;
        LastDate: Date;
        MinAmount: Decimal;
        MaxAmount: Decimal;
        InvalidValueErr: Label 'The value %1 is not valid for the field %2.', Comment = 'ESP="El valor %1 no es válido para el campo %2.", %1 = Value, %2 = Field caption';
        UnsupportedTypeErr: Label 'Values are not supported for fields of type %1 (field %2).', Comment = 'ESP="No se admiten valores para campos de tipo %1 (campo %2).", %1 = Field type, %2 = Field caption';
        NoUniqueKeyErr: Label 'Could not build a unique primary key for table %1 after %2 attempts, because its key fields allow few different values. Lower Records to Create for this table, or change the Generation Rule of its key fields.', Comment = 'ESP="No se ha podido construir una clave primaria única para la tabla %1 tras %2 intentos, porque sus campos clave admiten pocos valores distintos. Baje Registros a crear en esta tabla o cambie la Regla de generación de sus campos clave.", %1 = Table caption, %2 = Number of attempts';
        EmptyRelatedTableErr: Label 'The related table %1 has no records that match the filters, so the field was left blank.', Comment = 'ESP="La tabla relacionada %1 no tiene registros que cumplan los filtros, así que el campo se dejó en blanco.", %1 = Related table name';
        ValueNotInRelatedErr: Label 'The value %1 does not exist in the related table %2.', Comment = 'ESP="El valor %1 no existe en la tabla relacionada %2.", %1 = Value, %2 = Related table name';
        LettersTxt: Label 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', Locked = true;
        CacheKeyTxt: Label '%1|%2|%3', Locked = true, Comment = '%1 = Table ID, %2 = Field No., %3 = Related table ID';
        DateCacheKeyTxt: Label '%1|%2', Locked = true, Comment = '%1 = Table ID, %2 = Field No.';
        EndWordsTxt: Label 'END,ENDING,FIN,FINAL,FINALIZACION,HASTA,TO,UNTIL,EXPIRATION,EXPIRY,VENCIMIENTO,CLOSING,CIERRE,BAJA', Locked = true;
        StartWordsTxt: Label 'START,STARTING,BEGIN,BEGINNING,INICIO,INICIAL,COMIENZO,DESDE,FROM,OPENING,APERTURA,ALTA', Locked = true;
        DefaultPrefixTxt: Label 'SHR', Locked = true;

    /// <summary>
    /// Generates the requested records in every table of the showroom without AI, each table after the tables it refers to.
    /// With SetupOnly, only the tables with the Setup data level are filled. Values are built from the type, length and relation
    /// of each field, within the date and amount ranges of the showroom. A field that cannot be filled is left blank and written
    /// to the generation log, and the generation goes on. Returns the number of records inserted.
    /// </summary>
    procedure Generate(var Showroom: Record "SHR Showroom"; SetupOnly: Boolean) TotalInserted: Integer
    var
        ShowroomTable: Record "SHR Showroom Table";
    begin
        Randomize();
        StartLog(Showroom.Code);
        SetRanges(Showroom);
        ShowroomMgt.SortByDependencies(Showroom.Code);
        ShowroomTable.SetCurrentKey("Showroom Code", "Generation Order");
        ShowroomTable.SetRange("Showroom Code", Showroom.Code);
        if SetupOnly then
            ShowroomTable.SetRange("Data Level", ShowroomTable."Data Level"::Setup);
        if ShowroomTable.FindSet(true) then
            repeat
                TotalInserted += GenerateTable(Showroom, ShowroomTable);
            until ShowroomTable.Next() = 0;
        Showroom.MarkGenerated();
    end;

    /// <summary>
    /// Clears the generation log of the showroom and starts counting the fields that cannot be filled.
    /// </summary>
    procedure StartLog(ShowroomCode: Code[20])
    var
        GenerationLog: Record "SHR Generation Log";
    begin
        GenerationLog.SetRange("Showroom Code", ShowroomCode);
        GenerationLog.DeleteAll();
        LogShowroomCode := ShowroomCode;
        ErrorCount := 0;
        Clear(CompanionCache);
        Clear(DatePartnerCache);
        Clear(GeneratedIds);
    end;

    local procedure SetRanges(Showroom: Record "SHR Showroom")
    begin
        // Blank dates (showrooms created before the dates were proposed) mean the year of the work date; a blank amount range means 0 to 1,000.
        FirstDate := Showroom."Starting Date";
        if FirstDate = 0D then
            FirstDate := CalcDate('<-CY>', WorkDate());
        LastDate := Showroom."Ending Date";
        if LastDate = 0D then
            LastDate := CalcDate('<CY>', WorkDate());
        if LastDate < FirstDate then
            LastDate := FirstDate;
        MinAmount := Showroom."Min. Amount";
        MaxAmount := Showroom."Max. Amount";
        if (MinAmount = 0) and (MaxAmount = 0) then
            MaxAmount := 1000;
    end;

    /// <summary>
    /// Remembers a record inserted by the generation or the import, so that Delete Generated Data can remove it later.
    /// </summary>
    procedure TrackInserted(var RecRef: RecordRef)
    var
        GeneratedRecord: Record "SHR Generated Record";
    begin
        GeneratedRecord.Init();
        GeneratedRecord."Showroom Code" := LogShowroomCode;
        GeneratedRecord."Table ID" := RecRef.Number();
        GeneratedRecord."Record System ID" := RecRef.Field(RecRef.SystemIdNo()).Value();
        GeneratedRecord."Generated At" := CurrentDateTime();
        GeneratedRecord.Insert();
        RememberGenerated(GeneratedRecord."Table ID", GeneratedRecord."Record System ID");
    end;

    local procedure RememberGenerated(TableId: Integer; RecordSystemId: Guid)
    var
        Ids: List of [Guid];
    begin
        if GeneratedIds.ContainsKey(TableId) then
            Ids := GeneratedIds.Get(TableId);
        Ids.Add(RecordSystemId);
        GeneratedIds.Set(TableId, Ids);
    end;

    /// <summary>
    /// When this run already created records in the related table, only those are offered as parents, so that the new records
    /// are not attached to the data that existed before.
    /// </summary>
    local procedure KeepOnlyGenerated(var RelatedRef: RecordRef)
    var
        RecordSystemId: Guid;
    begin
        if not GeneratedIds.ContainsKey(RelatedRef.Number()) then
            exit;
        foreach RecordSystemId in GeneratedIds.Get(RelatedRef.Number()) do
            if RelatedRef.GetBySystemId(RecordSystemId) then
                RelatedRef.Mark(true);
        RelatedRef.MarkedOnly(true);
    end;

    /// <summary>
    /// Sets the table and the record number that the next log entries refer to.
    /// </summary>
    procedure SetLogContext(ShowroomTable: Record "SHR Showroom Table"; RecordNo: Integer)
    begin
        LogTableId := ShowroomTable."Table ID";
        LogTableCaption := ShowroomTable."Table Caption";
        LogRecordNo := RecordNo;
    end;

    /// <summary>
    /// Returns how many fields could not be filled since the log was started.
    /// </summary>
    procedure GetErrorCount(): Integer
    begin
        exit(ErrorCount);
    end;

    local procedure GenerateTable(Showroom: Record "SHR Showroom"; var ShowroomTable: Record "SHR Showroom Table") Inserted: Integer
    var
        ShowroomField: Record "SHR Showroom Field";
        RecRef: RecordRef;
        Seed: Integer;
        Index: Integer;
        Attempts: Integer;
    begin
        ShowroomTable.TestField("Table ID");
        ShowroomMgt.EnsureFields(ShowroomTable);
        ShowroomField.SetRange("Showroom Code", ShowroomTable."Showroom Code");
        ShowroomField.SetRange("Line No.", ShowroomTable."Line No.");
        ShowroomField.SetFilter(Rule, '<>%1', ShowroomField.Rule::Skip);
        RecRef.Open(ShowroomTable."Table ID");
        if ShowroomTable."Setup Table" then begin
            // A setup table holds one record: create it, or complete only the blank fields of the existing one.
            SetLogContext(ShowroomTable, 1);
            if RecRef.FindFirst() then begin
                FillRecord(RecRef, ShowroomField, ShowroomTable, 1, Showroom."Validate Fields", true);
                RecRef.Modify(Showroom."Validate Fields");
            end else begin
                RecRef.Init();
                FillRecord(RecRef, ShowroomField, ShowroomTable, 1, Showroom."Validate Fields", false);
                RecRef.Insert(Showroom."Validate Fields");
                TrackInserted(RecRef);
            end;
            Inserted := 1;
        end else begin
            MaxAttempts := 1000;
            // Counters continue after the records that already exist, so that generated keys do not collide with them.
            Seed := RecRef.Count();
            for Index := 1 to ShowroomTable."Record Count" do begin
                SetLogContext(ShowroomTable, Index);
                Attempts := 0;
                repeat
                    Attempts += 1;
                    if Attempts > MaxAttempts then
                        Error(NoUniqueKeyErr, ShowroomTable."Table Caption", MaxAttempts);
                    RecRef.Init();
                    FillRecord(RecRef, ShowroomField, ShowroomTable, Seed + Index + Attempts - 1, Showroom."Validate Fields", false);
                until not PrimaryKeyExists(RecRef);
                RecRef.Insert(Showroom."Validate Fields");
                TrackInserted(RecRef);
                Inserted += 1;
            end;
        end;
        RecRef.Close();
        ShowroomTable."Records Inserted" := Inserted;
        ShowroomTable.Modify();
    end;

    local procedure FillRecord(var RecRef: RecordRef; var ShowroomField: Record "SHR Showroom Field"; ShowroomTable: Record "SHR Showroom Table"; Counter: Integer; Validate: Boolean; OnlyBlank: Boolean)
    var
        FldRef: FieldRef;
    begin
        if ShowroomField.FindSet() then
            repeat
                if RecRef.FieldExist(ShowroomField."Field No.") then begin
                    FldRef := RecRef.Field(ShowroomField."Field No.");
                    if not OnlyBlank or IsBlank(FldRef) then
                        // Primary key fields are never validated: their OnValidate often checks number series or forbids manual numbers.
                        FillField(RecRef, ShowroomField, ShowroomTable, Counter, Validate and not ShowroomField."In Primary Key");
                end;
            until ShowroomField.Next() = 0;
    end;

    local procedure FillField(var RecRef: RecordRef; ShowroomField: Record "SHR Showroom Field"; ShowroomTable: Record "SHR Showroom Table"; Counter: Integer; Validate: Boolean)
    var
        FldRef: FieldRef;
        Value: Variant;
    begin
        case ShowroomField.Rule of
            ShowroomField.Rule::"Fixed Value": begin
                ApplyTextValue(RecRef, ShowroomField, ShowroomField."Fixed Value", Validate, false);
                exit;
            end;
            ShowroomField.Rule::"Value List": begin
                ApplyTextValue(RecRef, ShowroomField, PickFromList(ShowroomField."Fixed Value"), Validate, false);
                exit;
            end;
        end;
        if HasRelation(ShowroomField) then begin
            FillRelatedField(RecRef, ShowroomField, Validate);
            exit;
        end;
        FldRef := RecRef.Field(ShowroomField."Field No.");
        if BuildAutoValue(RecRef, FldRef, ShowroomField, ShowroomTable, Counter, Value) then
            ApplyValue(RecRef, ShowroomField, Value, Validate);
    end;

    local procedure BuildAutoValue(var RecRef: RecordRef; var FldRef: FieldRef; ShowroomField: Record "SHR Showroom Field"; ShowroomTable: Record "SHR Showroom Table"; Counter: Integer; var Value: Variant): Boolean
    begin
        case FldRef.Type() of
            FieldType::Code:
                Value := BuildCode(ShowroomField, ShowroomTable, Counter, FldRef.Length());
            FieldType::Text:
                Value := CopyStr(ShowroomField."Field Caption" + ' ' + Format(Counter), 1, FldRef.Length());
            FieldType::Integer, FieldType::BigInteger:
                if ShowroomField."In Primary Key" then
                    Value := Counter * 10000
                else
                    Value := Random(100);
            FieldType::Decimal:
                Value := RandomAmount();
            FieldType::Boolean:
                Value := Random(2) = 1;
            FieldType::Date:
                Value := RandomDateFor(RecRef, ShowroomField);
            FieldType::Time:
                Value := RandomTime();
            FieldType::DateTime:
                Value := CreateDateTime(RandomDateFor(RecRef, ShowroomField), RandomTime());
            FieldType::Option: begin
                if FldRef.EnumValueCount() = 0 then
                    exit(false);
                Value := FldRef.GetEnumValueOrdinal(Random(FldRef.EnumValueCount()));
            end;
            FieldType::Guid:
                Value := CreateGuid();
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure ApplyValue(var RecRef: RecordRef; ShowroomField: Record "SHR Showroom Field"; Value: Variant; Validate: Boolean)
    var
        FldRef: FieldRef;
        OldValue: Variant;
    begin
        FldRef := RecRef.Field(ShowroomField."Field No.");
        OldValue := FldRef.Value();
        if TryAssign(FldRef, Value, Validate) then
            exit;
        LogFailure(ShowroomField, Format(Value), GetLastErrorText());
        FldRef.Value(OldValue);
    end;

    /// <summary>
    /// Writes a value given as text into the field. When the value is not valid or does not exist in the related table, the field
    /// takes a consistent existing record of that table if FillMissing is set; otherwise it is left as it was and the error is logged.
    /// </summary>
    procedure ApplyTextValue(var RecRef: RecordRef; ShowroomField: Record "SHR Showroom Field"; ValueText: Text; Validate: Boolean; FillMissing: Boolean)
    var
        FldRef: FieldRef;
        OldValue: Variant;
        ErrorText: Text;
    begin
        if ValueText = '' then
            exit;
        FldRef := RecRef.Field(ShowroomField."Field No.");
        OldValue := FldRef.Value();
        // AL evaluates both sides of "and", so the related table is only read when the field has one.
        if HasRelation(ShowroomField) then
            if not RelatedValueExists(ShowroomField, ValueText) then
                ErrorText := StrSubstNo(ValueNotInRelatedErr, ValueText, ShowroomField."Related Table Name");
        if ErrorText = '' then begin
            if TrySetValueFromText(FldRef, ValueText, Validate) then
                exit;
            ErrorText := GetLastErrorText();
        end;
        FldRef.Value(OldValue);
        if FillMissing and HasRelation(ShowroomField) then
            FillRelatedField(RecRef, ShowroomField, Validate)
        else
            LogFailure(ShowroomField, ValueText, ErrorText);
    end;

    /// <summary>
    /// Fills a blank field that refers to another table with an existing record of that table. Other fields are left as they are.
    /// </summary>
    procedure FillBlankRelation(var RecRef: RecordRef; ShowroomField: Record "SHR Showroom Field"; Validate: Boolean)
    var
        FldRef: FieldRef;
    begin
        if not HasRelation(ShowroomField) then
            exit;
        FldRef := RecRef.Field(ShowroomField."Field No.");
        if IsBlank(FldRef) then
            FillRelatedField(RecRef, ShowroomField, Validate);
    end;

    /// <summary>
    /// Fills a field that refers to another table with an existing record of that table. The other key fields of that record are
    /// copied into the fields of this record that refer to the same parent tables (for example the journal template of a journal batch),
    /// so that filtered relations are met. Several records are tried before the field is left blank and the error logged.
    /// </summary>
    local procedure FillRelatedField(var RecRef: RecordRef; ShowroomField: Record "SHR Showroom Field"; Validate: Boolean)
    var
        RelatedRef: RecordRef;
        Companions: Dictionary of[Integer, Integer];
        ErrorText: Text;
        TriedValue: Text;
        Attempt: Integer;
    begin
        // A few different related records are tried; one of them usually passes the validation of the field.
        for Attempt := 1 to 5 do begin
            if not PickRelatedRecord(RecRef, ShowroomField, RelatedRef, Companions) then begin
                LogFailure(ShowroomField, '', StrSubstNo(EmptyRelatedTableErr, ShowroomField."Related Table Name"));
                exit;
            end;
            if ApplyRelatedRecord(RecRef, ShowroomField, RelatedRef, Companions, Validate, ErrorText, TriedValue) then
                exit;
        end;
        LogFailure(ShowroomField, TriedValue, ErrorText);
    end;

    local procedure PickRelatedRecord(var RecRef: RecordRef; ShowroomField: Record "SHR Showroom Field"; var RelatedRef: RecordRef; var Companions: Dictionary of[Integer, Integer]): Boolean var
        RecordCount: Integer;
    begin
        Clear(Companions);
        if RelatedRef.Number() <> 0 then
            RelatedRef.Close();
        RelatedRef.Open(ShowroomField."Related Table ID");
        FindCompanions(RecRef.Number(), ShowroomField, RelatedRef, Companions);
        ApplyRelatedFilters(RecRef, ShowroomField, RelatedRef, Companions, true);
        KeepOnlyGenerated(RelatedRef);
        if not RelatedRef.FindFirst() then begin
            // The parent already in this record has no children there: take any record and let the free companion fields follow it.
            ApplyRelatedFilters(RecRef, ShowroomField, RelatedRef, Companions, false);
            KeepOnlyGenerated(RelatedRef);
            if not RelatedRef.FindFirst() then
                exit(false);
        end;
        // A random existing record, so that generated data spreads over the related table.
        RecordCount := RelatedRef.Count();
        // Moving far into a large table is slow, so the spread is limited to its first records.
        if RecordCount > MaxRelatedSpread() then
            RecordCount := MaxRelatedSpread();
        RelatedRef.FindSet();
        if RecordCount > 1 then
            RelatedRef.Next(Random(RecordCount) - 1);
        exit(true);
    end;

    local procedure MaxRelatedSpread(): Integer
    begin
        exit(200);
    end;

    local procedure ApplyRelatedFilters(var RecRef: RecordRef; ShowroomField: Record "SHR Showroom Field"; var RelatedRef: RecordRef; Companions: Dictionary of[Integer, Integer]; AllCompanions: Boolean)
    var
        CompanionField: Record "SHR Showroom Field";
        CompanionRef: FieldRef;
        CompanionNo: Integer;
    begin
        RelatedRef.Reset();
        if ShowroomField."Relation Filter" <> '' then
            RelatedRef.SetView(ShowroomField."Relation Filter");
        // Own filter group, so that the relation filter of the user is kept.
        RelatedRef.FilterGroup(10);
        foreach CompanionNo in Companions.Keys() do begin
            CompanionRef := RecRef.Field(CompanionNo);
            if not IsBlank(CompanionRef) then
                if AllCompanions or not IsFreeCompanion(ShowroomField, CompanionNo, CompanionField) then
                    RelatedRef.Field(Companions.Get(CompanionNo)).SetRange(CompanionRef.Value());
        end;
        RelatedRef.FilterGroup(0);
    end;

    local procedure ApplyRelatedRecord(var RecRef: RecordRef; ShowroomField: Record "SHR Showroom Field"; var RelatedRef: RecordRef; Companions: Dictionary of[Integer, Integer]; Validate: Boolean; var ErrorText: Text; var TriedValue: Text): Boolean var
        CompanionField: Record "SHR Showroom Field";
        FldRef: FieldRef;
        NewValue: Variant;
        OldValue: Variant;
        CompanionNo: Integer;
    begin
        // Parents first: validating a parent field usually clears the child field, which is written afterwards.
        foreach CompanionNo in Companions.Keys() do begin
            FldRef := RecRef.Field(CompanionNo);
            NewValue := RelatedRef.Field(Companions.Get(CompanionNo)).Value();
            if Format(FldRef.Value(), 0, 9) <> Format(NewValue, 0, 9) then
                if IsFreeCompanion(ShowroomField, CompanionNo, CompanionField) then
                    if not TryAssign(FldRef, NewValue, Validate and not CompanionField."In Primary Key") then begin
                        ErrorText := GetLastErrorText();
                        TriedValue := Format(NewValue);
                        exit(false);
                    end;
        end;
        FldRef := RecRef.Field(ShowroomField."Field No.");
        OldValue := FldRef.Value();
        NewValue := RelatedRef.Field(GetRelatedFieldNo(RelatedRef, ShowroomField)).Value();
        TriedValue := Format(NewValue);
        if TryAssign(FldRef, NewValue, Validate) then
            exit(true);
        ErrorText := GetLastErrorText();
        FldRef.Value(OldValue);
        exit(false);
    end;

    local procedure IsFreeCompanion(ShowroomField: Record "SHR Showroom Field"; CompanionNo: Integer; var CompanionField: Record "SHR Showroom Field"): Boolean
    begin
        // Only companions generated automatically may follow the related record; fixed, listed and skipped values are kept.
        if not CompanionField.Get(ShowroomField."Showroom Code", ShowroomField."Line No.", CompanionNo) then
            exit(false);
        exit(CompanionField.Rule = CompanionField.Rule::Auto);
    end;

    /// <summary>
    /// For every other key field of the related table that refers to a parent table, finds the field of this table that refers to the
    /// same parent table. When several do, the one whose name shares more words with the field being filled wins, then the closest one.
    /// </summary>
    local procedure FindCompanions(TableId: Integer; ShowroomField: Record "SHR Showroom Field"; var RelatedRef: RecordRef; var Companions: Dictionary of[Integer, Integer])
    var
        RelatedKeyField: Record "Field";
        KeyRef: KeyRef;
        TargetNo: Integer;
        KeyFieldNo: Integer;
        CompanionNo: Integer;
        Index: Integer;
    begin
        TargetNo := GetRelatedFieldNo(RelatedRef, ShowroomField);
        KeyRef := RelatedRef.KeyIndex(1);
        for Index := 1 to KeyRef.FieldCount() do begin
            KeyFieldNo := KeyRef.FieldIndex(Index).Number();
            if KeyFieldNo <> TargetNo then
                if RelatedKeyField.Get(RelatedRef.Number(), KeyFieldNo) then
                    if RelatedKeyField.RelationTableNo <> 0 then begin
                        CompanionNo := FindCompanionField(TableId, ShowroomField, RelatedKeyField.RelationTableNo);
                        if (CompanionNo <> 0) and not Companions.ContainsKey(CompanionNo) then
                            Companions.Add(CompanionNo, KeyFieldNo);
                    end;
        end;
    end;

    local procedure FindCompanionField(TableId: Integer; ShowroomField: Record "SHR Showroom Field"; ParentTableId: Integer) BestNo: Integer
    var
        "Field": Record "Field";
        CacheKey: Text;
        Score: Integer;
        BestScore: Integer;
        Distance: Integer;
        BestDistance: Integer;
    begin
        CacheKey := StrSubstNo(CacheKeyTxt, TableId, ShowroomField."Field No.", ParentTableId);
        if CompanionCache.Get(CacheKey, BestNo) then
            exit(BestNo);
        BestScore := -1;
        BestDistance := 0;
        Field.SetRange(TableNo, TableId);
        Field.SetRange(RelationTableNo, ParentTableId);
        Field.SetRange(Class, Field.Class::Normal);
        Field.SetFilter("No.", '<>%1', ShowroomField."Field No.");
        if Field.FindSet() then
            repeat
                Score := CommonWords(ShowroomField."Field Name", Field.FieldName);
                Distance := Abs(Field."No." - ShowroomField."Field No.");
                if (Score > BestScore) or ((Score = BestScore) and (Distance < BestDistance)) then begin
                    BestNo := Field."No.";
                    BestScore := Score;
                    BestDistance := Distance;
                end;
            until Field.Next() = 0;
        CompanionCache.Add(CacheKey, BestNo);
    end;

    /// <summary>
    /// Returns a random date for the field. When the field is the end of a range (End Date, Fecha Fin, Valid To...) and its start
    /// field already has a value, the date falls 1 to 30 days after it; a start field gets a date 1 to 30 days before its end.
    /// </summary>
    local procedure RandomDateFor(var RecRef: RecordRef; ShowroomField: Record "SHR Showroom Field"): Date var
        PartnerRef: FieldRef;
        PartnerDate: Date;
        PartnerNo: Integer;
    begin
        PartnerNo := FindDatePartner(RecRef.Number(), ShowroomField);
        if PartnerNo = 0 then
            exit(RandomDate());
        PartnerRef := RecRef.Field(PartnerNo);
        if IsBlank(PartnerRef) then
            exit(RandomDate());
        if PartnerRef.Type() = FieldType::DateTime then
            PartnerDate := DT2Date(PartnerRef.Value())
        else
            PartnerDate := PartnerRef.Value();
        if IsRangeEnd(ShowroomField."Field Name") then
            exit(PartnerDate + Random(30));
        exit(PartnerDate - Random(30));
    end;

    /// <summary>
    /// For a date field whose name marks the start or the end of a range, finds the date field of the same table that marks the
    /// other end and shares more words with it, for example Fecha Inicio for Fecha Fin. Returns 0 when there is none.
    /// </summary>
    local procedure FindDatePartner(TableId: Integer; ShowroomField: Record "SHR Showroom Field") BestNo: Integer
    var
        "Field": Record "Field";
        CacheKey: Text;
        IsEnd: Boolean;
        Score: Integer;
        BestScore: Integer;
        Distance: Integer;
        BestDistance: Integer;
    begin
        CacheKey := StrSubstNo(DateCacheKeyTxt, TableId, ShowroomField."Field No.");
        if DatePartnerCache.Get(CacheKey, BestNo) then
            exit(BestNo);
        IsEnd := IsRangeEnd(ShowroomField."Field Name");
        if IsEnd or IsRangeStart(ShowroomField."Field Name") then begin
            BestScore := -1;
            BestDistance := 0;
            Field.SetRange(TableNo, TableId);
            Field.SetRange(Class, Field.Class::Normal);
            Field.SetFilter(Type, '%1|%2', Field.Type::Date, Field.Type::DateTime);
            Field.SetFilter("No.", '<>%1', ShowroomField."Field No.");
            if Field.FindSet() then
                repeat
                    if (IsEnd and IsRangeStart(Field.FieldName)) or (not IsEnd and IsRangeEnd(Field.FieldName)) then begin
                        Score := CommonWords(ShowroomField."Field Name", Field.FieldName);
                        Distance := Abs(Field."No." - ShowroomField."Field No.");
                        if (Score > BestScore) or ((Score = BestScore) and (Distance < BestDistance)) then begin
                            BestNo := Field."No.";
                            BestScore := Score;
                            BestDistance := Distance;
                        end;
                    end;
                until Field.Next() = 0;
        end;
        DatePartnerCache.Add(CacheKey, BestNo);
    end;

    local procedure IsRangeEnd(FieldName: Text): Boolean
    begin
        exit(HasKeyword(FieldName, EndWordsTxt));
    end;

    local procedure IsRangeStart(FieldName: Text): Boolean
    begin
        exit(HasKeyword(FieldName, StartWordsTxt));
    end;

    local procedure HasKeyword(FieldName: Text; Keywords: Text): Boolean var
        KeywordList: List of[Text];
        Word: Text;
    begin
        KeywordList := Keywords.Split(',');
        foreach Word in UpperCase(FieldName).Split(' ', '.', '-', '_', '/', '(', ')') do
            if KeywordList.Contains(Word) then
                exit(true);
        exit(false);
    end;

    local procedure CommonWords(FirstName: Text; SecondName: Text) Common: Integer
    var
        SecondWords: List of[Text];
        Word: Text;
    begin
        SecondWords := UpperCase(SecondName).Split(' ', '.', '-', '_', '/', '(', ')');
        foreach Word in UpperCase(FirstName).Split(' ', '.', '-', '_', '/', '(', ')') do
            if (StrLen(Word) > 1) and SecondWords.Contains(Word) then
                Common += 1;
    end;

    /// <summary>
    /// Returns one of the values separated by | at random, without surrounding spaces.
    /// </summary>
    procedure PickFromList(ValueList: Text): Text var
        Values: List of[Text];
        Value: Text;
    begin
        foreach Value in ValueList.Split('|') do
            if Value.Trim() <> '' then
                Values.Add(Value.Trim());
        if Values.Count() = 0 then
            exit('');
        exit(Values.Get(Random(Values.Count())));
    end;

    local procedure RandomDate(): Date
    begin
        exit(FirstDate + Random(LastDate - FirstDate + 1) - 1);
    end;

    local procedure RandomAmount(): Decimal var
        Steps: Decimal;
    begin
        // Whole cents between the minimum and the maximum amount of the showroom.
        Steps := Round((MaxAmount - MinAmount) * 100, 1);
        if Steps > 2147483646 then
            Steps := 2147483646;
        exit(MinAmount + (Random(Steps + 1) - 1) / 100);
    end;

    local procedure RandomTime(): Time
    begin
        // Office hours, whole minutes.
        exit(080000T + Random(540) * 60000);
    end;

    local procedure BuildCode(ShowroomField: Record "SHR Showroom Field"; ShowroomTable: Record "SHR Showroom Table"; Counter: Integer; Length: Integer) Candidate: Text
    var
        Source: Text;
        Prefix: Text;
        Number: Text;
    begin
        // Keys take the prefix from the table (VEH-0001 for Vehicle), other codes from the field.
        if ShowroomField."In Primary Key" then
            Source := ShowroomTable."Table Caption"
        else
            Source := ShowroomField."Field Caption";
        Source := UpperCase(Source);
        Prefix := CopyStr(DelChr(Source, '=', DelChr(Source, '=', LettersTxt)), 1, 3);
        if Prefix = '' then
            Prefix := DefaultPrefixTxt;
        Number := Format(Counter);
        while StrLen(Number) < 4 do
            Number := '0' + Number;
        Candidate := Prefix + '-' + Number;
        if StrLen(Candidate) > Length then
            Candidate := CopyStr(Candidate, StrLen(Candidate) - Length + 1);
    end;

    /// <summary>
    /// Returns true when a record with the primary key values of RecRef already exists in the table.
    /// </summary>
    procedure PrimaryKeyExists(var RecRef: RecordRef): Boolean var
        ExistingRef: RecordRef;
        FldRef: FieldRef;
        KeyRef: KeyRef;
        Index: Integer;
    begin
        ExistingRef.Open(RecRef.Number());
        KeyRef := ExistingRef.KeyIndex(1);
        for Index := 1 to KeyRef.FieldCount() do begin
            FldRef := KeyRef.FieldIndex(Index);
            FldRef.SetRange(RecRef.Field(FldRef.Number()).Value());
        end;
        exit(not ExistingRef.IsEmpty());
    end;

    /// <summary>
    /// Returns true when the field has no value: empty text, zero, false, a blank date...
    /// </summary>
    procedure IsBlank(var FldRef: FieldRef): Boolean var
        HasValue: Boolean;
    begin
        // TestField knows what "blank" means for every field type.
        HasValue := TryTestField(FldRef);
        ClearLastError();
        exit(not HasValue);
    end;

    [TryFunction]
    local procedure TryTestField(var FldRef: FieldRef)
    begin
        FldRef.TestField();
    end;

    local procedure HasRelation(ShowroomField: Record "SHR Showroom Field"): Boolean
    begin
        // A relation to the own table (hierarchies) cannot be resolved while the table is being filled.
        exit((ShowroomField."Related Table ID" <> 0) and (ShowroomField."Related Table ID" <> ShowroomField."Table ID"));
    end;

    local procedure RelatedValueExists(ShowroomField: Record "SHR Showroom Field"; ValueText: Text): Boolean var
        RelatedRef: RecordRef;
        FldRef: FieldRef;
        IntValue: Integer;
    begin
        RelatedRef.Open(ShowroomField."Related Table ID");
        if ShowroomField."Relation Filter" <> '' then
            RelatedRef.SetView(ShowroomField."Relation Filter");
        RelatedRef.FilterGroup(10);
        FldRef := RelatedRef.Field(GetRelatedFieldNo(RelatedRef, ShowroomField));
        case FldRef.Type() of
            FieldType::Code, FieldType::Text:
                FldRef.SetRange(CopyStr(UpperCase(ValueText), 1, FldRef.Length()));
            FieldType::Integer:
                if Evaluate(IntValue, ValueText) then
                    FldRef.SetRange(IntValue)
                else
                    exit(false);
            else
                // Other relation types cannot be checked as text, so the value is kept.
                exit(true);
        end;
        exit(not RelatedRef.IsEmpty());
    end;

    /// <summary>
    /// Returns the field of the related table that holds the value. When the relation does not name it, it is the last primary key
    /// field of the same kind as the field being filled: a journal batch name, or the integer Dimension Set ID of Dimension Set Entry.
    /// </summary>
    local procedure GetRelatedFieldNo(var RelatedRef: RecordRef; ShowroomField: Record "SHR Showroom Field"): Integer var
        SourceField: Record "Field";
        KeyField: Record "Field";
        KeyRef: KeyRef;
        Index: Integer;
    begin
        if ShowroomField."Related Field No." <> 0 then
            exit(ShowroomField."Related Field No.");
        KeyRef := RelatedRef.KeyIndex(1);
        if SourceField.Get(ShowroomField."Table ID", ShowroomField."Field No.") then
            for Index := KeyRef.FieldCount()downto 1 do
                if KeyField.Get(RelatedRef.Number(), KeyRef.FieldIndex(Index).Number()) then
                    if SameKind(SourceField.Type, KeyField.Type) then
                        exit(KeyField."No.");
        exit(KeyRef.FieldIndex(KeyRef.FieldCount()).Number());
    end;

    local procedure SameKind(FirstType: Option; SecondType: Option): Boolean var
        "Field": Record "Field";
    begin
        // Code and Text values can be compared with each other; any other type must match exactly.
        if (FirstType in[Field.Type::Code, Field.Type::Text]) and (SecondType in[Field.Type::Code, Field.Type::Text]) then
            exit(true);
        exit(FirstType = SecondType);
    end;

    local procedure LogFailure(ShowroomField: Record "SHR Showroom Field"; ValueText: Text; ErrorText: Text)
    var
        GenerationLog: Record "SHR Generation Log";
    begin
        GenerationLog.Init();
        GenerationLog."Showroom Code" := LogShowroomCode;
        GenerationLog."Table ID" := LogTableId;
        GenerationLog."Table Caption" := LogTableCaption;
        GenerationLog."Record No." := LogRecordNo;
        GenerationLog."Field No." := ShowroomField."Field No.";
        GenerationLog."Field Caption" := ShowroomField."Field Caption";
        GenerationLog.Value := CopyStr(ValueText, 1, MaxStrLen(GenerationLog.Value));
        GenerationLog."Error Message" := CopyStr(ErrorText, 1, MaxStrLen(GenerationLog."Error Message"));
        GenerationLog."Created At" := CurrentDateTime();
        GenerationLog.Insert();
        ErrorCount += 1;
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryAssign(var FldRef: FieldRef; Value: Variant; Validate: Boolean)
    begin
        AssignValue(FldRef, Value, Validate);
    end;

    [TryFunction]
    local procedure TrySetValueFromText(var FldRef: FieldRef; ValueText: Text; Validate: Boolean)
    begin
        SetValueFromText(FldRef, ValueText, Validate);
    end;

    local procedure AssignValue(var FldRef: FieldRef; Value: Variant; Validate: Boolean)
    begin
        if Validate then
            FldRef.Validate(Value)
        else
            FldRef.Value(Value);
    end;

    /// <summary>
    /// Writes a value given as text into the field, converting it to the type of the field. Options accept the name,
    /// the caption or the ordinal. Dates, times and decimals accept both the local and the XML (ISO) format.
    /// </summary>
    procedure SetValueFromText(var FldRef: FieldRef; ValueText: Text; Validate: Boolean)
    var
        BoolValue: Boolean;
        IntValue: Integer;
        BigIntValue: BigInteger;
        DecValue: Decimal;
        DateValue: Date;
        TimeValue: Time;
        DateTimeValue: DateTime;
        GuidValue: Guid;
    begin
        case FldRef.Type() of
            FieldType::Code, FieldType::Text:
                AssignValue(FldRef, CopyStr(ValueText, 1, FldRef.Length()), Validate);
            FieldType::Option:
                AssignValue(FldRef, GetOptionOrdinal(FldRef, ValueText), Validate);
            FieldType::Boolean: begin
                if not Evaluate(BoolValue, ValueText) then
                    if not Evaluate(BoolValue, ValueText, 9) then
                        Error(InvalidValueErr, ValueText, FldRef.Caption());
                AssignValue(FldRef, BoolValue, Validate);
            end;
            FieldType::Integer: begin
                if not Evaluate(IntValue, ValueText) then
                    Error(InvalidValueErr, ValueText, FldRef.Caption());
                AssignValue(FldRef, IntValue, Validate);
            end;
            FieldType::BigInteger: begin
                if not Evaluate(BigIntValue, ValueText) then
                    Error(InvalidValueErr, ValueText, FldRef.Caption());
                AssignValue(FldRef, BigIntValue, Validate);
            end;
            FieldType::Decimal: begin
                if not Evaluate(DecValue, ValueText, 9) then
                    if not Evaluate(DecValue, ValueText) then
                        Error(InvalidValueErr, ValueText, FldRef.Caption());
                AssignValue(FldRef, DecValue, Validate);
            end;
            FieldType::Date: begin
                if not Evaluate(DateValue, ValueText, 9) then
                    if not Evaluate(DateValue, ValueText) then
                        Error(InvalidValueErr, ValueText, FldRef.Caption());
                AssignValue(FldRef, DateValue, Validate);
            end;
            FieldType::Time: begin
                if not Evaluate(TimeValue, ValueText, 9) then
                    if not Evaluate(TimeValue, ValueText) then
                        Error(InvalidValueErr, ValueText, FldRef.Caption());
                AssignValue(FldRef, TimeValue, Validate);
            end;
            FieldType::DateTime: begin
                if not Evaluate(DateTimeValue, ValueText, 9) then
                    if not Evaluate(DateTimeValue, ValueText) then
                        Error(InvalidValueErr, ValueText, FldRef.Caption());
                AssignValue(FldRef, DateTimeValue, Validate);
            end;
            FieldType::Guid: begin
                if not Evaluate(GuidValue, ValueText) then
                    Error(InvalidValueErr, ValueText, FldRef.Caption());
                AssignValue(FldRef, GuidValue, Validate);
            end;
            else
                Error(UnsupportedTypeErr, FldRef.Type(), FldRef.Caption());
        end;
    end;

    local procedure GetOptionOrdinal(var FldRef: FieldRef; ValueText: Text): Integer var
        Index: Integer;
        Ordinal: Integer;
    begin
        for Index := 1 to FldRef.EnumValueCount() do
            if (UpperCase(FldRef.GetEnumValueName(Index)) = UpperCase(ValueText)) or (UpperCase(FldRef.GetEnumValueCaption(Index)) = UpperCase(ValueText)) then
                exit(FldRef.GetEnumValueOrdinal(Index));
        if Evaluate(Ordinal, ValueText) then
            exit(Ordinal);
        Error(InvalidValueErr, ValueText, FldRef.Caption());
    end;
}
