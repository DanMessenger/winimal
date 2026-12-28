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
