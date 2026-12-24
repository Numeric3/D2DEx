# Changelog

## 1.1.0 - 2026-12-24

- `_D2X_RT_CreateRadialGradientBrush($hRT, $hStops, $fCenterX, $fCenterY, $fRadiusX,
  $fRadiusY[, $fOriginX[, $fOriginY]])`: radial gradient brush (render target slot 11,
  same ABI order as the linear brush), verified on the pixels in T80.
- `_D2X_RT_DrawTextLayout($hRT, $fX, $fY, $pTextLayout, $hBrush[, $iOptions])`: draws a
  prepared DirectWrite text layout (slot 28, origin passed by value, layout pointer
  from `_DW_Ptr`).
- `_D2X_RT_CreateBitmapFromWIC($hRT, $pWicSource[, $iAlphaMode = 1])`: native WIC ->
  Direct2D bitmap (slot 5), takes a raw `IWICBitmapSource` pointer
  (`_WIC_Ptr`); `-1` keeps the source properties (PBGRA32 / formats accepted by
  Direct2D), a straight BGRA32 source is refused cleanly.
- Self-test T80: 68 checks on x86 and x64 (radial gradient centre, edge and shifted
  origin measured on the DIB).

## 1.0.0 - 2026-12-23

First release: factory, HWND and DC render targets, solid and linear gradient
brushes, path geometry, text drawing, bitmaps from memory, layers, matrices,
generation-checked handles, checked HRESULTs.
Self-test T80: 61 checks on x86 and x64 (DC target verified on the pixels:
shapes, clipping, bitmap, gradient, layer opacity).
