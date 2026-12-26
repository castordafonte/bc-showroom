enum 88900 "SHR Generation Rule"
{
    Extensible = false;
    Caption = 'Generation Rule', Comment = 'ESP="Regla de generación"';

    value(0; Auto)
    {
    Caption = 'Auto', Comment = 'ESP="Automática"';
    }
    value(1; "Fixed Value")
    {
    Caption = 'Fixed Value', Comment = 'ESP="Valor fijo"';
    }
    value(2; Skip)
    {
    Caption = 'Skip', Comment = 'ESP="Omitir"';
    }
    value(3; "Value List")
    {
    Caption = 'Value List', Comment = 'ESP="Lista de valores"';
    }
}
