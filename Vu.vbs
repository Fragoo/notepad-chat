' ============================================================
'  AI Chat in Notepad (Google Gemini)
'  1. Get a free key at https://aistudio.google.com/apikey
'  2. Right-click this file > Edit, paste the key between the
'     quotes on the GeminiKey line below, save
'  3. Double-click this file. Notepad opens. Type a question
'     and press Enter - the answer appears on the next line.
'     (Shift+Enter = new line without sending)
' ============================================================

GeminiKey   = "PASTE_YOUR_GEMINI_KEY_HERE"
GeminiModel = "gemini-3.5-flash-lite"
' Other choices: gemini-3.6-flash (smarter, a bit slower)   gemini-4-hydrogen (smartest, slowest)

' ------------------ nothing below needs editing ------------------
Set sh = CreateObject("WScript.Shell")
If GeminiKey = "" Or GeminiKey = "PASTE_YOUR_GEMINI_KEY_HERE" Then
    MsgBox "No Gemini API key found." & vbLf & vbLf & _
           "Right-click " & WScript.ScriptName & " > Edit, paste your key between the quotes on the GeminiKey line, and save." & vbLf & vbLf & _
           "Free key: aistudio.google.com/apikey", vbExclamation, "AI Chat"
    WScript.Quit
End If
Set env = sh.Environment("Process")
env("GEMINI_API_KEY") = GeminiKey
env("GEMINI_MODEL")   = GeminiModel
env("CLAUDECHAT_BAT") = WScript.ScriptFullName
sh.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -EncodedCommand JAB0AD0AWwBJAE8ALgBGAGkAbABlAF0AOgA6AFIAZQBhAGQAQQBsAGwAVABlAHgAdAAoACQAZQBuAHYAOgBDAEwAQQBVAEQARQBDAEgAQQBUAF8AQgBBAFQAKQA7ACAAJABpAD0AJAB0AC4ASQBuAGQAZQB4AE8AZgAoACIAJwAjAD0APQBQAFMAPQA9ACMAIgApADsAIABpAGUAeAAgACgAKAAoACQAdAAuAFMAdQBiAHMAdAByAGkAbgBnACgAJABpACkAIAAtAHMAcABsAGkAdAAgACIAYAByAD8AYABuACIAKQAgAHwAIABGAG8AcgBFAGEAYwBoAC0ATwBiAGoAZQBjAHQAIAB7ACAAaQBmACAAKAAkAF8ALgBTAHQAYQByAHQAcwBXAGkAdABoACgAIgAnACIAKQApACAAewAgACQAXwAuAFMAdQBiAHMAdAByAGkAbgBnACgAMQApACAAfQAgAGUAbABzAGUAIAB7ACAAJABfACAAfQAgAH0AKQAgAC0AagBvAGkAbgAgACIAYABuACIAKQA=", 0, False
WScript.Quit
'#==PS==#
'# ================= PowerShell part =================
'$ErrorActionPreference = 'Stop'
'Add-Type -AssemblyName System.Windows.Forms, UIAutomationClient, UIAutomationTypes
'Add-Type @'
'using System;
'using System.Text;
'using System.Runtime.InteropServices;
'public static class CCWin {
'    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
'    [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vKey);
'    [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
'    public static string Title(IntPtr h) { var sb = new StringBuilder(512); GetWindowText(h, sb, 512); return sb.ToString(); }
'    public static bool Down(int vk) { return (GetAsyncKeyState(vk) & 0x8000) != 0; }
'}
''@
'
'# only one copy at a time: stop any helper left from an earlier start
'$myCmd = (Get-CimInstance Win32_Process -Filter "ProcessId=$PID").CommandLine
'Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.ProcessId -ne $PID -and $_.CommandLine -eq $myCmd } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
'
'[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
'$model  = if ($env:GEMINI_MODEL) { $env:GEMINI_MODEL } else { 'gemini-3.5-flash-lite' }
'$script:noThink = $true                # skip the slow 'thinking' step when the model allows it
'$folder = Split-Path -Parent $env:CLAUDECHAT_BAT
'$file   = Join-Path $env:TEMP 'VuChat\Notepad.txt'     # temporary page, deleted when Notepad closes
'$tag    = 'Notepad.txt'                     # Notepad window title contains this
'$line   = '-' * 60
'$url    = "https://generativelanguage.googleapis.com/v1beta/models/$($model):generateContent"
'$headers = @{
'    'x-goog-api-key' = $env:GEMINI_API_KEY
'    'content-type'   = 'application/json'
'}
'
'# start with an empty page every time
'[void][IO.Directory]::CreateDirectory((Split-Path -Parent $file))
'[IO.File]::WriteAllText($file, '', (New-Object Text.UTF8Encoding($false)))
'Start-Process notepad.exe -ArgumentList "`"$file`""
'
'$messages = New-Object System.Collections.ArrayList
'
'function Get-NotepadText([IntPtr]$hwnd) {
'    $root = [Windows.Automation.AutomationElement]::FromHandle($hwnd)
'    foreach ($ct in @([Windows.Automation.ControlType]::Document, [Windows.Automation.ControlType]::Edit)) {
'        $cond = New-Object Windows.Automation.PropertyCondition([Windows.Automation.AutomationElement]::ControlTypeProperty, $ct)
'        $el = $root.FindFirst([Windows.Automation.TreeScope]::Descendants, $cond)
'        if ($el) {
'            $p = $null
'            if ($el.TryGetCurrentPattern([Windows.Automation.TextPattern]::Pattern, [ref]$p))  { return $p.DocumentRange.GetText(-1) }
'            if ($el.TryGetCurrentPattern([Windows.Automation.ValuePattern]::Pattern, [ref]$p)) { return $p.Current.Value }
'        }
'    }
'    return $null
'}
'
'function Ask-AI([string]$prompt) {
'    [void]$messages.Add(@{ role = 'user'; parts = @(@{ text = $prompt }) })
'    $try = 0
'    while ($true) { try {
'        $req = @{ contents = $messages }
'        if ($script:noThink) { $req.generationConfig = @{ thinkingConfig = @{ thinkingBudget = 0 } } }
'        $body = $req | ConvertTo-Json -Depth 20
'        $r = Invoke-RestMethod -Uri $url -Method Post -Headers $headers `
'                 -Body ([Text.Encoding]::UTF8.GetBytes($body)) -TimeoutSec 600
'        break
'    } catch {
'        $code = 0; if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
'        if ($code -eq 400 -and $script:noThink) { $script:noThink = $false; continue }   # model doesn't allow turning thinking off
'        if (($code -eq 503 -or $code -eq 500 -or $code -eq 429) -and $try -lt 4) { $try++; Start-Sleep -Seconds $try; continue }
'        $messages.RemoveAt($messages.Count - 1)
'        $m = $_.Exception.Message
'        $raw = $null
'        if ($_.ErrorDetails -and $_.ErrorDetails.Message) { $raw = $_.ErrorDetails.Message }
'        elseif ($_.Exception.Response) {
'            try { $raw = (New-Object IO.StreamReader($_.Exception.Response.GetResponseStream())).ReadToEnd() } catch {}
'        }
'        if ($raw) { try { $m = @(($raw | ConvertFrom-Json).error.message)[0] } catch { $m = $raw } }
'        return "[Error: $m]"
'    } }
'    $cand = @($r.candidates)[0]
'    if (-not $cand -or -not $cand.content) {
'        $messages.RemoveAt($messages.Count - 1)
'        $why = if ($r.promptFeedback.blockReason) { $r.promptFeedback.blockReason } elseif ($cand) { $cand.finishReason } else { 'no answer' }
'        return "[No answer ($why)]"
'    }
'    $parts = @($cand.content.parts | Where-Object { $_.text -and -not $_.thought })
'    [void]$messages.Add(@{ role = 'model'; parts = @($parts | ForEach-Object { @{ text = $_.text } }) })
'    $t = ($parts | ForEach-Object { $_.text }) -join ''
'    if ($cand.finishReason -eq 'MAX_TOKENS') { $t += "`n[reply cut off at the length limit]" }
'    return $t
'}
'
'function Paste-Into([IntPtr]$hwnd, [string]$text) {
'    # wait until our Notepad window is in front again, then paste at the end
'    while ([CCWin]::GetForegroundWindow() -ne $hwnd) { Start-Sleep -Milliseconds 200 }
'    $old = $null; try { $old = Get-Clipboard -Raw } catch {}
'    Set-Clipboard -Value $text
'    [Windows.Forms.SendKeys]::SendWait('^{END}')
'    [Windows.Forms.SendKeys]::SendWait('^v')
'    Start-Sleep -Milliseconds 150
'    if ($old) { Set-Clipboard -Value $old }
'}
'
'function Get-Normal([string]$s) { ("$s" -replace "`r`n", "`n" -replace "`r", "`n").TrimEnd() }
'
'$lastSeen = Get-Date
'$wasDown = $false
'$seen = ''                                   # page text right after the last reply
'while ($true) {
'    Start-Sleep -Milliseconds 30
'    if (((Get-Date) - $lastSeen).TotalSeconds -gt 2) {                 # every few seconds: is the chat window still open?
'        if (Get-Process notepad -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -like "*$tag*" }) { $lastSeen = Get-Date }
'        elseif (((Get-Date) - $lastSeen).TotalSeconds -gt 20) { break }
'    }
'
'    $down = [CCWin]::Down(0x0D)
'    $pressed = $down -and -not $wasDown
'    $wasDown = $down
'    if (-not $pressed -or [CCWin]::Down(0x10)) { continue }       # Enter, but not Shift+Enter
'
'    $hwnd = [CCWin]::GetForegroundWindow()
'    if ([CCWin]::Title($hwnd) -notlike "*$tag*") { continue }       # only our Notepad window
'
'    Start-Sleep -Milliseconds 120                                    # let Notepad add the new line
'    try { $all = Get-NotepadText $hwnd } catch { continue }
'    $all = Get-Normal $all
'    if (-not $all) { continue }
'
'    # the question = whatever was typed after the last reply
'    if ($all.StartsWith($seen)) { $prompt = $all.Substring($seen.Length) }
'    else { $prompt = @($all -split "`n" | Where-Object { $_.Trim() })[-1] }   # earlier text was edited: use the last line
'    $prompt = "$prompt".Trim()
'    if (-not $prompt) { continue }
'
'    if ($prompt -eq 'new') { $messages.Clear(); $seen = $all; continue }  # forget the conversation so far
'
'    $answer = Ask-AI $prompt
'    $answer = ($answer.Trim() -replace "`r`n", "`n") -replace "`n", "`r`n"
'    Paste-Into $hwnd "$answer`r`n"
'    try { $seen = Get-Normal (Get-NotepadText $hwnd) } catch { $seen = Get-Normal ("$all`n$answer") }
'}
'
'# Notepad closed: remove the temporary page
'Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue
'
