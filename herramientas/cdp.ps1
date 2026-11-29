param([string]$Expr = "", [switch]$Reload, [int]$Wait = 5, [string]$Match = "*github.io/reloj-tablet*")
# Recarga la pestaña del reloj en la tablet (Chrome DevTools Protocol vía adb forward) y evalúa una expresión.
$tabs = (Invoke-WebRequest -UseBasicParsing http://127.0.0.1:9222/json).Content | ConvertFrom-Json
$tab = $tabs | Where-Object { $_.type -eq 'page' -and $_.url -like $Match } | Select-Object -First 1
if (-not $tab) { throw "No hay pestaña que coincida con $Match" }
$ws = New-Object System.Net.WebSockets.ClientWebSocket
$ct = [Threading.CancellationToken]::None
$ws.ConnectAsync([Uri]$tab.webSocketDebuggerUrl, $ct).Wait()
$script:id = 0
function Send-Cdp($method, $params) {
  $script:id++
  $msg = @{ id = $script:id; method = $method; params = $params } | ConvertTo-Json -Depth 10 -Compress
  $bytes = [Text.Encoding]::UTF8.GetBytes($msg)
  $ws.SendAsync([ArraySegment[byte]]::new($bytes), 'Text', $true, $ct).Wait()
  return $script:id
}
$script:buf = New-Object byte[] 1048576
$script:pending = $null
$script:sb = New-Object Text.StringBuilder
function Receive-Until($deadline, $wantId) {
  while ([DateTime]::Now -lt $deadline) {
    # Una sola lectura pendiente a la vez: si se agota el tiempo, queda para la siguiente llamada
    if (-not $script:pending) { $script:pending = $ws.ReceiveAsync([ArraySegment[byte]]::new($script:buf), $ct) }
    $ms = [int][Math]::Max(1, ($deadline - [DateTime]::Now).TotalMilliseconds)
    if (-not $script:pending.Wait($ms)) { return $null }
    $res = $script:pending.Result; $script:pending = $null
    $null = $script:sb.Append([Text.Encoding]::UTF8.GetString($script:buf, 0, $res.Count))
    if (-not $res.EndOfMessage) { continue }
    $txt = $script:sb.ToString(); $null = $script:sb.Clear()
    $m = $txt | ConvertFrom-Json
    if ($m.method -eq 'Runtime.exceptionThrown') { "ERROR JS: " + $m.params.exceptionDetails.exception.description + " (línea " + $m.params.exceptionDetails.lineNumber + ")" }
    elseif ($m.method -eq 'Runtime.consoleAPICalled' -and $m.params.type -in 'error','warning') { "CONSOLA " + $m.params.type + ": " + (($m.params.args | ForEach-Object { $_.value }) -join ' ') }
    elseif ($wantId -and $m.id -eq $wantId) { return $m }
  }
}
$null = Send-Cdp 'Runtime.enable' @{}
if ($Reload) {
  $null = Send-Cdp 'Page.reload' @{ ignoreCache = $true }
  Receive-Until ([DateTime]::Now.AddSeconds($Wait)) $null
}
if ($Expr) {
  $rid = Send-Cdp 'Runtime.evaluate' @{ expression = $Expr; returnByValue = $true; awaitPromise = $true }
  $r = Receive-Until ([DateTime]::Now.AddSeconds(10)) $rid
  if ($r.result.exceptionDetails) { "ERROR eval: " + $r.result.exceptionDetails.exception.description } else { $r.result.result.value }
}
$ws.Dispose()
