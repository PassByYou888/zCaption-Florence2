program _1806_Florence2_Diag;
{ _1806_Florence2_Diag - zCaption-Florence2 Diag (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:caption  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, CapFL2Diag;
{$R *.res}

var
  FL2DiagForm: TFL2Diag;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'Florence-2 Aurora · 服务体检 / Diag';
  Application.CreateForm(TFL2Diag, FL2DiagForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.
