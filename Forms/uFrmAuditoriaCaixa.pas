unit uFrmAuditoriaCaixa;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Grids,
  uAuditoriaCaixaService;

type
  TfrmAuditoriaCaixa = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    pnlAcoes: TPanel;
    btnAtualizar: TButton;
    btnFechar: TButton;
    grdAuditoria: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnAtualizarClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
  private
    FAuditoriaCaixaService: TAuditoriaCaixaService;
    procedure ConfigurarGrid;
    procedure LimparGrid;
    procedure CarregarAuditoria;
  public
  end;

var
  frmAuditoriaCaixa: TfrmAuditoriaCaixa;

implementation

uses
  System.Generics.Collections,
  uAuditoriaCaixa,
  uMoedaUtils;

{$R *.dfm}

procedure TfrmAuditoriaCaixa.FormCreate(Sender: TObject);
begin
  FAuditoriaCaixaService := TAuditoriaCaixaService.Create;
  ConfigurarGrid;
  CarregarAuditoria;
end;

procedure TfrmAuditoriaCaixa.FormDestroy(Sender: TObject);
begin
  FAuditoriaCaixaService.Free;
end;

procedure TfrmAuditoriaCaixa.ConfigurarGrid;
begin
  grdAuditoria.ColCount := 8;
  if grdAuditoria.RowCount < 2 then
    grdAuditoria.RowCount := 2;

  grdAuditoria.FixedRows := 1;
  grdAuditoria.Options := grdAuditoria.Options + [goRowSelect] - [goEditing];

  grdAuditoria.Cells[0, 0] := 'Data';
  grdAuditoria.Cells[1, 0] := 'Usuario';
  grdAuditoria.Cells[2, 0] := 'Nome';
  grdAuditoria.Cells[3, 0] := 'Caixa';
  grdAuditoria.Cells[4, 0] := 'Evento';
  grdAuditoria.Cells[5, 0] := 'Descricao';
  grdAuditoria.Cells[6, 0] := 'Valor';
  grdAuditoria.Cells[7, 0] := 'ID';

  grdAuditoria.ColWidths[0] := 130;
  grdAuditoria.ColWidths[1] := 70;
  grdAuditoria.ColWidths[2] := 130;
  grdAuditoria.ColWidths[3] := 70;
  grdAuditoria.ColWidths[4] := 150;
  grdAuditoria.ColWidths[5] := 300;
  grdAuditoria.ColWidths[6] := 90;
  grdAuditoria.ColWidths[7] := 60;
end;

procedure TfrmAuditoriaCaixa.LimparGrid;
var
  Coluna: Integer;
  Linha: Integer;
begin
  for Linha := 1 to grdAuditoria.RowCount - 1 do
    for Coluna := 0 to grdAuditoria.ColCount - 1 do
      grdAuditoria.Cells[Coluna, Linha] := '';
end;

procedure TfrmAuditoriaCaixa.CarregarAuditoria;
var
  Eventos: TObjectList<TAuditoriaCaixa>;
  Indice: Integer;
  Linha: Integer;
begin
  Eventos := FAuditoriaCaixaService.ListarUltimosEventos;
  try
    if Eventos.Count = 0 then
      grdAuditoria.RowCount := 2
    else
      grdAuditoria.RowCount := Eventos.Count + 1;

    ConfigurarGrid;
    LimparGrid;

    for Indice := 0 to Eventos.Count - 1 do
    begin
      Linha := Indice + 1;
      grdAuditoria.Cells[0, Linha] := FormatDateTime('dd/mm/yyyy hh:nn:ss',
        Eventos[Indice].DataEvento);
      grdAuditoria.Cells[1, Linha] := IntToStr(Eventos[Indice].UsuarioId);
      grdAuditoria.Cells[2, Linha] := Eventos[Indice].UsuarioNome;

      if Eventos[Indice].CaixaId > 0 then
        grdAuditoria.Cells[3, Linha] := IntToStr(Eventos[Indice].CaixaId)
      else
        grdAuditoria.Cells[3, Linha] := '';

      grdAuditoria.Cells[4, Linha] := Eventos[Indice].Evento;
      grdAuditoria.Cells[5, Linha] := Eventos[Indice].Descricao;
      grdAuditoria.Cells[6, Linha] := MoedaParaTexto(Eventos[Indice].Valor);
      grdAuditoria.Cells[7, Linha] := IntToStr(Eventos[Indice].Id);
    end;
  finally
    Eventos.Free;
  end;
end;

procedure TfrmAuditoriaCaixa.btnAtualizarClick(Sender: TObject);
begin
  try
    CarregarAuditoria;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TfrmAuditoriaCaixa.btnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
