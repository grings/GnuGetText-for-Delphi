(* Delphi program
   VCL interface to msgfmt and msgunfmt
   based on the "dxgettext" programs by Lars B. Dybdahl

   © Dr. J. Rathlev, D-24222 Schwentinental (kontakt(a)rathlev-home.de)

   The contents of this file may be used under the terms of the
   Mozilla Public License ("MPL") or
   GNU Lesser General Public License Version 2 or later (the "LGPL")

   Software distributed under this License is distributed on an "AS IS" basis,
   WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
   the specific language governing rights and limitations under the License.

   July 2016
   Last modified: July 2023: new command line options

   Command line:
   -------------
   Calling:  ggfmt <filename> [options]
     <filename>  - Name of file to be converted
                   Default: Generate binary message catalog from textual translation description.
     /u          - Convert binary message catalog to .po file
                   Default extension of output file: .po
     /e:<ext>    - Extension of output file if other than default
   *)

unit GgFmtMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs;

type
  TfrmMain = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private-Deklarationen }
    AppOutput : TStringList;
    AppPath,
    Filename,OutExt,
    ProgramName : string;
    BackConvert : boolean;
  public
    { Public-Deklarationen }
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.dfm}

uses GnuGetText, GgtConsts, GgtUtils, ShowMessageDlg, ExtSysUtils, WinUtils,
  ExecuteApp, SelectDlg, ShowText, InitProg, StringUtils, StyleUtils;

const
  MsgFmt = 'msgfmt.exe';
  MsgUFmt = 'msgunfmt.exe';
  PoExt = '.po';
  MoExt = '.mo';

procedure TfrmMain.FormCreate(Sender: TObject);
var
  sp : string;
  i  : integer;
begin
  TranslateComponent (self);
  Caption:=_('Convert translation')+' (ggfmt '+GetProgVersion+')';
  AppPath:=ExtractFilePath(Application.ExeName);
  BackConvert:=false;
// set style for Windows dark mode
  SetDefaultStyles(DarkStyle);
  SetDisplayMode(LoadDisplayModeFromIni(CfgName,CfgSekt));
  Filename:=''; OutExt:=MoExt; OutExt:='';
  if ParamCount>0 then begin
    for i:=1 to ParamCount do begin
      sp:=ParamStr(i);
      if (sp[1]='/') or (sp[1]='-') then begin
        Delete(sp,1,1);
        if ReadOptionValue(sp,'e') then OutExt:=sp
        else if CompareOption(sp,'u') then backconvert:=true;
        end
      else if length(Filename)=0 then Filename:=sp;
      end;
    end;
  AppOutput:=TStringlist.Create;
  end;

procedure TfrmMain.FormDestroy(Sender: TObject);
begin
  AppOutput.Free;
  end;

procedure TfrmMain.FormShow(Sender: TObject);
var
  CmdLine,
  sp,se  : string;
  res,n  : integer;
begin
  if FileName.Length>0 then begin
    if FileExists(FileName) then begin
      if BackConvert then begin
        ProgramName:=MsgUFmt; se:=PoExt
        end
      else begin
        ProgramName:=MsgFmt; se:=MoExt
        end;
      if length(OutExt)>0 then se:='.'+OutExt;
      sp:=ChangeFileExt(Filename,se);
      try
        CmdLine:=MakeQuotedStr(Filename)+' -o "'+sp+'"';
        res:=StartProgram(AppPath+ProgramName,cmdline,'',AppOutput);
        if res<0 then ErrorDialog(ScreenPos,Format(_('Execution of "%s" failed: '),[ProgramName])
                         +sLineBreak+SystemErrorMessage(abs(res)))
        else if res>0 then begin
          n:=SelectOption(ScreenPos,Caption,Format(_('"%s" reports some errors, no processing has been done!'),[ProgramName]),
            mtError,[],[_('Show errors')],'',0,-1,_('OK'));
          if n=0 then ShowTextDialog.Execute(ScreenPos,Format(_('Error report from "%s"'),[ProgramName]),'',
                                 AppOutput,1,stShowModal,[sbPrint,sbSearch]);
          end
        else begin
          if BackConvert then se:=_('Binary file was converted to "%s"!')
          else se:=_('Binary file "%s" was generated!');
          InfoDialog(ScreenPos,Format(se,[ExtractFilename(sp)]));
          end;
      finally
        FreeAndNil (AppOutput);
        end;
      end
    else ErrorDialog(ScreenPos,Format(_('File not found: "%s"'),[FileName]));
    end
  else ErrorDialog(ScreenPos,_('No file specified!'));
  Close;
  end;

end.
