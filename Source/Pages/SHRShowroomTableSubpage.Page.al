page 88902 "SHR Showroom Table Subpage"
{
    Caption = 'Tables', Comment = 'ESP="Tablas"';
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "SHR Showroom Table";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Tables)
            {
                field("Line No."; Rec."Line No.")
                {
                    Visible = false;
                }
                field("Table ID"; Rec."Table ID")
                {
                }
                field("Table Caption"; Rec."Table Caption")
                {
                }
                field("Record Count"; Rec."Record Count")
                {
                    AboutTitle = 'How many records', Comment = 'ESP="Cuántos registros"';
                    AboutText = 'The number of records you want in this table. Setup tables always get one.', Comment = 'ESP="El número de registros que quiere en esta tabla. Las tablas de configuración siempre tienen uno."';
                }
                field("Setup Table"; Rec."Setup Table")
                {
                }
                field("Data Level"; Rec."Data Level")
                {
                }
                field("Generation Order"; Rec."Generation Order")
                {
                }
                field("Use Case"; Rec."Use Case")
                {
                }
                field("No. of Fields"; Rec."No. of Fields")
                {
                }
                field("Records Inserted"; Rec."Records Inserted")
                {
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SortByDependencies)
            {
                Caption = 'Calculate Order', Comment = 'ESP="Calcular orden"';
                ToolTip = 'Calculate the order in which the tables are filled, so that every table comes after the tables its fields refer to. It is also calculated before every generation and export.', Comment = 'ESP="Calcula el orden en que se rellenan las tablas, para que cada tabla vaya después de las tablas a las que hacen referencia sus campos. También se calcula antes de cada generación y exportación."';
                Image = SortAscending;

                trigger OnAction()
                var
                    ShowroomMgt: Codeunit "SHR Showroom Mgt.";
                begin
                    ShowroomMgt.SortByDependencies(Rec."Showroom Code");
                    CurrPage.Update(false);
                end;
            }
            action(ReloadFields)
            {
                Caption = 'Reload Fields', Comment = 'ESP="Recargar campos"';
                ToolTip = 'Read the fields of the table again from its metadata and detect whether it is a setup table. Rules, values, filters and hints are reset.', Comment = 'ESP="Vuelve a leer los campos de la tabla desde sus metadatos y detecta si es una tabla de configuración. Las reglas, valores, filtros e indicaciones se restablecen."';
                Image = Refresh;

                trigger OnAction()
                var
                    ShowroomMgt: Codeunit "SHR Showroom Mgt.";
                begin
                    // Lines created before setup tables were detected get the flag here.
                    Rec."Setup Table" := ShowroomMgt.IsSetupTable(Rec."Table ID");
                    if Rec."Setup Table" then
                        Rec."Record Count" := 1;
                    Rec."Data Level" := ShowroomMgt.ProposeDataLevel(Rec."Table ID", Rec."Setup Table");
                    Rec.Modify(true);
                    ShowroomMgt.LoadFields(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Line No." := Rec.GetNextLineNo();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean var
        ShowroomMgt: Codeunit "SHR Showroom Mgt.";
    begin
        // With delayed insert the key was not final when the table was validated, so the fields are loaded now.
        Rec.Insert(true);
        ShowroomMgt.EnsureFields(Rec);
        exit(false);
    end;
}
