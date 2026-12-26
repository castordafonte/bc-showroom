table 88904 "SHR Generated Record"
{
    Caption = 'Showroom Generated Record', Comment = 'ESP="Registro generado por Showroom"';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.', Comment = 'ESP="Nº mov."';
            AutoIncrement = true;
        }
        field(2; "Showroom Code"; Code[20])
        {
            Caption = 'Showroom Code', Comment = 'ESP="Cód. showroom"';
            TableRelation = "SHR Showroom";
        }
        field(10; "Table ID"; Integer)
        {
            Caption = 'Table ID', Comment = 'ESP="Id. tabla"';
        }
        field(11; "Record System ID"; Guid)
        {
            Caption = 'Record System ID', Comment = 'ESP="Id. sistema del registro"';
        }
        field(20; "Generated At"; DateTime)
        {
            Caption = 'Generated At', Comment = 'ESP="Generado el"';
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
