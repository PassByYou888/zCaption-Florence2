program _1808_Florence2_AlbumLab;
{ _1808_Florence2_AlbumLab - zCaption-Florence2 AlbumLab (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:caption  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, CapFL2AlbumLab;
{$R *.res}

var
  FL2AlbumLabForm: TFL2AlbumLab;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'Florence-2 Aurora · 相册说明 / AlbumLab';
  Application.CreateForm(TFL2AlbumLab, FL2AlbumLabForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.
