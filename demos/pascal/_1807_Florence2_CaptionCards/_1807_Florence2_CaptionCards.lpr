program _1807_Florence2_CaptionCards;
{ _1807_Florence2_CaptionCards - zCaption-Florence2 CaptionCards (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:caption  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, CapFL2CaptionCards;
{$R *.res}

var
  FL2CaptionCardsForm: TFL2CaptionCards;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'Florence-2 Aurora · 图文卡片 / CaptionCards';
  Application.CreateForm(TFL2CaptionCards, FL2CaptionCardsForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.
