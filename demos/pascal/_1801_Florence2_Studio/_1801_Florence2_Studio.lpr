program _1801_Florence2_Studio;
{ _1801_Florence2_Studio - zCaption-Florence2 Studio (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:caption  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, CapFL2Studio;
{$R *.res}

var
  FL2StudioForm: TFL2Studio;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'Florence-2 Aurora · 单图描述工作台 / Studio';
  Application.CreateForm(TFL2Studio, FL2StudioForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.
