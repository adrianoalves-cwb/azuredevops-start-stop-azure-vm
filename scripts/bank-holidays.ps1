
$CalendarAPIUri = $env:API_URL

Function IsTodayBankHoliday($Today)
{
    $year = (Get-Date).Year
    
    $CalendarAPIUri = $CalendarAPIUri + $year

    Write-Host "URI to be sent: " $CalendarAPIUri
    $Result = Invoke-WebRequest -Uri $CalendarAPIUri -UseBasicParsing

    $BrazilBankHolidays = $Result | ConvertFrom-Json

    foreach($BankHoliday in $BrazilBankHolidays) 
    {
        if ($Today -eq $BankHoliday.date)
        {
            return $true
        }
    }

    return $false
}

$Today = Get-Date -Format ("yyyy-MM-dd")
Write-Host "Today´s Date: " $Today

$IsTodayBankHoliday = IsTodayBankHoliday($Today)

if ($IsTodayBankHoliday -eq $false)
{
    Write-host "Today is NOT bank holiday. The VM can be started!"
    Write-Host "##vso[task.setvariable variable=BankHoliday;isOutput=true]false"
}
else
{
    Write-host "Today is bank holiday. The VM will NOT be started!"
    Write-Host "##vso[task.setvariable variable=BankHoliday;isOutput=true]true"
}