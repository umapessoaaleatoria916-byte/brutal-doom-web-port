# Servidor local minimo (so PowerShell, nada para instalar).
$root = $PSScriptRoot
$mime = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript'; '.wasm'='application/wasm';
           '.pk3'='application/octet-stream'; '.wad'='application/octet-stream'; '.png'='image/png' }
$l = $null; $port = 0
foreach ($p in 8765..8785) {
  $t = New-Object System.Net.HttpListener
  $t.Prefixes.Add("http://localhost:$p/")
  try { $t.Start(); $l = $t; $port = $p; break } catch { }
}
if (-not $l) { Write-Host 'Nao consegui abrir uma porta local.'; Read-Host 'Enter para sair'; exit 1 }
$url = "http://localhost:$port/"
Write-Host "MyHouse rodando em $url  (feche esta janela para parar)"
try { Start-Process chrome $url -ErrorAction Stop } catch { try { Start-Process msedge $url -ErrorAction Stop } catch { Start-Process $url } }
while ($l.IsListening) {
  $ctx = $l.GetContext(); $res = $ctx.Response
  try {
    $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
    if ($rel -eq '') { $rel = 'index.html' }
    $full = [IO.Path]::GetFullPath((Join-Path $root $rel))
    if (-not $full.StartsWith($root) -or -not (Test-Path -LiteralPath $full -PathType Leaf)) {
      $res.StatusCode = 404
    } else {
      $ext = [IO.Path]::GetExtension($full).ToLower()
      if ($mime.ContainsKey($ext)) { $res.ContentType = $mime[$ext] } else { $res.ContentType = 'application/octet-stream' }
      $res.Headers.Add('Cache-Control', 'no-transform')
      $fs = [IO.File]::OpenRead($full)
      $res.ContentLength64 = $fs.Length
      if ($ctx.Request.HttpMethod -ne 'HEAD') { $fs.CopyTo($res.OutputStream) }
      $fs.Close()
    }
  } catch { } finally { try { $res.OutputStream.Close() } catch { } }
}
