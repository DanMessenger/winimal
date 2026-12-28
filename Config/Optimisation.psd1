@{
    Tweaks = @(
        @{ Id='LongPaths'; Type='Registry'; Module='Optimise'; Path='HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem'; Name='LongPathsEnabled'; Value=1; Kind='DWord'; Level='Balanced'; Description='Enable long paths'; Note='Applies only to long-path-aware applications. Restart affected processes.'; MinBuild=22000 }
    )
}
