program _1804_Florence2_Compare;
{ _1804_Florence2_Compare - zCaption-Florence2 Compare (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:caption  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, CapFL2Compare;
{$R *.res}

var
  FL2CompareForm: TFL2Compare;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'Florence-2 Aurora · 同图多模型对比 / Compare';
  Application.CreateForm(TFL2Compare, FL2CompareForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.
