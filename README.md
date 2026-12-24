# D2DEx UDF

Direct2D for AutoIt, autonomous and reusable: drawing through raw COM pointers and
`DllCallAddress` on the vtables, with generation-checked handles and every HRESULT
checked. No `ObjCreateInterface` dependency, no external UDF, no DLL to ship.

    #include "D2DEx.au3"

    Local $hFactory = _D2X_CreateFactory()
    Local $hGui = GUICreate("demo", 640, 480)
    Local $hRT = _D2X_Factory_CreateHwndRenderTarget($hFactory, $hGui)
    Local $hBrush = _D2X_RT_CreateSolidColorBrush($hRT, 0xFFFF4040)
    _D2X_RT_BeginDraw($hRT)
    _D2X_RT_Clear($hRT, 0xFF101020)
    _D2X_RT_FillEllipse($hRT, 320, 240, 120, 80, $hBrush)
    Local $iHr = _D2X_RT_EndDraw($hRT)     ; ALWAYS check it: 0x8899000C = recreate the target

## Why this exists

AutoIt's graphics story is GDI+ (`GDIPlus.au3`), which Microsoft has deprecated, and
the Direct2D stacks around return `True` from their drawing wrappers without ever
looking at the method HRESULT. Here every method that returns one is checked
(`_D2X_RT_EndDraw` returns the code, `_D2X_HwndRT_Resize` too) and the handle table
rejects a released handle forever.

## What it does (60 public functions)

| Group | Functions |
| --- | --- |
| Factory | `_D2X_CreateFactory`, `_D2X_Factory_CreateHwndRenderTarget`, `_D2X_Factory_CreateDCRenderTarget`, `_D2X_Factory_CreatePathGeometry` |
| Render target | `BeginDraw` / `EndDraw`, `Clear`, `Flush`, `GetSize`, `GetPixelSize`, `GetDpi` / `SetDpi`, `GetMaximumBitmapSize`, `SetTransform` / `ResetTransform`, `PushClip` / `PopClip`, `SetAntialiasMode` / `GetAntialiasMode` |
| Drawing | `FillRectangle`, `DrawRectangle`, `FillRoundedRectangle`, `DrawRoundedRectangle`, `FillEllipse`, `DrawEllipse`, `DrawLine`, `FillGeometry`, `DrawGeometry`, `DrawText` (needs a DirectWrite format), `DrawTextLayout` (needs a DirectWrite layout pointer) |
| Bitmap | `CreateBitmapFromMemory`, `CreateBitmapFromWIC` (raw `IWICBitmapSource` pointer, no pixel copy through AutoIt), `DrawBitmap` |
| Brush | `CreateSolidColorBrush`, `SetColor` / `GetColor`, `SetOpacity` / `GetOpacity`, `CreateGradientStopCollection`, `CreateLinearGradientBrush`, `CreateRadialGradientBrush`, `CreateLayer`, `PushLayer` / `PopLayer` |
| HWND target | `Resize`, `GetHwnd`, `CheckWindowState`, `BindDC` (DC target) |
| Geometry | `PathGeometry_Open`, `Sink_BeginFigure`, `Sink_AddLine`, `Sink_EndFigure`, `Sink_Close` |
| Matrix | `Identity`, `Rotation`, `Scale`, `Translation`, `Multiply` |
| Lifetime | `_D2X_Release`, `_D2X_Alive` |

The full header of each function is in `D2DEx.au3`.

## Universal targets

- **A window**: `_D2X_Factory_CreateHwndRenderTarget`.
- **Any GDI DC**: `_D2X_Factory_CreateDCRenderTarget` + `_D2X_DCRT_BindDC` - a memory DC, a
  control, a printer. This is the bridge to everything else: an `HBITMAP` from WIC, a
  picture control, a printer.
- **Text**: `_D2X_RT_DrawText` takes a raw `IDWriteTextFormat` pointer (see DWriteEx).

## Requirements

Windows 7 or later, AutoIt 3.3.18+. Nothing else.

## Pillars of the implementation (measured)

- `d2d1.dll` is opened once and kept loaded: a `DllCall` on a DLL that was not already
  loaded unloads it afterwards, leaving every COM object with a dangling vtable
  (this is what made the first attempts crash).
- Method slot = 3 + position in the interface (IUnknown occupies 0-2).
- By-value structs (POINT_2F) go through `"struct", $tPoint`.

## Tests

    cd tests
    AutoIt3.exe T80_D2DEx.au3

`T80_D2DEx.au3` checks 68 properties on x86 and x64: matrix helpers, factory, HWND target,
solid brush, `CheckWindowState`, path geometry and sink, a complete frame with 8
primitives, `EndDraw = 0`, `EndDraw` without `BeginDraw` returning `0x88990001`, invalid
handles, resize, handle generations - and the DC target rendering verified **on the
pixels** (a red rectangle, a clipped green area, the background colour read back from a
DIB, a bitmap drawn from memory, a linear gradient going from red to blue, a radial
gradient with its centre and shifted origin measured on the pixels, and a 50 % layer).

Integration is checked together with DWriteEx and IWICImaging (`T78_GfxText.au3` in the
Theoremes suite): DirectWrite lays out "Hello WIC/D2D/DW", Direct2D draws it (`DrawText`)
and draws a prepared layout (`DrawTextLayout`), more than 50 pixels are lit; a WIC bitmap
is turned into a Direct2D bitmap through `CreateBitmapFromWIC` (`_WIC_Ptr`), drawn, and
read back from the DIB (opaque red, premultiplied half-transparent red, straight BGRA32
with NULL properties cleanly refused).

## Files

| File | Role |
| --- | --- |
| `D2DEx.au3` | the UDF |
| `tests\T80_D2DEx.au3`, `tests\_Lib.au3` | self-test and its harness |
| `LICENSE`, `CHANGELOG.md` | MIT, versions |

## License

MIT - Copyright (c) 2026 Numeric1. Use it, ship it, sell what you build with it.
