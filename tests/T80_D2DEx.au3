#Region ; T80 - self-test of D2DEx.au3 (matrix helpers, factory, HWND render target,
; brush, path geometry, full frame, error states, handle generations). All checks
; read the HRESULT instead of trusting it.
#EndRegion

#include "_Lib.au3"
#include "../D2DEx.au3"
#include <GUIConstantsEx.au3>

T_Init("T80_D2DEx")

; --- 1. matrices (pur) --------------------------------------------------------------------------
Local $tId = _D2X_Matrix_Identity()
T_Check(DllStructGetData($tId, 'M11') = 1 And DllStructGetData($tId, 'M12') = 0 And DllStructGetData($tId, 'M31') = 0, "identite")
Local $tT = _D2X_Matrix_Multiply(_D2X_Matrix_Translation(10, 20), _D2X_Matrix_Translation(5, 5))
T_Check(DllStructGetData($tT, 'M31') = 15 And DllStructGetData($tT, 'M32') = 25, "translation x translation = somme")
Local $tR = _D2X_Matrix_Rotation(90)
Local $fX = DllStructGetData($tR, 'M11') + DllStructGetData($tR, 'M31')
Local $fY = DllStructGetData($tR, 'M12') + DllStructGetData($tR, 'M32')
T_Check(Abs($fX) < 1e-6 And Abs($fY - 1) < 1e-6, "rotation 90 : (1,0) -> (0,1)")

; --- 2. factory et cible HWND -------------------------------------------------------------------
Local $hFactory = _D2X_CreateFactory()
T_Check($hFactory > 0 And _D2X_Alive($hFactory), "factory creee")
Local $hGui = GUICreate("T80 D2D", 320, 240)
Local $hRT = _D2X_Factory_CreateHwndRenderTarget($hFactory, $hGui)
T_Check($hRT > 0 And _D2X_Alive($hRT), "render target HWND cree")
Local $aSize = _D2X_RT_GetSize($hRT)
T_Check(IsArray($aSize) And $aSize[0] = 320 And $aSize[1] = 240, "taille " & (IsArray($aSize) ? $aSize[0] & "x" & $aSize[1] : "aucune"))
T_Check(_D2X_HwndRT_GetHwnd($hRT) = $hGui, "GetHwnd rend la fenetre")
Local $iWinState = _D2X_HwndRT_CheckWindowState($hRT)
T_Check($iWinState = 0 Or $iWinState = 1, "CheckWindowState = " & $iWinState & " (0 visible, 1 occluded)")

; --- 3. brosse et geometrie ---------------------------------------------------------------------
Local $hBrush = _D2X_RT_CreateSolidColorBrush($hRT, 0xFFFF0000)
T_Check($hBrush > 0 And _D2X_Alive($hBrush), "brosse rouge creee")
Local $hGeo = _D2X_Factory_CreatePathGeometry($hFactory)
T_Check($hGeo > 0, "path geometry creee")
Local $hSink = _D2X_PathGeometry_Open($hGeo)
T_Check($hSink > 0, "sink ouvert")
T_Check(_D2X_Sink_BeginFigure($hSink, 10, 10) = 1, "begin figure")
T_Check(_D2X_Sink_AddLine($hSink, 100, 10) = 1, "ligne 1")
T_Check(_D2X_Sink_AddLine($hSink, 55, 90) = 1, "ligne 2")
T_Check(_D2X_Sink_EndFigure($hSink) = 1, "end figure")
T_Check(_D2X_Sink_Close($hSink) = 1, "sink ferme (HRESULT verifie)")
_D2X_Release($hSink)

; --- 4. une frame complete ----------------------------------------------------------------------
T_Check(_D2X_RT_BeginDraw($hRT) = 1, "begin draw")
T_Check(_D2X_RT_Clear($hRT, 0xFF101020) = 1, "clear")
T_Check(_D2X_RT_SetTransform($hRT, _D2X_Matrix_Translation(5, 5)) = 1, "set transform")
T_Check(_D2X_RT_ResetTransform($hRT) = 1, "reset transform")
T_Check(_D2X_RT_FillGeometry($hRT, $hGeo, $hBrush) = 1, "fill geometry")
T_Check(_D2X_RT_DrawGeometry($hRT, $hGeo, $hBrush, 2) = 1, "draw geometry")
T_Check(_D2X_RT_FillEllipse($hRT, 160, 120, 40, 30, $hBrush) = 1, "fill ellipse")
T_Check(_D2X_RT_DrawEllipse($hRT, 160, 120, 40, 30, $hBrush) = 1, "draw ellipse")
T_Check(_D2X_RT_DrawLine($hRT, 0, 0, 320, 240, $hBrush) = 1, "draw line")
T_Check(_D2X_RT_FillRectangle($hRT, 5, 5, 50, 40, $hBrush) = 1, "fill rectangle")
T_Check(_D2X_RT_DrawRectangle($hRT, 20, 20, 120, 80, $hBrush) = 1, "draw rectangle")
T_Check(_D2X_RT_FillRoundedRectangle($hRT, 150, 20, 250, 80, 6, 6, $hBrush) = 1, "fill rounded rectangle")
T_Check(_D2X_RT_DrawRoundedRectangle($hRT, 150, 90, 250, 140, 6, 6, $hBrush) = 1, "draw rounded rectangle")
T_Check(_D2X_RT_Flush($hRT) = 0, "flush pendant la frame : HRESULT = 0")
Local $iHr = _D2X_RT_EndDraw($hRT)
T_Check($iHr = 0, "EndDraw = 0 (HRESULT verifie) : 0x" & Hex($iHr, 8))

; --- 4b. etat, informations, brosse ---------------------------------------------------------------
T_Check(_D2X_RT_SetAntialiasMode($hRT, 1) = 1, "set antialias mode aliased")
T_Check(_D2X_RT_GetAntialiasMode($hRT) = 1, "get antialias mode = 1")
T_Check(_D2X_RT_SetAntialiasMode($hRT, 0) = 1 And _D2X_RT_GetAntialiasMode($hRT) = 0, "retour a per-primitive")
Local $aPs = _D2X_RT_GetPixelSize($hRT)
T_Check(IsArray($aPs) And $aPs[0] = 320 And $aPs[1] = 240, "taille en pixels 320x240")
Local $aDpi = _D2X_RT_GetDpi($hRT)
T_Check(IsArray($aDpi) And Abs($aDpi[0] - 96) < 0.01, "dpi par defaut = 96")
T_Check(_D2X_RT_SetDpi($hRT, 144, 144) = 1 And Abs(_D2X_RT_GetDpi($hRT)[0] - 144) < 0.01, "set/get dpi 144")
_D2X_RT_SetDpi($hRT, 96, 96) ; back to 96 for the pixel size checks
_D2X_RT_SetDpi($hRT, 96, 96) ; restaure pour les tailles en pixels
T_Check(_D2X_RT_GetMaximumBitmapSize($hRT) > 0, "taille maximale de bitmap > 0")
T_Check(_D2X_Brush_SetOpacity($hBrush, 0.5) = 1 And Abs(_D2X_Brush_GetOpacity($hBrush) - 0.5) < 0.01, "opacite de brosse = 0.5")
T_Check(_D2X_Brush_SetColor($hBrush, 0xFF00FF00) = 1 And _D2X_Brush_GetColor($hBrush) = 0xFF00FF00, "couleur de brosse relue")

; --- 5. etats d'erreur ---------------------------------------------------------------------------
Local $iHr2 = _D2X_RT_EndDraw($hRT) ; sans BeginDraw
T_Check($iHr2 <> 0, "EndDraw sans BeginDraw renvoie une erreur (0x" & Hex($iHr2, 8) & ")")
Local $e = _D2X_RT_BeginDraw(0)
T_Check($e = 0 And @error = 2, "handle invalide refuse")
T_Check(_D2X_HwndRT_Resize($hRT, 200, 150) = 1, "resize verifie")
Local $aSize2 = _D2X_RT_GetPixelSize($hRT)
T_Check(IsArray($aSize2) And $aSize2[0] = 200 And $aSize2[1] = 150, "taille en pixels apres resize " & $aSize2[0] & "x" & $aSize2[1])

; --- 6. generations : un handle libere ne revit pas ---------------------------------------------
T_Check(_D2X_Release($hBrush) = 1, "brosse liberee")
T_Check(Not _D2X_Alive($hBrush), "handle libere : mort")
Local $r2 = _D2X_Release($hBrush)
T_Check($r2 = 0 And @error = 2, "double liberation refusee")
Local $hBrush2 = _D2X_RT_CreateSolidColorBrush($hRT, 0xFF00FF00)
T_Check($hBrush2 <> $hBrush And _D2X_Alive($hBrush2), "slot recycle mais handle different (" & $hBrush & " vs " & $hBrush2 & ")")

; --- 7. cible DC : les pixels sont reellement rendus ---------------------------------------------
Local $iW2 = 200, $iH2 = 100
Local $tBmi = DllStructCreate("dword biSize; long biWidth; long biHeight; word biPlanes; word biBitCount; dword biCompression; dword biSizeImage; long biXPelsPerMeter; long biYPelsPerMeter; dword biClrUsed; dword biClrImportant")
DllStructSetData($tBmi, "biSize", 40)
DllStructSetData($tBmi, "biWidth", $iW2)
DllStructSetData($tBmi, "biHeight", -$iH2) ; top-down : index y * largeur + x
DllStructSetData($tBmi, "biPlanes", 1)
DllStructSetData($tBmi, "biBitCount", 32)
Local $tBits = DllStructCreate("ptr")
Local $aDib = DllCall("gdi32.dll", "handle", "CreateDIBSection", "handle", 0, "ptr", DllStructGetPtr($tBmi), "uint", 0, "ptr", DllStructGetPtr($tBits), "handle", 0, "dword", 0)
Local $hDib = $aDib[0], $pBits = DllStructGetData($tBits, 1)
Local $hDcMem = DllCall("gdi32.dll", "handle", "CreateCompatibleDC", "handle", 0)[0]
Local $hOldBmp = DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDcMem, "handle", $hDib)[0]
Local $hDCRT = _D2X_Factory_CreateDCRenderTarget($hFactory)
T_Check($hDCRT > 0, "cible DC creee")
Local $tRect = DllStructCreate("long Left; long Top; long Right; long Bottom")
DllStructSetData($tRect, "Left", 0)
DllStructSetData($tRect, "Top", 0)
DllStructSetData($tRect, "Right", $iW2)
DllStructSetData($tRect, "Bottom", $iH2)
T_Check(_D2X_DCRT_BindDC($hDCRT, $hDcMem, $tRect) = 1, "BindDC")
Local $hBrushB2 = _D2X_RT_CreateSolidColorBrush($hDCRT, 0xFFFF0000), $hBrushG = _D2X_RT_CreateSolidColorBrush($hDCRT, 0xFF00FF00)
_D2X_RT_BeginDraw($hDCRT)
_D2X_RT_Clear($hDCRT, 0xFF204060)
_D2X_RT_FillRectangle($hDCRT, 0, 0, 100, 50, $hBrushB2)
_D2X_RT_PushClip($hDCRT, 100, 0, 200, 100)
_D2X_RT_FillRectangle($hDCRT, 0, 0, 200, 100, $hBrushG)
_D2X_RT_PopClip($hDCRT)
Local $iHrD = _D2X_RT_EndDraw($hDCRT)
T_Check($iHrD = 0, "EndDraw de la cible DC = 0")
Local $tPix = DllStructCreate("dword[" & ($iW2 * $iH2) & "]", $pBits)
Local $iP1 = DllStructGetData($tPix, 1, 25 * $iW2 + 25 + 1)  ; rectangle rouge
Local $iP2 = DllStructGetData($tPix, 1, 75 * $iW2 + 150 + 1) ; zone clippee verte
Local $iP3 = DllStructGetData($tPix, 1, 75 * $iW2 + 50 + 1)  ; fond
T_Check(BitAND($iP1, 0xFFFFFF) = 0xFF0000, "pixel du rectangle = rouge (0x" & Hex($iP1, 8) & ")")
T_Check(BitAND($iP2, 0xFFFFFF) = 0x00FF00, "pixel clippe = vert (0x" & Hex($iP2, 8) & ")")
T_Check(BitAND($iP3, 0xFFFFFF) = 0x204060, "pixel hors dessin = fond (0x" & Hex($iP3, 8) & ")")
	; bitmap D2D depuis la memoire + DrawBitmap
	Local $tPx = DllStructCreate("dword[16]")
	For $k = 1 To 16
		DllStructSetData($tPx, 1, 0xFFFF0000, $k)
	Next
	Local $hBm = _D2X_RT_CreateBitmapFromMemory($hDCRT, 4, 4, $tPx)
	T_Check($hBm > 0, "bitmap D2D cree depuis la memoire")
	_D2X_RT_BeginDraw($hDCRT)
	_D2X_RT_Clear($hDCRT, 0xFF000000)
	_D2X_RT_DrawBitmap($hDCRT, $hBm)
	Local $iHrB = _D2X_RT_EndDraw($hDCRT)
	Local $iBmPix = DllStructGetData($tPix, 1, 1)
	T_Check($iHrB = 0 And BitAND($iBmPix, 0xFFFFFF) = 0xFF0000, "DrawBitmap peint le coin en rouge (0x" & Hex($iBmPix, 8) & ")")

	; degrade lineaire rouge -> bleu
	Local $aStops[2][2] = [[0, 0xFFFF0000], [1, 0xFF0000FF]]
	Local $hStops = _D2X_RT_CreateGradientStopCollection($hDCRT, $aStops)
	T_Check($hStops > 0, "collection de stops")
	; brosse en degrade lineaire : rouge a gauche (x=0) -> bleu a droite (x=100)
	Local $hGrad = _D2X_RT_CreateLinearGradientBrush($hDCRT, $hStops, 0, 0, 100, 0)
	T_Check($hGrad > 0, "brosse en degrade lineaire creee")
	_D2X_RT_BeginDraw($hDCRT)
	_D2X_RT_Clear($hDCRT, 0xFF000000)
	_D2X_RT_FillRectangle($hDCRT, 0, 0, 100, 50, $hGrad)
	Local $iHrG = _D2X_RT_EndDraw($hDCRT)
	Local $iG1 = DllStructGetData($tPix, 1, 10 * $iW2 + 10 + 1)
	Local $iG2 = DllStructGetData($tPix, 1, 10 * $iW2 + 90 + 1)
	Local $iG1R = BitAND(BitShift($iG1, 16), 0xFF), $iG2R = BitAND(BitShift($iG2, 16), 0xFF)
	T_Check($iHrG = 0 And $iG1R > 180 And $iG2R < 75, "degrade : rouge a gauche (" & $iG1R & "), bleu a droite (rouge " & $iG2R & ")")
	_D2X_Release($hGrad)
	; degrade radial : rouge au centre (50,50), bleu sur l'ellipse de rayon 40
	Local $hRad = _D2X_RT_CreateRadialGradientBrush($hDCRT, $hStops, 50, 50, 40, 40)
	T_Check($hRad > 0, "brosse en degrade radial creee")
	_D2X_RT_BeginDraw($hDCRT)
	_D2X_RT_Clear($hDCRT, 0xFF000000)
	_D2X_RT_FillRectangle($hDCRT, 0, 0, 100, 100, $hRad)
	Local $iHrR = _D2X_RT_EndDraw($hDCRT)
	Local $iR1 = DllStructGetData($tPix, 1, 50 * $iW2 + 50 + 1)
	Local $iR2 = DllStructGetData($tPix, 1, 50 * $iW2 + 89 + 1)
	Local $iR1R = BitAND(BitShift($iR1, 16), 0xFF), $iR2R = BitAND(BitShift($iR2, 16), 0xFF)
	T_Check($iHrR = 0 And $iR1R > 200 And $iR2R < 60, "degrade radial : centre rouge (rouge " & $iR1R & "), bord bleu (rouge " & $iR2R & ")")
	; origine decalee de 20 vers la droite : le centre du rectangle est a mi-chemin (t = 0.5)
	Local $hRadOff = _D2X_RT_CreateRadialGradientBrush($hDCRT, $hStops, 50, 50, 40, 40, 20, 0)
	T_Check($hRadOff > 0, "degrade radial a origine decalee cree")
	_D2X_RT_BeginDraw($hDCRT)
	_D2X_RT_Clear($hDCRT, 0xFF000000)
	_D2X_RT_FillRectangle($hDCRT, 0, 0, 100, 100, $hRadOff)
	_D2X_RT_EndDraw($hDCRT)
	Local $iO1 = DllStructGetData($tPix, 1, 50 * $iW2 + 50 + 1)
	Local $iO2 = DllStructGetData($tPix, 1, 50 * $iW2 + 70 + 1)
	Local $iO1R = BitAND(BitShift($iO1, 16), 0xFF), $iO2R = BitAND(BitShift($iO2, 16), 0xFF)
	T_Check($iO1R > 80 And $iO1R < 180 And $iO2R > 200, "origine decalee : centre melange (rouge " & $iO1R & "), origine rouge (rouge " & $iO2R & ")")
	Local $hRadBad = _D2X_RT_CreateRadialGradientBrush($hDCRT, $hStops, 50, 50, 0, 40)
	T_Check($hRadBad = 0 And @error = 2, "rayon nul refuse")
	Local $hRadBad2 = _D2X_RT_CreateRadialGradientBrush($hDCRT, 0, 50, 50, 40, 40)
	T_Check($hRadBad2 = 0 And @error = 2, "stops invalides refuses")
	_D2X_Release($hRadOff)
	_D2X_Release($hRad)
	; bornes de la bitmap WIC (le chemin complet est teste dans T78)
	Local $hWicBad = _D2X_RT_CreateBitmapFromWIC($hDCRT, 0)
	T_Check($hWicBad = 0 And @error = 2, "source WIC nulle refusee")
	; couche a 50 % d'opacite
	Local $hLayer = _D2X_RT_CreateLayer($hDCRT)
	T_Check($hLayer > 0, "couche creee")
	_D2X_RT_BeginDraw($hDCRT)
	_D2X_RT_Clear($hDCRT, 0xFF000000)
	_D2X_RT_PushLayer($hDCRT, $hLayer, 0.5)
	_D2X_RT_FillRectangle($hDCRT, 0, 0, 50, 50, $hBrushB2)
	_D2X_RT_PopLayer($hDCRT)
	_D2X_RT_EndDraw($hDCRT)
	Local $iLay = DllStructGetData($tPix, 1, 25 * $iW2 + 25 + 1)
	Local $iLayR = BitAND(BitShift($iLay, 16), 0xFF)
	T_Check($iLayR > 100 And $iLayR < 160, "couche 50% : rouge melange (0x" & Hex($iLay, 8) & ")")

	_D2X_Release($hLayer)
	_D2X_Release($hStops)
	_D2X_Release($hBm)

DllCall("gdi32.dll", "handle", "SelectObject", "handle", $hDcMem, "handle", $hOldBmp)
DllCall("gdi32.dll", "bool", "DeleteDC", "handle", $hDcMem)
DllCall("gdi32.dll", "bool", "DeleteObject", "handle", $hDib)
_D2X_Release($hBrushG)
_D2X_Release($hBrushB2)
_D2X_Release($hDCRT)

_D2X_Release($hBrush2)
_D2X_Release($hGeo)
_D2X_Release($hRT)
_D2X_Release($hFactory)
GUIDelete($hGui)
T_Close()
