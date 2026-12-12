-- 简体中文界面补丁（社区自制，非插件作者提供）
-- 只翻静态界面文字：按钮、标题、表格表头、提示气泡、设置页、导览、配方窗口。
-- 由数字拼出来的动态句子（计划摘要、状态行、警告）仍是英文：那部分需要改 UI.lua 的拼接逻辑。
local ADDON, ns = ...

local locale = GetLocale and GetLocale() or 'enUS'
if locale ~= 'zhCN' and locale ~= 'zhTW' then return end

local exact = {
	-- 标题 / 按钮
	['Writs and Favors'] = '委托与恩惠',
	['Scan'] = '扫描',
	['Scan again'] = '重新扫描',
	['Scan crates'] = '扫描货箱',
	['Buy'] = '购买',
	['Buy anyway'] = '仍然购买',
	["Don't buy yet"] = '先不买',
	['Anyway'] = '仍然购买',
	['Skip'] = '跳过',
	['Plan'] = '规划',
	['Guide me'] = '引导我',
	['Send to RestedXP'] = '发送到 RestedXP',
	['What I have'] = '我已有的',
	['Browse'] = '浏览',
	['Browse all'] = '浏览全部',
	['Favor'] = '恩惠',
	['Recipes'] = '配方',
	['Clear'] = '清空',
	['Next'] = '下一步',
	['Back'] = '上一步',
	['Done'] = '完成',
	['Next step'] = '下一步',
	['Skip the tour'] = '跳过导览',
	['Auto hand-in'] = '自动交货',
	['Waypoint'] = '路径点',
	['Fill'] = '填充',
	['Open the panel'] = '打开面板',
	['Put the panel back'] = '面板归位',
	['Show the tour'] = '重新演示导览',
	['Pick up the macro'] = '拾取宏',
	['Options'] = '选项',
	['x'] = 'x',

	-- 面板标签 / 表头
	['Goal'] = '目标',
	['GOAL'] = '目标',
	['Today'] = '今天',
	['TODAY'] = '今天',
	['Buy list'] = '购买清单',
	['Buy: today'] = '购买：今天',
	['Buy: every day'] = '购买：每天都买',
	['Plan options'] = '规划选项',
	['Panel size'] = '面板大小',
	['Lines on item tooltips'] = '物品提示附加行',
	['All settings'] = '全部设置',
	['What you already have'] = '你已拥有的',
	['What to buy now'] = '现在买什么',
	['Reach'] = '声望目标',
	['Cheaper'] = '更便宜',
	['Quicker'] = '更快捷',
	['Cheaper or quicker'] = '更便宜 / 更快捷',
	['No reputation'] = '不刷声望',
	['Nothing to buy'] = '没有要买的',
	['Recipes for Favor'] = '用恩惠购买的配方',
	["Merchant's Favor to have at the end"] = '结束时保留的商人恩惠',
	['Cost / rep'] = '每点声望成本',
	['Cost / Favor'] = '每点恩惠成本',
	['Cheapest fill'] = '最便宜填充',
	['Merchant\'s Favor'] = '商人恩惠',
	['Craftsman\'s Writ'] = '工匠委托',
	['Waylaid Crate'] = '货箱',
	['Friendly'] = '友善',
	['Honored'] = '尊敬',
	['Revered'] = '崇敬',
	['Exalted'] = '崇拜',
	['Neutral'] = '中立',
	['writ'] = '委托',
	['writs'] = '张委托',
	['crate'] = '货箱',
	['crates'] = '个货箱',
	['bundle items'] = '份填充物',
	['item'] = '物品',
	['items'] = '件物品',
	['receipt'] = '收据',
	['receipts'] = '收据',
	['thing'] = '件',
	['things'] = '件',
	['it'] = '它',
	['them'] = '它们',
	['Apprentice'] = '学徒',
	['Journeyman'] = '熟练',
	['Expert'] = '专家',
	['Artisan'] = '工匠',

	-- 地名（客户端官方译名）
	['Alterac Mountains'] = '奥特兰克山脉',
	['Arathi Highlands'] = '阿拉希高地',
	['Ashenvale'] = '灰谷',
	['Azshara'] = '艾萨拉',
	['Badlands'] = '荒芜之地',
	['Blasted Lands'] = '诅咒之地',
	['Burning Steppes'] = '燃烧平原',
	['Deadwind Pass'] = '逆风小径',
	['Desolace'] = '凄凉之地',
	['Duskwood'] = '暮色森林',
	['Dustwallow Marsh'] = '尘泥沼泽',
	['Eastern Plaguelands'] = '东瘟疫之地',
	['Felwood'] = '费伍德森林',
	['Feralas'] = '菲拉斯',
	['Hillsbrad Foothills'] = '希尔斯布莱德丘陵',
	['Moonglade'] = '月光林地',
	['Mount Hyjal'] = '海加尔山',
	['Searing Gorge'] = '灼热峡谷',
	['Silithus'] = '希利苏斯',
	['Silverpine Forest'] = '银松森林',
	['Stonetalon Mountains'] = '石爪山脉',
	['Stranglethorn Vale'] = '荆棘谷',
	['Swamp of Sorrows'] = '悲伤沼泽',
	['Tanaris'] = '塔纳利斯',
	['The Barrens'] = '贫瘠之地',
	['The Hinterlands'] = '辛特兰',
	['Thousand Needles'] = '千针石林',
	["Un'Goro Crater"] = '安戈洛环形山',
	['Western Plaguelands'] = '西瘟疫之地',
	['Wetlands'] = '湿地',
	['Winterspring'] = '冬泉谷',
	['Durotar'] = '杜隆塔尔',
	['Mulgore'] = '莫高雷',
	['Tirisfal Glades'] = '提瑞斯法林地',
	['Redridge Mountains'] = '赤脊山',
	['Elwynn Forest'] = '艾尔文森林',
	['Westfall'] = '西部荒野',
	['Darkshore'] = '黑海岸',
	['Teldrassil'] = '泰达希尔',
	['Dun Morogh'] = '丹莫罗',
	['Loch Modan'] = '洛克莫丹',
	['Alterac Valley'] = '奥特兰克山谷',

	-- 城镇 / 飞行点
	['The Sepulcher'] = '瑟伯切尔',
	['Undercity'] = '幽暗城',
	['Tarren Mill'] = '塔伦米尔',
	['Hammerfall'] = '落锤镇',
	['Booty Bay'] = '藏宝海湾',
	["Grom'gol"] = '格罗姆高营地',
	['Kargath'] = '卡加斯',
	['Thunder Bluff'] = '雷霆崖',
	['Orgrimmar'] = '奥格瑞玛',
	['Crossroads'] = '十字路口',
	['Sun Rock Retreat'] = '烈日石居',
	['Freewind Post'] = '乱风岗',
	['Shadowprey Village'] = '暗影猎手村',
	['Gadgetzan'] = '加基森',
	['Camp Mojache'] = '莫沙彻营地',
	['Valormok'] = '瓦罗莫克',
	['Bloodvenom Post'] = '血毒岗哨',
	['Everlook'] = '永望镇',
	['Brackenwall Village'] = '蕨墙村',
	['Stonard'] = '斯通纳德',
	["Zoram'gar Outpost"] = '佐拉姆加前哨站',
	['Splintertree Post'] = '碎木岗哨',
	["Light's Hope Chapel"] = '圣光之愿礼拜堂',
	['Flame Crest'] = '烈焰峰',
	['Cenarion Hold'] = '塞纳里奥要塞',
	['Thorium Point'] = '瑟银哨塔',
	['Revantusk Village'] = '恶齿村',
	['Camp Taurajo'] = '陶拉祖营地',
	["Marshal's Refuge"] = '马绍尔营地',
	['Ratchet'] = '棘齿城',
	['Riverglades'] = '河湾',
	['Durotar Supply and Logistics'] = '杜隆塔尔补给后勤部',
	['Azeroth Commerce Authority'] = '艾泽拉斯商业管理局',
	['Dokimi'] = '多基米',
	['Marcy Baker'] = '玛西·贝克',
	['Uncertified Scribe'] = '无证抄写员',
	['Shipping Label'] = '货运标签',

	-- NPC 名（音译为主，个别是任务对象；不确定的可直接改这里）
	['"Plucky" Johnson'] = '“幸运”约翰逊',
	['"Sea Wolf" MacKinley'] = '“海狼”麦金利',
	['Adon'] = '阿东',
	['Alan Sneeks'] = '艾伦·斯尼克斯',
	['Alchemist Pestlezugg'] = '炼金师佩斯特祖格',
	['Alyce'] = '艾丽丝',
	['An Old Tombstone'] = '一块旧墓碑',
	['Andruk'] = '安德鲁克',
	['Archmage Xylem'] = '大法师克希雷姆',
	["Ash'alari"] = '阿什阿拉里',
	["Atal'ai Exile"] = '阿塔莱流放者',
	['Azore Aldamort'] = '阿佐尔·阿尔达莫特',
	["Bath'rah the Windwatcher"] = '观风者巴斯拉',
	['Battered Trunk'] = '破旧的箱子',
	["Bibbly F'utzbuckle"] = '比布利·福兹巴克尔',
	['Blixxrak'] = '布里克斯拉克',
	["Bor'dorc"] = '博尔多克',
	['Bragok'] = '布拉戈克',
	['Brakkar'] = '布拉卡尔',
	['Breyk'] = '布雷克',
	['Bulkrek Ragefist'] = '布尔克雷克·怒拳',
	['Bullets Bigblast'] = '布里茨·大爆炸',
	['Calliard'] = '卡利亚德',
	['Centaur Pariah'] = '半人马贱民',
	['Cowardly Peon'] = '胆小的苦工',
	['Dendrite Starblaze'] = '登德里特·星火',
	['Devrak'] = '德拉维克',
	['Doras'] = '多拉斯',
	['Durganon'] = '杜尔加农',
	['Earthcaller Franzahl'] = '唤地者弗兰扎尔',
	['Egan'] = '伊根',
	['Eridan Bluewind'] = '埃里丹·蓝风',
	['Evonice Sootsmoker'] = '埃沃妮丝·煤烟',
	['Fallen Adventurer'] = '倒下的冒险者',
	['Faustron'] = '福斯特隆',
	['Furious Shadowforge Digger'] = '愤怒的暗炉挖掘者',
	['Garek'] = '加雷克',
	['Garyanne Fleezlebop'] = '加里安·弗利兹波普',
	['Georgia'] = '乔治娅',
	['Gilveradin Sunchaser'] = '吉尔维拉丁·逐日者',
	['Goblin Pit Boss'] = '地精矿场工头',
	['Gorgrash'] = '戈格拉什',
	['Gorkas'] = '戈尔卡斯',
	['Gorrik'] = '戈里克',
	['Gorzeeki Wildeyes'] = '戈泽基·野眼',
	['Grembly'] = '格雷姆布利',
	['Greta Mosshoof'] = '格蕾塔·苔蹄',
	['Gringer'] = '格林格',
	['Grisha'] = '格里沙',
	['Gryfe'] = '格莱夫',
	['Hastings'] = '黑斯廷斯',
	['Hekshi'] = '赫克希',
	['Hermit Ortell'] = '隐士奥特尔',
	['Impsy'] = '因普西',
	['Ivy Leafrunner'] = '艾薇·叶行者',
	['Jarund Stoutstrider'] = '亚伦德·健步',
	['Jessir Moonbow'] = '杰西尔·月弓',
	['Jhordy Lapforge'] = '乔迪·拉普福吉',
	['Juo'] = '朱奥',
	['Karos Razok'] = '卡罗斯·拉佐克',
	['Kaylaena Springwhisper'] = '凯拉娜·泉语',
	['Khur Hornstriker'] = '库尔·角击',
	['Kirala Fairgrass'] = '基拉拉·芳草',
	['Kixxle'] = '基克斯尔',
	['Kris Legace'] = '克里斯·勒盖斯',
	['Kroum'] = '克罗姆',
	["Kum'isha the Collector"] = '收集者库米沙',
	['Kzixx'] = '克兹克斯',
	['Lookout Captain Lolo Longstriker'] = '哨兵队长洛洛·长击',
	['Lotwil Veriatus'] = '洛特维尔·维里亚图斯',
	['Magus Tirth'] = '法师提尔斯',
	['Master Smith Burninate'] = '铁匠大师伯奈特',
	['Meliri'] = '梅里里',
	['Michael Garrett'] = '迈克尔·加勒特',
	['Mudcrush Durtfeet'] = '泥碾·脏脚',
	['Muggol Breezebeard'] = '穆戈尔·风须',
	['Mukomonji'] = '穆科蒙吉',
	['Murache'] = '穆拉切',
	['Mylentha Riverbend'] = '米伦莎·河湾',
	['Narianna'] = '娜莉安娜',
	['Narkk'] = '纳尔克',
	['Nergal'] = '内尔加',
	['Nyse'] = '奈斯',
	['Omusa Thunderhorn'] = '奥穆萨·雷角',
	['Petra Grossen'] = '佩特拉·格罗森',
	['Quartermaster Miranda Breechlock'] = '军需官米兰达·布雷洛克',
	['Rayan Dawnrisen'] = '拉扬·晨升',
	['Razzeric'] = '拉泽里克',
	['Rhapsody Shindigger'] = '狂想曲·辛迪格',
	['Rigglefuzz'] = '里格弗兹',
	['Rizzle Brassbolts'] = '里兹尔·铜栓',
	['Runk Windtamer'] = '伦克·驯风者',
	['Scooty'] = '斯库提',
	['Scout Raroul'] = '斥候拉鲁尔',
	['Shardi'] = '沙尔迪',
	['Short John Mithril'] = '矮个约翰·米斯瑞尔',
	['Shyn'] = '沙恩',
	["Sos'mol"] = '索斯莫尔',
	['Spark Nilminer'] = '斯帕克·尼尔迈纳',
	['Spek'] = '斯佩克',
	['Spigot Operator Luglunket'] = '阀门操作员卢格伦克特',
	['Suspicious Adventurer'] = '可疑的冒险者',
	['Tabetha'] = '塔贝莎',
	['Tal'] = '塔尔',
	['Taronn Redfeather'] = '塔隆·红羽',
	['Thalon'] = '萨隆',
	['Tharm'] = '萨姆',
	['The Ravenous'] = '贪食者',
	['Thysta'] = '西斯塔',
	['Torwa Pathfinder'] = '托尔瓦·寻路者',
	['Ugbert'] = '乌格伯特',
	['Ugkragg'] = '乌格拉格',
	['Urda'] = '乌尔达',
	['Vahgruk'] = '瓦格鲁克',
	['Vhulgra'] = '乌尔格拉',
	['Vizzklick'] = '维兹克利克',
	['Webbed Mudsnout Gnoll'] = '被蛛网缠住的泥嘴豺狼人',
	['Willow'] = '薇洛',
	['Xizzer Fizzbolt'] = '希泽·菲兹博尔特',
	["Yeh'kinya"] = '耶基尼亚',
	['Yugrek'] = '尤格雷克',
	['Zarise'] = '扎莉丝',
	['Zelizax'] = '泽利扎克斯',
	['Ziz Fizziks'] = '齐兹·菲兹克斯',

	-- 悬停提示的标题与整段说明
	['What to reach'] = '目标声望',
	['By when'] = '什么时候要',
	['Switch to Reputation'] = '切换到声望',
	["Switch to Merchant's Favor"] = '切换到商人恩惠',
	['Skip writs with few listings'] = '跳过挂单太少的委托',
	['Auto hand-in off'] = '自动交货：关',
	['Nothing on this route to guide'] = '这条路线没有可引导的',
	['Takes you round the hand-ins step by step, with no other addon: a waypoint for each place, a button for each writ, the hand-in done for you. Buy first.'] = '一步步带你跑完交付，不需要别的插件：每个地点给路径点，每张委托给按钮，交付也替你完成。请先买好东西。',
	['The same route as a RestedXP guide (group "Writs and Favors"), opened for you. Needs RestedXP Guides.'] = '把同一条路线做成 RestedXP 攻略（分组「委托与恩惠」）并直接打开。需要 RestedXP Guides。',
	['When you want to be there. Today: every writ it takes is bought and handed in today. Tomorrow or later: spread over those days. A writ can be handed in once a day, so more days means fewer and cheaper writs each day.'] = '你希望什么时候达成。今天：需要的委托今天全买、全交。明天或更晚：分摊到那几天。委托每天只能交一次，所以天数越多，每天要的越少越便宜。',
	['What to buy for the standing you picked, by the day you picked. Guide me and Send to RestedXP take you round it.'] = '按你选的声望档位和天数该买什么。「引导我」和「发送到 RestedXP」会带你跑这条路线。',
	['The writs already in your bags, mail and bank: Guide me and Send to RestedXP take you round those instead. Nothing to buy.'] = '只看你背包、邮箱和银行里已有的委托：「引导我」和「发送到 RestedXP」带你跑这些，不用再买。',
	['Bought, in the mail'] = '已购买，在邮箱里',
	['Sealed crates held'] = '持有的封好货箱',
	['Empty crates you hold'] = '你持有的空货箱',
	['Filled by this plan'] = '本次规划要填',
	['Sold instead, about'] = '改为出售，约',
	['No crates held now'] = '现在没有货箱',
	['No crate prices yet'] = '货箱还没有价格',
	['Prices: no crate scan yet (Scan crates)'] = '价格：还没扫描货箱（点「扫描货箱」）',
	["Merchant's Favor: Scan crates for live prices"] = '商人恩惠：扫描货箱获取实时价格',
	['Stopped: the panel was closed'] = '已停止：面板被关掉了',
	['Special Deliveries is enough'] = '特别快递就够了',
	['Shipping Label is enough'] = '货运标签就够了',
	["Buying for every day: today's prices for all of them; later days' could be lower or higher"] = '一次买完所有天：全按今天价格；后面几天可能更便宜或更贵',
	['Off: writs only'] = '关：只用委托',
	['On: crates where cheaper'] = '开：更便宜时用货箱',
	['Crates only: no writs'] = '只用货箱：完全不使用委托',
	['What to buy with Merchant\'s Favor'] = '用商人恩惠购买',
	['Orgrimmar, Undercity, Thunder Bluff'] = '奥格瑞玛、幽暗城、雷霆崖',
	[' in the Crossroads'] = '（十字路口）',
	['Dokimi in the Crossroads'] = '多基米（十字路口）',
	['Marcy Baker at Three Corners in Redridge Mountains'] = '玛西·贝克（赤脊山·三岔口）',
	['Durotar Supply and Logistics in the Crossroads'] = '杜隆塔尔补给后勤部（十字路口）',
	['The gold on the first line is your cost after the hand-ins pay out: what you pay at the Auction House, less the writs\' coin pouches, the money for crates filled for Favor, and the 1s a receipt crate pays.'] = '第一行的金币是交付返还之后的实际花费：拍卖行付出，减去委托钱袋、为恩惠填货箱退回的钱，以及每个收据货箱返还的 1 银。',
	['The minutes are the hand-in run: flights, rides and mailbox stops.'] = '分钟数是交付跑图时间：飞行、骑行和邮箱停靠。',
	['What you have (crates and their items) is used before buying more of the same, but it counts at what it would sell for on the Auction House, not as free. So the plan fills one of your crates only when that is the cheapest Favor even counting what its items would sell for.'] = '你自己的货箱和材料会优先使用，但不是白给的——按它们在拍卖行能卖出的价格计入。所以只有当这么做（算上材料的机会成本）仍然是最便宜的恩惠来源时，规划才会用你的货箱。',
	['Click: show or hide the panel. Right-click: every writ and crate in one table.'] = '左键：显示 / 隐藏面板。右键：用表格列出所有委托与货箱。',
	[' (Scan for live ones)'] = '（扫描获取实时价）',
	[' (auto hand-in is on)'] = '（自动交货已开）',
	['Shipping Label: quest taken'] = '货运标签：任务已接',
	['In your bags'] = '背包里',
	['In your mail'] = '邮箱里',
	['In your bank'] = '银行里',
	['Pay now'] = '现在支付',
	['Back at hand-in, about'] = '交付返还约',
	['not seen yet: open your mailbox'] = '还没读取：打开一次邮箱',
	['not seen yet: open your bank'] = '还没读取：打开一次银行',
	['Its Favor'] = '它的恩惠',
	['Net cost'] = '净花费',
	['Level'] = '等级',
	['+2,000, counted'] = '+2,000（已计入）',
	['+4,000 (counted)'] = '+4,000（已计入）',

	-- 聊天输出（/writs debug、命令反馈、宏提示）
	['not in combat.'] = '战斗中无法操作。',
	['not in combat. Try again once the fight is over.'] = '战斗中无法操作，战斗结束后再试。',
	['not in combat. Open the options again once the fight is over'] = '战斗中无法操作，战斗结束后再打开选项。',
	['forgot the mail and bank snapshots, and what was bought and not collected, for this character. Open the mailbox and the bank to read them again.'] = '已清空这个角色的邮箱/银行快照和「已买未取」记录。打开一次邮箱和银行即可重新读取。',
	['what the plans count as held (writs and their items only):'] = '规划视为「已有」的东西（只算委托及其所需物品）：',
	['hand-ins (actual each, we assume):'] = '每次交付的实测值（按假设）：',
	['no room for its macro (your general macros are full).'] = '没地方放宏了（通用宏已满）。',
	['made a macro called "Writs" (Esc, Macros, General). Put it on a key: it opens coin pouches, uses the step\'s writ, fills crates and puts receipts on them. /writs macro picks it up.'] = '已创建名为「Writs」的宏（Esc → 宏 → 通用）。给它绑个键：开钱袋、用本步骤的委托、填货箱、放收据。/writs macro 可重新拾取。',
	['the "Writs" macro is on your cursor. Drop it on an action bar, then give that button a key.'] = '「Writs」宏已放在鼠标上：拖到动作条，再给那个按钮绑键。',
	['the game closes the window after each crate. Put the "Writs" macro on a key (/writs macro) and that key will talk to the hand-in for each next crate.'] = '每交一个货箱游戏会关掉窗口。把「Writs」宏绑到按键（/writs macro），之后按一次它就会替你对话交下一个。',
	['one-time, 175 / 225 / 300 rep'] = '一次性规则，175 / 225 / 300 声望',
	['daily, 75 / 125 / 200 rep'] = '每日规则，75 / 125 / 200 声望',
	['set by hand'] = '手动设置',
	['receipts are sold from Friendly: writs first'] = '收据从友善开始出售：先做委托',
	['receipts are off'] = '收据已关闭',
	['the scan found none up that you can use'] = '扫描时没有你能买到的',
	['not enough crates up to fill for the Favor'] = '挂着的货箱不够填出所需恩惠',
	['not enough crates up'] = '挂着的货箱不够',
	['no crate prices'] = '没有货箱价格',
	['failed'] = '失败',
	['RestedXP is not loaded'] = '未加载',
	['not seen yet'] = '还没识别',
	['a writ\'s quest is not daily'] = '委托任务不是每日',
	['a writ\'s quest is daily'] = '委托任务是每日',
	['boat'] = '船',
	['zeppelin'] = '飞艇',
	['tram'] = '地铁',
	['All handed in. Well done.'] = '全部交付完毕，干得好。',
	['Accept Shipping Label'] = '接受「货运标签」',
	['Turn in Shipping Label (2,000 reputation and 50 Favor, once)'] = '交付「货运标签」（+2,000 声望、50 恩惠，仅一次）',
	['Take your Waylaid Crates and their bundles out of the mail'] = '把货箱和填充物从邮箱取出',
	['Fill your Waylaid Crates: use each one (its button) with its items in your bags'] = '填充你的货箱：在背包里有材料时逐个使用（面板上的按钮）',
	['Use the [Shipping Label] to start its quest'] = '使用 [货运标签] 接取任务',
	['each writ and its items below'] = '下面的委托及其所需物品',
	['your Waylaid Crates and their bundles'] = '你的货箱和填充物',
	['your crates and bundles'] = '你的货箱和填充物',
	['  /writs held forget: forget the mail and bank snapshots (read again at the next mailbox or bank)'] = '  /writs held forget：忘记邮箱和银行的快照（下次打开邮箱或银行时重新读取）',
	['Scan again for the rest.'] = '其余的需要再扫描一次。',
	['That purchase failed (the price moved). Finding it again...'] = '购买失败（价格变了），正在重新查找……',
	['PLAN'] = '规划',
	['Auto plan'] = '自动规划',
	['you have enough'] = '已经够了',
	['Nothing held to hand in now'] = '现在没有可交付的',
	['Nothing to buy. Guide me and Send to RestedXP take you round them.'] = '没有要买的。「引导我」和「发送到 RestedXP」会带你跑这些委托。',
	['Open a flight master\'s map on each continent so the route uses only the flights you have.'] = '每个大陆都点开一次飞行管理员的地图，路线才能只用你已有的航线。',
	['Writ'] = '委托',
	['Crate'] = '货箱',
	['Tier'] = '阶',
	['Needs'] = '需要',
	['Items'] = '物品',
	['Total'] = '总计',
	['Rep'] = '声望',
	['Hand in'] = '交付点',
	['Every Craftsman\'s Writ'] = '全部委托',
	['Every Waylaid Crate'] = '全部货箱',
	['Writs'] = '委托',
	['Crates'] = '货箱',
	['THIS PURCHASE'] = '本次购买',
	['This purchase'] = '本次购买',
	['Special Deliveries'] = '特别快递',
	['Shipping Label'] = '货运标签',
	['Forged Delivery Receipt'] = '伪造的送货收据',
	['Forged Delivery Receipts'] = '伪造的送货收据',
	['Receipt: none'] = '收据：无',
	['Fill: none'] = '填充：无',
	['Nothing to buy.'] = '没有要买的。',
	['All bought'] = '全部买齐',
	['Nothing to plan'] = '没有可规划的',
	['Nothing to plan today'] = '今天没有可规划的',
	['Already at the goal'] = '已达到目标',
	['No prices yet'] = '还没有价格',
	['No crates to plan'] = '没有可规划的货箱',
	['Nothing for your level'] = '没有适合你等级的',
	['Every writ done'] = '所有委托都做完了',
	['No scan yet here: Scan at the Auction House'] = '这里还没扫描：去拍卖行点「扫描」',
	['Click a row to buy it'] = '点一行即可购买',
	['Click a row, then Buy. Double-click a row to start buying it.|r'] = '点一行再点「购买」；双击一行直接开始购买。|r',

	-- 提示气泡：面板
	['Click: show or hide the panel.'] = '左键：显示 / 隐藏面板。',
	['Nothing is scanned until you click Scan on the panel.'] = '点面板上的「扫描」之前不会扫任何东西。',
	['Skipping writs with few listings, the size of the panel, and the way to all the settings.'] = '跳过挂单太少的委托、面板大小，以及全部设置的入口。',
	['How much Favor you want to hold once the plan is done, on top of what the plan itself spends on Forged Delivery Receipts. 0: none wanted. The plan fills Waylaid Crates for what you are short of.'] = '规划完成后想留下的商人恩惠，不含规划本身花在送货收据上的部分。0：不需要。不够的部分由规划用货箱补。',
	["The recipes sold for Merchant's Favor, for your professions, less the ones you know. Tick the ones you want and the Favor box becomes what they cost."] = '用商人恩惠出售、且你的专业能学的配方（已会的除外）。勾选你想要的，恩惠框会自动变成它们的总价。',
	['Left: the cheapest writs, wherever they are. Right: writs close together, so a shorter run, even if they cost a bit more.'] = '左：最便宜的委托，不管在哪。右：位置集中的委托，跑起来更短，即使贵一点。',
	['Counted from your bags, mailbox and bank, and left off the buy list.'] = '统计自背包、邮箱和银行，已从购买清单里扣除。',
	["Your plan runs over more than one day. Buy today's writs only, or every day's now at today's prices. Click to switch."] = '这个规划跨多天。只买今天的委托，或者按今天的价格一次买完全部。点击切换。',
	['What to buy for the standing you picked, by the day you picked. Guide me and Send to RestedXP take you round it.'] = '按你选的声望和天数该买什么。「引导我」和「发送到 RestedXP」会带你走这条路线。',
	['Leaves a writ out of the plan when fewer than this many of it, or of the item it wants, are on the Auction House: a few listings are often bait or gone by the time you buy. Writs you already hold are always planned.'] = '当委托本身或它需要的物品在拍卖行的挂单少于这个数时，规划就不选它：挂单少的多半是钓鱼价，等你买就没了。已经持有的委托总是会被规划。',
	["A receipt (15 Merchant's Favor from the Uncertified Scribe, from Friendly) on an empty Waylaid Crate hands it in for 50 reputation. On: the plan uses crates in place of writs where that is cheaper or quicker. The Favor you hold is used first; for the rest, crates to fill and their bundles go on the buy list too. Crates only: no writs at all, and if too few crates are up the plan says how far they get you. Each hand-in pays 1s back, which is counted."] = '在空货箱上放一张收据（向「无证抄写员」用 15 点商人恩惠换，友善起）交付可得 50 声望。开：规划在更便宜或更快时用货箱代替委托；先花你手上的恩惠，不够的部分连同填充物一起进购买清单。只有货箱：完全不用委托，货箱不够时规划会告诉你差多少。每次交付返还 1 银，已计入。',
	["Hovering a writ, a writ's item, a Waylaid Crate or something that fills one adds what it costs you and what it gives. Off: nothing is added to item tooltips. /writs tooltip does the same."] = '把鼠标放在委托、委托所需物品、货箱或它的填充物上时，额外显示花费和收益。关：物品提示里不加任何内容。/writs tooltip 同样切换。',
	["Opens the addon's page in the game's options (Esc, Options, AddOns): item tooltips, the minimap button, the mailbox and bank reminder, the size of the panel."] = '在游戏设置里打开本插件的页面（Esc → 选项 → 插件）：物品提示、小地图按钮、邮箱银行提醒、面板大小。',
	['Fill your Waylaid Crates'] = '填充你的货箱',
	['Click again and again: each click fills the next crate in your bags with a bundle you have.'] = '反复点击：每次用背包里的一捆材料填充下一个货箱。',
	['Fills only the crates this plan chose. Your other crates, and the items for them, are left alone.'] = '只填规划选中的货箱，其余货箱和材料不动。',
	['Each click puts a receipt from your bags onto an empty Waylaid Crate. Hand the crate in for 50 reputation. Fill the crates you bought for Favor first: a crate with its bundle in your bags is left for last.'] = '每次点击把背包里的一张收据放到一个空货箱上。交付货箱得 50 声望。先填为恩惠买的货箱：背包里已有填充物的货箱留到最后。',

	-- 提示气泡：其他窗口
	['Every writ and Waylaid Crate with its prices, in a table you can sort and buy from.'] = '所有委托与货箱的价格，一张可排序、可直接购买的表。',
	['Left-click: the panel'] = '左键：打开面板',
	['Right-click: every writ and crate'] = '右键：全部委托与货箱',
	['Drag: move this button   /writs minimap: hide it'] = '拖动：移动按钮   /writs minimap：隐藏',
	['Whose recipes'] = '哪些配方',
	["My professions: only recipes this character's professions can learn. Click for every recipe sold for Favor, and again to come back."] = '我的专业：只显示这个角色专业可学的配方。点击显示所有用恩惠出售的配方，再点回来。',
	['Unticks every recipe, and sets the Favor wanted back to none.'] = '取消所有勾选，并把想要的恩惠归零。',
	['No recipes listed yet. Open the Favor vendor at the camp once: what they sell for Merchant\'s Favor is read and shows here.'] = '还没有配方列表。到营地打开一次恩惠商人，他们用商人恩惠出售的东西会被读取并显示在这里。',
	['Nothing matches the search.'] = '没有匹配的配方。',
	['You already know every recipe sold for Favor.'] = '用恩惠出售的配方你已全部学会。',
	['All professions'] = '全部专业',
	['The Favor box follows your picks.'] = '恩惠框会跟着你勾选的配方变化。',
	[' already known: left out.'] = ' 已会：不列出。',
	['Red: a skill or standing you are short of.'] = '红色：技能或声望还不够。',
	['Use the writ'] = '使用委托',
	['Targets who takes it, puts a star on them and uses the writ to start its quest. Then talk to them: it is handed in for you (hold Shift to do it yourself).'] = '选中交付人、给他标星，并帮你使用委托接任务。然后与他对话即可自动交付（按住 Shift 自己交）。',
	['Open a coin pouch'] = '打开钱袋',
	['Your money back from a writ handed in. Each click opens one.'] = '交付委托退回的钱。每次点击开一个。',

	-- 设置页
	['The standing to reach, the days and cheaper or quicker are on the panel itself (/writs, or open the Auction House).'] = '目标声望、天数和「更便宜/更快捷」都在面板上（/writs，或打开拍卖行）。',
	['Add Writs and Favors lines to item tooltips'] = '在物品提示里加入本插件的信息',
	["Hovering a writ, a writ's item, a Waylaid Crate or something that fills one adds what it costs you and what it gives, under a Writs and Favors heading. Off: nothing is added, and item tooltips are as the game has them. /writs tooltip does the same, and so does the tick box under the panel's cog."] = '把鼠标放在委托、委托所需物品、货箱或填充物上时，在「委托与恩惠」标题下显示花费和收益。关：不加任何内容，物品提示保持原样。/writs tooltip 和面板齿轮下的勾选框作用相同。',
	['Only plan writ hand-ins for my level'] = '只为我的等级规划委托交付',
	['Below level 45 the plan takes you to Friendly with the quickest hand-ins near home (Horde: Ashenvale, the south of Felwood, Stonetalon), adding others only if those are not enough; from 45 it goes to zones up to 3 levels above yours. Off: any hand-in, wherever it is.'] = '45 级以下时，规划优先用家附近最快的交付路线冲到友善（部落：灰谷、费伍德南部、石爪山），不够才加别的；45 级以上会用到比你高 3 级以内的区域。关：不限地点，任何交付点都算。',
	['Open the panel with the Auction House'] = '打开拍卖行时打开面板',
	['On: the panel opens each time you open the Auction House. Off: it stays shut until you click the button at the top left of the Auction House (or type /writs). Nothing is scanned until you click Scan.'] = '开：每次打开拍卖行都自动开面板。关：要手动点拍卖行左上角的按钮（或输入 /writs）。点「扫描」之前不会扫任何东西。',
	['Minimap button'] = '小地图按钮',
	['The button on the minimap: left-click for the panel, right-click for the table of every writ and crate. Off: /writs still opens the panel.'] = '小地图上的按钮：左键开面板，右键开全部委托与货箱的表。关：/writs 仍能开面板。',
	["Ask before buying when the mailbox or bank hasn't been opened"] = '邮箱或银行当天还没打开过时，购买前先提醒',
	["What's in your mailbox and bank is only counted once you've opened them that day. On: the first Buy click asks, so you don't buy what you already have. Off: it buys straight away."] = '邮箱和银行里的东西要当天打开过一次才会被统计。开：第一次点「购买」会先问，避免买到已有的。关：直接买。',
	['Hand in Sealed crates when you talk to the crate hand-in'] = '与货箱交付人对话时自动交封好的货箱',
	['Talking to Dokimi (Horde) or Marcy Baker (Alliance) hands in your Sealed crates, one for each quest window. Hold Shift to talk normally. Off: you hand them in yourself.'] = '与 Dokimi（部落）或 Marcy Baker（联盟）对话会自动交掉封好的货箱，每弹一次任务窗口交一个。按住 Shift 正常对话。关：自己交。',
	["Guide: take the step's things out of the mailbox"] = '引导：自动从邮箱取出本步骤的物品',
	["While the guide runs (Guide me) and its step is a mailbox, opening the mailbox takes out the writs and items that step asks for, and your crates. Mail with money to pay is never touched. Off: you take them out yourself."] = '引导运行中（引导我）且当前步骤是邮箱时，打开邮箱会自动取出该步骤需要的委托、物品和你的货箱。带付款的邮件不动。关：自己取。',
	['Keep a "Writs" macro for a key'] = '保留一个「Writs」宏绑到按键',
	['One macro among your general macros that always does what\'s next: opens a coin pouch, uses the step\'s writ, fills a crate or puts a receipt on one. Put it on a key and press it as often as you like. Off: the macro is left as it is and no longer updated.'] = '在通用宏里放一个始终做「下一步」的宏：开钱袋、用本步骤的委托、填货箱或放收据。绑到按键上随便按。关：宏保持原样，不再更新。',
	['Guide: put a star on who takes the writ'] = '引导：给委托交付人标星',
	["While the guide runs (Guide me), its button targets who takes the writ and marks them with a star so they're easy to spot. Off: they're targeted and not marked."] = '引导运行中（引导我）时，按钮会选中交付人并标一颗星便于寻找。关：只选中不标星。',
	['Size of the panel'] = '面板大小',
	['How big the panel and the table are drawn. The A- and A+ buttons on the panel do the same.'] = '面板和表格的缩放大小。面板上的 A- / A+ 按钮效果相同。',
	['Moves the panel back beside the Auction House, if you dragged it somewhere.'] = '把面板移回拍卖行旁边（如果你拖走过）。',
	['Seven short steps round the panel: what each part is for.'] = '七小步带你认识面板各部分的作用。',
	['Puts the "Writs" macro on your cursor: drop it on an action bar and give that button a key.'] = '把「Writs」宏放到鼠标上：拖到动作条再给那个按钮绑键。',

	-- 导览
	['Welcome'] = '欢迎',
	["This plans your Craftsman's Writs: which to buy for the least gold, and the quickest route to hand them in. Six short steps show you round."] = '这里帮你规划工匠委托：买哪些最省金币、按什么路线交最快。六小步带你认识界面。',
	['What you want'] = '你想达成什么',
	['Pick the standing to reach and by when. More days means fewer and cheaper writs each day, because a writ can be handed in once a day.'] = '选目标声望和期限。天数越多，每天要的委托越少越便宜，因为委托每天只能交一次。',
	["Scan reads the Auction House's prices for the writs and their items. The plan is then made for you, and made again whenever you change something."] = '「扫描」读取拍卖行里委托及其物品的价格，然后自动规划；你改动任何设置都会重新规划。',
	['The list is what to buy. The gold button buys the next line at its live price: one click each. Skip leaves a line out.'] = '清单就是该买的东西。金色按钮按实时价格买下一行，每行点一次。「跳过」略过某行。',
	['The way round'] = '跑图路线',
	['Once it is bought, Guide me takes you through the hand-ins step by step: a waypoint for each place and the hand-ins done for you. Send to RestedXP opens the same route as a RestedXP guide.'] = '买完以后，「引导我」一步步带你去交付：每个地点有路径点，交付也帮你完成。「发送到 RestedXP」把同一条路线做成 RestedXP 攻略。',
	['The rest'] = '其他',
	["The Favor box is the Merchant's Favor you want to hold at the end; Recipes beside it adds up the recipes you tick. Pick No reputation to plan Favor alone. Browse lists every writ and crate in a table you can buy from. The cog has the options."] = '恩惠框是结束时想留下的商人恩惠；旁边的「配方」会累加你勾选的配方价格。选「不刷声望」就只规划恩惠。「浏览」用表格列出所有委托和货箱，可直接买。齿轮里是选项。',

	-- 状态行 / 空态：整句的（拼出来的那些仍是英文）
	['No prices yet: open the Auction House and click Scan.'] = '还没有价格：打开拍卖行点「扫描」。',
	['Click Scan: your buy list shows here.'] = '点「扫描」，购买清单会显示在这里。',
	['Click Scan crates: your buy list shows here.'] = '点「扫描货箱」，购买清单会显示在这里。',
	['No Waylaid Crates priced yet: open the Auction House and click Scan crates (live prices for every crate and bundle).'] = '货箱还没有价格：打开拍卖行点「扫描货箱」（含每个货箱和填充物的实时价格）。',
	['Nothing to buy: these are the writs you already hold.'] = '没有要买的：这些就是你已持有的委托。',
	['Nothing to buy: you already hold what this plan needs.'] = '没有要买的：这个规划需要的东西你都有了。',
	['All bought. Now Guide me takes you round the hand-ins, or Send to RestedXP.'] = '全部买齐。现在可以用「引导我」跑交付，或「发送到 RestedXP」。',
	['Scan first: there is no plan yet'] = '先扫描：还没有规划',
	['A scan is running: wait for it to end'] = '正在扫描：等它结束',
	['A purchase is under way'] = '正在购买中',
	['Type the Favor you want to have in the box above.'] = '在上面的框里填你想要的恩惠数。',
	['Nothing asked for: pick a standing to reach, or type the Favor you want to have.'] = '还没目标：选一个要冲的声望，或填你想要的恩惠数。',
	['Favor already held'] = '已持有的恩惠',
	['Prices from Auctionator/TSM'] = '价格来自 Auctionator/TSM',
	['From'] = '出发地',
	['Flights'] = '飞行费',
	['Left out for your level or reach'] = '因等级或声望略过',
	['Writs done already (once each)'] = '已做完的委托（各一次）',
	['Handed in today already'] = '今天已交付',
	['Yours already'] = '你已有的',
	['Receipts'] = '收据',
	['Writ hand-ins in all'] = '委托交付总数',
	['mailbox'] = '邮箱',
	['bank'] = '银行',
	['mailbox and bank'] = '邮箱和银行',
	['the mailbox'] = '邮箱',
	['the bank'] = '银行',
}
ns.Texact = exact

-- 整串或带数字的小片段（顺序：先整串，再片段，最后模板）
local patterns = {
	{ '^(%d+) of (%d+)$', '%1 / %2' },
	{ '^version (.*)$', '版本 %1' },
	{ '^today$', '今天' },
	{ '^tomorrow$', '明天' },
	{ '^in (%d+) days$', '%1 天内' },
	{ '^ %(avg answer (.-) s%)$', '（平均 %1 秒）' },
	{ '^ %(Fill%)$', '（点「填充」）' },
	{ '^ %(none priced: Scan%)$', '（没定价：先扫描）' },
	{ '^([%a]+) ([%d,]+) / ([%d,]+)$', '%1 %2 / %3' },
	{ '^([%d,]+) rep$', '%1 声望' },
	{ '^(%-?[%d,]+)g ([%d,]+)s$', '%1 金 %2 银' },
	{ '^(%-?[%d,]+)g$', '%1 金' },
	{ '^(%-?[%d,]+)s ([%d,]+)c$', '%1 银 %2 铜' },
	{ '^(%-?[%d,]+)s$', '%1 银' },
	{ '^(%-?[%d,]+)c$', '%1 铜' },
	{ '^([%d,]+) min ago$', '%1 分钟前' },
	{ '^(%d+) h ago$', '%1 小时前' },
	{ '^(%d+) days ago$', '%1 天前' },
	{ '^have (%S+), (%S+) to get$', '已有 %1，还差 %2' },
	{ '^Not enough gold for (.*)$', '金币不够买%1' },
	{ '^Asking the price of (%d+) (.*)%.%.%.$', '正在询问 %1 个%2的价格……' },
	{ '^No price from the AH for (.*): click Check price again, or Skip%.$', '拍卖行没有%1的价格：再点一次「查询价格」，或跳过。' },
	{ '^No answer for (.-) after (%d+) tries %(none up?%)%. Skip it, or Scan again%.$', '没有%1的回应（试了 %2 次，可能不在架）。跳过，或重新扫描。' },
	{ '^Favor: %+([%d,]+) %(expected %+([%d,]+), ([+%-][%d,]+)%)$', '恩惠：+%1（预计 +%2，%3）' },
	{ '^Bought: (.-) %(planned (.-), ([+%-].-)%)$', '已买：%1（计划 %2，%3）' },
	{ '^Handed in (%d+)(/%d+)? writs: %+([%d,]+) rep$', '已交 %1%2 张委托：+%3 声望' },
	{ '^Handed in (%d+)(/%d+)?: back (.-) %(expected (.-), ([+%-].-)%)$', '已交 %1%2：返还 %3（预计 %4，%5）' },
	{ '^, with (%S+) Favor$', '，另加 %1 恩惠' },
	{ '^Writ: (.*)$', '委托：%1' },
	{ '^: the red button buys at this price, or Skip$', '：点红色按钮按此价购买，或跳过' },
	{ '^%+(%d[%d,]*) rep$', '+%1 声望' },
	{ '^(%d[%d,]*) min$', '%1 分钟' },
	{ '^(%d+) [Cc]rates?$', '%1 个货箱' },
	{ '^(%d+) [Ww]rits?$', '%1 张委托' },
	{ '^(%d+) [Rr]eceipts$', '%1 张收据' },
	{ '^(%d+) [Ii]tems? to fill them$', '填充它们要 %1 件物品' },
	{ '^(%d+) [Ii]tems?$', '%1 件物品' },
}

-- 模板：键是源码里的 format 串（去掉尾部 |r），值用 %1..%9 引用第几个参数。
local templates = {
	['Scanning %d/%d%s'] = '扫描中 %1/%2%3',
	['Scanning crates %d/%d%s'] = '扫描货箱 %1/%2%3',
	['Pricing the crates picked %d/%d%s'] = '正在给选中的货箱定价 %1/%2%3',
	['Checking the listings %d/%d%s'] = '正在检查挂单 %1/%2%3',
	['live prices %d min old'] = '实时价格（%1 分钟前）',
	['prices %d min old'] = '价格（%1 分钟前）',
	['You are already %s (%s). Pick a higher standing, or No reputation to plan Favor alone.'] = '你已经是%1（%2）。选更高的声望，或选「不刷声望」只规划恩惠。',
	['You are level %d: writs and Waylaid Crates need level %d, so this character has nothing to plan. Open the panel on the character who will hand them in.'] = '你只有 %1 级：委托和货箱需要 %2 级，这个角色没什么可规划。请换要交付的角色打开面板。',
	['Nothing left to plan: all %d writs you could do are done, and each is once only now. Scan again later for writs not up today.'] = '没得规划了：你能做的 %1 张委托都已完成，现在每张只能交一次。晚些再扫描看看有没有新挂单。',
	['Nothing to plan today: all %d writs you could do are handed in today. Scan again after the daily reset.'] = '今天没得规划：你能做的 %1 张委托今天都交了。每日重置后再扫描。',
	['Nothing planned for today (%d writs could be). /writs debug says more.'] = '今天没有可规划的（有 %1 张能做）。/writs debug 看详情。',
	['No writ can be planned for level %d: %d are for higher levels or out of reach. Scan again later, or turn off "Only plan writ hand-ins for my level" (All settings).'] = '%1 级没有可规划的委托：有 %2 张等级更高或到不了。晚些再扫描，或在「全部设置」里关掉「只为我的等级规划委托交付」。',
	['No writ can be planned: %d priced with %d+ up (writ and item), none with a known hand-in. Try Scan again.'] = '没有可规划的委托：已定价 %1 张（挂单 ≥%2，含物品），但都没有已知交付点。再扫描一次试试。',
	['Crates only, and no receipt crates can be planned: %s. Scan again, or allow writs (the cog).'] = '只允许货箱，但没有可规划的收据货箱：%1。再扫描，或在齿轮里允许委托。',
	['Fill 1 Waylaid Crate%s: it gives the Shipping Label (+2,000 rep, +50 Favor).'] = '填充 1 个货箱%1：可拿到货运标签（+2,000 声望，+50 恩惠）。',
	["You're Hired!: hand in 3 more stocked Waylaid Crates to %s for +3,000 rep, 25 Favor and a Sealed Journeyman Writ (not in this plan: Favor mode fills crates)."] = '「你被雇用了！」：再向 %1 交 3 个装好的货箱，得 +3,000 声望、25 恩惠和一张封好的委托（不在本次规划内：恩惠模式会填货箱）。',
	['Special Deliveries: +4,000 rep in this plan%s; hand it in to %s.'] = '特别快递：本次规划给 +4,000 声望%1；交给 %2。',
	['Special Deliveries: take it from %s (3 writs: +4,000 rep, 30 Favor, a Sealed Writ).'] = '特别快递：去 %1 接（3 张委托：+4,000 声望、30 恩惠、一张封好的委托）。',
	['Writs first: receipts are sold from Friendly (%s to go).'] = '先做委托：收据从友善开始出售（还差 %1）。',
	['Fill %d crate%s for the Favor.'] = '为恩惠填充 %1 个货箱。',
	['Step 1 of 2: get %s Favor'] = '第 1/2 步：凑 %1 恩惠',
	['Step 2, once you have the Favor: %d empty crates for receipts (+%s rep). Scan again then.'] = '第 2 步（凑到恩惠后）：%1 个空货箱放收据（+%2 声望）。到时再扫描。',
	['Planned: %d writs, %d purchases'] = '已规划：%1 张委托，%2 次购买',
	['Planned: %d crates for %s Favor, %d purchases'] = '已规划：%1 个货箱换 %2 恩惠，%3 次购买',
	['BUY LIST  %s%d to buy, %s'] = '购买清单  %1%2 项，共 %3',
	['BUY LIST  %scrates and bundles: %d to buy, %s'] = '购买清单  货箱与填充物：%2 项，共 %3',
	['Reaches %s today%s.'] = '今天达到%1%2。',
	['Reaches %s %s, with %s Favor: %s in all.'] = '%2达到%1，另加 %3 恩惠，共 %4。',
	['Reaches %s %s: %s in all.'] = '%2达到%1，共 %3。',
	['Today: %s'] = '今天：%1',
	['Short of %s: +%s of %s after the Shipping Label. Each writ is once only now, and these are all the writs up for you. Scan again later, or add crates (the cog).'] = '还差%1：%2 / %3（货运标签之后）。现在每张委托只能做一次，你能做的就这些了。晚些再扫描，或在齿轮里加上货箱。',
	['Short of %s: +%s of %s. Each writ is once only now, and these are all the writs up for you. Scan again later, or add crates (the cog).'] = '还差%1：%2 / %3。现在每张委托只能做一次，你能做的就这些了。晚些再扫描，或在齿轮里加上货箱。',
	['Short of %s %s: +%s of %s after the Shipping Label. A writ is once a day: about %s days.'] = '还差%1（%2）：%3 / %4（货运标签之后）。委托每天只能交一次，大约 %5 天。',
	['Short of %s %s: +%s of %s. A writ is once a day: about %s days.'] = '还差%1（%2）：%3 / %4。委托每天只能交一次，大约 %5 天。',
	['Crates only: the crates up now give +%s of the %s to %s. Scan again later, or allow writs (the cog).'] = '只用货箱：现在挂着的货箱能加 %1 点（共需 %2，目标 %3）。晚些再扫描，或在齿轮里允许委托。',
	['%d, %s Favor'] = '%1，%2 恩惠',
	['%d of your crates need level %d: left out.'] = '你有 %1 个货箱需要 %2 级：已略过。',
	['You hold %s and %s: left off the list.'] = '你已有%1和%2：已从清单中扣除。',
	['%d in your bank: take %s out first.'] = '银行里有 %1：先把 %2 取出来。',
	["Open your %s once to count what's there."] = '打开一次%1，好统计里面的东西。',
	['Above your level (%d): %s. You can still do them, but expect to die a few times.'] = '高于你的等级（%1）：%2。仍然能做，但可能会死几次。',
	['%d writs held: this route, %d min, +%s rep'] = '持有 %1 张委托：本路线 %2 分钟，+%3 声望',
	['%d crates held: this route, %d min, +%s Favor (filled ones; unfilled need their bundle)'] = '持有 %1 个货箱：本路线 %2 分钟，+%3 恩惠（已填的；未填的需要填充物）',
	['Prices from the quick scan (the AH answers in %.1f s; not checking every listing)'] = '价格来自快速扫描（拍卖行每次约 %1 秒；没有逐条检查）',
	['Live prices: every listing of the %d things to buy checked (%d searches)'] = '实时价格：逐条检查了 %1 个待买物品（%2 次搜索）',
	['Live crate prices: %d browses and %d full searches. %s'] = '货箱实时价格：%1 次浏览、%2 次完整搜索。%3',
	['Waypoint set: %s, %s %.1f, %.1f'] = '已设路径点：%1，%2 %3, %4',
	['TomTom waypoint: %s, %s %.1f, %.1f'] = 'TomTom 路径点：%1，%2 %3, %4',
	['%s is at %s %.1f, %.1f (no waypoint addon)'] = '%1 在 %2 %3, %4（没有路径点插件）',
	['You already have %s Favor. Type a higher number to get more.'] = '你已有 %1 恩惠。想要更多就填更大的数字。',
	['Only %s Favor of crates up now (of %s).'] = '现在挂着的货箱只值 %1 恩惠（需要 %2）。',
	['This plan fills %d crates, for the Favor its receipts cost:'] = '本次规划要填 %1 个货箱，用于收据花的恩惠：',
	['Your other %d crates stay empty: they get the receipts. Fill only fills a crate whose items are in your bags, so it fills exactly these.'] = '你另外 %1 个货箱保持空着：它们要放收据。填充只会填你背包里有材料的货箱，所以正好只填这些。',
	['In your bags: %d receipts, %d unfilled crates'] = '背包里：%1 张收据、%2 个空货箱',
	['Bought: %s%s (planned %s, %s%s)'] = '已买：%1%2（计划 %3，%4%5）',
	['Handed in %d%s writs: %s+%s rep'] = '已交 %1%2 张委托：%3+%4 声望',
	['Handed in %d%s: back %s%s (expected %s, %s%s)'] = '已交 %1%2：返还 %3%4（预计 %5，%6%7）',
	['Favor: %s+%d (expected +%d, %s%s%d)'] = '恩惠：%1+%2（预计 +%3，%4%5%6）',
	['%s: click Check price, then Buy (two clicks for a commodity)'] = '%1：先点「查询价格」，再点「购买」（可堆叠物要两次点击）',
	['Ready: %d %s for %s'] = '就绪：%1 %2，共 %3',
	['%s: was %s, now %s each%s'] = '%1：原价 %2，现价每个 %3%4',
	['Check price: %d for ~%s'] = '查询价格：%1 个约 %2',
	['Price up %d%%: '] = '涨价 %1%：',
	['%sBuy 1 for %s (%d to go)'] = '%1购买 1 个，%2（还剩 %3）',
	['%sBuy %d for %s'] = '%1购买 %2 个，%3',
	['Only %d of %d %s up. Skip it, or Scan again.'] = '只挂着 %1/%2 %3。跳过它，或重新扫描。',
	['No %s to buy outright (%d yours, %d bid only). Skip it.'] = '没有能直接买断的%1（你有 %2，只有竞拍 %3）。跳过。',
	['No answer for %s after %d tries (none up?). Skip it, or Scan again.'] = '没有 %1 的回应（试了 %2 次，可能不在架）。跳过，或重新扫描。',
	['Not enough gold for %s'] = '金币不够买%1',
	['%s is meant for level %d and up (you are %d). You can still do it, but expect to die a few times.'] = '%1 区域需要 %2 级（你 %3 级）。仍然能做，但可能会死几次。',
	['you have %s'] = '已有%1',
	['you have %s, %s to get'] = '已有 %1，还差 %2',
	['have %s, %s to get'] = '已有 %1，还差 %2',
	['Fill: %s left'] = '填充：还剩 %1',
	['You hold %s and %s: left off the list. %d in your bank: take %s out first.'] = '你已有%1和%2：已从清单中扣除。银行里还有 %3，先把%4取出来。',
	['%s %s / %s'] = '%1 %2 / %3',
	['The standing with %s you want to reach. No reputation: the plan is only for the Favor number below.'] = '你想达到的 %1 声望档位。选「不刷声望」时，只按下面的恩惠数字规划。',
	['Waypoint: %s'] = '路径点：%1',
	['Puts a waypoint on %s, where the crates are handed in.'] = '在 %1 放一个路径点，那里交货物。',
	['Auto hand-in on: talk to %s and the Sealed crates go in (Shift to skip)'] = '自动交货：开。与 %1 对话就会交封好的货箱（按住 Shift 跳过）',
	['Guide started: %d steps. Follow the waypoint; the small window says what to do'] = '引导开始：%1 步。跟着路径点走，小窗会提示该做什么',
	['Next: %s with %d %s'] = '下一步：%1，用 %2 个%3',
	["Reputation with %s: Craftsman's Writs and Forged Delivery Receipt crates, planned to the standing you want."] = '与 %1 的声望：用工匠委托和伪造的送货收据货箱，规划到你想要的档位。',
	['Waylaid Crates: the cheapest to fill for the Favor you want.'] = '货箱：为你要的商人恩惠，挑最便宜的填充方式。',
	['Shipping Label: use it (click this), then hand it in to %s for +2,000 rep and 50 Favor (in the plan).'] = '货运标签：先使用它（点这里），再交给 %1，得 +2,000 声望和 50 恩惠（已在规划内）。',
	['Shipping Label: it is in your bank. Take it out, use it, and hand it in to %s for +2,000 rep.'] = '货运标签在银行里：取出来、使用，然后交给 %1，得 +2,000 声望。',
	['Shipping Label: it is in your mail. Take it out, use it, and hand it in to %s for +2,000 rep.'] = '货运标签在邮箱里：取出来、使用，然后交给 %1，得 +2,000 声望。',
	['Shipping Label: hand it in to %s for +2,000 rep (in the plan).'] = '货运标签：交给 %1，得 +2,000 声望（已在规划内）。',
	['Shipping Label not done: +2,000 rep and 50 Favor, once (in the plan). The first Waylaid Crate you fill gives it; hand it in to %s'] = '货运标签未完成：+2,000 声望、50 恩惠，仅一次（已在规划内）。你填充的第一个货箱会给它；交给 %1',
	['Back at hand-in, about %s'] = '交付返还约 %1',
	['Sold instead, about %s'] = '改为出售，约 %1',
	['Mailbox, %s'] = '邮箱：%1',
	['%d %s, %d %s (now)'] = '%1 %2，%3 %4（现在）',
	['%d %s, %d %s (%s)'] = '%1 %2，%3 %4（%5）',
	['%d %s, %d %s (not collected yet)'] = '%1 %2，%3 %4（还没取）',
	['Filling %d of yours'] = '要填你的 %1 个货箱',
	['%s (at the cheapest listing, 1s each to post)'] = '%1（按最低挂单价，每件邮寄 1 银）',
	['Writ rules: %s (%s). /writs rules daily, onetime or auto.'] = '委托规则：%1（%2）。/writs rules daily、onetime 或 auto 可切换。',
	['Registered: pick "%s" in RestedXP\'s guide list (%s)'] = '已注册：在 RestedXP 的攻略列表（%2）里选「%1」',
	['Sent to RestedXP: %s'] = '已发送到 RestedXP：%1',
	['RestedXP: %s'] = 'RestedXP：%1',
	['Guide failed: %s'] = '生成攻略失败：%1',
	['No receipt crates in this plan: %s.'] = '本次规划没有收据货箱：%1。',

	-- RestedXP 攻略文本（>> 之后、+ 开头）与引导小窗的步骤文字
	['Hearth to %s'] = '炉石回 %1',
	['Cast Teleport: %s'] = '施放传送：%1',
	['Cast Teleport: %s (a Rune of Teleportation)'] = '施放传送：%1（需要传送符文）',
	['Talk to %s'] = '与 %1 对话',
	['Talk to %s at %s and fly to %s'] = '与 %1 对话（%2），飞往 %3',
	['At %s and fly to %s'] = '在 %1，飞往 %2',
	['Fly to %s'] = '飞往 %1',
	['Take the %s from %s to %s'] = '乘坐%1：%2 → %3',
	['Open the mailbox and take out each writ and its items below, and your Waylaid Crates and their bundles'] = '打开邮箱，取出下面的委托及其所需物品，以及你的货箱和填充物',
	['Open the mailbox and take out each writ and its items below'] = '打开邮箱，取出下面的委托及其所需物品',
	['Open the mailbox and take out your Waylaid Crates and their bundles'] = '打开邮箱，取出你的货箱和填充物',
	["Use the [Craftsman's Writ: %s] to start its quest"] = '使用 [工匠委托：%1] 接取任务',
	["Accept Craftsman's Writ: %s"] = '接受工匠委托：%1',
	["Turn in Craftsman's Writ: %s"] = '交付工匠委托：%1',
	["Turn in Craftsman's Writ: %s (%d)"] = '交付工匠委托：%1（%2 张）',
	['Hand in %s to %s'] = '把 %1 交给 %2',
	['Hand in %s Sealed %s Crate%s (%s), one at a time'] = '交付 %1封好的 %2 货箱%3（%4），一次一个',
	['Hand in every Sealed %s Crate (%s), one at a time'] = '交付所有封好的 %1 货箱（%2），一次一个',
	['Hand in every Sealed %s Crate (%s) you have'] = '交付你手上所有封好的 %1 货箱（%2）',
	['Hand in your Sealed crates to %s'] = '把封好的货箱交给 %1',
	['%s: take out %s'] = '%1：取出%2',
	['%d writs and what they ask for'] = '%1 张委托及其所需物品',
	['%d writ and what they ask for'] = '%1 张委托及其所需物品',
	['Use your Hearthstone (%s)'] = '使用炉石（%1）',
	['Use your Shipping Label and hand it in to %s (2,000 reputation and 50 Favor, once)'] = '使用「货运标签」并交给 %1（+2,000 声望、50 恩惠，仅一次）',
	['Use your Shipping Label and hand it in to %s (2,000 reputation and 50 Favor, once). The first crate you fill gives it'] = '使用「货运标签」并交给 %1（+2,000 声望、50 恩惠，仅一次）。你填充的第一个货箱会给它',
	['Fill %d crates for Favor: %s'] = '为恩惠填充 %1 个货箱：%2',
	['Fill %d crate for Favor: %s'] = '为恩惠填充 %1 个货箱：%2',
	['Fill, on the panel (or your Writs macro), fills exactly these. Your other %d crates stay empty: they get the receipts.'] = '面板上的「填充」（或 Writs 宏）只会填这些。你其余 %1 个货箱保持空着：它们要放收据。',
	['Hand in the %d Sealed crates to %s: the Favor for your receipts'] = '把 %1 个封好的货箱交给 %2：换取收据的恩惠',
	['Hand in the %d Sealed crate to %s: the Favor for your receipts'] = '把 %1 个封好的货箱交给 %2：换取收据的恩惠',
	['Buy %d Forged Delivery Receipts from the Uncertified Scribe (15 Favor each), use one on each empty Waylaid Crate, and hand the crates in to %s'] = '向「无证抄写员」购买 %1 张伪造的送货收据（每张 15 恩惠），给每个空货箱用一张，再把货箱交给 %2',
	['Buy %d Forged Delivery Receipt from the Uncertified Scribe (15 Favor each), use one on each empty Waylaid Crate, and hand the crates in to %s'] = '向「无证抄写员」购买 %1 张伪造的送货收据（每张 15 恩惠），给每个空货箱用一张，再把货箱交给 %2',
	['Receipt, on the panel (or your Writs macro), puts one on each empty crate. 50 reputation each.'] = '面板上的「收据」（或 Writs 宏）会给每个空货箱放一张。每个 50 声望。',
	['Open your coin pouches: your money back! (about %s from %d writs)'] = '打开钱袋：退回你的钱！（约 %1，来自 %2 张委托）',
	['Fill ONLY this 1 crate, for the Shipping Label: %s. Leave your other %d crates EMPTY: they get the receipts'] = '只填充这 1 个货箱，为了拿到货运标签：%1。其余 %2 个货箱保持空着：它们要放收据',
	['Fill ONLY these %d crates, for the Favor your receipts cost: %s. Leave your other %d crates EMPTY: they get the receipts'] = '只填充这 %1 个货箱，为了支付收据所需的恩惠：%2。其余 %3 个货箱保持空着：它们要放收据',
	['Buy %d Forged Delivery Receipts from the Uncertified Scribe at the camp (15 Favor each). Use one on each empty Waylaid Crate (the Receipt button on the panel), then hand the crates in to %s: 50 reputation each'] = '向营地的「无证抄写员」购买 %1 张伪造的送货收据（每张 15 恩惠）。给每个空货箱用一张（面板上的「收据」按钮），再把货箱交给 %2：每个 50 声望',
	['Buy %d Forged Delivery Receipt from the Uncertified Scribe at the camp (15 Favor each). Use one on each empty Waylaid Crate (the Receipt button on the panel), then hand the crates in to %s: 50 reputation each'] = '向营地的「无证抄写员」购买 %1 张伪造的送货收据（每张 15 恩惠）。给每个空货箱用一张（面板上的「收据」按钮），再把货箱交给 %2：每个 50 声望',
	['learnt where %s is handed in: %s %.1f, %.1f (/writs places lists them all)'] = '已记下 %1 的交付点：%2 %3, %4（/writs places 可看全部）',
	["Craftsman's Writs are one-time quests now (%s). Plans use the new reputation (175, 225, 300) and leave out the writs this character has done."] = '工匠委托现在是一次性任务（%1）。规划改用新声望（175 / 225 / 300），并排除这个角色已做过的委托。',
	['  %s (%s): %s'] = '  %1（%2）：%3',
	['press your Writs key (%s) for each next crate: it talks to the hand-in for you.'] = '每交下一个货箱按一次你的 Writs 键（%1）：它会替你对话交付。',
	['start %s, hearth %s (bind "%s"), class %s'] = '起点 %1，炉石 %2（绑定「%3」），职业 %4',
	['plan: level %d, %d writs left out for it'] = '计划：等级 %1，因此略过 %2 张委托',
	['writ rules %s (%s), since writ day %s; You\'re Hired! %s %s, Special Deliveries %s %s'] = '委托规则 %1（%2），自 writ day %3 起；You\'re Hired! %4 %5，Special Deliveries %6 %7',
	['prices: %d writs, %d items (%d known commodity, %d item), scanned %s, full scan %s, %d searches a full scan'] = '价格：%1 张委托、%2 件物品（已知 %3 材料、%4 物品），扫描于 %5，完整扫描 %6，一次完整扫描 %7 次搜索',
	['writs held %d, handed in today %d (%d by the game, %d seen by us), Auctionator %s, TSM %s, RestedXP %s'] = '持有委托 %1，今天已交 %2（游戏标记 %3，我们记录 %4），Auctionator %5，TSM %6，RestedXP %7',
	['plan: need %d, got %d, %d picks, %d plannable, %d done today, today max %d, days needed %s'] = '计划：需要 %1，已有 %2，%3 张入选，%4 张可规划，今天已完成 %5，今日上限 %6，需要 %7 天',
	['buy: %s, line %d of %d, %s'] = '购买：%1，第 %2/%3 行，%4',
	["%s: it's in your mail."] = '%1：已经在邮箱里了。',
	['%s and its fill. Click again for another.'] = '%1 及其填充物。再点一次买下一个。',
	['%s and what it needs'] = '%1 及其所需物品',
	['Open the Auction House to buy %s'] = '去拍卖行买%1',
	["You hold %s and %s: left off the list. Open your %s once to count what's there."] = '你已有%1和%2：已从清单中扣除。打开一次%3，好统计里面的东西。',
	['Asking the price of %s'] = '正在询问 %1 的价格',
	['No price from the AH for %s: click Check price again, or Skip.'] = '拍卖行没有 %1 的价格：再点一次「查询价格」，或跳过。',
	['%s: %d kinds up'] = '%1：挂出 %2 种',
	['%s bought over the plan: %s each (planned %s)'] = '%1 买超了规划：每个 %2（计划 %3）',
	['Scan done: %d writs and %d items priced, %d searches in %d s'] = '扫描完成：%1 张委托、%2 件物品定价，%3 次搜索，用时 %4 秒',
	['Stopped: the Auction House closed (%d of %d done)'] = '已停止：拍卖行关闭（完成 %1/%2）',
	['The game is still loading item names in your language (%d to come). Try Scan again in a moment.'] = '游戏还在加载你语言的物品名（还有 %1 个）。稍等再扫描。',
	['scan: %d no longer up%s'] = '扫描：%1 个已不在架%2',
	['Buy %s: %s'] = '购买%1：%2',
	['needs level %d'] = '需要 %1 级',
	['step %d of %d: %s'] = '第 %1/%2 步：%3',
	['took %d thing%s out of the mail for this step.'] = '已从邮箱取出本步骤要的 %1 件物品。',
	['Route: step %d of %d'] = '路线：第 %1/%2 步',
	['Route: done (%d steps)'] = '路线：完成（共 %1 步）',
	['%d writs for %s: click the icon once for each, then talk once.'] = '%1 张委托给 %2：每张点一次图标，然后对话一次。',
	['None left for your professions. %d are for other professions: click My professions to see them.'] = '你的专业已无可学。另有 %1 个属于其他专业：点「我的专业」查看。',
	['%s%d picked: %s Favor'] = '%1%2 个已选：%3 恩惠',
	['recipes: %d things for Favor seen at this vendor'] = '配方：这家商人有 %1 个恩惠商品',
}

-- 把 format 串编译成 Lua 模式：%s → (.-)，%d → (%d+)，%.1f → 数字，%% → 字面 %
local MAGIC = '([%^%$%(%)%%%.%[%]%+%-%*%?])'
local function compile(tpl)
	local out, i = {}, 1
	while i <= #tpl do
		local c = tpl:sub(i, i)
		if c == '%' then
			local spec = tpl:match('^%%[%d%.]*[dsfg]', i)
			if spec then
				local k = spec:sub(-1)
				if k == 'd' then out[#out + 1] = '(%d+)'
				elseif k == 's' then out[#out + 1] = '(.-)'
				else out[#out + 1] = '([%d%.%-]+)' end
				i = i + #spec
			elseif tpl:sub(i + 1, i + 1) == '%' then
				out[#out + 1] = '%%'; i = i + 2
			else
				out[#out + 1] = '%%'; i = i + 1
			end
		else
			out[#out + 1] = (c:gsub(MAGIC, '%%%1'))
			i = i + 1
		end
	end
	return '^' .. table.concat(out) .. '$'
end

local compiled = {}
for en, zh in pairs(templates) do
	compiled[#compiled + 1] = { en, compile(en), zh }
end
-- 长模板先试，避免短模板抢先匹配
table.sort(compiled, function(a, b) return #a[1] > #b[1] end)

-- 颜色码只在两端：取下来，翻译中间，再原样放回
local function stripColor(s)
	local pre = ''
	local p = s:match('^(|c%x%x%x%x%x%x%x%x)')
	if p then pre = p; s = s:sub(#p + 1) end
	local suf = ''
	if s:sub(-2) == '|r' then suf = '|r'; s = s:sub(1, -3) end
	return pre, s, suf
end

local memo, memoN = {}, 0
-- 捕获值末尾可能挂着颜色码（例如 "Price up 12%: |cffffff00"），翻中间、补回颜色。
local function splitTail(s)
	local tail = s:match('(|c%x%x%x%x%x%x%x%x)$')
	if tail then return s:sub(1, #s - #tail), tail end
	return s, ''
end
local translate
-- 在 s 上查一次：整串 → 模板 → 片段（模板优先，免得 "Writ: X" 这类前缀片段先截断）
local function lookup(s, depth)
	local out = exact[s] or exact[s:upper()]
	if out then return out end
	for _, t in ipairs(compiled) do
		local caps = { s:match(t[2]) }
		if caps[1] ~= nil then
			return (t[3]:gsub('%%(%d)', function(k)
				local v = caps[tonumber(k)]
				if v == nil then return '' end
				if depth < 2 then
					local body, tail = splitTail(v)
					return translate(body, depth + 1) .. tail
				end
				return v
			end))
		end
	end
	for _, p in ipairs(patterns) do
		local r = s:gsub(p[1], p[2])
		if r ~= s then return r end
	end
end
local function split(s, sep)
	local out, i = {}, 1
	while true do
		local a, b = s:find(sep, i, true)
		if not a then out[#out + 1] = s:sub(i); break end
		out[#out + 1] = s:sub(i, a - 1)
		i = b + 1
	end
	return out
end

function translate(s, depth)
	depth = depth or 0
	local hit = memo[s]
	if hit then return hit end
	local out
	if s:find('\n', 1, true) then
		-- 面板把多行说明合成一个字符串再 SetText，逐行翻
		local parts = {}
		for _, line in ipairs(split(s, '\n')) do parts[#parts + 1] = translate(line, depth) end
		out = table.concat(parts, '\n')
	else
		local pre, core, suf = stripColor(s)
		-- nb() 把空格换成不换行空格（U+00A0），匹配前统一回普通空格
		core = core:gsub('\194\160', ' ')
		out = lookup(core, depth)
		if not out then
			-- 句子里的高亮色码（含 RestedXP 的 |cRXP_XXX_）会让整串匹配不上，去掉再试
			local plain = core:gsub('|c%x%x%x%x%x%x%x%x', ''):gsub('|cRXP_%a+_', ''):gsub('|r', '')
			if plain ~= core then out = lookup(plain, depth) end
		end
		if not out and depth < 2 then
			-- "3 writs · +675 rep · …" 和 "… · …  prices 11 min old" 这类拼接行
			for _, sep in ipairs({ ' · ', '  ' }) do
				if core:find(sep, 1, true) then
					local parts = {}
					for _, seg in ipairs(split(core, sep)) do parts[#parts + 1] = translate(seg, depth + 1) end
					out = table.concat(parts, sep)
					break
				end
			end
		end
		out = out or core
		if pre ~= '' or suf ~= '' then
			-- 整句被替换成中文后，若前后都没有颜色码，结尾的 |r 就没有配对了，去掉
			if suf == '|r' and pre == '' and out ~= core and not out:find('|c', 1, true) then suf = '' end
			out = pre .. out .. suf
		end
	end
	if memoN > 4000 then memo, memoN = {}, 0 end
	memo[s], memoN = out, memoN + 1
	return out
end
-- 任何异常都退回原文，绝不让汉化把插件搞坏（例如「secret」字符串）。
local function safeTranslate(s)
	local ok, out = pcall(translate, s)
	if ok and type(out) == 'string' then return out end
	return s
end
ns.T = safeTranslate

-- RestedXP 攻略文本：只翻 ">>" 之后和 "+" 开头的显示行，.goto/.turnin 等指令原样保留。
local function guideLine(line)
	local pre, body = line:match('^(%s*[^>+]-%s*>>)(.*)$')
	if not pre then pre, body = line:match('^(%s*%+)(.*)$') end
	if pre and body and body ~= '' then return pre .. safeTranslate(body) end
	return line
end

local function guideText(text)
	if type(text) ~= 'string' then return text end
	if not text:find('Writs and Favors', 1, true) then return text end
	local out = {}
	for _, line in ipairs(split(text, '\n')) do out[#out + 1] = guideLine(line) end
	return table.concat(out, '\n')
end
ns.GuideText = guideText

-- 攻略有两种注册路径（点按钮、登录时重注册），都经过 RXPGuides.RegisterGuide
local hookedRXP
local function hookRXP()
	local rxp = RXPGuides
	if not (rxp and type(rxp.RegisterGuide) == 'function') or hookedRXP == rxp then return end
	hookedRXP = rxp
	local orig = rxp.RegisterGuide
	rxp.RegisterGuide = function(text, ...) return orig(guideText(text), ...) end
end

-- 工具提示：客户端是中文，提示里出现的英文行基本都来自插件，所以整行替换是安全的。
local function fixEachLine(self)
	local n = self.NumLines and self:NumLines() or 0
	local name = self.GetName and self:GetName()
	if n < 1 or not name then return end
	for i = n, 1, -1 do
		local left = _G[name .. 'TextLeft' .. i]
		local right = _G[name .. 'TextRight' .. i]
		if left then local t = left.GetText and left:GetText(); if t and t ~= '' then pcall(left.SetText, left, safeTranslate(t)) end end
		if right then local t = right.GetText and right:GetText(); if t and t ~= '' then pcall(right.SetText, right, safeTranslate(t)) end end
	end
end

local hookedTip
local function hookTooltip()
	local tip = GameTooltip
	if not (tip and tip.AddLine and hooksecurefunc) or hookedTip == tip then return end
	hookedTip = tip
	hooksecurefunc(tip, 'AddLine', function(self) fixEachLine(self) end)
	if tip.AddDoubleLine then hooksecurefunc(tip, 'AddDoubleLine', function(self) fixEachLine(self) end) end
end

local ev = CreateFrame('Frame')
ev:RegisterEvent('PLAYER_LOGIN')
ev:SetScript('OnEvent', function(self)
	self:UnregisterAllEvents()
	pcall(hookTooltip)
	pcall(hookRXP)
end)
