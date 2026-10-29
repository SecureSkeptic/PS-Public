# Connect to Microsoft Graph with required read permissions
Connect-MgGraph -Scopes "Group.Read.All"

# Define file paths
$InputCsvPath  = "C:\temp\AD_Groups.csv"
$OutputCsvPath = "C:\temp\EntraID_Group_Sync_Status.csv"

# Import the CSV containing the 'AD_GROUP' column
$AdGroups = Import-Csv -Path $InputCsvPath

Write-Host "Verifying $($AdGroups.Count) groups in Entra ID..." -ForegroundColor Cyan

# Process each group and store the output
$Report = foreach ($Row in $AdGroups) {
    $GroupName = $Row.AD_GROUP
    
    # Escape any single quotes in the group name to prevent OData filter errors
    $EscapedName = $GroupName -replace "'", "''"
    
    # Query Entra ID by DisplayName and explicitly request OnPremisesSyncEnabled
    $EntraGroup = Get-MgGroup -Filter "displayName eq '$EscapedName'" -Property "Id, DisplayName, OnPremisesSyncEnabled" -Top 1
    
    # Determine Sync Status and ObjectID
    $IsSynced = "No"
    $ObjectId = $null

    if ($EntraGroup -and $EntraGroup.OnPremisesSyncEnabled -eq $true) {
        $IsSynced = "Yes"
        $ObjectId = $EntraGroup.Id
    }

    # Output the structured object to the $Report array
    [PSCustomObject]@{
        'Group Name' = $GroupName
        'Synced'     = $IsSynced
        'ObjectID'   = $ObjectId
    }
}

# Export the final report to CSV
$Report | Export-Csv -Path $OutputCsvPath -NoTypeInformation -Encoding UTF8

Write-Host "Verification complete. Results saved to: $OutputCsvPath" -ForegroundColor Green
