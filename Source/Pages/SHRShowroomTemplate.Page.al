page 88911 "SHR Showroom Template"
{
    Caption = 'Generate Demo Data with AI', Comment = 'ESP="Generar datos de prueba con IA"';
    AboutTitle = 'About generating data with AI', Comment = 'ESP="Acerca de generar datos con IA"';
    AboutText = 'Download the template and the instructions, ask your AI coding assistant to follow them in the AL project of the extension, and import the completed file here. Business Central sends nothing to any AI service.', Comment = 'ESP="Descargue la plantilla y las instrucciones, pida a su asistente de programación con IA que las siga en el proyecto AL de la extensión e importe aquí el fichero completado. Business Central no envía nada a ningún servicio de IA."';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(BeforeYouStart)
            {
                Caption = 'Before You Start', Comment = 'ESP="Antes de empezar"';

                group(Privacy)
                {
                    Caption = 'Your Data Stays in Business Central', Comment = 'ESP="Sus datos no salen de Business Central"';
                    InstructionalText = 'Showroom does not send anything outside Business Central and does not connect to any AI service. The template only contains metadata (names, types and lengths of tables and fields) and the texts you wrote in the showroom, never business records. Both files are downloaded to your device only, and you decide whether to share them with an AI coding assistant.', Comment = 'ESP="Showroom no envía nada fuera de Business Central ni se conecta a ningún servicio de IA. La plantilla solo contiene metadatos (nombres, tipos y longitudes de tablas y campos) y los textos que usted escribió en el showroom, nunca registros de negocio. Los dos ficheros se descargan únicamente en su equipo, y usted decide si los comparte con un asistente de programación con IA."';
                }
                group(Costs)
                {
                    Caption = 'AI Costs and Results', Comment = 'ESP="Costes y resultados de la IA"';
                    InstructionalText = 'Showroom does not include, sell or pay for any AI service. Using these instructions with an AI coding assistant may consume tokens, requests or credits of your own subscription. Those costs, the terms of the assistant and the data it produces are your responsibility, and Showroom is not liable for them. Import the data only in sandbox or test companies.', Comment = 'ESP="Showroom no incluye, vende ni paga ningún servicio de IA. Usar estas instrucciones con un asistente de programación con IA puede consumir tokens, peticiones o créditos de su propia suscripción. Esos costes, las condiciones del asistente y los datos que genere son responsabilidad suya, y Showroom no se hace responsable de ellos. Importe los datos solo en empresas de pruebas o sandbox."';
                }
            }
            group(Steps)
            {
                Caption = 'Steps', Comment = 'ESP="Pasos"';

                group(Step1)
                {
                    Caption = '1. Choose the Showroom', Comment = 'ESP="1. Elija el showroom"';
                    InstructionalText = 'The showroom defines the tables, how many records you want in each one and the use case the data must fit. Create one with the Showroom wizard if you have none yet.', Comment = 'ESP="El showroom define las tablas, cuántos registros quiere en cada una y el caso de uso al que deben ajustarse los datos. Cree uno con el asistente de Showroom si aún no tiene ninguno."';

                    field(ShowroomField; ShowroomCode)
                    {
                        Caption = 'Demo', Comment = 'ESP="Demo"';
                        ToolTip = 'Specifies the showroom whose template is downloaded. Choose the field to select it.', Comment = 'ESP="Especifica el showroom cuya plantilla se descarga. Pulse el campo para seleccionarlo."';
                        TableRelation = "SHR Showroom";
                    }
                }
                group(Step2)
                {
                    Caption = '2. Download Both Files', Comment = 'ESP="2. Descargue los dos ficheros"';
                    InstructionalText = 'Save both files in the root folder of the AL project of the extension.', Comment = 'ESP="Guarde los dos ficheros en la carpeta raíz del proyecto AL de la extensión."';

                    field(TemplateLink; TemplateFileTxt)
                    {
                        Caption = 'Template', Comment = 'ESP="Plantilla"';
                        ToolTip = 'Specifies the template with the tables, fields and record counts to fill in. Choose it to download it.', Comment = 'ESP="Especifica la plantilla con las tablas, campos y número de registros que hay que rellenar. Púlsela para descargarla."';
                        Editable = false;

                        trigger OnDrillDown()
                        begin
                            ExportTemplate();
                        end;
                    }
                    field(PromptLink; PromptFileTxt)
                    {
                        Caption = 'AI Instructions', Comment = 'ESP="Instrucciones IA"';
                        ToolTip = 'Specifies the instructions for your AI coding assistant. Choose them to download them.', Comment = 'ESP="Especifica las instrucciones para su asistente de programación con IA. Púlselas para descargarlas."';
                        Editable = false;

                        trigger OnDrillDown()
                        begin
                            ShowroomExchange.ExportPrompt();
                        end;
                    }
                }
                group(Step3)
                {
                    Caption = '3. Ask Your AI Assistant', Comment = 'ESP="3. Pídaselo a su asistente de IA"';
                    InstructionalText = 'Open your AI coding assistant (GitHub Copilot, Claude Code or similar) in that project and ask it to follow the instructions in showroom-prompt.md. It reads the source code to understand the use case and fills in the records with data that fits it. You can read the instructions at the bottom of this page.', Comment = 'ESP="Abra su asistente de programación con IA (GitHub Copilot, Claude Code o similar) en ese proyecto y pídale que siga las instrucciones de showroom-prompt.md. Leerá el código fuente para entender el caso de uso y rellenará los registros con datos ajustados a él. Puede leer las instrucciones al final de esta página."';
                }
                group(Step4)
                {
                    Caption = '4. Import the Data', Comment = 'ESP="4. Importe los datos"';
                    InstructionalText = 'Import the completed showroom-data.json in a sandbox or test company. Records whose key already exists are skipped, and values that do not exist in a related table are replaced by existing records when the showroom allows it.', Comment = 'ESP="Importe el showroom-data.json completado en una empresa de pruebas o sandbox. Los registros cuya clave ya existe se omiten, y los valores que no existen en una tabla relacionada se sustituyen por registros existentes cuando el showroom lo permite."';

                    field(ImportLink; ImportLinkTxt)
                    {
                        Caption = 'Completed Template', Comment = 'ESP="Plantilla completada"';
                        ToolTip = 'Specifies the action that imports the completed template. Choose it to select the file.', Comment = 'ESP="Especifica la acción que importa la plantilla completada. Púlsela para seleccionar el fichero."';
                        Editable = false;

                        trigger OnDrillDown()
                        begin
                            ImportData();
                        end;
                    }
                }
            }
            group(InstructionsHeader)
            {
                Caption = 'AI Instructions (showroom-prompt.md)', Comment = 'ESP="Instrucciones IA (showroom-prompt.md)"';

                field(InstructionsField; InstructionsHtml)
                {
                    ShowCaption = false;
                    MultiLine = true;
                    Editable = false;
                    ExtendedDatatype = RichContent;
                    ToolTip = 'Specifies the instructions that your AI coding assistant follows to fill in the template.', Comment = 'ESP="Especifica las instrucciones que sigue su asistente de programación con IA para rellenar la plantilla."';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ExportTemplateAction)
            {
                Caption = 'Export Template', Comment = 'ESP="Exportar plantilla"';
                ToolTip = 'Download showroom-data.json, the tables, fields and record counts of the showroom with empty records for your AI coding assistant to fill in.', Comment = 'ESP="Descarga showroom-data.json, las tablas, campos y número de registros del showroom con los registros vacíos para que los rellene su asistente de programación con IA."';
                Image = Export;

                trigger OnAction()
                begin
                    ExportTemplate();
                end;
            }
            action(ExportPromptAction)
            {
                Caption = 'Export AI Instructions', Comment = 'ESP="Exportar instrucciones IA"';
                ToolTip = 'Download showroom-prompt.md with the instructions shown on this page.', Comment = 'ESP="Descarga showroom-prompt.md con las instrucciones que se muestran en esta página."';
                Image = Export;

                trigger OnAction()
                begin
                    ShowroomExchange.ExportPrompt();
                end;
            }
            action(ImportDataAction)
            {
                Caption = 'Import Data', Comment = 'ESP="Importar datos"';
                ToolTip = 'Import the completed showroom-data.json and insert its records.', Comment = 'ESP="Importa el showroom-data.json completado e inserta sus registros."';
                Image = Import;

                trigger OnAction()
                begin
                    ImportData();
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process', Comment = 'ESP="Procesar"';

                actionref(ExportTemplate_Promoted; ExportTemplateAction)
                {
                }
                actionref(ExportPrompt_Promoted; ExportPromptAction)
                {
                }
                actionref(ImportData_Promoted; ImportDataAction)
                {
                }
            }
        }
    }
    var
        ShowroomExchange: Codeunit "SHR Showroom Exchange";
        ShowroomCode: Code[20];
        InstructionsHtml: Text;
        TemplateFileTxt: Label 'showroom-data.json', Locked = true;
        PromptFileTxt: Label 'showroom-prompt.md', Locked = true;
        ImportLinkTxt: Label 'Import...', Comment = 'ESP="Importar..."';
        NoShowroomErr: Label 'Choose a showroom first.', Comment = 'ESP="Elija primero un showroom."';

    trigger OnOpenPage()
    var
        TypeHelper: Codeunit "Type Helper";
    begin
        // The rich content field renders HTML, so escape the text and turn line breaks into <br>.
        InstructionsHtml := ShowroomExchange.GetTemplatePrompt();
        InstructionsHtml := InstructionsHtml.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;');
        InstructionsHtml := InstructionsHtml.Replace(TypeHelper.CRLFSeparator(), '<br>');
    end;

    /// <summary>
    /// Preselects the showroom whose template is downloaded.
    /// </summary>
    procedure SetShowroom(NewShowroomCode: Code[20])
    begin
        ShowroomCode := NewShowroomCode;
    end;

    local procedure ExportTemplate()
    var
        Showroom: Record "SHR Showroom";
    begin
        if ShowroomCode = '' then
            Error(NoShowroomErr);
        Showroom.Get(ShowroomCode);
        ShowroomExchange.ExportTemplate(Showroom);
    end;

    local procedure ImportData()
    var
        Showroom: Record "SHR Showroom";
        ImportedCode: Code[20];
        Inserted: Integer;
        Failed: Integer;
    begin
        ImportedCode := ShowroomExchange.ImportData(Inserted, Failed);
        if ImportedCode <> '' then begin
            Showroom.Get(ImportedCode);
            Showroom.ShowResult(Inserted, Failed);
        end;
    end;
}
