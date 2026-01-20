#include <GUIConstantsEx.au3>
#include <MsgBoxConstants.au3>
#include <File.au3>
#include <StaticConstants.au3>
#include <WindowsConstants.au3>
#include ".\Includes\au3\GuiFlatButton.au3"

Opt("GUIOnEventMode", 1)
Opt("GUIResizeMode", $GUI_DOCKLEFT+$GUI_DOCKRIGHT+$GUI_DOCKTOP+$GUI_DOCKBOTTOM)

Local $Form
Local $aColorsEx = [0x000000, 0xC7302D, 0xFFFFFF, _    ; normal    : Background, Text, Border
					0x000000, 0xC7302D, 0xFFFFFF, _    ; focus     : Background, Text, Border
					0xC7302D, 0X000000, 0XFFFFFF, _    ; hover     : Background, Text, Border
					0XFFFFFF, 0X000000, 0X000000]      ; selected  : Background, Text, Border


Local $Legendary = ".\Includes\bin\legendary.exe"


If Not FileExists(@UserProfileDir & "/.config/legendary/user.json") Then
	ShellExecuteWait($Legendary, 'auth', '', 'runas', @SW_SHOW)
	waitForExistFile(@UserProfileDir & "/.config/legendary/user.json",60000)
EndIf

If Not _FindStringInFile(@UserProfileDir & "/.config/legendary/installed.json", "Sugar") Then
	$BasePath = GetInstallFolder()
	ShellExecuteWait($Legendary, 'install Sugar --base-path ' & Chr(34) & $BasePath & Chr(34) & ' --force --yes', '', 'runas', @SW_SHOW)
EndIf

$Form = GUICreate("Rocket Launcher", 220,280, -1, -1, BitOR($WS_MINIMIZEBOX,$WS_POPUP,$WS_GROUP))
GUISetBkColor(0xC7302D)
GUISetOnEvent($GUI_EVENT_CLOSE, "ExitClick")	
_GUIROUNDCORNERS($Form, 0, 0, 15, 15)
GuiFlatButton_SetDefaultColorsEx($aColorsEx)
Local $Play = GuiFlatButton_Create("Play",20,20,180,40)
GUICtrlSetFont(-1, 20, 700, 0, "ROG LyonsType")
GUICtrlSetOnEvent(-1, "PlayClick")
Local $Update = GuiFlatButton_Create("Update",20,70,180,40)
GUICtrlSetFont(-1, 20, 700, 0, "ROG LyonsType")
GUICtrlSetOnEvent(-1, "UpdateClick")
Local $Repair = GuiFlatButton_Create("Repair",20,120,180,40)
GUICtrlSetFont(-1, 20, 700, 0, "ROG LyonsType")
GUICtrlSetOnEvent(-1, "RepairClick")
Local $Verify = GuiFlatButton_Create("Verify",20,170,180,40)
GUICtrlSetFont(-1, 20, 700, 0, "ROG LyonsType")
GUICtrlSetOnEvent(-1, "VerifyClick")
Local $Exit = GuiFlatButton_Create("Exit",20,220,180,40)
GUICtrlSetFont(-1, 20, 700, 0, "ROG LyonsType")
GUICtrlSetOnEvent(-1, "ExitClick")
DllCall("user32.dll", "int", "AnimateWindow", "hwnd", $Form, "int", 1333, "long", 0x00040010)
GUISetState(@SW_SHOW, $Form)

While 1
	$NMSG = GUIGetMsg()
	Switch $NMSG
		Case $GUI_EVENT_CLOSE, $Exit
			ExitClick()
		Case $Play
			PlayClick()
		Case $Repair
			RepairClick()
		Case $Verify
			VerifyClick()
		Case $Update
			UpdateClick()
	EndSwitch
	Sleep(15)
WEnd

Func PlayClick()
	ShellExecute($Legendary, 'launch Sugar --yes --set-defaults "-NOSPLASH -high -USEALLAVAILABLECORES -nomovie -nomansky -AllowBackgroundAudio -malloc=system"', '', 'runas', @SW_HIDE)
	ExitClick()
EndFunc

Func UpdateClick()
	ShellExecute($Legendary, 'install Sugar --update-only --force --yes', '', 'runas', @SW_SHOW)
EndFunc

Func RepairClick()
	ShellExecute($Legendary, 'install Sugar --repair --force --yes', '', 'runas', @SW_SHOW)
EndFunc

Func VerifyClick()
	ShellExecute($Legendary, 'verify Sugar --yes', '', 'runas', @SW_SHOW)
EndFunc

Func ExitClick()
	DllCall("user32.dll", "int", "AnimateWindow", "hwnd", $Form, "int", 1333, "long", 0x00050010)
	GUIDelete($Form)
	Exit
EndFunc

Func waitForExistFile($sPath, $iTimeOut)
   $sBegin = TimerInit()
   While TimerDiff($sBegin) < $iTimeOut
        If FileExists($sPath) then 
            Return True
         Else
            ContinueLoop
        EndIf
        Return false
   WEnd
EndFunc

Func _getDOSOutput($command)
	Local $text = '', $pid = Run($command, '', @SW_HIDE, 2 + 4)
	While 1
		$text &= StdoutRead($pid, False, False)
		If @error Then ExitLoop
	WEnd
	Return StringStripWS($text, $str_stripleading + $str_striptrailing + $str_stripspaces)
EndFunc


Func GetInstallFolder()
    Local $sFileSelectFolder = FileSelectFolder("Select folder to install Rocket League", "")
    If @error Then
        MsgBox($MB_SYSTEMMODAL, "", "No folder was selected.")
		ExitClick()
    Else
        $BasePath = $sFileSelectFolder)
    EndIf
	Return $BasePath
EndFunc

Func _GuiRoundCorners($h_win, $i_x1, $i_y1, $i_x3, $i_y3)
   Dim $pos, $ret, $ret2
   $pos = WinGetPos($h_win)
   $ret = DllCall("gdi32.dll", "long", "CreateRoundRectRgn", "long", $i_x1, "long", $i_y1, "long", $pos[2], "long", $pos[3], "long", $i_x3, "long", $i_y3)
   If $ret[0] Then
      $ret2 = DllCall("user32.dll", "long", "SetWindowRgn", "hwnd", $h_win, "long", $ret[0], "int", 1)
      If $ret2[0] Then
         Return 1
      Else
         Return 0
      EndIf
   Else
      Return 0
   EndIf
EndFunc

Func _FindStringInFile($sFilePath, $sSearchString)
    Local $hFileOpen = FileOpen($sFilePath, $FO_READ)
    If $hFileOpen = -1 Then
        Return False
    EndIf
    Local $sFileRead = FileRead($hFileOpen)
    Local $iPosition = StringInStr($sFileRead, $sSearchString)
    Return $iPosition
EndFunc