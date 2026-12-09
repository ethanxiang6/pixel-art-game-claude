extends Node
## Global signal bus. Systems talk through here instead of holding references to each other.

@warning_ignore_start("unused_signal")
signal area_exit_requested(to_area: String, spawn: String)
signal area_entered(area_id: String, title: String)
signal player_died
signal stats_changed
signal inventory_changed
signal coins_changed
signal upgrades_changed
signal quest_changed(id: String)
signal flag_changed(flag: String)
signal enemy_killed(kind: String)
signal toast(text: String)
signal focus_changed(target: Node)
signal campfire_used(camp: Node)
signal rest_requested(camp_id: String)
signal shop_requested(shop_id: String)
signal upgrade_requested
signal ui_closed
signal hour_changed(hour: int)
signal quit_to_title
signal gear_changed
signal waystone_used(way_id: String)
signal boss_started(boss: Node)
signal boss_ended
signal cutscene_requested(id: String, delay: float)
signal cutscene_finished(id: String)
signal story_choice(what: String)
signal saved
