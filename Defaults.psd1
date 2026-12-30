# Copy to MyWinimal.psd1 and comment out any change you do not want.
# App removals and feature disables also require explicit consent.
@{
    Baseline = '0.3.0'
    Enabled = @(
        # Applications
        'RemoveSolitaire'                    # Solitaire Collection
        'RemoveBingNews'                     # Microsoft News
        'RemoveClipchamp'                    # Clipchamp video editor
        'RemoveBingWeather'                  # Microsoft Weather
        'RemoveOfficeHub'                    # Microsoft 365 hub (not installed Office desktop apps)
        'RemoveFeedbackHub'                  # Feedback Hub
        'RemoveXboxApp'                      # Xbox app; may affect Game Pass
        'RemoveXboxOverlay'                  # Xbox Game Bar; may affect recording
        'RemovePhoneLink'                    # Phone Link; disconnects phone integration
        'RemoveCopilot'                      # Copilot app; does not modify Recall or system AI
        # Consumer
        'HideWidgets'                        # Hide Widgets button
        'DisableWelcome'                     # Reduce welcome experience
        'DisableTips'                        # Reduce Windows tips
        'DisableSettingsSuggestions'         # Reduce Settings suggestions
        'DisableStartRecommendations'        # Reduce Start tips and recommendations
        'DisableSilentAppSuggestions'        # Reduce suggested consumer app installation
        # Features
        'DisableXps'                         # Microsoft XPS Document Writer
        'DisableWorkFolders'                 # Work Folders client
        # Gaming
        'DisableBackgroundCapture'           # Disable background game capture
        'DisableGameCapture'                 # Disable Game Bar capture
        'DisableGameDvrUser'                 # Disable user Game DVR preference
        'DisableControllerGameBar'           # Disable controller shortcut to Game Bar
        # Interface
        'ShowExtensions'                     # Show file extensions
        'ShowHidden'                         # Show hidden files
        'DisableShake'                       # Disable shake-to-minimise
        'HideTaskView'                       # Hide Task View button
        'DisableTransparency'                # Disable transparency effects
        'DisableTaskbarAnimations'           # Disable taskbar animations
        'DisableWindowAnimations'            # Disable minimise/maximise animation
        # Optional experiments. Uncomment individually to opt in.
        # 'OpenExplorerThisPC'
        # 'HideTaskbarSearch'
        # 'AlignTaskbarLeft'
        # Optimisation
        'LongPaths'                          # Enable long paths
        # Privacy
        'DisableAdvertisingId'               # Disable personalised advertising ID
        'DisableTailoredExperiences'         # Disable tailored experiences
        'DisableAppLaunchTracking'           # Disable app launch tracking
        # Additional opt-ins. Uncomment only the IDs you have reviewed.
        # 'DisableStartSuggestions'              Experimental
        # 'DisableSettingsPromotions'            Experimental
        # 'DisableSettingsBanners'               Experimental
        # 'DisableSystemPaneSuggestions'         Experimental
        # 'DisableSoftLanding'                   Experimental
        # 'DisableSuggestedPreinstalls'          Experimental
        # 'DisableOemSuggestions'                Experimental
        # 'DisableLockScreenTips'                Experimental
        # 'DisableLockScreenRotation'            Experimental
        # 'DisableExplorerPromotions'            Advanced
        # 'DisableSetupReminders'                Experimental
        # 'DisableSettingsAccountPrompts'        Advanced
        # 'DisableStartAccountPrompts'           Experimental
        # 'DisableSearchHighlights'              Optional
        # 'HideRecentFiles'                      Advanced
        # 'HideFrequentFolders'                  Advanced
        # 'HideCloudRecommendations'             Experimental
        # 'DisableRecentDocuments'               Advanced
        # 'ShowExplorerStatus'                   Optional
        # 'DisableExplorerInfoTips'              Optional
        # 'ShowCompressedColour'                 Optional
        # 'ShowItemCheckboxes'                   Optional
        # 'HideEmptyDrives'                      Optional
        # 'ExpandCurrentFolder'                  Optional
        # 'SimplifyNavigation'                   Optional
        # 'DisableThumbnails'                    Advanced
        # 'DisablePreviewHandlers'               Advanced
        # 'SeparateExplorerWindows'              Advanced
        # 'HideDesktopIcons'                     Advanced
        # 'HideTaskbarBadges'                    Optional
        # 'DisableTaskbarFlashing'               Advanced
        # 'DisableDesktopCorner'                 Optional
        # 'ShowTaskbarLabels'                    Optional
        # 'ShowSecondaryLabels'                  Optional
        # 'HideSecondaryTaskbars'                Advanced
        # 'HideClockSeconds'                     Optional
        # 'HideEndTask'                          Experimental
        # 'PreferStartPins'                      Experimental
        # 'DisableWindowSharingShortcut'         Experimental
        # 'HideChatButton'                       Experimental
        # 'DisableSearchHistory'                 Advanced
        # 'DisablePersonalCloudSearch'           Advanced
        # 'DisableWorkCloudSearch'               Advanced
        # 'DisableOnlineSpeech'                  Advanced
        # 'RestrictTypingLearning'               Advanced
        # 'RestrictInkLearning'                  Advanced
        # 'DisableContactLearning'               Experimental
        # 'DisableInputPersonalisation'          Advanced
        # 'DisableTypingFeedback'                Experimental
        # 'DisableFeedbackRequests'              Experimental
        # 'DisableClipboardHistory'              Advanced
        # 'DisableClipboardAutoUpload'           Advanced
        # 'DisableClipboardSync'                 Advanced
        # 'RestrictAppLocation'                  Advanced
        # 'RestrictAppContacts'                  Advanced
        # 'RestrictAppCalendar'                  Advanced
        # 'RestrictAccountInfo'                  Advanced
        # 'DisableNearbySharing'                 Advanced
        # 'DisableSharedExperiences'             Advanced
        # 'DisableThemeSync'                     Experimental
        # 'DisableBrowserSettingsSync'           Experimental
        # 'DisableLanguageSync'                  Experimental
        # 'DisableAccessibilitySync'             Advanced
        # 'DisableWindowsSettingsSync'           Experimental
        # 'DisableCredentialSync'                Advanced
        # 'EnableGameMode'                       Optional
        # 'DisableGameAudio'                     Advanced
        # 'DisableGameMicrophone'                Advanced
        # 'HideRecordingCursor'                  Experimental
        # 'DisableBatteryCapture'                Experimental
        # 'UseStandardRecordingQuality'          Experimental
        # 'RestrictBackgroundApps'               Advanced
        # 'DisableAppRestart'                    Optional
        # 'DisableExplorerRestore'               Optional
        # 'DisableDesktopPeek'                   Experimental
        # 'DisableAeroPeek'                      Experimental
        # 'DisableThumbnailCaching'              Experimental
        # 'DisableSelectionFade'                 Optional
        # 'DisableIconShadows'                   Optional
        # 'DisableWindowContentsOnDrag'          Optional
        # 'DisableFontSmoothing'                 Advanced
        # 'DisableStartupDelay'                  Experimental
        # 'DisableStorageSense'                  Advanced
        # 'HideThumbnailTypeIcons'               Optional
        # 'PreferDriveLetters'                   Experimental
        # 'DisableFolderSizeTips'                Optional
        # 'DisableSharingWizard'                 Advanced
        # 'ShowFolderMergeConflicts'             Optional
        # 'HideProtectedFiles'                   Optional
        # 'EnableCompactExplorer'                Optional
        # 'ShowFullPath'                         Optional
        # 'ShowExplorerMenus'                    Experimental
        # 'ScrollInactiveWindows'                Optional
        # 'DisableAutomaticAccent'               Experimental
        # 'DisableTaskbarAccent'                 Optional
        # 'DisableTitleBarAccent'                Optional
        # 'DisableSnapFlyout'                    Optional
        # 'DisableSnapBar'                       Optional
        # 'DisableSnapSuggestions'               Optional
        # 'DisableSnapGroups'                    Experimental
        # 'HideLegacyCopilotButton'              Experimental
        # 'DisableTelnet'                        Advanced
        # 'DisableTftp'                          Advanced
        # 'DisableSimpleTcp'                     Advanced
        # 'DisableDirectPlay'                    Advanced
        # 'DisableProjFs'                        Advanced
        # 'DisableNfsClient'                     Advanced
        # 'DisableTiffFilter'                    Advanced
        # 'DisablePrintToPdf'                    Advanced
    )
}
