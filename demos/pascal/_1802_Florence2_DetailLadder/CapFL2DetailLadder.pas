unit CapFL2DetailLadder;
{ ============================================================================
  zCaption-Florence2 - Florence-2 Aurora · 三档详细度阶梯 / DetailLadder
  One photo runs through all three Florence-2 tasks (caption / detailed /
  more_detailed) so the detail ladder is visible side by side.
  All controls live in the paired .lfm design file.
  ============================================================================ }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, ComCtrls, Graphics, Dialogs,
  Z.Core, Z.PascalStrings, Z.UPascalStrings,
  Caption.Types, Caption.Client, Caption.Service.Manager, CaptionDemo.Kit,
  CaptionGui.Core, CaptionGui.Theme;

var
  GDemoExitCode: Integer = 1;

type
  TFL2DetailLadder = class(TForm)
    PnlHeader: TPanel;
    PaintBoxHeader: TPaintBox;
    LblTitle: TLabel;
    LblBadge: TLabel;
    LblPurpose: TLabel;
    PnlMain: TPanel;
    PnlBar: TPanel;
    LblImageCap: TLabel;
    EdtImage: TEdit;
    BtnBrowse: TButton;
    CmbModel: TComboBox;
    BtnRun: TButton;
    ProgressBusy: TProgressBar;
    LblStatus: TLabel;
    PnlBody: TPanel;
    PnlImg: TPanel;
    ImgPreview: TImage;
    PnlRows: TPanel;
    LblCap1: TLabel;
    Memo1: TMemo;
    LblCap2: TLabel;
    Memo2: TMemo;
    LblCap3: TLabel;
    Memo3: TMemo;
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
  CDemoName = 'detailladder';
  CModelId = 'florence-2-base';

procedure TFL2DetailLadder.FormCreate(Sender: TObject);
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
  Memo1.Clear;
  Memo2.Clear;
  Memo3.Clear;
  EdtImage.Text := CmdValue('image', CapDefaultImage);
  LoadPreview(EdtImage.Text);
end;

procedure TFL2DetailLadder.FormShow(Sender: TObject);
begin
  if not FInitDone then
    TimerPoll.Enabled := True;
end;

procedure TFL2DetailLadder.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  if FWorker <> nil then
    begin
      FWorker.Terminate;
      FWorker.WaitFor;
      FreeAndNil(FWorker);
    end;
  GDemoExitCode := FExitCode;
end;

procedure TFL2DetailLadder.FormDestroy(Sender: TObject);
begin
  if FWorker <> nil then FreeAndNil(FWorker);
  if FModelIds <> nil then FreeAndNil(FModelIds);
  if (FManager <> nil) and (SysUtils.GetEnvironmentVariable('CAPGUI_KEEP_SERVICE') <> '1') then
    begin
      DisposeObject(FManager);
      FManager := nil;
    end;
end;

procedure TFL2DetailLadder.AddLog(const S: string);
begin
  FLog := FLog + FormatDateTime('hh:nn:ss', Now) + '  ' + S + #13#10;
end;

procedure TFL2DetailLadder.LoadPreview(const APath: string);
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

procedure TFL2DetailLadder.InitService;
var
  C: TCaptionClient;
begin
  AddLog('locating ' + CRepoName + ' service...');
  if not CapEnsureService(GuiExeDir, FEndpoint, FManager, FServiceMsg) then
    begin
      FServiceReady := False;
      LblStatus.Caption := '服务未就绪: ' + FServiceMsg;
      AddLog(LblStatus.Caption);
      Exit;
    end;
  C := TCaptionClient.Create(FEndpoint, CAPTION_SERVICE_APP_NAME);
  try
    try
      if not C.Connect then
        begin
          FServiceReady := False;
          LblStatus.Caption := '连接失败: ' + string(C.LastError.Text);
          Exit;
        end;
      try
        FInfo := CapServiceHealth(C);
        FML := C.ListModels;
        CapFillModelCombo(CmbModel, FModelIds, FML, CModelId);
        if not FInfo.Ok then
          begin
            FServiceReady := False;
            LblStatus.Caption := '服务信息读取失败: ' + string(FInfo.ErrorMessage.Text);
            Exit;
          end;
        CapClientBye(C, 'detailladder init', CAPTION_TIMEOUT_FAST_MS);
        FServiceReady := True;
        LblStatus.Caption := '服务已就绪: default=' + string(FInfo.DefaultModel.Text);
        AddLog('service ready: ' + string(FInfo.Summary.Text));
      finally
        C.Disconnect;
      end;
    except
      on e: Exception do
        begin
          FServiceReady := False;
          LblStatus.Caption := '初始化异常: ' + e.Message;
        end;
    end;
  finally
    C.Free;
  end;
end;

procedure TFL2DetailLadder.BtnBrowseClick(Sender: TObject);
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

procedure TFL2DetailLadder.StartRun;
begin
  if FBusy or (FWorker <> nil) then Exit;
  FPassed := 0;
  FTotal := 3;
  if not FServiceReady then
    begin
      LblStatus.Caption := '服务尚未就绪，无法阶梯对比。';
      FPassed := 0;
      Exit;
    end;
  if (EdtImage.Text = '') or (not FileExists(EdtImage.Text)) then
    begin
      FTotal := 0;
      LblStatus.Caption := '请先选择存在的图片文件。';
      Exit;
    end;
  FCaptionImage := EdtImage.Text;
  FCaptionModel := CapComboModel(CmbModel, FModelIds);
  SetLength(FJobs, 0);
  AddJob(FJobs, FCaptionModel, CAPTION_TASK_CAPTION, FCaptionImage);
  AddJob(FJobs, FCaptionModel, CAPTION_TASK_DETAILED, FCaptionImage);
  AddJob(FJobs, FCaptionModel, CAPTION_TASK_MORE_DETAILED, FCaptionImage);
  FBusy := True;
  BtnRun.Enabled := False;
  ProgressBusy.Position := 10;
  FWorker := TCapJobsThread.Create(True);
  FWorker.Endpoint := FEndpoint;
  FWorker.Jobs := FJobs;
  FWorker.Start;
  LblStatus.Caption := '三档阶梯运行中: ' + FCaptionModel + ' ...';
  AddLog(LblStatus.Caption);
  TimerPoll.Enabled := True;
end;

procedure TFL2DetailLadder.PollWorker;
var
  w: TCapJobsThread;
  i: Integer;
  r: TCAPTIONResult;
  function SlotText(const AR: TCAPTIONResult): string;
  begin
    if AR.Ok and (Trim(string(AR.Caption.Text)) <> '') then
      Result := string(AR.Caption.Text) + #13#10 + #13#10 +
        '[' + string(AR.Task.Text) + '] ' + FormatFloat('0.00', AR.ElapsedMs / 1000.0) + ' s'
    else
      Result := 'FAIL: ' + string(AR.ErrorCode.Text) + ': ' + string(AR.ErrorMessage.Text);
  end;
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
  ProgressBusy.Position := 100;
  FPassed := 0;
  FTotal := 3;
  Memo1.Text := '';
  Memo2.Text := '';
  Memo3.Text := '';
  for i := 0 to High(FResults) do
    begin
      r := FResults[i];
      if r.Ok and (Trim(string(r.Caption.Text)) <> '') then Inc(FPassed);
      if i = 0 then Memo1.Text := SlotText(r)
      else if i = 1 then Memo2.Text := SlotText(r)
      else Memo3.Text := SlotText(r);
    end;
  LblStatus.Caption := '阶梯完成: ' + IntToStr(FPassed) + '/3';
  AddLog(LblStatus.Caption);
  if FAuto then
    begin
      FAutoPhase := 3;
      FAutoTicks := 0;
    end
  else if not FBusy then
    TimerPoll.Enabled := False;
end;

procedure TFL2DetailLadder.FinishAuto;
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
    '{"name":"three_tasks","ok":' + BoolJson(FTotal = 3) + ',"detail":"caption,detailed,more_detailed"}' +
    ']}';
  WriteRunLog(logFile, FLog);
  SaveGuiResult(resFile, CDemoName, FCaptionModel, 'caption,detailed,more_detailed', FCaptionImage,
    FServiceReady, FServiceMsg, extra, logFile, shot, ResultsJson(FResults), FPassed, FTotal);
  if (FTotal > 0) and (FPassed >= FTotal) then FExitCode := 0 else FExitCode := 1;
  Close;
end;

procedure TFL2DetailLadder.TimerPollTimer(Sender: TObject);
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

procedure TFL2DetailLadder.BtnRunClick(Sender: TObject);
begin
  StartRun;
end;

procedure TFL2DetailLadder.PaintBoxHeaderPaint(Sender: TObject);
begin
  PaintCapHeader(PaintBoxHeader, 3);
end;

end.
