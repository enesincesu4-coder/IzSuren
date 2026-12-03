Procedure Run;
Var
    W : IWorkspace;
    P : IProject;
    D : IServerDocument;
    Sch : ISch_Document;
    It : ISch_Iterator;
    C : ISch_Component;
    L : IPCB_Library;
    Log : TStringList;
    Count : Integer;
    BomD : IServerDocument;
Begin
    Log := TStringList.Create;
    Try
        D := Client.GetDocumentByPath('C:\Users\VICTUS\Documents\Codex\2026-11-29\de\all_smd_r3\IzSuren-GucDevresi.BomDoc');
        If D <> Nil Then Client.CloseDocument(D);
        D := Client.GetDocumentByPath('C:\Users\VICTUS\Documents\Codex\2026-11-29\de\all_smd_r3\BITIRME.SchDoc');
        If D <> Nil Then Client.CloseDocument(D);
        D := Client.GetDocumentByPath('C:\Users\VICTUS\Documents\Codex\2026-11-29\de\all_smd_r3\Libraries\IzSuren_Sourcing.PcbLib');
        If D <> Nil Then Client.CloseDocument(D);
        Log.Add('STARTED');
        Log.SaveToFile('C:\Users\VICTUS\Documents\Codex\2026-11-29\de\all_smd_r3\native-check.txt');
        W := GetWorkspace;
        P := W.DM_OpenProject('C:\Users\VICTUS\Documents\Codex\2026-11-29\de\all_smd_r3\IzSuren-SMD-R3.PrjPcb', True);
        If P = Nil Then Log.Add('PROJECT=NIL')
        Else Log.Add('COMPILE=' + BoolToStr(P.DM_Compile,True));
        D := Client.OpenDocument('SCH','C:\Users\VICTUS\Documents\Codex\2026-11-29\de\all_smd_r3\BITIRME.SchDoc');
        If D <> Nil Then Client.ShowDocument(D);
        Sch := SchServer.GetSchDocumentByPath('C:\Users\VICTUS\Documents\Codex\2026-11-29\de\all_smd_r3\BITIRME.SchDoc');
        Count := 0;
        If Sch <> Nil Then
        Begin
            It := Sch.SchIterator_Create;
            Try
                It.AddFilter_ObjectSet(MkSet(eSchComponent));
                C := It.FirstSchObject;
                While C <> Nil Do
                Begin
                    Inc(Count);
                    Log.Add(C.Designator.Text + '=' + C.Comment.Text);
                    C := It.NextSchObject;
                End;
            Finally
                Sch.SchIterator_Destroy(It);
            End;
        End;
        Log.Add('COMPONENTS=' + IntToStr(Count));
        Log.SaveToFile('C:\Users\VICTUS\Documents\Codex\2026-11-29\de\all_smd_r3\native-check.txt');
        D := Client.OpenDocument('PCBLIB','C:\Users\VICTUS\Documents\Codex\2026-11-29\de\all_smd_r3\Libraries\IzSuren_Sourcing.PcbLib');
        If D <> Nil Then Client.ShowDocument(D);
        L := PCBServer.GetCurrentPCBLibrary;
        If L = Nil Then Log.Add('LIBRARY=NIL')
        Else Log.Add('FOOTPRINTS=' + IntToStr(L.ComponentCount));
        BomD := Client.OpenDocument('BOM','C:\Users\VICTUS\Documents\Codex\2026-11-29\de\all_smd_r3\IzSuren-GucDevresi.BomDoc');
        If BomD = Nil Then Log.Add('BOM=NIL')
        Else
        Begin
            Client.ShowDocument(BomD);
            Log.Add('BOM=OPENED');
            BomD.DoFileSave('BOM');
        End;
        Log.Add('FINISHED');
    Finally
        Log.SaveToFile('C:\Users\VICTUS\Documents\Codex\2026-11-29\de\all_smd_r3\native-check.txt');
        Log.Free;
    End;
End;
