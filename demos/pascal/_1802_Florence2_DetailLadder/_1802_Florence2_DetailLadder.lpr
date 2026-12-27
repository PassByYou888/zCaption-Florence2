program _1802_Florence2_DetailLadder;
{ _1802_Florence2_DetailLadder - zCaption-Florence2 DetailLadder (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:caption  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, CapFL2DetailLadder;
{$R *.res}

var
  FL2DetailLadderForm: TFL2DetailLadder;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'Florence-2 Aurora · 三档详细度阶梯 / DetailLadder';
  Application.CreateForm(TFL2DetailLadder, FL2DetailLadderForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.
