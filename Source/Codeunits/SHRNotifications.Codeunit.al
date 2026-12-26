codeunit 88904 "SHR Notifications"
{
    var
        NoShowroomsIdTxt: Label '95f1e269-9948-453c-ada0-f165f8540659', Locked = true;
        FieldsNotFilledIdTxt: Label '70e37595-b2af-4966-a8a6-7f287e013b0e', Locked = true;
        ShowroomCodeDataTxt: Label 'ShowroomCode', Locked = true;
        NoShowroomsMsg: Label 'You do not have any Showroom demo yet. Create one to fill the tables of an extension with demo data.', Comment = 'ESP="Aún no tiene ninguna demo Showroom. Cree una para rellenar las tablas de una extensión con datos de prueba."';
        NoShowroomsNameTxt: Label 'Showroom: no demo created yet', Comment = 'ESP="Showroom: aún no hay ninguna demo"', MaxLength = 128;
        NoShowroomsDescriptionTxt: Label 'Suggests creating a demo with the wizard when the Showroom Demos page is empty.', Comment = 'ESP="Sugiere crear una demo con el asistente cuando la página Demos Showroom está vacía."';
        CreateWithWizardTxt: Label 'Create with the wizard', Comment = 'ESP="Crear con el asistente"';
        OneShowroomNotFilledMsg: Label 'The last generation or import of the showroom %1 could not fill %2 fields.', Comment = 'ESP="La última generación o importación del showroom %1 no pudo rellenar %2 campos.", %1 = Showroom code, %2 = Number of fields';
        ShowroomsNotFilledMsg: Label '%1 showrooms have fields that their last generation or import could not fill.', Comment = 'ESP="%1 showrooms tienen campos que su última generación o importación no pudo rellenar.", %1 = Number of showrooms';
        FieldsNotFilledNameTxt: Label 'Showroom: fields not filled', Comment = 'ESP="Showroom: campos no rellenados"', MaxLength = 128;
        FieldsNotFilledDescriptionTxt: Label 'Warns on the Showrooms page when a generation or an import left fields blank, and opens the generation log.', Comment = 'ESP="Avisa en la página Showrooms cuando una generación o una importación dejó campos en blanco, y abre el registro de generación."';
        OpenLogTxt: Label 'See generation log', Comment = 'ESP="Ver registro de generación"';
        DontShowAgainTxt: Label 'Don''t show again', Comment = 'ESP="No volver a mostrar"';

    /// <summary>
    /// Shows the notifications of the Showrooms page: an invitation to create the first showroom, and a warning when the last
    /// generation or import of some showrooms left fields blank. Each one can be turned off in My Notifications.
    /// </summary>
    procedure ShowListNotifications()
    begin
        ShowNoShowroomsNotification();
        ShowFieldsNotFilledNotification();
    end;

    local procedure ShowNoShowroomsNotification()
    var
        Showroom: Record "SHR Showroom";
        MyNotifications: Record "My Notifications";
        NoShowroomsNotification: Notification;
    begin
        if not Showroom.IsEmpty() then
            exit;
        if not MyNotifications.IsEnabled(GetNoShowroomsId()) then
            exit;
        NoShowroomsNotification.Id := GetNoShowroomsId();
        NoShowroomsNotification.Message := NoShowroomsMsg;
        NoShowroomsNotification.Scope := NotificationScope::LocalScope;
        NoShowroomsNotification.AddAction(CreateWithWizardTxt, Codeunit::"SHR Notifications", 'CreateWithWizard');
        NoShowroomsNotification.AddAction(DontShowAgainTxt, Codeunit::"SHR Notifications", 'DisableNoShowrooms');
        NoShowroomsNotification.Send();
    end;

    local procedure ShowFieldsNotFilledNotification()
    var
        Showroom: Record "SHR Showroom";
        MyNotifications: Record "My Notifications";
        FieldsNotification: Notification;
    begin
        if not MyNotifications.IsEnabled(GetFieldsNotFilledId()) then
            exit;
        Showroom.SetFilter("Log Entries", '>0');
        if Showroom.IsEmpty() then
            exit;
        FieldsNotification.Id := GetFieldsNotFilledId();
        if Showroom.Count() = 1 then begin
            Showroom.FindFirst();
            Showroom.CalcFields("Log Entries");
            FieldsNotification.Message := StrSubstNo(OneShowroomNotFilledMsg, Showroom.Code, Showroom."Log Entries");
            FieldsNotification.SetData(ShowroomCodeDataTxt, Showroom.Code);
        end else
            FieldsNotification.Message := StrSubstNo(ShowroomsNotFilledMsg, Showroom.Count());
        FieldsNotification.Scope := NotificationScope::LocalScope;
        FieldsNotification.AddAction(OpenLogTxt, Codeunit::"SHR Notifications", 'OpenGenerationLog');
        FieldsNotification.AddAction(DontShowAgainTxt, Codeunit::"SHR Notifications", 'DisableFieldsNotFilled');
        FieldsNotification.Send();
    end;

    /// <summary>
    /// Action of the notification: opens the step-by-step wizard to create a showroom.
    /// </summary>
    procedure CreateWithWizard(SentNotification: Notification)
    begin
        Page.Run(Page::"SHR Showroom Setup Wizard");
    end;

    /// <summary>
    /// Action of the notification: opens the generation log, filtered on the showroom when only one has fields not filled.
    /// </summary>
    procedure OpenGenerationLog(SentNotification: Notification)
    var
        GenerationLog: Record "SHR Generation Log";
    begin
        if SentNotification.HasData(ShowroomCodeDataTxt) then
            GenerationLog.SetRange("Showroom Code", SentNotification.GetData(ShowroomCodeDataTxt));
        Page.Run(Page::"SHR Generation Log", GenerationLog);
    end;

    procedure DisableNoShowrooms(SentNotification: Notification)
    begin
        Disable(GetNoShowroomsId(), NoShowroomsNameTxt, NoShowroomsDescriptionTxt);
    end;

    procedure DisableFieldsNotFilled(SentNotification: Notification)
    begin
        Disable(GetFieldsNotFilledId(), FieldsNotFilledNameTxt, FieldsNotFilledDescriptionTxt);
    end;

    local procedure Disable(NotificationId: Guid; Name: Text[128]; Description: Text)
    var
        MyNotifications: Record "My Notifications";
    begin
        if not MyNotifications.Disable(NotificationId) then
            MyNotifications.InsertDefault(NotificationId, Name, Description, false);
    end;

    local procedure GetNoShowroomsId() NotificationId: Guid
    begin
        Evaluate(NotificationId, NoShowroomsIdTxt);
    end;

    local procedure GetFieldsNotFilledId() NotificationId: Guid
    begin
        Evaluate(NotificationId, FieldsNotFilledIdTxt);
    end;

    [EventSubscriber(ObjectType::Page, Page::"My Notifications", 'OnInitializingNotificationWithDefaultState', '', false, false)]
    local procedure OnInitializingNotificationWithDefaultState()
    var
        MyNotifications: Record "My Notifications";
    begin
        // Listed in My Notifications, where users turn them on or off.
        MyNotifications.InsertDefault(GetNoShowroomsId(), NoShowroomsNameTxt, NoShowroomsDescriptionTxt, true);
        MyNotifications.InsertDefault(GetFieldsNotFilledId(), FieldsNotFilledNameTxt, FieldsNotFilledDescriptionTxt, true);
    end;
}
