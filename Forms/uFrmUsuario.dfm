object frmUsuario: TfrmUsuario
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  Caption = 'Cadastro de Usuario'
  ClientHeight = 286
  ClientWidth = 504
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
    Width = 504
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
      Width = 164
      Height = 19
      Caption = 'Cadastro de Usuario'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlConteudo: TPanel
    Left = 0
    Top = 56
    Width = 504
    Height = 230
    Align = alClient
    BevelOuter = bvNone
    Caption = ''
    Padding.Left = 24
    Padding.Top = 18
    Padding.Right = 24
    Padding.Bottom = 18
    TabOrder = 1
    object lblId: TLabel
      Left = 24
      Top = 22
      Width = 11
      Height = 13
      Caption = 'ID'
    end
    object lblNome: TLabel
      Left = 112
      Top = 22
      Width = 27
      Height = 13
      Caption = 'Nome'
    end
    object lblSenha: TLabel
      Left = 24
      Top = 82
      Width = 30
      Height = 13
      Caption = 'Senha'
    end
    object lblSaldo: TLabel
      Left = 256
      Top = 82
      Width = 104
      Height = 13
      Caption = 'Saldo atual do caixa'
    end
    object edtId: TEdit
      Left = 24
      Top = 40
      Width = 72
      Height = 21
      Color = clBtnFace
      ReadOnly = True
      TabOrder = 0
      TabStop = False
    end
    object edtNome: TEdit
      Left = 112
      Top = 40
      Width = 360
      Height = 21
      TabOrder = 1
    end
    object edtSenha: TEdit
      Left = 24
      Top = 100
      Width = 216
      Height = 21
      PasswordChar = '*'
      TabOrder = 2
    end
    object edtSaldo: TEdit
      Left = 256
      Top = 100
      Width = 216
      Height = 21
      TabOrder = 3
      Text = 'R$ 0,00'
    end
    object btnNovo: TButton
      Left = 24
      Top = 160
      Width = 90
      Height = 28
      Caption = 'Novo'
      TabOrder = 4
      OnClick = btnNovoClick
    end
    object btnSalvar: TButton
      Left = 124
      Top = 160
      Width = 90
      Height = 28
      Caption = 'Salvar'
      TabOrder = 5
      OnClick = btnSalvarClick
    end
    object btnSair: TButton
      Left = 382
      Top = 160
      Width = 90
      Height = 28
      Caption = 'Sair'
      TabOrder = 6
      OnClick = btnSairClick
    end
  end
end
