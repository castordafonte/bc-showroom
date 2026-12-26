codeunit 88903 "SHR Guided Experience"
{
    var
        ShowroomsTitleTxt: Label 'Generate demo data with Showroom', Comment = 'ESP="Generar datos de prueba con Showroom"';
        ShowroomsShortTitleTxt: Label 'Showroom demo data', Comment = 'ESP="Datos de prueba Showroom"', MaxLength = 50;
        ShowroomsDescriptionTxt: Label 'Fill the tables of any extension with demo data: generate them in Business Central or import the data your AI coding assistant created.', Comment = 'ESP="Rellene las tablas de cualquier extensión con datos de prueba: genérelos en Business Central o importe los datos creados por su asistente de programación con IA."', MaxLength = 1024;
        CreateShowroomTitleTxt: Label 'Create a Showroom demo', Comment = 'ESP="Crear una demo Showroom"';
        CreateShowroomShortTitleTxt: Label 'Create Showroom demo', Comment = 'ESP="Crear demo Showroom"', MaxLength = 50;
        CreateShowroomDescriptionTxt: Label 'Choose an extension, the tables to fill and how many records you want in each one.', Comment = 'ESP="Elija una extensión, las tablas a rellenar y cuántos registros quiere en cada una."', MaxLength = 1024;
        HelpUrlTxt: Label 'https://github.com/castordafonte/bc-showroom', Locked = true, MaxLength = 250;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Guided Experience", 'OnRegisterAssistedSetup', '', false, false)]
    local procedure OnRegisterAssistedSetup()
    var
        GuidedExperience: Codeunit "Guided Experience";
    begin
        GuidedExperience.InsertAssistedSetup(ShowroomsTitleTxt, ShowroomsShortTitleTxt, ShowroomsDescriptionTxt, 5, ObjectType::Page, Page::"SHR Showroom List", Enum::"Assisted Setup Group"::"SHR Showroom", '', Enum::"Video Category"::Uncategorized, HelpUrlTxt);
        GuidedExperience.InsertAssistedSetup(CreateShowroomTitleTxt, CreateShowroomShortTitleTxt, CreateShowroomDescriptionTxt, 10, ObjectType::Page, Page::"SHR Showroom Setup Wizard", Enum::"Assisted Setup Group"::"SHR Showroom", '', Enum::"Video Category"::Uncategorized, HelpUrlTxt);
    end;

    procedure CompleteSetupWizard()
    var
        GuidedExperience: Codeunit "Guided Experience";
    begin
        GuidedExperience.CompleteAssistedSetup(ObjectType::Page, Page::"SHR Showroom Setup Wizard");
    end;
}
