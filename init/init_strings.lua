local lang = GetModConfigData("language") or "zh"
TUNING.TY_LANG = lang

if lang == "en" then
	STRINGS.NAMES.TY_PADDY_WATER = "Paddy Water"
	STRINGS.NAMES.TY_RICE_SEEDS_1 = "Rice Seeds"
	STRINGS.NAMES.TY_RICE_SEEDS_2 = "Rice Seeds II"
	STRINGS.NAMES.TY_RICE_SEEDS_3 = "Rice Seeds III"
	STRINGS.NAMES.TY_RICE_SEEDS_4 = "Rice Seeds IV"
	STRINGS.NAMES.TY_RICE_SEEDS_5 = "Rice Seeds V"
	STRINGS.NAMES.TY_RICE_1 = "Rice"
	STRINGS.NAMES.TY_RICE_2 = "Rice II"
	STRINGS.NAMES.TY_RICE_3 = "Rice III"
	STRINGS.NAMES.TY_RICE_4 = "Rice IV"
	STRINGS.NAMES.TY_RICE_5 = "Rice V"
	STRINGS.NAMES.TY_RICE_PANICLE = "Rice Panicle"
	STRINGS.NAMES.TY_FISH_SEED = "Fish Fry"
	STRINGS.NAMES.TY_SHRIMP_SEED = "Shrimp Fry"
	STRINGS.NAMES.TY_GRASS_CARP = "Grass Carp"
	STRINGS.NAMES.TY_GRASS_CARP_COOKED = "Cooked Grass Carp"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_GRASS_CARP = "A plump carp from the paddy."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_GRASS_CARP_COOKED = "Grilled carp from the paddy."
	STRINGS.TY_ANNOUNCE_AQUA_HAS_FISH = "This paddy already has fish fry."
	STRINGS.TY_ANNOUNCE_AQUA_HAS_SHRIMP = "This paddy already has shrimp fry."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FISH_SEED = "Release into a wet paddy. They'll multiply over time."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_SHRIMP_SEED = "Release into a wet paddy. They'll multiply over time."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_SEEDS_1 = "Rice seeds. Plant on wet paddies."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_SEEDS_2 = "Second-stage rice seeds. Plant on wet paddies."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_SEEDS_3 = "Third-stage rice seeds. Plant on wet paddies."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_SEEDS_4 = "Fourth-stage rice seeds. Plant on wet paddies."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_SEEDS_5 = "Fifth-stage rice seeds. Plant on wet paddies."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_1 = "Young rice of the first lineage."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_2 = "Young rice of the second lineage."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_3 = "Young rice of the third lineage."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_4 = "Young rice of the fourth lineage."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_5 = "Hardy rice that regrows after harvest."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_PANICLE = "A placeholder rice panicle."
	STRINGS.NAMES.TY_FISHERMAN = "Fisherman"
	STRINGS.NAMES.TY_FISHERMAN_HOUSE = "Fisherman's House"
	STRINGS.NAMES.TY_HOUSE = "Residence"
	STRINGS.NAMES.TY_HOUSE_KIT = "Residence Kit"
	STRINGS.NAMES.TY_QUEST_FARMER = "Farmer"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FISHERMAN = "He knows every ripple in these paddies."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_QUEST_FARMER = "A farmer waiting near Shuntian. He needs help with the paddies."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_HOUSE_KIT = "Packs up a residence. Place it to rebuild with its people."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FISHERMAN_HOUSE = {
		GENERIC = "A quiet house by the water.",
		BURNT = "The fisherman's home is gone.",
		FULL = "He's home for the night.",
		LIGHTSOUT = "Someone's in there, keeping quiet.",
	}
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_HOUSE = {
		GENERIC = "A modest home for villagers.",
		FULL = "Someone's home.",
		LIGHTSOUT = "Occupied, but quiet.",
	}
	STRINGS.RECIPE_DESC.TY_HOUSE = "A village house with room to grow."

	STRINGS.TY_FISHERMAN_TALK_LOOKATWILSON = {
		"The catch looks fair today.",
		"Paddy water raises the fattest fish.",
		"Don't stir the mud too much.",
		"A still pond keeps secrets.",
		"Come back at dusk and I'll be gone.",
	}
	STRINGS.TY_FISHERMAN_TALK_GO_HOME = {
		"Light's failing. Time to head in.",
		"The fish can wait till morning.",
		"Home before the dark takes the path.",
	}
	STRINGS.NAMES.TY_FISHERMAN_SHOP = "Fish Stall"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FISHERMAN_SHOP = {
		GENERIC = "A little stall for today's catch.",
		UNLICENSED = "Needs a license before it can sell.",
		CLOSED = "Closed for the night.",
		OPEN = "Fresh from the paddies.",
		SOLDOUT = "Everything's gone for today.",
	}
	STRINGS.ACTIONS.TY_OPEN_FISH_SHOP = "Browse"
	STRINGS.ACTIONS.TY_LICENSE_FISH_SHOP = "Hang Sign"
	STRINGS.ACTIONS.TY_OPEN_NPC_HOUSE = "View House"
	STRINGS.ACTIONS.TY_OPEN_WORKPLACE = "Manage Workers"
	STRINGS.TY_FISHERMAN_SHOP_BUSY = "Someone's already buying."
	STRINGS.TY_FISHERMAN_SHOP_LICENSE_ALREADY = "This stall is already licensed."
	STRINGS.TY_FISHERMAN_SHOP_LICENSE_NOITEM = "Need a transistor to hang the sign."
	STRINGS.TY_FISHERMAN_SHOP_TITLE = "Fish Stall"
	STRINGS.TY_FISHERMAN_SHOP_BUY = "Buy"
	STRINGS.TY_FISHERMAN_SHOP_STOCK = "Stock: %d"
	STRINGS.TY_FISHERMAN_SHOP_PRICE = "%d"
	STRINGS.TY_FISHERMAN_HOUSE_EXISTS = "There is already a fisherman's house."
	STRINGS.UI.CRAFTING.TY_FISHERMAN_HOUSE_EXISTS = "There is already a fisherman's house."
	STRINGS.NAMES.TY_FARMWIFE = "Farmwife"
	STRINGS.NAMES.TY_FARMHOUSE = "Farmhouse"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FARMWIFE = "She keeps the paddies in order."
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FARMHOUSE = {
		GENERIC = "A modest house among the fields.",
		BURNT = "The farmhouse is gone.",
		FULL = "She's home for the night.",
		LIGHTSOUT = "Someone's in there, keeping quiet.",
	}
	STRINGS.TY_FARMWIFE_TALK_LOOKATWILSON = {
		"The rice needs watching today.",
		"Don't trample the seedlings.",
		"A wet paddy grows the best grain.",
		"There's always more work in the fields.",
		"Come back at dusk and I'll be gone.",
	}
	STRINGS.TY_FARMWIFE_TALK_GO_HOME = {
		"Light's failing. Time to head in.",
		"The fields can wait till morning.",
		"Home before the dark takes the path.",
	}
	STRINGS.NAMES.TY_TUGOU = "Yellow Dog"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_TUGOU = "A big farm dog. It keeps monsters away."
	STRINGS.NAMES.TY_PETHOUSE = "Doghouse"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_PETHOUSE = "A little house for a dog."
	STRINGS.NAMES.TY_RESIDENCE_SHUNTIAN = "Shuntian Prefecture"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RESIDENCE_SHUNTIAN = "The heart of the settlement. Nothing rises above its rank."
	STRINGS.TY_RESIDENCE_SHUNTIAN_EXISTS = "There can only be one Shuntian Prefecture."
	STRINGS.UI.CRAFTING.TY_RESIDENCE_SHUNTIAN_EXISTS = "There can only be one Shuntian Prefecture."
	STRINGS.NAMES.TY_COIN = "Coin"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_COIN = "A shiny coin. Good for trading."
	STRINGS.RECIPE_DESC.TY_MINE = "A staffed quarry that yields stone."
	STRINGS.RECIPE_DESC.TY_FORESTFARM = "A staffed grove that yields wood."
	STRINGS.NAMES.TY_MINE = "Quarry"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_MINE = {
		GENERIC = "A stone quarry.",
		IDLE = "Needs workers before it produces.",
		WORKING = "People are mining here.",
		READY = "There's stone ready to gather.",
		DEPLETED = "Nothing worth picking at right now.",
	}
	STRINGS.NAMES.TY_FORESTFARM = "Forest Farm"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FORESTFARM = {
		GENERIC = "A managed grove of trees.",
		IDLE = "Needs workers before it produces.",
		WORKING = "People are working the grove.",
		READY = "There's wood ready to gather.",
		DEPLETED = "The trees need time to grow back.",
	}
	STRINGS.NAMES.TY_PEACHTREE = "Peach Tree"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_PEACHTREE = {
		GENERIC = "A peach tree.",
		CHOPPED = "Just a stump now.",
		BURNING = "It's on fire!",
	}
	STRINGS.NAMES.TY_FROGSTATUE = "Frog Statue"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FROGSTATUE = "This stone frog looks like it's having a lovely nap."
	STRINGS.RECIPE_DESC.TY_FROGSTATUE = "A garden frog statue. Choose a sleeping or grumpy look."
	STRINGS.NAMES.TY_FROGSTATUE_ANGRY = "Grumpy Frog Statue"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FROGSTATUE_ANGRY = "It looks like it's guarding the garden very seriously."
	STRINGS.RECIPE_DESC.TY_FROGSTATUE_ANGRY = "A stern frog statue for your garden."
	STRINGS.NAMES.TY_DECOR_LOTUS = "Lotus Basin"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_DECOR_LOTUS = "Lotus flowers are blooming in the still water."
	STRINGS.RECIPE_DESC.TY_DECOR_LOTUS = "A ceramic basin filled with lotus flowers."
	STRINGS.NAMES.TY_POOL_LOTUS = "Lotus Pond"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_POOL_LOTUS = "A lovely little pond. The lotus leaves are floating gently."
	STRINGS.RECIPE_DESC.TY_POOL_LOTUS = "A stone-edged pond filled with lotus flowers."
	STRINGS.NAMES.TY_FLOWER = "White Lily Cluster"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FLOWER = "These white lilies smell wonderful."
	STRINGS.RECIPE_DESC.TY_FLOWER = "A decorative cluster of white lilies."
	STRINGS.NAMES.TY_HILL = "Garden Rockery"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_HILL = "What an interestingly shaped rock."
	STRINGS.RECIPE_DESC.TY_HILL = "A tall ornamental rockery for your garden."
	STRINGS.NAMES.TY_FLOWER_TEA = "Camellia"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FLOWER_TEA = "A camellia in full bloom."
	STRINGS.NAMES.TY_FLOWER_WHITE = "White Blossom"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FLOWER_WHITE = "A cluster of white flowers."
	STRINGS.NAMES.TY_HILL_TREE = "Wisteria Rock"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_HILL_TREE = "Wisteria climbs over this garden stone."
	STRINGS.RECIPE_DESC.TY_HILL_TREE = "An ornamental stone draped with wisteria."
	STRINGS.NAMES.TY_LAMPPOST = "Lamp Post"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_LAMPPOST = "It lights up at dusk and goes dark by day."
	STRINGS.RECIPE_DESC.TY_LAMPPOST = "A garden lamp that glows from dusk until dawn."
	STRINGS.NAMES.TY_LAKE = "Emerald Garden Lake"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_LAKE = "A clear, peaceful lake in the middle of the garden."
	STRINGS.NAMES.TY_WATERVIEW = "Emerald Garden Waterside"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_WATERVIEW = {
		GENERIC = "Clear water and lush greenery. A peaceful place.",
		BIRD = "A kingfisher is resting on the branch.",
		SLEEPING = "The kingfisher is sleeping soundly.",
	}
	STRINGS.NAMES.TY_WILLOW = "Willow"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_WILLOW = {
		GENERIC = "A willow tree.",
		CHOPPED = "Just a stump now.",
		BURNING = "It's on fire!",
	}
	STRINGS.NAMES.TY_PINE = "Pine"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_PINE = {
		GENERIC = "A pine tree.",
		CHOPPED = "Just a stump now.",
		BURNING = "It's on fire!",
	}
	STRINGS.NAMES.TY_PLOUGH = "Plough"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_PLOUGH = "Equip it and walk to till dry paddies."
	STRINGS.ACTIONS.TY_STOP_PLOUGH = "Put Away"
	STRINGS.NAMES.TY_TURF = "Stone Brick"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_TURF = "Flat stone bricks for decorating the ground."
	STRINGS.NAMES.TY_TURF_GROUND = "Stone Brick"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_TURF_GROUND = "Stone bricks laid flush with the ground."
	STRINGS.NAMES.TURF_TY_TILES = "Tile Floor"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TURF_TY_TILES = "Neat paving tiles for courtyards and paths."
	STRINGS.NAMES.TURF_TY_ROCKY = "Rocky Turf"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TURF_TY_ROCKY = "A rough rocky patch of ground."
	STRINGS.NAMES.TURF_TY_GARDEN = "Garden Turf"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TURF_TY_GARDEN = "Soft garden soil for landscaping."
	STRINGS.TY_PROSPERITY_TITLE = "Prosperity"
	STRINGS.TY_PROSPERITY_NEXT = "Next unlock: %d"
	STRINGS.TY_PROSPERITY_MAXED = "All unlocked"
	STRINGS.TY_INTRO_TAB_MAINQUEST = "Main Quest"
	STRINGS.TY_INTRO_TAB_CONSTRUCTIONS = "Construction"
	STRINGS.TY_INTRO_TAB_ITEMS = "Goods"
	STRINGS.TY_INTRO_TAB_RESIDENTS = "Residents"
	STRINGS.TY_INTRO_SUB_SHENGYE = "Livelihood"
	STRINGS.TY_INTRO_SUB_SHIJI = "Market"
	STRINGS.TY_INTRO_SUB_ANJU = "Dwelling"
	STRINGS.TY_INTRO_SUB_DIANJING = "Scenery"
	STRINGS.TY_INTRO_PLACEHOLDER = "Coming soon."
	STRINGS.TY_INTRO_ANIM_PLACEHOLDER = "[Animation placeholder]"
	STRINGS.TY_MAINQUEST_TITLE = "Main Quest"
	STRINGS.TY_MAINQUEST_DESC = "Finish town tasks in any order. Prosperity unlocks rewards that Shuntian spits out."
	STRINGS.TY_MAINQUEST_OBJ_CLAIM = "Quest: Claim a reward at Shuntian"
	STRINGS.TY_MAINQUEST_OBJ_PROGRESS = "Main %d/%d"
	STRINGS.TY_MAINQUEST_OBJ_DONE = ""
	STRINGS.TY_MAINQUEST_SEED_GIFT = "Take these rice seeds."
	STRINGS.TY_MAINQUEST_ASK_TILL = "Please till a paddy nearby and plant the rice."
	STRINGS.TY_MAINQUEST_CHAT_TILL = "Take the plough and the watering can. Till a paddy, water it, then plant rice."
	STRINGS.TY_MAINQUEST_CHAT_PLANT = "If the paddy is dry, water it first, then plant the rice seeds."
	STRINGS.TY_MAINQUEST_CHAT_CLAIM = "When prosperity is high enough, claim the reward from the main quest page."
	STRINGS.TY_MAINQUEST_CHAT_CLAIMED = "The prefecture has left the reward outside."
	STRINGS.TY_MQ_CLAIM = "Claim"
	STRINGS.TY_MQ_CLAIMED = "Claimed"
	STRINGS.TY_MQ_DONE = "Done"
	STRINGS.TY_MQ_PROGRESS = "Prosperity %d / %d"
	STRINGS.TY_MQ_PROGRESS_MAX = "Prosperity %d"
	STRINGS.TY_MQ_SCROLL_HINT = "Scroll to see more tasks"
	STRINGS.TY_MQ_TILL = "Till a paddy"
	STRINGS.TY_MQ_PLANT = "Plant rice"
	STRINGS.TY_MQ_PLACE_HOUSE = "Place a residence"
	STRINGS.TY_MQ_BUILD_FOREST = "Build a forest farm"
	STRINGS.TY_MQ_BUILD_MINE = "Build a quarry"
	STRINGS.TY_MQ_LICENSE_SHOP = "License a fish stall"
	STRINGS.TY_MQ_ASSIGN = "Assign a resident to work"
	STRINGS.TY_MQ_HARVEST_FOREST = "Harvest the forest farm"
	STRINGS.TY_MQ_HARVEST_MINE = "Harvest the quarry"
	STRINGS.TY_MQ_HARVEST_RICE = "Harvest rice"
	STRINGS.TY_MQ_STOCK_FISH = "Stock a paddy with fish"
	STRINGS.TY_MQ_HOUSE = "House residents"
	STRINGS.TY_MQ_HOUSE_1 = "House 1 resident"
	STRINGS.TY_MQ_HOUSE_3 = "House 3 residents"
	STRINGS.TY_MQ_HOUSE_5 = "House 5 residents"
	STRINGS.TY_MQ_PROSPERITY = "Reach prosperity"
	STRINGS.TY_MQ_PROSPERITY_1 = "Reach prosperity tier 1"
	STRINGS.TY_MQ_PROSPERITY_2 = "Reach prosperity tier 2"
	STRINGS.TY_MQ_PROSPERITY_3 = "Reach prosperity tier 3"
	STRINGS.TY_MQ_PROSPERITY_4 = "Reach prosperity tier 4"
	STRINGS.TY_MQ_PROSPERITY_5 = "Reach prosperity tier 5"
	STRINGS.TY_WORKPLACE_TITLE = "Workforce"
	STRINGS.TY_WORKPLACE_ASSIGNED = "Assigned"
	STRINGS.TY_WORKPLACE_IDLE = "Idle Residents"
	STRINGS.TY_WORKPLACE_EMPTY = "empty"
	STRINGS.TY_WORKPLACE_ASSIGN = "Assign"
	STRINGS.TY_WORKPLACE_UNASSIGN = "Remove"
	STRINGS.TY_WORKPLACE_NO_IDLE = "No idle residents"
	STRINGS.TY_WORKPLACE_HINT = "Assign housed residents. They work only during their active hours."
	STRINGS.TY_WORKPLACE_STATUS_IDLE = "Idle — assign at least one worker"
	STRINGS.TY_WORKPLACE_STATUS_WORKING = "Staffed %d | On duty %d | Progress %d%%"
	STRINGS.TY_WORKPLACE_STATUS_READY = "Ready to harvest"
	STRINGS.TY_WORKPLACE_FAIL_FULL = "No free work slots."
	STRINGS.TY_WORKPLACE_FAIL_BUSY = "Already working elsewhere."
	STRINGS.TY_WORKPLACE_FAIL_NO_HOUSE = "Only housed residents can be assigned."
	STRINGS.TY_WORKPLACE_FAIL_ALREADY = "Already assigned here."
else
	STRINGS.NAMES.TY_PADDY_WATER = "水田水面"
	STRINGS.NAMES.TY_RICE_SEEDS_1 = "水稻种子"
	STRINGS.NAMES.TY_RICE_SEEDS_2 = "二期水稻种子"
	STRINGS.NAMES.TY_RICE_SEEDS_3 = "三期水稻种子"
	STRINGS.NAMES.TY_RICE_SEEDS_4 = "四期水稻种子"
	STRINGS.NAMES.TY_RICE_SEEDS_5 = "五期水稻种子"
	STRINGS.NAMES.TY_RICE_1 = "水稻"
	STRINGS.NAMES.TY_RICE_2 = "二期水稻"
	STRINGS.NAMES.TY_RICE_3 = "三期水稻"
	STRINGS.NAMES.TY_RICE_4 = "四期水稻"
	STRINGS.NAMES.TY_RICE_5 = "五期水稻"
	STRINGS.NAMES.TY_RICE_PANICLE = "稻穗"
	STRINGS.NAMES.TY_FISH_SEED = "鱼苗"
	STRINGS.NAMES.TY_SHRIMP_SEED = "虾苗"
	STRINGS.NAMES.TY_GRASS_CARP = "草鱼"
	STRINGS.NAMES.TY_GRASS_CARP_COOKED = "熟草鱼"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_GRASS_CARP = "水田里养出来的肥草鱼。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_GRASS_CARP_COOKED = "烤好的草鱼，香气扑鼻。"
	STRINGS.TY_ANNOUNCE_AQUA_HAS_FISH = "这块水田已经有鱼苗了。"
	STRINGS.TY_ANNOUNCE_AQUA_HAS_SHRIMP = "这块水田已经有虾苗了。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FISH_SEED = "放入湿田后会慢慢繁殖，干涸时会蹦出来。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_SHRIMP_SEED = "放入湿田后会慢慢繁殖，干涸时会蹦出来。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_SEEDS_1 = "水稻种子，可种在湿田上。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_SEEDS_2 = "二期水稻种子，可种在湿田上。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_SEEDS_3 = "三期水稻种子，可种在湿田上。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_SEEDS_4 = "四期水稻种子，可种在湿田上。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_SEEDS_5 = "五期水稻种子，可种在湿田上。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_1 = "一期水稻。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_2 = "二期水稻。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_3 = "三期水稻。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_4 = "四期水稻。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_5 = "五期水稻，收获后会重新生长。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RICE_PANICLE = "稻穗（占位）。"
	STRINGS.NAMES.TY_FISHERMAN = "渔夫"
	STRINGS.NAMES.TY_FISHERMAN_HOUSE = "渔夫的家"
	STRINGS.NAMES.TY_HOUSE = "民宅"
	STRINGS.NAMES.TY_HOUSE_KIT = "宅子套件"
	STRINGS.NAMES.TY_QUEST_FARMER = "农夫"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_HOUSE_KIT = "收纳民宅的套件。放置后恢复宅子与住户。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_QUEST_FARMER = "守在顺天府旁的农夫，正愁着水田的事。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FISHERMAN = "他熟悉这片水田的每一道涟漪。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FISHERMAN_HOUSE = {
		GENERIC = "水边一间安静的小屋。",
		BURNT = "渔夫的家没了。",
		FULL = "他已经回家歇着了。",
		LIGHTSOUT = "屋里有人，只是灯没亮。",
	}
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_HOUSE = {
		GENERIC = "村民可以入住的普通房子。",
		FULL = "有人在家。",
		LIGHTSOUT = "屋里有人，灯没亮。",
	}
	STRINGS.RECIPE_DESC.TY_HOUSE = "可升级的村民住宅。"

	STRINGS.TY_FISHERMAN_TALK_LOOKATWILSON = {
		"今天渔获还算过得去。",
		"稻田边的水最肥。",
		"别把泥搅得太浑。",
		"静水才养得住鱼。",
		"天黑我就回家了，你白天再来。",
	}
	STRINGS.TY_FISHERMAN_TALK_GO_HOME = {
		"天色不早了，该回家了。",
		"鱼明天再钓。",
		"趁还能看清路，赶紧回去。",
	}
	STRINGS.NAMES.TY_FISHERMAN_SHOP = "渔夫小摊"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FISHERMAN_SHOP = {
		GENERIC = "卖当日渔获的小铺面。",
		UNLICENSED = "还没挂牌，不能卖货。",
		CLOSED = "夜里打烊了。",
		OPEN = "水田里刚捞上来的鲜货。",
		SOLDOUT = "今天的货卖光了。",
	}
	STRINGS.ACTIONS.TY_OPEN_FISH_SHOP = "选购"
	STRINGS.ACTIONS.TY_LICENSE_FISH_SHOP = "挂牌"
	STRINGS.ACTIONS.TY_OPEN_NPC_HOUSE = "查看房屋"
	STRINGS.ACTIONS.TY_OPEN_WORKPLACE = "安排用工"
	STRINGS.TY_FISHERMAN_SHOP_BUSY = "有人在买。"
	STRINGS.TY_FISHERMAN_SHOP_LICENSE_ALREADY = "这座摊已经挂过牌了。"
	STRINGS.TY_FISHERMAN_SHOP_LICENSE_NOITEM = "需要一个电子元件才能挂牌。"
	STRINGS.TY_FISHERMAN_SHOP_TITLE = "渔夫小摊"
	STRINGS.TY_FISHERMAN_SHOP_BUY = "购买"
	STRINGS.TY_FISHERMAN_SHOP_STOCK = "库存：%d"
	STRINGS.TY_FISHERMAN_SHOP_PRICE = "%d"
	STRINGS.TY_FISHERMAN_HOUSE_EXISTS = "已经有一座渔夫小屋了。"
	STRINGS.UI.CRAFTING.TY_FISHERMAN_HOUSE_EXISTS = "已经有一座渔夫小屋了。"
	STRINGS.NAMES.TY_FARMWIFE = "农妇"
	STRINGS.NAMES.TY_FARMHOUSE = "农家"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FARMWIFE = "她把这片田地照料得井井有条。"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FARMHOUSE = {
		GENERIC = "田边一间朴素的屋子。",
		BURNT = "农家没了。",
		FULL = "她已经回家歇着了。",
		LIGHTSOUT = "屋里有人，只是灯没亮。",
	}
	STRINGS.TY_FARMWIFE_TALK_LOOKATWILSON = {
		"今天得盯着稻子。",
		"别踩着秧苗。",
		"湿田才长得出好粮。",
		"田里的活永远做不完。",
		"天黑我就回家了，你白天再来。",
	}
	STRINGS.TY_FARMWIFE_TALK_GO_HOME = {
		"天色不早了，该回家了。",
		"田明天再种。",
		"趁还能看清路，赶紧回去。",
	}
	STRINGS.NAMES.TY_TUGOU = "大黄狗"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_TUGOU = "田边看家的大黄狗，专咬不友好的怪物。"
	STRINGS.NAMES.TY_PETHOUSE = "狗屋"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_PETHOUSE = "给狗住的小房子。"
	STRINGS.NAMES.TY_RESIDENCE_SHUNTIAN = "顺天府"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_RESIDENCE_SHUNTIAN = "小镇的中枢。百业等级皆受其制。"
	STRINGS.TY_RESIDENCE_SHUNTIAN_EXISTS = "已经有一座顺天府了。"
	STRINGS.UI.CRAFTING.TY_RESIDENCE_SHUNTIAN_EXISTS = "已经有一座顺天府了。"
	STRINGS.NAMES.TY_COIN = "金币"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_COIN = "亮闪闪的金币，可以用来交易。"
	STRINGS.RECIPE_DESC.TY_MINE = "派人开采后可以收集石料。"
	STRINGS.RECIPE_DESC.TY_FORESTFARM = "派人打理后可以收集木头。"
	STRINGS.NAMES.TY_MINE = "矿场"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_MINE = {
		GENERIC = "一座矿场。",
		IDLE = "还没派人，不会出货。",
		WORKING = "有人在里面干活。",
		READY = "可以采集了。",
		DEPLETED = "现在没什么可采的。",
	}
	STRINGS.NAMES.TY_FORESTFARM = "林场"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FORESTFARM = {
		GENERIC = "一片打理好的林场。",
		IDLE = "还没派人，不会出货。",
		WORKING = "有人在林场里忙碌。",
		READY = "可以采集了。",
		DEPLETED = "树木还在生长。",
	}
	STRINGS.TY_WORKPLACE_TITLE = "用工安排"
	STRINGS.TY_WORKPLACE_ASSIGNED = "在职工人"
	STRINGS.TY_WORKPLACE_IDLE = "空闲人口"
	STRINGS.TY_WORKPLACE_EMPTY = "空"
	STRINGS.TY_WORKPLACE_ASSIGN = "派工"
	STRINGS.TY_WORKPLACE_UNASSIGN = "撤下"
	STRINGS.TY_WORKPLACE_NO_IDLE = "没有空闲户籍人口"
	STRINGS.TY_WORKPLACE_HINT = "只能派已入住的人。编制保留到你改派；仅在习性出门时段出勤生产。"
	STRINGS.TY_WORKPLACE_STATUS_IDLE = "空闲 — 至少派一人才会生产"
	STRINGS.TY_WORKPLACE_STATUS_WORKING = "编制 %d｜出勤 %d｜进度 %d%%"
	STRINGS.TY_WORKPLACE_STATUS_READY = "可以收获"
	STRINGS.TY_WORKPLACE_FAIL_FULL = "没有空余工位了。"
	STRINGS.TY_WORKPLACE_FAIL_BUSY = "已经在别处干活了。"
	STRINGS.TY_WORKPLACE_FAIL_NO_HOUSE = "只有入户籍的人才能派工。"
	STRINGS.TY_WORKPLACE_FAIL_ALREADY = "已经在这里了。"
	STRINGS.NAMES.TY_PEACHTREE = "桃树"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_PEACHTREE = {
		GENERIC = "一棵桃树。",
		CHOPPED = "只剩树桩了。",
		BURNING = "着火了！",
	}
	STRINGS.NAMES.TY_FROGSTATUE = "蛙石像"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FROGSTATUE = "这只石青蛙好像正在做个美梦。"
	STRINGS.RECIPE_DESC.TY_FROGSTATUE = "一座青蛙石像，可选择眠蛙或怒蛙造型。"
	STRINGS.NAMES.TY_FROGSTATUE_ANGRY = "怒蛙石像"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FROGSTATUE_ANGRY = "它看起来正在认真地看守庭院。"
	STRINGS.RECIPE_DESC.TY_FROGSTATUE_ANGRY = "一座表情严肃的青蛙石像，用于装饰庭院。"
	STRINGS.NAMES.TY_DECOR_LOTUS = "荷花水缸"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_DECOR_LOTUS = "水缸里的荷花开得正盛。"
	STRINGS.RECIPE_DESC.TY_DECOR_LOTUS = "种有荷花的陶制水缸。"
	STRINGS.NAMES.TY_POOL_LOTUS = "石砌荷花池"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_POOL_LOTUS = "荷叶静静地浮在水面上。"
	STRINGS.RECIPE_DESC.TY_POOL_LOTUS = "带石质池沿的观赏荷花池。"
	STRINGS.NAMES.TY_FLOWER = "百合花丛"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FLOWER = "白色百合散发出淡淡的清香。"
	STRINGS.RECIPE_DESC.TY_FLOWER = "用于装饰庭院的白色百合花丛。"
	STRINGS.NAMES.TY_HILL = "庭院假山"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_HILL = "这块石头的形状真奇特。"
	STRINGS.RECIPE_DESC.TY_HILL = "高大的观赏假山，用于装饰庭院。"
	STRINGS.NAMES.TY_FLOWER_TEA = "茶花"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FLOWER_TEA = "茶花开得正盛。"
	STRINGS.NAMES.TY_FLOWER_WHITE = "白花"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_FLOWER_WHITE = "一丛素净的白花。"
	STRINGS.NAMES.TY_HILL_TREE = "紫藤蟠石"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_HILL_TREE = "紫藤攀在奇石上，很适合点缀庭院。"
	STRINGS.RECIPE_DESC.TY_HILL_TREE = "紫藤缠绕的观赏石，冬天也会覆上积雪。"
	STRINGS.NAMES.TY_LAMPPOST = "灯柱"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_LAMPPOST = "傍晚亮起，白天熄灭。"
	STRINGS.RECIPE_DESC.TY_LAMPPOST = "庭院灯柱，入夜后照亮附近。"
	STRINGS.NAMES.TY_LAKE = "翠庭湖"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_LAKE = "庭院里的一汪清湖，湖水清澈平静。"
	STRINGS.NAMES.TY_WATERVIEW = "翠庭水榭"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_WATERVIEW = {
		GENERIC = "碧水清波，草木葱郁，真是个清幽的地方。",
		BIRD = "一只翠鸟正停在枝头歇息。",
		SLEEPING = "翠鸟在枝头睡得正香。",
	}
	STRINGS.NAMES.TY_WILLOW = "柳树"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_WILLOW = {
		GENERIC = "一棵柳树。",
		CHOPPED = "只剩树桩了。",
		BURNING = "着火了！",
	}
	STRINGS.NAMES.TY_PINE = "松树"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_PINE = {
		GENERIC = "一棵松树。",
		CHOPPED = "只剩树桩了。",
		BURNING = "着火了！",
	}
	STRINGS.NAMES.TY_PLOUGH = "犁"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_PLOUGH = "装备后走动即可把脚下开成干涸水田。"
	STRINGS.ACTIONS.TY_STOP_PLOUGH = "收起犁"
	STRINGS.NAMES.TY_TURF = "石砖"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_TURF = "可以平铺在地面上的装饰石砖。"
	STRINGS.NAMES.TY_TURF_GROUND = "石砖"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TY_TURF_GROUND = "已经铺在地上的石砖。"
	STRINGS.NAMES.TURF_TY_TILES = "地砖"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TURF_TY_TILES = "整齐的铺砖，适合院落和小径。"
	STRINGS.NAMES.TURF_TY_ROCKY = "岩石地皮"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TURF_TY_ROCKY = "一块粗糙的岩石地面。"
	STRINGS.NAMES.TURF_TY_GARDEN = "花园地皮"
	STRINGS.CHARACTERS.GENERIC.DESCRIBE.TURF_TY_GARDEN = "松软的花园土壤，用来装点庭院。"
	STRINGS.TY_PROSPERITY_TITLE = "繁荣度"
	STRINGS.TY_PROSPERITY_NEXT = "下一解锁：%d"
	STRINGS.TY_PROSPERITY_MAXED = "已全部解锁"
	STRINGS.TY_INTRO_TAB_MAINQUEST = "主线"
	STRINGS.TY_INTRO_TAB_CONSTRUCTIONS = "营造"
	STRINGS.TY_INTRO_TAB_ITEMS = "百物"
	STRINGS.TY_INTRO_TAB_RESIDENTS = "居民"
	STRINGS.TY_INTRO_SUB_SHENGYE = "生业"
	STRINGS.TY_INTRO_SUB_SHIJI = "市集"
	STRINGS.TY_INTRO_SUB_ANJU = "安居"
	STRINGS.TY_INTRO_SUB_DIANJING = "点景"
	STRINGS.TY_INTRO_PLACEHOLDER = "内容待补充。"
	STRINGS.TY_INTRO_ANIM_PLACEHOLDER = "[动画占位]"
	STRINGS.TY_MAINQUEST_TITLE = "主线"
	STRINGS.TY_MAINQUEST_DESC = "镇上的事务可以按任意顺序完成。繁荣度达到阶段后，可领取由顺天府吐出的奖励。"
	STRINGS.TY_MAINQUEST_OBJ_CLAIM = "主线：领取顺天府奖励"
	STRINGS.TY_MAINQUEST_OBJ_PROGRESS = "主线 %d/%d"
	STRINGS.TY_MAINQUEST_OBJ_DONE = ""
	STRINGS.TY_MAINQUEST_SEED_GIFT = "先拿着这些水稻种子。"
	STRINGS.TY_MAINQUEST_ASK_TILL = "劳驾在附近开块水田，再把水稻种上。"
	STRINGS.TY_MAINQUEST_CHAT_TILL = "拿旁边的犁和水壶。先开田，再浇水，然后种水稻。"
	STRINGS.TY_MAINQUEST_CHAT_PLANT = "田要是干的，先用水壶浇湿，再把水稻种上。"
	STRINGS.TY_MAINQUEST_CHAT_CLAIM = "繁荣度够了，可以在主线页领取顺天府的奖励。"
	STRINGS.TY_MAINQUEST_CHAT_CLAIMED = "府衙已经把奖励放在门外了。"
	STRINGS.TY_MQ_CLAIM = "领取"
	STRINGS.TY_MQ_CLAIMED = "已领"
	STRINGS.TY_MQ_DONE = "已完成"
	STRINGS.TY_MQ_PROGRESS = "繁荣度 %d / %d"
	STRINGS.TY_MQ_PROGRESS_MAX = "繁荣度 %d"
	STRINGS.TY_MQ_SCROLL_HINT = "滚动查看更多任务"
	STRINGS.TY_MQ_TILL = "开垦水田"
	STRINGS.TY_MQ_PLANT = "栽种水稻"
	STRINGS.TY_MQ_PLACE_HOUSE = "放置一座民宅"
	STRINGS.TY_MQ_BUILD_FOREST = "修建一座林场"
	STRINGS.TY_MQ_BUILD_MINE = "修建一座矿场"
	STRINGS.TY_MQ_LICENSE_SHOP = "挂牌一个渔摊"
	STRINGS.TY_MQ_ASSIGN = "派一名住户开工"
	STRINGS.TY_MQ_HARVEST_FOREST = "领取一次林场产出"
	STRINGS.TY_MQ_HARVEST_MINE = "领取一次矿场产出"
	STRINGS.TY_MQ_HARVEST_RICE = "收获水稻"
	STRINGS.TY_MQ_STOCK_FISH = "在湿田里放养鱼苗"
	STRINGS.TY_MQ_HOUSE = "安置住户"
	STRINGS.TY_MQ_HOUSE_1 = "安置一名住户"
	STRINGS.TY_MQ_HOUSE_3 = "安置三名住户"
	STRINGS.TY_MQ_HOUSE_5 = "安置五名住户"
	STRINGS.TY_MQ_PROSPERITY = "繁荣度"
	STRINGS.TY_MQ_PROSPERITY_1 = "繁荣度达到第一档"
	STRINGS.TY_MQ_PROSPERITY_2 = "繁荣度达到第二档"
	STRINGS.TY_MQ_PROSPERITY_3 = "繁荣度达到第三档"
	STRINGS.TY_MQ_PROSPERITY_4 = "繁荣度达到第四档"
	STRINGS.TY_MQ_PROSPERITY_5 = "繁荣度达到第五档"
end
