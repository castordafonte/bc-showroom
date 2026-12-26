page 88903 "SHR Showroom Field Subpage"
{
    Caption = 'Fields of the Selected Table', Comment = 'ESP="Campos de la tabla seleccionada"';
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "SHR Showroom Field";
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Fields)
            {
                field("Field No."; Rec."Field No.")
                {
                }
                field("Field Caption"; Rec."Field Caption")
                {
                }
                field("Field Type"; Rec."Field Type")
                {
                }
                field(Length; Rec.Length)
                {
                }
                field("In Primary Key"; Rec."In Primary Key")
                {
                }
                field("Related Table Name"; Rec."Related Table Name")
                {
                }
                field(Rule; Rec.Rule)
                {
                    AboutTitle = 'The rule of the field', Comment = 'ESP="La regla del campo"';
                    AboutText = 'Decides how the value is written: built automatically, always the same, picked from a list, or not written at all.', Comment = 'ESP="Decide cómo se escribe el valor: construido automáticamente, siempre el mismo, elegido de una lista o sin escribir."';
                }
                field("Fixed Value"; Rec."Fixed Value")
                {
                }
                field("Relation Filter"; Rec."Relation Filter")
                {
                    Editable = HasRelation;
                }
                field(Hint; Rec.Hint)
                {
                }
            }
        }
    }
    var
        HasRelation: Boolean;

    trigger OnAfterGetRecord()
    begin
        HasRelation := Rec."Related Table ID" <> 0;
    end;
}
