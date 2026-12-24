feat(game): give each run its own copies of player and weapon stats (VS-11)

RunState keeps run copies of PlayerTuning and WeaponData, made from the bases
that game.gd hands over before run_started; game.gd then gives the copies to
the player and the weapon. Upgrades (UpgradeData, add_upgrade, has_upgrade)
change only the copies, so the .tres files never change and every run starts
fresh. Contract tests cover both.

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
