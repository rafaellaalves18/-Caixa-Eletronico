object frmCaixa: TfrmCaixa
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  Caption = 'Contagem de Cedulas e Moedas'
  ClientHeight = 486
  ClientWidth = 760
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
    Width = 760
    Height = 64
    Align = alTop
    BevelOuter = bvNone
    Caption = ''
    Color = clWhite
    ParentBackground = False
    TabOrder = 0
    object lblUsuario: TLabel
      Left = 24
      Top = 12
      Width = 97
      Height = 16
      Caption = 'Usuario: -'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblStatus: TLabel
      Left = 24
      Top = 36
      Width = 119
      Height = 13
      Caption = 'Caixa ainda nao aberto'
    end
  end
  object pnlAcoes: TPanel
    Left = 0
    Top = 64
    Width = 760
    Height = 82
    Align = alTop
    BevelOuter = bvNone
    Caption = ''
    Padding.Left = 24
    Padding.Top = 12
    Padding.Right = 24
    Padding.Bottom = 12
    TabOrder = 1
    object lblValor: TLabel
      Left = 24
      Top = 14
      Width = 24
      Height = 13
      Caption = 'Valor'
    end
    object edtValor: TEdit
      Left = 24
      Top = 32
      Width = 128
      Height = 21
      TabOrder = 0
    end
    object btnAbertura: TButton
      Left = 170
      Top = 29
      Width = 112
      Height = 28
      Caption = 'Abertura de Caixa'
      TabOrder = 1
      OnClick = btnAberturaClick
    end
    object btnInserir: TButton
      Left = 292
      Top = 29
      Width = 82
      Height = 28
      Caption = 'Inserir'
      TabOrder = 2
      OnClick = btnInserirClick
    end
    object btnRemover: TButton
      Left = 384
      Top = 29
      Width = 82
      Height = 28
      Caption = 'Remover'
      TabOrder = 3
      OnClick = btnRemoverClick
    end
    object btnSacar: TButton
      Left = 476
      Top = 29
      Width = 82
      Height = 28
      Caption = 'Sacar'
      TabOrder = 4
      OnClick = btnSacarClick
    end
    object btnSair: TButton
      Left = 654
      Top = 29
      Width = 82
      Height = 28
      Caption = 'Sair'
      TabOrder = 5
      OnClick = btnSairClick
    end
  end
  object grdDenominacoes: TStringGrid
    Left = 0
    Top = 146
    Width = 760
    Height = 290
    Align = alClient
    ColCount = 4
    DefaultRowHeight = 24
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
    TabOrder = 2
  end
  object pnlRodape: TPanel
    Left = 0
    Top = 436
    Width = 760
    Height = 50
    Align = alBottom
    BevelOuter = bvNone
    Caption = ''
    Color = clWhite
    ParentBackground = False
    TabOrder = 3
    object lblSaldoTotal: TLabel
      Left = 520
      Top = 17
      Width = 54
      Height = 13
      Caption = 'Saldo total'
    end
    object edtSaldoTotal: TEdit
      Left = 590
      Top = 14
      Width = 146
      Height = 21
      ReadOnly = True
      TabOrder = 0
      Text = 'R$ 0,00'
    end
  end
end
