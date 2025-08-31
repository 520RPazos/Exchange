$timer = read-host -Prompt "How long Until shutdown." 

if($timer -eq "" -or $timer -eq "cancel") {
    Write-Host "Cancelled Shutdown"
    exit
}

 if($timer -match "^\d+$" -and [int]$timer -gt 0){
    if([int]$timer -gt 1440 ) {
    Write-Host " Thats a long, 24 hours max."
    exit
}

$sure = Read-Host "You sure you want to turn off in $timer seconds? (y/n)"

if($sure -eq "y") {
    Write-Host "Shutdown is happening in $timer seconds."
    shutdown -s -t $timer
} else {
    Write-Host "Stopped Shutdown" 
    }
} else {
    Write-Host "Wrong input only numbers in seconds"
    shutdown -a 
}
$timer = read-host -Prompt "How long till Shutdown" 

if($timer -eq "" -or $timer -eq "cancel") {
    Write-Host "Cancelled Shutdown"
    exit
}

 if($timer -match "^\d+$" -and [int]$timer -gt 0){
    if([int]$timer -gt 1440 ) {
    Write-Host " Thats a long time, 24 hours max."
    exit
}

$sure = Read-Host "You sure you want shutdown in $timer seconds? (y/n)"

if($sure -eq "y") {
    Write-Host "Shutdown is happening in $timer seconds."
    shutdown -s -t $timer
} else {
    Write-Host "Stopped Shutdown" 
    }
} else {
    Write-Host "Wrong input please input right"
    shutdown -a 
}
