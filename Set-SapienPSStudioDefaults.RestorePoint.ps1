<#
.Synopsis
    Configure PowerShell Studio for JoMammy
.DESCRIPTION
    Configures Sapien PowerShell Studio 2016 JoMammy base settings
.EXAMPLE
    Set-SapienPSStudioDefaults
    
    PS C:\>
.INPUTS
    None
.OUTPUTS
    None
.NOTES
    ***************************************************************************
    Created by:    LeehanesAlot
    Created on:    7/1/2016 2:02 PM
    GUID:          e11d37cb-3fb2-4953-9965-350d60542737

    Updated by:    LeehanesAlot
    Updated on:    2017-03-07 12:31:22Z
        - Updated PS Studio reg key to 2017

    Updated by:    LeehanesAlot
    Updated on:    2017-08-18 15:19:02Z
        - Attempt to dynamically gather version "year" for the reg key location     
    ***************************************************************************
#>


#function Set-SapienPSStudioDefaults { 
    [CmdletBinding()]
    param ()
    #Sapien user settings base reg key
    $PSStudioYear = (dir "C:\Program Files\SAPIEN Technologies, Inc\PowerShell Studio*").Name.Split(' ')[-1]
    $SapienReg = "HKCU:\SOFTWARE\SAPIEN Technologies, Inc.\PowerShell Studio $PSStudioYear\"

    #Local Templates folder
    $EnvSapienTemplates = "$env:USERPROFILE\Documents\SAPIEN\PowerShell Studio\Templates"

    #Local Snippets folder
    $EnvSapienSnippets = "$env:ProgramData\PASTA-TASTY\Sapien_PSStudio\Snippets"

    #Remote location
    $RemoteLoc = '\\DartVader\DealthStar\SodaPop\Systems\Sapien\PowerShell Studio\Configuration'
    
    #Collect the list of templates from the remote gold location
	Write-Verbose 'Collect the list of templates from the remote gold location'
    $RemoteTemplates = Get-ChildItem (Join-Path -Path $RemoteLoc -ChildPath 'Templates')

    #Collect the list of Snippets from the remote gold location
	Write-Verbose 'Collect the list of Snippets from the remote gold location'
	$RemoteSnippets = Get-ChildItem (Join-Path -Path $RemoteLoc -ChildPath 'Snippets')

	#Collect PASTA-TASTY Certificate object
	Write-Verbose 'Collect PASTA-TASTY Certificate object'
    $PASTATASTYCert = Get-ChildItem cert: -Recurse -CodeSigningCert | Where-Object -Property FriendlyName -Match PASTA-TASTYCodeSigning20
    Write-Verbose "PASTA-TASTY Signing Certificate: `n $PASTATASTYCert"

    if ($PASTATASTYCert){
        #append the Sapien 'signing' sub-key
		Write-Verbose 'append the Sapien "signing" sub-key'
        $SapienSigningReg = Join-Path -Path $SapienReg -ChildPath 'Signing'
        Write-Verbose "Sapien Signing reg key: $SapienSigningReg"
		
		#Create the reg path if it doesn't already exist
		Write-Verbose 'Create the reg path if it doesn''t already exist'
        if (!(Test-Path $SapienSigningReg)) {
			Write-Verbose 'Creating Sapien Signing reg key...'
			New-Item $SapienSigningReg -Force
        }
		
		#Force set the reg values (this will overwrite any current settings)
		Write-Verbose 'Force writing reg values for "AutoSign", "CertificateStore", "Certificate", "ExternalSignTool", "Password", "TimeStampURL"'
        New-ItemProperty -Path $SapienSigningReg -Name 'AutoSign' -Value 0 -PropertyType DWORD -Force | Out-Null
        New-ItemProperty -Path $SapienSigningReg -Name 'CertificateStore' -Value 'PASTA Very TASTY' -PropertyType STRING -Force | Out-Null
        New-ItemProperty -Path $SapienSigningReg -Name 'Certificate' -Value '' -PropertyType STRING -Force | Out-Null
        New-ItemProperty -Path $SapienSigningReg -Name 'ExternalSignTool' -Value '' -PropertyType STRING -Force | Out-Null
        New-ItemProperty -Path $SapienSigningReg -Name 'Password' -Value '' -PropertyType STRING -Force | Out-Null
        New-ItemProperty -Path $SapienSigningReg -Name 'TimeStampURL' -Value 'http://timestamp.globalsign.com/scripts/timstamp.dll' -PropertyType STRING -Force | Out-Null
    }
    else {
        Write-Warning 'PASTA-TASTY Code Signing Certificate not found. Be sure it''s installed in the current user''s store!'
    }
	
	
	
	#Set the user's options in the 'settings' sub-key
	Write-Verbose 'Set the user''s options in the "settings" sub-key'
    $SapienRegSettings = Join-Path -Path $SapienReg -ChildPath 'Settings'
    if (!(Test-Path $SapienRegSettings)) {New-Item $SapienRegSettings -Force}
    New-ItemProperty -Path $SapienRegSettings -Name 'DefaultTemplateDirectory' -Value $EnvSapienTemplates -PropertyType STRING -Force | Out-Null
	New-ItemProperty -Path $SapienRegSettings -Name 'EnableRestoreOpenFiles' -Value 1 -PropertyType DWORD -Force | Out-Null
	
	#Set the user's options in the 'Backup' sub-key
	Write-Verbose 'Set the user''s options in the "Backup" sub-key'
    $SapienRegBackup = Join-Path -Path $SapienReg -ChildPath 'Backup'
    if (!(Test-Path $SapienRegBackup)) {New-Item $SapienRegBackup -Force}
    New-ItemProperty -Path $SapienRegBackup -Name 'CreateRestorePointOnEdit' -Value 0 -PropertyType DWORD -Force | Out-Null
	
	#Set the user's options in the 'Editor' sub-key
	Write-Verbose 'Set the user''s options in the "Editor" sub-key'
	$SapienRegEditor = Join-Path -Path $SapienReg -ChildPath 'Editor'
	if (!(Test-Path $SapienRegEditor)) {New-Item $SapienRegEditor -Force}
	New-ItemProperty -Path $SapienRegEditor -Name 'TabSize' -Value 4 -PropertyType DWORD -Force | Out-Null
	New-ItemProperty -Path $SapienRegEditor -Name 'ConvertTabsIntoSpaces' -Value 1 -PropertyType DWORD -Force | Out-Null
	New-ItemProperty -Path $SapienRegEditor -Name 'HelpCommentLocation' -Value 1 -PropertyType DWORD -Force | Out-Null
	
	#Set the user's options in the 'Editor\Code Formatting' sub-key
	Write-Verbose 'Set the user''s options in the "Editor\Code Formatting" sub-key'
	$SapienRegEditorCodeFormatting = Join-Path -Path $SapienReg -ChildPath 'Editor\Code Formatting'
	if (!(Test-Path $SapienRegEditorCodeFormatting)) {New-Item $SapienRegEditorCodeFormatting -Force}
	New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'AlignAttributeParameters' -Value 1 -PropertyType DWORD -Force | Out-Null
	New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'AlignParameters' -Value 1 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'AutomaticallyFormatOnCloseBraces' -Value 0 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'AutomaticallyFormatOnNewLine' -Value 0 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'AutomaticallyFormatOnPaste' -Value 0 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'AutomaticallyFormatOnSemicolon' -Value 0 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'CurlyBracketsNewLine' -Value 0 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'EnableSmartIndent' -Value 1 -PropertyType DWORD -Force | Out-Null	
	New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'ExpandAliases' -Value 1 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'IndentAttributeParameters' -Value 2 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'IndentParamBlock' -Value 1 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'LeaveBlockOnSingleLine' -Value 1 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'ParameterAttributeNewLine' -Value 1 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'ParameterLineSpacing' -Value 2 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'ParameterTypeNewLine' -Value 0 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'ReplaceCurlyQuotes' -Value 1 -PropertyType DWORD -Force | Out-Null
    New-ItemProperty -Path $SapienRegEditorCodeFormatting -Name 'StatementKeywordNewLine' -Value 1 -PropertyType DWORD -Force | Out-Null


    #since the actual template files have to go into the 'FileTypes' sub-folder, we'll join-path
    $EnvSapienTemplates = Join-Path -Path $EnvSapienTemplates -ChildPath 'FileTypes'

    #for each template file
	$RemoteTemplates | ForEach-Object {
		Write-Verbose 'Checking / Updating templates'
        #Build the full path
        $LocalTemplate = Join-Path -Path $EnvSapienTemplates -ChildPath $_.PSChildName
        Write-Verbose "Local: $LocalTemplate"
        Write-Verbose "Remot: $($_.LastWriteTime)"
        
        #If the local file is older than the remote template
        if ((Get-Item $LocalTemplate -ErrorAction SilentlyContinue).LastWriteTime -lt $_.LastWriteTime){
            #Create the local DIR if it doesn't already exist
            if (!(Test-Path $EnvSapienTemplates)){New-Item $EnvSapienTemplates -ItemType Directory -Force | Out-Null}

            #copy file
            Copy-Item -Path $_.FullName -Destination $EnvSapienTemplates -Force | Out-Null
            Write-Verbose "Copying: $_"
        }
        else {
            Write-Verbose "Newer (no copy): $_"
        }
    }
	
	#Set the user's options in the 'Panels' sub-key
	Write-Verbose 'Set the user''s options in the "Panels" sub-key'
    $SapienRegPanels = Join-Path -Path $SapienReg -ChildPath 'Panels'
    if (!(Test-Path $SapienRegPanels)) {New-Item $SapienRegPanels -Force}
    New-ItemProperty -Path $SapienRegPanels -Name 'CustomSnippetFolder' -Value $EnvSapienSnippets -PropertyType STRING -Force | Out-Null

    #for each snippet file
    $RemoteSnippets | ForEach-Object {
		Write-Verbose 'Checking / Updating snippets'
		#Build the full path
        $LocalSnippet = Join-Path -Path $EnvSapienSnippets -ChildPath $_.PSChildName
        Write-Verbose "Local: $LocalSnippet"
        Write-Verbose "Remot: $($_.LastWriteTime)"
        
        #If the local file is older than the remote template
        if ((Get-Item $LocalSnippet -ErrorAction SilentlyContinue).LastWriteTime -lt $_.LastWriteTime){
            #Create the local DIR if it doesn't already exist
            if (!(Test-Path $EnvSapienSnippets)){New-Item $EnvSapienSnippets -ItemType Directory -Force | Out-Null}

            #copy file
            Copy-Item -Path $_.FullName -Destination $EnvSapienSnippets -Force | Out-Null
            Write-Verbose "Copying: $_"
        }
        else {
            Write-Verbose "Newer (no copy): $_"
        }
    }

    [System.Reflection.Assembly]::LoadWithPartialName("System.Windows.Forms") 
    [System.Windows.Forms.MessageBox]::Show($_,'Press OK to close PowerShell Studio', 'Application Restart Required')
    Get-Process 'Add-Type -AssemblyName System.ReflectionPowerShell Studio' -ErrorAction SilentlyContinue | Stop-Process -ErrorAction SilentlyContinue
#}
