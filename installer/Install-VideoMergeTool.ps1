# 视频合并工具 1.0.1 分卷合并并启动安装（自动校验 SHA-256）
$ErrorActionPreference = 'Stop'
$partsDir = Join-Path $PSScriptRoot 'parts'
$parts = @(Get-ChildItem -LiteralPath $partsDir -Filter 'VideoMergeTool_Setup_1.0.1.exe.part-*' -File | Sort-Object Name)
if ($parts.Count -ne 8) { Write-Host "错误：需要 8 个分卷，实际找到 $($parts.Count) 个。"; exit 1 }
$out = Join-Path $env:TEMP 'VideoMergeTool_Setup_1.0.1.exe'
$fs = [IO.File]::Create($out)
try {
  foreach ($p in $parts) { $b = [IO.File]::ReadAllBytes($p.FullName); $fs.Write($b, 0, $b.Length) }
} finally { $fs.Close() }
$hash = (Get-FileHash -LiteralPath $out -Algorithm SHA256).Hash
if ($hash -ne '358CAE719DEB55ABBD8C11D513560F45DE9FD3F47A557F89EE770CBAFEC841A8') {
  Remove-Item -LiteralPath $out -Force -ErrorAction SilentlyContinue
  Write-Host '错误：安装包 SHA-256 校验失败，文件可能损坏或不完整。'; exit 1
}
Write-Host '安装包合并完成，SHA-256 校验通过，正在启动安装程序...'
Start-Process -FilePath $out
