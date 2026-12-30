@{
    Tweaks = @(
        @{
            Id='EnableGameMode'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\GameBar'; Name='AutoGameModeEnabled'; Value=1; Kind='DWord'
            Description='Enable automatic Game Mode'
            Note='No speedup is assumed.'
            Verify='Check Game Mode settings and compare the same workload.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableGameAudio'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name='AudioCaptureEnabled'; Value=0; Kind='DWord'
            Description='Exclude audio from game recordings'
            Note='Expect silent video.'
            Verify='Record a test clip with capture enabled.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableGameMicrophone'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name='MicrophoneCaptureEnabled'; Value=0; Kind='DWord'
            Description='Start game recordings with microphone off'
            Note='Recorded narration may be missing until you enable the microphone.'
            Verify='Check the microphone toggle at the start of a recording.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='HideRecordingCursor'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name='CursorCaptureEnabled'; Value=0; Kind='DWord'
            Description='Hide the cursor in game captures'
            Note='Build-dependent. Viewers may struggle to follow recorded demonstrations.'
            Verify='Record a clip and inspect pointer visibility.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableBatteryCapture'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name='HistoricalCaptureOnBatteryAllowed'; Value=0; Kind='DWord'
            Description='Avoid background capture on battery'
            Note='Build-dependent. Recent gameplay may be unavailable to save while unplugged.'
            Verify='Check background recording while unplugged on a laptop.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='UseStandardRecordingQuality'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name='VideoEncodingBitrateMode'; Value=0; Kind='DWord'
            Description='Request standard recording quality'
            Note='Build-dependent. Fine detail in recorded clips may be less clear.'
            Verify='Check Captures settings and compare a short recording for quality changes.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
