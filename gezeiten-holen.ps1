# Laedt Hoch- und Niedrigwasser fuer die Huette (Kartverket, Pegel Bergen, Faktor 1.01,
# cm ueber Seekartennull, Ortszeit) und schreibt sie nach gezeiten.json.
# Die App liest diese Datei fuer Tage weit im Voraus. Einmal im Jahr neu holen, z. B.:
#   powershell -NoProfile -ExecutionPolicy Bypass -File gezeiten-holen.ps1 -Von 2027-11-01 -Bis 2029-02-01
# Danach die Datei mit der App neu veroeffentlichen.
param(
  [string]$Von = "2026-11-01",
  [string]$Bis = "2028-02-01"
)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$lat = '60.5986'; $lon = '5.0910'
$url = "https://vannstand.kartverket.no/tideapi.php?tide_request=locationdata&lat=$lat&lon=$lon&fromtime=${Von}T00:00&totime=${Bis}T00:00&datatype=tab&refcode=cd&lang=en&tzone=1&dst=1"
$xml = Invoke-RestMethod -UseBasicParsing $url
$wl = @($xml.tide.locationdata.data.waterlevel)
if ($wl.Count -lt 10) { throw "Kartverket hat keine Gezeiten geliefert." }
$zeilen = foreach ($w in $wl) {
  '{{"t":"{0}","cm":{1},"hw":{2}}}' -f $w.time, ([double]::Parse($w.value, [Globalization.CultureInfo]::InvariantCulture).ToString([Globalization.CultureInfo]::InvariantCulture)), $(if ($w.flag -eq 'high') { 'true' } else { 'false' })
}
$json = "[`n" + ($zeilen -join ",`n") + "`n]`n"
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'gezeiten.json'), $json, (New-Object Text.UTF8Encoding $false))
"OK: $($zeilen.Count) Hoch- und Niedrigwasser von $Von bis $Bis gespeichert."
