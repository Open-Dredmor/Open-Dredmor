extends Node

func _button_paths(start):
	return {
		normal = start + "0.png",
		hover = start + "1.png",
		pressed = start + "2.png"	
	}

var paths = {
	main_menu = {
		backgrounds = [
			{ image = "ui/dredmor_main_big_org.png", subtitle = null },
			{ image = "expansion/ui/dredmor_main_big.png", subtitle = "expansion/ui/rotdg_title_small2.png" },
			{ image = "expansion2/ui/dredmor_main_big.png", subtitle = null },
			{ image = "expansion3/ui/dredmor_main_big.png", subtitle = "expansion3/ui/cotw_title.png" }
		],
		title = "ui/menus/main_titletext.png",
		chrome = "ui/menus/main_menubg.png",		
		button = {
			new_game = _button_paths("user://generated_assets/menu/main_new_game"),
			load_game = _button_paths("user://generated_assets/menu/main_load_game"),
			high_scores = _button_paths("user://generated_assets/menu/main_high_scores"),
			import_saves = _button_paths("user://generated_assets/menu/main_import_saves"),
			settings = _button_paths("user://generated_assets/menu/main_settings"),
			quit = _button_paths("user://generated_assets/menu/main_quit"),
			blank = "user://generated_assets/menu/main_blank0.png",
			cycle_background = _button_paths("ui/menus/main_bg_button"),			
		},
		music = "tunes/finaltitle.ogg",
	},
	load_game_menu = {
		header = "ui/menus/title_loadgame.png",
		info_panel = "ui/menus/panel_loadgameinfo.png",
		painting_frame = "ui/menus/bg_paintingframe.png",
		widgets = "ui/menus/loadgame_widgets.png",
		book_normal = "ui/menus/loadgame_book0.png",
		book_hover = "ui/menus/loadgame_book1.png",
		stone_tile = "ui/menus/bg_stonetile.png",
		delete_button = _button_paths("ui/menus/loadgame_delete")
	},
	difficulty_menu = {
		options_form = "ui/menus/panel_choosedifficulty107.png",
		checkmark_large = "ui/menus/difficulty_x.png",
		checkmark_small = "ui/menus/difficulty_x_small.png",
		choose_header = "ui/menus/title_choosedifficulty.png"
	},
	skills_menu = {
		skills_header = "ui/menus/title_chooseskills.png",
		skill_button_border = "ui/menus/panel_skilliconbox.png",
		selected_skills_background = "ui/menus/selected_skills_panel.png",
		selected_skill_info_background ="ui/menus/skillchoose_skillinfo_bg.png",
		random_selection = _button_paths("ui/menus/skills_random"),
		last_selection = _button_paths("ui/menus/skills_last")
	},
	character_menu = {
		character_header = "ui/menus/title_choosename.png",
		choose_name_background = "ui/menus/panel_choosename.png",
		choose_hero_background = "ui/menus/panel_choosehero.png",
		hero_portrait = "ui/portrait/portrait_100_stare.png",
		heroine_portrait = "ui/portrait/portraitf_100_stare.png"
	},
	intro = {
		primary = "ui/dredmor_intro1.png",
		secondary_hero = "ui/dredmor_intro2.png",
		secondary_heroine = "ui/dredmor_intro2_fem.png"
	},
	game = {
		music = "tunes/spelunk-repeat.ogg"		
	},
	loot = {
		lockpick = 'items/lockpick.png',
		zorkmids = [
			'items/cash0.png',
			'items/cash1.png',
			'items/cash2.png',
			'items/cash3.png',
			'items/cash4.png',
			'items/cash5.png',
		],
	},
	pedestal = "dungeon/pedestal_empty.spr",
	shop_pedestal = "dungeon/store_pedestal.png",
	decals = [
		"dungeon/patch_of_dirt.spr",
		"dungeon/mess_ashes01.png",
		"dungeon/mess_blood01.png",
		"dungeon/mess_blood02.png",
		"dungeon/mess_blood03.png",
		"dungeon/mess_blood04.png",
		"dungeon/mess_blood05.png",
		"dungeon/mess_blood06.png",
		"dungeon/mess_ectoplasm01.png",
		"dungeon/mess_ectoplasm02.png",
		"dungeon/mess_ectoplasm03.png",
		"dungeon/mess_ectoplasm04.png",
		"dungeon/mess_ectoplasm05.png",
		"dungeon/mess_ectoplasm06.png",
		"dungeon/mess_goo01.png",
		"dungeon/mess_goo02.png",
		"dungeon/mess_goo03.png",
		"dungeon/mess_goo04.png",
		"dungeon/mess_goo05.png",
		"dungeon/mess_goo06.png",
		"dungeon/mess_ichor01.png",
		"dungeon/mess_ichor02.png",
		"dungeon/mess_ichor03.png",
		"dungeon/mess_ichor04.png",
		"dungeon/mess_ichor05.png",
		"dungeon/mess_ichor06.png"
	],
	teleporters = [
		{ prefix = "dungeon/portalA/portalA", frames = 8, rate = 120 },
		{ prefix = "dungeon/portalB/portalB", frames = 5, rate = 140 },
		{ prefix = "dungeon/portalC/portalC", frames = 4, rate = 150 },
		{ prefix = "dungeon/portalD/portalD", frames = 8, rate = 120 },
		{ prefix = "dungeon/portalE/portalE", frames = 5, rate = 140 }
	],
	props = {
		destructible = [
			{ sprite = "dungeon/barrelA.png", name = "Barrel" },
			{ sprite = "dungeon/crate.png", name = "Crate" },
			{ sprite = "dungeon/dark_urn.png", name = "Dark Urn" },
			{ sprite = "dungeon/fancy_urn.png", name = "Fancy Urn" },
			{ sprite = "dungeon/techcrate.png", name = "Tech Crate" }
		],
		decorative = [
			"dungeon/basic_pillar.spr",
			"dungeon/table_small.spr",
			"dungeon/table_wood.png",
			"dungeon/rock_1.spr",
			"dungeon/rock_2.spr",
			"dungeon/grey_rocks.spr",
			"dungeon/skull_pile.spr",
			"dungeon/furnaceA.png",
			"dungeon/furnaceB.png",
			"dungeon/dungeon_rubble.png"
		]
	},
	traps = [
		'dungeon/trap_pressure_plate0.png',
		'dungeon/trap_mine.png',
		'dungeon/trap_magic0.png',
		'dungeon/trap_slime0.png',
		'dungeon/trap_wall_gargoyle0.png'
	],
	element = {
		anvil = "dungeon/statue_anvil.spr",
		bbq = "dungeon/bbq_closed.spr",
		bookshelf = "dungeon/bookshelf.spr",
		dredmor_statue = "dungeon/statue_dredmor.png",
		evilchest = "dungeon/crate_of_evil.spr",
		fountain = "dungeon/fountain.spr",
		freezer = "dungeon/minifridge.spr",
		lever = "dungeon/lever1.spr",
		lutefisk_statue = "dungeon/shrine_lutefisk_god.png",
		portal = "dungeon/portal.spr",
		quest_statue = "dungeon/statue_quest.spr",
		uberchest = "dungeon/uberchest.spr",
		wizardcontrols = "dungeon/magic_slipgate_controls_on.png",
		wizardportal = "dungeon/portal/portal",
		wizard_graffiti = "dungeon/wizard_graffitiA/wizard_graffitiA",
		statues = [
			'dungeon/statue_book.spr',
			'dungeon/statue_cake.spr',
			'dungeon/statue_coffee.spr',
			'dungeon/statue_fish.spr',
			'dungeon/statue_fork.spr',
			'dungeon/statue_fruit.spr',
			'dungeon/statue_gears.spr',
			'dungeon/statue_hammer.spr',
			'dungeon/statue_mandrill.spr',
			'dungeon/statue_penguin.spr',
			'dungeon/statue_quest.spr',
		],
		vendor = {
			bolt = [
				'dungeon/dispenser_bolts0000.png',
				'dungeon/dispenser_bolts0001.png'
			],
			craft = [
				'dungeon/dispenser_crafts0000.png',
				'dungeon/dispenser_crafts0001.png'
			],
			drink = [
				'dungeon/dispenser_drink0000.png',
				'dungeon/dispenser_drink0001.png'
			],
			food = [
				'dungeon/dispenser_food0000.png',
				'dungeon/dispenser_food0001.png'
			],
			thrown = [
				'dungeon/dispenser_thrown0000.png',
				'dungeon/dispenser_thrown0001.png'
			],
		}		
	},
	tileset = {
			basic = "tilesets/basic.png",
			liquids = "tilesets/liquids.png"
	},
	player = {
		hero = {
			move = {
				left = "sprites/hero/hero_walk_l.spr",
				right = "sprites/hero/hero_walk_r.spr",
				up = "sprites/hero/hero_walk_u.spr",
				down = "sprites/hero/hero_walk_d.spr"
			},
			idle = {
				left = "sprites/hero/hero_idle_l.spr",
				right = "sprites/hero/hero_idle_r.spr",
				up = "sprites/hero/hero_idle_u.spr",
				down = "sprites/hero/hero_idle_d.spr"
			},
			attack_unarm = {
				left = "sprites/hero/hero_atk_unarm_l.spr",
				right = "sprites/hero/hero_atk_unarm_r.spr",
				up = "sprites/hero/hero_atk_unarm_u.spr",
				down = "sprites/hero/hero_atk_unarm_d.spr"
			},
			attack_sword = {
				left = "sprites/hero/hero_atk_swd_l.spr",
				right = "sprites/hero/hero_atk_swd_r.spr",
				up = "sprites/hero/hero_atk_swd_u.spr",
				down = "sprites/hero/hero_atk_swd_d.spr"
			},
			attack_axe = {
				left = "sprites/hero/hero_atk_axe_l.spr",
				right = "sprites/hero/hero_atk_axe_r.spr",
				up = "sprites/hero/hero_atk_axe_u.spr",
				down = "sprites/hero/hero_atk_axe_d.spr"
			},
			attack_mace = {
				left = "sprites/hero/hero_atk_mace_l.spr",
				right = "sprites/hero/hero_atk_mace_r.spr",
				up = "sprites/hero/hero_atk_mace_u.spr",
				down = "sprites/hero/hero_atk_mace_d.spr"
			},
			attack_staff = {
				left = "sprites/hero/hero_atk_stk_l.spr",
				right = "sprites/hero/hero_atk_stk_r.spr",
				up = "sprites/hero/hero_atk_stk_u.spr",
				down = "sprites/hero/hero_atk_stk_d.spr"
			},
			attack_dagger = {
				left = "sprites/hero/hero_atk_dagger_l.xml",
				right = "sprites/hero/hero_atk_dagger_r.xml",
				up = "sprites/hero/hero_atk_dagger_u.xml",
				down = "sprites/hero/hero_atk_dagger_d.xml"
			},
			attack_polearm = {
				left = "sprites/hero/hero_atk_polearm_l.xml",
				right = "sprites/hero/hero_atk_polearm_r.xml",
				up = "sprites/hero/hero_atk_polearm_u.xml",
				down = "sprites/hero/hero_atk_polearm_d.xml"
			},
			attack_bow = {
				left = "sprites/hero/hero_atk_bow_l.spr",
				right = "sprites/hero/hero_atk_bow_r.spr",
				up = "sprites/hero/hero_atk_bow_u.spr",
				down = "sprites/hero/hero_atk_bow_d.spr"
			},
			attack_thrown = {
				left = "sprites/hero/hero_atk_thr_l.spr",
				right = "sprites/hero/hero_atk_thr_r.spr",
				up = "sprites/hero/hero_atk_thr_u.spr",
				down = "sprites/hero/hero_atk_thr_d.spr"
			},
			cast = {
				left = "sprites/hero/hero_cast_l.spr",
				right = "sprites/hero/hero_cast_r.spr",
				up = "sprites/hero/hero_cast_u.spr",
				down = "sprites/hero/hero_cast_d.spr"
			},
			hit = {
				left = "sprites/hero/hero_hit_l.spr",
				right = "sprites/hero/hero_hit_r.spr",
				up = "sprites/hero/hero_hit_u.spr",
				down = "sprites/hero/hero_hit_d.spr"
			},
			eat = {
				left = "sprites/hero/hero_eat_l.spr",
				right = "sprites/hero/hero_eat_r.spr"
			},
			drink = {
				left = "sprites/hero/hero_drink_l.spr",
				right = "sprites/hero/hero_drink_r.spr"
			},
			levelup = {
				left = "sprites/hero/hero_levelup_l.spr",
				right = "sprites/hero/hero_levelup_r.spr"
			},
			die = {
				down = "sprites/hero/hero_die.spr"
			}
		},
		heroine = {
			move = {
				left = "sprites/fhero/hero_run_l.xml",
				right = "sprites/fhero/hero_run_r.xml",
				up = "sprites/fhero/hero_run_u.xml",
				down = "sprites/fhero/hero_run_d.xml"
			},
			idle = {
				left = "sprites/fhero/hero_idle_l.xml",
				right = "sprites/fhero/hero_idle_r.xml",
				up = "sprites/fhero/hero_idle_u.xml",
				down = "sprites/fhero/hero_idle_d.xml"
			},
			attack_unarm = {
				left = "sprites/fhero/hero_atk_unarm_l.xml",
				right = "sprites/fhero/hero_atk_unarm_r.xml",
				up = "sprites/fhero/hero_atk_unarm_u.xml",
				down = "sprites/fhero/hero_atk_unarm_d.xml"
			},
			attack_sword = {
				left = "sprites/fhero/hero_atk_swd_l.xml",
				right = "sprites/fhero/hero_atk_swd_r.xml",
				up = "sprites/fhero/hero_atk_swd_u.xml",
				down = "sprites/fhero/hero_atk_swd_d.xml"
			},
			attack_axe = {
				left = "sprites/fhero/hero_atk_axe_l.xml",
				right = "sprites/fhero/hero_atk_axe_r.xml",
				up = "sprites/fhero/hero_atk_axe_u.xml",
				down = "sprites/fhero/hero_atk_axe_d.xml"
			},
			attack_mace = {
				left = "sprites/fhero/hero_atk_mace_l.xml",
				right = "sprites/fhero/hero_atk_mace_r.xml",
				up = "sprites/fhero/hero_atk_mace_u.xml",
				down = "sprites/fhero/hero_atk_mace_d.xml"
			},
			attack_staff = {
				left = "sprites/fhero/hero_atk_stk_l.xml",
				right = "sprites/fhero/hero_atk_stk_r.xml",
				up = "sprites/fhero/hero_atk_stk_u.xml",
				down = "sprites/fhero/hero_atk_stk_d.xml"
			},
			attack_dagger = {
				left = "sprites/fhero/hero_atk_dagger_l.xml",
				right = "sprites/fhero/hero_atk_dagger_r.xml",
				up = "sprites/fhero/hero_atk_dagger_u.xml",
				down = "sprites/fhero/hero_atk_dagger_d.xml"
			},
			attack_polearm = {
				left = "sprites/fhero/hero_atk_polearm_l.xml",
				right = "sprites/fhero/hero_atk_polearm_r.xml",
				up = "sprites/fhero/hero_atk_polearm_u.xml",
				down = "sprites/fhero/hero_atk_polearm_d.xml"
			},
			attack_bow = {
				left = "sprites/fhero/hero_atk_bow_l.xml",
				right = "sprites/fhero/hero_atk_bow_r.xml",
				up = "sprites/fhero/hero_atk_bow_u.xml",
				down = "sprites/fhero/hero_atk_bow_d.xml"
			},
			attack_thrown = {
				left = "sprites/fhero/hero_atk_thr_l.xml",
				right = "sprites/fhero/hero_atk_thr_r.xml",
				up = "sprites/fhero/hero_atk_thr_u.xml",
				down = "sprites/fhero/hero_atk_thr_d.xml"
			},
			cast = {
				left = "sprites/fhero/hero_cast_l.xml",
				right = "sprites/fhero/hero_cast_r.xml",
				up = "sprites/fhero/hero_cast_u.xml",
				down = "sprites/fhero/hero_cast_d.xml"
			},
			hit = {
				left = "sprites/fhero/hero_hit_l.xml",
				right = "sprites/fhero/hero_hit_r.xml",
				up = "sprites/fhero/hero_hit_u.xml",
				down = "sprites/fhero/hero_hit_d.xml"
			},
			eat = {
				left = "sprites/fhero/hero_eat_l.xml",
				right = "sprites/fhero/hero_eat_r.xml"
			},
			drink = {
				left = "sprites/fhero/hero_drink_l.xml",
				right = "sprites/fhero/hero_drink_r.xml"
			},
			levelup = {
				down = "sprites/fhero/hero_levelup.xml"
			},
			die = {
				down = "sprites/fhero/hero_die.xml"
			}
		}
	},
	input = {
		cursor = "ui/cursor.spr",
		tile_target = "ui/tile_overlay2.png",		
		tile_selected = "ui/goto_b.spr"		
	},
	shared = {
		button = {
			back = _button_paths("ui/skillselect_back"),
			done = _button_paths("ui/skillselect_done"),		
		},
		header_background = "ui/menus/topbar_horz_tile_bg.png",
		font = {
			default = "fonts/Austin.ttf"
		},
		dialog = {
			alert = "ui/dialog_alert.png",
			alert_bigger = "ui/dialog_alert_bigger.png",
			lutefisk_bg = "ui/gameplay/lutefisk_god_bg.png",
			krong_pleased = "ui/gameplay/krong_pleased.png",
			krong_displeased = "ui/gameplay/krong_displeased.png",
			close = _button_paths("ui/gameplay/xclose_copper"),
			ok = _button_paths("ui/dialog_but_ok"),
			buy = _button_paths("ui/dialog_but_buy"),
			dont_buy = _button_paths("ui/dialog_but_dontbuy"),
			sell = _button_paths("ui/dialog_but_sell"),
			dont_sell = _button_paths("ui/dialog_but_dontsell"),
			blank = _button_paths("ui/generated/dialog_but_blank"),
			awesome = _button_paths("ui/dialog_but_awesome"),
			shucks = _button_paths("ui/dialog_but_shucks")
		}
	}
}
