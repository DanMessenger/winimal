@{
    Tweaks = @(
        @{ Id='LongPaths'; Type='Registry'; Risk='Compatibility'; Path='HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem'; Name='LongPathsEnabled'; Value=1; Kind='DWord'; Description='Enable long paths'; Note='Applies only to long-path-aware applications. Restart affected processes.'; MinBuild=22000 }
    )
}
