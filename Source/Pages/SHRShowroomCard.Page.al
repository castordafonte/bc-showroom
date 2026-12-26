page 88901 "SHR Showroom Card"
{
    Caption = 'Showroom Demo', Comment = 'ESP="Demo Showroom"';
    PageType = Card;
    AboutTitle = 'About demo details', Comment = 'ESP="Acerca de los detalles de la demo"';
    AboutText = 'Choose the extension, describe the use case and review the tables and fields below. Then generate the data or export the template for your AI assistant.', Comment = 'ESP="Elija la extensión, describa el caso de uso y revise abajo las tablas y los campos. Después genere los datos o exporte la plantilla para su asistente de IA."';
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "SHR Showroom";

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General', Comment = 'ESP="General"';

                field("App Name"; Rec."App Name")
                {
                    AboutTitle = 'The extension', Comment = 'ESP="La extensión"';
                    AboutText = 'Showroom reads the tables and fields of this extension at runtime, so it does not need a dependency on it.', Comment = 'ESP="Showroom lee las tablas y campos de esta extensión en tiempo de ejecución, así que no necesita depender de ella."';

                    trigger OnAssistEdit()
                    begin
                        SelectExtension();
                    end;
                }
                field("Code"; Rec.Code)
                {
                }
                field(Description; Rec.Description)
                {
                }
                field("Use Case"; Rec."Use Case")
                {
                    AboutTitle = 'Describe the scenario', Comment = 'ESP="Describa el escenario"';
                    AboutText = 'Your AI assistant uses this text to write the data a real customer of the extension would have, for example a car rental company with three branches.', Comment = 'ESP="Su asistente de IA usa este texto para escribir los datos que tendría un cliente real de la extensión, por ejemplo una empresa de alquiler de coches con tres sucursales."';
                    MultiLine = true;
                }
                field("Validate Fields"; Rec."Validate Fields")
                {
                }
                field("Fill Missing Relations"; Rec."Fill Missing Relations")
                {
                }
            }
            group(Ranges)
            {
                Caption = 'Dates and Amounts', Comment = 'ESP="Fechas e importes"';
                AboutTitle = 'Dates and amounts', Comment = 'ESP="Fechas e importes"';
                AboutText = 'Every generated date falls between the starting and the ending date, and every decimal between the minimum and the maximum amount.', Comment = 'ESP="Todas las fechas generadas caen entre la fecha inicial y la final, y todos los decimales entre el importe mínimo y el máximo."';

                field("Starting Date"; Rec."Starting Date")
                {
                }
                field("Ending Date"; Rec."Ending Date")
                {
                }
                field("Min. Amount"; Rec."Min. Amount")
                {
                }
                field("Max. Amount"; Rec."Max. Amount")
                {
                }
            }
            part(Tables; "SHR Showroom Table Subpage")
            {
                Caption = 'Tables', Comment = 'ESP="Tablas"';
                SubPageLink = "Showroom Code"=field(Code);
                AboutTitle = 'Tables to fill', Comment = 'ESP="Tablas a rellenar"';
                AboutText = 'Set how many records you want per table. Showroom calculates the order so that every table is filled after the tables it refers to, and creates a single record in setup tables.', Comment = 'ESP="Indique cuántos registros quiere por tabla. Showroom calcula el orden para que cada tabla se rellene después de las tablas a las que hace referencia, y crea un único registro en las tablas de configuración."';
                UpdatePropagation = Both;
            }
            part(Fields; "SHR Showroom Field Subpage")
            {
                AboutTitle = 'How each field is filled', Comment = 'ESP="Cómo se rellena cada campo"';
                AboutText = 'Auto builds the value from the field. Use Fixed Value, Value List or a Relation Filter when a field needs specific values, and Skip for the fields the extension fills itself.', Comment = 'ESP="Automática construye el valor a partir del campo. Use Valor fijo, Lista de valores o un Filtro de relación cuando un campo necesite valores concretos, y Omitir para los campos que rellena la propia extensión."';
                Provider = Tables;
                SubPageLink = "Showroom Code"=field("Showroom Code"), "Line No."=field("Line No.");
                UpdatePropagation = Both;
            }
            group(LastRun)
            {
                Caption = 'Last Run', Comment = 'ESP="Última ejecución"';

                field("Records Requested"; Rec."Records Requested")
                {
                }
                field("Records Inserted"; Rec."Records Inserted")
                {
                }
                field("Log Entries"; Rec."Log Entries")
                {
                    trigger OnDrillDown()
                    begin
                        Rec.OpenLog();
                    end;
                }
                field("Generated Records"; Rec."Generated Records")
                {
                }
                field("Last Generated At"; Rec."Last Generated At")
                {
                }
                field("Last Generated By"; Rec."Last Generated By")
                {
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            group(Showroom)
            {
                Caption = 'Showroom', Comment = 'ESP="Showroom"';

                action(GenerateData)
                {
                    Caption = 'Generate Basic Data (No AI)', Comment = 'ESP="Generar datos básicos (sin IA)"';
                    ToolTip = 'Insert the requested records in every table of this demo with values built from the type, length and relation of each field. It does not know the business rules of the extension, so it suits simple tables; use Generate with AI for valid data.', Comment = 'ESP="Inserta los registros solicitados en todas las tablas de esta demo con valores construidos a partir del tipo, la longitud y la relación de cada campo. No conoce las reglas de negocio de la extensión, así que sirve para tablas sencillas; use Generar con IA para obtener datos válidos."';
                    Image = CreateDocument;

                    trigger OnAction()
                    begin
                        Rec.GenerateData(false);
                        CurrPage.Update(false);
                    end;
                }
                action(GenerateSetupData)
                {
                    AboutTitle = 'Only the setup', Comment = 'ESP="Solo la configuración"';
                    AboutText = 'Fills only the tables with the Setup data level, to leave the extension configured without demo records.', Comment = 'ESP="Rellena solo las tablas con el nivel de datos Configuración, para dejar la extensión configurada sin registros de demostración."';
                    Caption = 'Generate Setup Data', Comment = 'ESP="Generar datos de configuración"';
                    ToolTip = 'Create or complete only the records of the tables with the Setup data level of this showroom, without master data or transactions.', Comment = 'ESP="Crea o completa solo los registros de las tablas con el nivel de datos Configuración de este showroom, sin datos maestros ni transacciones."';
                    Image = Setup;

                    trigger OnAction()
                    begin
                        Rec.GenerateData(true);
                        CurrPage.Update(false);
                    end;
                }
                action(EditWithWizard)
                {
                    Caption = 'Edit Step by Step', Comment = 'ESP="Editar paso a paso"';
                    ToolTip = 'Change this showroom step by step.', Comment = 'ESP="Modifica este showroom paso a paso."';
                    Image = Edit;

                    trigger OnAction()
                    begin
                        Rec.EditWithWizard();
                        CurrPage.Update(false);
                    end;
                }
                action(AddExtensionTables)
                {
                    Caption = 'Add Extension Tables', Comment = 'ESP="Añadir tablas de la extensión"';
                    ToolTip = 'Add one line per table of the chosen extension. Tables already in the demo are kept, and buffer tables such as Buffer or Staging tables are left out.', Comment = 'ESP="Añade una línea por tabla de la extensión elegida. Las tablas que ya están en la demo se conservan, y se dejan fuera las tablas de buffer, como las de Buffer o Staging."';
                    Image = AddAction;

                    trigger OnAction()
                    var
                        ShowroomMgt: Codeunit "SHR Showroom Mgt.";
                    begin
                        Rec.TestField("App ID");
                        Message(TablesAddedMsg, ShowroomMgt.AddExtensionTables(Rec));
                        CurrPage.Update(false);
                    end;
                }
            }
            group(AI)
            {
                Caption = 'AI and Files', Comment = 'ESP="IA y ficheros"';

                action(GenerateWithAI)
                {
                    Caption = 'Generate with AI', Comment = 'ESP="Generar con IA"';
                    ToolTip = 'Get the JSON template of this showroom and the instructions for your AI coding assistant to fill it in with data that fits your extension.', Comment = 'ESP="Obtiene la plantilla JSON de este showroom y las instrucciones para que su asistente de programación con IA la rellene con datos ajustados a su extensión."';
                    Image = Export;

                    trigger OnAction()
                    var
                        ShowroomTemplate: Page "SHR Showroom Template";
                    begin
                        ShowroomTemplate.SetShowroom(Rec.Code);
                        ShowroomTemplate.Run();
                    end;
                }
                action(ExportTemplate)
                {
                    Caption = 'Export Template', Comment = 'ESP="Exportar plantilla"';
                    ToolTip = 'Download showroom-data.json with the tables, fields and record counts of this showroom and empty records to fill in.', Comment = 'ESP="Descarga showroom-data.json con las tablas, campos y número de registros de este showroom y los registros vacíos para rellenar."';
                    Image = Export;

                    trigger OnAction()
                    var
                        ShowroomExchange: Codeunit "SHR Showroom Exchange";
                    begin
                        ShowroomExchange.ExportTemplate(Rec);
                    end;
                }
            }
            group(Results)
            {
                Caption = 'Results', Comment = 'ESP="Resultados"';

                action(GenerationLog)
                {
                    Caption = 'Generation Log', Comment = 'ESP="Registro de generación"';
                    ToolTip = 'See the fields that the last generation or import could not fill, and why.', Comment = 'ESP="Muestra los campos que la última generación o importación no pudo rellenar, y el motivo."';
                    Image = ErrorLog;

                    trigger OnAction()
                    begin
                        Rec.OpenLog();
                    end;
                }
                action(DeleteGeneratedData)
                {
                    AboutTitle = 'Start from scratch', Comment = 'ESP="Empezar de cero"';
                    AboutText = 'Deletes every record this showroom created, newest first. Records that existed before are never deleted.', Comment = 'ESP="Elimina todos los registros que creó este showroom, del más reciente al más antiguo. Los registros que ya existían nunca se eliminan."';
                    Caption = 'Delete Generated Data', Comment = 'ESP="Eliminar datos generados"';
                    ToolTip = 'Delete the records that this showroom created in the company, newest first.', Comment = 'ESP="Elimina los registros que este showroom creó en la empresa, del más reciente al más antiguo."';
                    Image = Delete;

                    trigger OnAction()
                    begin
                        Rec.DeleteGeneratedData();
                        CurrPage.Update(false);
                    end;
                }
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process', Comment = 'ESP="Inicio"';

                actionref(GenerateWithAI_Home; GenerateWithAI)
                {
                }
                actionref(EditWithWizard_Promoted; EditWithWizard)
                {
                }
                actionref(AddExtensionTables_Promoted; AddExtensionTables)
                {
                }
                actionref(GenerateData_Promoted; GenerateData)
                {
                }
                actionref(GenerateSetupData_Promoted; GenerateSetupData)
                {
                }
            }
            group(Category_AI)
            {
                Caption = 'AI and Files', Comment = 'ESP="IA y ficheros"';

                actionref(GenerateWithAI_Promoted; GenerateWithAI)
                {
                }
                actionref(ExportTemplate_Promoted; ExportTemplate)
                {
                }
            }
            group(Category_Results)
            {
                Caption = 'Results', Comment = 'ESP="Resultados"';

                actionref(GenerationLog_Promoted; GenerationLog)
                {
                }
                actionref(DeleteGeneratedData_Promoted; DeleteGeneratedData)
                {
                }
            }
        }
    }
    var
        TablesAddedMsg: Label '%1 tables have been added.', Comment = 'ESP="Se han añadido %1 tablas.", %1 = Number of tables';

    local procedure SelectExtension()
    var
        ShowroomMgt: Codeunit "SHR Showroom Mgt.";
        AppId: Guid;
        AppName: Text[250];
    begin
        if not ShowroomMgt.SelectExtension(AppId, AppName) then
            exit;
        // On a new showroom the code is proposed from the extension; an existing code is never renamed.
        Rec.SetExtension(AppId, AppName, Rec.Code = '');
        CurrPage.Update(true);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        // Shown before the record is inserted, so the user sees the proposed range.
        Rec.SetDefaultDates();
    end;
}
