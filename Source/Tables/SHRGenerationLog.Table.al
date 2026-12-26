table 88903 "SHR Generation Log"
{
    Caption = 'Showroom Generation Log', Comment = 'ESP="Registro de generación de Showroom"';
    DataClassification = CustomerContent;
    LookupPageId = "SHR Generation Log";
    DrillDownPageId = "SHR Generation Log";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.', Comment = 'ESP="Nº mov."';
            ToolTip = 'Specifies the number of the entry.', Comment = 'ESP="Especifica el número del movimiento."';
            AutoIncrement = true;
        }
        field(2; "Showroom Code"; Code[20])
        {
            Caption = 'Showroom Code', Comment = 'ESP="Cód. showroom"';
            ToolTip = 'Specifies the showroom whose generation or import wrote the entry.', Comment = 'ESP="Especifica el showroom cuya generación o importación escribió el movimiento."';
            TableRelation = "SHR Showroom";
        }
        field(10; "Table ID"; Integer)
        {
            Caption = 'Table ID', Comment = 'ESP="Id. tabla"';
            ToolTip = 'Specifies the table of the record.', Comment = 'ESP="Especifica la tabla del registro."';
        }
        field(11; "Table Caption"; Text[249])
        {
            Caption = 'Table', Comment = 'ESP="Tabla"';
            ToolTip = 'Specifies the caption of the table of the record.', Comment = 'ESP="Especifica el nombre de la tabla del registro."';
        }
        field(12; "Record No."; Integer)
        {
            Caption = 'Record No.', Comment = 'ESP="Nº registro"';
            ToolTip = 'Specifies the position of the record among the records generated or imported for the table.', Comment = 'ESP="Especifica la posición del registro entre los registros generados o importados para la tabla."';
        }
        field(20; "Field No."; Integer)
        {
            Caption = 'Field No.', Comment = 'ESP="Nº campo"';
            ToolTip = 'Specifies the field that could not be filled.', Comment = 'ESP="Especifica el campo que no se pudo rellenar."';
        }
        field(21; "Field Caption"; Text[80])
        {
            Caption = 'Field', Comment = 'ESP="Campo"';
            ToolTip = 'Specifies the caption of the field that could not be filled.', Comment = 'ESP="Especifica el nombre del campo que no se pudo rellenar."';
        }
        field(22; Value; Text[250])
        {
            Caption = 'Value', Comment = 'ESP="Valor"';
            ToolTip = 'Specifies the value that was tried.', Comment = 'ESP="Especifica el valor que se intentó escribir."';
        }
        field(30; "Error Message"; Text[2048])
        {
            Caption = 'Error Message', Comment = 'ESP="Mensaje de error"';
            ToolTip = 'Specifies why the field could not be filled. The field was left blank and the generation went on.', Comment = 'ESP="Especifica por qué no se pudo rellenar el campo. El campo se dejó en blanco y la generación continuó."';
        }
        field(40; "Created At"; DateTime)
        {
            Caption = 'Created At', Comment = 'ESP="Creado el"';
            ToolTip = 'Specifies when the entry was written.', Comment = 'ESP="Especifica cuándo se escribió el movimiento."';
        }
    }
    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(Showroom; "Showroom Code")
        {
        }
    }
}
