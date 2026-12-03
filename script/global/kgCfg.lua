-- 游戏功能开关配置
local kgCfg={
    showCGSwitch="a0", 
	fightCompensateS="a1",--战损补偿的开关
	mrthlb="a2",--每日特惠礼包
	expeditionBoxSwitch="a3", -- 远征军优化（远征宝箱）
	allianceGiftSwitch="a4", -- 军团礼包开关
	scriptActionClose="a5", -- 新手引导前置脚本动画关闭
	ydlbSwitch="a6", -- 月度礼包开关
	omegaTeamSwitch="a7", -- 欧米伽小队
	adjExchangeSwitch="a8", -- 副官万能碎片兑换功能开关
	chapterTaskTD="a9", --章节任务塔防开关
	warAirShip="a10", --战争飞艇
	allianceRightEnter = "a11", --主界面右上角军团开关
	allianceRecommonopen = "a12", --军团推荐开关
	towerMission="a14", -- 潜艇巡逻开关
	planeZjgxSwitch="a15", --飞机战机革新开关
	realNameSwitch="a16", -- 实名认证新版开关
	hcgc = "a20", --合成工厂v
	infoStation="a21", -- 卫星情报站开关
	armyFormationSwitch="a22", -- 军阵开关
	crossDrillSwitch="a23", -- 跨服军演
	mrthlb_package="a24", -- 每日特惠礼包打包购买优化
	tenderTechSwitch="a25", -- 补给舰科技开关
	newBestMixer="a26", -- 新版军团融合器 2022年3月
	pirateMerchant="a27", -- 海盗商店
	coordinationSwitch="a28", -- 协同指挥
	dljj = "a29", -- 登录基金
	zjgx_s20Switch="a30", -- 死斗技能开关
	serverSeaWarTeam="a31", -- 海域争霸
	dormitory = "a32", -- 军旅宿舍
	AUProduct = "a34", -- 军装制作
	dailyTask4 = "a35", -- 第四版日常任务开关
	jlxySwitch = "a37", -- 将领学院开关 时间戳（商店第一次刷新的时间）
	warTaleSwitch = "a39", -- 战争传记开关
	mechaSwitch = "a40", -- 灭世机甲开关
	newBindSwitch = "a41", -- 北美新版绑定账号开关
	seadrillwar = "a42", -- 军团演习开关
	deleteAccountSwitch = "a43", -- 删除账号开关
	baseWallSwitch = "a44",      -- 基地围墙开关
	mechaGameSwitch = "a45", -- 机甲领地抢夺玩法
	ttkjSwitch = "a46", -- 天梯科技
	mechaControlSwitch = "a47", -- 机甲控制室和天赋开关
	filterNameSwitch = "a48", -- 昵称过滤开关
	strategyCenter = "a49", -- 战略中心
	dockRefitSwitch = "a50", -- 船坞改造厂开关
	mechaChipSwitch = "a51", -- 机甲芯片改造开关
	roleTitleSwitch = "a52", -- 称号系统
	narrowBattleSwitch = "a53", -- 狭路相逢开启时间戳
	shipFormationSwitch = "a54", -- 舰队编制
	armyUniformUpSwitch = "a55", -- 军装扩展 泰晶聚能
	seMasterUp = "a56", -- 超级装备大师 进化
	tradeWarSwitch = "a57", -- 贸易战(新版贸易护航)
	oldTradeTurnOff = "a58", -- 老版贸易护航关闭开关 时间戳（此开关非空时，则老版贸易护航无法开启新的队列，到底时间戳，则老板护航无法进入）
	zjdaSwitch = "a59", -- 战舰档案
	ybtzSwitch = "a60", -- 佣兵挑战开关
	zjtz="a61", --组件拓展
	spySwitch = "a62", -- 间谍系统
	techPlan="a63", --科技统筹
	asSkinSwitch="a64", -- 飞艇皮肤
	poseidonSwitch = "a65", -- 海神雕像
	cardSwitch="a66", --名片
	acLoadPlist="a67", --活动加载优化
	tacticalColor6="a68", -- 战术组件 传奇品质（彩色）
	killRaceOpt="a69", -- 夺海奇兵优化开关(防止脚本刷分)
	entropySwitch="a70", -- 装扮负熵开关
	baseMoveSwitch="a71", -- 基地搬家装扮开关
	tradeWorldSkinSwitch="a73", -- 贸易世界皮肤开关
	relicSwitch="a72", -- 秘宝开关
	warLandSwitch="a74", -- 战地孤岛开关
}

-- 是否已经初始化开关
G_isInitSwitch = nil

-- 获取开关对应后端key
local function getSwitchKey(str)
	return kgCfg[str]
end

-- 初始化所有开关
function G_initSwitch()
	if G_isInitSwitch == true then
		do return end
	end
	G_isInitSwitch = true
	for k, v in pairs(kgCfg) do
		base[k] = 0
	end
end

-- 移除所有开关
function G_disposeSwitch()
	for k, v in pairs(kgCfg) do
		base[k] = 0
	end
	G_isInitSwitch = nil
end

-- 更新所有开关
function G_updateSwitch(config)
	G_initSwitch()
	if config then
		for k, v in pairs(kgCfg) do
			base[k] = config[v] or 0
		end
    end
end

-- 获取开关的值
function G_getSwitch(key)
	return base[key]
end

-- 判断开关是否开启
function G_checkSwitchOpen(key)
	return G_checkIsSameNumber(base[key], 1)
end