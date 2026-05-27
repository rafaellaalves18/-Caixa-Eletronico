object frmAuditoriaCaixa: TfrmAuditoriaCaixa
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  Caption = 'Auditoria do Caixa'
  ClientHeight = 500
  ClientWidth = 960
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 960
    Height = 56
    Align = alTop
    BevelOuter = bvNone
    Caption = ''
    Color = clWhite
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 24
      Top = 17
      Width = 151
      Height = 19
      Caption = 'Auditoria do Caixa'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlAcoes: TPanel
    Left = 0
    Top = 56
    Width = 960
    Height = 58
    Align = alTop
    BevelOuter = bvNone
    Caption = ''
    Padding.Left = 24
    Padding.Top = 14
    Padding.Right = 24
    Padding.Bottom = 14
    TabOrder = 1
    object btnAtualizar: TButton
      Left = 24
      Top = 15
      Width = 90
      Height = 28
      Caption = 'Atualizar'
      TabOrder = 0
      OnClick = btnAtualizarClick
    end
    object btnFechar: TButton
      Left = 846
      Top = 15
      Width = 90
      Height = 28
      Caption = 'Fechar'
      TabOrder = 1
      OnClick = btnFecharClick
    end
  end
  object grdAuditoria: TStringGrid
    Left = 0
    Top = 114
    Width = 960
    Height = 386
    Align = alClient
    ColCount = 8
    DefaultRowHeight = 24
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
    TabOrder = 2
  end
end
