# Scope is chosen before any output path or registry target is used.
function Test-WinimalAdmin {
    $principal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-WinimalRoot {
    param([ValidateSet('User','Machine')][string]$Scope)
    if ($Scope -eq 'Machine') {
        return [IO.Path]::Combine([Environment]::GetFolderPath('CommonApplicationData'),'WinimalMachineRuns')
    }
    if (Test-WinimalAdmin) {
        # Never let an elevated process consume a standard user's writable history.
        $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
        return [IO.Path]::Combine([Environment]::GetFolderPath('CommonApplicationData'),"WinimalAdmin-$sid")
    }
    return [IO.Path]::Combine([Environment]::GetFolderPath('LocalApplicationData'),'Winimal','Runs')
}

function Assert-WinimalScope {
    param([hashtable]$Context)
    if ($Context.Scope -notin 'Machine','User') { throw 'Invalid scope.' }
    if ((Test-WinimalAdmin) -ne $Context.Protected -or ($Context.Scope -eq 'Machine' -and -not $Context.Protected)) {
        throw 'The Windows security context changed. Start Winimal again.'
    }
    if ($Context.Protected -and $Context.StateRoot -cne (Get-WinimalRoot $Context.Scope)) {
        throw 'Protected journal root cannot be overridden.'
    }
}

function Get-WinimalScope {
    param([hashtable]$Tweak)
    if ($Tweak.Type -eq 'Feature') { return 'Machine' }
    if ($Tweak.Type -eq 'App') { return 'User' }
    if ($Tweak.Type -ne 'Registry') { throw 'Unknown tweak type.' }
    if ($Tweak.Path -match '^HKLM:\\') { return 'Machine' }
    if ($Tweak.Path -match '^HKCU:\\') { return 'User' }
    throw 'Unsupported registry hive.'
}

function Assert-WinimalTarget {
    param($Context,$Tweak)
    if ($Tweak.Id -isnot [string] -or $Tweak.Id -notmatch '\A[A-Za-z][A-Za-z0-9]*\z' -or
        $Tweak.Name -isnot [string] -or $Tweak.Name -notmatch '\A[A-Za-z0-9_-]+\z' -or
        $Tweak.Path -isnot [string] -or $Tweak.Path -notmatch '\A(HKCU|HKLM):(\\[A-Za-z0-9_ -]+)+\z') {
        throw 'Invalid registry target.'
    }
    if ($Context.Scope -eq 'User' -and $Tweak.Path -match '^HKCU:') { return }
    if ($Context.Scope -eq 'Machine' -and $Tweak.Id -ceq 'LongPaths' -and
        $Tweak.Path -ceq 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -and
        $Tweak.Name -ceq 'LongPathsEnabled' -and $Tweak.Kind -ceq 'DWord' -and
        $Tweak.Value -is [int] -and $Tweak.Value -eq 1) { return }
    throw 'Registry target is not allowed in this scope.'
}

function New-WinimalMachineAcl {
    $acl = [Security.AccessControl.DirectorySecurity]::new()
    # Owner Rights limits implicit owner permissions on inherited objects.
    $acl.SetSecurityDescriptorSddlForm('O:BAD:P(A;OICI;FA;;;BA)(A;OICI;FA;;;SY)(A;OICI;RC;;;OW)')
    return $acl
}

function Assert-WinimalMachineAcl {
    param($Acl,[bool]$Root)
    $sid = [Security.Principal.SecurityIdentifier]
    if ($Root -and (-not $Acl.AreAccessRulesProtected -or $Acl.GetOwner($sid).Value -notin 'S-1-5-32-544','S-1-5-18')) {
        throw 'Untrusted machine journal owner or inheritance.'
    }
    $rules = @($Acl.GetAccessRules($true,$true,$sid))
    if ($rules.Count -ne 3) { throw 'Unexpected machine journal permissions.' }
    foreach ($id in 'S-1-5-32-544','S-1-5-18','S-1-3-4') {
        $rule = @($rules | Where-Object { $_.IdentityReference.Value -eq $id })
        $rights = if ($id -eq 'S-1-3-4') { 'ReadPermissions' } else { 'FullControl' }
        if ($rule.Count -ne 1 -or $rule[0].AccessControlType -ne 'Allow' -or
            $rule[0].FileSystemRights -ne $rights -or $rule[0].PropagationFlags -ne 'None' -or
            ($Root -and [int]$rule[0].InheritanceFlags -ne 3) -or
            (-not $Root -and -not $rule[0].IsInherited)) {
            throw 'Unsafe machine journal permissions.'
        }
    }
}

function Assert-WinimalPath {
    param($Context,[string]$Path)
    $full = [IO.Path]::GetFullPath($Path)
    if ($Path -cne $full -or $full -notmatch '^[A-Za-z]:\\' -or $full.Substring(2).Contains(':')) {
        throw 'Expected an absolute local journal path.'
    }
    if (-not $full.Equals($Context.StateRoot,[StringComparison]::Ordinal) -and
        -not $full.StartsWith(($Context.StateRoot + '\'),[StringComparison]::Ordinal)) {
        throw 'Journal path outside its scope root.'
    }
    $part = [IO.Path]::GetPathRoot($full)
    foreach ($segment in $full.Substring(3).Split('\')) {
        $part = [IO.Path]::Combine($part,$segment)
        try { $attributes = [IO.File]::GetAttributes($part) }
        catch [IO.FileNotFoundException],[IO.DirectoryNotFoundException] { break }
        if ($attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Journal link refused: $part" }
        if ($Context['Protected'] -and $part.Length -ge $Context.StateRoot.Length) {
            Assert-WinimalMachineAcl (Get-Acl -LiteralPath $part -ErrorAction Stop) ($part -ceq $Context.StateRoot)
        }
    }
}

function Open-WinimalLock {
    param($Context,[switch]$Create)
    Assert-WinimalScope $Context
    if ($Context.SessionLock) { return }
    $root = $Context.StateRoot
    Assert-WinimalPath $Context $root
    if ($Create -and -not [IO.Directory]::Exists($root)) {
        $dir = [IO.DirectoryInfo]::new($root)
        if ($Context.Protected) {
            $acl = New-WinimalMachineAcl
            if ($PSVersionTable.PSEdition -eq 'Desktop') { $dir.Create($acl) }
            else { [IO.FileSystemAclExtensions]::Create($dir,$acl) }
        } else { $dir.Create() }
        Assert-WinimalPath $Context $root
    }
    $lock = Join-Path $root 'writer.lock'
    Assert-WinimalPath $Context $lock
    $mode = if ($Create) { 'OpenOrCreate' } else { 'Open' }
    $handle = [IO.File]::Open($lock,$mode,'ReadWrite','None')
    if ($Context.HoldLock) { $Context.SessionLock = $handle }
    else { return $handle }
}
