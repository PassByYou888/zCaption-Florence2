program _1805_Florence2_Gallery;
{ _1805_Florence2_Gallery - zCaption-Florence2 Gallery (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:caption  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, CapFL2Gallery;
{$R *.res}

var
  FL2GalleryForm: TFL2Gallery;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'Florence-2 Aurora · 图库浏览描述 / Gallery';
  Application.CreateForm(TFL2Gallery, FL2GalleryForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.
