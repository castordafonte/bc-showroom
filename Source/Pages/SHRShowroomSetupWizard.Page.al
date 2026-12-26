page 88910 "SHR Showroom Setup Wizard"
{
    Caption = 'Create a Showroom Demo', Comment = 'ESP="Crear una demo Showroom"';
    PageType = NavigatePage;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "SHR Showroom";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            group(StandardBanner)
            {
                ShowCaption = false;
                Editable = false;
                Visible = TopBannerVisible and not FinishStepVisible;

                field(MediaResourcesStandard; MediaResourcesStandard."Media Reference")
                {
                    ShowCaption = false;
                    ToolTip = 'Specifies the wizard banner.', Comment = 'ESP="Especifica el banner del asistente."';
                }
            }
            group(FinishedBanner)
            {
                ShowCaption = false;
                Editable = false;
                Visible = TopBannerVisible and FinishStepVisible;

                field(MediaResourcesDone; MediaResourcesDone."Media Reference")
                {
                    ShowCaption = false;
                    ToolTip = 'Specifies the wizard banner.', Comment = 'ESP="Especifica el banner del asistente."';
                }
            }
            group(FinishStep)
            {
                ShowCaption = false;
                Visible = FinishStepVisible;

                group(ThatsIt)
                {
                    Caption = 'That''s it!', Comment = 'ESP="¡Eso es todo!"';
                    InstructionalText = 'Choose how you want to get the data. The recommended way is your AI coding assistant: it reads the source code of the extension and writes data that meets its business rules, which you import afterwards. The basic data without AI only suits simple tables.', Comment = 'ESP="Elija cómo quiere obtener los datos. La forma recomendada es su asistente de programación con IA: lee el código fuente de la extensión y escribe datos que cumplen sus reglas de negocio, que después importa. Los datos básicos sin IA solo sirven para tablas sencillas."';

                    field(DownloadTemplateField; DownloadTemplate)
                    {
                        Caption = 'Download the template and the AI instructions', Comment = 'ESP="Descargar la plantilla y las instrucciones para la IA"';
                        ToolTip = 'Specifies whether showroom-data.json and showroom-prompt.md are downloaded when you choose Finish, so that your AI coding assistant can fill in realistic data for your extension.', Comment = 'ESP="Especifica si se descargan showroom-data.json y showroom-prompt.md al pulsar Finalizar, para que su asistente de programación con IA rellene datos realistas para su extensión."';
                    }
                    field(GenerateNowField; GenerateNow)
                    {
                        Caption = 'Generate basic data now, without AI', Comment = 'ESP="Generar ahora datos básicos, sin IA"';
                        ToolTip = 'Specifies whether the records are inserted in the current company when you choose Finish, with values built from the type, length and relation of each field. It does not know the business rules of the extension, so it suits simple tables.', Comment = 'ESP="Especifica si los registros se insertan en la empresa actual al pulsar Finalizar, con valores construidos a partir del tipo, la longitud y la relación de cada campo. No conoce las reglas de negocio de la extensión, así que sirve para tablas sencillas."';
                    }
                }
            }
            group(WelcomeStep)
            {
                ShowCaption = false;
                Visible = WelcomeStepVisible;

                group(WelcomeHeader)
                {
                    Caption = 'Welcome to Showroom', Comment = 'ESP="Bienvenido a Showroom"';
                    InstructionalText = 'A showroom is a demo data set for an extension. Showroom reads the tables and fields of the extension, you choose how many records you want in each table, and the data is generated in Business Central or by your AI coding assistant. No code is needed.', Comment = 'ESP="Un showroom es un conjunto de datos de prueba para una extensión. Showroom lee las tablas y campos de la extensión, usted elige cuántos registros quiere en cada tabla, y los datos se generan en Business Central o con su asistente de programación con IA. No hace falta código."';
                }
                group(WelcomeLetsGo)
                {
                    Caption = 'Let''s go!', Comment = 'ESP="¡Vamos!"';
                    InstructionalText = 'Choose Next to choose the extension.', Comment = 'ESP="Pulse Siguiente para elegir la extensión."';
                }
            }
            group(ExtensionStep)
            {
                ShowCaption = false;
                Visible = ExtensionStepVisible;

                group(ExtensionHeader)
                {
                    Caption = 'Choose the Extension', Comment = 'ESP="Elija la extensión"';
                    InstructionalText = 'Choose the installed extension you want demo data for. Showroom reads its tables and fields, and names the showroom after it.', Comment = 'ESP="Elija la extensión instalada para la que quiere datos de prueba. Showroom lee sus tablas y campos, y nombra el showroom a partir de ella."';

                    field("App Name"; Rec."App Name")
                    {
                        trigger OnAssistEdit()
                        begin
                            SelectExtension();
                        end;
                    }
                }
            }
            group(ShowroomStep)
            {
                ShowCaption = false;
                Visible = ShowroomStepVisible;

                group(ShowroomHeader)
                {
                    Caption = 'Describe the Showroom', Comment = 'ESP="Describa el showroom"';
                    InstructionalText = 'The code and the description come from the extension; change them if you need to. Describe the business scenario the data must represent. The tables of the extension are added on the next step.', Comment = 'ESP="El código y la descripción vienen de la extensión; cámbielos si lo necesita. Describa el escenario de negocio que deben representar los datos. Las tablas de la extensión se añaden en el paso siguiente."';

                    field("Code"; Rec.Code)
                    {
                        Editable = CodeEditable;
                    }
                    field(Description; Rec.Description)
                    {
                    }
                    field("Use Case"; Rec."Use Case")
                    {
                        MultiLine = true;
                    }
                    field("Validate Fields"; Rec."Validate Fields")
                    {
                    }
                    field("Fill Missing Relations"; Rec."Fill Missing Relations")
                    {
                    }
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
            }
            group(TablesStep)
            {
                ShowCaption = false;
                Visible = TablesStepVisible;

                group(TablesHeader)
                {
                    Caption = 'Choose the Tables and the Number of Records', Comment = 'ESP="Elija las tablas y el número de registros"';
                    InstructionalText = 'Review the tables, set how many records you want in each one and describe what they represent. Buffer tables, used only to load or process data, are left out. Remove the tables you do not need and add any other table, standard or custom. Below, you can skip fields, fix values or give hints to the AI.', Comment = 'ESP="Revise las tablas, indique cuántos registros quiere en cada una y describa qué representan. Las tablas de buffer, que solo sirven para cargar o procesar datos, se dejan fuera. Elimine las tablas que no necesite y añada cualquier otra tabla, estándar o personalizada. Abajo puede omitir campos, fijar valores o dar indicaciones a la IA."';
                }
                part(Tables; "SHR Showroom Table Subpage")
                {
                    SubPageLink = "Showroom Code"=field(Code);
                    Visible = TablesStepVisible;
                }
                part(Fields; "SHR Showroom Field Subpage")
                {
                    Provider = Tables;
                    SubPageLink = "Showroom Code"=field("Showroom Code"), "Line No."=field("Line No.");
                    Visible = TablesStepVisible;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ActionBack)
            {
                Caption = 'Back', Comment = 'ESP="Atrás"';
                ToolTip = 'Go to the previous step.', Comment = 'ESP="Va al paso anterior."';
                Image = PreviousRecord;
                InFooterBar = true;
                Enabled = BackEnabled;

                trigger OnAction()
                begin
                    NextStep(true);
                end;
            }
            action(ActionNext)
            {
                Caption = 'Next', Comment = 'ESP="Siguiente"';
                ToolTip = 'Go to the next step.', Comment = 'ESP="Va al paso siguiente."';
                Image = NextRecord;
                InFooterBar = true;
                Enabled = NextEnabled;

                trigger OnAction()
                begin
                    NextStep(false);
                end;
            }
            action(ActionFinish)
            {
                Caption = 'Finish', Comment = 'ESP="Finalizar"';
                ToolTip = 'Save the showroom and close.', Comment = 'ESP="Guarda el showroom y cierra."';
                Image = Approve;
                InFooterBar = true;
                Enabled = FinishEnabled;

                trigger OnAction()
                begin
                    FinishWizard();
                end;
            }
        }
    }
    var
        MediaRepositoryDone: Record "Media Repository";
        MediaRepositoryStandard: Record "Media Repository";
        MediaResourcesDone: Record "Media Resources";
        MediaResourcesStandard: Record "Media Resources";
        Step: Option Welcome, Extension, Showroom, Tables, Finish;
        EditShowroomCode: Code[20];
        TopBannerVisible: Boolean;
        WelcomeStepVisible: Boolean;
        ExtensionStepVisible: Boolean;
        ShowroomStepVisible: Boolean;
        TablesStepVisible: Boolean;
        FinishStepVisible: Boolean;
        BackEnabled: Boolean;
        NextEnabled: Boolean;
        FinishEnabled: Boolean;
        CodeEditable: Boolean;
        ShowroomCreated: Boolean;
        Finished: Boolean;
        GenerateNow: Boolean;
        DownloadTemplate: Boolean;
        EditShowroomCaptionTxt: Label 'Edit a Showroom Demo', Comment = 'ESP="Editar una demo Showroom"';
        ShowroomExistsErr: Label 'The showroom %1 already exists. Choose another code or edit the existing showroom.', Comment = 'ESP="El showroom %1 ya existe. Elija otro código o edite el showroom existente.", %1 = Showroom code';
        NoExtensionErr: Label 'Choose the extension you want demo data for.', Comment = 'ESP="Elija la extensión para la que quiere datos de prueba."';
        NoTablesErr: Label 'Add at least one table to the showroom.', Comment = 'ESP="Añada al menos una tabla al showroom."';
        DeleteDraftQst: Label 'The showroom %1 is not finished. Do you want to delete it?', Comment = 'ESP="El showroom %1 no está terminado. ¿Desea eliminarlo?", %1 = Showroom code';

    trigger OnInit()
    begin
        LoadTopBanners();
    end;

    trigger OnOpenPage()
    var
        Showroom: Record "SHR Showroom";
    begin
        Rec.Init();
        if EditShowroomCode <> '' then begin
            Showroom.Get(EditShowroomCode);
            Rec.TransferFields(Showroom);
        end else
            Rec.SetDefaultDates();
        Rec.Insert();
        // The AI path gives valid data, so it is the proposed way to finish.
        DownloadTemplate := true;
        CodeEditable := EditShowroomCode = '';
        if not CodeEditable then
            CurrPage.Caption(EditShowroomCaptionTxt);
        Step := Step::Welcome;
        ShowStep();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean var
        Showroom: Record "SHR Showroom";
    begin
        if Finished or not ShowroomCreated then
            exit(true);
        if Confirm(DeleteDraftQst, false, Rec.Code) then
            if Showroom.Get(Rec.Code) then
                Showroom.Delete(true);
        exit(true);
    end;

    /// <summary>
    /// Opens the wizard on an existing showroom instead of creating a new one.
    /// </summary>
    procedure SetShowroom(ShowroomCode: Code[20])
    begin
        EditShowroomCode := ShowroomCode;
    end;

    local procedure SelectExtension()
    var
        ShowroomMgt: Codeunit "SHR Showroom Mgt.";
        AppId: Guid;
        AppName: Text[250];
    begin
        if not ShowroomMgt.SelectExtension(AppId, AppName) then
            exit;
        // The code can only follow the extension while the showroom is new. It is the primary key of the temporary
        // record, so the record is inserted again instead of modified.
        Rec.Delete();
        Rec.SetExtension(AppId, AppName, CodeEditable);
        Rec.Insert();
    end;

    local procedure NextStep(Backwards: Boolean)
    begin
        if Backwards then
            Step -= 1
        else begin
            ValidateStep();
            Step += 1;
        end;
        ShowStep();
    end;

    local procedure ShowStep()
    begin
        WelcomeStepVisible := Step = Step::Welcome;
        ExtensionStepVisible := Step = Step::Extension;
        ShowroomStepVisible := Step = Step::Showroom;
        TablesStepVisible := Step = Step::Tables;
        FinishStepVisible := Step = Step::Finish;
        BackEnabled := Step <> Step::Welcome;
        NextEnabled := Step <> Step::Finish;
        FinishEnabled := Step = Step::Finish;
    end;

    local procedure ValidateStep()
    begin
        case Step of
            Step::Extension:
                if IsNullGuid(Rec."App ID") then
                    Error(NoExtensionErr);
            Step::Showroom:
                SaveShowroom();
            Step::Tables:
                CheckTables();
        end;
    end;

    local procedure SaveShowroom()
    var
        Showroom: Record "SHR Showroom";
        ShowroomMgt: Codeunit "SHR Showroom Mgt.";
    begin
        Rec.TestField(Code);
        Rec.TestField(Description);
        if Showroom.Get(Rec.Code) then begin
            if CodeEditable then
                Error(ShowroomExistsErr, Rec.Code);
            Showroom.TransferFields(Rec, false);
            Showroom.Modify(true);
        end else begin
            Showroom.Init();
            Showroom.TransferFields(Rec);
            Showroom.Insert(true);
            ShowroomCreated := true;
        end;
        // The code is the link to the tables, so it cannot change once the showroom is saved.
        CodeEditable := false;
        // The first time an extension is chosen, all its tables are proposed with the default record count.
        Showroom.CalcFields("No. of Tables");
        if Showroom."No. of Tables" = 0 then
            ShowroomMgt.AddExtensionTables(Showroom);
        Commit();
        CurrPage.Update(false);
    end;

    local procedure CheckTables()
    var
        ShowroomTable: Record "SHR Showroom Table";
    begin
        ShowroomTable.SetRange("Showroom Code", Rec.Code);
        if ShowroomTable.IsEmpty() then
            Error(NoTablesErr);
    end;

    local procedure FinishWizard()
    var
        Showroom: Record "SHR Showroom";
        ShowroomExchange: Codeunit "SHR Showroom Exchange";
        GuidedExperience: Codeunit "SHR Guided Experience";
    begin
        SaveShowroom();
        GuidedExperience.CompleteSetupWizard();
        Finished := true;
        Commit();
        Showroom.Get(Rec.Code);
        if GenerateNow then
            Showroom.GenerateData(false);
        if DownloadTemplate then begin
            ShowroomExchange.ExportTemplate(Showroom);
            ShowroomExchange.ExportPrompt();
        end;
        CurrPage.Close();
    end;

    local procedure LoadTopBanners()
    begin
        if MediaRepositoryStandard.Get('AssistedSetup-NoText-400px.png', Format(CurrentClientType())) and MediaRepositoryDone.Get('AssistedSetupDone-NoText-400px.png', Format(CurrentClientType())) then
            if MediaResourcesStandard.Get(MediaRepositoryStandard."Media Resources Ref") and MediaResourcesDone.Get(MediaRepositoryDone."Media Resources Ref") then
                TopBannerVisible := MediaResourcesDone."Media Reference".HasValue();
    end;
}
