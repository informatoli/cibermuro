object MainForm: TMainForm
  Left = 0
  Top = 0
  Caption = 'CIBERMURO 0.1 | Seguridad digital pr'#225'ctica'
  ClientHeight = 650
  ClientWidth = 960
  Color = clWhite
  Constraints.MinHeight = 640
  Constraints.MinWidth = 950
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -15
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCloseQuery = FormCloseQuery
  PixelsPerInch = 96
  TextHeight = 20
  object Header: TPanel
    Left = 0
    Top = 0
    Width = 960
    Height = 110
    Align = alTop
    BevelOuter = bvNone
    Color = 4135197
    ParentBackground = False
    TabOrder = 0
    object TitleLabel: TLabel
      Left = 24
      Top = 14
      Width = 230
      Height = 40
      Caption = 'CIBERMURO'
      Font.Color = clWhite
      Font.Height = -32
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object SubtitleLabel: TLabel
      Left = 26
      Top = 64
      Width = 700
      Height = 20
      Caption = 'Comprueba '#183' Entiende '#183' Protege | Comprobaciones locales de solo lectura'
      Font.Color = clWhite
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
  end
  object Actions: TPanel
    Left = 0
    Top = 110
    Width = 960
    Height = 106
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object ScanButton: TButton
      Left = 20
      Top = 14
      Width = 180
      Height = 40
      Caption = 'ANALIZAR MI PC'
      TabOrder = 0
      OnClick = ScanButtonClick
    end
    object ExportButton: TButton
      Left = 212
      Top = 14
      Width = 160
      Height = 40
      Caption = 'Guardar informe'
      Enabled = False
      TabOrder = 1
      OnClick = ExportButtonClick
    end
    object SecurityButton: TButton
      Left = 384
      Top = 14
      Width = 185
      Height = 40
      Caption = 'Seguridad de Windows'
      TabOrder = 2
      OnClick = SecurityButtonClick
    end
    object UpdateButton: TButton
      Left = 581
      Top = 14
      Width = 160
      Height = 40
      Caption = 'Windows Update'
      TabOrder = 3
      OnClick = UpdateButtonClick
    end
    object WebButton: TButton
      Left = 753
      Top = 14
      Width = 160
      Height = 40
      Caption = 'Gu'#237'as CIBERMURO'
      TabOrder = 4
      OnClick = WebButtonClick
    end
    object StatusLabel: TLabel
      Left = 20
      Top = 70
      Width = 850
      Height = 20
      AutoSize = False
      Caption = 'Pulse Analizar mi PC. Seleccione un resultado para consultar su explicaci'#243'n.'
    end
  end
  object ResultsView: TListView
    Left = 0
    Top = 216
    Width = 960
    Height = 220
    Align = alClient
    Columns = <
      item
        Caption = 'Comprobaci'#243'n'
        Width = 420
      end
      item
        Caption = 'Estado'
        Width = 280
      end>
    HideSelection = False
    ReadOnly = True
    RowSelect = True
    TabOrder = 2
    ViewStyle = vsReport
    OnSelectItem = ResultsViewSelectItem
  end
  object Details: TMemo
    Left = 0
    Top = 436
    Width = 960
    Height = 214
    Align = alBottom
    Lines.Strings = (
      'Se comprueban tres perfiles de firewall, Defender, UAC y los permisos de esta aplicaci'#243'n.'
      ''
      'Windows Update se abre para revisi'#243'n manual. No se comprueban actualizaciones pendientes.'
      ''
      'Un resultado correcto no garantiza que el equipo est'#233' libre de amenazas.')
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 3
  end
  object SaveDialog: TSaveDialog
    DefaultExt = 'txt'
    Filter = 'Informe de texto (*.txt)|*.txt'
    Options = [ofOverwritePrompt, ofHideReadOnly, ofPathMustExist, ofEnableSizing]
    Left = 824
    Top = 540
  end
end
