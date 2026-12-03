param([Parameter(Mandatory=$true)][string]$BaseUrl,[string]$GraduateCode,[string]$ControlCode,[int]$MobileHeight=844,[string]$BrowserPath)
$ErrorActionPreference = 'Stop'
if (!$BrowserPath) { $BrowserPath = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe' }
$runtime = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../storage/logs'))
$folder = Join-Path $runtime ('edge-cdp-'+[Guid]::NewGuid().ToString('N'))
$process = Start-Process -FilePath $BrowserPath -ArgumentList @('--headless=new','--disable-gpu','--remote-debugging-port=0',('--user-data-dir="'+$folder+'"'),'about:blank') -WindowStyle Hidden -PassThru
$socket = [Net.WebSockets.ClientWebSocket]::new()
$timeout = [Threading.CancellationTokenSource]::new(95000)
try {
    $portFile = Join-Path $folder 'DevToolsActivePort'
    for ($i=0; $i -lt 100 -and -not (Test-Path $portFile); $i++) { Start-Sleep -Milliseconds 100 }
    $port = (Get-Content $portFile)[0]
    $tabs = Invoke-RestMethod "http://127.0.0.1:$port/json/list"
    $endpoint = ($tabs | Where-Object { $_.type -eq 'page' -and $_.url -eq 'about:blank' } | Select-Object -First 1).webSocketDebuggerUrl
    $socket.ConnectAsync([Uri]$endpoint,$timeout.Token).GetAwaiter().GetResult() | Out-Null
    $script:sequence = 0
    $script:browserErrors = 0
    function Send-DevTools($method,$parameters) {
        $script:sequence++
        $request = @{id=$script:sequence;method=$method;params=$parameters} | ConvertTo-Json -Depth 12 -Compress
        $data = [ArraySegment[byte]]::new([Text.Encoding]::UTF8.GetBytes($request))
        $socket.SendAsync($data,[Net.WebSockets.WebSocketMessageType]::Text,$true,$timeout.Token).GetAwaiter().GetResult() | Out-Null
        do {
            $stream = [IO.MemoryStream]::new()
            do {
                $buffer = [byte[]]::new(32768)
                $part = $socket.ReceiveAsync([ArraySegment[byte]]::new($buffer),$timeout.Token).GetAwaiter().GetResult()
                $stream.Write($buffer,0,$part.Count)
            } while (-not $part.EndOfMessage)
            $response = [Text.Encoding]::UTF8.GetString($stream.ToArray()) | ConvertFrom-Json
            if ($response.method -eq 'Runtime.exceptionThrown') { $script:browserErrors++ }
            $stream.Dispose()
        } while ($response.id -ne $script:sequence)
        if ($response.error) { throw ($response.error | ConvertTo-Json) }
        return $response.result
    }
    $null = Send-DevTools 'Runtime.enable' @{}
    $viewports = @(
        @{width=320;height=$MobileHeight;touch=$true}
        @{width=360;height=$MobileHeight;touch=$true}
        @{width=390;height=$MobileHeight;touch=$true}
        @{width=430;height=932;touch=$true}
        @{width=844;height=390;touch=$true}
        @{width=768;height=1024;touch=$true}
        @{width=820;height=1180;touch=$true}
        @{width=1024;height=768;touch=$true}
        @{width=1180;height=820;touch=$true}
        @{width=1366;height=768;touch=$false}
        @{width=1920;height=1080;touch=$false}
        @{width=2560;height=1440;touch=$false}
        @{width=3840;height=2160;touch=$false}
    )
    function Set-Viewport($viewport) {
        $null = Send-DevTools 'Emulation.setTouchEmulationEnabled' @{enabled=$viewport.touch}
        $null = Send-DevTools 'Emulation.setDeviceMetricsOverride' @{
            width=$viewport.width;height=$viewport.height;deviceScaleFactor=1;mobile=$viewport.touch
        }
    }
    foreach ($viewport in $viewports) {
        $width = $viewport.width
        $height = $viewport.height
        Set-Viewport $viewport
        foreach ($route in '', 'admin') {
            $address = $BaseUrl.TrimEnd('/') + '/' + $route
            $navigation = Send-DevTools 'Page.navigate' @{url=$address}
            if ($navigation.errorText) { throw $navigation.errorText }
            $expr = 'JSON.stringify({viewport:innerWidth, width:document.documentElement.scrollWidth, clientWidth:document.documentElement.clientWidth, title:document.title, url:location.href, ready:document.readyState, button:document.querySelector("main button")?.getBoundingClientRect().height})'
            for ($attempt=0; $attempt -lt 30; $attempt++) {
                Start-Sleep -Milliseconds 150
                $state = (Send-DevTools 'Runtime.evaluate' @{expression=$expr;returnByValue=$true}).result.value | ConvertFrom-Json
                if ($state.url -eq $address -and $state.ready -eq 'complete' -and $state.title -like '*UPeU*') { break }
            }
            if ($state.viewport -ne $width -or $state.width -gt $state.clientWidth -or $state.button -lt 44 -or $state.title -notlike '*UPeU*') {
                throw "Invalid viewport or content: $width /$route $($state | ConvertTo-Json -Compress)"
            }
            if ($width -le 600 -and $route -eq '') {
                $fits = (Send-DevTools 'Runtime.evaluate' @{expression='document.documentElement.scrollHeight <= innerHeight + 1 && document.querySelector(".portal-art img").currentSrc.endsWith("/majorado.png")';returnByValue=$true}).result.value
                if (!$fits) { throw "The complete mobile welcome panel does not fit at ${width}x$height." }
            }
            Write-Output "OK navegador ${width}x$height /$route"
            if ($width -eq 390 -and $route -eq '') {
                Start-Sleep -Milliseconds 750
                $capture = Send-DevTools 'Page.captureScreenshot' @{format='png'}
                [IO.File]::WriteAllBytes((Join-Path $runtime 'portal-mobile.png'),[Convert]::FromBase64String($capture.data))
            }
        }
    }
    if ($GraduateCode -and $ControlCode) {
        function Eval-Browser([string]$expression) {
            $result = Send-DevTools 'Runtime.evaluate' @{expression=$expression;returnByValue=$true}
            if ($result.exceptionDetails) { throw 'JavaScript exception during browser check.' }
            return $result.result.value
        }
        function Wait-Browser([string]$expression) {
            for ($attempt=0; $attempt -lt 25; $attempt++) {
                if (Eval-Browser $expression) { return }
                Start-Sleep -Milliseconds 100
            }
            throw "Browser condition failed: $expression"
        }
        function Submit-Code([string]$code) {
            $null = Send-DevTools 'Page.navigate' @{url=($BaseUrl.TrimEnd('/')+'/')}
            Wait-Browser 'Boolean(document.querySelector("[data-pass-form]") && document.readyState === "complete")'
            $encoded = ConvertTo-Json -InputObject $code -Compress
            $null = Eval-Browser ("setTimeout(() => {document.querySelector('[name=codigo]').value=" + $encoded + ";document.querySelector('[data-pass-form]').requestSubmit()},0)")
        }
        Submit-Code $GraduateCode
        Wait-Browser 'Boolean(document.querySelector("#pass-confetti:not([hidden])"))'
        Wait-Browser 'Boolean(document.querySelector("#pass-confetti[hidden]") && document.querySelector(".pass-code img").naturalWidth)'
        $null = Send-DevTools 'Page.setDownloadBehavior' @{behavior='allow';downloadPath=$folder}
        $null = Eval-Browser 'document.querySelector("[data-qr-download]").click()'
        Wait-Browser 'document.querySelector("#download-feedback").dataset.state === "success"'
        for ($attempt=0; $attempt -lt 20; $attempt++) {
            $download = Get-ChildItem -LiteralPath $folder -Filter 'pase-upeu*.png' | Select-Object -First 1
            if ($download) { break }
            Start-Sleep -Milliseconds 100
        }
        if (!$download) { throw 'QR PNG download was not saved.' }
        $signature = [IO.File]::ReadAllBytes($download.FullName)
        if ($signature.Length -lt 8 -or [BitConverter]::ToString($signature,0,8) -ne '89-50-4E-47-0D-0A-1A-0A') {
            throw 'Downloaded file does not have a PNG signature.'
        }
        Wait-Browser 'document.querySelectorAll(".pass-seats li").length === Number.parseInt(document.querySelector(".vip-guests strong").textContent,10) && document.querySelector("#graduate-name").textContent.trim().length > 0'
        $null = Eval-Browser 'Object.defineProperty(navigator,"canShare",{value:()=>true});Object.defineProperty(navigator,"share",{value:async ({files})=>{window.sharedPng=files[0].type==="image/png"&&files[0].size>0}});document.querySelector("[data-qr-share]").click()'
        Wait-Browser 'window.sharedPng === true'
        $null = Send-DevTools 'Emulation.setEmulatedMedia' @{media='print'}
        Wait-Browser 'getComputedStyle(document.querySelector(".pass-actions")).display==="none" && document.querySelector(".pass-code img").getBoundingClientRect().width>150'
        $null = Send-DevTools 'Emulation.setEmulatedMedia' @{media=''}
        foreach ($route in 'pase','control') {
            if ($route -eq 'control') {
                Submit-Code $ControlCode
                Wait-Browser 'Boolean(document.querySelector("#control") && document.readyState === "complete")'
                $encoded = ConvertTo-Json -InputObject $GraduateCode -Compress
                $null = Eval-Browser ("document.querySelector('#search-value').value=" + $encoded + ";document.querySelector('#search-form').requestSubmit()")
                Wait-Browser 'Boolean(document.querySelector("#manual-list button"))'
                $null = Eval-Browser 'document.querySelector("#manual-list button").click()'
                Wait-Browser 'Boolean(document.querySelector("#record:not([hidden])") && document.querySelector("#select-person").disabled)'
                $null = Eval-Browser 'document.querySelector("#next-qr").click();document.querySelector("#search-value").value="qr-invalido";document.querySelector("#search-form").requestSubmit()'
                Wait-Browser 'document.querySelector("#control-notice").dataset.error === "true"'
            }
            foreach ($viewport in $viewports) {
                Set-Viewport $viewport
                Wait-Browser "innerWidth === $($viewport.width) && document.documentElement.scrollWidth <= document.documentElement.clientWidth"
                if ($route -eq 'pase') {
                    Wait-Browser 'document.querySelector(".pass-code img").getBoundingClientRect().width >= 150 && [...document.querySelectorAll(".pass-actions :is(a,button)")].every(el=>el.getBoundingClientRect().height >= 44)'
                } else {
                    Wait-Browser 'document.querySelector("#search-submit").getBoundingClientRect().height >= 44'
                }
                Write-Output "OK navegador $($viewport.width)x$($viewport.height) /$route"
            }
        }
        Write-Output 'OK pase personalizado, confeti, descarga y compartir PNG, busqueda y lector de teclado'
    }
    if ($script:browserErrors) { throw "JavaScript reported $script:browserErrors uncaught exceptions." }
} finally {
    $socket.Dispose()
    $timeout.Dispose()
    if (!$process.HasExited) {
        Stop-Process -Id $process.Id -ErrorAction SilentlyContinue
        $process.WaitForExit(3000) | Out-Null
    }
    if (Test-Path -LiteralPath $folder) {
        $owned = (Resolve-Path -LiteralPath $folder).Path
        if ([IO.Path]::GetDirectoryName($owned) -eq $runtime -and [IO.Path]::GetFileName($owned) -match '^edge-cdp-[a-f0-9]{32}$') {
            Remove-Item -LiteralPath $owned -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}
