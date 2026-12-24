; #INDEX# =======================================================================================================================
; Title .........: D2DEx UDF
; AutoIt Version : 3.3.18+
; Language .......: English (ASCII code, English comments)
; Version ........: 1.1.0
; Modified .......: 2026-12-24
; Description ...: Direct2D that can be reused by other UDFs: a standalone wrapper around
;                  d2d1.dll through raw interface pointers and DllCallAddress on the vtables
;                  (the same proven route as IWICImaging and MediaFoundation), with a
;                  generation-checked handle table and EVERY HRESULT checked.
;                  Factory, HWND/WIC render targets, solid brushes, path geometry, matrix.
; Author ........: Numeric1
; Link ..........: https://github.com/Numeric3
; License .......: MIT, Copyright (c) 2026 Numeric1. Keep this header in any copy.
; -------------------------------------------------------------------------------------------------------------------------------
; FUNCTION INDEX (alphabetical inside each group; the full header of each one is in the file)
;   Factory
;     _D2X_CreateFactory([$iType])                                        : the ID2D1Factory handle
;     _D2X_Factory_CreateHwndRenderTarget($hFactory, $hWnd[, $iW, $iH])     : render target on a window
;     _D2X_Factory_CreateDCRenderTarget($hFactory)                        : render target on any GDI DC
;     _D2X_Factory_CreatePathGeometry($hFactory)                          : empty geometry
;   Lifetime
;     _D2X_Release($h)                                                   : releases one handle
;     _D2X_Alive($h)                                                     : is the handle still valid?
;   Render target
;     _D2X_RT_BeginDraw($hRT)                                             : 1, or @error
;     _D2X_RT_Clear($hRT[, $iColor])                                      : fill the target
;     _D2X_RT_CreateSolidColorBrush($hRT, $iColor[, $fOpacity])            : brush handle
;     _D2X_RT_DrawEllipse($hRT, $fX, $fY, $fRx, $fRy, $hBrush[, $fWidth])   : stroke
;     _D2X_RT_DrawGeometry($hRT, $hGeo, $hBrush[, $fWidth])                : stroke
;     _D2X_RT_DrawLine($hRT, $fX1, $fY1, $fX2, $fY2, $hBrush[, $fWidth])    : stroke
;     _D2X_RT_DrawText($hRT, $sText, $pTextFormat, $tRect, $hBrush[, $iOptions]) : text
;     _D2X_RT_DrawTextLayout($hRT, $fX, $fY, $pTextLayout, $hBrush[, $iOptions]) : text layout
;     _D2X_RT_EndDraw($hRT)                                               : the HRESULT (0 = ok)
;     _D2X_RT_FillEllipse($hRT, $fX, $fY, $fRx, $fRy, $hBrush)            : fill
;     _D2X_RT_FillGeometry($hRT, $hGeo, $hBrush)                          : fill
;     _D2X_RT_FillRectangle($hRT, $fL, $fT, $fR, $fB, $hBrush)            : fill
;     _D2X_DCRT_BindDC($hRT, $hDC, $tRect)                                : attaches an HDC and a rectangle
;     _D2X_RT_GetSize($hRT)                                               : [width, height] in pixels
;     _D2X_RT_PopClip($hRT)                                               : pop the clip rectangle
;     _D2X_RT_PushClip($hRT, $fL, $fT, $fR, $fB)                          : clip to a rectangle
;     _D2X_RT_ResetTransform($hRT)                                        : identity
;     _D2X_RT_SetTransform($hRT, $tMatrix)                                : D2D1_MATRIX_3X2_F
;     _D2X_RT_DrawRectangle($hRT, $fL, $fT, $fR, $fB, $hBrush[, $fWidth])   : stroke
;     _D2X_RT_FillRoundedRectangle($hRT, $fL, $fT, $fR, $fB, $frx, $fry, $hBrush) : fill
;     _D2X_RT_DrawRoundedRectangle($hRT, $fL, $fT, $fR, $fB, $frx, $fry, $hBrush[, $fWidth]) : stroke
;     _D2X_RT_SetAntialiasMode($hRT[, $iMode])                            : per primitive or aliased
;     _D2X_RT_GetAntialiasMode($hRT)                                      : current mode
;     _D2X_RT_Flush($hRT)                                                 : HRESULT of the flush
;     _D2X_RT_GetPixelSize($hRT)                                          : [width, height] as integers
;     _D2X_RT_GetDpi($hRT)                                                : [dpiX, dpiY]
;     _D2X_RT_SetDpi($hRT, $fDpiX, $fDpiY)                                : sets the dpi
;     _D2X_RT_GetMaximumBitmapSize($hRT)                                  : max bitmap edge
;   Bitmap
;     _D2X_RT_CreateBitmapFromMemory($hRT, $iW, $iH, $tPixels[, $iPitch])   : bitmap from premultiplied BGRA bytes
;     _D2X_RT_CreateBitmapFromWIC($hRT, $pWicSource[, $iAlphaMode])         : bitmap from an IWICBitmapSource pointer
;     _D2X_RT_DrawBitmap($hRT, $hBitmap[, $fOpacity[, $iInterpolation]])    : draws a bitmap at the origin
;   Brush
;     _D2X_Brush_GetColor($hBrush)                                        : 0xAARRGGBB of a solid brush
;     _D2X_Brush_GetOpacity($hBrush)                                      : 0..1
;     _D2X_Brush_SetColor($hBrush, $iColor)                                : recolours a solid brush
;     _D2X_Brush_SetOpacity($hBrush, $fOpacity)                            : 0..1
;     _D2X_RT_CreateGradientStopCollection($hRT, $aStops)                  : gradient stops handle
;     _D2X_RT_CreateLinearGradientBrush($hRT, $hStops, $x1, $y1, $x2, $y2) : linear gradient brush
;     _D2X_RT_CreateRadialGradientBrush($hRT, $hStops, $cx, $cy, $rx, $ry[, $ox, $oy]) : radial gradient brush
;     _D2X_RT_CreateLayer($hRT)                                           : layer handle
;     _D2X_RT_PushLayer($hRT, $hLayer[, $fOpacity])                        : start drawing in a layer
;     _D2X_RT_PopLayer($hRT)                                              : composite the layer
;   HWND render target
;     _D2X_HwndRT_CheckWindowState($hRT)                                  : 0 visible, 1 occluded
;     _D2X_HwndRT_GetHwnd($hRT)                                           : the window
;     _D2X_HwndRT_Resize($hRT, $iW, $iH)                                  : 1, or @error
;   Geometry
;     _D2X_PathGeometry_Open($hGeo)                                      : the geometry sink handle
;     _D2X_Sink_AddLine($hSink, $fX, $fY)                                 : append a point
;     _D2X_Sink_BeginFigure($hSink, $fX, $fY[, $iBegin])                   : start a figure
;     _D2X_Sink_Close($hSink)                                             : 1, or @error
;     _D2X_Sink_EndFigure($hSink[, $iEnd])                                : close the figure
;   Matrix
;     _D2X_Matrix_Identity()                                             : D2D1_MATRIX_3X2_F
;     _D2X_Matrix_Multiply($tA, $tB)                                      : A then B
;     _D2X_Matrix_Rotation($fDegrees)                                     : rotation
;     _D2X_Matrix_Scale($fX, $fY)                                         : scale
;     _D2X_Matrix_Translation($fX, $fY)                                   : translation
; -------------------------------------------------------------------------------------------------------------------------------
; ===============================================================================================================================
; Requirements: Windows 7 or later (d2d1.dll), AutoIt 3.3.18+. No external dependency.
;
; Design notes:
;   WHY DllCallAddress AND NOT ObjCreateInterface
;     Measured on this machine (2026-12-23): ObjCreateInterface crashes (0xC0000005)
;     on a valid D2D factory, even with the IUnknown IID and tag, x86 and x64, with
;     or without a GUI and COM initialized. The raw-vtable route works (it is what
;     IWICImaging does, 90 checks passing here).
;   HANDLES
;     A handle is (generation - 1) * 64 + slot, slots 1..64. After a release the
;     generation grows: an old handle is rejected forever (no double release).
;   SLOTS
;     Method slot = 3 + position in the interface (IUnknown occupies 0-2). The
;     $tagD2X_ID2D1* constants document that order; __D2X_Slot reads the pointer.
;   HRESULTS
;     Every method that returns one is checked: @error = 2 (bad handle or
;     argument), @extended = the HRESULT (for example 0x88990001 WRONG_STATE,
;     0x8899000C RECREATE_TARGET). Drawing methods return nothing.
;   COLORS
;     $iColor is 0xAARRGGBB.
; ===============================================================================================================================

#include-once

; IID of the factory, the only one needed by D2D1CreateFactory
Global Const $sIID_ID2D1Factory = '{06152247-6f50-465a-9245-118bfd3b6007}'

; structures
Global Const $tagD2X_MATRIX = 'struct; float M11; float M12; float M21; float M22; float M31; float M32; endstruct;'
Global Const $tagD2X_COLOR = 'struct; float R; float G; float B; float A; endstruct;'
Global Const $tagD2X_RECT_F = 'struct; float Left; float Top; float Right; float Bottom; endstruct;'
Global Const $tagD2X_ELLIPSE = 'struct; float X; float Y; float RadiusX; float RadiusY; endstruct;'
Global Const $tagD2X_POINT_2F = 'struct; float X; float Y; endstruct;'
Global Const $tagD2X_SIZE_F = 'struct; float Width; float Height; endstruct;'
Global Const $tagD2X_SIZE_U = 'struct; uint Width; uint Height; endstruct;'
Global Const $tagD2X_RT_PROPERTIES = 'struct; uint Type; uint PixelFormat; uint AlphaMode; float DpiX; float DpiY; uint Usage; uint MinLevel; endstruct;'
Global Const $tagD2X_HWND_RT_PROPERTIES = 'struct; hwnd Hwnd; uint Width; uint Height; uint PresentOptions; endstruct;'
Global Const $tagD2X_BRUSH_PROPERTIES = 'struct; float Opacity; float M11; float M12; float M21; float M22; float M31; float M32; endstruct;'

; --- handles -----------------------------------------------------------------------------------
Global Const $D2X_MAX = 64
Global Const $D2X_KIND_FACTORY = 1, $D2X_KIND_RT = 2, $D2X_KIND_BRUSH = 3, $D2X_KIND_GEOMETRY = 4, $D2X_KIND_SINK = 5
Global Const $D2X_KIND_BITMAP = 6, $D2X_KIND_STOPS = 7, $D2X_KIND_LAYER = 8
Global $aD2X_Ptr[$D2X_MAX + 1], $aD2X_Kind[$D2X_MAX + 1], $aD2X_Gen[$D2X_MAX + 1], $aD2X_Used[$D2X_MAX + 1]
Global $bD2X_Ready = False
Global $iD2X_LastHr = 0
Global $hD2X_Dll = 0

; Keeps d2d1.dll loaded for the whole process: DllCall loads the DLL for its
; call and UNLOADS it afterwards when it was not already loaded (measured:
; GetModuleHandleW('d2d1.dll') = 0 right after a successful D2D1CreateFactory),
; which leaves every created object with a vtable pointing into freed memory.
Func __D2X_EnsureDll()
	If $hD2X_Dll <> 0 Then Return 1
	Local $h = DllOpen('d2d1.dll')
	If $h = -1 Then Return SetError(1, 0, 0)
	$hD2X_Dll = $h
	Return 1
EndFunc

Func __D2X_EnsureInit()
	If $bD2X_Ready Then Return
	For $k = 1 To $D2X_MAX
		$aD2X_Gen[$k] = 1
		$aD2X_Used[$k] = False
		$aD2X_Ptr[$k] = 0
		$aD2X_Kind[$k] = 0
	Next
	$bD2X_Ready = True
EndFunc

; slot of a live handle, 0 otherwise
Func __D2X_Resolve($h, $iKind = 0)
	If $h <= 0 Then Return 0
	Local $iSlot = Mod($h - 1, $D2X_MAX) + 1
	Local $iGen = Int(($h - 1) / $D2X_MAX) + 1
	If Not $aD2X_Used[$iSlot] Then Return 0
	If $aD2X_Gen[$iSlot] <> $iGen Then Return 0
	If $iKind And $aD2X_Kind[$iSlot] <> $iKind Then Return 0
	Return $iSlot
EndFunc

Func __D2X_Attach($pObject, $iKind)
	__D2X_EnsureInit()
	If $pObject = 0 Then Return 0
	For $k = 1 To $D2X_MAX
		If $aD2X_Used[$k] Then ContinueLoop
		$aD2X_Used[$k] = True
		$aD2X_Ptr[$k] = $pObject
		$aD2X_Kind[$k] = $iKind
		Return ($aD2X_Gen[$k] - 1) * $D2X_MAX + $k
	Next
	Return SetError(3, 0, 0)
EndFunc

; address of a method: vtable entry $iSlot of the object
Func __D2X_Slot($pObject, $iSlot)
	Local $iPtr = 4
	If @AutoItX64 Then $iPtr = 8
	Local $pVtbl = DllStructGetData(DllStructCreate('ptr', $pObject), 1)
	Return DllStructGetData(DllStructCreate('ptr', $pVtbl + $iSlot * $iPtr), 1)
EndFunc

Func __D2X_ReleasePtr($pObject)
	If $pObject = 0 Then Return 1
	DllCallAddress('dword:stdcall', __D2X_Slot($pObject, 2), 'ptr', $pObject)
	Return 1
EndFunc

Func __D2X_Hr($aCall)
	If Not IsArray($aCall) Then Return -2147467259 ; E_FAIL
	Local $hr = $aCall[0]
	If $hr < 0 Then Return $hr
	Return $hr
EndFunc

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Alive
; Description ...: Whether a handle is still valid (slot alive and generation match).
; Syntax ........: _D2X_Alive($h)
; Parameters ....: $h - Any handle.
; Return values .: True or False.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_Alive($h)
	__D2X_EnsureInit()
	Return (__D2X_Resolve($h) > 0)
EndFunc   ;==>_D2X_Alive

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Release
; Description ...: Releases one handle (the COM object is released, the slot gets a new generation).
; Syntax ........: _D2X_Release($h)
; Parameters ....: $h - A handle from any _D2X_ creation function.
; Return values .: Success: 1. Failure: 0 with @error = 2 (dead or invalid handle).
; Author ........: Numeric1
; Remarks .......: Releasing twice is an error, never a corruption.
; ===============================================================================================================================
Func _D2X_Release($h)
	__D2X_EnsureInit()
	Local $i = __D2X_Resolve($h)
	If $i = 0 Then Return SetError(2, 0, 0)
	__D2X_ReleasePtr($aD2X_Ptr[$i])
	$aD2X_Used[$i] = False
	$aD2X_Ptr[$i] = 0
	$aD2X_Kind[$i] = 0
	$aD2X_Gen[$i] += 1
	Return 1
EndFunc   ;==>_D2X_Release

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_CreateFactory
; Description ...: Creates the Direct2D factory (D2D1CreateFactory), the root of every object.
; Syntax ........: _D2X_CreateFactory([$iType = 0])
; Parameters ....: $iType - 0 single-threaded (default), 1 multi-threaded.
; Return values .: Success: the factory handle. Failure: 0 with @error = 1 (DllCall) or 2 (@extended = HRESULT).
; Author ........: Numeric1
; Remarks .......: Call it once and keep it: every object is created from it.
; ===============================================================================================================================
Func _D2X_CreateFactory($iType = 0)
	__D2X_EnsureInit()
	Local $tIID = DllStructCreate('dword Data1; word Data2; word Data3; byte Data4[8]')
	Local $a = StringSplit(StringRegExpReplace($sIID_ID2D1Factory, '[{}]', ''), '-')
	DllStructSetData($tIID, 'Data1', Number('0x' & $a[1]))
	DllStructSetData($tIID, 'Data2', Number('0x' & $a[2]))
	DllStructSetData($tIID, 'Data3', Number('0x' & $a[3]))
	Local $s4 = $a[4] & $a[5]
	For $k = 1 To 8
		DllStructSetData($tIID, 'Data4', Number('0x' & StringMid($s4, $k * 2 - 1, 2)), $k)
	Next
	Local $tOptions = DllStructCreate('uint DebugLevel')
	Local $tFactory = DllStructCreate('ptr')
	If Not __D2X_EnsureDll() Then Return SetError(1, 0, 0)
	Local $aCall = DllCall($hD2X_Dll, 'long', 'D2D1CreateFactory', 'int', $iType, _
			'ptr', DllStructGetPtr($tIID), 'ptr', DllStructGetPtr($tOptions), 'ptr', DllStructGetPtr($tFactory))
	If @error Then Return SetError(1, @error, 0)
	If $aCall[0] <> 0 Then Return SetError(2, $aCall[0], 0)
	Local $pFactory = DllStructGetData($tFactory, 1)
	If Not $pFactory Then Return SetError(2, 0, 0)
	Return __D2X_Attach($pFactory, $D2X_KIND_FACTORY)
EndFunc   ;==>_D2X_CreateFactory

; 0xAARRGGBB -> D2D1_COLOR_F
Func __D2X_Color($iColor)
	Local $iA = BitAND(BitShift($iColor, 24), 0xFF), $iR = BitAND(BitShift($iColor, 16), 0xFF)
	Local $iG = BitAND(BitShift($iColor, 8), 0xFF), $iB = BitAND($iColor, 0xFF)
	Local $t = DllStructCreate($tagD2X_COLOR)
	DllStructSetData($t, 'R', $iR / 255)
	DllStructSetData($t, 'G', $iG / 255)
	DllStructSetData($t, 'B', $iB / 255)
	DllStructSetData($t, 'A', $iA / 255)
	Return $t
EndFunc

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Factory_CreateHwndRenderTarget
; Description ...: Render target drawing directly into a window (factory slot 14).
; Syntax ........: _D2X_Factory_CreateHwndRenderTarget($hFactory, $hWnd[, $iWidth = 0[, $iHeight = 0]])
; Parameters ....: $hFactory - From _D2X_CreateFactory.
;                  $hWnd     - The window.
;                  $iWidth, $iHeight - Pixel size (0 = the client area).
; Return values .: Success: the render target handle.
;                  Failure: 0 with @error = 2 (@extended = HRESULT) or 3 (handle table full).
; Author ........: Numeric1
; Remarks .......: A $D2DERR_RECREATE_TARGET from _D2X_RT_EndDraw means the device
;                  was lost: release the target and create it again.
; ===============================================================================================================================
Func _D2X_Factory_CreateHwndRenderTarget($hFactory, $hWnd, $iWidth = 0, $iHeight = 0)
	Local $i = __D2X_Resolve($hFactory, $D2X_KIND_FACTORY)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $pFactory = $aD2X_Ptr[$i]
	If $iWidth = 0 Or $iHeight = 0 Then
		Local $tRect = DllStructCreate('long Left; long Top; long Right; long Bottom')
		DllCall('user32.dll', 'bool', 'GetClientRect', 'hwnd', $hWnd, 'ptr', DllStructGetPtr($tRect))
		If $iWidth = 0 Then $iWidth = DllStructGetData($tRect, 'Right')
		If $iHeight = 0 Then $iHeight = DllStructGetData($tRect, 'Bottom')
	EndIf
	If $iWidth < 1 Then $iWidth = 1
	If $iHeight < 1 Then $iHeight = 1
	Local $tRt = DllStructCreate($tagD2X_RT_PROPERTIES)
	DllStructSetData($tRt, 'Type', 0)
	DllStructSetData($tRt, 'PixelFormat', 87) ; DXGI_FORMAT_B8G8R8A8_UNORM
	DllStructSetData($tRt, 'AlphaMode', 1) ; premultiplied
	Local $tHwnd = DllStructCreate($tagD2X_HWND_RT_PROPERTIES)
	DllStructSetData($tHwnd, 'Hwnd', $hWnd)
	DllStructSetData($tHwnd, 'Width', $iWidth)
	DllStructSetData($tHwnd, 'Height', $iHeight)
	Local $tOut = DllStructCreate('ptr')
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($pFactory, 14), 'ptr', $pFactory, _
			'ptr', DllStructGetPtr($tRt), 'ptr', DllStructGetPtr($tHwnd), 'ptr', DllStructGetPtr($tOut))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	Local $pTarget = DllStructGetData($tOut, 1)
	If $hr <> 0 Or $pTarget = 0 Then Return SetError(2, $hr, 0)
	Return __D2X_Attach($pTarget, $D2X_KIND_RT)
EndFunc   ;==>_D2X_Factory_CreateHwndRenderTarget

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Factory_CreateDCRenderTarget
; Description ...: Render target that draws into any GDI device context (factory slot 16).
; Syntax ........: _D2X_Factory_CreateDCRenderTarget($hFactory)
; Parameters ....: $hFactory - From _D2X_CreateFactory.
; Return values .: Success: the render target handle. Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; Remarks .......: The universal bridge: a memory DC, a control DC, a printer DC. Bind one with
;                  _D2X_DCRT_BindDC before the first BeginDraw.
; Related .......: _D2X_DCRT_BindDC
; ===============================================================================================================================
Func _D2X_Factory_CreateDCRenderTarget($hFactory)
	Local $i = __D2X_Resolve($hFactory, $D2X_KIND_FACTORY)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tRt = DllStructCreate($tagD2X_RT_PROPERTIES)
	DllStructSetData($tRt, 'Type', 0)
	DllStructSetData($tRt, 'PixelFormat', 87) ; B8G8R8A8_UNORM
	DllStructSetData($tRt, 'AlphaMode', 1) ; premultiplied
	DllStructSetData($tRt, 'Usage', 2) ; D2D1_RENDER_TARGET_USAGE_GDI_COMPATIBLE
	Local $tOut = DllStructCreate('ptr')
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 16), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tRt), 'ptr', DllStructGetPtr($tOut))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	If $hr <> 0 Or DllStructGetData($tOut, 1) = 0 Then Return SetError(2, $hr, 0)
	Return __D2X_Attach(DllStructGetData($tOut, 1), $D2X_KIND_RT)
EndFunc   ;==>_D2X_Factory_CreateDCRenderTarget

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_DCRT_BindDC
; Description ...: Attaches a DC and the sub-rectangle to draw into (DC target slot 57).
; Syntax ........: _D2X_DCRT_BindDC($hRT, $hDC, $tRect)
; Parameters ....: $hRT  - From _D2X_Factory_CreateDCRenderTarget.
;                  $hDC  - A device context (memory DC, control DC...).
;                  $tRect - DllStruct RECT (left, top, right, bottom) in the DC.
; Return values .: Success: 1. Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; Remarks .......: The DC and the rectangle must stay valid while drawing.
; ===============================================================================================================================
Func _D2X_DCRT_BindDC($hRT, $hDC, $tRect)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 57), 'ptr', $aD2X_Ptr[$i], _
			'handle', $hDC, 'ptr', DllStructGetPtr($tRect))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	If $hr <> 0 Then Return SetError(2, $hr, 0)
	Return 1
EndFunc   ;==>_D2X_DCRT_BindDC

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_PushClip
; Description ...: Clips the following drawing to a rectangle (render target slot 45).
; Syntax ........: _D2X_RT_PushClip($hRT, $fLeft, $fTop, $fRight, $fBottom)
; Parameters ....: $hRT - A render target. $fLeft..$fBottom - the clip in DIPs.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; Remarks .......: Must be popped (by _D2X_RT_PopClip) before EndDraw.
; ===============================================================================================================================
Func _D2X_RT_PushClip($hRT, $fLeft, $fTop, $fRight, $fBottom)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tRect = DllStructCreate($tagD2X_RECT_F)
	DllStructSetData($tRect, 'Left', $fLeft)
	DllStructSetData($tRect, 'Top', $fTop)
	DllStructSetData($tRect, 'Right', $fRight)
	DllStructSetData($tRect, 'Bottom', $fBottom)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 45), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tRect), 'dword', 0) ; antialias mode per primitive
	Return 1
EndFunc   ;==>_D2X_RT_PushClip

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_PopClip
; Description ...: Removes the last clip rectangle (render target slot 46).
; Syntax ........: _D2X_RT_PopClip($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_PopClip($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 46), 'ptr', $aD2X_Ptr[$i])
	Return 1
EndFunc   ;==>_D2X_RT_PopClip

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Factory_CreatePathGeometry
; Description ...: Empty path geometry (factory slot 10), filled through its sink.
; Syntax ........: _D2X_Factory_CreatePathGeometry($hFactory)
; Parameters ....: $hFactory - From _D2X_CreateFactory.
; Return values .: Success: the geometry handle. Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; Related .......: _D2X_PathGeometry_Open
; ===============================================================================================================================
Func _D2X_Factory_CreatePathGeometry($hFactory)
	Local $i = __D2X_Resolve($hFactory, $D2X_KIND_FACTORY)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tOut = DllStructCreate('ptr')
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 10), 'ptr', $aD2X_Ptr[$i], 'ptr', DllStructGetPtr($tOut))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	If $hr <> 0 Or DllStructGetData($tOut, 1) = 0 Then Return SetError(2, $hr, 0)
	Return __D2X_Attach(DllStructGetData($tOut, 1), $D2X_KIND_GEOMETRY)
EndFunc   ;==>_D2X_Factory_CreatePathGeometry

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_BeginDraw
; Description ...: Starts a frame (render target slot 48).
; Syntax ........: _D2X_RT_BeginDraw($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; Remarks .......: Every BeginDraw must be closed by _D2X_RT_EndDraw.
; ===============================================================================================================================
Func _D2X_RT_BeginDraw($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 48), 'ptr', $aD2X_Ptr[$i])
	Return 1
EndFunc   ;==>_D2X_RT_BeginDraw

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_EndDraw
; Description ...: Ends the frame and RETURNS the HRESULT (render target slot 49).
; Syntax ........: _D2X_RT_EndDraw($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: The HRESULT: 0 on success, 0x8899000C (RECREATE_TARGET) when the device
;                  was lost, other D2D errors otherwise. -1 with @error = 2 for a bad handle.
; Author ........: Numeric1
; Remarks .......: AutoIt shows the HRESULT as a signed number: compare with
;                  Number('0x8899000C') or with $D2DERR_RECREATE_TARGET if you define it.
; ===============================================================================================================================
Func _D2X_RT_EndDraw($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, -1)
	Local $tTag1 = DllStructCreate('uint64'), $tTag2 = DllStructCreate('uint64')
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 49), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tTag1), 'ptr', DllStructGetPtr($tTag2))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	Return $hr
EndFunc   ;==>_D2X_RT_EndDraw

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_Clear
; Description ...: Fills the whole target with one colour (render target slot 47).
; Syntax ........: _D2X_RT_Clear($hRT[, $iColor = 0xFF000000])
; Parameters ....: $hRT    - A render target.
;                  $iColor - 0xAARRGGBB.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_Clear($hRT, $iColor = 0xFF000000)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tColor = __D2X_Color($iColor)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 47), 'ptr', $aD2X_Ptr[$i], 'ptr', DllStructGetPtr($tColor))
	Return 1
EndFunc   ;==>_D2X_RT_Clear

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_CreateSolidColorBrush
; Description ...: Solid colour brush (render target slot 8), HRESULT checked.
; Syntax ........: _D2X_RT_CreateSolidColorBrush($hRT, $iColor[, $fOpacity = 1])
; Parameters ....: $hRT      - A render target.
;                  $iColor   - 0xAARRGGBB.
;                  $fOpacity - 0..1.
; Return values .: Success: the brush handle. Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_CreateSolidColorBrush($hRT, $iColor, $fOpacity = 1)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tColor = __D2X_Color($iColor)
	Local $tProps = DllStructCreate($tagD2X_BRUSH_PROPERTIES)
	DllStructSetData($tProps, 'Opacity', $fOpacity)
	DllStructSetData($tProps, 'M11', 1)
	DllStructSetData($tProps, 'M22', 1)
	Local $tOut = DllStructCreate('ptr')
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 8), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tColor), 'ptr', DllStructGetPtr($tProps), 'ptr', DllStructGetPtr($tOut))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	If $hr <> 0 Or DllStructGetData($tOut, 1) = 0 Then Return SetError(2, $hr, 0)
	Return __D2X_Attach(DllStructGetData($tOut, 1), $D2X_KIND_BRUSH)
EndFunc   ;==>_D2X_RT_CreateSolidColorBrush

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_FillRectangle
; Description ...: Fills a rectangle (render target slot 17).
; Syntax ........: _D2X_RT_FillRectangle($hRT, $fLeft, $fTop, $fRight, $fBottom, $hBrush)
; Parameters ....: $hRT - A render target. $fLeft..$fBottom - the rectangle in DIPs.
;                  $hBrush - From _D2X_RT_CreateSolidColorBrush.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_FillRectangle($hRT, $fLeft, $fTop, $fRight, $fBottom, $hBrush)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Or $j = 0 Then Return SetError(2, 0, 0)
	Local $tRect = DllStructCreate($tagD2X_RECT_F)
	DllStructSetData($tRect, 'Left', $fLeft)
	DllStructSetData($tRect, 'Top', $fTop)
	DllStructSetData($tRect, 'Right', $fRight)
	DllStructSetData($tRect, 'Bottom', $fBottom)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 17), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tRect), 'ptr', $aD2X_Ptr[$j])
	Return 1
EndFunc   ;==>_D2X_RT_FillRectangle

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_FillEllipse
; Description ...: Fills an ellipse (render target slot 21).
; Syntax ........: _D2X_RT_FillEllipse($hRT, $fX, $fY, $fRadiusX, $fRadiusY, $hBrush)
; Parameters ....: $hRT - A render target. $fX, $fY - centre. $fRadiusX, $fRadiusY - radii.
;                  $hBrush - The brush.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_FillEllipse($hRT, $fX, $fY, $fRadiusX, $fRadiusY, $hBrush)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Or $j = 0 Then Return SetError(2, 0, 0)
	Local $tEll = DllStructCreate($tagD2X_ELLIPSE)
	DllStructSetData($tEll, 'X', $fX)
	DllStructSetData($tEll, 'Y', $fY)
	DllStructSetData($tEll, 'RadiusX', $fRadiusX)
	DllStructSetData($tEll, 'RadiusY', $fRadiusY)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 21), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tEll), 'ptr', $aD2X_Ptr[$j])
	Return 1
EndFunc   ;==>_D2X_RT_FillEllipse

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_DrawEllipse
; Description ...: Strokes an ellipse (render target slot 20).
; Syntax ........: _D2X_RT_DrawEllipse($hRT, $fX, $fY, $fRadiusX, $fRadiusY, $hBrush[, $fWidth = 1])
; Parameters ....: $hRT - A render target. $fX..$fRadiusY - the ellipse. $hBrush - The brush.
;                  $fWidth - Stroke width.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_DrawEllipse($hRT, $fX, $fY, $fRadiusX, $fRadiusY, $hBrush, $fWidth = 1)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Or $j = 0 Then Return SetError(2, 0, 0)
	Local $tEll = DllStructCreate($tagD2X_ELLIPSE)
	DllStructSetData($tEll, 'X', $fX)
	DllStructSetData($tEll, 'Y', $fY)
	DllStructSetData($tEll, 'RadiusX', $fRadiusX)
	DllStructSetData($tEll, 'RadiusY', $fRadiusY)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 20), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tEll), 'ptr', $aD2X_Ptr[$j], 'float', $fWidth, 'ptr', 0)
	Return 1
EndFunc   ;==>_D2X_RT_DrawEllipse

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_DrawText
; Description ...: Draws text with a DirectWrite format (render target slot 27).
; Syntax ........: _D2X_RT_DrawText($hRT, $sText, $pTextFormat, $tRect, $hBrush[, $iOptions = 0])
; Parameters ....: $hRT         - A render target.
;                  $sText       - The text.
;                  $pTextFormat - RAW IDWriteTextFormat pointer (DWriteEx: _DW_Ptr($hFormat)).
;                  $tRect       - DllStruct RECT_F (the layout rectangle, in DIPs).
;                  $hBrush      - The text brush.
;                  $iOptions    - D2D1_DRAW_TEXT_OPTIONS (0 none).
; Return values .: Success: 1. Failure: 0 with @error = 2 (bad handle or format).
; Author ........: Numeric1
; Remarks .......: D2DEx stays independent of DWriteEx: it only receives a pointer.
; Related .......: _D2X_RT_BeginDraw
; ===============================================================================================================================
Func _D2X_RT_DrawText($hRT, $sText, $pTextFormat, $tRect, $hBrush, $iOptions = 0)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Or $j = 0 Or $pTextFormat = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 27), 'ptr', $aD2X_Ptr[$i], _
			'wstr', $sText, 'uint', StringLen($sText), 'ptr', $pTextFormat, 'ptr', DllStructGetPtr($tRect), _
			'ptr', $aD2X_Ptr[$j], 'dword', $iOptions, 'dword', 0)
	Return 1
EndFunc   ;==>_D2X_RT_DrawText

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_DrawTextLayout
; Description ...: Draws a prepared DirectWrite text layout at an origin (render target slot 28).
; Syntax ........: _D2X_RT_DrawTextLayout($hRT, $fX, $fY, $pTextLayout, $hBrush[, $iOptions = 0])
; Parameters ....: $hRT         - A render target.
;                  $fX, $fY      - Origin of the layout in DIPs (top-left corner).
;                  $pTextLayout - RAW IDWriteTextLayout pointer (DWriteEx: _DW_Ptr($hLayout)).
;                  $hBrush      - The text brush.
;                  $iOptions    - D2D1_DRAW_TEXT_OPTIONS (0 none).
; Return values .: Success: 1. Failure: 0 with @error = 2 (bad handle or layout pointer).
; Author ........: Numeric1
; Remarks .......: Unlike _D2X_RT_DrawText, the layout already carries the text, the format,
;                  the wrapping width and the height. D2DEx stays independent of DWriteEx.
; Related .......: _D2X_RT_DrawText, _D2X_RT_BeginDraw
; ===============================================================================================================================
Func _D2X_RT_DrawTextLayout($hRT, $fX, $fY, $pTextLayout, $hBrush, $iOptions = 0)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Or $j = 0 Or $pTextLayout = 0 Then Return SetError(2, 0, 0)
	Local $tOrigin = DllStructCreate($tagD2X_POINT_2F)
	DllStructSetData($tOrigin, 'X', $fX)
	DllStructSetData($tOrigin, 'Y', $fY)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 28), 'ptr', $aD2X_Ptr[$i], _
			'struct', $tOrigin, 'ptr', $pTextLayout, 'ptr', $aD2X_Ptr[$j], 'dword', $iOptions)
	Return 1
EndFunc   ;==>_D2X_RT_DrawTextLayout

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_DrawLine
; Description ...: Draws one line (render target slot 15; the two points are passed BY VALUE).
; Syntax ........: _D2X_RT_DrawLine($hRT, $fX1, $fY1, $fX2, $fY2, $hBrush[, $fWidth = 1])
; Parameters ....: $hRT - A render target. $fX1..$fY2 - endpoints. $hBrush - The brush.
;                  $fWidth - Stroke width.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_DrawLine($hRT, $fX1, $fY1, $fX2, $fY2, $hBrush, $fWidth = 1)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Or $j = 0 Then Return SetError(2, 0, 0)
	Local $tP1 = DllStructCreate('float X; float Y'), $tP2 = DllStructCreate('float X; float Y')
	DllStructSetData($tP1, 'X', $fX1)
	DllStructSetData($tP1, 'Y', $fY1)
	DllStructSetData($tP2, 'X', $fX2)
	DllStructSetData($tP2, 'Y', $fY2)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 15), 'ptr', $aD2X_Ptr[$i], _
			'struct', $tP1, 'struct', $tP2, 'ptr', $aD2X_Ptr[$j], 'float', $fWidth, 'ptr', 0)
	Return 1
EndFunc   ;==>_D2X_RT_DrawLine

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_FillGeometry
; Description ...: Fills a geometry (render target slot 23).
; Syntax ........: _D2X_RT_FillGeometry($hRT, $hGeometry, $hBrush)
; Parameters ....: $hRT - A render target. $hGeometry - From _D2X_Factory_CreatePathGeometry.
;                  $hBrush - The brush.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_FillGeometry($hRT, $hGeometry, $hBrush)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hGeometry, $D2X_KIND_GEOMETRY), $k = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Or $j = 0 Or $k = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 23), 'ptr', $aD2X_Ptr[$i], _
			'ptr', $aD2X_Ptr[$j], 'ptr', $aD2X_Ptr[$k], 'ptr', 0)
	Return 1
EndFunc   ;==>_D2X_RT_FillGeometry

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_DrawGeometry
; Description ...: Strokes a geometry (render target slot 22).
; Syntax ........: _D2X_RT_DrawGeometry($hRT, $hGeometry, $hBrush[, $fWidth = 1])
; Parameters ....: $hRT - A render target. $hGeometry - The geometry. $hBrush - The brush.
;                  $fWidth - Stroke width.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_DrawGeometry($hRT, $hGeometry, $hBrush, $fWidth = 1)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hGeometry, $D2X_KIND_GEOMETRY), $k = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Or $j = 0 Or $k = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 22), 'ptr', $aD2X_Ptr[$i], _
			'ptr', $aD2X_Ptr[$j], 'ptr', $aD2X_Ptr[$k], 'float', $fWidth, 'ptr', 0)
	Return 1
EndFunc   ;==>_D2X_RT_DrawGeometry

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_SetTransform
; Description ...: Applies a world transform (render target slot 30).
; Syntax ........: _D2X_RT_SetTransform($hRT, $tMatrix)
; Parameters ....: $hRT - A render target. $tMatrix - D2D1_MATRIX_3X2_F (from _D2X_Matrix_*).
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_SetTransform($hRT, $tMatrix)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 30), 'ptr', $aD2X_Ptr[$i], 'ptr', DllStructGetPtr($tMatrix))
	Return 1
EndFunc   ;==>_D2X_RT_SetTransform

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_ResetTransform
; Description ...: Back to the identity transform.
; Syntax ........: _D2X_RT_ResetTransform($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_ResetTransform($hRT)
	Return _D2X_RT_SetTransform($hRT, _D2X_Matrix_Identity())
EndFunc   ;==>_D2X_RT_ResetTransform

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_GetSize
; Description ...: Size of the target in pixels (render target slot 53).
; Syntax ........: _D2X_RT_GetSize($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: Success: array [width, height]. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_GetSize($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tSize = DllStructCreate($tagD2X_SIZE_F)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 53), 'ptr', $aD2X_Ptr[$i], 'ptr', DllStructGetPtr($tSize))
	Local $a[2] = [DllStructGetData($tSize, 'Width'), DllStructGetData($tSize, 'Height')]
	Return $a
EndFunc   ;==>_D2X_RT_GetSize

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_HwndRT_Resize
; Description ...: Resizes an HWND render target (slot 58), HRESULT checked.
; Syntax ........: _D2X_HwndRT_Resize($hRT, $iWidth, $iHeight)
; Parameters ....: $hRT - An HWND render target. $iWidth, $iHeight - new size in pixels.
; Return values .: Success: 1. Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_HwndRT_Resize($hRT, $iWidth, $iHeight)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tSize = DllStructCreate($tagD2X_SIZE_U)
	DllStructSetData($tSize, 'Width', $iWidth)
	DllStructSetData($tSize, 'Height', $iHeight)
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 58), 'ptr', $aD2X_Ptr[$i], 'ptr', DllStructGetPtr($tSize))
	Local $hr = __D2X_Hr($aCall)
	If $hr <> 0 Then Return SetError(2, $hr, 0)
	Return 1
EndFunc   ;==>_D2X_HwndRT_Resize

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_HwndRT_GetHwnd
; Description ...: The window behind an HWND render target (slot 59).
; Syntax ........: _D2X_HwndRT_GetHwnd($hRT)
; Parameters ....: $hRT - An HWND render target.
; Return values .: The window handle, or 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_HwndRT_GetHwnd($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	Return DllCallAddress('hwnd:stdcall', __D2X_Slot($aD2X_Ptr[$i], 59), 'ptr', $aD2X_Ptr[$i])[0]
EndFunc   ;==>_D2X_HwndRT_GetHwnd

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_HwndRT_CheckWindowState
; Description ...: Whether the window can be drawn (slot 57): a fully occluded window may skip frames.
; Syntax ........: _D2X_HwndRT_CheckWindowState($hRT)
; Parameters ....: $hRT - An HWND render target.
; Return values .: 0 when visible, 1 (D2D1_WINDOW_STATE_OCCLUDED) otherwise; -1 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_HwndRT_CheckWindowState($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, -1)
	Return DllCallAddress('uint:stdcall', __D2X_Slot($aD2X_Ptr[$i], 57), 'ptr', $aD2X_Ptr[$i])[0]
EndFunc   ;==>_D2X_HwndRT_CheckWindowState

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_PathGeometry_Open
; Description ...: Opens the sink used to add figures and lines (path geometry slot 17).
; Syntax ........: _D2X_PathGeometry_Open($hGeometry)
; Parameters ....: $hGeometry - From _D2X_Factory_CreatePathGeometry.
; Return values .: Success: the sink handle (release it when finished). Failure: 0 with @error = 2.
; Author ........: Numeric1
; Related .......: _D2X_Sink_BeginFigure, _D2X_Sink_AddLine, _D2X_Sink_EndFigure, _D2X_Sink_Close
; ===============================================================================================================================
Func _D2X_PathGeometry_Open($hGeometry)
	Local $i = __D2X_Resolve($hGeometry, $D2X_KIND_GEOMETRY)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tOut = DllStructCreate('ptr')
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 17), 'ptr', $aD2X_Ptr[$i], 'ptr', DllStructGetPtr($tOut))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	If $hr <> 0 Or DllStructGetData($tOut, 1) = 0 Then Return SetError(2, $hr, 0)
	Return __D2X_Attach(DllStructGetData($tOut, 1), $D2X_KIND_SINK)
EndFunc   ;==>_D2X_PathGeometry_Open

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Sink_BeginFigure
; Description ...: Starts a figure at a point (sink slot 5; the point is BY VALUE).
; Syntax ........: _D2X_Sink_BeginFigure($hSink, $fX, $fY[, $iBegin = 1])
; Parameters ....: $hSink - From _D2X_PathGeometry_Open. $fX, $fY - start point.
;                  $iBegin - 0 filled, 1 hollow (default, for an open stroke).
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_Sink_BeginFigure($hSink, $fX, $fY, $iBegin = 1)
	Local $i = __D2X_Resolve($hSink, $D2X_KIND_SINK)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tPoint = DllStructCreate($tagD2X_POINT_2F)
	DllStructSetData($tPoint, 'X', $fX)
	DllStructSetData($tPoint, 'Y', $fY)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 5), 'ptr', $aD2X_Ptr[$i], 'struct', $tPoint, 'dword', $iBegin)
	Return 1
EndFunc   ;==>_D2X_Sink_BeginFigure

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Sink_AddLine
; Description ...: Appends one point to the current figure (sink slot 10; BY VALUE).
; Syntax ........: _D2X_Sink_AddLine($hSink, $fX, $fY)
; Parameters ....: $hSink - The sink. $fX, $fY - the point.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_Sink_AddLine($hSink, $fX, $fY)
	Local $i = __D2X_Resolve($hSink, $D2X_KIND_SINK)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tPoint = DllStructCreate($tagD2X_POINT_2F)
	DllStructSetData($tPoint, 'X', $fX)
	DllStructSetData($tPoint, 'Y', $fY)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 10), 'ptr', $aD2X_Ptr[$i], 'struct', $tPoint)
	Return 1
EndFunc   ;==>_D2X_Sink_AddLine

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Sink_EndFigure
; Description ...: Ends the current figure (sink slot 8).
; Syntax ........: _D2X_Sink_EndFigure($hSink[, $iEnd = 1])
; Parameters ....: $hSink - The sink. $iEnd - 0 open, 1 closed (default).
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_Sink_EndFigure($hSink, $iEnd = 1)
	Local $i = __D2X_Resolve($hSink, $D2X_KIND_SINK)
	If $i = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 8), 'ptr', $aD2X_Ptr[$i], 'dword', $iEnd)
	Return 1
EndFunc   ;==>_D2X_Sink_EndFigure

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Sink_Close
; Description ...: Closes the sink, HRESULT checked (sink slot 9): the geometry is then usable.
; Syntax ........: _D2X_Sink_Close($hSink)
; Parameters ....: $hSink - The sink.
; Return values .: Success: 1. Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_Sink_Close($hSink)
	Local $i = __D2X_Resolve($hSink, $D2X_KIND_SINK)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 9), 'ptr', $aD2X_Ptr[$i])
	Local $hr = __D2X_Hr($aCall)
	If $hr <> 0 Then Return SetError(2, $hr, 0)
	Return 1
EndFunc   ;==>_D2X_Sink_Close

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_DrawRectangle
; Description ...: Strokes a rectangle (render target slot 16).
; Syntax ........: _D2X_RT_DrawRectangle($hRT, $fLeft, $fTop, $fRight, $fBottom, $hBrush[, $fWidth = 1])
; Parameters ....: $hRT - A render target. $fLeft..$fBottom - the rectangle in DIPs.
;                  $hBrush - The brush. $fWidth - Stroke width.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_DrawRectangle($hRT, $fLeft, $fTop, $fRight, $fBottom, $hBrush, $fWidth = 1)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Or $j = 0 Then Return SetError(2, 0, 0)
	Local $tRect = DllStructCreate($tagD2X_RECT_F)
	DllStructSetData($tRect, 'Left', $fLeft)
	DllStructSetData($tRect, 'Top', $fTop)
	DllStructSetData($tRect, 'Right', $fRight)
	DllStructSetData($tRect, 'Bottom', $fBottom)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 16), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tRect), 'ptr', $aD2X_Ptr[$j], 'float', $fWidth, 'ptr', 0)
	Return 1
EndFunc   ;==>_D2X_RT_DrawRectangle

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_FillRoundedRectangle
; Description ...: Fills a rounded rectangle (render target slot 19).
; Syntax ........: _D2X_RT_FillRoundedRectangle($hRT, $fLeft, $fTop, $fRight, $fBottom, $fRadiusX, $fRadiusY, $hBrush)
; Parameters ....: $hRT - A render target. $fLeft..$fBottom - the rectangle in DIPs.
;                  $fRadiusX, $fRadiusY - corner radii. $hBrush - The brush.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_FillRoundedRectangle($hRT, $fLeft, $fTop, $fRight, $fBottom, $fRadiusX, $fRadiusY, $hBrush)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Or $j = 0 Then Return SetError(2, 0, 0)
	Local $tRR = DllStructCreate('struct; float Left; float Top; float Right; float Bottom; float RadiusX; float RadiusY; endstruct;')
	DllStructSetData($tRR, 'Left', $fLeft)
	DllStructSetData($tRR, 'Top', $fTop)
	DllStructSetData($tRR, 'Right', $fRight)
	DllStructSetData($tRR, 'Bottom', $fBottom)
	DllStructSetData($tRR, 'RadiusX', $fRadiusX)
	DllStructSetData($tRR, 'RadiusY', $fRadiusY)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 19), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tRR), 'ptr', $aD2X_Ptr[$j])
	Return 1
EndFunc   ;==>_D2X_RT_FillRoundedRectangle

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_DrawRoundedRectangle
; Description ...: Strokes a rounded rectangle (render target slot 18).
; Syntax ........: _D2X_RT_DrawRoundedRectangle($hRT, $fLeft, $fTop, $fRight, $fBottom, $fRadiusX, $fRadiusY, $hBrush[, $fWidth = 1])
; Parameters ....: $hRT - A render target. $fLeft..$fBottom - the rectangle in DIPs.
;                  $fRadiusX, $fRadiusY - corner radii. $hBrush - The brush.
;                  $fWidth - Stroke width.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_DrawRoundedRectangle($hRT, $fLeft, $fTop, $fRight, $fBottom, $fRadiusX, $fRadiusY, $hBrush, $fWidth = 1)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Or $j = 0 Then Return SetError(2, 0, 0)
	Local $tRR = DllStructCreate('struct; float Left; float Top; float Right; float Bottom; float RadiusX; float RadiusY; endstruct;')
	DllStructSetData($tRR, 'Left', $fLeft)
	DllStructSetData($tRR, 'Top', $fTop)
	DllStructSetData($tRR, 'Right', $fRight)
	DllStructSetData($tRR, 'Bottom', $fBottom)
	DllStructSetData($tRR, 'RadiusX', $fRadiusX)
	DllStructSetData($tRR, 'RadiusY', $fRadiusY)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 18), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tRR), 'ptr', $aD2X_Ptr[$j], 'float', $fWidth, 'ptr', 0)
	Return 1
EndFunc   ;==>_D2X_RT_DrawRoundedRectangle

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_SetAntialiasMode
; Description ...: Sets the antialias mode of the target (render target slot 32).
; Syntax ........: _D2X_RT_SetAntialiasMode($hRT[, $iMode = 0])
; Parameters ....: $hRT - A render target. $iMode - 0 per primitive (default), 1 aliased.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_SetAntialiasMode($hRT, $iMode = 0)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 32), 'ptr', $aD2X_Ptr[$i], 'dword', $iMode)
	Return 1
EndFunc   ;==>_D2X_RT_SetAntialiasMode

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_GetAntialiasMode
; Description ...: Reads the antialias mode of the target (render target slot 33).
; Syntax ........: _D2X_RT_GetAntialiasMode($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: 0 per primitive, 1 aliased; -1 with @error = 2 (bad handle).
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_GetAntialiasMode($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, -1)
	Return DllCallAddress('uint:stdcall', __D2X_Slot($aD2X_Ptr[$i], 33), 'ptr', $aD2X_Ptr[$i])[0]
EndFunc   ;==>_D2X_RT_GetAntialiasMode

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_Flush
; Description ...: Flushes the pending drawing commands (render target slot 42).
; Syntax ........: _D2X_RT_Flush($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: Success: the HRESULT (0). Failure: the HRESULT (negative), or -1 with
;                  @error = 2 (bad handle).
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_Flush($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, -1)
	Local $tTag1 = DllStructCreate('uint64'), $tTag2 = DllStructCreate('uint64')
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 42), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tTag1), 'ptr', DllStructGetPtr($tTag2))
	Return __D2X_Hr($aCall)
EndFunc   ;==>_D2X_RT_Flush

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_GetPixelSize
; Description ...: Size of the target in whole pixels (render target slot 54).
; Syntax ........: _D2X_RT_GetPixelSize($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: Success: array [width, height] in pixels. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_GetPixelSize($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tSize = DllStructCreate($tagD2X_SIZE_U)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 54), 'ptr', $aD2X_Ptr[$i], 'ptr', DllStructGetPtr($tSize))
	Local $a[2] = [DllStructGetData($tSize, 'Width'), DllStructGetData($tSize, 'Height')]
	Return $a
EndFunc   ;==>_D2X_RT_GetPixelSize

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_GetDpi
; Description ...: Reads the resolution of the target (render target slot 52).
; Syntax ........: _D2X_RT_GetDpi($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: Success: array [dpiX, dpiY]. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_GetDpi($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tX = DllStructCreate('float'), $tY = DllStructCreate('float')
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 52), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tX), 'ptr', DllStructGetPtr($tY))
	Local $a[2] = [DllStructGetData($tX, 1), DllStructGetData($tY, 1)]
	Return $a
EndFunc   ;==>_D2X_RT_GetDpi

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_SetDpi
; Description ...: Changes the resolution of the target (render target slot 51).
; Syntax ........: _D2X_RT_SetDpi($hRT, $fDpiX, $fDpiY)
; Parameters ....: $hRT - A render target. $fDpiX, $fDpiY - new dots per inch.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_SetDpi($hRT, $fDpiX, $fDpiY)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 51), 'ptr', $aD2X_Ptr[$i], 'float', $fDpiX, 'float', $fDpiY)
	Return 1
EndFunc   ;==>_D2X_RT_SetDpi

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_GetMaximumBitmapSize
; Description ...: Largest bitmap edge the target accepts (render target slot 55).
; Syntax ........: _D2X_RT_GetMaximumBitmapSize($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: Success: the maximum edge in pixels. Failure: -1 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_GetMaximumBitmapSize($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, -1)
	Return DllCallAddress('uint:stdcall', __D2X_Slot($aD2X_Ptr[$i], 55), 'ptr', $aD2X_Ptr[$i])[0]
EndFunc   ;==>_D2X_RT_GetMaximumBitmapSize

; --- brush state -------------------------------------------------------------------------------
; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Brush_SetOpacity
; Description ...: Changes the opacity of a brush (ID2D1Brush slot 4).
; Syntax ........: _D2X_Brush_SetOpacity($hBrush, $fOpacity)
; Parameters ....: $hBrush - A brush handle. $fOpacity - 0..1.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_Brush_SetOpacity($hBrush, $fOpacity)
	Local $i = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 4), 'ptr', $aD2X_Ptr[$i], 'float', $fOpacity)
	Return 1
EndFunc   ;==>_D2X_Brush_SetOpacity

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Brush_GetOpacity
; Description ...: Reads the opacity of a brush (ID2D1Brush slot 6).
; Syntax ........: _D2X_Brush_GetOpacity($hBrush)
; Parameters ....: $hBrush - A brush handle.
; Return values .: Success: the opacity 0..1. Failure: -1 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_Brush_GetOpacity($hBrush)
	Local $i = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Then Return SetError(2, 0, -1)
	Return DllCallAddress('float:stdcall', __D2X_Slot($aD2X_Ptr[$i], 6), 'ptr', $aD2X_Ptr[$i])[0]
EndFunc   ;==>_D2X_Brush_GetOpacity

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Brush_SetColor
; Description ...: Recolours a solid colour brush (ID2D1SolidColorBrush slot 8).
; Syntax ........: _D2X_Brush_SetColor($hBrush, $iColor)
; Parameters ....: $hBrush - A solid colour brush handle. $iColor - 0xAARRGGBB.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_Brush_SetColor($hBrush, $iColor)
	Local $i = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tColor = __D2X_Color($iColor)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 8), 'ptr', $aD2X_Ptr[$i], 'ptr', DllStructGetPtr($tColor))
	Return 1
EndFunc   ;==>_D2X_Brush_SetColor

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_CreateBitmapFromMemory
; Description ...: Creates a bitmap from pixels already in memory (render target slot 4).
; Syntax ........: _D2X_RT_CreateBitmapFromMemory($hRT, $iWidth, $iHeight, $tPixels[, $iPitch = 0])
; Parameters ....: $hRT - A render target. $iWidth, $iHeight - size in pixels.
;                  $tPixels - DllStruct holding the bytes: B8G8R8A8, premultiplied alpha.
;                  $iPitch  - Bytes per row (0 = $iWidth * 4).
; Return values .: Success: the bitmap handle. Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; Remarks .......: Keep $tPixels alive until the call returns: Direct2D copies the pixels.
; Related .......: _D2X_RT_DrawBitmap
; ===============================================================================================================================
Func _D2X_RT_CreateBitmapFromMemory($hRT, $iWidth, $iHeight, $tPixels, $iPitch = 0)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	If $iWidth < 1 Or $iHeight < 1 Then Return SetError(2, 0, 0)
	If $iPitch < 1 Then $iPitch = $iWidth * 4
	Local $tSize = DllStructCreate($tagD2X_SIZE_U)
	DllStructSetData($tSize, 'Width', $iWidth)
	DllStructSetData($tSize, 'Height', $iHeight)
	Local $tProps = DllStructCreate('struct; uint PixelFormat; uint AlphaMode; float DpiX; float DpiY; endstruct;')
	DllStructSetData($tProps, 'PixelFormat', 87) ; DXGI_FORMAT_B8G8R8A8_UNORM
	DllStructSetData($tProps, 'AlphaMode', 1) ; premultiplied
	Local $tOut = DllStructCreate('ptr')
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 4), 'ptr', $aD2X_Ptr[$i], _
			'struct', $tSize, 'ptr', DllStructGetPtr($tPixels), 'dword', $iPitch, _
			'ptr', DllStructGetPtr($tProps), 'ptr', DllStructGetPtr($tOut))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	If $hr <> 0 Or DllStructGetData($tOut, 1) = 0 Then Return SetError(2, $hr, 0)
	Return __D2X_Attach(DllStructGetData($tOut, 1), $D2X_KIND_BITMAP)
EndFunc   ;==>_D2X_RT_CreateBitmapFromMemory

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_CreateBitmapFromWIC
; Description ...: Creates a Direct2D bitmap directly from a WIC source (render target slot 5).
; Syntax ........: _D2X_RT_CreateBitmapFromWIC($hRT, $pWicSource[, $iAlphaMode = 1])
; Parameters ....: $hRT        - A render target.
;                  $pWicSource - RAW IWICBitmapSource pointer (IWICImaging: _WIC_Ptr of a frame, source or bitmap).
;                  $iAlphaMode - D2D1_ALPHA_MODE: 0 unknown, 1 premultiplied (default), 2 straight;
;                  -1 = NULL properties (Direct2D takes the pixel format and alpha mode from the source).
; Return values .: Success: the bitmap handle. Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; Remarks .......: No pixel copy in AutoIt: Direct2D reads the WIC source itself. With the default
;                  properties the source should be premultiplied (PBGRA32). Pass -1 to keep the pixel
;                  format and alpha mode of the source: it must then be a format Direct2D accepts
;                  (PBGRA32, PRGBA32...), a straight BGRA32 source is refused (return 0, HRESULT in
;                  @extended): convert it to PBGRA32 first. D2DEx stays independent of IWICImaging:
;                  it only receives a pointer.
; Related .......: _D2X_RT_DrawBitmap, _D2X_RT_CreateBitmapFromMemory
; ===============================================================================================================================
Func _D2X_RT_CreateBitmapFromWIC($hRT, $pWicSource, $iAlphaMode = 1)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Or $pWicSource = 0 Then Return SetError(2, 0, 0)
	Local $tOut = DllStructCreate('ptr')
	Local $tProps = 0, $pProps = 0
	If $iAlphaMode >= 0 Then
		$tProps = DllStructCreate('struct; uint PixelFormat; uint AlphaMode; float DpiX; float DpiY; endstruct;')
		DllStructSetData($tProps, 'PixelFormat', 87) ; DXGI_FORMAT_B8G8R8A8_UNORM
		DllStructSetData($tProps, 'AlphaMode', $iAlphaMode)
		DllStructSetData($tProps, 'DpiX', 96)
		DllStructSetData($tProps, 'DpiY', 96)
		$pProps = DllStructGetPtr($tProps)
	EndIf
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 5), 'ptr', $aD2X_Ptr[$i], _
			'ptr', $pWicSource, 'ptr', $pProps, 'ptr', DllStructGetPtr($tOut))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	If $hr <> 0 Or DllStructGetData($tOut, 1) = 0 Then Return SetError(2, $hr, 0)
	Return __D2X_Attach(DllStructGetData($tOut, 1), $D2X_KIND_BITMAP)
EndFunc   ;==>_D2X_RT_CreateBitmapFromWIC

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_DrawBitmap
; Description ...: Draws a bitmap at the origin of the target (render target slot 26).
; Syntax ........: _D2X_RT_DrawBitmap($hRT, $hBitmap[, $fOpacity = 1[, $iInterpolation = 1]])
; Parameters ....: $hRT - A render target. $hBitmap - From _D2X_RT_CreateBitmapFromMemory.
;                  $fOpacity - 0..1. $iInterpolation - 0 nearest neighbour, 1 linear (default),
;                  2 cubic, 3 multi-sample linear.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; Remarks .......: Use _D2X_RT_SetTransform (scale + translation) to place or resize it.
; ===============================================================================================================================
Func _D2X_RT_DrawBitmap($hRT, $hBitmap, $fOpacity = 1, $iInterpolation = 1)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hBitmap, $D2X_KIND_BITMAP)
	If $i = 0 Or $j = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 26), 'ptr', $aD2X_Ptr[$i], _
			'ptr', $aD2X_Ptr[$j], 'ptr', 0, 'float', $fOpacity, 'dword', $iInterpolation, 'ptr', 0)
	Return 1
EndFunc   ;==>_D2X_RT_DrawBitmap

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_CreateGradientStopCollection
; Description ...: Builds a gradient stop collection (render target slot 9).
; Syntax ........: _D2X_RT_CreateGradientStopCollection($hRT, $aStops)
; Parameters ....: $hRT    - A render target.
;                  $aStops - 2D array [n][2]: [k][0] = position 0..1, [k][1] = colour 0xAARRGGBB.
; Return values .: Success: the collection handle. Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; Remarks .......: At least one stop; positions should be sorted from 0 to 1.
; Related .......: _D2X_RT_CreateLinearGradientBrush
; ===============================================================================================================================
Func _D2X_RT_CreateGradientStopCollection($hRT, $aStops)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $n = UBound($aStops)
	If $n < 1 Then Return SetError(2, 0, 0)
	; D2D1_GRADIENT_STOP[n] is an array of 20-byte elements: a byte buffer with
	; one typed view per element (DllStruct cannot declare an array of structs).
	Local $tStops = DllStructCreate('byte[' & ($n * 20) & ']')
	For $k = 0 To $n - 1
		Local $tOne = DllStructCreate('float Position; float R; float G; float B; float A;', DllStructGetPtr($tStops) + $k * 20)
		Local $tCol = __D2X_Color($aStops[$k][1])
		DllStructSetData($tOne, 'Position', $aStops[$k][0])
		DllStructSetData($tOne, 'R', DllStructGetData($tCol, 'R'))
		DllStructSetData($tOne, 'G', DllStructGetData($tCol, 'G'))
		DllStructSetData($tOne, 'B', DllStructGetData($tCol, 'B'))
		DllStructSetData($tOne, 'A', DllStructGetData($tCol, 'A'))
	Next
	Local $tOut = DllStructCreate('ptr')
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 9), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tStops), 'dword', $n, 'dword', 0, 'dword', 0, 'ptr', DllStructGetPtr($tOut))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	If $hr <> 0 Or DllStructGetData($tOut, 1) = 0 Then Return SetError(2, $hr, 0)
	Return __D2X_Attach(DllStructGetData($tOut, 1), $D2X_KIND_STOPS)
EndFunc   ;==>_D2X_RT_CreateGradientStopCollection

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_CreateLinearGradientBrush
; Description ...: Linear gradient brush between two points (render target slot 10).
; Syntax ........: _D2X_RT_CreateLinearGradientBrush($hRT, $hStops, $fX1, $fY1, $fX2, $fY2)
; Parameters ....: $hRT - A render target. $hStops - From _D2X_RT_CreateGradientStopCollection.
;                  $fX1, $fY1 - gradient start in DIPs. $fX2, $fY2 - gradient end in DIPs.
; Return values .: Success: the brush handle (opacity 1, identity transform).
;                  Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; Remarks .......: The stop positions (0..1) map along the start->end segment.
; Related .......: _D2X_Brush_SetOpacity
; ===============================================================================================================================
Func _D2X_RT_CreateLinearGradientBrush($hRT, $hStops, $fX1, $fY1, $fX2, $fY2)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hStops, $D2X_KIND_STOPS)
	If $i = 0 Or $j = 0 Then Return SetError(2, 0, 0)
	Local $tLin = DllStructCreate('struct; float X1; float Y1; float X2; float Y2; endstruct;')
	DllStructSetData($tLin, 'X1', $fX1)
	DllStructSetData($tLin, 'Y1', $fY1)
	DllStructSetData($tLin, 'X2', $fX2)
	DllStructSetData($tLin, 'Y2', $fY2)
	Local $tOut = DllStructCreate('ptr')
	; ABI order (d2d1.h, confirmed by the probe and by the GamesData wrapper):
	;   (linearGradientBrushProperties, brushProperties, gradientStopCollection, out)
	; brushProperties NULL = opacity 1 and identity transform (documented default).
	; Swapping the two pointers makes d2d1 dereference the stop collection as a
	; D2D1_BRUSH_PROPERTIES and read a NULL stop collection: access violation.
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 10), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tLin), 'ptr', 0, 'ptr', $aD2X_Ptr[$j], 'ptr', DllStructGetPtr($tOut))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	If $hr <> 0 Or DllStructGetData($tOut, 1) = 0 Then Return SetError(2, $hr, 0)
	Return __D2X_Attach(DllStructGetData($tOut, 1), $D2X_KIND_BRUSH)
EndFunc   ;==>_D2X_RT_CreateLinearGradientBrush

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_CreateRadialGradientBrush
; Description ...: Radial gradient brush around a centre (render target slot 11).
; Syntax ........: _D2X_RT_CreateRadialGradientBrush($hRT, $hStops, $fCenterX, $fCenterY, $fRadiusX, $fRadiusY[, $fOriginX = 0[, $fOriginY = 0]])
; Parameters ....: $hRT - A render target. $hStops - From _D2X_RT_CreateGradientStopCollection.
;                  $fCenterX, $fCenterY - Centre of the ellipse in DIPs.
;                  $fRadiusX, $fRadiusY - Radii in DIPs, > 0.
;                  $fOriginX, $fOriginY - Offset of the gradient origin from the centre (default 0, 0).
; Return values .: Success: the brush handle (opacity 1, identity transform).
;                  Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; Remarks .......: Stop position 0 is at the gradient origin, 1 at the ellipse edge. The ABI order
;                  is the same as the linear brush: (radialProperties, brushProperties, stops, out).
; Related .......: _D2X_RT_CreateGradientStopCollection, _D2X_RT_CreateLinearGradientBrush
; ===============================================================================================================================
Func _D2X_RT_CreateRadialGradientBrush($hRT, $hStops, $fCenterX, $fCenterY, $fRadiusX, $fRadiusY, $fOriginX = 0, $fOriginY = 0)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hStops, $D2X_KIND_STOPS)
	If $i = 0 Or $j = 0 Then Return SetError(2, 0, 0)
	If $fRadiusX <= 0 Or $fRadiusY <= 0 Then Return SetError(2, 0, 0)
	Local $tRad = DllStructCreate('struct; float CenterX; float CenterY; float OriginX; float OriginY; float RadiusX; float RadiusY; endstruct;')
	DllStructSetData($tRad, 'CenterX', $fCenterX)
	DllStructSetData($tRad, 'CenterY', $fCenterY)
	DllStructSetData($tRad, 'OriginX', $fOriginX)
	DllStructSetData($tRad, 'OriginY', $fOriginY)
	DllStructSetData($tRad, 'RadiusX', $fRadiusX)
	DllStructSetData($tRad, 'RadiusY', $fRadiusY)
	Local $tOut = DllStructCreate('ptr')
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 11), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tRad), 'ptr', 0, 'ptr', $aD2X_Ptr[$j], 'ptr', DllStructGetPtr($tOut))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	If $hr <> 0 Or DllStructGetData($tOut, 1) = 0 Then Return SetError(2, $hr, 0)
	Return __D2X_Attach(DllStructGetData($tOut, 1), $D2X_KIND_BRUSH)
EndFunc   ;==>_D2X_RT_CreateRadialGradientBrush

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_CreateLayer
; Description ...: Creates a layer for _D2X_RT_PushLayer / _D2X_RT_PopLayer (render target slot 13).
; Syntax ........: _D2X_RT_CreateLayer($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: Success: the layer handle. Failure: 0 with @error = 2 (@extended = HRESULT).
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_CreateLayer($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	Local $tOut = DllStructCreate('ptr')
	Local $aCall = DllCallAddress('long:stdcall', __D2X_Slot($aD2X_Ptr[$i], 13), 'ptr', $aD2X_Ptr[$i], _
			'ptr', 0, 'ptr', DllStructGetPtr($tOut))
	Local $hr = __D2X_Hr($aCall)
	$iD2X_LastHr = $hr
	If $hr <> 0 Or DllStructGetData($tOut, 1) = 0 Then Return SetError(2, $hr, 0)
	Return __D2X_Attach(DllStructGetData($tOut, 1), $D2X_KIND_LAYER)
EndFunc   ;==>_D2X_RT_CreateLayer

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_PushLayer
; Description ...: Starts drawing into a layer with the given opacity (render target slot 40).
; Syntax ........: _D2X_RT_PushLayer($hRT, $hLayer[, $fOpacity = 1])
; Parameters ....: $hRT - A render target. $hLayer - From _D2X_RT_CreateLayer.
;                  $fOpacity - 0..1, applied to everything drawn until _D2X_RT_PopLayer.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; Remarks .......: The layer covers the whole target; the opacity applies to everything
;                  drawn between _D2X_RT_PushLayer and _D2X_RT_PopLayer.
; ===============================================================================================================================
Func _D2X_RT_PushLayer($hRT, $hLayer, $fOpacity = 1)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT), $j = __D2X_Resolve($hLayer, $D2X_KIND_LAYER)
	If $i = 0 Or $j = 0 Then Return SetError(2, 0, 0)
	Local $aSize = _D2X_RT_GetPixelSize($hRT)
	Local $tLp = DllStructCreate('struct; float Left; float Top; float Right; float Bottom; ptr GeometricMask; uint MaskAntialiasMode; float M11; float M12; float M21; float M22; float M31; float M32; float Opacity; ptr OpacityBrush; uint LayerOptions; endstruct;')
	DllStructSetData($tLp, 'Right', $aSize[0])
	DllStructSetData($tLp, 'Bottom', $aSize[1])
	DllStructSetData($tLp, 'M11', 1)
	DllStructSetData($tLp, 'M22', 1)
	DllStructSetData($tLp, 'Opacity', $fOpacity)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 40), 'ptr', $aD2X_Ptr[$i], _
			'ptr', DllStructGetPtr($tLp), 'ptr', $aD2X_Ptr[$j])
	Return 1
EndFunc   ;==>_D2X_RT_PushLayer

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_RT_PopLayer
; Description ...: Ends the current layer and composites it (render target slot 41).
; Syntax ........: _D2X_RT_PopLayer($hRT)
; Parameters ....: $hRT - A render target.
; Return values .: Success: 1. Failure: 0 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_RT_PopLayer($hRT)
	Local $i = __D2X_Resolve($hRT, $D2X_KIND_RT)
	If $i = 0 Then Return SetError(2, 0, 0)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 41), 'ptr', $aD2X_Ptr[$i])
	Return 1
EndFunc   ;==>_D2X_RT_PopLayer

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Brush_GetColor
; Description ...: Colour of a solid colour brush (ID2D1SolidColorBrush slot 9).
; Syntax ........: _D2X_Brush_GetColor($hBrush)
; Parameters ....: $hBrush - A solid colour brush handle.
; Return values .: Success: 0xAARRGGBB as a signed 32-bit integer (same as a hex literal).
;                  Failure: -1 with @error = 2.
; Author ........: Numeric1
; ===============================================================================================================================
Func _D2X_Brush_GetColor($hBrush)
	Local $i = __D2X_Resolve($hBrush, $D2X_KIND_BRUSH)
	If $i = 0 Then Return SetError(2, 0, -1)
	Local $tColor = DllStructCreate($tagD2X_COLOR)
	DllCallAddress('none:stdcall', __D2X_Slot($aD2X_Ptr[$i], 9), 'ptr', $aD2X_Ptr[$i], 'ptr', DllStructGetPtr($tColor))
	Local $iA = Round(DllStructGetData($tColor, 'A') * 255), $iR = Round(DllStructGetData($tColor, 'R') * 255)
	Local $iG = Round(DllStructGetData($tColor, 'G') * 255), $iB = Round(DllStructGetData($tColor, 'B') * 255)
	Local $v = $iA * 16777216 + $iR * 65536 + $iG * 256 + $iB
	If $v >= 2 ^ 31 Then $v -= 2 ^ 32
	Return $v
EndFunc   ;==>_D2X_Brush_GetColor

; --- matrix helpers (pure) ----------------------------------------------------------------------
; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Matrix_Identity
; Description ...: Identity D2D1_MATRIX_3X2_F (no transformation).
; Syntax ........: _D2X_Matrix_Identity()
; Parameters ....: None.
; Return values .: A DllStruct (M11, M12, M21, M22, M31, M32) set to the identity.
; Author ........: Numeric1
; Related .......: _D2X_RT_SetTransform
; ===============================================================================================================================
Func _D2X_Matrix_Identity()
	Local $t = DllStructCreate($tagD2X_MATRIX)
	DllStructSetData($t, 'M11', 1)
	DllStructSetData($t, 'M22', 1)
	Return $t
EndFunc   ;==>_D2X_Matrix_Identity

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Matrix_Rotation
; Description ...: Rotation matrix around the origin (positive = clockwise on screen, y down).
; Syntax ........: _D2X_Matrix_Rotation($fDegrees)
; Parameters ....: $fDegrees - Angle in degrees.
; Return values .: A DllStruct D2D1_MATRIX_3X2_F.
; Author ........: Numeric1
; Related .......: _D2X_RT_SetTransform, _D2X_Matrix_Multiply
; ===============================================================================================================================
Func _D2X_Matrix_Rotation($fDegrees)
	Local $fRad = $fDegrees * 3.14159265358979 / 180
	Local $t = DllStructCreate($tagD2X_MATRIX)
	DllStructSetData($t, 'M11', Cos($fRad))
	DllStructSetData($t, 'M12', Sin($fRad))
	DllStructSetData($t, 'M21', -Sin($fRad))
	DllStructSetData($t, 'M22', Cos($fRad))
	Return $t
EndFunc   ;==>_D2X_Matrix_Rotation

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Matrix_Scale
; Description ...: Scale matrix around the origin.
; Syntax ........: _D2X_Matrix_Scale($fX[, $fY = 1])
; Parameters ....: $fX - Horizontal factor. $fY - Vertical factor (default 1).
; Return values .: A DllStruct D2D1_MATRIX_3X2_F.
; Author ........: Numeric1
; Related .......: _D2X_RT_SetTransform, _D2X_Matrix_Multiply
; ===============================================================================================================================
Func _D2X_Matrix_Scale($fX, $fY = 1)
	Local $t = DllStructCreate($tagD2X_MATRIX)
	DllStructSetData($t, 'M11', $fX)
	DllStructSetData($t, 'M22', $fY)
	Return $t
EndFunc   ;==>_D2X_Matrix_Scale

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Matrix_Translation
; Description ...: Translation matrix.
; Syntax ........: _D2X_Matrix_Translation($fX, $fY)
; Parameters ....: $fX, $fY - Offset in DIPs.
; Return values .: A DllStruct D2D1_MATRIX_3X2_F.
; Author ........: Numeric1
; Related .......: _D2X_RT_SetTransform, _D2X_Matrix_Multiply
; ===============================================================================================================================
Func _D2X_Matrix_Translation($fX, $fY)
	Local $t = DllStructCreate($tagD2X_MATRIX)
	DllStructSetData($t, 'M11', 1)
	DllStructSetData($t, 'M22', 1)
	DllStructSetData($t, 'M31', $fX)
	DllStructSetData($t, 'M32', $fY)
	Return $t
EndFunc   ;==>_D2X_Matrix_Translation

; #FUNCTION# ====================================================================================================================
; Name ..........: _D2X_Matrix_Multiply
; Description ...: Product of two matrices: $tA is applied first, then $tB.
; Syntax ........: _D2X_Matrix_Multiply($tA, $tB)
; Parameters ....: $tA - First matrix (D2D1_MATRIX_3X2_F). $tB - Second matrix.
; Return values .: A DllStruct D2D1_MATRIX_3X2_F: a point p becomes (p * $tA) * $tB,
;                  e.g. Multiply(Scale(sx, sy), Translation(tx, ty)) gives
;                  x' = x * sx + tx, y' = y * sy + ty.
; Author ........: Numeric1
; Remarks .......: Pure function, no Direct2D object involved.
; ===============================================================================================================================
Func _D2X_Matrix_Multiply($tA, $tB)
	Local $a11 = DllStructGetData($tA, 'M11'), $a12 = DllStructGetData($tA, 'M12')
	Local $a21 = DllStructGetData($tA, 'M21'), $a22 = DllStructGetData($tA, 'M22')
	Local $a31 = DllStructGetData($tA, 'M31'), $a32 = DllStructGetData($tA, 'M32')
	Local $b11 = DllStructGetData($tB, 'M11'), $b12 = DllStructGetData($tB, 'M12')
	Local $b21 = DllStructGetData($tB, 'M21'), $b22 = DllStructGetData($tB, 'M22')
	Local $b31 = DllStructGetData($tB, 'M31'), $b32 = DllStructGetData($tB, 'M32')
	Local $t = DllStructCreate($tagD2X_MATRIX)
	DllStructSetData($t, 'M11', $a11 * $b11 + $a12 * $b21)
	DllStructSetData($t, 'M12', $a11 * $b12 + $a12 * $b22)
	DllStructSetData($t, 'M21', $a21 * $b11 + $a22 * $b21)
	DllStructSetData($t, 'M22', $a21 * $b12 + $a22 * $b22)
	DllStructSetData($t, 'M31', $a31 * $b11 + $a32 * $b21 + $b31)
	DllStructSetData($t, 'M32', $a31 * $b12 + $a32 * $b22 + $b32)
	Return $t
EndFunc   ;==>_D2X_Matrix_Multiply