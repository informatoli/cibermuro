unit SecurityChecks;

interface

uses System.Classes, System.SysUtils;

type
  TCheckState = (csOK, csReview, csAttention, csUnknown);
  TCheckResult = record
    Title: string;
    State: TCheckState;
    Evidence: string;
    Explanation: string;
  end;
  TCheckResults = TArray<TCheckResult>;
  TScanThread = class(TThread)
  private
    FResults: TCheckResults;
    FError: string;
  protected
    procedure Execute; override;
  public
    property Results: TCheckResults read FResults;
    property Error: string read FError;
  end;

function StateText(State: TCheckState): string;

implementation

uses Winapi.Windows, Winapi.ActiveX, System.Win.ComObj,
  System.Variants, System.Win.Registry;

function StateText(State: TCheckState): string;
begin
  case State of
    csOK: Result := 'Correcto';
    csReview: Result := 'Conviene revisar';
    csAttention: Result := 'Requiere atención';
  else
    Result := 'Desconocido';
  end;
end;

function NewResult(const Title: string): TCheckResult;
begin
  Result.Title := Title;
  Result.State := csUnknown;
  Result.Evidence := '';
  Result.Explanation := 'No se dispone de información suficiente.';
end;

function Firewall(Profile: Integer; const Name: string): TCheckResult;
var Policy: OleVariant; Enabled: Boolean;
begin
  Result := NewResult('Firewall / ' + Name);
  try
    Policy := CreateOleObject('HNetCfg.FwPolicy2');
    Enabled := Policy.FirewallEnabled[Profile];
    Result.Evidence := 'FirewallEnabled=' + BoolToStr(Enabled, True);
    if Enabled then
    begin
      Result.State := csOK;
      Result.Explanation := 'El firewall está activado para este perfil. ' +
        'Este resultado no verifica las excepciones ni la política efectiva de cada conexión.';
    end
    else
    begin
      Result.State := csAttention;
      Result.Explanation := 'El firewall de Windows está desactivado para este perfil. ' +
        'Revise Seguridad de Windows y compruebe si existe otra protección administrada.';
    end;
  except
    on E: Exception do Result.Evidence := E.ClassName + ': ' + E.Message;
  end;
end;

function Defender: TCheckResult;
var Locator, Service, Items, Item: OleVariant; AV, RT: Boolean;
begin
  Result := NewResult('Microsoft Defender');
  try
    Locator := CreateOleObject('WbemScripting.SWbemLocator');
    Service := Locator.ConnectServer('.', 'root\Microsoft\Windows\Defender');
    Items := Service.ExecQuery('SELECT AntivirusEnabled, RealTimeProtectionEnabled ' +
      'FROM MSFT_MpComputerStatus');
    if Integer(Items.Count) = 0 then
      raise Exception.Create('El proveedor no devuelve información.');
    Item := Items.ItemIndex(0);
    if VarIsNull(Item.AntivirusEnabled) or VarIsNull(Item.RealTimeProtectionEnabled) then
      raise Exception.Create('El proveedor devuelve propiedades sin valor.');
    AV := Item.AntivirusEnabled;
    RT := Item.RealTimeProtectionEnabled;
    Result.Evidence := 'AntivirusEnabled=' + BoolToStr(AV, True) + sLineBreak +
      'RealTimeProtectionEnabled=' + BoolToStr(RT, True);
    if AV and RT then
    begin
      Result.State := csOK;
      Result.Explanation := 'Defender informa de antivirus y protección en tiempo real activos. ' +
        'No se comprueban firmas, exclusiones, amenazas ni otros antivirus.';
    end
    else
    begin
      Result.State := csReview;
      Result.Explanation := 'Defender no informa de ambas protecciones activas. ' +
        'Puede existir otro antivirus o un modo administrado/pasivo. ' +
        'Compruebe los proveedores en Seguridad de Windows antes de interpretar el resultado.';
    end;
  except
    on E: Exception do Result.Evidence := E.ClassName + ': ' + E.Message;
  end;
end;

function UAC: TCheckResult;
var R: TRegistry; Enabled, Prompt, Desktop: Integer;
begin
  Result := NewResult('Control de cuentas (UAC)');
  R := TRegistry.Create(KEY_READ or KEY_WOW64_64KEY);
  try
    try
      R.RootKey := HKEY_LOCAL_MACHINE;
      if not R.OpenKeyReadOnly('SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System') then
        raise Exception.Create('No se puede leer la configuración de UAC.');
      Enabled := R.ReadInteger('EnableLUA');
      Result.Evidence := 'EnableLUA=' + IntToStr(Enabled);
      if Enabled = 0 then
      begin
        Result.State := csAttention;
        Result.Explanation := 'La configuración de UAC está desactivada. Revise esta protección en Windows.';
        Exit;
      end;
      if Enabled <> 1 then raise Exception.Create('Valor EnableLUA no reconocido.');
      Prompt := R.ReadInteger('ConsentPromptBehaviorAdmin');
      Desktop := R.ReadInteger('PromptOnSecureDesktop');
      Result.Evidence := Result.Evidence + sLineBreak +
        'ConsentPromptBehaviorAdmin=' + IntToStr(Prompt) + sLineBreak +
        'PromptOnSecureDesktop=' + IntToStr(Desktop);
      if (Prompt < 0) or (Prompt > 5) or (Desktop < 0) or (Desktop > 1) then
        raise Exception.Create('Valores de UAC no reconocidos.');
      if (Prompt = 0) or (Desktop = 0) then
      begin
        Result.State := csReview;
        Result.Explanation := 'UAC está configurado como activo, pero permite elevar sin aviso ' +
          'o no utiliza el escritorio seguro. Revise la configuración.';
      end
      else
      begin
        Result.State := csOK;
        Result.Explanation := 'UAC está configurado como activo, con aviso para administradores y escritorio seguro. ' +
          'Se consulta el registro; un cambio pendiente de reinicio puede no estar aplicado.';
      end;
    except
      on E: Exception do
      begin
        Result.State := csUnknown;
        Result.Evidence := Result.Evidence + sLineBreak + E.ClassName + ': ' + E.Message;
      end;
    end;
  finally
    R.Free;
  end;
end;

function ProcessPrivileges: TCheckResult;
var Token: THandle; Elevation: DWORD; Size: DWORD;
begin
  Result := NewResult('Permisos de esta aplicación');
  try
    if not OpenProcessToken(GetCurrentProcess, TOKEN_QUERY, Token) then RaiseLastOSError;
    try
      // TOKEN_ELEVATION contains a single DWORD (TokenIsElevated).
      if not GetTokenInformation(Token, TokenElevation, @Elevation,
        SizeOf(Elevation), Size) then RaiseLastOSError;
      Result.Evidence := 'TokenIsElevated=' + IntToStr(Elevation);
      if Elevation <> 0 then
      begin
        Result.State := csReview;
        Result.Explanation := 'CIBERMURO se ejecuta con permisos elevados. ' +
          'Para el uso habitual, abra la aplicación sin Ejecutar como administrador.';
      end
      else
      begin
        Result.State := csOK;
        Result.Explanation := 'CIBERMURO no se ejecuta con permisos elevados. ' +
          'Esto no determina si la cuenta pertenece al grupo de administradores.';
      end;
    finally
      CloseHandle(Token);
    end;
  except
    on E: Exception do Result.Evidence := E.ClassName + ': ' + E.Message;
  end;
end;

procedure TScanThread.Execute;
var HR: HRESULT;
begin
  try
    HR := CoInitializeEx(nil, COINIT_APARTMENTTHREADED);
    OleCheck(HR);
    try
      SetLength(FResults, 6);
      FResults[0] := Firewall(1, 'Dominio');
      FResults[1] := Firewall(2, 'Privado');
      FResults[2] := Firewall(4, 'Público');
      FResults[3] := Defender;
      FResults[4] := UAC;
      FResults[5] := ProcessPrivileges;
    finally
      CoUninitialize;
    end;
  except
    on E: Exception do FError := E.ClassName + ': ' + E.Message;
  end;
end;

end.
