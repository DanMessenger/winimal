@{
    Items = @(
        @{Id='Recall'; Location='Settings > Privacy & security > Recall & snapshots'
          Action='On supported PCs, switch off saving snapshots. Check the status after sign-in. Leave existing history intact unless you separately decide to delete it.'}
        @{Id='RecallFilters'; Location='Settings > Privacy & security > Recall & snapshots'
          Action='If keeping Recall, review filtered apps and websites. Add sensitive apps and check the exclusions before using them.'}
        @{Id='RecallRetention'; Location='Settings > Privacy & security > Recall & snapshots > Storage'
          Action='Review space and retention limits. Lower limits can permanently discard older snapshots. Leave unchanged if you need the history.'}
        @{Id='ClickToDo'; Location='Settings > search for Click to Do'
          Action='Review available shortcut controls. On managed devices ask the administrator about DisableClickToDo. If no switch is offered, leave policies untouched.'}
        @{Id='CopilotKey'; Location='Settings > Personalisation > Text input'
          Action='Where available, change the Copilot keyboard key to Search. Check the physical key and restore the original assignment if needed.'}
        @{Id='CopilotStartup'; Location='Settings > Apps > Startup'
          Action='If Copilot is listed, switch off its startup entry. Sign in again and check it can still be launched on demand.'}
        @{Id='NotepadAI'; Location='Notepad > Settings'
          Action='Switch off supported AI writing features and reopen Notepad. Check the toolbar and context menu.'}
        @{Id='PaintAI'; Location='Paint > Settings'
          Action='Review AI controls offered by this version. If absent, ask the administrator about Paint policies for Cocreator, Image Creator and Generative Fill.'}
        @{Id='SemanticSearch'; Location='Settings > Privacy & security > Search'
          Action='Review indexed locations and exclude private folders where available. This narrows indexed content and does not turn off the semantic search engine.'}
        @{Id='AISuggestions'; Location='Settings > Privacy & security > General or Recommendations & offers'
          Action='Review personalised offers and suggested content. These preferences do not disable AI models. Check individual app settings for additional controls.'}
        @{Id='ActivityHistory'; Location='Settings > Privacy & security > Activity history'
          Action='If offered, disable storing activity history on this device. Clearing the history is a separate irreversible action.'}
        @{Id='Diagnostics'; Location='Settings > Privacy & security > Diagnostics & feedback'
          Action='Turn off optional diagnostic data if available. Required diagnostics and managed policies remain in effect.'}
        @{Id='DeliveryOptimisation'; Location='Settings > Windows Update > Advanced options > Delivery Optimisation'
          Action='Review downloads from other PCs and bandwidth limits. Leave Windows Update and its services enabled.'}
        @{Id='Indexing'; Location='Settings > Privacy & security > Search or Searching Windows'
          Action='Compare Classic and Enhanced indexing. Review exclusions and test searches for files you rely on before reducing scope.'}
        @{Id='BackgroundPermissions'; Location='Settings > Apps > Installed apps > Advanced options'
          Action='Where available, set background permissions for an individual app to Never. Check notifications and synchronisation afterwards.'}
        @{Id='OneDrive'; Location='OneDrive > Settings > Sync and backup'
          Action='Review backup and sync status before changing anything. To reduce Explorer clutter use HideCloudRecommendations. Leave accounts linked and files in place.'}
        @{Id='Gallery'; Location='Explorer > Gallery > Collection'
          Action='Review included folders where supported. Changing a collection does not require deleting photos. Winimal leaves the shell namespace intact.'}
        @{Id='ClassicMenu'; Location='Explorer > item context menu'
          Action='Use Show more options or Shift+F10 to access legacy commands. Winimal does not replace shell handlers.'}
        @{Id='ShortcutSuffix'; Location='Explorer > newly created shortcut'
          Action='Use F2 to rename the shortcut. Winimal leaves the binary shortcut naming counter untouched.'}
    )
}
