program _1803_Florence2_Batch;
{ _1803_Florence2_Batch - zCaption-Florence2 Batch (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:caption  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, CapFL2Batch;
{$R *.res}

var
  FL2BatchForm: TFL2Batch;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'Florence-2 Aurora · 批量描述队列 / Batch';
  Application.CreateForm(TFL2Batch, FL2BatchForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.
