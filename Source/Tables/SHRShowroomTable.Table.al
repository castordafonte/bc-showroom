table 88901 "SHR Showroom Table"
{
    Caption = 'Showroom Table', Comment = 'ESP="Tabla de showroom"';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Showroom Code"; Code[20])
        {
            Caption = 'Showroom Code', Comment = 'ESP="Cód. showroom"';
            ToolTip = 'Specifies the showroom this table belongs to.', Comment = 'ESP="Especifica el showroom al que pertenece la tabla."';
            TableRelation = "SHR Showroom";
            NotBlank = true;
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.', Comment = 'ESP="Nº línea"';
            ToolTip = 'Specifies the order in which the tables are filled. Fill the tables that others depend on first.', Comment = 'ESP="Especifica el orden en que se rellenan las tablas. Rellene primero las tablas de las que dependen otras."';
        }
        field(10; "Table ID"; Integer)
        {
            Caption = 'Table ID', Comment = 'ESP="Id. tabla"';
            ToolTip = 'Specifies the table that is filled with demo data.', Comment = 'ESP="Especifica la tabla que se rellena con datos de prueba."';
            TableRelation = AllObjWithCaption."Object ID" where("Object Type" = const(Table));
            BlankZero = true;

            trigger OnValidate()
            var
                AllObjWithCaption: Record AllObjWithCaption;
                ShowroomMgt: Codeunit "SHR Showroom Mgt.";
            begin
                "Table Caption" := '';
                if ("Table ID" <> 0) and AllObjWithCaption.Get(AllObjWithCaption."Object Type"::Table, "Table ID") then
                    "Table Caption" := AllObjWithCaption."Object Caption";
                if "Table ID" <> xRec."Table ID" then begin
                    // Setup tables hold a single record with a blank key, so they get one record and the key is not generated.
                    "Setup Table" := ShowroomMgt.IsSetupTable("Table ID");
                    if "Setup Table" then
                        "Record Count" := 1;
                    "Data Level" := ShowroomMgt.ProposeDataLevel("Table ID", "Setup Table");
                    ShowroomMgt.LoadFields(Rec);
                end;
            end;
        }
        field(11; "Table Caption"; Text[249])
        {
            Caption = 'Table', Comment = 'ESP="Tabla"';
            ToolTip = 'Specifies the caption of the table.', Comment = 'ESP="Especifica el nombre de la tabla."';
            Editable = false;
        }
        field(20; "Record Count"; Integer)
        {
            Caption = 'Records to Create', Comment = 'ESP="Registros a crear"';
            ToolTip = 'Specifies how many records you want in this table.', Comment = 'ESP="Especifica cuántos registros quiere en esta tabla."';
            InitValue = 10;
            MinValue = 1;

            trigger OnValidate()
            begin
                if "Setup Table" and ("Record Count" > 1) then
                    Error(SetupSingleRecordErr, "Table Caption");
            end;
        }
        field(21; "Use Case"; Text[250])
        {
            Caption = 'Use Case', Comment = 'ESP="Caso de uso"';
            ToolTip = 'Specifies what the records of this table represent, for example vehicles of a rental fleet with plates and mileage. The AI uses it to generate realistic values.', Comment = 'ESP="Especifica qué representan los registros de esta tabla, por ejemplo vehículos de una flota de alquiler con matrícula y kilometraje. La IA lo usa para generar valores realistas."';
        }
        field(22; "Setup Table"; Boolean)
        {
            Caption = 'Setup Table', Comment = 'ESP="Tabla de configuración"';
            ToolTip = 'Specifies whether the table holds a single setup record. Showroom creates that record with a blank key, or fills only the blank fields when it already exists.', Comment = 'ESP="Especifica si la tabla contiene un único registro de configuración. Showroom crea ese registro con la clave en blanco, o rellena solo los campos vacíos si ya existe."';

            trigger OnValidate()
            var
                ShowroomMgt: Codeunit "SHR Showroom Mgt.";
            begin
                if "Setup Table" then
                    "Record Count" := 1;
                "Data Level" := ShowroomMgt.ProposeDataLevel("Table ID", "Setup Table");
                ShowroomMgt.ApplySetupKeyRule(Rec);
            end;
        }
        field(23; "Data Level"; Enum "SHR Data Level")
        {
            Caption = 'Data Level', Comment = 'ESP="Nivel de datos"';
            ToolTip = 'Specifies whether the table holds setup, master data or transactions. Generate Setup Data only fills the Setup tables, and within the same dependencies setup goes first, then master data, then transactions.', Comment = 'ESP="Especifica si la tabla contiene configuración, datos maestros o transacciones. Generar datos de configuración solo rellena las tablas de Configuración, y a igualdad de dependencias primero va la configuración, después los datos maestros y por último las transacciones."';
        }
        field(24; "Generation Order"; Integer)
        {
            Caption = 'Order', Comment = 'ESP="Orden"';
            ToolTip = 'Specifies the order in which the table is filled. Showroom calculates it so that every table is filled after the tables its fields refer to.', Comment = 'ESP="Especifica el orden en que se rellena la tabla. Showroom lo calcula para que cada tabla se rellene después de las tablas a las que hacen referencia sus campos."';
            Editable = false;
            BlankZero = true;
        }
        field(30; "No. of Fields"; Integer)
        {
            Caption = 'No. of Fields', Comment = 'ESP="Nº de campos"';
            ToolTip = 'Specifies how many fields of the table are generated.', Comment = 'ESP="Especifica cuántos campos de la tabla se generan."';
            FieldClass = FlowField;
            CalcFormula = count("SHR Showroom Field" where("Showroom Code"=field("Showroom Code"), "Line No."=field("Line No."), Rule=filter(<>Skip)));
            Editable = false;
        }
        field(31; "Records Inserted"; Integer)
        {
            Caption = 'Records Inserted', Comment = 'ESP="Registros insertados"';
            ToolTip = 'Specifies how many records the last generation or import inserted in this table.', Comment = 'ESP="Especifica cuántos registros insertó en esta tabla la última generación o importación."';
            Editable = false;
        }
    }
    keys
    {
        key(PK; "Showroom Code", "Line No.")
        {
            Clustered = true;
            SumIndexFields = "Record Count", "Records Inserted";
        }
        key(TableId; "Showroom Code", "Table ID")
        {
        }
        key(Order; "Showroom Code", "Generation Order")
        {
        }
    }
    var
        SetupSingleRecordErr: Label 'The table %1 is a setup table and holds a single record. Clear Setup Table if it can hold more records.', Comment = 'ESP="La tabla %1 es una tabla de configuración y contiene un único registro. Desmarque Tabla de configuración si puede contener más registros.", %1 = Table caption';

    trigger OnInsert()
    begin
        if "Line No." = 0 then
            "Line No." := GetNextLineNo();
    end;

    trigger OnDelete()
    var
        ShowroomField: Record "SHR Showroom Field";
    begin
        ShowroomField.SetRange("Showroom Code", "Showroom Code");
        ShowroomField.SetRange("Line No.", "Line No.");
        ShowroomField.DeleteAll();
    end;

    procedure GetNextLineNo(): Integer var
        ShowroomTable: Record "SHR Showroom Table";
    begin
        ShowroomTable.SetRange("Showroom Code", GetShowroomCodeForNewLine());
        if ShowroomTable.FindLast() then
            exit(ShowroomTable."Line No." + 10000);
        exit(10000);
    end;

    local procedure GetShowroomCodeForNewLine(): Code[20]
    begin
        // On a new subpage line the showroom code comes from the SubPageLink filter, not yet from the field.
        if "Showroom Code" <> '' then
            exit("Showroom Code");
        exit(CopyStr(GetFilter("Showroom Code"), 1, 20));
    end;
}
