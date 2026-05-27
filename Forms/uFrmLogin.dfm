object frmLogin: TfrmLogin
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  Caption = 'Login'
  ClientHeight = 236
  ClientWidth = 396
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
    Width = 396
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
      Width = 170
      Height = 19
      Caption = 'Acesso ao Sistema'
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
    Width = 396
    Height = 180
    Align = alClient
    BevelOuter = bvNone
    Caption = ''
    Padding.Left = 24
    Padding.Top = 18
    Padding.Right = 24
    Padding.Bottom = 18
    TabOrder = 1
    object lblUsuario: TLabel
      Left = 24
      Top = 22
      Width = 39
      Height = 13
      Caption = 'Usuario'
    end
    object lblSenha: TLabel
      Left = 24
      Top = 82
      Width = 30
      Height = 13
      Caption = 'Senha'
    end
    object edtUsuario: TEdit
      Left = 24
      Top = 40
      Width = 348
      Height = 21
      TabOrder = 0
    end
    object edtSenha: TEdit
      Left = 24
      Top = 100
      Width = 348
      Height = 21
      PasswordChar = '*'
      TabOrder = 1
    end
    object btnEntrar: TButton
      Left = 174
      Top = 138
      Width = 90
      Height = 28
      Caption = 'Entrar'
      Default = True
      TabOrder = 2
      OnClick = btnEntrarClick
    end
    object btnSair: TButton
      Left = 282
      Top = 138
      Width = 90
      Height = 28
      Caption = 'Sair'
      TabOrder = 3
      OnClick = btnSairClick
    end
  end
end
