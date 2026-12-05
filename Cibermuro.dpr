program Cibermuro;

uses
  Vcl.Forms,
  Main in 'src\Main.pas' {MainForm},
  SecurityChecks in 'src\SecurityChecks.pas';

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'CIBERMURO';
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
