page 88904 "SHR Generation Log"
{
    Caption = 'Showroom Generation Log', Comment = 'ESP="Registro de generación de Showroom"';
    AboutTitle = 'About the generation log', Comment = 'ESP="Acerca del registro de generación"';
    AboutText = 'Lists the fields that the last generation or import of each showroom could not fill, with the value tried and the error. Those fields were left blank. Use Fixed Value, Value List or Relation Filter on the field to fix them.', Comment = 'ESP="Muestra los campos que la última generación o importación de cada showroom no pudo rellenar, con el valor intentado y el error. Esos campos se dejaron en blanco. Use Valor fijo, Lista de valores o Filtro de relación en el campo para corregirlos."';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "SHR Generation Log";
    SourceTableView = sorting("Entry No.")order(descending);
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Showroom Code"; Rec."Showroom Code")
                {
                    Visible = false;
                }
                field("Table Caption"; Rec."Table Caption")
                {
                }
                field("Record No."; Rec."Record No.")
                {
                }
                field("Field Caption"; Rec."Field Caption")
                {
                }
                field(Value; Rec.Value)
                {
                }
                field("Error Message"; Rec."Error Message")
                {
                }
                field("Created At"; Rec."Created At")
                {
                }
            }
        }
    }
}
