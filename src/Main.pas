unit Main;

interface

uses Winapi.Windows, System.SysUtils, System.Classes, Vcl.Forms,
  Vcl.Controls, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.Dialogs,
  SecurityChecks;

type
  TMainForm = class(TForm)
    Header: TPanel;
    TitleLabel: TLabel;
    SubtitleLabel: TLabel;
    Actions: TPanel;
    ScanButton: TButton;
    ExportButton: TButton;
    SecurityButton: TButton;
    UpdateButton: TButton;
    WebButton: TButton;
    StatusLabel: TLabel;
    ResultsView: TListView;
    Details: TMemo;
    SaveDialog: TSaveDialog;
    procedure ScanButtonClick(Sender: TObject);
    procedure ExportButtonClick(Sender: TObject);
    procedure SecurityButtonClick(Sender: TObject);
    procedure UpdateButtonClick(Sender: TObject);
    procedure WebButtonClick(Sender: TObject);
    procedure ResultsViewSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  private
    FWorker: TScanThread;
    FResults: TCheckResults;
    FScanTime: TDateTime;
    procedure ScanFinished(Sender: TObject);
    procedure OpenTarget(const Target: string);
  end;

var MainForm: TMainForm;

implementation

uses Winapi.ShellAPI;

{$R *.dfm}

procedure TMainForm.ScanButtonClick(Sender: TObject);
begin
  if Assigned(FWorker) then Exit;
  FResults := nil;
  ResultsView.Items.Clear;
  Details.Clear;
  ExportButton.Enabled := False;
  ScanButton.Enabled := False;
  StatusLabel.Caption := 'Comprobando configuraciones locales...';
  try
    FWorker := TScanThread.Create(True);
    FWorker.FreeOnTerminate := True;
    FWorker.OnTerminate := ScanFinished;
    FWorker.Start;
  except
    FWorker.Free;
    FWorker := nil;
    ScanButton.Enabled := True;
    StatusLabel.Caption := 'No se inicia el análisis.';
    raise;
  end;
end;

procedure TMainForm.ScanFinished(Sender: TObject);
var I, Good, Review, Attention, Unknown: Integer; Item: TListItem;
    Worker: TScanThread;
begin
  Worker := TScanThread(Sender);
  FWorker := nil;
  ScanButton.Enabled := True;
  if Worker.Error <> '' then
  begin
    StatusLabel.Caption := 'El análisis no se completa.';
    Details.Text := Worker.Error;
    Exit;
  end;
  FResults := Copy(Worker.Results, 0, Length(Worker.Results));
  FScanTime := Now;
  Good := 0; Review := 0; Attention := 0; Unknown := 0;
  ResultsView.Items.BeginUpdate;
  try
    for I := 0 to High(FResults) do
    begin
      Item := ResultsView.Items.Add;
      Item.Caption := FResults[I].Title;
      Item.SubItems.Add(StateText(FResults[I].State));
      case FResults[I].State of
        csOK: Inc(Good);
        csReview: Inc(Review);
        csAttention: Inc(Attention);
        csUnknown: Inc(Unknown);
      end;
    end;
  finally
    ResultsView.Items.EndUpdate;
  end;
  StatusLabel.Caption := Format('Correcto: %d | Revisar: %d | Atención: %d | Desconocido: %d',
    [Good, Review, Attention, Unknown]);
  ExportButton.Enabled := Length(FResults) > 0;
  if ResultsView.Items.Count > 0 then ResultsView.Items[0].Selected := True;
end;

procedure TMainForm.ResultsViewSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
var R: TCheckResult;
begin
  if not Selected or (Item.Index < 0) or (Item.Index >= Length(FResults)) then Exit;
  R := FResults[Item.Index];
  Details.Text := R.Title + ' — ' + StateText(R.State) + sLineBreak + sLineBreak +
    R.Explanation + sLineBreak + sLineBreak + 'EVIDENCIA TÉCNICA' + sLineBreak + R.Evidence;
end;

procedure TMainForm.ExportButtonClick(Sender: TObject);
var Lines: TStringList; R: TCheckResult;
begin
  if Length(FResults) = 0 then Exit;
  SaveDialog.FileName := 'cibermuro-' + FormatDateTime('yyyymmdd-hhnnss', FScanTime) + '.txt';
  if not SaveDialog.Execute then Exit;
  Lines := TStringList.Create;
  try
    Lines.Add('CIBERMURO 0.1.0 — Informe de comprobaciones locales');
    Lines.Add('Fecha local del análisis: ' + DateTimeToStr(FScanTime));
    Lines.Add('Los resultados no certifican la seguridad del equipo.');
    for R in FResults do
    begin
      Lines.Add('');
      Lines.Add(R.Title + ': ' + StateText(R.State));
      Lines.Add(R.Explanation);
      Lines.Add(R.Evidence);
    end;
    try
      Lines.SaveToFile(SaveDialog.FileName, TEncoding.UTF8);
      ShowMessage('El informe se guarda correctamente.');
    except
      on E: Exception do ShowMessage('No se puede guardar el informe: ' + E.Message);
    end;
  finally
    Lines.Free;
  end;
end;

procedure TMainForm.OpenTarget(const Target: string);
begin
  if NativeInt(ShellExecute(Handle, 'open', PChar(Target), nil, nil, SW_SHOWNORMAL)) <= 32 then
    ShowMessage('Windows no puede abrir este destino: ' + Target);
end;

procedure TMainForm.SecurityButtonClick(Sender: TObject);
begin
  OpenTarget('windowsdefender:');
end;

procedure TMainForm.UpdateButtonClick(Sender: TObject);
begin
  OpenTarget('ms-settings:windowsupdate');
end;

procedure TMainForm.WebButtonClick(Sender: TObject);
begin
  OpenTarget('https://www.cibermuro.es/');
end;

procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := not Assigned(FWorker);
  if not CanClose then
    ShowMessage('El análisis continúa. Espere a que termine antes de cerrar.');
end;

end.
