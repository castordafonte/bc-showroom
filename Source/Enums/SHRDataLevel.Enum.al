enum 88901 "SHR Data Level"
{
    Extensible = false;
    Caption = 'Data Level', Comment = 'ESP="Nivel de datos"';

    value(0; Setup)
    {
    Caption = 'Setup', Comment = 'ESP="Configuración"';
    }
    value(1; Master)
    {
    Caption = 'Master Data', Comment = 'ESP="Datos maestros"';
    }
    value(2; Transactional)
    {
    Caption = 'Transactional', Comment = 'ESP="Transacciones"';
    }
}
