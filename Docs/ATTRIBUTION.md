# Attribution and implementation references

Winimal is an independent Windows debloat, optimisation and audit toolkit.
Its implementation is original, with conceptual inspiration from:

- https://github.com/Raphire/Win11Debloat
- https://github.com/ChrisTitusTech/winutil
- https://github.com/farag2/Sophia-Script-for-Windows

No upstream source has been copied or bundled; no upstream utilities are
executed. If code is incorporated in a later release, review the licence
at the specific upstream revision and preserve required notices.

Microsoft documentation consulted:

- https://learn.microsoft.com/windows/apps/develop/settings/settings-windows-11
- https://learn.microsoft.com/windows/client-management/mdm/policy-csp-admx-filesys
- https://learn.microsoft.com/windows/client-management/mdm/policy-csp-windowsai
- https://learn.microsoft.com/windows/client-management/mdm/policy-csp-system
- https://learn.microsoft.com/powershell/module/dism/disable-windowsoptionalfeature

Documented settings and longstanding registry preferences are not the same:
some user preferences in the catalogue are version-dependent and best effort.
They require validation against actual Windows 11 builds.

## Additional setting and guide references

- [Windows settings reference](https://learn.microsoft.com/windows/apps/develop/settings/settings-windows-11) covers selected Game Bar and Start preferences.
- [Windows AI policies](https://learn.microsoft.com/windows/client-management/mdm/policy-csp-windowsai) describes policy scope and build constraints. Winimal leaves these policies untouched.
- [Recall controls](https://support.microsoft.com/en-us/windows/privacy/privacy-and-control-over-your-recall-experience) and [Click to Do](https://support.microsoft.com/en-us/windows/ai/ai-features/click-to-do-do-more-with-what-s-on-your-screen) inform manual guidance.
- [Windows indexing](https://support.microsoft.com/en-us/windows/experience/performance-optimization/search-indexing-in-windows) and [Notepad writing features](https://support.microsoft.com/en-us/windows/ai/ai-apps/enhance-your-writing-with-ai-in-notepad) describe controls available on supported versions.
- Community examples for [Explorer notifications](https://www.elevenforum.com/t/enable-or-disable-sync-provider-notifications-in-file-explorer-in-windows-11.5200/) and [search highlights](https://www.elevenforum.com/t/enable-or-disable-search-highlights-in-windows-11.5735/) provide candidates for VM testing.
