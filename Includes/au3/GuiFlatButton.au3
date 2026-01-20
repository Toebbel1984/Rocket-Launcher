#include-once
#include <ButtonConstants.au3>
#include <GUIConstantsEx.au3>
#include <WinAPI.au3>
#include <WindowsConstants.au3>
OnAutoItExitRegister("GuiFlatButton_Exit")
Global Const $BS_TOOLBUTTON = 4096
Global Const $DST_ICON = 0x03
Global Const $DST_BITMAP = 0x04
Global Const $DSS_NORMAL = 0x00
Global Const $DSS_UNION = 0x10
Global Const $DSS_DISABLED = 0x20
Global Const $DSS_MONO = 0x80
Global $aGuiFlatButton[1][24]
$aGuiFlatButton[0][0] = 0
$aGuiFlatButton[0][1] = DllCallbackRegister("GuiFlatButton_ButtonHandler", "lresult", "hwnd;uint;wparam;lparam;uint_ptr;dword_ptr")
$aGuiFlatButton[0][2] = DllCallbackRegister("GuiFlatButton_ChildHandler", "lresult", "hwnd;uint;wparam;lparam;uint_ptr;dword_ptr")
Func GuiFlatButton_Create($sText, $x, $y, $w = -1, $h = -1, $style = 0)
	If Not IsArray($aGuiFlatButton[0][3]) Then
		Local $aColors[12] = [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1]
		$aGuiFlatButton[0][3] = $aColors
	EndIf
	Local $parentHWND = GuiFlatButton_getParent()
	Local $aCalcSize = GuiFlatButton_getSize($sText)
	If $x == Default Or $x == -1 Then
		$x = $aCalcSize[0]
	EndIf
	If $y == Default Or $y == -1 Then
		$y = $aCalcSize[1]
	EndIf
	If $w == Default Or $w == -1 Then
		$w = $aCalcSize[2]
	EndIf
	If $h == Default Or $h == -1 Then
		$h = $aCalcSize[3]
	EndIf
	Local $childHWND = GUICreate("", $w, $h, $x, $y, BitOR($WS_CHILD, $WS_CLIPSIBLINGS), $WS_EX_CONTROLPARENT, $parentHWND)
	_WinAPI_SetWindowPos($childHWND, $HWND_TOP, 0, 0, 0, 0, BitOR($SWP_NOMOVE, $SWP_NOSIZE))
	GUISetState(@SW_SHOWNOACTIVATE)
	Local $buttonID = GUICtrlCreateButton("", 0, 0, $w, $h)
	GUICtrlSetStyle($buttonID, BitOR($WS_TABSTOP, $BS_NOTIFY, $BS_OWNERDRAW))
	GUICtrlSetData($buttonID, $sText)
	Local $idIndex = GuiFlatButton_FindControlId($buttonID)
	If $idIndex <> -1 Then
		GuiFlatButton_Remove($idIndex)
	EndIf
	Local $iIndex = 0
	For $i = 1 To $aGuiFlatButton[0][0]
		If $aGuiFlatButton[$i][0] == 0 Then
			$iIndex = $i
			ExitLoop
		EndIf
	Next
	If $iIndex == 0 Then
		$aGuiFlatButton[0][0] += 1
		ReDim $aGuiFlatButton[$aGuiFlatButton[0][0] + 1][UBound($aGuiFlatButton, 2)]
	EndIf
	$aGuiFlatButton[$i][0] = $i
	$aGuiFlatButton[$i][4] = False
	$aGuiFlatButton[$i][17] = $sText
	Local $aColors = $aGuiFlatButton[0][3]
	For $j = 5 To 16
		$aGuiFlatButton[$i][$j] = $aColors[$j - 5]
	Next
	$aGuiFlatButton[$i][18] = Null
	$aGuiFlatButton[$i][19] = Null
	$aGuiFlatButton[$i][20] = $style
	$aGuiFlatButton[$i][21] = $x
	$aGuiFlatButton[$i][22] = $y
	$aGuiFlatButton[$i][23] = False
	$aGuiFlatButton[$i][1] = $buttonID
	$aGuiFlatButton[$i][2] = DllCallbackGetPtr($aGuiFlatButton[0][1])
	DllCall("comctl32.dll", "bool", "SetWindowSubclass", "hwnd", GUICtrlGetHandle($aGuiFlatButton[$i][1]), "ptr", $aGuiFlatButton[$i][2], "uint_ptr", $i, "dword_ptr", 0)
	$aGuiFlatButton[$i][3] = DllCallbackGetPtr($aGuiFlatButton[0][2])
	DllCall("comctl32.dll", "bool", "SetWindowSubclass", "hwnd", $childHWND, "ptr", $aGuiFlatButton[$i][3], "uint_ptr", $i, "dword_ptr", 0)
	_WinAPI_InvalidateRect($childHWND)
	GUISwitch($parentHWND)
	If GUICtrlGetState($aGuiFlatButton[$i][1]) == $GUI_FOCUS Then GUICtrlSetState($aGuiFlatButton[$i][1], $GUI_FOCUS)
	Return $aGuiFlatButton[$i][1]
EndFunc   ;==>GuiFlatButton_Create
Func GuiFlatButton_Remove($ControlIndex)
	For $j = 0 To UBound($aGuiFlatButton, 2) - 1
		$aGuiFlatButton[$ControlIndex][$j] = 0
	Next
	Return 1
EndFunc   ;==>GuiFlatButton_Remove
Func GuiFlatButton_Read($controlID)
	If Not $aGuiFlatButton[0][0] Then Return 0
	$controlID = GuiFlatButton_prevControlId($controlID)
	Local $sText = GUICtrlRead($controlID)
	Return $sText
EndFunc   ;==>GuiFlatButton_Read
Func GuiFlatButton_SetData($controlID, $sText)
	If Not $aGuiFlatButton[0][0] Then Return 0
	$controlID = GuiFlatButton_prevControlId($controlID)
	Local $ControlIndex = GuiFlatButton_FindControlId($controlID)
	If $ControlIndex = -1 Then Return -1
	GUICtrlSetData($controlID, $sText)
	$aGuiFlatButton[$ControlIndex][17] = $sText
	_WinAPI_InvalidateRect(GUICtrlGetHandle($controlID), False)
	Return 1
EndFunc   ;==>GuiFlatButton_SetData
Func GuiFlatButton_SetBkColor($controlID, $color)
	If Not $aGuiFlatButton[0][0] Then Return 0
	$controlID = GuiFlatButton_prevControlId($controlID)
	Local $ControlIndex = GuiFlatButton_FindControlId($controlID)
	If $ControlIndex = -1 Then Return -1
	If $color == Default Or $color == -1 Then
		$aGuiFlatButton[$ControlIndex][5] = -1
	Else
		$aGuiFlatButton[$ControlIndex][5] = _WinAPI_SwitchColor($color)
	EndIf
	_WinAPI_InvalidateRect(GUICtrlGetHandle($controlID))
	Return 1
EndFunc   ;==>GuiFlatButton_SetBkColor
Func GuiFlatButton_SetColor($controlID, $color)
	If Not $aGuiFlatButton[0][0] Then Return 0
	$controlID = GuiFlatButton_prevControlId($controlID)
	Local $ControlIndex = GuiFlatButton_FindControlId($controlID)
	If $ControlIndex = -1 Then Return -1
	If $color == Default Or $color == -1 Then
		$aGuiFlatButton[$ControlIndex][6] = -1
	Else
		$aGuiFlatButton[$ControlIndex][6] = _WinAPI_SwitchColor($color)
	EndIf
	_WinAPI_InvalidateRect(GUICtrlGetHandle($controlID))
	Return 1
EndFunc   ;==>GuiFlatButton_SetColor
Func GuiFlatButton_SetColors($controlID, $bkColor = -1, $foreColor = -1, $borderColor = -1)
	If Not $aGuiFlatButton[0][0] Then Return 0
	$controlID = GuiFlatButton_prevControlId($controlID)
	Local $ControlIndex = GuiFlatButton_FindControlId($controlID)
	If $ControlIndex = -1 Then Return -1
	If $bkColor == Default Or $bkColor == -1 Then
		$aGuiFlatButton[$ControlIndex][5] = -1
	Else
		$aGuiFlatButton[$ControlIndex][5] = _WinAPI_SwitchColor($bkColor)
	EndIf
	If $foreColor == Default Or $foreColor == -1 Then
		$aGuiFlatButton[$ControlIndex][6] = -1
	Else
		$aGuiFlatButton[$ControlIndex][6] = _WinAPI_SwitchColor($foreColor)
	EndIf
	If $borderColor == Default Or $borderColor == -1 Then
		$aGuiFlatButton[$ControlIndex][7] = -1
	ElseIf $borderColor == $GUI_BKCOLOR_TRANSPARENT Then
		$aGuiFlatButton[$ControlIndex][7] = -2
	Else
		$aGuiFlatButton[$ControlIndex][7] = _WinAPI_SwitchColor($borderColor)
	EndIf
	For $j = 8 To 16
		$aGuiFlatButton[$ControlIndex][$j] = -1
	Next
	_WinAPI_InvalidateRect(GUICtrlGetHandle($controlID))
	Return 1
EndFunc   ;==>GuiFlatButton_SetColors
Func GuiFlatButton_SetColorsEx($controlID, ByRef $aClrs)
	If Not $aGuiFlatButton[0][0] Then Return 0
	$controlID = GuiFlatButton_prevControlId($controlID)
	Local $ControlIndex = GuiFlatButton_FindControlId($controlID)
	If $ControlIndex = -1 Then Return -1
	If IsArray($aClrs) Then
		If UBound($aClrs) == 12 Then
			Local $ret = GuiFlatButton_SetColors($controlID, $aClrs[0], $aClrs[1], $aClrs[2])
			If $ret == 0 Then Return 0
			For $j = 3 To UBound($aClrs) - 1
				If $aClrs[$j] == Default Or $aClrs[$j] == -1 Then
					$aGuiFlatButton[$ControlIndex][$j + 5] = -1
				ElseIf $aClrs[$j] == $GUI_BKCOLOR_TRANSPARENT Then
					$aGuiFlatButton[$ControlIndex][$j + 5] = -2
				Else
					$aGuiFlatButton[$ControlIndex][$j + 5] = _WinAPI_SwitchColor($aClrs[$j])
				EndIf
			Next
		Else
			Return 0
		EndIf
	Else
		Return 0
	EndIf
	_WinAPI_InvalidateRect(GUICtrlGetHandle($controlID))
	Return 1
EndFunc   ;==>GuiFlatButton_SetColorsEx
Func GuiFlatButton_SetDefaultColors($bkColor = -1, $foreColor = -1, $borderColor = -1)
	Local $aColors[12] = [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1]
	If Not IsArray($aGuiFlatButton[0][3]) Then
		$aGuiFlatButton[0][3] = $aColors
	Else
		$aColors = $aGuiFlatButton[0][3]
	EndIf
	If $bkColor <> Default And $bkColor <> -1 Then
		$aColors[0] = _WinAPI_SwitchColor($bkColor)
	EndIf
	If $foreColor <> Default And $foreColor <> -1 Then
		$aColors[1] = _WinAPI_SwitchColor($foreColor)
	EndIf
	If $borderColor <> Default And $borderColor <> -1 Then
		If $borderColor == $GUI_BKCOLOR_TRANSPARENT Then
			$aColors[2] = -2
		Else
			$aColors[2] = _WinAPI_SwitchColor($borderColor)
		EndIf
	EndIf
	$aGuiFlatButton[0][3] = $aColors
	Return 1
EndFunc   ;==>GuiFlatButton_SetDefaultColors
Func GuiFlatButton_SetDefaultColorsEx(ByRef $aClrs)
	If IsArray($aClrs) Then
		If UBound($aClrs) == 12 Then
			Local $ret = GuiFlatButton_SetDefaultColors($aClrs[0], $aClrs[1], $aClrs[2])
			If $ret == 0 Then Return -3
			Local $aColors = $aGuiFlatButton[0][3]
			For $j = 3 To UBound($aClrs) - 1
				If $aClrs[$j] == Default Or $aClrs[$j] == -1 Then
					$aColors[$j] = -1
				ElseIf $aClrs[$j] == $GUI_BKCOLOR_TRANSPARENT Then
					$aColors[$j] = -2
				Else
					$aColors[$j] = _WinAPI_SwitchColor($aClrs[$j])
				EndIf
			Next
		Else
			Return -2
		EndIf
	Else
		Return -1
	EndIf
	$aGuiFlatButton[0][3] = $aColors
	Return 1
EndFunc   ;==>GuiFlatButton_SetDefaultColorsEx
Func GuiFlatButton_GetState($controlID)
	If Not $aGuiFlatButton[0][0] Then Return 0
	$controlID = GuiFlatButton_prevControlId($controlID)
	Local $ctrlState
	$ctrlState = GUICtrlGetState($controlID)
	Return $ctrlState
EndFunc   ;==>GuiFlatButton_GetState
Func GuiFlatButton_SetState($controlID, $state)
	If Not $aGuiFlatButton[0][0] Then Return 0
	$controlID = GuiFlatButton_prevControlId($controlID)
	Local $ControlIndex = GuiFlatButton_FindControlId($controlID)
	If $ControlIndex = -1 Then Return -1
	Local $bHide, $bShow, $newState, $SW_State
	$bHide = BitAND($state, $GUI_HIDE) = $GUI_HIDE
	$bShow = BitAND($state, $GUI_SHOW) = $GUI_SHOW
	If $bHide Or $bShow Then
		If $bHide Then
			$SW_State = @SW_HIDE
		ElseIf $bShow Then
			$SW_State = @SW_SHOWNOACTIVATE
		EndIf
		Local $controlHWND, $childHWND, $parentHWND
		$controlHWND = GUICtrlGetHandle($aGuiFlatButton[$ControlIndex][1])
		$childHWND = _WinAPI_GetParent($controlHWND)
		$parentHWND = _WinAPI_GetParent($childHWND)
		GUISetState($SW_State, $childHWND)
		GUISwitch($parentHWND)
	EndIf
	GUICtrlSetState($controlID, $state)
	Return 1
EndFunc   ;==>GuiFlatButton_SetState
Func GuiFlatButton_Delete($controlID, $isDestroy = False)
	If Not $aGuiFlatButton[0][0] Then Return 0
	$controlID = GuiFlatButton_prevControlId($controlID)
	Local $ControlIndex = GuiFlatButton_FindControlId($controlID)
	If $ControlIndex = -1 Then Return -1
	Local $controlHWND, $childHWND, $parentHWND
	$controlHWND = GUICtrlGetHandle($aGuiFlatButton[$ControlIndex][1])
	$childHWND = _WinAPI_GetParent($controlHWND)
	$parentHWND = _WinAPI_GetParent($childHWND)
	If $parentHWND <> 0 Then
		DllCall("comctl32.dll", "bool", "RemoveWindowSubclass", "hwnd", $controlHWND, "ptr", $aGuiFlatButton[$ControlIndex][2], "uint_ptr", $ControlIndex)
		If $childHWND <> 0 Then
			DllCall("comctl32.dll", "bool", "RemoveWindowSubclass", "hwnd", $childHWND, "ptr", $aGuiFlatButton[$ControlIndex][3], "uint_ptr", $ControlIndex)
		EndIf
		If Not $isDestroy Then
			GUIDelete($childHWND)
		EndIf
		GUISwitch($parentHWND)
	EndIf
	For $j = 0 To UBound($aGuiFlatButton, 2) - 1
		$aGuiFlatButton[$ControlIndex][$j] = 0
	Next
	Return 1
EndFunc   ;==>GuiFlatButton_Delete
Func GuiFlatButton_SetPos($controlID, $iLeft, $iTop = Default, $iWidth = Default, $iHeight = Default)
	If Not $aGuiFlatButton[0][0] Then Return 0
	$controlID = GuiFlatButton_prevControlId($controlID)
	Local $ControlIndex = GuiFlatButton_FindControlId($controlID)
	If $ControlIndex = -1 Then Return -1
	Local $controlHWND, $childHWND, $parentHWND
	$controlHWND = GUICtrlGetHandle($aGuiFlatButton[$ControlIndex][1])
	$childHWND = _WinAPI_GetParent($controlHWND)
	$aGuiFlatButton[$ControlIndex][23] = True
	WinMove($childHWND, "", $iLeft, $iTop, $iWidth, $iHeight)
	GUICtrlSetPos($aGuiFlatButton[$ControlIndex][1], 0, 0, $iWidth, $iHeight)
	$aGuiFlatButton[$ControlIndex][21] = $iLeft
	$aGuiFlatButton[$ControlIndex][22] = $iTop
	$aGuiFlatButton[$ControlIndex][23] = False
	Return 1
EndFunc   ;==>GuiFlatButton_SetPos
Func GuiFlatButton_GetPos($controlID)
	If Not $aGuiFlatButton[0][0] Then Return 0
	$controlID = GuiFlatButton_prevControlId($controlID)
	For $i = 1 To $aGuiFlatButton[0][0]
		If Not $aGuiFlatButton[$i][0] Then ContinueLoop
		If $aGuiFlatButton[$i][1] == $controlID Then
			Local $controlHWND, $childHWND, $parentHWND, $aWinPos
			$controlHWND = GUICtrlGetHandle($aGuiFlatButton[$i][1])
			$childHWND = _WinAPI_GetParent($controlHWND)
			$aWinPos = WinGetPos($childHWND)
			ExitLoop
		EndIf
	Next
	If IsArray($aWinPos) Then
		Return $aWinPos
	Else
		Return -1
	EndIf
EndFunc   ;==>GuiFlatButton_GetPos
Func GuiFlatButton_ButtonHandler($hwnd, $iMsg, $wParam, $lParam, $idx, $pData)
	If $iMsg <> $WM_MOUSEMOVE And $iMsg <> $WM_MOUSELEAVE And $iMsg <> $WM_LBUTTONDBLCLK And $iMsg <> $BM_SETIMAGE And $iMsg <> $WM_ERASEBKGND Then Return DllCall("comctl32.dll", "lresult", "DefSubclassProc", "hwnd", $hwnd, "uint", $iMsg, "wparam", $wParam, "lparam", $lParam)[0]
	Local $sTrackMouseEvent = DllStructCreate('dword;dword;hwnd;dword')
	Local $sTME_size = DllStructGetSize($sTrackMouseEvent)
	Switch $iMsg
		Case $WM_LBUTTONDBLCLK
			_SendMessage($hwnd, $WM_LBUTTONDOWN, 0, 0)
			Return 0
		Case $WM_MOUSEMOVE
			DllStructSetData($sTrackMouseEvent, 1, $sTME_size)
			DllStructSetData($sTrackMouseEvent, 2, 0x00000002)
			DllStructSetData($sTrackMouseEvent, 3, $hwnd)
			DllStructSetData($sTrackMouseEvent, 4, 0xFFFFFFFF)
			If Not $aGuiFlatButton[$idx][4] Then
				$aGuiFlatButton[$idx][4] = True
				DllCall('user32.dll', 'bool', 'TrackMouseEvent', 'ptr', DllStructGetPtr($sTrackMouseEvent))
				_WinAPI_InvalidateRect($hwnd, 0, False)
			EndIf
		Case $WM_MOUSELEAVE
			$aGuiFlatButton[$idx][4] = False
			_WinAPI_InvalidateRect($hwnd, 0, False)
		Case $BM_SETIMAGE
			$aGuiFlatButton[$idx][18] = $wParam
			If $wParam = $IMAGE_BITMAP Then
				$aGuiFlatButton[$idx][19] = _WinAPI_CopyBitmap($lParam)
			ElseIf $wParam = $IMAGE_ICON Then
				$aGuiFlatButton[$idx][19] = _WinAPI_CopyImage($lParam, $IMAGE_ICON)
			EndIf
		Case $WM_ERASEBKGND
			Return False
	EndSwitch
	Return DllCall("comctl32.dll", "lresult", "DefSubclassProc", "hwnd", $hwnd, "uint", $iMsg, "wparam", $wParam, "lparam", $lParam)[0]
EndFunc   ;==>GuiFlatButton_ButtonHandler
Func GuiFlatButton_ChildHandler($hwnd, $iMsg, $wParam, $lParam, $idx, $pData)
	If $iMsg <> $WM_DRAWITEM And $iMsg <> $WM_NCHITTEST And $iMsg <> $WM_DESTROY And $iMsg <> $WM_WINDOWPOSCHANGING Then Return DllCall("comctl32.dll", "lresult", "DefSubclassProc", "hwnd", $hwnd, "uint", $iMsg, "wparam", $wParam, "lparam", $lParam)[0]
	#forceref $iMsg, $wParam, $lParam
	Switch $iMsg
		Case $WM_DRAWITEM
			Local Const $tagDRAWITEMSTRUCT = "uint;uint;uint;uint;uint;hwnd;handle;long[4];ulong_ptr"
			Local $tDrawItem = DllStructCreate($tagDRAWITEMSTRUCT, $lParam)
			Local Const $ODT_BUTTON = 4
			Local $nCtlType = DllStructGetData($tDrawItem, 1)
			If $nCtlType = $ODT_BUTTON Then
				Local $nItemState = DllStructGetData($tDrawItem, 5)
				Local $hCtrl = DllStructGetData($tDrawItem, 6)
				Local $hDC = DllStructGetData($tDrawItem, 7)
				Local $iLeft = DllStructGetData($tDrawItem, 8, 1)
				Local $iTop = DllStructGetData($tDrawItem, 8, 2)
				Local $iRight = DllStructGetData($tDrawItem, 8, 3)
				Local $iBottom = DllStructGetData($tDrawItem, 8, 4)
				Local $retVal = GuiFlatButton_DrawButton($hwnd, $hCtrl, $hDC, $iLeft, $iTop, $iRight, $iBottom, $nItemState, $idx)
				$tDrawItem = 0
				Return $retVal
			EndIf
			$tDrawItem = 0
		Case $WM_NCHITTEST
			Return 1
		Case $WM_DESTROY
			GuiFlatButton_Delete($aGuiFlatButton[$idx][1], True)
		Case $WM_WINDOWPOSCHANGING
			If Not $aGuiFlatButton[$idx][23] Then
				Local $tWindowPos = DllStructCreate($tagWINDOWPOS, $lParam)
				DllStructSetData($tWindowPos, "X", $aGuiFlatButton[$idx][21])
				DllStructSetData($tWindowPos, "Y", $aGuiFlatButton[$idx][22])
				Return 1
			EndIf
	EndSwitch
	Return DllCall("comctl32.dll", "lresult", "DefSubclassProc", "hwnd", $hwnd, "uint", $iMsg, "wparam", $wParam, "lparam", $lParam)[0]
EndFunc   ;==>GuiFlatButton_ChildHandler
Func GuiFlatButton_DrawButton($hwnd, $hCtrl, $hDC, $iLeft, $iTop, $iRight, $iBottom, $nItemState, $idx)
	#forceref $hwnd
	Local $bHover = $aGuiFlatButton[$idx][4]
	Local $sText = $aGuiFlatButton[$idx][17]
	Local Const $ODS_SELECTED = 0x0001
	Local Const $ODS_GRAYED = 0x0002
	Local Const $ODS_DISABLED = 0x0004
	Local Const $ODS_FOCUS = 0x0010
	Local $bFocused = BitAND($nItemState, $ODS_FOCUS)
	Local $bGrayed = BitAND($nItemState, BitOR($ODS_GRAYED, $ODS_DISABLED))
	Local $bSelected = BitAND($nItemState, $ODS_SELECTED)
	Local $bTop = BitAND($aGuiFlatButton[$idx][20], $BS_TOP) = $BS_TOP
	Local $bBottom = BitAND($aGuiFlatButton[$idx][20], $BS_BOTTOM) = $BS_BOTTOM
	Local $bToolButton = BitAND($aGuiFlatButton[$idx][20], $BS_TOOLBUTTON) = $BS_TOOLBUTTON
	Local $bLeft = BitAND($aGuiFlatButton[$idx][20], $BS_LEFT) = $BS_LEFT
	Local $bRight = BitAND($aGuiFlatButton[$idx][20], $BS_RIGHT) = $BS_RIGHT
	Local $bMultiLine = BitAND($aGuiFlatButton[$idx][20], $BS_MULTILINE) = $BS_MULTILINE
	If($bTop And $bBottom) Or $bToolButton Then
		$bTop = 0
		$bBottom = 0
	EndIf
	If($bLeft And $bRight) Or $bToolButton Then
		$bLeft = 0
		$bRight = 0
	EndIf
	If $bToolButton Then
		$bMultiLine = 0
	EndIf
	Local $iFlags = BitOR($DT_NOCLIP, $DT_WORD_ELLIPSIS)
	If Not $bLeft And Not $bRight Then $iFlags = BitOR($iFlags, $DT_CENTER)
	If $bLeft Then $iFlags = BitOR($iFlags, $DT_LEFT)
	If $bRight Then $iFlags = BitOR($iFlags, $DT_RIGHT)
	If Not $bMultiLine Then $iFlags = BitOR($iFlags, $DT_SINGLELINE)
	Local $tTextRect = _WinAPI_CreateRect($iLeft, $iTop, $iRight, $iBottom)
	Local $oldBkMode = _WinAPI_SetBkMode($hDC, $TRANSPARENT)
	_WinAPI_DrawText($hDC, $sText, $tTextRect, BitOR($iFlags, $DT_CALCRECT))
	Local $iTextRectLeft = DllStructGetData($tTextRect, 'Left')
	Local $iTextRectTop = DllStructGetData($tTextRect, 'Top')
	Local $iTextRectRight = DllStructGetData($tTextRect, 'Right')
	Local $iTextRectBottom = DllStructGetData($tTextRect, 'Bottom')
	Local $iTextWidth = DllStructGetData($tTextRect, "Right") - DllStructGetData($tTextRect, "Left")
	Local $iTextHeight = DllStructGetData($tTextRect, "Bottom") - DllStructGetData($tTextRect, "Top")
	Local $tRECT = DllStructCreate($tagRECT)
	DllStructSetData($tRECT, 'Left', $iLeft)
	DllStructSetData($tRECT, 'Top', $iTop)
	DllStructSetData($tRECT, 'Right', $iRight)
	DllStructSetData($tRECT, 'Bottom', $iBottom)
	Local $nClrFrame, $nClrButton, $nClrTxt
	Local $nClrButton_focus, $nClrFrame_focus, $nClrTxt_focus
	Local $nClrButton_Hover, $nClrFrame_Hover, $nClrTxt_Hover
	Local $nClrButton_select, $nClrFrame_select, $nClrTxt_select
	Local $defClrButton = (($aGuiFlatButton[0][3])[0] == -1) ? _WinAPI_GetSysColor($COLOR_BTNFACE) : ($aGuiFlatButton[0][3])[0]
	Local $defClrTxt = (($aGuiFlatButton[0][3])[1] == -1) ? _WinAPI_GetSysColor($COLOR_BTNTEXT) : ($aGuiFlatButton[0][3])[1]
	Local $defClrFrame = (($aGuiFlatButton[0][3])[2] == -1) ? 0x333333 : ($aGuiFlatButton[0][3])[2]
	If $aGuiFlatButton[$idx][5] == -1 Then
		$nClrButton = $defClrButton
	Else
		$nClrButton = $aGuiFlatButton[$idx][5]
	EndIf
	If $aGuiFlatButton[$idx][7] == -1 And $defClrFrame <> -2 Then
		If $aGuiFlatButton[$idx][5] == -1 Then
			$nClrFrame = $defClrFrame
		Else
			$nClrFrame = _WinAPI_ColorAdjustLuma($nClrButton, 50)
		EndIf
	ElseIf $aGuiFlatButton[$idx][7] == -2 Or $defClrFrame == -2 Then
		$nClrFrame = $nClrButton
	Else
		$nClrFrame = $aGuiFlatButton[$idx][7]
	EndIf
	If $aGuiFlatButton[$idx][6] == -1 Then
		$nClrTxt = $defClrTxt
	Else
		$nClrTxt = $aGuiFlatButton[$idx][6]
	EndIf
	Local $defClrButton_focus = (($aGuiFlatButton[0][3])[3] == -1) ? $nClrButton : ($aGuiFlatButton[0][3])[3]
	Local $defClrTxt_focus = (($aGuiFlatButton[0][3])[4] == -1) ? $nClrTxt : ($aGuiFlatButton[0][3])[4]
	Local $defClrFrame_focus = (($aGuiFlatButton[0][3])[5] == -1) ? _WinAPI_ColorAdjustLuma($nClrFrame, 50) : ($aGuiFlatButton[0][3])[5]
	If $aGuiFlatButton[$idx][8] == -1 Then
		$nClrButton_focus = $defClrButton_focus
	Else
		$nClrButton_focus = $aGuiFlatButton[$idx][8]
	EndIf
	If $aGuiFlatButton[$idx][10] == -1 And $defClrFrame_focus <> -2 Then
		$nClrFrame_focus = $defClrFrame_focus
	ElseIf $aGuiFlatButton[$idx][10] == -2 Or $defClrFrame_focus == -2 Then
		$nClrFrame_focus = $nClrButton_focus
	Else
		$nClrFrame_focus = $aGuiFlatButton[$idx][10]
	EndIf
	If $aGuiFlatButton[$idx][9] == -1 Then
		$nClrTxt_focus = $defClrTxt_focus
	Else
		$nClrTxt_focus = $aGuiFlatButton[$idx][9]
	EndIf
	Local $defClrButton_hover = (($aGuiFlatButton[0][3])[6] == -1) ? _WinAPI_ColorAdjustLuma($nClrButton, 10) : ($aGuiFlatButton[0][3])[6]
	Local $defClrTxt_hover = (($aGuiFlatButton[0][3])[7] == -1) ? $nClrTxt_focus : ($aGuiFlatButton[0][3])[7]
	Local $defClrFrame_hover = (($aGuiFlatButton[0][3])[8] == -1) ? _WinAPI_ColorAdjustLuma($nClrFrame, 85) : ($aGuiFlatButton[0][3])[8]
	If $aGuiFlatButton[$idx][11] == -1 Then
		$nClrButton_Hover = $defClrButton_hover
	Else
		$nClrButton_Hover = $aGuiFlatButton[$idx][11]
	EndIf
	If $aGuiFlatButton[$idx][13] == -1 And $defClrFrame_hover <> -2 Then
		$nClrFrame_Hover = $defClrFrame_hover
	ElseIf $aGuiFlatButton[$idx][13] == -2 Or $defClrFrame_hover == -2 Then
		$nClrFrame_Hover = $nClrButton_Hover
	Else
		$nClrFrame_Hover = $aGuiFlatButton[$idx][13]
	EndIf
	If $aGuiFlatButton[$idx][12] == -1 Then
		$nClrTxt_Hover = $defClrTxt_hover
	Else
		$nClrTxt_Hover = $aGuiFlatButton[$idx][12]
	EndIf
	Local $defClrButton_select = (($aGuiFlatButton[0][3])[9] == -1) ? _WinAPI_ColorAdjustLuma($nClrButton, -3) : ($aGuiFlatButton[0][3])[9]
	Local $defClrTxt_select = (($aGuiFlatButton[0][3])[10] == -1) ? $nClrTxt : ($aGuiFlatButton[0][3])[10]
	Local $defClrFrame_select = (($aGuiFlatButton[0][3])[11] == -1) ? _WinAPI_ColorAdjustLuma($nClrFrame, 50) : ($aGuiFlatButton[0][3])[11]
	If $aGuiFlatButton[$idx][14] == -1 Then
		$nClrButton_select = $defClrButton_select
	Else
		$nClrButton_select = $aGuiFlatButton[$idx][14]
	EndIf
	If $aGuiFlatButton[$idx][16] == -1 And $defClrFrame_select <> -2 Then
		$nClrFrame_select = $defClrFrame_select
	ElseIf $aGuiFlatButton[$idx][16] == -2 Or $defClrFrame_select == -2 Then
		$nClrFrame_select = $nClrButton_select
	Else
		$nClrFrame_select = $aGuiFlatButton[$idx][16]
	EndIf
	If $aGuiFlatButton[$idx][15] == -1 Then
		$nClrTxt_select = $defClrTxt_select
	Else
		$nClrTxt_select = $aGuiFlatButton[$idx][15]
	EndIf
	Local $hBrush, $hBrushFrame
	Local $colorButton, $colorFrame, $colorText
	If $bSelected Then
		$colorButton = $nClrButton_select
		$colorFrame = $nClrFrame_select
		$colorText = $nClrTxt_select
	ElseIf $bHover Then
		$colorButton = $nClrButton_Hover
		$colorFrame = $nClrFrame_Hover
		$colorText = $nClrTxt_Hover
	ElseIf $bFocused Then
		$colorButton = $nClrButton_focus
		$colorFrame = $nClrFrame_focus
		$colorText = $nClrTxt_focus
	Else
		$colorButton = $nClrButton
		$colorFrame = $nClrFrame
		$colorText = $nClrTxt
	EndIf
	$hBrush = _WinAPI_CreateSolidBrush($colorButton)
	$hBrushFrame = _WinAPI_CreateSolidBrush($colorFrame)
	If $bGrayed Then
		If $aGuiFlatButton[$idx][7] > 0x999999 Then
			$colorText = 0xBBBBBB
		Else
			$colorText = 0x5E5E5E
		EndIf
	EndIf
	Local $nOldClrTxt = _WinAPI_SetTextColor($hDC, $colorText)
	Local $nClrBk = _WinAPI_SetBkColor($hDC, $colorButton)
	Local $hOldBrush = _WinAPI_SelectObject($hDC, $hBrushFrame)
	_WinAPI_FrameRect($hDC, $tRECT, $hBrushFrame)
	_WinAPI_InflateRect($tRECT, -1, -1)
	_WinAPI_FillRect($hDC, $tRECT, $hBrush)
	Local $iconOffsetX, $iconOffsetY
	If $bSelected Then
		$iconOffsetX = 1
	EndIf
	Local $bmWidth, $bmHeight
	Local $useTextHeight = 0
	Local $iButtonW = $iRight - $iLeft
	Local $iButtonH = $iBottom - $iTop
	Local $iIconX, $iIconY
	If $aGuiFlatButton[$idx][19] <> Null Then
		If $aGuiFlatButton[$idx][18] = $IMAGE_BITMAP Then
			Local $bm = DllStructCreate($tagBITMAP)
			Local $Ptr = DllStructGetPtr($bm)
			Local $Size = DllStructGetSize($bm)
			_WinAPI_GetObject($aGuiFlatButton[$idx][19], $Size, $Ptr)
			$bmWidth = DllStructGetData($bm, "bmWidth")
			$bmHeight = DllStructGetData($bm, "bmHeight")
			$useTextHeight = 0
			If $iTextHeight > $bmHeight Then
				$useTextHeight = 1
			EndIf
			If $bBottom Then
				If $bLeft Then
					$iIconX = 2
				ElseIf $bRight Then
					$iIconX = $iRight - $bmWidth - 2
				Else
					$iIconX = ($iRight - $iLeft) / 2 - $bmWidth / 2
				EndIf
				If $useTextHeight Then
					$iIconY = $iBottom - 2 - $iTextHeight / 2 - $bmHeight / 2
				Else
					$iIconY = $iBottom - $bmHeight - 2
				EndIf
			ElseIf $bTop Then
				If $bLeft Then
					$iIconX = 2
				ElseIf $bRight Then
					$iIconX = $iRight - $bmWidth - 2
				Else
					$iIconX = ($iRight - $iLeft) / 2 - $bmWidth / 2
				EndIf
				If $useTextHeight Then
					$iIconY = 2 + $iTextHeight / 2 - $bmHeight / 2
				Else
					$iIconY = 2
				EndIf
			ElseIf $bLeft Then
				$iIconX = 2
				$iIconY = $iButtonH / 2 - $bmHeight / 2
			ElseIf $bRight Then
				$iIconX = $iRight - $bmWidth - 2
				$iIconY = $iButtonH / 2 - $bmHeight / 2
			ElseIf $bToolButton Then
				$iIconX = ($iRight - $iLeft) / 2 - $bmWidth / 2
				$iIconY = ($iBottom - $iTop) / 2 - ($iTextHeight + $bmHeight) / 2
			Else
				$iIconX = ($iRight - $iLeft) / 2 - ($iTextWidth + $bmWidth + 2) / 2 - 1
				$iIconY = $iButtonH / 2 - $bmHeight / 2
			EndIf
			$iIconX += $iconOffsetX
			$iIconY += $iconOffsetY
			If BitAND($nItemState, $ODS_DISABLED) <> $ODS_DISABLED Then
				Local $hSrcDC = _WinAPI_CreateCompatibleDC($hDC)
				Local $hSrcSv = _WinAPI_SelectObject($hSrcDC, $aGuiFlatButton[$idx][19])
				_WinAPI_AlphaBlend($hDC, $iIconX, $iIconY, $bmWidth, $bmHeight, $hSrcDC, 0, 0, $bmWidth, $bmHeight, 255, True)
				_WinAPI_SelectObject($hSrcDC, $hSrcSv)
				_WinAPI_DeleteDC($hSrcDC)
			Else
				Local $hDestDC = _WinAPI_CreateCompatibleDC($hDC)
				Local $hDestBmp = _WinAPI_CreateCompatibleBitmapEx($hDestDC, 24, 24, 0xFFFFFF)
				Local $hDestSv = _WinAPI_SelectObject($hDestDC, $hDestBmp)
				Local $hSrcDC = _WinAPI_CreateCompatibleDC($hDC)
				Local $hSrcSv = _WinAPI_SelectObject($hSrcDC, $aGuiFlatButton[$idx][19])
				_WinAPI_AlphaBlend($hDestDC, 0, 0, $bmWidth, $bmHeight, $hSrcDC, 0, 0, $bmWidth, $bmHeight, 255, True)
				_WinAPI_SelectObject($hDestDC, $hDestSv)
				_WinAPI_DeleteDC($hDestDC)
				_WinAPI_SelectObject($hSrcDC, $hSrcSv)
				_WinAPI_DeleteDC($hSrcDC)
				_WinAPI_DrawState($hDC, 0, $hDestBmp, $iIconX, $iIconY, 0, 0, BitOR($DST_BITMAP, $DSS_DISABLED))
				_WinAPI_DeleteObject($hDestBmp)
			EndIf
		ElseIf $aGuiFlatButton[$idx][18] = $IMAGE_ICON Then
			Local $aIconInfo = _WinAPI_GetIconInfo($aGuiFlatButton[$idx][19])
			If IsArray($aIconInfo) Then
				Local $bm = DllStructCreate($tagBITMAP)
				Local $Ptr = DllStructGetPtr($bm)
				Local $Size = DllStructGetSize($bm)
				_WinAPI_GetObject($aIconInfo[5], $Size, $Ptr)
				$bmWidth = DllStructGetData($bm, "bmWidth")
				$bmHeight = DllStructGetData($bm, "bmHeight")
				$useTextHeight = 0
				If $iTextHeight > $bmHeight Then
					$useTextHeight = 1
				EndIf
				If $bBottom Then
					If $bLeft Then
						$iIconX = 2
					ElseIf $bRight Then
						$iIconX = $iRight - $bmWidth - 2
					Else
						$iIconX = ($iRight - $iLeft) / 2 - $bmWidth / 2
					EndIf
					If $useTextHeight Then
						$iIconY = $iBottom - 2 - $iTextHeight / 2 - $bmHeight / 2
					Else
						$iIconY = $iBottom - $bmHeight - 2
					EndIf
				ElseIf $bTop Then
					If $bLeft Then
						$iIconX = 2
					ElseIf $bRight Then
						$iIconX = $iRight - $bmWidth - 2
					Else
						$iIconX = ($iRight - $iLeft) / 2 - $bmWidth / 2
					EndIf
					If $useTextHeight Then
						$iIconY = 2 + $iTextHeight / 2 - $bmHeight / 2
					Else
						$iIconY = 2
					EndIf
				ElseIf $bLeft Then
					$iIconX = 2
					$iIconY = $iButtonH / 2 - $bmHeight / 2
				ElseIf $bRight Then
					$iIconX = $iRight - $bmWidth - 2
					$iIconY = $iButtonH / 2 - $bmHeight / 2
				ElseIf $bToolButton Then
					$iIconX = ($iRight - $iLeft) / 2 - $bmWidth / 2
					$iIconY = ($iBottom - $iTop) / 2 - ($iTextHeight + $bmHeight) / 2
				Else
					$iIconX = ($iRight - $iLeft) / 2 - ($iTextWidth + $bmWidth + 2) / 2 - 1
					$iIconY = $iButtonH / 2 - $bmHeight / 2
				EndIf
				$iIconX += $iconOffsetX
				$iIconY += $iconOffsetY
				Local $iState
				If BitAND($nItemState, $ODS_DISABLED) <> $ODS_DISABLED Then
					$iState = $DSS_NORMAL
				Else
					$iState = $DSS_DISABLED
				EndIf
				_WinAPI_DrawState($hDC, 0, $aGuiFlatButton[$idx][19], $iIconX, $iIconY, 0, 0, BitOR($DST_ICON, $iState))
			EndIf
		Else
			Return -1
		EndIf
	EndIf
	$useTextHeight = 0
	If $iTextHeight > $bmHeight Then
		$useTextHeight = 1
	EndIf
	If $bBottom Then
		If $bLeft Then
			$iTextRectLeft = $bmWidth + 2 + 1
			$iTextRectRight = $iRight - ($iTextRectLeft - $iLeft)
			If $useTextHeight Then
				$iTextRectTop = $iBottom - $iTextHeight - 2
			Else
				$iTextRectTop = $iBottom - 2 - $bmHeight / 2 - $iTextHeight / 2
			EndIf
			$iTextRectBottom = $iTextRectTop + $iTextHeight
		ElseIf $bRight Then
			$iIconX = $iRight - $bmWidth - 2
			$iTextRectLeft = $iRight - $iTextWidth - $bmWidth - 2 - 1
			$iTextRectRight = $iTextRectLeft + $iTextWidth
			If $useTextHeight Then
				$iTextRectTop = $iBottom - $iTextHeight - 2
			Else
				$iTextRectTop = $iBottom - 2 - $bmHeight / 2 - $iTextHeight / 2
			EndIf
			$iTextRectBottom = $iTextRectTop + $iTextHeight
		Else
			$iTextRectLeft = ($iRight - $iLeft) / 2 - ($iTextWidth) / 2
			$iTextRectRight = $iRight - ($iTextRectLeft - $iLeft)
			$iTextRectTop = $iBottom - $bmHeight - 2 - $iTextHeight - 1
			$iTextRectBottom = $iTextRectTop + $iTextHeight
		EndIf
	ElseIf $bTop Then
		If $bLeft Then
			$iTextRectLeft = $bmWidth + 2 + 1
			$iTextRectRight = $iRight - ($iTextRectLeft - $iLeft)
			If $useTextHeight Then
				$iTextRectTop = $iTop + 2
			Else
				$iTextRectTop = $iTop + 2 + $bmHeight / 2 - $iTextHeight / 2
			EndIf
			$iTextRectBottom = $iTextRectTop + $iTextHeight
		ElseIf $bRight Then
			$iIconX = $iRight - $bmWidth - 2
			$iTextRectLeft = $iRight - $iTextWidth - $bmWidth - 2 - 1 - 1
			$iTextRectRight = $iTextRectLeft + $iTextWidth
			If $useTextHeight Then
				$iTextRectTop = $iTop + 2
			Else
				$iTextRectTop = $iTop + 2 + $bmHeight / 2 - $iTextHeight / 2
			EndIf
			$iTextRectBottom = $iTextRectTop + $iTextHeight
		Else
			$iTextRectLeft = ($iRight - $iLeft) / 2 - ($iTextWidth) / 2
			$iTextRectRight = $iRight - ($iTextRectLeft - $iLeft)
			$iTextRectTop = $iTop + $bmHeight + 2 + 1
			$iTextRectBottom = $iTextRectTop + $iTextHeight
		EndIf
	ElseIf $bLeft Then
		$iTextRectLeft = $bmWidth + 2 + 1
		$iTextRectRight = $iRight - ($iTextRectLeft - $iLeft)
		$iTextRectTop = $iTop + ($iBottom - $iTop) / 2 - $iTextHeight / 2
		$iTextRectBottom = $iTextRectTop + $iTextHeight
	ElseIf $bRight Then
		$iIconX = $iRight - $bmWidth - 2
		$iTextRectLeft = $iRight - $iTextWidth - $bmWidth - 2 - 1
		$iTextRectRight = $iTextRectLeft + $iTextWidth
		$iTextRectTop = $iTop + ($iBottom - $iTop) / 2 - $iTextHeight / 2
		$iTextRectBottom = $iTextRectTop + $iTextHeight
	ElseIf $bToolButton Then
		$iTextRectLeft = $iLeft + ($iRight - $iLeft) / 2 - $iTextWidth / 2
		$iTextRectRight = $iRight - ($iTextRectLeft - $iLeft)
		$iTextRectTop = ($iBottom - $iTop) / 2 - ($iTextHeight + $bmHeight) / 2 + $bmHeight + 1
		$iTextRectBottom = $iTextRectTop + $iTextHeight
	Else
		$iTextRectLeft = $iLeft + ($iRight - $iLeft) / 2 - ($iTextWidth + $bmWidth + 2) / 2 + $bmWidth + 1
		$iTextRectRight = $iRight - ($iTextRectLeft - $iLeft)
		$iTextRectTop = $iTop + ($iBottom - $iTop) / 2 - $iTextHeight / 2
		$iTextRectBottom = $iTextRectTop + $iTextHeight
	EndIf
	If $bSelected Then
		$iTextRectLeft = $iTextRectLeft + 1
		$iTextRectRight = $iTextRectRight + 1
	EndIf
	DllStructSetData($tTextRect, 'Left', $iTextRectLeft)
	DllStructSetData($tTextRect, 'Top', $iTextRectTop)
	DllStructSetData($tTextRect, 'Right', $iTextRectRight)
	DllStructSetData($tTextRect, 'Bottom', $iTextRectBottom)
	_WinAPI_DrawText($hDC, $sText, $tTextRect, $iFlags)
	_WinAPI_SetBkMode($hDC, $oldBkMode)
	_WinAPI_SelectObject($hDC, $hOldBrush)
	_WinAPI_DeleteObject($hBrush)
	_WinAPI_DeleteObject($hBrushFrame)
	_WinAPI_SetTextColor($hDC, $nOldClrTxt)
	_WinAPI_SetBkColor($hDC, $nClrBk)
	Return 1
EndFunc   ;==>GuiFlatButton_DrawButton
Func _WinAPI_DrawState($hDC, $hBrush, $lData, $x, $y, $w, $h, $iFlags)
	Local $aRet = DllCall("User32.dll", "BOOL", "DrawState", "handle", $hDC, "handle", $hBrush, "ptr", 0, "long", $lData, "long", 0, "int", $x, "int", $y, "int", $w, "int", $h, "UINT", $iFlags)
	If @error Then Return SetError(@error, @extended, False)
	Return $aRet[0]
EndFunc   ;==>_WinAPI_DrawState
Func GuiFlatButton_Exit()
	If Not $aGuiFlatButton[0][0] Then Return
	For $i = 1 To $aGuiFlatButton[0][0]
		If Not $aGuiFlatButton[$i][0] Then ContinueLoop
		DllCall("comctl32.dll", "bool", "RemoveWindowSubclass", "hwnd", GUICtrlGetHandle($aGuiFlatButton[$i][1]), "ptr", $aGuiFlatButton[$i][2], "uint_ptr", $i)
		DllCall("comctl32.dll", "bool", "RemoveWindowSubclass", "hwnd", _WinAPI_GetParent(GUICtrlGetHandle($aGuiFlatButton[$i][1])), "ptr", $aGuiFlatButton[$i][3], "uint_ptr", $i)
		_WinAPI_DeleteObject($aGuiFlatButton[$i][19])
	Next
	DllCallbackFree($aGuiFlatButton[0][1])
	DllCallbackFree($aGuiFlatButton[0][2])
EndFunc   ;==>GuiFlatButton_Exit
Func GuiFlatButton_getParent()
	Local $templabel = GUICtrlCreateLabel("", 0, 0, 0, 0)
	Local $parentHWND = _WinAPI_GetParent(GUICtrlGetHandle($templabel))
	GUICtrlDelete($templabel)
	Return $parentHWND
EndFunc   ;==>GuiFlatButton_getParent
Func GuiFlatButton_getSize($text)
	Local $tempButton = GUICtrlCreateButton($text, 0, 0)
	Local $parentHWND = _WinAPI_GetParent(GUICtrlGetHandle($tempButton))
	Local $aControlPos = ControlGetPos($parentHWND, "", $tempButton)
	GUICtrlDelete($tempButton)
	Return $aControlPos
EndFunc   ;==>GuiFlatButton_getSize
Func GuiFlatButton_prevControlId($controlID)
	If $controlID == -1 Then
		Return _WinAPI_GetDlgCtrlID(GUICtrlGetHandle(-1))
	Else
		Return $controlID
	EndIf
EndFunc   ;==>GuiFlatButton_prevControlId
Func GuiFlatButton_FindControlId($controlID)
	For $i = 1 To $aGuiFlatButton[0][0]
		If Not $aGuiFlatButton[$i][0] Then ContinueLoop
		If $aGuiFlatButton[$i][1] == $controlID Then
			Return $i
		EndIf
	Next
	Return -1
EndFunc   ;==>GuiFlatButton_FindControlId
