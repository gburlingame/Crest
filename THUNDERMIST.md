# Thundermist

Thundermist is a private build of [Crest](https://github.com/pauljoda/Crest),
kept on the `thundermist` branch of this fork. This file lists every way it
differs from upstream Crest. A change that lands on this branch adds or updates
its entry here in the same commit.

Each entry names the upstream files it edits, because those are the files a
merge from upstream can conflict on. Files the fork adds are listed separately;
upstream never touches them.

## Build and updates

### Its own app identity

Thundermist has its own name, bundle identifier (`com.theburl.thundermist`),
iCloud container and data folder, so it runs beside an installed official
Crest without sharing anything. It is signed with this Mac's Apple Development
identity. Software updates are off, so an official update can never replace
it; it updates by rebuilding from source. Passkeys and iCloud Passwords stay
off until Apple grants the managed capability to this team.

- Upstream files edited: `CrestMac/App/BrowserMacApplication.swift`,
  `CrestMac/Configuration/Crest-Info.plist`,
  `CrestShared/Application/ProductIdentity.swift`,
  `Scripts/control-plane/package-chromium-host.py` (replaces the prebuilt
  engine's fixed profile path), `CrestTests/BrowserSoftwareUpdateTests.swift`
  (confirms official updates can't replace this build)
- Files added: `CrestMac/Configuration/Thundermist.entitlements`,
  `Scripts/install-thundermist.sh`

### The Thundermist name

The app shows the name Thundermist. The name is applied to a copy of the source
just before it is built, so upstream's text stays as it is and new upstream
text is renamed automatically. Only standalone uses of the word in string
literals, the translation catalog and the release notes change. Text compiled
into the prebuilt Chromium engine keeps the Crest name.

- Upstream files edited: none
- Files added: `Scripts/thundermist-rebrand.py`

### Updating from Crest

`Scripts/update-thundermist.sh` merges upstream Crest, resolves the conflicts
every merge of this fork can hit (the version, the release notes, the generated
contract files and the Xcode project), checks that Crest has published the
Chromium engine the merged code needs, runs the core tests, commits the merge
and reinstalls. Any other conflict cancels the merge. A weekly reminder checks
for upstream changes on Sundays and only notifies.

A merge can stop short of upstream's latest commit, to take the part that
doesn't conflict first, but only at a commit whose engine Crest still
publishes. Crest keeps just its last few engines, and a commit that changes
the engine's inputs can have none at all, so check
`python3 Scripts/control-plane/chromium_engine.py tag` at the chosen commit
against `gh release view <tag> --repo pauljoda/Crest` before merging it.

The tracked Xcode project is kept current with the fork's own files: the
update script regenerates it from `project.yml` after every merge, so building
straight from Xcode works.

- Upstream files edited: `Crest.xcodeproj/project.pbxproj` (regenerated)
- Files added: `Scripts/update-thundermist.sh`,
  `Scripts/thundermist-update-reminder.sh`

### A disk image for other Macs

`Scripts/install-thundermist.sh --dmg` makes a Thundermist disk image that any
Apple Silicon Mac on macOS 26.1 or later installs without Xcode: open it and
drag Thundermist to Applications. It builds as the install does, then signs
with the team's Developer ID instead of Apple Development, has Apple notarize
the app and the image, and leaves `Thundermist-<version>.dmg` on the Desktop
(`--output` picks another path). It never touches `/Applications` or a running
Thundermist. Thundermist has no automatic updates, so each update is a new
image.

The image opens on one fixed window with no toolbar or sidebar: Thundermist on
the left, Applications on the right, an arrow between them and "Drag
Thundermist to Applications" across the top, over a dusk sky in the icon's
afterglow colors. The image itself wears the Thundermist icon.
`Scripts/thundermist-disk-image.py` sets the layout and
`Scripts/thundermist-disk-image-background.swift` draws the picture; the band
under the icons' names stays a middle tone so they read in light and dark
mode. dmgbuild writes the layout Finder reads, from a Python environment the
script sets up in `~/Library/Caches/Thundermist/disk-image-tools` with the
versions pinned by hash in `Scripts/thundermist-disk-image-requirements.txt`.
It needs `python3` 3.10 or later.

It needs three things from the team's Apple developer account, and lists any
that are missing before it builds:

- a Developer ID Application certificate. Xcode's Manage Certificates can
  refuse it, wrongly saying only the Account Holder may make one; the
  developer website makes it from a request saved by Certificate Assistant
  (`/System/Library/CoreServices/Certificate Assistant.app`)
- a Developer ID provisioning profile for `com.theburl.thundermist`; one left
  in `~/Downloads` is copied to where Xcode keeps profiles
- notarization credentials saved with
  `xcrun notarytool store-credentials thundermist-notary --apple-id <Apple ID> --team-id K8SB434BHR`
  (`THUNDERMIST_NOTARY_PROFILE` names another keychain profile)

A disk image signs for iCloud's Production environment, as a Developer ID app
must, while the development install stays on Development. The two
environments hold separate data, so Macs sync with each other only when they
run the same kind of build, and the container's schema has to be deployed to
Production in the CloudKit Console before a disk image build can sync.

`--dmg --development` makes an image of the development build instead,
`Thundermist-<version>-Development.dmg`, which shares the development
install's iCloud data. It is signed with Apple Development and not notarized,
so it opens only on the Macs its development profile lists, and the first
time macOS asks for Open Anyway in System Settings > Privacy & Security.
Register each Mac's Provisioning UDID (System Information > Hardware) at
developer.apple.com under Devices, make a macOS App Development profile for
`com.theburl.thundermist` that lists them, and download it; the script stops
before building when its profile lists only one Mac. It can stop opening once
its certificate or profile expires, and a new image fixes that.

Each kind of build picks only its own kind of profile, the newest one that
grants the app, and a newer one in `~/Downloads` is copied to where Xcode keeps
profiles. If a build stops with "Directory not empty" for a
`crest-package-probe` folder, run it again: Chromium's crash reporter can
outlive the packager's page check and write into its folder as it is removed.

- Upstream files edited: none
- Files changed: `Scripts/install-thundermist.sh` (added by the fork)
- Files added: `Scripts/thundermist-disk-image.py`,
  `Scripts/thundermist-disk-image-background.swift`,
  `Scripts/thundermist-disk-image-requirements.txt`

## Appearance and behavior

### Sidebar tab text at 14pt

Sidebar tabs on Mac use San Francisco Regular at 14pt, matching Arc, instead of
13pt, including at the default tab size. Upstream's tab size slider scales that
14pt as it scales 13pt: text moves half as far as the rows. The rename field
uses the same font. Touch layouts are unchanged.

- Upstream files edited:
  `CrestShared/Features/Sidebar/Styles/BrowserSidebarDensityFont.swift`,
  `CrestShared/Features/Sidebar/Support/BrowserSidebarDensity.swift`,
  `CrestShared/Features/Sidebar/Components/BrowserSidebarTabRow/Components/BrowserSidebarTabRenameField.swift`

### Thundermist gradients

Sixteen two-color gradients (Thundermist, Midnight, Ocean, Aurora, Forest,
Dusk, Plum, Ember, Graphite, Sunrise, Peach, Rose, Lavender, Sky, Seafoam and
Sand) are Space color schemes. Upstream's Modern editor lists every scheme
among its color presets, so they appear there with no editor change. New
Spaces take them in turn, and the first Space, Personal, and the Getting
Started practice Space wear the Thundermist gradient. Setup's look previews
start from it too.

The schemes are a list in `SpaceScheme.cs` that upstream may add to; a merge
that does conflicts there, and keeps both.

- Upstream files edited:
  `CrestCore/src/CrestCore/Contracts/Session/Branding/Terms/SpaceScheme.cs`
  (the gradients), `CrestCore/src/CrestCore/Domain/Spaces/SpaceTemplate.cs`
  and `CrestCore/src/CrestCore/Contracts/Setup/SetupLook.cs` (new Spaces take
  them in turn), `CrestShared/Features/Onboarding/Support/SetupLook+Preview.swift`

### Only Modern and Simple on Mac

Thundermist shows none of Crest's heraldic theming on Mac. Settings →
Appearance offers only the Modern and Simple styles, Modern is the default,
and a Space's own style can only be one of the two. A Space's editor leaves
out the full Crest Studio that upstream folds under Advanced, with its
banners, crests and heraldic emblems. Setup skips the choice of look and makes
Modern Spaces. Its welcome page shows a plain icon in the Thundermist
gradient, cycling through the gradients where Crest cycles through its
templates' banners. A Space's settings read Edit Look… instead of Edit Crest…
and leave out Artwork Credits, and the Getting Started practice sidebar shows
plain icons. iPhone and iPad keep upstream's choices.

A device that stored no style, as every release before the styles did, or
stored Heraldic, moves its Spaces to their look in the style they show now on
the first launch, then stores the styles so that happens only once. A stored
Heraldic style, shared or a Space's own, reads as none, so the Space follows
the default. Upstream's test that the default style is Heraldic now expects
Modern.

- Upstream files edited (core): `Device.SetupDraft.cs`, `StartSetup.cs` and
  `DevicePlatform.cs` under `CrestCore/src/CrestCore/` (setup skips the look)
- Upstream files edited (styles):
  `CrestShared/Features/Settings/Models/BrowserCustomizationStyle.swift`
  (the offered styles and the default),
  `CrestShared/Features/Settings/Components/BrowserLookAndFeelGroups/BrowserCustomizationStyleGroup.swift`
  (the style buttons),
  `CrestShared/Features/Spaces/Components/Forge/BrowserCrestForge.swift` (no
  Advanced studio), `CrestMac/App/BrowserMacApplication.swift` (the one-time
  move at launch), `CrestTests/BrowserSpaceBrandingTests.swift` (the default)
- Upstream files edited (Mac):
  `CrestMac/Features/Onboarding/BrowserOnboardingWindow/Components/BrowserOnboardingWelcomePage/BrowserOnboardingWelcomePage.swift`,
  `CrestMac/Features/Onboarding/BrowserOnboardingWindow/Components/BrowserOnboardingWindowContent.swift`,
  `CrestMac/Features/Onboarding/BrowserOnboardingWindow/Models/BrowserOnboardingFlow.swift`,
  `CrestMac/Features/Settings/Components/BrowserSettingsSpacePage.swift`,
  `CrestMac/Features/Settings/Models/BrowserSpaceSettingsTab.swift` (search
  terms)
- Upstream files edited (shared):
  `CrestShared/Features/GettingStarted/BrowserGettingStartedPracticeSidebar.swift`
- Files added: `CrestShared/Domain/BrowserSpace/Branding/SpaceScheme+Gradients.swift`,
  `CrestShared/Application/BrowserStore/BrowserStore+LeavingHeraldic.swift`,
  `CrestTests/ThundermistStyleTests.swift`

### Opaque command palette

The command palette, which ⌘L and the Start Page open, draws on the solid
window background instead of Liquid Glass, so the page behind it never shows
through. The Ctrl-Tab recent-tabs switcher keeps its glass.

- Upstream files edited:
  `CrestShared/Features/Chrome/Components/BrowserCommandPalette/Components/BrowserCommandPaletteCard.swift`,
  `CrestShared/Features/Chrome/Components/BrowserCommandPalette/Support/BrowserCommandPaletteOverlayTransition.swift`
  (a comment)

### New Tab is one field

New Tab (⌘T, and the sidebar's New Tab button) shows a single field instead of
the command palette, with no recent tabs, actions, history or suggestions.
Return opens what was typed in a new tab: the address it names, or a search
with the Space's default engine. Escape or a click beside the field closes it
without opening a tab. Editing an address with ⌘L, the Start Page's own field
and a Quick Window's palette keep the full command palette.

The field is a native Mac text field that makes itself the window's keyboard
target as soon as it is on screen, as the palette's field does, so the first
keys typed after ⌘T land in it. A SwiftUI field that asks for focus as it
appears can believe it has focus while the page still gets the keys.

What counts as an address is stricter than in the rest of Crest. Text with a
scheme opens as typed; a full IP address, `localhost` or a local name such as
`nas.local` opens over http; and a name with a dot opens over https only when
it ends in a real domain ending, so `github.com` opens while `192.16`, `3.14`
and `node.js` search. The endings come from IANA's list, copied into
`DomainEnding.cs` with its version; refresh it from
https://data.iana.org/TLD/tlds-alpha-by-domain.txt when a new ending matters.
`CrestCore.Tests/Palette/NewTabAddressTests.cs` covers the rule, so a merge that
breaks it fails the update script's core tests.

- Upstream files edited:
  `CrestMac/Features/Browser/BrowserRootView/Components/CommandPalette/BrowserRootCommandPaletteLayer.swift`
  (shows the field for New Tab),
  `CrestMac/Features/Browser/BrowserRootView/Models/BrowserRootModel.swift`
  (keeps the sidebar's address field in place while it shows), and the
  generated contract files, which the update script regenerates
- Files added: `CrestCore/src/CrestCore/Application/App/Queries/NewTabAddress.cs`,
  `CrestCore/src/CrestCore/Domain/Palette/Palette.NewTab.cs`,
  `CrestCore/src/CrestCore/Domain/Navigation/DomainEnding.cs`,
  `CrestCore/tests/CrestCore.Tests/Palette/NewTabAddressTests.cs`,
  `CrestMac/Features/Browser/BrowserRootView/Components/CommandPalette/BrowserNewTabBar.swift`,
  `CrestMac/Features/Browser/BrowserRootView/Components/CommandPalette/BrowserNewTabField.swift`,
  `CrestMac/Features/Browser/BrowserRootView/Models/BrowserRootModel+NewTabBar.swift`

### A waterfall app icon

Thundermist's icon is a waterfall seen close up: land and trees along a river
above the lip, a wide curtain of water over the cliffs, and mist rising where
it lands. It shows golden hour in light mode and the afterglow just after
sunset in dark mode; macOS draws its Clear and Tinted styles from the same
layers. `Scripts/thundermist-icon.py` writes `Thundermist/Thundermist.icon`
from the colors and positions at its top, so a change to the icon is a change
there followed by running the script. The install script puts the icon in
place of Crest's in its build copy, under Crest's name, so builds straight
from the repository still show Crest's icon.

- Upstream files edited: none
- Files added: `Scripts/thundermist-icon.py`, `Thundermist/Thundermist.icon`

### No alternate app icons on Mac

Settings no longer offers Crest's nine palette icons, so Thundermist always
shows its own. The Dock tile plug-in, which drew a chosen palette icon while
the app wasn't running, is gone; the Dock tile still shows the count and
progress of downloads. iPhone and iPad keep Crest's palette icons.

- Upstream files edited: `project.yml` (the Mac targets leave out the palette
  icons, their previews and the plug-in), `CrestMac/Configuration/Crest-Info.plist`,
  `Scripts/control-plane/package-chromium-host.py`,
  `CrestMac/App/Shell/BrowserMacDockTile.swift`,
  `CrestMac/Features/AppIcon/BrowserMacAppIconAssets.swift`,
  `CrestMac/Features/AppIcon/BrowserMacDockTileView.swift` (a comment),
  `CrestMac/Features/Settings/BrowserPlatformLookAndFeelResetSection.swift`,
  `CrestMac/Features/Settings/Components/BrowserPlatformCurrentAppIcon.swift`,
  `CrestShared/Features/Settings/BrowserLookAndFeelSettingsPane.swift`,
  `CrestEngines/Chromium/Apple/ChromiumComposition.swift` (not an engine
  input; the engine key is unchanged)
- Files deleted: `CrestDockTilePlugin/CrestDockTilePlugin.swift`,
  `CrestMac/Features/Settings/BrowserPlatformAppIconSettingsSection.swift`

### New Folder from a tab and the File menu

Right-clicking a tab offers New Folder, which makes a folder in Saved Tabs and
moves the tab into it; with several tabs selected it reads New Folder with N
Tabs and moves them all. A selection that holds folders leaves it out, as it
does upstream's Move to Group, since New Folder files only tabs. The folder
goes inside the Saved Tabs folder the tabs
already share, and at the top of Saved Tabs otherwise, so a pinned or open tab
moves into Saved Tabs with it. File → New Folder makes an empty folder in
Saved Tabs, as the Space's ⋯ menu does, and shows the sidebar if it was
hidden. Either way Saved Tabs and the folders around the new one open, and its
name is ready to type. File → New Folder has no keys by default, since every
⌘N chord opens a window; Settings → Shortcuts can give it some. The item in
Add to Current Tabs Folder that makes a Current Tabs folder now reads New
Current Tabs Folder. In a tab's menu New Folder follows upstream's Save Tab
or Unsave Tab, and a merge that changes those lines keeps both. iPhone and
iPad are unchanged.

The command is the last in the core's command list, and its stored name is
`newFolder`. A merge that adds an upstream command conflicts in that list and
in `ShortcutCatalogTests.cs`; keep both commands.

- Upstream files edited:
  `CrestCore/src/CrestCore/Contracts/Shortcuts/ShortcutCommand.cs`,
  `CrestCore/src/CrestCore/Contracts/Shortcuts/ShortcutMenu.cs` (File menu),
  `CrestCore/tests/CrestCore.Tests/Shortcuts/ShortcutCatalogTests.cs`,
  `CrestMac/Features/Commands/Models/BrowserMacCommand.swift`,
  `CrestShared/Features/Sidebar/Components/BrowserTabBatchMenu.swift`,
  `CrestShared/Features/Sidebar/Components/BrowserTabOrganizationMenu/Components/BrowserTabOrganizationMenuContent.swift`,
  and the generated contract files, which the update script regenerates
- Files added: `CrestShared/Application/BrowserStore/BrowserStore+NewSavedFolder.swift`,
  `CrestShared/Features/Sidebar/Components/BrowserTabOrganizationMenu/Components/BrowserNewFolderMenuItem.swift`,
  `CrestMac/Features/Commands/Models/BrowserCommandActions+NewFolder.swift`

### Passwords fill in Sub-Spaces

A Sub-Space shares its group's session, and the group's primary keeps the
passwords. Crest offers those passwords on a Sub-Space's sign-in pages, but its
last check before filling accepted only a password the page's own Space keeps,
so choosing one failed with "The form changed before Crest could fill it." The
check now accepts a password any Space of the page's group keeps, which the core
answers with `CredentialSharing`. A Space outside the group still fills only its
own. Drop this entry and the fork's change if upstream fixes the check.

- Upstream files edited:
  `CrestShared/Application/Credentials/Models/BrowserCredentialPageState.swift`
  (the fill check), and the generated contract files, which the update script
  regenerates
- Files added: `CrestCore/src/CrestCore/Application/Credentials/Queries/CredentialSharing.cs`,
  `CrestCore/tests/CrestCore.Tests/Credentials/CredentialSharingTests.cs`

### Closing a folder closes its tabs

Upstream closes a folder to its header plus the tabs that are loaded and the
one the window shows, and its header's button closes those tabs too. On Mac,
closing a folder by its header, its chevron or Return closes all the way
instead, and so does every open folder that Collapse All Folders closes, from
the View menu, the command palette, the Space's menu or the sidebar's. Every
tab inside it, nested folders included, that is loaded or on screen puts its
page away and keeps its place. A saved tab goes back to its saved address when
Settings says so for saved tabs, and an open tab in a Current Tabs folder is
unloaded, not archived. If the window showed one of them, it goes back to the
latest tab it showed outside the folder, or to none. A page that asks before
leaving is asked first, and if the person stays, the folder stays open. Groups
still close to the tab the window shows, and Collapse All Folders leaves them
as they are. A folder closed another way, such as on another device, still
keeps its loaded tabs on screen as upstream does. iPhone and iPad are
unchanged.

Upstream's header button does the same on a saved folder, since closing it
already puts its tabs away, and archives a Current Tabs folder's tabs without
first closing it, so a page that asks before leaving is asked only once.
Groups keep upstream's button as it is.

The core's `CloseFolder` intent collapses the folder and puts the pages away in
one edit, and `CloseAllFolders` does the same for every open folder upstream's
`CollapseAllFolders` would collapse; both go through
`NativeSessionAuthority.ClosingFolders`, as upstream's `PutAwayTabs` puts away
a saved folder's tabs, using the same several-tab window fallback, page
put-aways and saved-icon restores, and asks each tab's section which close
setting applies, as upstream's `ClosePolicy(basis, placement)` answers it.

Closing a folder writes what it did to the Pages section of the system log,
naming tabs by identity alone: the tabs the folder holds, shows and puts away,
whether the core closed it, what each put-away left loaded, and the tabs a
closed folder keeps on screen whenever they change. They explain a closed
folder that keeps a tab on screen. Read them with
`/usr/bin/log show --last 1d --predicate 'subsystem == "com.pauldavis.crest" AND category == "Pages"' | grep -i folder`
or search `com.pauldavis.crest` in Console.

- Upstream files edited:
  `CrestShared/Features/Sidebar/Models/BrowserFolderKind.swift`
  (`closesLoadedTabsWhenClosed`, true for a folder on Mac),
  `CrestShared/Features/Sidebar/Components/BrowserFolderGroup/BrowserFolderGroup.swift`
  (closing, and the header button),
  `CrestMac/Features/Sidebar/Components/BrowserTabSelectionMonitor.swift` and
  `CrestMac/Features/Sidebar/BrowserSidebar/Components/SpaceSidebarContent/SpaceSidebarBrowsingContent.swift`
  (Return, and Collapse All Folders in the Space's and sidebar's menus),
  `CrestMac/Features/Commands/Models/BrowserCommandActions.swift` (Collapse
  All Folders in the View menu and command palette),
  `CrestShared/Infrastructure/Pages/BrowserPageOwner.swift` and
  `CrestShared/Features/Sidebar/Models/BrowserSidebarInteractionState.swift`
  (the log lines), and the generated
  contract files, which the update script regenerates
- Files added: `CrestCore/src/CrestCore/Application/Session/Intents/Organization/CloseFolder.cs`,
  `CrestCore/src/CrestCore/Application/Session/Intents/Organization/CloseAllFolders.cs`,
  `CrestCore/src/CrestCore/Application/Session/NativeSessionAuthority.ClosingFolders.cs`,
  `CrestCore/tests/CrestCore.Tests/Session/ThundermistFolderClosingTests.cs`,
  `CrestShared/Application/BrowserStore/BrowserStore+ClosingFolders.swift`,
  `CrestShared/Features/Sidebar/Models/BrowserSidebarListContext+ClosingFolders.swift`

### A Space's icon color

Upstream colors a Space's plain icon only in the Crest Studio under Advanced,
which Thundermist leaves out on Mac (see Only Modern and Simple on Mac). So on
Mac the Modern and Simple editors' Icon section has an Icon color row under the
symbol and emoji choices: a swatch that opens the system color picker. Its
reset puts back the color the style gives the icon, the Space's own color in
Modern and the shade of its one color in Simple. The row is hidden while the
icon is an emoji. Choosing a new color set in Modern keeps the icon's color;
choosing a new color in Simple gives the icon that color's shade, as upstream
does. The color is the Space's existing `symbolColor`, so it syncs as before.
iPhone and iPad are unchanged.

- Upstream files edited:
  `CrestShared/Features/Spaces/Components/Forge/Styles/BrowserSpaceIconSection.swift`
  (the row, and the look it resets to),
  `CrestShared/Features/Spaces/Components/Forge/Styles/BrowserSpaceModernEditor.swift`
  and `CrestShared/Features/Spaces/Components/Forge/Styles/BrowserSpaceSimpleEditor.swift`
  (pass their look), `Crest.xcodeproj/project.pbxproj` (regenerated)
- Files added: `CrestShared/Features/Spaces/Components/Forge/Styles/BrowserSpaceIconColorRow.swift`

### Custom color swatches open on a click

A custom color swatch, in a Space's Icon color row, Simple's custom color and
the ends of Modern's custom gradient, lays the system color picker, all but
clear, over the circle it draws. On Mac the drawn circle took the clicks
meant for the picker, so only a thin ring around it opened the picker. The
drawn circle now takes no clicks, and the picker answers only inside the
circle, since its well is wider than the swatch. Drop this entry and the
change if upstream fixes the swatch.

- Upstream files edited:
  `CrestShared/DesignSystem/Components/CrestSelectableCard/CrestCustomColorSwatch.swift`

### thundermist:// addresses for the engine's own pages

Chromium's own pages, which Crest shows at `crest://` addresses in place of
`chrome://`, show as `thundermist://` addresses: `thundermist://settings`,
`thundermist://extensions` and the rest. Typing either spelling opens the
page. The core and the prebuilt engine still hold these pages as `crest://`
addresses, so stored tabs, history and sync keep that spelling; only what
Thundermist shows, takes from typing and copies changes. Chromium's own
settings page, `thundermist://settings/onStartup`, is where "Continue where
you left off" is turned on, Space by Space, which also keeps a Space's
session cookies when Thundermist quits. Thundermist > Chromium Settings…
opens that page in a new tab of the Space in front; the item is hidden while
new pages open on an engine without pages of its own.

The core reads a typed `thundermist://` address as the `crest://` page it
names, in `AddressResolution`, and Copy URL gives `thundermist://` through
`LinkToCopy`. Each address field on Mac shows the spelling through
`BrowserAddressPresentation.fieldText`. The menu item is a
`BrowserMacApplicationAction`, which gained `offeredFor`, the feature the
default engine must support for an action to show.

- Upstream files edited: `CrestCore/src/CrestCore/Domain/Navigation/AddressResolution.cs`,
  `CrestCore/src/CrestCore/Application/Device/Queries/LinkToCopy.cs`,
  `CrestMac/App/Shell/BrowserMacApplicationAction.swift`,
  `CrestMac/App/Shell/BrowserMacMenuBar.swift`,
  `CrestMac/Features/Browser/BrowserRootView/Models/BrowserRootModel.swift`,
  `CrestMac/Features/Browser/Components/BrowserDeveloperToolbar/BrowserDeveloperToolbar.swift`,
  `CrestMac/Features/PageBar/BrowserPageCardBar.swift`,
  `CrestMac/Features/PageBar/Components/BrowserPageCardAddressField.swift`,
  `CrestMac/Features/QuickWindow/BrowserQuickWindowView/Models/BrowserQuickWindowModel.swift`,
  `CrestMac/Features/QuickWindow/BrowserQuickWindowView/Components/BrowserQuickWindowUnlockedContent/Components/BrowserQuickWindowPageObservationModifier.swift`,
  `Crest.xcodeproj/project.pbxproj` (regenerated)
- Files added:
  `CrestShared/Features/Chrome/BrowserAddressContent/Models/BrowserAddressPresentation+EnginePages.swift`,
  `CrestMac/App/Shell/BrowserMacShell+EngineSettings.swift`,
  `CrestCore/tests/CrestCore.Tests/Domain/ThundermistAddressTests.cs`

### Quick Windows keep drawing behind other windows

Chromium stops drawing a page whose window it finds covered: when macOS says
so, and also when one of the app's own windows in front contains the whole
window. A Quick Window usually sits inside the browser window it opened over,
so once that window came forward the Quick Window's page went blank, and
Mission Control showed an empty window. A Quick Window on screen now always
keeps drawing its page; a minimized one, or one hidden with the app, is still
left to Chromium. Browser windows keep Chromium's behavior.

Chromium's switch for this, the `MacOcclusionForceShutoff` feature, can only
be turned on from the engine's command line or its compiled feature list,
neither of which Thundermist can change without a new engine. Instead,
`BrowserQuickWindowCoverExemption` watches each Quick Window for the mark
Chromium's occlusion checker sets, the window's `occluded` value announced
with the `WebContentsOcclusionCheckerMac` key, and clears it. Both names are
Chromium's own and can change with an engine update. If Quick Windows go
blank in Mission Control again after one, check
`content/app_shim_remote_cocoa/web_contents_occlusion_checker_mac.mm`.
Drop this entry and the change if upstream turns the switch on in its
engine.

- Upstream files edited: `CrestMac/App/Shell/BrowserMacWindows.swift`,
  `Crest.xcodeproj/project.pbxproj` (regenerated)
- Files added:
  `CrestMac/Features/QuickWindow/Components/BrowserQuickWindowCoverExemption.swift`

## No longer different

- **Readable password prompts.** The fork made password prompts opaque and
  their cross-origin warning readable. Upstream then drew every flyout on a
  solid surface with a contrast-safe warning color, so the fork took upstream's
  version. Only the fork's release note remains.
- **A gradient Space editor on Mac.** The fork replaced the crest editor with
  16 gradient presets, two color pickers and a plain icon or emoji, and drew
  every stored crest and banner as a plain icon and gradient on Mac. Upstream
  then added Modern and Simple styles whose editors cover the same ground, so
  the fork took upstream's editors and drawing and kept only its gradients
  (see Thundermist gradients).
