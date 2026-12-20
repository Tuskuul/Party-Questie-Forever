# Party Questie Forever

![Party Questie Forever](docs/project-icon.png)

**Objectives and Party Quests, sharing one compact Questie tracker.**

Party Questie Forever is an optional companion to [Party Quests Forever](https://github.com/Tuskuul/Parrty-Quests-Forever) for WoW Forever. It adds Objectives and Party Quests tabs to Questie's tracker area, reducing the space occupied by separate side-by-side panes.

## Requirements

- WoW Forever, interface 16001.
- Party Quests Forever 1.2.0 or later (addon folder: `SimplyPartyQuests`).
- Questie, with its tracker enabled, and Questie's own dependencies.

This companion works alongside both addons. Party Quests Forever continues to manage quest discovery, progress, sharing, refresh and party communication. Questie continues to manage its objectives, maps and navigation.

## Install

Install Party Questie Forever alongside your existing Party Quests Forever and Questie addons. For a manual installation, extract the `PartyQuestieForever` folder into `Interface/AddOns` while the game is closed. Enable all three addons.

The package contains only the companion. Keep your current `SimplyPartyQuests` and Questie folders.

## Settings

Open **Options > AddOns > Party Questie Forever** and choose **Tabbed** (default) or **Side by Side**. In Tabbed mode, click Objectives or Party Quests to switch views. Both tabs remain available while solo. Use the Objectives view to move or resize Questie's tracker.

Under **Party pane size (Tabbed layout)** choose **Follow Questie** (default) or **Manual size**. Follow Questie adjusts dynamically with its tracker. Manual size keeps a saved width and height even when Questie has only a few quests; drag the **bottom-right corner of the Party Quests pane** to resize it. Long party logs scroll inside that size. Position and scale continue to follow Questie, and the Objectives view retains Questie's own sizing.

The party view follows Questie's backdrop, border, opacity and scale. Tab and layout changes requested during combat queue until combat ends. The companion saves its layout separately in `PartyQuestieForeverDB`.

Disable the companion and reload to return to Party Quests Forever's normal Questie dock.

## Compatibility and support

Version 0.2.0-beta2 fixes horizontal drag snap-back in manual Party pane sizing. Automated compatibility checks cover PQF 1.2.0, 1.2.1-beta2 and stable 1.2.2. Automated checks cover tracker ownership, tab visibility, movement, scaling, manual resizing and saved dimensions, short/overflowing logs, screen limits, combat queues and transitions between Questie and Blizzard providers. In-game appearance has been confirmed; please report client-specific errors with your addon versions and reproduction steps.

Report issues in this repository. This is an independent companion and is not an official Questie release.

## Releases

The repository packages as `PartyQuestieForever`. Version tags trigger CurseForge's configured source webhook. Development checks and repository artwork are excluded from the addon package. See [CHANGELOG.txt](CHANGELOG.txt) for release notes.

## License

GPL-3.0-only; see [LICENSE](LICENSE).

