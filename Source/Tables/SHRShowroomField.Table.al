table 88902 "SHR Showroom Field"
{
    Caption = 'Showroom Field', Comment = 'ESP="Campo de showroom"';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Showroom Code"; Code[20])
        {
            Caption = 'Showroom Code', Comment = 'ESP="Cód. showroom"';
            ToolTip = 'Specifies the showroom this field belongs to.', Comment = 'ESP="Especifica el showroom al que pertenece el campo."';
            TableRelation = "SHR Showroom";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.', Comment = 'ESP="Nº línea"';
            ToolTip = 'Specifies the showroom table this field belongs to.', Comment = 'ESP="Especifica la tabla de showroom a la que pertenece el campo."';
            TableRelation = "SHR Showroom Table"."Line No." where("Showroom Code"=field("Showroom Code"));
        }
        field(3; "Field No."; Integer)
        {
            Caption = 'Field No.', Comment = 'ESP="Nº campo"';
            ToolTip = 'Specifies the number of the field in the table.', Comment = 'ESP="Especifica el número del campo en la tabla."';
        }
        field(10; "Table ID"; Integer)
        {
            Caption = 'Table ID', Comment = 'ESP="Id. tabla"';
            ToolTip = 'Specifies the table of the field.', Comment = 'ESP="Especifica la tabla del campo."';
            Editable = false;
        }
        field(11; "Field Name"; Text[30])
        {
            Caption = 'Field Name', Comment = 'ESP="Nombre campo"';
            ToolTip = 'Specifies the name of the field. The records in the JSON file use it as key.', Comment = 'ESP="Especifica el nombre del campo. Los registros del fichero JSON lo usan como clave."';
            Editable = false;
        }
        field(12; "Field Caption"; Text[80])
        {
            Caption = 'Field', Comment = 'ESP="Campo"';
            ToolTip = 'Specifies the caption of the field.', Comment = 'ESP="Especifica el título del campo."';
            Editable = false;
        }
        field(13; "Field Type"; Text[30])
        {
            Caption = 'Type', Comment = 'ESP="Tipo"';
            ToolTip = 'Specifies the data type of the field.', Comment = 'ESP="Especifica el tipo de dato del campo."';
            Editable = false;
        }
        field(14; Length; Integer)
        {
            Caption = 'Length', Comment = 'ESP="Longitud"';
            ToolTip = 'Specifies the maximum length of Code and Text fields.', Comment = 'ESP="Especifica la longitud máxima de los campos Code y Text."';
            Editable = false;
            BlankZero = true;
        }
        field(15; "In Primary Key"; Boolean)
        {
            Caption = 'Primary Key', Comment = 'ESP="Clave primaria"';
            ToolTip = 'Specifies whether the field is part of the primary key, so its values must be unique.', Comment = 'ESP="Especifica si el campo forma parte de la clave primaria, por lo que sus valores deben ser únicos."';
            Editable = false;
        }
        field(16; "Related Table ID"; Integer)
        {
            Caption = 'Related Table ID', Comment = 'ESP="Id. tabla relacionada"';
            ToolTip = 'Specifies the table the field refers to. Values are taken from or checked against that table.', Comment = 'ESP="Especifica la tabla a la que hace referencia el campo. Los valores se toman o se comprueban contra esa tabla."';
            Editable = false;
            BlankZero = true;
        }
        field(17; "Related Table Name"; Text[80])
        {
            Caption = 'Related Table', Comment = 'ESP="Tabla relacionada"';
            ToolTip = 'Specifies the name of the table the field refers to.', Comment = 'ESP="Especifica el nombre de la tabla a la que hace referencia el campo."';
            Editable = false;
        }
        field(18; "Related Field No."; Integer)
        {
            Caption = 'Related Field No.', Comment = 'ESP="Nº campo relacionado"';
            ToolTip = 'Specifies the field of the related table that holds the value, when it is not the primary key.', Comment = 'ESP="Especifica el campo de la tabla relacionada que contiene el valor, cuando no es la clave primaria."';
            Editable = false;
            BlankZero = true;
        }
        field(20; Rule; Enum "SHR Generation Rule")
        {
            Caption = 'Rule', Comment = 'ESP="Regla"';
            ToolTip = 'Specifies how the value is generated: Auto builds it from the type, length and relation of the field, Fixed Value writes the same value in every record, Value List picks one of the values separated by | at random, and Skip leaves the field untouched.', Comment = 'ESP="Especifica cómo se genera el valor: Automática lo construye a partir del tipo, longitud y relación del campo, Valor fijo escribe el mismo valor en todos los registros, Lista de valores elige al azar uno de los valores separados por | y Omitir deja el campo sin tocar."';
        }
        field(21; "Fixed Value"; Text[250])
        {
            Caption = 'Values', Comment = 'ESP="Valores"';
            ToolTip = 'Specifies the value written in every record with the Fixed Value rule, or the values separated by | to choose from with the Value List rule, for example GENERAL|SALES. Write them as text in the format of the field.', Comment = 'ESP="Especifica el valor que se escribe en todos los registros con la regla Valor fijo, o los valores separados por | entre los que elegir con la regla Lista de valores, por ejemplo GENERAL|VENTAS. Escríbalos como texto en el formato del campo."';

            trigger OnValidate()
            begin
                if "Fixed Value" = '' then begin
                    if Rule in[Rule::"Fixed Value", Rule::"Value List"] then
                        Rule := Rule::Auto;
                    exit;
                end;
                if StrPos("Fixed Value", '|') > 0 then
                    Rule := Rule::"Value List"
                else
                    Rule := Rule::"Fixed Value";
            end;
        }
        field(22; Hint; Text[250])
        {
            Caption = 'Hint for AI', Comment = 'ESP="Indicación para la IA"';
            ToolTip = 'Specifies what the AI should write in this field, for example Spanish car plates or amounts between 100 and 500.', Comment = 'ESP="Especifica qué debe escribir la IA en este campo, por ejemplo matrículas españolas o importes entre 100 y 500."';
        }
        field(23; "Relation Filter"; Text[250])
        {
            Caption = 'Relation Filter', Comment = 'ESP="Filtro de relación"';
            ToolTip = 'Specifies a filter view on the related table that limits the records the value is taken from, for example WHERE(Journal Template Name=CONST(GENERAL)).', Comment = 'ESP="Especifica una vista de filtro sobre la tabla relacionada que limita los registros de los que se toma el valor, por ejemplo WHERE(Journal Template Name=CONST(GENERAL))."';

            trigger OnValidate()
            var
                RelatedRef: RecordRef;
            begin
                if "Relation Filter" = '' then
                    exit;
                TestField("Related Table ID");
                // Opening the view reports a wrong field name or syntax now instead of during generation.
                RelatedRef.Open("Related Table ID");
                RelatedRef.SetView("Relation Filter");
            end;
        }
    }
    keys
    {
        key(PK; "Showroom Code", "Line No.", "Field No.")
        {
            Clustered = true;
        }
    }
}
