# Copy to MyWinimal.psd1 and comment out any change you do not want.
# App removals and feature disables also require explicit consent.
@{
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
        # Optimisation
        'LongPaths'                          # Enable long paths
        # Privacy
        'DisableAdvertisingId'               # Disable personalised advertising ID
        'DisableTailoredExperiences'         # Disable tailored experiences
        'DisableAppLaunchTracking'           # Disable app launch tracking
    )
}
