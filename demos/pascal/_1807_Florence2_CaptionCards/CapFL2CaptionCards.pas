unit CapFL2CaptionCards;
{ ============================================================================
  zCaption-Florence2 - Florence-2 Aurora · 图文卡片 / CaptionCards
  Turn the caption of one photo into a shareable Markdown caption card that
  is previewed and saved next to the demo executable.
  All controls live in the paired .lfm design file.
  ============================================================================ }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, Graphics, Dialogs,
  Z.Core, Z.PascalStrings, Z.UPascalStrings,
  Caption.Types, Caption.Client, Caption.Service.Manager, CaptionDemo.Kit,
  CaptionGui.Core, CaptionGui.Theme;

var
  GDemoExitCode: Integer = 1;

type
  TFL2CaptionCards = class(TForm)
    PnlHeader: TPanel;
    PaintBoxHeader: TPaintBox;
    LblTitle: TLabel;
    LblBadge: TLabel;
    LblPurpose: TLabel;
    PnlMain: TPanel;
    PnlBar: TPanel;
    EdtImage: TEdit;
    BtnBrowse: TButton;
    CmbModel: TComboBox;
    BtnRun: TButton;
    BtnSave: TButton;
    PnlBody: TPanel;
    PnlLeft: TPanel;
    ImgPreview: TImage;
    PnlLog: TPanel;
    LblLogCap: TLabel;
    MemoLog: TMemo;
    PnlCard: TPanel;
    LblCardCap: TLabel;
    MemoCard: TMemo;
    TimerPoll: TTimer;
  private
    FEndpoint: string;
    FManager: TCAPTIONServiceManager;
    FInfo: TCAPTIONServiceInfo;
    FML: TCAPTIONModelList;
    FModelIds: TStringList;
    FWorker: TCapJobsThread;
    FServiceReady: Boolean;
    FServiceMsg: string;
    FInitDone: Boolean;
    FBusy: Boolean;
    FAuto: Boolean;
    FAutoPhase: Integer;
    FAutoTicks: Integer;
    FLog: string;
    FShotPath: string;
    FExitCode: Integer;
    FJobs: TCapJobArray;
    FResults: array of TCAPTIONResult;
    FCaptionModel: string;
    FCaptionImage: string;
    FCardText: string;
    FCardPath: string;
    FPassed: Integer;
    FTotal: Integer;
  published
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure TimerPollTimer(Sender: TObject);
    procedure BtnBrowseClick(Sender: TObject);
    procedure BtnRunClick(Sender: TObject);
    procedure BtnSaveClick(Sender: TObject);
    procedure PaintBoxHeaderPaint(Sender: TObject);
  private
    procedure InitService;
    procedure LoadPreview(const APath: string);
    procedure StartRun;
    procedure PollWorker;
    procedure FinishAuto;
    procedure AddLog(const S: string);
  public
  end;

implementation

{$R *.lfm}

const
  CRepoName = 'zCaption-Florence2';
  CDemoName = 'captioncards';
  CDemoTitle = CRepoName + ' · 图文卡片 CaptionCards';
  CModelId = 'florence-2-base';

procedure TFL2CaptionCards.FormCreate(Sender: TObject);
begin
  FEndpoint := CmdValue('endpoint', CAPTION_DEFAULT_ENDPOINT);
  FAuto := HasCmd('auto');
  FShotPath := CmdValue('shot', '');
  FExitCode := 1;
  FInitDone := False;
  FBusy := False;
  FServiceReady := False;
  FModelIds := TStringList.Create;
  FLog := '';
  FPassed := 0;
  FTotal := 0;
  FCardText := '';
  FCardPath := CapSideFile('_card.md');
  MemoLog.Clear;
  MemoCard.Clear;
  EdtImage.Text := CmdValue('image', CapDefaultImage);
  LoadPreview(EdtImage.Text);
end;

procedure TFL2CaptionCards.FormShow(Sender: TObject);
begin
  if not FInitDone then
    TimerPoll.Enabled := True;
end;

procedure TFL2CaptionCards.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  if FWorker <> nil then
    begin
      FWorker.Terminate;
      FWorker.WaitFor;
      FreeAndNil(FWorker);
    end;
  GDemoExitCode := FExitCode;
end;

procedure TFL2CaptionCards.FormDestroy(Sender: TObject);
begin
  if FWorker <> nil then FreeAndNil(FWorker);
  if FModelIds <> nil then FreeAndNil(FModelIds);
  if (FManager <> nil) and (SysUtils.GetEnvironmentVariable('CAPGUI_KEEP_SERVICE') <> '1') then
    begin
      DisposeObject(FManager);
      FManager := nil;
    end;
end;

procedure TFL2CaptionCards.AddLog(const S: string);
var
  line: string;
begin
  line := FormatDateTime('hh:nn:ss', Now) + '  ' + S;
  FLog := FLog + line + #13#10;
  MemoLog.Lines.Add(line);
end;

procedure TFL2CaptionCards.LoadPreview(const APath: string);
begin
  try
    if (APath <> '') and FileExists(APath) then
      ImgPreview.Picture.LoadFromFile(APath)
    else
      ImgPreview.Picture.Clear;
  except
    ImgPreview.Picture.Clear;
  end;
end;

procedure TFL2CaptionCards.InitService;
var
  C: TCaptionClient;
begin
  AddLog('locating ' + CRepoName + ' service...');
  if not CapEnsureService(GuiExeDir, FEndpoint, FManager, FServiceMsg) then
    begin
      FServiceReady := False;
      AddLog('service not ready: ' + FServiceMsg);
      Exit;
    end;
  C := TCaptionClient.Create(FEndpoint, CAPTION_SERVICE_APP_NAME);
  try
    try
      if not C.Connect then
        begin
          FServiceReady := False;
          AddLog('connect failed: ' + string(C.LastError.Text));
          Exit;
        end;
      try
        FInfo := CapServiceHealth(C);
        FML := C.ListModels;
        CapFillModelCombo(CmbModel, FModelIds, FML, CModelId);
        if not FInfo.Ok then
          begin
            FServiceReady := False;
            AddLog('info failed: ' + string(FInfo.ErrorMessage.Text));
            Exit;
          end;
        CapClientBye(C, 'captioncards init', CAPTION_TIMEOUT_FAST_MS);
        FServiceReady := True;
        AddLog('service ready: ' + string(FInfo.Summary.Text));
      finally
        C.Disconnect;
      end;
    except
      on e: Exception do
        begin
          FServiceReady := False;
          AddLog('init exception: ' + e.Message);
        end;
    end;
  finally
    C.Free;
  end;
end;

procedure TFL2CaptionCards.BtnBrowseClick(Sender: TObject);
var
  D: TOpenDialog;
begin
  D := TOpenDialog.Create(Self);
  try
    D.Filter := 'Images (*.jpg;*.jpeg;*.png;*.bmp)|*.jpg;*.jpeg;*.png;*.bmp|All files (*.*)|*.*';
    D.InitialDir := CapAssetsDir;
    if D.Execute then
      begin
        EdtImage.Text := D.FileName;
        LoadPreview(EdtImage.Text);
      end;
  finally
    D.Free;
  end;
end;

procedure TFL2CaptionCards.StartRun;
begin
  if FBusy or (FWorker <> nil) then Exit;
  FPassed := 0;
  FTotal := 1;
  if not FServiceReady then
    begin
      AddLog('服务尚未就绪，无法生成卡片。');
      FPassed := 0;
      Exit;
    end;
  if (EdtImage.Text = '') or (not FileExists(EdtImage.Text)) then
    begin
      FTotal := 0;
      AddLog('请先选择存在的图片文件。');
      Exit;
    end;
  FCaptionImage := EdtImage.Text;
  FCaptionModel := CapComboModel(CmbModel, FModelIds);
  SetLength(FJobs, 0);
  AddJob(FJobs, FCaptionModel, CAPTION_TASK_CAPTION, FCaptionImage);
  FBusy := True;
  BtnRun.Enabled := False;
  FWorker := TCapJobsThread.Create(True);
  FWorker.Endpoint := FEndpoint;
  FWorker.Jobs := FJobs;
  FWorker.Start;
  AddLog('生成卡片中: ' + FCaptionModel + ' ...');
  TimerPoll.Enabled := True;
end;

procedure TFL2CaptionCards.PollWorker;
var
  w: TCapJobsThread;
  r: TCAPTIONResult;
begin
  if FWorker = nil then Exit;
  if not FWorker.Done then Exit;
  w := FWorker;
  FWorker := nil;
  FResults := w.Results;
  if w.Msg <> '' then AddLog('worker: ' + w.Msg);
  w.Free;
  FBusy := False;
  BtnRun.Enabled := True;
  FTotal := 1;
  FPassed := 0;
  if Length(FResults) > 0 then
    begin
      r := FResults[0];
      if r.Ok and (Trim(string(r.Caption.Text)) <> '') then
        begin
          Inc(FPassed);
          FCardText :=
            '# 图文卡片 · ' + ExtractFileName(FCaptionImage) + #13#10 +
            '- 仓库: ' + CRepoName + #13#10 +
            '- 模型: ' + string(r.Model.Text) + #13#10 +
            '- 任务: ' + string(r.Task.Text) + #13#10 +
            '- 耗时: ' + FormatFloat('0.00', r.ElapsedMs / 1000.0) + ' s' + #13#10 +
            '- 图片: ' + IntToStr(r.ImageWidth) + 'x' + IntToStr(r.ImageHeight) + #13#10 +
            #13#10 + '> ' + string(r.Caption.Text) + #13#10 + #13#10 +
            '-- ' + CDemoTitle + ' · ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + #13#10;
          MemoCard.Text := FCardText;
          if WriteFileTextUtf8(FCardPath, FCardText) then
            AddLog('card saved: ' + CapDisplayPath(FCardPath))
          else
            AddLog('card save failed: ' + CapDisplayPath(FCardPath));
        end
      else
        begin
          MemoCard.Text := '失败: ' + string(r.ErrorCode.Text) + ': ' + string(r.ErrorMessage.Text);
          AddLog('caption failed: ' + string(r.ErrorCode.Text));
        end;
    end;
  if FAuto then
    begin
      FAutoPhase := 3;
      FAutoTicks := 0;
    end
  else if not FBusy then
    TimerPoll.Enabled := False;
end;

procedure TFL2CaptionCards.BtnSaveClick(Sender: TObject);
begin
  if FCardText = '' then
    begin
      AddLog('还没有卡片文案，先生成一次。');
      Exit;
    end;
  if WriteFileTextUtf8(FCardPath, FCardText) then
    AddLog('card saved: ' + CapDisplayPath(FCardPath))
  else
    AddLog('card save failed: ' + CapDisplayPath(FCardPath));
end;

procedure TFL2CaptionCards.FinishAuto;
var
  shot, detail, extra, resFile, logFile: string;
  shotOk: Boolean;
begin
  if FAutoPhase = 9 then Exit;
  FAutoPhase := 9;
  TimerPoll.Enabled := False;
  shot := FShotPath;
  if shot = '' then shot := CapSideFile('_screen.png');
  shotOk := CapCaptureForm(Self, shot, detail);
  AddLog('screenshot=' + BoolWord(shotOk) + ' ' + shot + ' ' + detail);
  resFile := CapSideFile('_result.json');
  logFile := CapSideFile('_run.log');
  extra := '{"checks":[' +
    '{"name":"service_ready","ok":' + BoolJson(FServiceReady) + ',"detail":"' + JsonEsc(FServiceMsg) + '"},' +
    '{"name":"card_saved","ok":' + BoolJson((FCardText <> '') and FileExists(FCardPath)) + ',"detail":"' + JsonEsc(FCardPath) + '"}' +
    ']}';
  WriteRunLog(logFile, FLog);
  SaveGuiResult(resFile, CDemoName, FCaptionModel, CAPTION_TASK_CAPTION, FCaptionImage,
    FServiceReady, FServiceMsg, extra, logFile, shot, ResultsJson(FResults), FPassed, FTotal);
  if (FTotal > 0) and (FPassed >= FTotal) then FExitCode := 0 else FExitCode := 1;
  Close;
end;

procedure TFL2CaptionCards.TimerPollTimer(Sender: TObject);
begin
  if not FInitDone then
    begin
      FInitDone := True;
      InitService;
      if FAuto then
        begin
          FAutoPhase := 1;
          FAutoTicks := 0;
        end
      else
        begin
          TimerPoll.Enabled := False;
          Exit;
        end;
    end;
  if FWorker <> nil then
    begin
      PollWorker;
      if FWorker <> nil then Exit;
    end;
  if not FAuto then
    begin
      if not FBusy then TimerPoll.Enabled := False;
      Exit;
    end;
  Inc(FAutoTicks);
  case FAutoPhase of
    1:
      if FAutoTicks >= 8 then
        begin
          FAutoTicks := 0;
          FAutoPhase := 2;
          StartRun;
        end;
    2:
      ;
    3:
      if FAutoTicks >= 12 then FinishAuto;
  end;
end;

procedure TFL2CaptionCards.BtnRunClick(Sender: TObject);
begin
  StartRun;
end;

procedure TFL2CaptionCards.PaintBoxHeaderPaint(Sender: TObject);
begin
  PaintCapHeader(PaintBoxHeader, 1);
end;

end.
