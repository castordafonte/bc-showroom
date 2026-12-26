pageextension 88900 "SHR Business Manager RC" extends "Business Manager Role Center"
{
    actions
    {
        addlast(Embedding)
        {
            action(SHRShowrooms)
            {
                ApplicationArea = All;
                Caption = 'Showroom', Comment = 'ESP="Showroom"';
                ToolTip = 'Open the Showroom demos: demo data for any extension, generated in Business Central or with AI.', Comment = 'ESP="Abre las demos Showroom: datos de prueba para cualquier extensión, generados en Business Central o con IA."';
                RunObject = page "SHR Showroom List";
            }
        }
        addlast(Sections)
        {
            group(SHRShowroom)
            {
                Caption = 'Showroom', Comment = 'ESP="Showroom"';
                ToolTip = 'Generate demo data for any extension.', Comment = 'ESP="Genere datos de prueba para cualquier extensión."';

                action(SHRShowroomList)
                {
                    ApplicationArea = All;
                    Caption = 'Showroom Demos', Comment = 'ESP="Demos Showroom"';
                    ToolTip = 'Open the list of Showroom demos to generate, import or delete demo data.', Comment = 'ESP="Abre la lista de demos Showroom para generar, importar o eliminar datos de prueba."';
                    RunObject = page "SHR Showroom List";
                }
                action(SHRCreateShowroom)
                {
                    ApplicationArea = All;
                    Caption = 'Create a Showroom Demo', Comment = 'ESP="Crear una demo Showroom"';
                    ToolTip = 'Create a Showroom demo step by step for the extension you choose.', Comment = 'ESP="Cree una demo Showroom paso a paso para la extensión que elija."';
                    RunObject = page "SHR Showroom Setup Wizard";
                }
            }
        }
    }
}
