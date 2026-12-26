permissionset 88900 "SHR Showroom"
{
    Caption = 'Showroom', Comment = 'ESP="Showroom"';
    Assignable = true;
    Permissions = tabledata "SHR Showroom"=RIMD,
        tabledata "SHR Showroom Table"=RIMD,
        tabledata "SHR Showroom Field"=RIMD,
        tabledata "SHR Generation Log"=RIMD,
        tabledata "SHR Generated Record"=RIMD,
        table "SHR Showroom"=X,
        table "SHR Showroom Table"=X,
        table "SHR Showroom Field"=X,
        table "SHR Generation Log"=X,
        table "SHR Generated Record"=X,
        codeunit "SHR Showroom Mgt."=X,
        codeunit "SHR Data Generator"=X,
        codeunit "SHR Showroom Exchange"=X,
        codeunit "SHR Guided Experience"=X,
        codeunit "SHR Notifications"=X,
        page "SHR Showroom List"=X,
        page "SHR Showroom Card"=X,
        page "SHR Showroom Table Subpage"=X,
        page "SHR Showroom Field Subpage"=X,
        page "SHR Showroom Setup Wizard"=X,
        page "SHR Showroom Template"=X,
        page "SHR Generation Log"=X;
}
