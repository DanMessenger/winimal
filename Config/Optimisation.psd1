@{
    Tweaks = @(
        @{
            Id='LongPaths'; Type='Registry'; Risk='Compatibility'; Path='HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem'; Name='LongPathsEnabled'; Value=1; Kind='DWord'
            Description='Enable long paths'
            Note='Applies only to long-path-aware applications. Restart affected processes.'
            Verify='Reopen a long-path-aware test app and try a path beyond 260 characters.'
            MinBuild=22000; Restart='ReopenApp'
        }
    )
}
