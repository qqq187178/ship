require "luascript/script/game/newguid/superEquipGuideMgr"
require "luascript/script/game/gamemodel/superEquip/superEquipVo"
require "luascript/script/config/gameconfig/superEquipListCfg"
require "luascript/script/config/gameconfig/superEquipCfg"
require "luascript/script/config/gameconfig/sequipMasterCfg"
require "luascript/script/game/gamemodel/superEquip/redEquipVoApi"
require "luascript/script/config/gameconfig/seMasterUpCfg"
-- 超级装备的数据接口
superEquipVoApi={
    init = nil,
    rtime = nil,
    lastGetTs = nil,--上一次获取装备的时间
    getTimes = nil,--已获取装备的次数集合{2,3}--其中2是钻石当天的获取次数  3是稀土当天的获取次数
    -- 当前玩家拥有的超级装备table，里面都是vo，index=1：白装，index=2：绿装，以此类推,
    equipList = nil,
    -- 存储当前已经选择的装备id，index=1：白装，index=2：绿装，以此类推
    tempList = nil,
    guideFlag=nil,--是否已经执行过新手引导
    guideTs = nil,--引导判断时间戳

    tmpEquip = nil, -- 临时存储equip
    stats = nil,--装备出征信息
    battleEquipList = {}, -- 所有已出征的装备
    expeditionDeadEquip = {}, -- 远征军已死亡的装备，不可再用

    attackEquip = nil, -- 出征界面当前选中的装备
    storyEquip = nil, -- 关卡
    defenseEquip = nil, -- 基地防守
    arenaEquip = nil, -- 军事演习
    -- expeditionEquip = nil, -- 远征军
    allianceEquip = nil, -- 旧版军团战
    allianceWar2Equip = nil, --新军团战英雄
    allianceWar2CurEquip = nil, --新军团战当前英雄
    localWarEquip = nil, -- 区域战预设
    localWarCurEquip = nil, -- 区域战当前
    bossbattleEquip = nil,-- 世界boss
    serverWarPersonalEquip = {}, -- 个人跨服战
    serverWarTeamEquip = nil, -- 军团跨服战
    dimensionalWarEquip = nil, -- 异元战场
    worldWarEquip = {}, -- 世界争霸
    alienWeaponEquip={}, -- 异星武器 护航123的超级装备
    alienWeaponRobEquip=nil, -- 异星武器 掠夺的超级装备
    alienWeaponExploreEquip=nil, -- 异星武器 神秘海域的超级装备
    serverWarLocalEquip = {},  --群雄争霸预设军徽
    serverWarLocalCurEquip = {},  --群雄争霸当前军徽

    permitLevel = nil, -- 超级装备开放等级，后端传，后端不传取配置
    acNewYearsEveEquip = nil,
    sirenEquip=nil,
    ac4thEquip=nil,
    
    --装备大师的数据
    seMasterList=nil,
    shopData=nil,--兑换商店每种道具的兑换数据

    oceanExpeditionEquip=nil, -- 远洋出征的超级装备
    medalEquip = nil,--徽章副本的超级装备

    greatRouteEquip=nil, -- 伟大航线的超级装备
    championshipWarPersonalCurEquip=nil, --军团锦标赛个人战军徽或军徽部队
    championshipWarCurEquip=nil, --军团锦标赛军团战军徽或军徽部队

    playChallengeEquip=nil,--47关卡扫荡部队
    playEliteEquip=nil,--48剧情战役扫荡部队
    playExploreEquip=nil,--49装备探索扫荡部队
    playMedalEquip=nil,--50徽章副本扫荡部队
    unionDrillDefenseEquip=nil, -- 53联合军演防守
    peakArenaDefenseEquip=nil, --55 巅峰竞技场 防守
    peakArenaAttackEquip=nil, --56 巅峰竞技场 进攻

    platWarEquip = {},  --平台战超级装备
    defenceEnemyEquip = {}, -- 抵抗叛军超级装备
    resWarEquip={},--资源战超级装备
    planeZjgxEquip=nil,--战机革新死斗防守部队 
    addlimit = {},

    otherEquip = {}, -- 从跨服军演70开始，再添加单一模块不需要添加新代码, 但如果是三支部队互相不可重复的需求，需要修改getEquipCanNotUse()
}

-- 清理
function superEquipVoApi:clear()
    self.stats = nil
    self.battleEquipList = {}
    self.expeditionDeadEquip = {}

    self.tmpEquip = nil

    self.attackEquip = nil
    self.storyEquip = nil
    self.defenseEquip = nil
    self.arenaEquip = nil
    -- self.expeditionEquip = nil
    self.allianceEquip = nil
    self.allianceWar2Equip = nil
    self.allianceWar2CurEquip = nil --新军团战当前英雄
    self.localWarEquip = nil
    self.localWarCurEquip = nil
    self.bossbattleEquip = nil
    self.serverWarPersonalEquip = {}
    self.serverWarTeamEquip = nil
    self.dimensionalWarEquip = nil
    self.worldWarEquip = {}
    self.alienWeaponEquip = {}
    self.alienWeaponExploreEquip = nil
    self.alienWeaponRobEquip = nil
    self.serverWarLocalEquip = {}
    self.serverWarLocalCurEquip = {}

    self.init = nil
    self.rtime = nil
    self.lastGetTs = nil
    self.getTimes = nil
    self.guideFlag = nil
    self.guideTs = nil
    self.equipList = { {},{},{},{},{},{} }
    self.tempList = { {},{},{},{},{},{} }

    self.seMasterList = nil
    self.shopData = nil

    self.permitLevel = nil 
	self.oceanExpeditionEquip=nil -- 远洋出征的飞机
    self.medalEquip = nil
    self.sirenEquip = nil
    self.ac4thEquip = nil

    self.greatRouteEquip = nil 
    self.championshipWarPersonalCurEquip=nil
    self.championshipWarCurEquip=nil

    self.playChallengeEquip=nil--47关卡扫荡部队
    self.playEliteEquip=nil--48剧情战役扫荡部队
    self.playExploreEquip=nil--49装备探索扫荡部队
    self.playMedalEquip=nil
    self.unionDrillDefenseEquip=nil
    self.peakArenaDefenseEquip=nil
    self.peakArenaAttackEquip=nil

    self.platWarEquip = {}  --平台战超级装备
    self.defenceEnemyEquip = {} -- 抵抗叛军超级装备
    self.resWarEquip={}
    self.planeZjgxEquip=nil --战机革新死斗防守部队 
    self.addlimit = {}

    self.otherEquip = {}
end

-- 初始化数据
function superEquipVoApi:initData(seData)
    -- 只有第一次才执行
    if self.init==nil then
        -- print("初始化数据：")
        self:getGuideFlag()
        self.guideTs = base.serverTime
        self.lastGetTs = {0,0}
        self.getTimes = {0,0}
        self.equipList = { {},{},{},{},{},{} }
        self.tempList = { {},{},{},{},{},{} }
    end
    
    if seData then
        if seData.sequip then
            self.equipList = { {},{},{},{},{},{} }
            local cfg
            for k,v in pairs(seData.sequip) do
                cfg = self:getEquipCfgById(k)
                local vo = superEquipVo:new()
                vo:initWithData(k,v[1])
                table.insert(self.equipList[cfg.color],vo)
            end
            -- 红色超级装备
            if seData.requip then
                for k,v in pairs(seData.requip) do
                    local vo = superEquipVo:new()
                    vo:initWithData(k,1,true,v)
                    table.insert(self.equipList[6],vo)
                end
            end
            -- 装备科技
            if seData.tech then
                redEquipVoApi:refreshEquipTech(seData.tech)
            end
            -- 装备科技技能
            if seData.tskills then
                redEquipVoApi:refreshEquipTechSkill(seData.tskills)
            end
            -- 科技树解锁
            if seData.tlock then
                redEquipVoApi:refreshEquipTreeLock(seData.tlock)
            end
            -- 科技树解锁
            if seData.tslock then
                redEquipVoApi:refreshEquipTreeSkillLock(seData.tslock)
            end
        end
        self:updateMasterData(seData.smaster)
        self:updateShopData(seData.sshop)
        self:updateWashData(seData.xtimes)
        
        if seData.info then
            if seData.info.gold then
                self.lastGetTs[1] = seData.info.gold[1]
                self.getTimes[1] = seData.info.gold[2]
            end
            if seData.info.r5 then
                self.lastGetTs[2] = seData.info.r5[1]
                self.getTimes[2] = seData.info.r5[2]
            end
            if seData.info.gems then
                self:setRefreshTime(G_getWeeTs(base.serverTime+86400))
            end
            if seData.info.olvl then
                self.permitLevel = tonumber(seData.info.olvl)
            end
            if seData.info.addlimit then
                self.addlimit = seData.info.addlimit
            end
            -- print("初始化装备获取数据：",self.getTimes[1],self.getTimes[2],self.lastGetTs[1],self.lastGetTs[2])
        end

        if seData.lottery then
            redEquipVoApi:initLotteryTimes(seData.lottery)
        end

        if seData.stats then
            self.stats=seData.stats
            -- 出征列表
            local battleTb = seData.stats
            -- 装备配
            local equipCfg

            -- 基地防守
            if battleTb.d then
                -- 设置超级装备
                self:setBattleEquip(1,battleTb.d[1])
            end

            -- 出征
            if battleTb.a then
                self:clearBattleEquipList()
                --添加出征数量
                for k,v in pairs(battleTb.a) do
                    -- 加到出征队列
                    self:addBattleEquipNum(v)
                    -- 同步异星武器护航队列的装备信息
                    if k=="aweapon1" then
                        self:setBattleEquip(35,v)
                    elseif k=="aweapon2" then
                        self:setBattleEquip(36,v)
                    elseif k=="aweapon3" then
                        self:setBattleEquip(37,v)
                    end
                end
            end

            -- 军事演习
            if battleTb.m then
                -- -- 设置超级装备
                self:setBattleEquip(5,battleTb.m[1])
            end

            -- 战机革新死斗防守
            if battleTb.z then
                planeZjgxVoApi:setDefenseTroopsInfo({equip=battleTb.z[1]})
            end
        end
        -- 同步超级装备技能出战情况
        if seData.skstats then
            redEquipVoApi:syncEquipTreeSkill(seData.skstats)
        end
    end
    self.init = true
end

--~~~~~~~~~~~~~~~~~~~~~~~~下面是装备新手引导的代码~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- 装备新手引导到了第几步
-- 0是未开始引导
function superEquipVoApi:getGuideFlag()
	if(self.guideFlag==nil)then
	    local dataKey="superEquipGuide@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
        local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
        if(localData~=nil and localData~="")then
            self.guideFlag=tonumber(localData)
        else
            self.guideFlag=0
        end
	end
	return self.guideFlag
end

--执行完新手引导后设置标志
function superEquipVoApi:setGuideFlag()
	self.guideFlag=1
    local dataKey="superEquipGuide@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    CCUserDefault:sharedUserDefault():setStringForKey(dataKey,self.guideFlag)
    CCUserDefault:sharedUserDefault():flush()
end
--~~~~~~~~~~~~~~~~~~~~~~~~下面是装备抽取的代码~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--获取装备获取数量的配置
function superEquipVoApi:getEquipNumCfg(isRed)
    require "luascript/script/config/gameconfig/superEquipCfg"
    if isRed==true then
    	return superEquipCfg.equipGetNumCfg2
    else
        return superEquipCfg.equipGetNumCfg
    end
end
--获取装备需要消耗的钻石或稀土(getType 获取消耗方式 1 钻石  2 稀土；index 第几个连抽)
function superEquipVoApi:getEquipCost(getType,index)
	local num = self:getEquipNumCfg()[getType][index]
    if self.lastGetTs[getType] > 0 and G_getWeeTs(base.serverTime) > G_getWeeTs(self.lastGetTs[getType]) then
        print("重置了~~~~~",getType)
        self.getTimes[getType] = 0--当前的领取次数重置
    end
    
	local cfg
    if getType == 1 then
        cfg = superEquipCfg.goldCost --钻石的抽取消耗
    elseif getType == 2 then
        cfg = superEquipCfg.r5cost --稀土的抽取消耗
    end
    local maxTimesCfg = SizeOfTable(cfg)
	local times = self.getTimes[getType]
	local cost = 0
	local addCost= 0
	for i=1,num do
		if (times+i) > maxTimesCfg then
			addCost = cfg[maxTimesCfg]
		else
			addCost = cfg[times+i]
		end	
		cost = cost + addCost
	end

    if getType==2 then
        --b27装备科研所资源抽奖消耗降低x%（消耗类）
        local addValue=G_addBuff("b27") or 0
        cost=math.ceil(cost*(1-addValue))
    end

	--print("抽取装备消耗： ", getType,times, index,num,cost)
	return cost
end

function superEquipVoApi:checkIfHadFreeCost()
    if self:getEquipCost(1,1) == 0 or self:getEquipCost(2,1) == 0 then
        return true
    end
    return false
end

function superEquipVoApi:afterGetRefresh(getData,num)
    local equipCfg
    local refreshColor = {0,0,0,0,0,0}--刷新列表
    for k,v in pairs(getData) do
        if v.type == "se" then
            equipCfg = self:getEquipCfgById(v.key)
            if equipCfg and equipCfg.color then
                local had = false
                for km,vm in pairs(self.equipList[equipCfg.color]) do
                    -- print("vm: ", vm.id, v.key)
                    if vm and vm.id == v.key then
                        vm:addNum(v.num)--添加数量
                        had = true
                    end
                end
                if had == false then
                    local vo = superEquipVo:new()
                    vo:initWithData(v.key,v.num)
                    table.insert(self.equipList[equipCfg.color],vo)
                end
                if equipCfg.color < 3 then
                    refreshColor[2] = 1
                else
                    refreshColor[equipCfg.color] = 1
                end
            end
        end
    end
    eventDispatcher:dispatchEvent("superEquip.data.refresh",refreshColor)
end

--获取装备后刷新对应的数据(getType 获取消耗方式 1 钻石  2 稀土；index 第几个连抽)
function superEquipVoApi:afterGetEquip(getData,getType,index)
	local num = self:getEquipNumCfg()[getType][index]
	if getData ~= nil and (getType == 1 or getType == 2) and num > 0 then
		self.lastGetTs[getType] = base.serverTime
        -- print("self.getTimes[getType]1: ", self.getTimes[getType], getType)
		self.getTimes[getType] = self.getTimes[getType] + num
        -- print("self.getTimes[getType]: ", self.getTimes[getType], getType)
        self:afterGetRefresh(getData,num)
	end
end

function superEquipVoApi:addSuperEquip(key,num)
    local equipCfg
    local refreshColor = {0,0,0,0,0}--刷新列表
    equipCfg = self:getEquipCfgById(key)
    --G_dayin(equipCfg)
    if equipCfg and equipCfg.color then
        local had = false
        for km,vm in pairs(self.equipList[equipCfg.color]) do
            if vm and vm.id == key then
                vm:addNum(num)--添加数量
                had = true
            end
        end
        if had == false then
            local vo = superEquipVo:new()
            vo:initWithData(key,num)
            table.insert(self.equipList[equipCfg.color],vo)
        end
        if equipCfg.color < 3 then
            refreshColor[2] = 1
        else
            refreshColor[equipCfg.color] = 1
        end
    end
    eventDispatcher:dispatchEvent("superEquip.data.refresh",refreshColor)
end

function superEquipVoApi:getBagNumForItem(key)
    local equipCfg = self:getEquipCfgById(key)
    if equipCfg and equipCfg.color then
        local had = false
        for km,vm in pairs(self.equipList[equipCfg.color]) do
            if vm and vm.id == key then
                return vm.num
            end
        end
    end
    return 0
end

--~~~~~~~~~~~~~~~~~~~~~~~~下面是装备分类获取的代码~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--通过技能id 获取技能配置
function superEquipVoApi:getEquipSkillCfgById(kId)
    return superEquipListCfg.skillCfg[kId]
end

--通过技能id 获取技能配置
function superEquipVoApi:getEquipSkillValueByLv(kId,kLv)
    return superEquipListCfg.skillCfg[kId]["value"..kLv]
end

function superEquipVoApi:getEquipSkillNameById(kId,kLv)
    local cfg = self:getEquipSkillCfgById(kId)
    return getlocal("superEquip_skillName_s"..cfg.stype).." "..G_LV()..kLv
end

function superEquipVoApi:getEquipSkillDesById(kId,kLv)
    local valueTb = {}
    local skillCfg = superEquipListCfg.skillCfg[kId]
    if skillCfg then
        if skillCfg.stype == 305 or skillCfg.stype == 2 then
            valueTb = skillCfg["value"..kLv]
        elseif skillCfg.stype==4 or skillCfg.stype==5 or skillCfg.stype == 8 then
            local cfg=skillCfg["value"..math.floor(kLv)]
            valueTb[1]=cfg[1]*100
            valueTb[2]=cfg[2]
        elseif skillCfg.stype==9 then
            for k,v in pairs(skillCfg["value"..math.floor(kLv)]) do
                if k == 4 then
                    valueTb[k]=v
                else
                    valueTb[k]=v * 100
                end
            end
        elseif skillCfg.stype==11 then
            for k,v in pairs(skillCfg["value"..math.floor(kLv)]) do
                if k == 1 then
                    valueTb[k]=v
                else
                    valueTb[k]=v * 100
                end
            end
        elseif skillCfg.stype==12 then
            for k,v in pairs(skillCfg["value"..math.floor(kLv)]) do
                if k == 1 or k == 4 or k == 5 then
                    valueTb[k]=v
                else
                    valueTb[k]=v * 100
                end
            end
        elseif skillCfg.stype==13 then
            for k,v in pairs(skillCfg["value"..math.floor(kLv)]) do
                if k == 2 or k == 3 then
                    valueTb[k]=v
                else
                    valueTb[k]=v * 100
                end
            end
        elseif skillCfg.stype==14 then
            for k,v in pairs(skillCfg["value"..math.floor(kLv)]) do
                if k == 3 then
                    valueTb[k]=v
                else
                    valueTb[k]=v * 100
                end
            end
        else
            for k,v in pairs(skillCfg["value"..math.floor(kLv)]) do
                valueTb[k]=v * 100
            end
        end
    end
    return getlocal("superEquip_skillDes_s"..skillCfg.stype,valueTb),(valueTb[1] or 0)
end

--eId 装备id
function superEquipVoApi:getEquipCfgById(eId,equipVo)
    local cfg = superEquipListCfg.equipListCfg[eId]
    local redVo
    if cfg==nil then -- 查找红色装备详细配置
        cfg,redVo = redEquipVoApi:getRedEquipCfgByRed(eId,equipVo)
    end
    if cfg then
        cfg.id = eId
    end
    return cfg,redVo
end

--color 品阶  根据品阶返回集合(显示用，需要过滤掉升级要用的；装备大师不在图鉴中显示)
function superEquipVoApi:getEquipCfgByColor(color)
    local colorTb = {}
    if color<=5 then
        for k,v in pairs(superEquipListCfg.equipListCfg) do
            if v and v.color == color and (v.lv == nil or v.lv == 0) and (v.master == nil) then
                v.id = k
                table.insert(colorTb,v)
            end
        end
    else
        for k,v in pairs(redEquipCfg.redSe) do
            local cfg = redEquipVoApi:getRedEquipCfgByRed(k)
            cfg.id = k
            table.insert(colorTb,cfg)
        end
    end
    return colorTb
end

--获得白装+绿装配置
function superEquipVoApi:getEquipCfgWhiteAndGreenColor(bType)
	local cfg = self:getEquipCfgByColor(2,bType)
	local whiteCfg = self:getEquipCfgByColor(1,bType)--绿装放在上面
	for k,v in pairs(whiteCfg) do
		table.insert(cfg,v)
	end
	return cfg
end

--展示用的装备属性列表，按照一定的顺序显示
function superEquipVoApi:getEquipAttUpForShow(attupCfg)
    local showAtt = {}

    if attupCfg.first then -- 先手值
        table.insert(showAtt,{"first",attupCfg.first})
    end

    if attupCfg.troopsAdd then -- 带兵量
        table.insert(showAtt,{"troopsAdd",attupCfg.troopsAdd})
    end

    if attupCfg.add then -- 带兵量
        table.insert(showAtt,{"troopsAdd",attupCfg.add})
    end

    if attupCfg.dmg then -- 攻击
        table.insert(showAtt,{"dmg",attupCfg.dmg})
    end

    if attupCfg.hp then -- 血量
        table.insert(showAtt,{"hp",attupCfg.hp})
    end

    if attupCfg.maxhp then -- 血量
        table.insert(showAtt,{"hp",attupCfg.maxhp})
    end
    
    if attupCfg.accuracy then -- 命中
        table.insert(showAtt,{"accuracy",attupCfg.accuracy})
    end

    if attupCfg.evade then -- 闪避
        table.insert(showAtt,{"evade",attupCfg.evade})
    end
    
    if attupCfg.crit then -- 暴击
        table.insert(showAtt,{"crit",attupCfg.crit})
    end

    if attupCfg.anticrit then -- 装甲
        table.insert(showAtt,{"anticrit",attupCfg.anticrit})
    end

    if attupCfg.arp then -- 击破
        table.insert(showAtt,{"arp",attupCfg.arp})
    end

    if attupCfg.armor then -- 防护
        table.insert(showAtt,{"armor",attupCfg.armor})
    end

    if attupCfg.critDmg then -- 爆伤
        table.insert(showAtt,{"critDmg",attupCfg.critDmg})
    end

    if attupCfg.decritDmg then -- 韧性
        table.insert(showAtt,{"decritDmg",attupCfg.decritDmg})
    end

    if attupCfg.dmgIndirect then -- 伤害
        table.insert(showAtt,{"dmgIndirect",attupCfg.dmgIndirect})
    end

    if attupCfg.hpTotal then -- 总血量
        table.insert(showAtt,{"hpTotal",attupCfg.hpTotal})
    end

    if attupCfg.restrain then -- 舰船克制关系
        table.insert(showAtt,{"restrain",attupCfg.restrain})
    end

    if attupCfg.seaUp then -- 海域效果提升
        table.insert(showAtt,{"seaUp",attupCfg.seaUp})
    end

    if attupCfg.moveSpeed then -- 行军速度
        table.insert(showAtt,{"moveSpeed",attupCfg.moveSpeed})
    end

    if attupCfg.madeSpeed then -- 资源生产速度
        table.insert(showAtt,{"madeSpeed",attupCfg.madeSpeed})
    end

    if attupCfg.colloctSpeed then -- 采集速度
        table.insert(showAtt,{"colloctSpeed",attupCfg.colloctSpeed})
    end

    if attupCfg.capacityBonus then -- 载重量
        table.insert(showAtt,{"capacityBonus",attupCfg.capacityBonus})
    end

    if attupCfg.buildSpeed then -- 建筑速度
        table.insert(showAtt,{"buildSpeed",attupCfg.buildSpeed})
    end

    if attupCfg.studySpeed then -- 科研速度
        table.insert(showAtt,{"studySpeed",attupCfg.studySpeed})
    end

    if attupCfg.medalOutput then -- 战地孤岛军章产出
        table.insert(showAtt,{"medalOutput",attupCfg.medalOutput})
    end

    if attupCfg.medalCapacity then -- 战地孤岛军章容量
        table.insert(showAtt,{"medalCapacity",attupCfg.medalCapacity})
    end

    return showAtt
end

-- 获取当前拥有的所有超级装备
function superEquipVoApi:getEquipList()
    return self.equipList
end

--装备的总个数
function superEquipVoApi:getEquipTotalNum()
    local totalNum = 0
    for k,v in pairs(self.equipList) do
        totalNum = totalNum +SizeOfTable(v)
    end
    return totalNum
end

--是否有超级装备或大师(派兵出战时用)
function superEquipVoApi:checkIfHadEquip()
    if base.superEquipSwitch==1 then
        if self.equipList then
            for k,v in pairs(self.equipList) do
                if v and SizeOfTable(v) > 0 then
                    return true
                end
            end
        end
        if self:checkIfMasterIsOpen() == true then
            if self.seMasterList and SizeOfTable(self.seMasterList) > 0 then
                return true
            end
        end
    end
    return false
end

--根据color（1白装 2绿装 3蓝色 4紫色 5橙色 6红色）装备类型获取相应的装备集合
function superEquipVoApi:getEquipListByColor(color,bType,masterId)
    local cloneTb = G_clone(self.equipList[color])
    if bType then
        local listTb={}
        local equipCfg,num,battleNum,typeTb,usedNum
        for k,v in pairs(cloneTb) do
            equipCfg = self:getEquipCfgById(v.id)
            local canUse,canUseNum = self:checkEquipCanUse(bType,v.id)
            if equipCfg.etype==1 and canUse==true then
                v.num = canUseNum
                table.insert(listTb,v)
            end
        end
        return listTb 
    elseif masterId then--待装配的大师
        local masterData = self:getSEMasterData(masterId)
        if masterData == nil then
            return {}
        end
        local listTb={}
        local equipCfg,num,battleNum,typeTb,usedNum
        for k,v in pairs(cloneTb) do
            equipCfg = self:getEquipCfgById(v.id)
            if equipCfg.etype==1 and v:getFreeNum() > 0 then
                local canUse2 = true
                local skillCfg
                if equipCfg.skill then
                    skillCfg = self:getEquipSkillCfgById(equipCfg.skill[1])
                end
                local baseEquipId = Split(v.id,"_")[1]
                if equipCfg.color==6 then
                    baseEquipId = Split(v.orangeKey,"_")[1]
                end
                for km,vm in pairs(masterData.posTb) do
                    if vm and vm ~= 0 then
                        if Split(vm,"_")[1] == baseEquipId then--同一装备大师不可装配相同（等级不同也算）的超级装备
                            canUse2 = false
                        elseif skillCfg then
                            local eCfg = self:getEquipCfgById(vm)
                            if eCfg and eCfg.skill then
                                local sCfg = self:getEquipSkillCfgById(eCfg.skill[1])
                                if skillCfg.stype == sCfg.stype then--也不可装配拥有同一类型技能的超级装备
                                    canUse2 = false
                                end
                            end
                        end
                    end
                end
                if canUse2 == true then
                    v.num = v:getFreeNum()
                    table.insert(listTb,v)
                end
            end
        end
        return listTb
    else
        return cloneTb
    end
end

--获得白装+绿装
function superEquipVoApi:getEquipListWhiteAndGreenColor(bType,masterId)
	local greenList = self:getEquipListByColor(2,bType,masterId)
    local whiteList = self:getEquipListByColor(1,bType,masterId)
    for k,v in pairs(whiteList) do
        table.insert(greenList,v)
    end
    return greenList
end

function superEquipVoApi:clearTempEquip(color)
    self.tempList[color] = {}
end

-- 选择一件装备后，添加id到已选择列表内（装备进阶）
function superEquipVoApi:addTempEquip(color,id)
    if SizeOfTable(self.tempList[color])<6 then
        table.insert(self.tempList[color],id)
    end
end

-- 取消选择一件装备后，从已选择列表内移除id（装备进阶）
function superEquipVoApi:deleteTempEquip(color,id)
    for k,v in pairs(self.tempList[color]) do
        if v==id then
            table.remove(self.tempList[color],k)
            do return end
        end
    end
end

-- 获取超级装备的临时表 里面存储的是id
function superEquipVoApi:getTempList(color)
    return self.tempList[color]
end

-- 整理超级装备列表，格式为 elist={ "e1"=2, "e2"=10, } (用于进阶)
function superEquipVoApi:formatEquipList(tb)
    local elist = {}
    for k,v in pairs(tb) do
        if elist[v]==nil then
            elist[v] = 1
        else
            elist[v] = elist[v] + 1
        end
    end
    return elist
end

-- 获取color品级临时表里的元素个数
function superEquipVoApi:getSelectNum(color)
    return SizeOfTable(self.tempList[color])
end

-- 获取当前可选择的装备列表
function superEquipVoApi:getTempSelectList(color,checkBattle)
    local retTb = G_clone(self.equipList[color])
    local temp = self:getTempList(color)
    local equipCfg
    if checkBattle==true then
        for k,v in pairs(retTb) do
            equipCfg = self:getEquipCfgById(v.id)
            if equipCfg.lv==0 then
                retTb[k].num = retTb[k]:getFreeNum()
            end
        end
    end
    -- 有已经被选择的装备，需要移除
    if self:getSelectNum(color)>0 then
        for k,v in pairs(retTb) do
            equipCfg = self:getEquipCfgById(v.id)
            if equipCfg.lv==0 then
                for i,j in pairs(temp) do
                    if j==v.id then
                        retTb[k].num = retTb[k].num - 1
                    end
                end
            else
                retTb[k].num = 0
            end
        end
    else
        for k,v in pairs(retTb) do
            equipCfg = self:getEquipCfgById(v.id)
            if equipCfg.lv>0 then
                retTb[k].num = 0
            end
        end
    end
    return retTb
end

-- 自动选择6件装备的的算法，根据数量及技能提取
function superEquipVoApi:autoSelectEquip(color)
    
    local selectNum = self:getSelectNum(color) -- 已经选择装备的数量
    local haveEquip -- 当前可选择的装备
    if selectNum>0 then
        haveEquip = self:getTempSelectList(color) -- 移除掉已经选择的装备的所有装备
    else
        haveEquip = G_clone(self.equipList[color]) -- 当前品阶可选择的所有装备
    end
    local haveNum = SizeOfTable(haveEquip) -- 当前可选择的装备种数
    local retTb = {} -- 已经选择的装备id存储在这个table
    local sum = 6 - selectNum -- 需要选择的总数
    if sum==0 then
        return retTb
    end
    local equipCfg -- 配置
    local canUseNum = 0 -- 符合要求的装备种数（等级为0的）
    local oneEquipNum = 0 -- 符合要求的数量不足2（<=1）的装备种数
    local equipNum = 0 -- 此装备可用数量，减去出征装备的数量
    for k,v in pairs(haveEquip) do
        equipCfg = self:getEquipCfgById(v.id)
        if equipCfg.lv==0 then
            equipNum = v:getFreeNum()
            if equipNum>1 then
                for i=1,equipNum-1 do
                    table.insert(retTb,v.id)
                    haveEquip[k].num = haveEquip[k].num - 1
                    sum = sum - 1
                    if sum==0 then
                        return retTb
                    end
                end
                canUseNum = canUseNum + 1
                if haveEquip[k].num<=1 then
                    oneEquipNum = oneEquipNum + 1
                end
            end
        end
    end
    -- 如果符合要求的装备各自的数量都不足2,都是1或0了,没办法了,只能杀鸡取卵了
    if oneEquipNum<=canUseNum then
        for k,v in pairs(haveEquip) do
            equipCfg = self:getEquipCfgById(v.id)
            if equipCfg.lv==0 then
                equipNum = v:getFreeNum()
                if equipNum>0 then
                    table.insert(retTb,v.id)
                    haveEquip[k].num = haveEquip[k].num - 1
                    sum = sum - 1
                    if sum==0 then
                        return retTb
                    end
                end
            end
        end
    end
    return retTb
end

-- 一键进阶
function superEquipVoApi:getOneKeyEquip(color)
    local haveEquip = G_clone(self.equipList[color]) -- 当前品阶可选择的所有装备
    local haveNum = 0 -- 当前可选择的装备数
    local equipCfg
    for k,v in pairs(haveEquip) do
        equipCfg = self:getEquipCfgById(v.id)
        if equipCfg.lv==0 then
            haveNum = haveNum + v:getFreeNum()
        end
    end
    local findNum = haveNum - (haveNum%6) -- 需要找到多少装备
    local retTb = {} -- 已经选择的装备id存储在这个table
    if findNum<6 then
        return retTb
    end
    local sum = 0 -- 需要选择的总数
    local equipNum = 0 -- 此装备可用数量，减去出征装备的数量
    for k,v in pairs(haveEquip) do
        equipCfg = self:getEquipCfgById(v.id)
        if equipCfg.lv==0 then
            equipNum = v:getFreeNum()
            if equipNum>0 then
                for i=1,equipNum do
                    table.insert(retTb,v.id)
                    haveEquip[k].num = haveEquip[k].num - 1
                    sum = sum + 1
                    if sum==findNum then
                        return retTb
                    end
                end
            end
        end
    end
    return retTb
end

-- 获取装备名字
function superEquipVoApi:getEquipName(id,equipVo)
    if id~=nil then
        if self:checkIfIsMasterById(id) == false then
            local nameStr = ""
            local iconId = id
            local equipCfg = self:getEquipCfgById(id)
            local equipLv = equipCfg==nil and 0 or (equipCfg.lv or 0)
            nameStr = getlocal("superEquip_name_"..self:getEquipIconId(id))
            if equipVo and equipVo.orangeKey then
                local orangeCfg = self:getEquipCfgById(equipVo.orangeKey)
                equipLv = orangeCfg.lv
            end
            if equipLv>0 then
                nameStr = nameStr.."+"..equipLv
            end
            return nameStr
        else
            local masterData = self:getSEMasterData(id)
            if masterData and masterData.type then
                return getlocal("superEquip_name_"..masterData.type)
            end
        end
    end
    return ""
end

--获取装备对应的Vo
function superEquipVoApi:getEquipVoByIdAndColor(eId,color)
    if color == nil then
        color = self:getEquipCfgById(eId).color
    end
	local list = self:getEquipListByColor(color)
	for k,v in pairs(list) do
		if v and v.id == eId then
            return v
		end
	end
	return nil
end

--获取装备对应的等级最大的Vo
function superEquipVoApi:getEquipVoMaxLvByIdAndColor(eId,color)
    if color>5 then
        local vo = redEquipVoApi:checkHasEquip(eId)
        return vo
    end
    local eCfg = self:getEquipCfgById(eId)
    if color == nil then
        color = eCfg.color
    end
    local list = self:getEquipListByColor(color)
    if eCfg.etype == 1 then--武器有等级，取等级最大的
        local selectVo
        local selectLv = 0
        
        local firstEid = eId
        local start = string.find(eId,"_")
        if start and start>1 then
            firstEid = string.sub(firstEid,1,start-1)
        end
        
        local tEid,tStart
        for k,v in pairs(list) do
            tEid = v.id
            tStart = string.find(tEid,"_")
            if tStart and tStart>1 then
                tEid = string.sub(tEid,1,tStart-1)
            end
            if v and tEid == firstEid then
                local cfg = self:getEquipCfgById(v.id)
                if selectVo == nil or cfg.lv > selectLv then
                    selectVo = v
                    selectLv = cfg.lv
                end
            end
        end
        return selectVo
    else--装置没有等级
        for k,v in pairs(list) do
            if v and v.id == eId then
                return v
            end
        end
    end
    return nil
end

-- 获取装备icon
-- id：装备id
-- callback：回调方法
-- bgTag:背景的tag
-- num 装备的数量（nil 不显示数量）
-- strong 装备的强度（nil 不显示强度）
function superEquipVoApi:getEquipIcon(id,callback,bgTag,num,strong,color,iconBgName,operatType,equipVo,noAction,noColor)
    -- 装备配置
    -- print("getEquipIcon: ", id)
    local equipCfg = self:getEquipCfgById(id,equipVo)
    local function clickCallBack(object,fn,tag)
        if callback ~= nil then
           callback(tag)
        end
    end
    local bgName = "superEquipIconBg1.png"
    if equipCfg then
        bgName = "superEquipIconBg"..equipCfg.color..".png"
    end
    if iconBgName then
        bgName = iconBgName
    end
    local iconBg = LuaCCSprite:createWithSpriteFrameName(bgName,clickCallBack)
    iconBg:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2))
    if bgTag then
        iconBg:setTag(bgTag)
    end

    -- 红色装备添加特效
    if equipCfg.color and equipCfg.color>=6 then
        if noAction==true then
        else
            redEquipVoApi:addRedEquipAction(iconBg)
        end
    end
    local iconId = self:getEquipIconId(id)
    -- id是真实id，iconId是等级为0时的id，用于查找icon和name，因为升级之后icon和name不改变
    local iconName = iconId==nil and "superEquip_advance_unknow.png" or "superEquip_icon_"..iconId..".png"
    -- print("iconName: ", iconName, id)
    -- 装备的icon
    local icon = CCSprite:createWithSpriteFrameName(iconName)
    if icon == nil then
        icon =  CCSprite:createWithSpriteFrameName("superEquip_advance_unknow.png")
    end
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2+20))
    icon:setTag(10901)
    iconBg:addChild(icon)



    -- 文字大小
    local nameFontSize = G_getLS(20,16)
    
    -- 装备数量
    if num and equipCfg.color<6 then
        local ownStr = ""
        if operatType==3 then
            ownStr = getlocal("superEquip_can_use_equip",{num})
        else
            ownStr = getlocal("superEquip_infoOwn",{num})
        end
        local ownLb = GetTTFLabel(ownStr,G_t6)
        ownLb:setAnchorPoint(ccp(0,1))
        ownLb:setPosition(ccp(10, iconBg:getContentSize().height - 5))
        ownLb:setTag(10902)
        iconBg:addChild(ownLb)
    end

    -- 装备强度
    local strongLb
    if strong then
        strongLb = GetTTFLabel(getlocal("superEquip_infoStrong",{strong}),nameFontSize)
        strongLb:setAnchorPoint(ccp(0.5,0))
        strongLb:setPosition(ccp(iconBg:getContentSize().width/2, 6))
        strongLb:setTag(10903)
        iconBg:addChild(strongLb)
        -- strongLb:setColor(G_ColorRed)
    end
    
    -- 装备名称
    local nameStr = self:getEquipName(id,equipVo)

    -- 装备名称
    local equipNameLb = GetTTFLabelWrap(nameStr,nameFontSize,CCSizeMake(190,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local equipNameY
    if strongLb then
        equipNameY = 15 + strongLb:getContentSize().height + equipNameLb:getContentSize().height/2
    else
        equipNameY = 10 + equipNameLb:getContentSize().height/2
    end
    -- if G_isIOS()==false then
        equipNameY = equipNameY - 8
    -- end
    equipNameLb:setAnchorPoint(ccp(0.5,0.5))
    equipNameLb:setPosition(ccp(iconBg:getContentSize().width/2,equipNameY))
    equipNameLb:setTag(10904)
    iconBg:addChild(equipNameLb,2)
    
    local typeIcon
    if equipCfg and equipCfg.etype then
        typeIcon = CCSprite:createWithSpriteFrameName("superEquipType"..equipCfg.etype..".png")    
    else
        typeIcon = CCSprite:createWithSpriteFrameName("superEquipType1.png")  
        typeIcon:setVisible(false)  
    end
    typeIcon:setAnchorPoint(ccp(0,0.5))
    typeIcon:setPosition(ccp(5, 80))
    iconBg:addChild(typeIcon)
    typeIcon:setTag(5)
    -- 装备品阶星级
    local colorNum = color
    if equipCfg then
        colorNum = equipCfg.color
    end
    if colorNum and colorNum>0 then
        -- 变色
        if colorNum == 1 then
            typeIcon:setColor(ccc3(212,212,212))
        elseif colorNum==2 then
            typeIcon:setColor(ccc3(54,242,112))
            equipNameLb:setColor(G_PropertyColor18)
        elseif colorNum==3 then
            typeIcon:setColor(ccc3(69,187,255))
            equipNameLb:setColor(G_PropertyColor19)
        elseif colorNum==4 then
            typeIcon:setColor(ccc3(255,138,229))
            equipNameLb:setColor(G_PropertyColor20)
        elseif colorNum==5 then
            typeIcon:setColor(ccc3(255,187,69))
            equipNameLb:setColor(G_PropertyColor21)
        elseif colorNum==6 then
            typeIcon:setColor(ccc3(226,57,57))
            equipNameLb:setColor(G_PropertyColor22)
        end
        if noColor~=true then
            local px = iconBg:getContentSize().width
            local py = 75
            for i=1,colorNum do
                local starSize = 20 -- 星星大小
                local starSpace = 20 
                local starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
                starSp:setScale(starSize/starSp:getContentSize().width)
                px= px - starSize
                -- local px = iconBg:getContentSize().width/2-starSpace/2*(colorNum-1)+starSpace*(i-1) -- 
                -- local py = 5 + equipNameY + starSize/2 + equipNameLb:getContentSize().height/2
                starSp:setPosition(ccp(px,py))
                starSp:setTag(10990+i)
                iconBg:addChild(starSp)
            end
        end
    end 

    if equipCfg.etype==1 then
        local redEquipVo = equipVo 
        if equipVo==nil then
            redEquipVo = redEquipVoApi:getEquipDataById(id)
        end
        if equipCfg.starNum and redEquipVo and redEquipVo.riseStar then
            local starPosXTb = G_getIconSequencePosx(2,(iconBg:getContentSize().width-30)/equipCfg.starNum,iconBg:getContentSize().width/2,equipCfg.starNum)
            redEquipVoApi:addRiseStarIcon(iconBg,redEquipVo,0.45,starPosXTb,iconBg:getContentSize().height-15)
        end
    end

    return iconBg
end

function superEquipVoApi:getMasterIconByType(masterType,strong,maxWashStrong,posTb,addY,callback)
    local equipCfg = self:getEquipCfgById(masterType)
    if equipCfg == nil then
        do  return nil end
    end
    if addY == nil then
        addY = 0
    end

    local function clickCallBack(object,fn,tag)
        if callback ~= nil then
           callback(tag)
        end
    end
    local unlockIndex = self:getMasterSUnlockIndex(maxWashStrong)

    local iconName
    if unlockIndex > 0 then
        iconName = "superEquip_icon_"..masterType.."_"..unlockIndex..".png"
    else
        iconName = "superEquip_icon_"..masterType..".png"
    end

    local icon = CCSprite:createWithSpriteFrameName(iconName)
    if icon == nil then
        icon =  CCSprite:createWithSpriteFrameName("superEquip_advance_unknow.png")
    end
    -- 文字大小
    local nameFontSize = 20
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        nameFontSize = 17
    end

    -- 装备强度
    local strongLb
    if strong then
        strongLb = GetTTFLabel(getlocal("superEquip_infoStrong",{strong}),G_t6)
        strongLb:setAnchorPoint(ccp(0.5,0))
        strongLb:setPosition(ccp(icon:getContentSize().width/2, -80 + addY))
        strongLb:setTag(10903)
        icon:addChild(strongLb)
    end

    -- 装备名称
    local nameStr = self:getEquipName(masterType)
    -- 装备名称
    local equipNameLb = GetTTFLabelWrap(nameStr,nameFontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    local equipNameY
    if strongLb then
        equipNameY = strongLb:getPositionY() + strongLb:getContentSize().height + equipNameLb:getContentSize().height/2
    else
        equipNameY = -80 + addY + equipNameLb:getContentSize().height/2
    end
    if G_isIOS()==false then
        equipNameY = equipNameY - 4
    end
    equipNameLb:setAnchorPoint(ccp(0.5,0.5))
    equipNameLb:setPosition(ccp(icon:getContentSize().width/2,equipNameY))
    equipNameLb:setTag(10904)
    icon:addChild(equipNameLb,2)

    if posTb then
        local colorTb = self:getMasterPosEquipColorTbByPosTb(posTb)
        local iconSize = 17

        local pxTb = G_getIconSequencePosx(2,iconSize,icon:getContentSize().width/2,superEquipVoApi:getSEMasterMaxPos())
        local py = -10+addY
        for i=1,superEquipVoApi:getSEMasterMaxPos() do
            local pic = "seMaster_posColor_"..(colorTb[i] or 0)..".png"
            local cIcon = CCSprite:createWithSpriteFrameName(pic)
            if cIcon then
                cIcon:setScale(iconSize/cIcon:getContentSize().width)
                cIcon:setPosition(ccp(pxTb[i],py))
                cIcon:setTag(10990+i)
                icon:addChild(cIcon)
            end
        end
    end
    return icon
end

-- masterType：大师配置id
-- callback：回调方法
-- bgTag:背景的tag
-- strong 装备的强度
function superEquipVoApi:getMasterIconWithBg(masterType,strong,maxWashStrong,colorTb)
    -- 装备配置
    local equipCfg = self:getEquipCfgById(masterType)
    local function clickCallBack(object,fn,tag)
        if callback ~= nil then
           callback(tag)
        end
    end
    local bgName = "superEquipIconBg1.png"
    if iconBgName then
        bgName = iconBgName
    elseif colorTb and colorTb[1] and colorTb[1] > 1 and colorTb[1] < 7 then
        bgName = "superEquipIconBg"..colorTb[1]..".png"
    end
    local iconBg = LuaCCSprite:createWithSpriteFrameName(bgName,clickCallBack)
    iconBg:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2))
    if bgTag then
        iconBg:setTag(bgTag)
    end
    local iconName = "superEquip_advance_unknow.png"
    local unlockIndex = self:getMasterSUnlockIndex(maxWashStrong)
    if unlockIndex > 0 then
        iconName = "superEquip_icon_"..masterType.."_"..unlockIndex..".png"
    else
        iconName = "superEquip_icon_"..masterType..".png"
    end
    -- print("iconName: ", iconName, id)
    -- 装备的icon
    local icon = CCSprite:createWithSpriteFrameName(iconName)
    if icon == nil then
        icon =  CCSprite:createWithSpriteFrameName("superEquip_advance_unknow.png")
    end
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2+20))
    icon:setTag(10901)
    iconBg:addChild(icon)

    -- 文字大小
    local nameFontSize = 20
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        nameFontSize = 17
    end

    -- 装备强度
    local strongLb
    if strong then
        strongLb = GetTTFLabel(getlocal("superEquip_infoStrong",{strong}),G_t6)
        strongLb:setAnchorPoint(ccp(0.5,0))
        strongLb:setPosition(ccp(iconBg:getContentSize().width/2, 10))
        strongLb:setTag(10903)
        iconBg:addChild(strongLb)
    end
    

    -- 装备名称
    local nameStr = self:getEquipName(masterType)
    -- 装备名称
    local equipNameLb = GetTTFLabelWrap(nameStr,nameFontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    local equipNameY
    if strongLb then
        equipNameY = 15 + strongLb:getContentSize().height + equipNameLb:getContentSize().height/2
    else
        equipNameY = 10 + equipNameLb:getContentSize().height/2
    end
    if G_isIOS()==false then
        equipNameY = equipNameY - 4
    end
    equipNameLb:setAnchorPoint(ccp(0.5,0.5))
    equipNameLb:setPosition(ccp(iconBg:getContentSize().width/2,equipNameY))
    equipNameLb:setTag(10904)
    iconBg:addChild(equipNameLb,2)

    -- 装备品阶星级
    if colorTb then
        local colorNum = self:getSEMasterMaxPos()
        if colorNum and colorNum>0 then
            local iconSize = 17 -- 星星大小
            local px = iconBg:getContentSize().width - colorNum * iconSize
            local py = 75
            for i=1,colorNum do
                local pic = "seMaster_posColor_"..(colorTb[i] or 0)..".png"
                -- print("~~~~~~~~~~~pic2: ", pic, colorTb[i])
                local colorSp = CCSprite:createWithSpriteFrameName(pic)
                if colorSp then
                    colorSp:setScale(iconSize/colorSp:getContentSize().width)
                    colorSp:setPosition(ccp(px,py))
                    colorSp:setTag(10990+i)
                    iconBg:addChild(colorSp)
                end
                px= px + iconSize
            end
        end
    end
    return iconBg
end

function superEquipVoApi:getEquipShowColorForName(colorNum)
    if colorNum==2 then
        return G_PropertyColor18
    elseif colorNum==3 then
        return G_PropertyColor19
    elseif colorNum==4 then
        return G_PropertyColor20
    elseif colorNum==5 then
        return G_PropertyColor21
    elseif colorNum==6 then
        return G_PropertyColor22
    end
    return nil
end

-- 获取装备icon
-- id：装备id
--jiange:星星坐标
function superEquipVoApi:getEquipIconNoBg(id, nameFontSize,starY,callback,isBreak,equipVo)
    if starY == nil then
        starY = 10
    end
    -- 装备配置
    local equipCfg = self:getEquipCfgById(id,equipVo)
    
    local iconId = self:getEquipIconId(id)
    -- id是真实id，iconId是等级为0时的id，用于查找icon和name，因为升级之后icon和name不改变
    local iconName = iconId==nil and "troops_equip_shadow.png" or "superEquip_icon_"..iconId..".png"
    
    local icon
    local function clickCallBack(object,fn,tag)
        if callback ~= nil then
           callback(tag)
        end
    end
    -- 装备的icon
    icon = LuaCCSprite:createWithSpriteFrameName(iconName,clickCallBack)
    if icon == nil then
        icon =  LuaCCSprite:createWithSpriteFrameName("superEquip_icon_e2.png",clickCallBack)
    end

    -- 装备名称
    local nameStr = self:getEquipName(id,equipVo)
    -- 装备名称
    local equipNameLb = GetTTFLabelWrap(nameStr,nameFontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    equipNameLb:setAnchorPoint(ccp(0.5,1))
    equipNameLb:setPosition(ccp(icon:getContentSize().width/2,starY-10))
    equipNameLb:setTag(1)
    icon:addChild(equipNameLb)
    
    -- 装备品阶星级
    local colorNum = color
    if equipCfg then
        colorNum = equipCfg.color
    end
    if isBreak==true then
        colorNum = 6
    end
    if colorNum and colorNum>0 then
        -- 变色
        if colorNum==2 then
            equipNameLb:setColor(G_PropertyColor18)
        elseif colorNum==3 then
            equipNameLb:setColor(G_PropertyColor19)
        elseif colorNum==4 then
            equipNameLb:setColor(G_PropertyColor20)
        elseif colorNum==5 then
            equipNameLb:setColor(G_PropertyColor21)
        elseif colorNum==6 then
            equipNameLb:setColor(G_PropertyColor22)
        end
        local px = icon:getContentSize().width
        for i=1,colorNum do
            local starSize = 20 -- 星星大小
            local starSpace = 20 
            local starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
            starSp:setScale(starSize/starSp:getContentSize().width)
            px = icon:getContentSize().width/2-starSpace/2*(colorNum-1)+starSpace*(i-1)          
            starSp:setPosition(ccp(px,starY))
            starSp:setTag(10+i)
            icon:addChild(starSp)
        end
    end 
    return icon
end

function superEquipVoApi:getEquipIconNull()
    local iconBg = CCSprite:createWithSpriteFrameName("superEquipIconBg1.png")
    local nullIcon = CCSprite:createWithSpriteFrameName("superEquip_advance_unknow.png")
    nullIcon:setAnchorPoint(ccp(0.5,0.5))
    nullIcon:setPosition(ccp(iconBg:getContentSize().width/2,iconBg:getContentSize().height/2+20))
    iconBg:addChild(nullIcon)
    return iconBg
end
-- 批量分解的面板
function superEquipVoApi:showBulkSaleDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipBulkSaleDialog"
    local smallDialog=superEquipBulkSaleDialog:new()
    smallDialog:init(layerNum)
    return smallDialog
end

function superEquipVoApi:checkIfCanGuid()
    if self.guideFlag == 0 and playerVoApi:getPlayerLevel() >= self:getPermitLevel() and otherGuideMgr.isGuiding == false then
        return true
    end
    return false
end

--~~~~~~~~~~~~~~~~~~~~~~~~~~获取属性加成~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--得到该装备的带兵量加成eId: 装备id
function superEquipVoApi:getTroopsAdd(eId)
    return 0
end


--获得该装备提升的属性加成值
--param eId: 装备id
--return {100,100,2000,2000}
function superEquipVoApi:getTankAttAdd(eId)
    local result={0,0,0,0,0,0,0,0,0,0,0,0,0,0}
    return result
end

--skillType技能类型（1 提升科技研发速度 2提升部队生产速度 3 提高部队改造速度 4提高建筑建造速度 5）
--useDirectly 是否可以直接使用skillType
--return 属性值
function superEquipVoApi:getSkillValue(skillType,useDirectly)
    local valueType
    if useDirectly == true then
        valueType = skillType
    else
        valueType = skillType + 300
    end
    local value = 0
    local equipCfg,skillCfg
    for k,v in pairs(self.equipList) do
        for k1,v1 in pairs(v) do
            if v1 and v1.id then
                equipCfg = self:getEquipCfgById(v1.id)
                if equipCfg.skill then
                    skillCfg = self:getEquipSkillCfgById(equipCfg.skill[1])
                    if skillCfg and valueType == skillCfg.stype then
                        local skillValueTb = skillCfg["value"..equipCfg.skill[2]]
                        local skillValue = skillValueTb[1]
                        if skillValue > value then
                            value = skillValue
                        end
                    end
                end
            end
        end
    end
    return value
end

-- 通过eid获取到分解所得配置
function superEquipVoApi:getEquipDecomposeByIdAndNum(eId,num)
    local equipCfg = self:getEquipCfgById(eId)
    -- 装备分解配置
    local dCfg = {}
    if equipCfg and equipCfg.deCompose then
        dCfg = G_clone(equipCfg.deCompose)
    end
    -- 多件数量计算
    for k,v in pairs(dCfg) do
        dCfg[k] = dCfg[k]*num
    end
    return dCfg
end

-- 批量分解获得道具
function superEquipVoApi:getEquipDecomposeByElist(elist)
    -- 分解获得的所有道具
    local totalProp = {}
    -- 分解一种装备获得的道具
    local getTb 
    -- 循环分解装备
    for id,num in pairs(elist) do
        getTb = superEquipVoApi:getEquipDecomposeByIdAndNum(id,num)
        for i,j in pairs(getTb) do
            -- 道具key的首字母是类型  区分
            local index = string.sub(i,1,1)
            if totalProp[index]==nil then
                totalProp[index] = {}
            end
            if totalProp[index][i]==nil then
                totalProp[index][i] = 0
            end
            -- 获得道具数量叠加
            totalProp[index][i] = totalProp[index][i] + j
        end
    end
    return totalProp
end

-- 刷新装备列表，刷新color及color+1的装备列表
function superEquipVoApi:refreshEquipListByColor(color)
    -- 刷新装备列表 index：1=全部，2=白装+绿装，3=蓝装，4=紫装，5=橙装
    local refreshColor = {1,0,0,0,0}
    for k,v in pairs(color) do
        if v==1 then
            refreshColor[2] = 1
        else
            refreshColor[v] = 1
        end
    end
    eventDispatcher:dispatchEvent("superEquip.data.refresh",refreshColor)
end

-- 获取强度最大的装备id
function superEquipVoApi:getMaxStrongEquip(bType)
    local maxStrongEquipId = nil
    local cfg1
    local cfg2
    local maxStrong = 0
    for color=6,1,-1 do
        for k,v in pairs(self.equipList[color]) do
            cfg1 = self:getEquipCfgById(v.id)
            -- 判断是否有剩余装备
            if cfg1.etype==1 and self:checkEquipCanUse(bType,v.id)==true then
                if maxStrongEquipId==nil then
                    maxStrongEquipId = v.id
                    maxStrong = cfg1.qiangdu
                else
                    if cfg1.qiangdu > maxStrong then
                        maxStrongEquipId = v.id
                        maxStrong = cfg1.qiangdu
                    end
                end
            end
        end
    end

    if self:checkIfMasterIsOpen() == true and self.seMasterList then
        for k,v in pairs(self.seMasterList) do
            if v and self:checkEquipCanUse(bType,v.id)==true then--未出征
                local tStrong = self:getSEMasterStrong(v.id)
                if maxStrongEquipId==nil then
                    maxStrongEquipId = v.id
                    maxStrong = tStrong
                else
                    if tStrong>maxStrong then
                        maxStrongEquipId = v.id
                        maxStrong = tStrong
                    end
                end
            end
        end
    end
    return maxStrongEquipId
end

-- 通过装备id获取带兵量增加数量
function superEquipVoApi:getTroopsAddById(equipId)
    local troopsAdd = 0
    local color = 1
    local isMaster,equipArr = self:checkIfIsMasterById(equipId)
    if isMaster == true then
        if equipArr then
            local addSavedTb = self:getAttValueTbWithType(equipArr[6],equipArr[7],equipArr[8],equipArr[9],equipArr[10],equipArr[11])
            local posEquipTb = {equipArr[2],equipArr[3],equipArr[4]}
            if self:checkMasterUpIsOpen() == true then
                posEquipTb = {equipArr[2],equipArr[3],equipArr[4],equipArr[13],equipArr[14]}
            end
            troopsAdd = superEquipVoApi:getMasterAttValue("troopsAdd",equipArr[1],posEquipTb,addSavedTb,tonumber(equipArr[5]),nil,equipArr)
        else
            local masterData = self:getSEMasterData(equipId)
            if masterData then
                troopsAdd = masterData:getAttValueByType("troopsAdd")
            end
        end
    else
        local equipCfg = self:getEquipCfgById(equipId)
        if equipCfg and equipCfg.attUp and equipCfg.attUp.troopsAdd then
            troopsAdd = equipCfg.attUp.troopsAdd
            color = equipCfg.color
        end
    end
    return troopsAdd,color
end

-- 设置临时的超级装备
function superEquipVoApi:setTmpEquip(equipId,bType)
    if equipId and equipId==0 then
        equipId = nil
    end
    if bType==18 or bType==31 then
        do return end
    end
    if bType==nil then
        self.tmpEquip = equipId
    else
        if bType==7 or bType==8 or bType==9 then
            local isMaster,equipArr = self:checkIfIsMasterById(equipId)
            if isMaster == true and equipArr == nil then
                equipId = self:getMasterStrForBattle(equipId)
            end

            if self.tmpEquip==nil then
                self.tmpEquip = {}
            end
            self.tmpEquip[bType] = equipId
        elseif bType==13 or bType==14 or bType==15 then
            local isMaster,equipArr = self:checkIfIsMasterById(equipId)
            if isMaster == true and equipArr == nil then
                equipId = self:getMasterStrForBattle(equipId)
            end

            if self.tmpEquip==nil then
                self.tmpEquip = {}
            end
            self.tmpEquip[bType] = equipId
        else
            -- 5 军演
            --10军团跨服战
            --12海神来袭
            --17/18 区域争夺战
            --33异元战场
            --32 军团战
            -- 24\25\26 群雄争霸
            -- 46 军团锦标赛军团战

            if bType == 5 or bType == 10 or bType == 12 or bType == 33 or bType == 17 or bType == 18 or bType == 32 or bType == 24 or bType == 25 or bType == 26 or bType == 46 then
                local isMaster,equipArr = self:checkIfIsMasterById(equipId)
                if isMaster == true and equipArr == nil then
                    equipId = self:getMasterStrForBattle(equipId)
                end
            end

            self.tmpEquip = equipId
        end
    end 
end

-- 获取临时的超级装备
function superEquipVoApi:getTmpEquip(bType)
    if bType==nil then
        return self.tmpEquip
    else
        if bType==7 or bType==8 or bType==9 then
            if self.tmpEquip==nil then
                self.tmpEquip = {}
            end
            return self.tmpEquip[bType]
        elseif bType==13 or bType==14 or bType==15 then
            if self.tmpEquip==nil then
                self.tmpEquip = {}
            end
            return self.tmpEquip[bType]
        elseif bType==18 or bType==31 then
            return self:getBattleEquip(bType)
        else
            return self.tmpEquip
        end
    end
end

-- 设置战斗的超级装备
-- bType：战斗类型
-- equipId：装备id
function superEquipVoApi:setBattleEquip(bType,equipId)
    -- print("~~~~~~~~~~~setBattleEquip: ", bType,equipId)
    if equipId==0 then
        equipId = nil
    end
    if bType==1 then
        self.defenseEquip = equipId
    elseif bType==2 then
        self.attackEquip = equipId
    elseif bType==3 then
        self.storyEquip = equipId
    elseif bType==4 then
        self.allianceWarEquip = equipId
    elseif bType==5 then
        self.arenaEquip = equipId
    elseif bType==7 then
        self.serverWarPersonalEquip[bType] = equipId
    elseif bType==8 then
        self.serverWarPersonalEquip[bType] = equipId
    elseif bType==9 then
        self.serverWarPersonalEquip[bType] = equipId
    elseif bType==10 then
        self.serverWarTeamEquip = equipId
    -- elseif bType==11 then
    --     self.expeditionEquip = equipId
    elseif bType==12 then
        self.bossbattleEquip = equipId
    elseif bType==13 then
        self.worldWarEquip[bType] = equipId
    elseif bType==14 then
        self.worldWarEquip[bType] = equipId
    elseif bType==15 then
        self.worldWarEquip[bType] = equipId
    elseif bType==17 then
        self.localWarEquip = equipId
    elseif bType==18 then
        self.localWarCurEquip = equipId
    elseif bType==24 or bType==25 or bType==26 then
        self.serverWarLocalEquip[bType] = equipId
    elseif bType==27 or bType==28 or bType==29 then
        self.serverWarLocalCurEquip[bType] = equipId
    elseif bType==30 then
        self.acNewYearsEveEquip = equipId
    elseif bType==31 then
        self.allianceWar2CurEquip = equipId    
    elseif bType==32 then
        self.allianceWar2Equip = equipId
    elseif bType==33 then
        self.dimensionalWarEquip = equipId
    elseif bType==35 or bType==36 or bType==37 then
        self.alienWeaponEquip[bType] = equipId
    elseif bType==38 then
        self.alienWeaponRobEquip = equipId
    elseif bType==39 then
        self.alienWeaponExploreEquip = equipId
    elseif bType==41 then
        self.oceanExpeditionEquip = equipId
    elseif bType==42 then
        self.medalEquip = equipId
    elseif bType==43 then
        self.greatRouteEquip = equipId
    elseif bType==45 then --军团锦标赛个人战军徽或军徽部队
        self.championshipWarPersonalCurEquip=equipId
    elseif bType==46 then --军团锦标赛军团战军徽或军徽部队
        self.championshipWarCurEquip=equipId
    elseif bType==47 then
        self.playChallengeEquip=equipId
    elseif bType==48 then
        self.playEliteEquip = equipId
    elseif bType==49 then
        self.playExploreEquip = equipId
    elseif bType==50 then
        self.playMedalEquip = equipId
    elseif bType==51 then
        self.sirenEquip = equipId
    elseif bType==G_FIGHT_TYPE_4TH then
        self.ac4thEquip = equipId
    elseif bType==G_troopType_unionDrill1 then
        self.unionDrillDefenseEquip = equipId
    elseif bType==G_troopType_peakArena1 then
        self.peakArenaDefenseEquip = equipId
    elseif bType==G_troopType_peakArena2 then
        self.peakArenaAttackEquip = equipId
    elseif bType==G_troopType_platWarTroop1 then
        self.platWarEquip[bType] = equipId
    elseif bType==G_troopType_platWarTroop2 then
        self.platWarEquip[bType] = equipId
    elseif bType==G_troopType_platWarTroop3 then
        self.platWarEquip[bType] = equipId
    elseif bType==G_troopType_defenceEnemy_troop1 then
        self.defenceEnemyEquip[bType] = equipId
    elseif bType==G_troopType_defenceEnemy_troop2 then
        self.defenceEnemyEquip[bType] = equipId
    elseif bType==G_troopType_defenceEnemy_troop3 then
        self.defenceEnemyEquip[bType] = equipId
    elseif bType==G_troopType_defenceEnemy_troop4 then
        self.defenceEnemyEquip[bType] = equipId
    elseif bType==G_FIGHT_TYPE_rewourceWar1 then
        self.resWarEquip[bType] = equipId
    elseif bType==G_FIGHT_TYPE_rewourceWar2 then
        self.resWarEquip[bType] = equipId
    elseif bType==G_FIGHT_TYPE_rewourceWar3 then
        self.resWarEquip[bType] = equipId
    elseif bType==G_FIGHT_TYPE_planeZjgx then
        self.planeZjgxEquip = equipId
    elseif G_checkAutoType(bType) then
        self.otherEquip[bType] = equipId
    end
end

-- 获取战斗的超级装备
-- bType：战斗类型
function superEquipVoApi:getBattleEquip(bType)
    if base.superEquipSwitch~=1 then
        return nil
    end
    local equipId
    -- 是否需要检查已派出，镜像不需要
    local flag = false
    if bType==1 then
        equipId = self.defenseEquip
        flag = true
    elseif bType==2 then
        equipId = self.attackEquip
    elseif bType==3 then
        equipId = self.storyEquip
        flag = true
    elseif bType==4 then
        equipId = self.allianceWarEquip
    elseif bType==5 then
        equipId = self.arenaEquip
    elseif bType==7 then
        equipId = self.serverWarPersonalEquip[bType]
    elseif bType==8 then
        equipId = self.serverWarPersonalEquip[bType]
    elseif bType==9 then
        equipId = self.serverWarPersonalEquip[bType]
    elseif bType==10 then
        equipId = self.serverWarTeamEquip
    elseif bType==11 then
        equipId = self.expeditionEquip
    elseif bType==12 then
        equipId = self.bossbattleEquip
    elseif bType==13 then
        equipId = self.worldWarEquip[bType]
    elseif bType==14 then
        equipId = self.worldWarEquip[bType]
    elseif bType==15 then
        equipId = self.worldWarEquip[bType]
    elseif bType==17 then
        equipId = self.localWarEquip
    elseif bType==18 then
        equipId = self.localWarCurEquip
    elseif bType==24 or bType==25 or bType==26 then
        equipId = self.serverWarLocalEquip[bType]
    elseif bType==27 or bType==28 or bType==29 then
        equipId = self.serverWarLocalCurEquip[bType]
    elseif bType==30 then
        equipId = self.acNewYearsEveEquip
    elseif bType==31 then
        equipId = self.allianceWar2CurEquip
    elseif bType==32 then
        equipId = self.allianceWar2Equip
    elseif bType==33 then
        equipId = self.dimensionalWarEquip
    elseif bType==35 or bType==36 or bType==37 then
        equipId = self.alienWeaponEquip[bType]
    elseif bType==38 then
        equipId = self.alienWeaponRobEquip
    elseif bType==39 then
        equipId = self.alienWeaponExploreEquip
    elseif bType==41 then
        equipId = self.oceanExpeditionEquip
    elseif bType==42 then
        equipId = self.medalEquip
    elseif bType==43 then
        equipId = self.greatRouteEquip
    elseif bType==45 then --军团锦标赛个人战军徽或军徽部队
        equipId=self.championshipWarPersonalCurEquip
    elseif bType==46 then --军团锦标赛军团战军徽或军徽部队
        equipId=self.championshipWarCurEquip
    elseif bType==47 then
        equipId=self.playChallengeEquip
        flag = true
    elseif bType==48 then
        equipId=self.playEliteEquip
        flag = true
    elseif bType==49 then
        equipId=self.playExploreEquip
        flag = true
    elseif bType==50 then
        equipId=self.playMedalEquip
        flag = true
    elseif bType==51 then
        equipId = self.sirenEquip
    elseif bType==G_FIGHT_TYPE_4TH then
        equipId = self.ac4thEquip
    elseif bType==G_troopType_unionDrill1 then
        equipId = self.unionDrillDefenseEquip
    elseif bType==G_troopType_peakArena1 then
        equipId = self.peakArenaDefenseEquip
    elseif bType==G_troopType_peakArena2 then
        equipId = self.peakArenaAttackEquip
    elseif bType==G_troopType_platWarTroop1 then
        equipId = self.platWarEquip[bType]
    elseif bType==G_troopType_platWarTroop2 then
        equipId = self.platWarEquip[bType]
    elseif bType==G_troopType_platWarTroop3 then
        equipId = self.platWarEquip[bType]
    elseif bType==G_troopType_defenceEnemy_troop1 then
        equipId = self.defenceEnemyEquip[bType]
    elseif bType==G_troopType_defenceEnemy_troop2 then
        equipId = self.defenceEnemyEquip[bType]
    elseif bType==G_troopType_defenceEnemy_troop3 then
        equipId = self.defenceEnemyEquip[bType]
    elseif bType==G_troopType_defenceEnemy_troop4 then
        equipId = self.defenceEnemyEquip[bType]
    elseif bType==G_FIGHT_TYPE_rewourceWar1 then
        equipId = self.resWarEquip[bType]
    elseif bType==G_FIGHT_TYPE_rewourceWar2 then
        equipId = self.resWarEquip[bType]
    elseif bType==G_FIGHT_TYPE_rewourceWar3 then
        equipId = self.resWarEquip[bType]
    elseif bType==G_FIGHT_TYPE_planeZjgx then
        equipId = self.planeZjgxEquip
    elseif G_checkAutoType(bType) then
        equipId = self.otherEquip[bType]
    end
    -- 需要检查
    if flag==true then
        if equipId then
            if self:checkEquipCanUse(bType,equipId)==true then
                return equipId
            end  
        end
        do return nil end
    else
        return equipId
    end
end

function superEquipVoApi:clearOtherEquipTroops(battleType)
    if battleType then
        self.otherEquip[battleType] = nil
    else
        self.otherEquip = {}
    end
end

-- 通过id获取已出征的数量
function superEquipVoApi:getBattleNumById(equipId)
    if self.battleEquipList==nil then
        return 0
    else
        return (self.battleEquipList[equipId] or 0)
    end
end

-- 往出征队列中加equip
function superEquipVoApi:addBattleEquipNum(equipId)
    if self.battleEquipList==nil then
        self.battleEquipList = {}
    end
    if self.battleEquipList[equipId]==nil then
        self.battleEquipList[equipId] = 1
    else
        self.battleEquipList[equipId] = self.battleEquipList[equipId] + 1
    end
end

-- 清空出征队列
function superEquipVoApi:clearBattleEquipList()
    self.battleEquipList = nil
end

-- 清空不可重复使用的超级装备
function superEquipVoApi:clearEquipCanNotUse(bType)
    if bType==11 then
        self.expeditionDeadEquip = {}
    else
        do return end
    end
end

-- 获取不可重复使用的超级装备
function superEquipVoApi:getEquipCanNotUse(bType,withPos)
    if withPos == nil then
        withPos = 1
    end

    local function getSelectTb(equipId)
        local selTb = {}
        local equipArr = Split(equipId,"-")
        if equipArr and SizeOfTable(equipArr) > 1 then
            local equipId2 = equipArr[12]
            table.insert(selTb,equipId2)
            if withPos == 1 then
                for j=1,3 do
                    local posEquipId = equipArr[j+1]
                    if posEquipId and posEquipId ~= "0" then
                        table.insert(selTb,posEquipId)
                    end
                end
                if self:checkMasterUpIsOpen() == true then
                    for j=13,14 do -- 装备大师新增的支援1、2号位
                        local posEquipId = equipArr[j]
                        if posEquipId and posEquipId ~= "0" then
                            table.insert(selTb,posEquipId)
                        end
                    end
                end
            elseif withPos == 2 then
                local masterData = self:getSEMasterData(equipId2)
                local function addHandler(seId)
                    local had = false
                    if masterData and masterData.posTb then
                        local maxNum = self:getSEMasterMaxPos()
                        for i=1,maxNum do
                            local curEquipId = masterData.posTb[i]
                            if curEquipId == seId then
                                had = true
                                break
                            end
                        end
                    end
                    if had == false then
                        table.insert(selTb,seId)
                    end
                end
                for j=1,3 do
                    local posEquipId = equipArr[j+1]
                    if posEquipId and posEquipId ~= "0" then
                        addHandler(posEquipId)
                    end
                end
                if self:checkMasterUpIsOpen() == true then
                    for j=13,14 do -- 装备大师新增的支援1、2号位
                        local posEquipId = equipArr[j]
                        if posEquipId and posEquipId ~= "0" then
                            addHandler(posEquipId)
                        end
                    end
                end
            end
        else
            table.insert(selTb,equipId)
        end
        return selTb
    end
    if bType==11 then
        return self.expeditionDeadEquip
    elseif bType==7 or bType==8 or bType==9 then
        -- local retTb = G_clone(self.serverWarPersonalEquip)
        -- retTb[bType] = nil
        local retTb = {}
        for i=7,9 do
            if i ~= bType then
                local equipId = self.serverWarPersonalEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        -- print("~~~~~~~~~~~~~~~$$$$$$: ")
        -- G_dayin(retTb)
        return retTb
    elseif bType==13 or bType==14 or bType==15 then
        -- local retTb = G_clone(self.worldWarEquip)
        -- retTb[bType] = nil
        local retTb = {}
        for i=13,15 do
            if i ~= bType then
                local equipId = self.worldWarEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        -- print("~~~~~~~~~~~~~~~$$$$$$: ",bType)
        -- G_dayin(retTb) 
        return retTb
    elseif bType==G_troopType_platWarTroop1 or bType==G_troopType_platWarTroop2 or bType==G_troopType_platWarTroop3 then
        local retTb = {}
        for i=G_troopType_platWarTroop1,G_troopType_platWarTroop3 do
            if i ~= bType then
                local equipId = self.platWarEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    elseif bType==G_troopType_defenceEnemy_troop1 or bType==G_troopType_defenceEnemy_troop2 or bType==G_troopType_defenceEnemy_troop3 or bType==G_troopType_defenceEnemy_troop4 then
        local retTb = {}
        for i=G_troopType_defenceEnemy_troop1,G_troopType_defenceEnemy_troop4 do
            if i ~= bType then
                local equipId = self.defenceEnemyEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    elseif bType==G_FIGHT_TYPE_rewourceWar1 or bType==G_FIGHT_TYPE_rewourceWar2 or bType==G_FIGHT_TYPE_rewourceWar3 then
        local retTb = {}
        for i=G_FIGHT_TYPE_rewourceWar1,G_FIGHT_TYPE_rewourceWar3 do
            if i ~= bType then
                local equipId = self.resWarEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    elseif bType==G_FIGHT_TYPE_crossDrill1 or bType==G_FIGHT_TYPE_crossDrill2 or bType==G_FIGHT_TYPE_crossDrill3 then
        local retTb = {}
        for i=G_FIGHT_TYPE_crossDrill1,G_FIGHT_TYPE_crossDrill3 do
            if i ~= bType then
                local equipId = self.otherEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    elseif bType==G_FIGHT_TYPE_ServerSea1 or bType==G_FIGHT_TYPE_ServerSea2 or bType==G_FIGHT_TYPE_ServerSea3 then
        local retTb = {}
        for i=G_FIGHT_TYPE_ServerSea1,G_FIGHT_TYPE_ServerSea3 do
            if i ~= bType then
                local equipId = self.otherEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    elseif bType==G_FIGHT_TYPE_kingBattle1 or bType==G_FIGHT_TYPE_kingBattle2 or bType==G_FIGHT_TYPE_kingBattle3 then
        local retTb = {}
        for i=G_FIGHT_TYPE_kingBattle1,G_FIGHT_TYPE_kingBattle3 do
            if i ~= bType then
                local equipId = self.otherEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    elseif bType==G_FIGHT_TYPE_tradeWar_pTrade1 or bType==G_FIGHT_TYPE_tradeWar_pTrade2 or bType==G_FIGHT_TYPE_tradeWar_pTrade3 or bType==G_FIGHT_TYPE_tradeWar_pTrade4 or bType==G_FIGHT_TYPE_tradeWar_pTrade5 then
        local retTb = {}
        for i=G_FIGHT_TYPE_tradeWar_pTrade1,G_FIGHT_TYPE_tradeWar_pTrade5 do
            if i ~= bType then
                local equipId = self.otherEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    elseif bType==G_FIGHT_TYPE_tradeWar_aTrade1 or bType==G_FIGHT_TYPE_tradeWar_aTrade2 or bType==G_FIGHT_TYPE_tradeWar_aTrade3 then
        local retTb = {}
        for i=G_FIGHT_TYPE_tradeWar_aTrade1,G_FIGHT_TYPE_tradeWar_aTrade3 do
            if i ~= bType then
                local equipId = self.otherEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    elseif bType==G_FIGHT_TYPE_tradeWar_aRob1 or bType==G_FIGHT_TYPE_tradeWar_aRob2 or bType==G_FIGHT_TYPE_tradeWar_aRob3 then
        local retTb = {}
        for i=G_FIGHT_TYPE_tradeWar_aRob1,G_FIGHT_TYPE_tradeWar_aRob3 do
            if i ~= bType then
                local equipId = self.otherEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    elseif bType==G_FIGHT_TYPE_trioWar1 or bType==G_FIGHT_TYPE_trioWar2 or bType==G_FIGHT_TYPE_trioWar3 then
        local retTb = {}
        for i=G_FIGHT_TYPE_trioWar1,G_FIGHT_TYPE_trioWar3 do
            if i ~= bType then
                local equipId = self.otherEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    elseif bType==G_FIGHT_TYPE_hhzf1 or bType==G_FIGHT_TYPE_hhzf2 or bType==G_FIGHT_TYPE_hhzf3 then
        local retTb = {}
        for i=G_FIGHT_TYPE_hhzf1,G_FIGHT_TYPE_hhzf3 do
            if i ~= bType then
                local equipId = self.otherEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    elseif bType==G_FIGHT_TYPE_hhzfb1 or bType==G_FIGHT_TYPE_hhzfb2 or bType==G_FIGHT_TYPE_hhzfb3 then
        local retTb = {}
        for i=G_FIGHT_TYPE_hhzfb1,G_FIGHT_TYPE_hhzfb3 do
            if i ~= bType then
                local equipId = self.otherEquip[i]
                if equipId then
                    local selTb = getSelectTb(equipId)
                    for k,v in pairs(selTb) do
                        table.insert(retTb,v)
                    end
                end
            end
        end
        return retTb
    else
        do return end
    end
end

-- 设置不可重复使用的超级装备
function superEquipVoApi:setEquipCanNotUse(bType,equipId,num)
    if bType==11 then
        self.expeditionDeadEquip[equipId]=num
        -- table.insert(self.expeditionDeadEquip,equipId)
    else
        do return end
    end
end

-- 判断此id的装备数量是否还有剩余的可以上阵
-- bType:战斗类型
-- equipId:装备id
function superEquipVoApi:checkEquipCanUse(bType,equipId)
    if self:checkIfIsMasterById(equipId) == true and self:checkIfMasterIsOpen() == true then
        local masterData = self:getSEMasterData(equipId)
        if masterData and masterData:checkIfBattled() == false then
            -- 不可用的装备
            local noEquipId = self:getEquipCanNotUse(bType,1)
            local function checkIfEnought(eId)
                local equipCfg = self:getEquipCfgById(eId)
                if equipCfg then
                    local equipVo = self:getEquipVoByIdAndColor(eId,equipCfg.color)
                    if equipVo then 
                        local canUseNum = equipVo:getEquipNum() - equipVo:getMasterEquipNum() + 1 --+1是算上当前这个大师
                        -- 不可用的装备数量
                        local noEquipNum = 0
                        -- 只有多个的时候才会涉及重复问题
                        if noEquipId and type(noEquipId)=="table" then
                            for k,v in pairs(noEquipId) do
                                if bType==11 then
                                    if k==eId then
                                        noEquipNum = noEquipNum + v
                                    end
                                else
                                    local equipKey = v
                                    local tmp = Split(equipKey,"|")
                                    if tmp and type(tmp) == "table" then
                                        equipKey = tmp[#tmp] -- 红色超级装备要取最唯一key 比如：r421
                                    end
                                    if equipKey==eId then
                                        noEquipNum = noEquipNum + 1
                                    end
                                end
                            end
                        end
                        -- print("~~~~~~~~canUseNum: ", canUseNum,noEquipNum)
                        if canUseNum>noEquipNum then
                            return true 
                        end
                    end
                end
                return false
            end

            -- 只有多个的时候才会涉及重复问题
            if noEquipId and type(noEquipId)=="table" then
                for k,v in pairs(noEquipId) do
                    if bType==11 then
                        if k==equipId then
                            return false
                        end
                    else
                        if v==equipId then
                            return false 
                        end
                    end
                end
                for kp,vp in pairs(masterData.posTb) do
                    if vp and vp ~= 0 and checkIfEnought(vp) == false then--大师身上装配的装备已经上阵过
                        return false
                    end
                end
            end

            return true,1
        end
        return false
    end

    local equipCfg = self:getEquipCfgById(equipId)
    if equipCfg==nil then
        return false
    end
    local equipVo = self:getEquipVoByIdAndColor(equipId,equipCfg.color)
    if equipVo==nil then
        return false
    end
    -- 不可用的装备
    local noEquipId = self:getEquipCanNotUse(bType,1)
    -- 不可用的装备数量
    local noEquipNum = equipVo:getEquipBattleNum() + equipVo:getMasterEquipNum()
    -- 只有多个的时候才会涉及重复问题
    if noEquipId and type(noEquipId)=="table" then
        for k,v in pairs(noEquipId) do
            if bType==11 then
                if k==equipId then
                    noEquipNum = noEquipNum + v
                end
            else
                local equipKey = v
                local tmp = Split(equipKey,"|")
                if tmp and type(tmp) == "table" then
                    equipKey = tmp[#tmp] -- 红色超级装备要取最唯一key 比如：r421
                end
                if equipKey==equipId then
                    noEquipNum = noEquipNum + 1
                end
            end
        end
    end
    if equipVo.num>noEquipNum then
        return true,(equipVo.num-noEquipNum)
    else
        return false
    end
end

-- 设置刷新钻石邮件的时间戳
function superEquipVoApi:setRefreshTime(time)
    self.rtime = time
end

-- 获取刷新钻石邮件的时间戳
function superEquipVoApi:getRefreshTime()
    return self.rtime
end

-- 获取超级装备开放等级
function superEquipVoApi:getPermitLevel()
    if self.permitLevel==nil then
        if superEquipCfg and superEquipCfg.equipOpenLevel then
            self.permitLevel = superEquipCfg.equipOpenLevel
        end
    end
    return self.permitLevel
end


function superEquipVoApi:checkIfCanUpgrade(equipCfg)
    if equipCfg.lvTo == nil then
        return false
    end

    if equipCfg.color == 4 then
        local maxLv = playerVoApi:getMaxLvByKey("unlockSequipColor4")
        if maxLv and equipCfg.lv >= tonumber(maxLv) then
            return false
        end
    end

    if equipCfg.color == 5 then
        local maxLv = playerVoApi:getMaxLvByKey("unlockSequipColor5")
        if maxLv and equipCfg.lv >= tonumber(maxLv) then
            return false
        end
    end

    if equipCfg.color == 6 then
        local equipLv = redEquipVoApi:getEquipLv(equipCfg.rid)
        local maxLv = playerVoApi:getMaxLvByKey("unlockSequipColor5")
        if maxLv and equipLv >= tonumber(maxLv) then
            return false
        end
    end

    return true
end
-----------------------------------装备大师--------------------------------------------

--根据队列id获得当前队列对应的超级装备
function superEquipVoApi:getEquipBySlotId(slotId)
    if slotId and self.stats and self.stats.a~=nil then
        for k,v in pairs(self.stats.a) do
            if tonumber(RemoveFirstChar(k)) == slotId then
                return v
            end
        end
    end
    return nil
end
function superEquipVoApi:getEquipListForBattle(bType)
    local function sortFuncNoColor(a,b)
        local aCfg = superEquipVoApi:getEquipCfgById(a.id)
        local bCfg = superEquipVoApi:getEquipCfgById(b.id)
        if aCfg.lv ~= bCfg.lv then
            return aCfg.lv > bCfg.lv
        elseif aCfg.qiangdu ~= bCfg.qiangdu then
            return aCfg.qiangdu > bCfg.qiangdu
        end
        return a.num > b.num
    end

    local function sortFuncWithColor(a,b)
        local aCfg = superEquipVoApi:getEquipCfgById(a.id)
        local bCfg = superEquipVoApi:getEquipCfgById(b.id)
        if aCfg.color ~= bCfg.color then
            return aCfg.color > bCfg.color
        elseif aCfg.lv ~= bCfg.lv then
            return aCfg.lv > bCfg.lv
        elseif aCfg.qiangdu ~= bCfg.qiangdu then
            return aCfg.qiangdu > bCfg.qiangdu
        end
        return a.num > b.num
    end

    local equipList = {}

    if self.seMasterList then
        for k,v in pairs(self.seMasterList) do
            if v and self:checkEquipCanUse(bType,v.id) == true then
                table.insert(equipList,G_clone(v))
            end
        end
    end
    local function sortFunc(a,b)
        if a and b then
            local as = a:getSEMasterStrong() or 0
            local bs = b:getSEMasterStrong() or 0
            return as>bs
        end
    end
    table.sort( equipList, sortFunc )

    local tabItemColor12=superEquipVoApi:getEquipListWhiteAndGreenColor(bType)
    local tabItemColor3=superEquipVoApi:getEquipListByColor(3,bType) 
    local tabItemColor4=superEquipVoApi:getEquipListByColor(4,bType)
    local tabItemColor5=superEquipVoApi:getEquipListByColor(5,bType)
    local tabItemColor6=superEquipVoApi:getEquipListByColor(6,bType)
    table.sort(tabItemColor12,sortFuncWithColor)
    table.sort(tabItemColor3,sortFuncNoColor)
    table.sort(tabItemColor4,sortFuncNoColor)
    table.sort(tabItemColor5,sortFuncNoColor)
    table.sort(tabItemColor6,sortFuncNoColor)
    
    for k,v in pairs(tabItemColor6) do
      table.insert(equipList,v)
    end
    for k,v in pairs(tabItemColor5) do
      table.insert(equipList,v)
    end
    for k,v in pairs(tabItemColor4) do
      table.insert(equipList,v)
    end
    for k,v in pairs(tabItemColor3) do
      table.insert(equipList,v)
    end
    for k,v in pairs(tabItemColor12) do
      table.insert(equipList,v)
    end
    return equipList
end


function superEquipVoApi:getEquipListForRevert()
    local function sortFuncNoColor(a,b)
        local aCfg = superEquipVoApi:getEquipCfgById(a.id)
        local bCfg = superEquipVoApi:getEquipCfgById(b.id)
        if aCfg.lv ~= bCfg.lv then
            return aCfg.lv > bCfg.lv
        elseif aCfg.qiangdu ~= bCfg.qiangdu then
            return aCfg.qiangdu > bCfg.qiangdu
        end
        return a.num > b.num
    end
    local tabItemColor4=superEquipVoApi:getEquipListByColor(4)
    local tabItemColor5=superEquipVoApi:getEquipListByColor(5)
    table.sort(tabItemColor4,sortFuncNoColor)
    table.sort(tabItemColor5,sortFuncNoColor)
    local equipList = {}

    --升级过的橙色超级装备、紫色超级装备
    --已派出的装备、已装配的装备不可进行还原操作
    -- if self.seMasterList then
    --     local masterList = G_clone(self.seMasterList)
    --     for k,v in pairs(masterList) do
    --         if v:checkIfWashed() == true and v:checkIfBattled() == false then
    --             table.insert(equipList,v)
    --         end
    --     end
    -- end

    local equipCfg,equipVo
    for k,v in pairs(tabItemColor5) do
        equipCfg = self:getEquipCfgById(v.id)
        if equipCfg then
            equipVo = self:getEquipVoByIdAndColor(v.id,equipCfg.color)
            if equipVo then
                local freeNum = equipVo:getFreeNum()
                if equipCfg.lv > 0 and freeNum > 0 then
                    v.num = freeNum
                    table.insert(equipList,v)
                end
            end
        end
        
    end

    for k,v in pairs(tabItemColor4) do
        equipCfg = self:getEquipCfgById(v.id)
        if equipCfg then
            equipVo = self:getEquipVoByIdAndColor(v.id,equipCfg.color)
            if equipVo then
                local freeNum = equipVo:getFreeNum()
                if equipCfg.lv > 0 and freeNum > 0 then
                    v.num = freeNum
                    table.insert(equipList,v)
                end
            end
        end
    end
    return equipList
end

--equipId 装备id或大师id,如果是大师id,会自动转换成大师对应的配置ID
function superEquipVoApi:getSuperEquipPicNameById(equipId)
    local iconId = equipId
    local isMaster,equipArr = self:checkIfIsMasterById(equipId)
    if isMaster == true then
        if equipArr then
            iconId = equipArr[1]
            local unlockIndex = self:getMasterSUnlockIndex(equipArr[5])
            if unlockIndex > 0 then
                return "superEquip_icon_"..iconId.."_"..unlockIndex..".png"
            end
            return "superEquip_icon_"..iconId..".png"
        else
            local masterData = self:getSEMasterData(equipId)
            if masterData and masterData.type then
                iconId = masterData.type
                local unlockIndex = self:getMasterSUnlockIndex(masterData:getMaxWashStrong())
                if unlockIndex > 0 then
                    return "superEquip_icon_"..iconId.."_"..unlockIndex..".png"
                end
                return "superEquip_icon_"..iconId..".png"
            end
            return "troops_equip_shadow.png"
        end
    end
    return iconId==nil and "troops_equip_shadow.png" or "superEquip_icon_"..self:getEquipIconId(iconId)..".png"
end

--装备大师功能是否开启
function superEquipVoApi:checkIfMasterIsOpen()
    if base.superEquipSwitch == 1 and base.sEMasterSwitch == 1 and playerVoApi:getPlayerLevel() >= sequipMasterCfg.main.unlocklevel then
        return true
    end
    return false
end

function superEquipVoApi:getMasterUnlockLv()
    return sequipMasterCfg.main.unlocklevel
end

--装备大师相关界面是否显示
function superEquipVoApi:checkIfMasterCanShow()
    if base.superEquipSwitch == 1 and base.sEMasterSwitch == 1 and playerVoApi:getPlayerLevel() >= sequipMasterCfg.main.showlevel then
        return true
    end
    return false
end

--兑换商店功能是否开启
function superEquipVoApi:checkIfShopIsOpen()
    if base.superEquipSwitch == 1 and base.sEMasterSwitch == 1 and playerVoApi:getPlayerLevel() >= sequipMasterCfg.main.shopLevel then
        return true
    end
    return false
end

--装备还原功能是否开启
function superEquipVoApi:checkIfRevertIsOpen()
    if base.superEquipSwitch == 1 and base.sEMasterSwitch == 1 and base.seRevertSwitch == 1 and playerVoApi:getPlayerLevel() >= sequipMasterCfg.main.restoreLevel then
        return true
    end
    return false
end

--装备大师最大可装配的装备数量
function superEquipVoApi:getSEMasterMaxPos()
    if self:checkMasterUpIsOpen() == true then
        return self:getMasterUpCfg("placeNum")
    end
    return sequipMasterCfg.main.placeNum
end

function superEquipVoApi:getMasterPosUnlockNeed(posIndex)
    if posIndex and sequipMasterCfg.main.unlockPlace[posIndex] then
        return sequipMasterCfg.main.unlockPlace[posIndex]
    end
    return 999999
end

function superEquipVoApi:getSEMasterBaseAttributeType()
    return {"hp","dmg","accuracy","evade","crit","anticrit"}
end

function superEquipVoApi:getSEMasterAttributeType()
    return {"hp","dmg","accuracy","evade","crit","anticrit","troopsAdd","first","arp","armor","critDmg"}
end


function superEquipVoApi:updateMasterData(smaster)
    if smaster then
        self:clearMasterEquipList()
        self.seMasterList = {}
        require "luascript/script/game/gamemodel/superEquip/superEquipMasterVo"
        for k,v in pairs(smaster) do
            local vo = superEquipMasterVo:new()
            vo:initWithData(k,v)
            self.seMasterList[k]=vo

            if vo.posTb then
                for kp,vp in pairs(vo.posTb) do
                    if vp and vp ~= 0 then
                        self:addMasterEquipNum(vp)
                    end
                end
            end
        end
    end
end


-- 通过id获取已装配到装备大师上的数量
function superEquipVoApi:getMasterEquipNumById(equipId)
    if self.masterEquipList==nil then
        return 0
    else
        return (self.masterEquipList[equipId] or 0)
    end
end

-- 往装配队列中加equip
function superEquipVoApi:addMasterEquipNum(equipId)
    if self.masterEquipList==nil then
        self.masterEquipList = {}
    end
    if self.masterEquipList[equipId]==nil then
        self.masterEquipList[equipId] = 1
    else
        self.masterEquipList[equipId] = self.masterEquipList[equipId] + 1
    end
end

-- 清空装配队列
function superEquipVoApi:clearMasterEquipList()
    self.masterEquipList = nil
end


function superEquipVoApi:updateShopData(sshop)
    if sshop then
        self.shopData = sshop
    end
end

function superEquipVoApi:getSEMasterListForShow()
    local masterList = {}
    if self.seMasterList then
        for k,v in pairs(self.seMasterList) do
            if v then
                table.insert(masterList,v)
            end
        end
        local function sortFunc(a,b)
            if a and b then
                local as = a:getSEMasterStrong() or 0
                local bs = b:getSEMasterStrong() or 0
                return as>bs
            end
        end
        table.sort( masterList, sortFunc )
    end
    return masterList
end

function superEquipVoApi:getSEMasterList()
    local masterList = {}
    if self.seMasterList then
        for k,v in pairs(self.seMasterList) do
            if v then
                table.insert(masterList,{id=v.id,strong=v:getSEMasterStrong() or 0})
            end
        end
        local function sortFunc(a,b)
            if a and b then
                return a.strong>b.strong
            end
        end
        table.sort( masterList,sortFunc)
    end
    return masterList
end


--根据装备大师的唯一id得出该装备大师的相关数据
function superEquipVoApi:getSEMasterData(masterId)
    local masterArr = Split(masterId,"-")
    if masterArr and SizeOfTable(masterArr) > 11 then
        masterId = masterArr[12]
    end

    if self.seMasterList then
        return self.seMasterList[masterId]
    end
    return nil
end

function superEquipVoApi:getMasterSUnlockCfg()
    if self:checkMasterUpIsOpen() == true then
        return self:getMasterUpCfg("sUnlock")
    end
    return sequipMasterCfg.sUnlock
end

function superEquipVoApi:getMasterSUnlockCfgByIndex(index)
    local cfg = self:getMasterSUnlockCfg()
    if index and cfg["q"..index] then
        return cfg["q"..index]
    end
    return nil
end

function superEquipVoApi:getMasterSUnlockIndex(maxWashStrong)
    if maxWashStrong then
        maxWashStrong = tonumber(maxWashStrong)
    end

    local unlockIndex = 0
    if maxWashStrong and maxWashStrong > 0 then
        local cfg = self:getMasterSUnlockCfg()
        for k,v in pairs(cfg) do
            local kIndex = tonumber(RemoveFirstChar(k))
            if maxWashStrong >= v.strNeed and unlockIndex < kIndex then
                unlockIndex = kIndex
            end
        end
    end
    return unlockIndex
end

function superEquipVoApi:getMasterPlaceGetCfg()
    return sequipMasterCfg.main.placeGet
end

--equipId 装备id或大师id
function superEquipVoApi:getEquipStrongById(equipId)
    if self:checkIfIsMasterById(equipId) == true then
        return self:getSEMasterStrong(equipId)
    else
        local equipCfg = self:getEquipCfgById(equipId)
        return equipCfg.qiangdu
    end
    return 0
end

function superEquipVoApi:checkIfIsMasterById(equipId)
    if equipId and type(equipId)=="string" then
        local equipArr = Split(equipId,"-")
        if equipArr and SizeOfTable(equipArr) > 1 then
            return true,equipArr--equipId 中包含了该大师的说有相关数据
        end

        local eType=string.sub(equipId,1,1)
        if eType == "m" then
            return true--玩家当前拥有某大师
        end
    end
    return false
end

function superEquipVoApi:getMasterPosEquipColorTbByPosTb(posTb)
    local max = self:getSEMasterMaxPos()
    local colorTb = {}
    for i=1,max do
        colorTb[i] = 0
        if posTb and posTb[i] then
            local equipId = posTb[i]
            if equipId then
                local cfg = self:getEquipCfgById(equipId)
                if cfg and cfg.color then
                    colorTb[i] = cfg.color
                end
            end
        end
    end
    return colorTb
end


function superEquipVoApi:getSEMasterStrongByAtt(attUp)
    local strong = 0
    if attUp then
        strong = ((attUp.hp or 0) + (attUp.dmg or 0)+ (attUp.crit or 0)+(attUp.anticrit or 0))*200 + ((attUp.accuracy or 0)+(attUp.evade or 0))*550
    end
    return math.ceil(strong)
end


function superEquipVoApi:getSEMasterStrongByMasterData(masterType,posTb,attUp,maxWashStrong,masterId,masterData)
    local strong = 0
    --基础强度
    local baseStrong = self:getSEMasterBaseStrong(masterType)
    strong = strong + baseStrong

    --洗练强度
    local washStrong = self:getSEMasterStrongByAtt(attUp)--洗练强度
    strong = strong + washStrong

    --洗练强度达到一定值解锁条件加成属性
    local unlockCfg = superEquipVoApi:getMasterSUnlockCfg()
    if unlockCfg then
        for k,v in pairs(unlockCfg) do
            if v.strNeed and maxWashStrong and maxWashStrong >= v.strNeed then
                if v.troopsAdd then
                    strong = strong + v.troopsAdd * 5.5
                elseif v.first then
                    strong = strong + v.first * 2
                end
            end
        end
    end

    local function getStrongNum(k1,v1)
        if k1 == "hp" or k1 == "dmg" or k1 == "crit" or k1 == "anticrit" then
            return tonumber(v1) * 200
        elseif k1 == "accuracy" or k1 == "evade" then
            return tonumber(v1) * 550
        elseif k1 == "arp" or k1 == "armor" then
            return tonumber(v1) * 100
        elseif k1 == "troopsAdd" or k1 == "add" then
            return tonumber(v1) * 5.5
        elseif k1 == "first" then
            return tonumber(v1) * 2
        end
        return 0
    end

    -- 装备大师进化方向升级增加的强度，开关没开返回nil
    local upDirectAdd = self:getMasterUpDirectAddAtt(masterId)
    if upDirectAdd then
        for k, v in pairs(upDirectAdd) do
            strong = strong + getStrongNum(k,v)
        end
    end

    -- 装备大师进化科技增加的属性，开关没开返回nil
    local upTechAdd = superEquipVoApi:getMasterUpTechAddAtt(masterId,masterData)
    if upTechAdd then
        for k, v in pairs(upTechAdd) do
            strong = strong + getStrongNum(k,v)
        end
    end
    
    if posTb then
        local equipedColor = {0,0,0,0,0,0}
        local max = superEquipVoApi:getSEMasterMaxPos()
        for i=1,max do
            local equipId
            if posTb and posTb[i] then
                equipId = posTb[i]
            end
            if equipId and equipId ~= 0 then
                local equipCfg = superEquipVoApi:getEquipCfgById(equipId)
                if equipCfg then
                    equipedColor[equipCfg.color] = equipedColor[equipCfg.color] + 1
                    local equipStrong = equipCfg.attStr * self:getMasterPlacePercent(i,masterId,masterData) + equipCfg.qiangdu - equipCfg.attStr 
                    strong = strong + equipStrong
                end
            end
        end
        --某种颜色超级装备镶嵌数量达到时激活属性加成。
        local activateId = superEquipVoApi:getMasterActivateIdByColorTb(equipedColor)
        if activateId then
            activateId = tonumber(RemoveFirstChar(activateId))
            local activateCfg = superEquipVoApi:getSEMasterActivateCfg()
            for k,v in pairs(activateCfg) do
                if activateId and activateId >= tonumber(RemoveFirstChar(k)) and v and v.attUp then
                    for k1,v1 in pairs(v.attUp) do
                        strong = strong + getStrongNum(k1,v1)
                    end
                end
            end
        end
    end
    return math.ceil(strong)
end

--根据装备大师的唯一id得出该装备大师的强度
function superEquipVoApi:getSEMasterStrong(masterId)
    local strong = 0
    local masterData = self:getSEMasterData(masterId)
    if masterData then
        strong = masterData:getSEMasterStrong()
    end
    return strong
end

function superEquipVoApi:getSEMasterWashStrong(masterId)
    local strong = 0
    local masterData = self:getSEMasterData(masterId)
    if masterData then
        strong = masterData:getWashStrong()
    end
    return strong
end

function superEquipVoApi:getSEMasterMaxWashStrong(masterId)
    local strong = 0
    local masterData = self:getSEMasterData(masterId)
    if masterData then
        strong = masterData:getMaxWashStrong()
    end
    return strong
end

function superEquipVoApi:getSEMasterBaseStrong(masterType)
    local strong = 0
    local equipCfg = self:getEquipCfgById(masterType)
    if equipCfg and equipCfg.attUp then
        strong = self:getSEMasterStrongByAtt(equipCfg.attUp)
    end
    return strong
end

function superEquipVoApi:getSEMasterWashStrongNotSaved(masterId)
    local strong = 0
    local masterData = self:getSEMasterData(masterId)
    if masterData then
        strong = masterData:getWashStrongNotSaved()
    end
    return strong
end


function superEquipVoApi:getMasterAttValue(attType,masterType,posTb,addSavedTb,maxWashStrong,masterId,masterData)
    local attValue = 0
    local equipCfg = superEquipVoApi:getEquipCfgById(masterType)
    if equipCfg and equipCfg.attUp and equipCfg.attUp[attType] then
        attValue = attValue + tonumber(equipCfg.attUp[attType])
    end
    -- print("~~~~~~~~~~~~***** base: ", attType, attValue)
    if addSavedTb and addSavedTb[attType] then
       attValue = attValue + tonumber(addSavedTb[attType])
    end
    -- print("~~~~~~~~~~~~*****: add ", attType, attValue)

    --洗练强度达到一定值解锁条件加成属性
    local unlockCfg = superEquipVoApi:getMasterSUnlockCfg()
    if unlockCfg then
        for k,v in pairs(unlockCfg) do
            if v.strNeed and maxWashStrong >= v.strNeed then
                if v[attType] then
                    attValue = attValue + v[attType]
                end
            end
        end
    end

    -- print("~~~~~~~~~~~~*****: unlock ", attType, attValue)

    if posTb then
        local equipedColor = {0,0,0,0,0,0}
        local max = superEquipVoApi:getSEMasterMaxPos()
        for i=1,max do
            local equipId
            if posTb[i] then
                equipId = posTb[i]
            end
            if equipId and equipId ~= 0 then
                local equipCfg = superEquipVoApi:getEquipCfgById(equipId)
                if equipCfg then
                    equipedColor[equipCfg.color] = equipedColor[equipCfg.color] + 1
                    if equipCfg.attUp and equipCfg.attUp[attType] then
                        attValue = attValue + equipCfg.attUp[attType] * self:getMasterPlacePercent(i,masterId,masterData)
                    end
                end
            end
        end
        --某种颜色超级装备镶嵌数量达到时激活属性加成。
        local activateId = superEquipVoApi:getMasterActivateIdByColorTb(equipedColor)
        if activateId then
            activateId = tonumber(RemoveFirstChar(activateId))
            local activateCfg = superEquipVoApi:getSEMasterActivateCfg()
            for k,v in pairs(activateCfg) do
                if activateId and activateId >= tonumber(RemoveFirstChar(k)) and v and v.attUp then
                    if v.attUp[attType] then
                        attValue = attValue + v.attUp[attType]
                    end
                end
            end
        end
    end

    -- 装备大师进化方向升级增加的属性，开关没开返回nil
    local upDirectAdd = self:getMasterUpDirectAddAtt(masterId)
    if upDirectAdd and upDirectAdd[attType] then
        attValue = attValue + tonumber(upDirectAdd[attType])
    end

    -- 装备大师进化科技增加的属性，开关没开返回nil
    local upTechAdd = superEquipVoApi:getMasterUpTechAddAtt(masterId,masterData)
    if upTechAdd and upTechAdd[attType] then
        attValue = attValue + tonumber(upTechAdd[attType])
    end

    -- print("~~~~~~~~~~~~*****: posTb ", attType, attValue)
    if attType == "troopsAdd" or attType == "first" then
        attValue = math.ceil(attValue)
    else
        attValue = tonumber(string.format("%.4f",attValue))
    end
    return attValue
end

--某大师某装配位是否解锁
function superEquipVoApi:checkIfPosUnlock(masterId,posIndex)
    local washStrongNeed = self:getMasterPosUnlockNeed(posIndex)
    local washStrongCurrent = self:getSEMasterMaxWashStrong(masterId)
    local isUnlock = false
    if washStrongCurrent >= washStrongNeed then
        isUnlock = true
    end
    return isUnlock,washStrongNeed
end

--得到装配在某大师某位置上的装备id
function superEquipVoApi:getSEMasterPosEquipId(masterId,posIndex)
    local masterData = self:getSEMasterData(masterId)
    if masterData and masterData.posTb and masterData.posTb[posIndex] then
        local equipId = masterData.posTb[posIndex]
        if equipId and equipId ~= 0 then
            return equipId
        end
    end
    return nil
end

function superEquipVoApi:getSEMasterSkills(masterId)
    local masterData = self:getSEMasterData(masterId)
    local skillTb = {}
    if masterData then
        skillTb = masterData:getSkillTb()
    end
    return skillTb
end

-- seMasterArr 装备大师字符串转换的数组 {大师id,1号装备,2号装备,3号装备,总强度,hp,dmg,accuracy,evade,crit,anticrit,唯一id,4号装备,5号装备,技能生效标识（目前只有4、5号位）}
function superEquipVoApi:getSEMasterSkillsByPosTb(posTb,seMasterArr)
    local skillTb = {}
    if posTb then
        local len = SizeOfTable(posTb)
        for i=1,len do
            if posTb[i] then
                local equipCfg = superEquipVoApi:getEquipCfgById(posTb[i])
                if equipCfg and equipCfg.skill then
                    local tmp = G_clone(equipCfg.skill)
                    tmp[#tmp + 1] = i -- 将号位记录在table末尾
                    if i > 3 and self:checkMasterUpIsOpen() == true and seMasterArr ~= nil then
                        -- 进化科技开了，判断4、5号位技能是否生效
                        if self:checkMasterSkillActivedByReportStr(seMasterArr[15], i) == true then
                            table.insert(skillTb,tmp)
                        end
                    else
                        table.insert(skillTb,tmp)
                    end
                end
            end
        end
    end
    return skillTb
end

--返回装备位达到条件激活的属性配置
function superEquipVoApi:getSEMasterActivateCfg()
    if self:checkMasterUpIsOpen() == true then
        return self:getMasterUpCfg("colorUp")
    end
    local cfg = sequipMasterCfg.colorUp
    return cfg
end

--得到当前激活的属性加成
function superEquipVoApi:getMasterActivateIdByColorTb(equipedColor)
    local cfg = self:getSEMasterActivateCfg()
    local activateId
    local function getOkColor(colorNeed)
        local num = 0
        for k,v in pairs(equipedColor) do
            if k>=colorNeed then
                num = num + v
            end
        end
        return num
    end
    for k,v in pairs(cfg) do
        if getOkColor(v.colorNeed) >= v.numNeed then
            if activateId == nil or tonumber(RemoveFirstChar(activateId)) < tonumber(RemoveFirstChar(k)) then
                activateId = k
            end
        end
    end
    return activateId
end

--装备大师装备位配置超级装备
function superEquipVoApi:masterSetEquip(masterId,selectEquipId,posIndex,callback)
    if selectEquipId then
        local equipCfg = self:getEquipCfgById(selectEquipId)
        if equipCfg.etype == 1 then
            local equipVo = self:getEquipVoByIdAndColor(selectEquipId,equipCfg.color)
            if equipVo:getFreeNum() == 0 then--已派出或已装备的不能装备
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_setTip4"),30)
                do return end
            end
            local skillCfg
            if equipCfg.skill then
                skillCfg = self:getEquipSkillCfgById(equipCfg.skill[1])
            end
            local baseEquipId = Split(selectEquipId,"_")[1]
            local masterData = self:getSEMasterData(masterId)
            for k,v in pairs(masterData.posTb) do
                if v and v ~= 0 then
                    if Split(v,"_")[1] == baseEquipId then--同一装备大师不可装配相同（等级不同也算）的超级装备
                       smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_setTip2"),30)
                       do return end
                    elseif skillCfg then
                        local eCfg = self:getEquipCfgById(v)
                        if eCfg and eCfg.skill then
                            local sCfg = self:getEquipSkillCfgById(eCfg.skill[1])
                            if skillCfg.stype == sCfg.stype then--也不可装配拥有同一类型技能的超级装备
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_setTip3"),30)
                                do return end
                            end
                        end
                    end
                end
            end
            

            local function setCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_setTip5"),30)
                    if callback then
                        callback()
                    end
                end
            end
            socketHelper:superEquipSetMaster(masterId,selectEquipId,posIndex,setCallBack)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_setTip1"),30)
        end        
    end
end

--装备大师装备位卸下超级装备
function superEquipVoApi:masterUnSetEquip(masterId,posIndex,callback)
    -- print("~~~~~~~~~~装备位卸下超级装备: ", masterId,posIndex)
    if masterId and posIndex then--卸下
        local equipId = self:getSEMasterPosEquipId(masterId,posIndex)
        if equipId then
            local function unSetCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_setTip7"),30)
                    if callback then
                        callback()
                    end
                end
            end
            socketHelper:superEquipUnSetMaster(masterId,posIndex,unSetCallBack)
        end
    end
end

--得到装备大师每次自动洗练次数
function superEquipVoApi:getMasterAutoWashTimes()
    return sequipMasterCfg.main.autoLimit
end

function superEquipVoApi:getMasterWashCfg()
    if self:checkMasterUpIsOpen() == true then
        return self:getMasterUpCfg("refine")
    end
    return sequipMasterCfg.refine
end

function superEquipVoApi:getMasterWashMaxValueByType(washType,attType)
    if washType and attType then
        if self:getMasterWashCfg()["x"..washType] then
            return self:getMasterWashCfg()["x"..washType].maxAtt[attType]
        end
    end
    return 0
end
function superEquipVoApi:getMasterWashCost(washType)
    if self:getMasterWashCfg()["x"..washType] then
        local costCfg = self:getMasterWashCfg()["x"..washType].cost
        local award = FormatItem(costCfg)
        local costReward = award[1]
        if costReward then
            if costReward.key=="gems" then
                costReward.pic = "IconGold.png"
            elseif costReward.key == "p4916" then--精华
                costReward.pic = "superEquip_element3_1.png"
            elseif costReward.key == "p4001" then
                costReward.pic = "superEquip_element1_1.png"
            end
        end
        return costReward
    end
    return nil
end

function superEquipVoApi:updateWashData(xtimes)
    if xtimes then
        self.masterWashData = xtimes
    end
end

function superEquipVoApi:getMasterWashTimes(washType)
    if self.masterWashData and self.masterWashData["x"..washType] then
        local ts = self.masterWashData.t
        if ts and ts == G_getWeeTs(base.serverTime) then
            return tonumber(self.masterWashData["x"..washType])
        else
            return 0
        end
    end
    return 0
end

function superEquipVoApi:getMasterWashMaxTimes(washType)
    if sequipMasterCfg.main.limit[washType] then
        local times = sequipMasterCfg.main.limit[washType]
        if washType == 2 and self.addlimit and self.addlimit.gt and self.addlimit.gt.times then
            times = times + self.addlimit.gt.times
        end
        return times
    end
    return 0
end

--自动洗练(washSave保存条件（注：位置固定 前后端一致）： 强度提升 hp,dmg,accuracy,evade,crit,anticrit)
function superEquipVoApi:masterWashAuto(masterId,washType,washTimeIndex,washSave,callback)
    -- 激活科技 洗练上限增加 类型+2
    washType = self:getMasterWashTypeForShow(washType,masterId)

    local masterData = self:getSEMasterData(masterId)
    if masterData == nil then
        do return end
    end
    local times =  sequipMasterCfg.main.autoLimit[washTimeIndex]
    if times and times > 0 then
        local costReward = self:getMasterWashCost(washType)
        if costReward then
            local hadNum = 0
            if costReward.key=="gems" then
                hadNum = playerVoApi:getGems()
            else
                hadNum = bagVoApi:getItemNumId(costReward.id)
            end

            local num=self:getCurCost(costReward.num)

            if hadNum < num * times then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
                do return end
            end
        end
        
        local function washCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.smaster and sData.data.report then
                    self:updateMasterData(sData.data.smaster)
                    self:updateWashData(sData.data.xtimes)
                    if costReward then
                        if costReward.key=="gems" then
                            local num=self:getCurCost(costReward.num)
                            playerVoApi:setGems(playerVoApi:getGems()-num * times)
                        else
                            local id=(tonumber(costReward.id) or tonumber(RemoveFirstChar(costReward.id)))
                            bagVoApi:useItemNumId(id,costReward.num * times)
                        end
                    end

                    local report = sData.data.report
                    if callback then
                        callback(report)
                    end
                end
                if sData and sData.data and sData.data.jldsc then
                    require("luascript/script/game/gamemodel/activity/acZbjldsVoApi")
                    acZbjldsVoApi:setJLTimes(sData.data.jldsc)
                end
            end
        end
        socketHelper:superEquipMasterWashAuto(masterId,washType,washTimeIndex,washSave,washCallBack)
    end
end

function superEquipVoApi:getCurCost(num)
    local buffData = G_findBuffData("b13")
    if buffData then
        num=(1-buffData.rate)*num
    end
    return num
end

--洗练
function superEquipVoApi:masterWash(masterId,washType,callback)
    -- 激活科技 洗练上限增加 类型+2
    washType = self:getMasterWashTypeForShow(washType,masterId)

    local costReward = self:getMasterWashCost(washType)
    if costReward then
        local hadNum = 0
        if costReward.key=="gems" then
            hadNum = playerVoApi:getGems()
        else
            hadNum = bagVoApi:getItemNumId(costReward.id)
        end
        local num=self:getCurCost(costReward.num)
        if hadNum < num then
            if costReward.key=="gems" then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem"),30)
            else 
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
            end
            do return end
        end
    end
    
    local function washCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.att then
                local attData = sData.data.att
                local masterData = self:getSEMasterData(masterId)
                masterData:updateLastWashTb("x"..washType,attData)
                self:updateWashData(sData.data.xtimes)
                if costReward then
                    if costReward.key=="gems" then
                        local num=self:getCurCost(costReward.num)
                        playerVoApi:setGems(playerVoApi:getGems()-num)
                    else
                        local id=(tonumber(costReward.id) or tonumber(RemoveFirstChar(costReward.id)))
                        bagVoApi:useItemNumId(id,costReward.num)
                    end
                end
                if callback then
                    callback()
                end
            end
            if sData and sData.data and sData.data.jldsc then
                require("luascript/script/game/gamemodel/activity/acZbjldsVoApi")
                acZbjldsVoApi:setJLTimes(sData.data.jldsc)
            end
        end
    end
    socketHelper:superEquipMasterWash(masterId,washType,washCallBack)
end

--保存洗练数据
function superEquipVoApi:masterWashSave(masterId,callback)
    local function saveCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data then
                if callback then
                    callback()
                end
            end
        end
    end
    socketHelper:superEquipMasterWashSave(masterId,saveCallBack)
end


function superEquipVoApi:revertEquipCost(equipId)
    if equipId then
        if self:checkIfIsMasterById(equipId) == true then
            return sequipMasterCfg.main.restoreCost[1]
        else
            local equipCfg = self:getEquipCfgById(equipId)
            if equipCfg.color == 4 then
                return sequipMasterCfg.main.restoreCost[2]
            elseif equipCfg.color == 5 then
                return sequipMasterCfg.main.restoreCost[3]
            end
        end
        
    end
    return 99999
end


function superEquipVoApi:revertEquipGet(equipId)
    if equipId then
        if self:checkIfIsMasterById(equipId) == false then
            local equipCfg = self:getEquipCfgById(equipId)
            local cLv = Split(equipId,"_")
            if cLv and cLv[2] then
                local cfg1 = self:getEquipCfgById(cLv[1])
                if cfg1 and cfg1.upCost then
                    local costTb = {}
                    for k,v in pairs(cfg1.upCost) do
                        costTb[k] = v
                    end
                    local lv = tonumber(cLv[2])
                    if lv > 1 then
                        for i=1,lv-1 do
                            local cfg2 = self:getEquipCfgById(cLv[1].."_"..i)
                            if cfg2 and cfg2.upCost then
                                for k,v in pairs(cfg2.upCost) do
                                    if costTb[k] then
                                        costTb[k] = costTb[k] + v
                                    else
                                        costTb[k] = v
                                    end
                                end
                            end
                        end
                    end
                    costTb = {p=costTb}
                    costTb = FormatItem(costTb)
                    for k,v in pairs(costTb) do
                        v.num = math.ceil(v.num * self:revertEquipCostRate())
                    end
                    return costTb
                end
            end
        else
            local masterData = self:getSEMasterData(equipId)
            if masterData and masterData.washTimes then
                local costTb = {}
                for k,v in pairs(masterData.washTimes) do
                    if self:getMasterWashCfg()[k] then
                        local costCfg = self:getMasterWashCfg()[k].cost
                        local award = FormatItem(costCfg)
                        for k1,v1 in pairs(award) do
                            v1.num = v1.num * v
                            if costTb[k1]  then
                                costTb[k1].num = costTb[k1].num + v1.num
                            else
                                costTb[k1] = v1
                            end
                        end
                    end
                end

                for k,v in pairs(costTb) do
                    v.num = math.ceil(v.num * self:revertEquipCostRate())
                end
                return costTb
            end
        end
    end
    return nil
end

function superEquipVoApi:revertEquipCostRate()
    return sequipMasterCfg.main.restoreRate
end

--装备还原（可以被还原的装备包括：升级过的橙色超级装备、紫色超级装备、洗练过的装备大师；）
--equipId:如果是装备大师的id 需要传服务器生成的id
function superEquipVoApi:revertEquip(equipId,callback1,callback2,layerNum)
    local cost = self:revertEquipCost(equipId)
    if cost > playerVoApi:getGems() then
        GemsNotEnoughDialog(nil,nil,cost - playerVoApi:getGems(),layerNum,cost)
        do return end
    end
    local function revertCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.reward then
                playerVoApi:setGems(playerVoApi:getGems()-cost)
                local getReward = FormatItem(sData.data.reward)
                for k,v in pairs(getReward) do
                    G_addPlayerAward(v.type,v.key,v.id,v.num)
                end
                if callback2 then
                    callback2(getReward)
                end
            end
        end
    end
    if callback1 then
        callback1()
    end
    socketHelper:superEquipRevert(equipId,revertCallBack)
end

--兑换商店显示列表
function superEquipVoApi:getShopListForShow()
    local listCfg = G_clone(sequipMasterCfg.shopList)
    local showList = {}
    local function addItem(item,key)
        item.key = key
        table.insert(showList,item)
    end
    local len = SizeOfTable(listCfg)
    for k=1,len do
        local key = "i"..k
        local v = listCfg[key]
        if v.shoType and v.shoType>0 then
            if v.shoType==1 and redEquipVoApi:isOpen()==true then
                addItem(v,key)
            elseif v.shoType==2 and redEquipVoApi:techTreeOpen()==true then
                addItem(v,key)
            elseif v.shoType==3 and self:checkMasterUpIsOpen()==true then
                addItem(v,key)
            end
        else
            addItem(v,key)
        end
    end
    return showList
end

--兑换商店某商品购买次数
function superEquipVoApi:getShopItemBuyNum(itemKey)
    if self.shopData and self.shopData.t and self.shopData[itemKey] then
        local itemCfg = sequipMasterCfg.shopList[itemKey]
        if itemCfg.costType == 0 then -- 不循环
            return tonumber(self.shopData[itemKey])
        elseif itemCfg.costType == 1 then -- 每日循环
            local ts = self.shopData.t
            if ts and ts == G_getWeeTs(base.serverTime) then
                return tonumber(self.shopData[itemKey])
            else
                return 0
            end
        elseif itemCfg.costType == 2 then -- 每周循环
            local ts = self.shopData.wt
            if ts and ts == G_getWeekDayZeroTime(1) then
                return tonumber(self.shopData[itemKey])
            else
                return 0
            end
        end
    end
    return 0
end

--兑换商店某商品的价格(itemKey 商品的key, buyNum 当前商品已购买数量)
function superEquipVoApi:getShopItemPrice(itemKey,buyNum)
    local itemCfg = sequipMasterCfg.shopList[itemKey]
    if itemCfg then
        local cost
        if itemCfg.sellType == 1 then--正常售卖，读取价格table的第一个配置，价格不变
            cost = itemCfg.cost[1]
        elseif itemCfg.sellType == 2 then--售卖后替换价格，根据limit的数量，玩家购买的第1、2、3个分别消耗cost里面的第1、2、3个价格
            local len = SizeOfTable(itemCfg.cost)
            if buyNum < len then
                cost = itemCfg.cost[buyNum + 1]
            else
                cost = itemCfg.cost[len]
            end
        end
        
        if cost.u and cost.u.r4 then
            cost=G_clone(cost)
            --装备商店中装备精华兑换所需石油消耗降低x%（消耗类）
            local buffNum=G_addBuff("b30") or 0
            cost.u.r4=cost.u.r4/(1+buffNum)
        end
        
        if itemCfg.gemCost  and itemCfg.gemCost > 0 then
            return cost,itemCfg.gemCost
        end
        return cost
    end
    return nil
end

--兑换商店某商品当前的可获得数量限制
function superEquipVoApi:getShopItemLimit(itemKey)
    if itemKey then
        local itemCfg = sequipMasterCfg.shopList[itemKey]
        if itemCfg then
            return itemCfg.limit,itemCfg.costType
        end
    end
    return 0,nil
end

--商店兑换
function superEquipVoApi:shopExchange(shopId,buyNum,callback)
    if shopId and buyNum and buyNum > 0 then
        local itemCfg = sequipMasterCfg.shopList[shopId]
        if itemCfg then
            local getReward = FormatItem(itemCfg.reward)
            if getReward.type == "se2" and getReward.key == "e901" then
                local len = 0
                if self.seMasterList then
                    len = SizeOfTable(self.seMasterList)
                end
                if len + buyNum > sequipMasterCfg.main.ownLimit then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_shop_maxMaster",{sequipMasterCfg.main.ownLimit}),30)
                    do return end
                end
            end

            local function exchangeCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.sshop then
                        self:updateMasterData(sData.data.smaster) 
                        self:updateShopData(sData.data.sshop)
                        if callback then
                            callback()
                        end
                    end
                end
            end
            socketHelper:superEquipShopExchange(shopId,buyNum,exchangeCallBack)
        end
    end
end


function superEquipVoApi:getAttValueTbWithType(hp,dmg,accuracy,evade,crit,anticrit)
    return {hp=tonumber(hp) or 0,dmg=tonumber(dmg) or 0,accuracy=tonumber(accuracy) or 0,evade=tonumber(evade) or 0,crit=tonumber(crit) or 0,anticrit=tonumber(anticrit) or 0}
end

function superEquipVoApi:getWashStrongByAtt2(attUp)
    local attValue1,attValue2 = 0,0
    if attUp then
        for i=1,SizeOfTable(attUp) do
            if i == 3 or i == 4 then
                attValue2 = attValue2 + attUp[i]
            else
                attValue1 = attValue1 + attUp[i]
            end
        end
    end
    return math.ceil(attValue1*200+attValue2*550)
end

function superEquipVoApi:getAttAndStrongAndSkillForReport(seMasterArr)
    local addSavedTb = self:getAttValueTbWithType(seMasterArr[6],seMasterArr[7],seMasterArr[8],seMasterArr[9],seMasterArr[10],seMasterArr[11])
    local posTb = {seMasterArr[2],seMasterArr[3],seMasterArr[4]}
    if self:checkMasterUpIsOpen() == true then
        posTb = {seMasterArr[2],seMasterArr[3],seMasterArr[4],seMasterArr[13],seMasterArr[14]}
        if seMasterArr[16] then -- 装备大师进化增加的属性
            local masterUpAttTb = self:getMasterUpAttValueTbForReport(seMasterArr[16])
            if masterUpAttTb then
                for k,v in pairs(masterUpAttTb) do
                    addSavedTb[k] = (addSavedTb[k] or 0) + (tonumber(v) or 0)
                end
            end
        end
    end
    local maxWashStrong = tonumber(seMasterArr[5]) or 0
    local strong = superEquipVoApi:getSEMasterStrongByMasterData(seMasterArr[1],posTb,addSavedTb,maxWashStrong,nil,seMasterArr)
    
    local attUp = {}
    for k,v in pairs(addSavedTb) do
        attUp[k] = self:getMasterAttValue(k,seMasterArr[1],posTb,addSavedTb,maxWashStrong,nil,seMasterArr)
    end
    return attUp,strong,posTb,maxWashStrong
end

function superEquipVoApi:getMasterUpAttValueTbForReport(dataStr)
    if dataStr then
        local tb = Split(dataStr, "|")
        if tb then
            local bRet = {}
            local cfg = self:getMasterUpCfg("lvup")
            for k, v in pairs(tb) do
                local key = cfg[k][1].type
                bRet[key] = v
            end
            return bRet
        end
    end
end

function superEquipVoApi:getMasterStrForBattle(equipId)
    -- do return equipId end

    local isMaster,equipArr = self:checkIfIsMasterById(equipId)
    if isMaster == true and equipArr == nil then
        local masterData = self:getSEMasterData(equipId)
        if masterData then
            local seType = masterData.type
            local pos1 = redEquipVoApi:translateRid(masterData.posTb[1] or 0)
            local pos2 = redEquipVoApi:translateRid(masterData.posTb[2] or 0)
            local pos3 = redEquipVoApi:translateRid(masterData.posTb[3] or 0)
            local pos4 = redEquipVoApi:translateRid(masterData.posTb[4] or 0)
            local pos5 = redEquipVoApi:translateRid(masterData.posTb[5] or 0)
            local maxWashStrong = masterData:getMaxWashStrong()
            local hp=masterData.addSavedTb.hp or 0
            local dmg=masterData.addSavedTb.dmg or 0
            local accuracy=masterData.addSavedTb.accuracy or 0
            local evade=masterData.addSavedTb.evade or 0
            local crit=masterData.addSavedTb.crit or 0
            local anticrit=masterData.addSavedTb.anticrit or 0
            local id = masterData.id
            local bRet = seType.."-"..pos1.."-"..pos2.."-"..pos3.."-"..maxWashStrong.."-"..hp.."-"..dmg.."-"..accuracy.."-"..evade.."-"..crit.."-"..anticrit.."-"..id
            if self:checkMasterUpIsOpen() == true then
                bRet = bRet .. "-" .. pos4 .. "-" .. pos5 .. "-" -- 装备大师进化 支援1、2号位的超级装备
                bRet = bRet .. self:getMasterUpTechActived(id) .. "-"  -- 装备大师进化 科技激活状态
                local lvCfg = self:getMasterUpCfg("lvup")
                for k, v in pairs(lvCfg) do
                    local cfg = v[self:getMasterUpLv(k,id)]
                    if cfg and cfg.num then
                        bRet = bRet .. cfg.num
                    else
                        bRet = bRet .. "0"
                    end
                    if k < #lvCfg then
                        bRet = bRet .. "|"
                    end
                end
            end
            return bRet
        end
    end
    return equipId
end


function superEquipVoApi:getMasterIdForBattle(equipId)
    local isMaster,equipArr = self:checkIfIsMasterById(equipId)
    if isMaster == true and equipArr and SizeOfTable(equipArr) >= 12 then
        local masterStr = self:getMasterStrForBattle(equipArr[12])
        print("~~~~~~~~~~getMasterIdForBattle: ", masterStr,equipId)
        if masterStr ~= equipId then--如果当前保存时显示的装备大师状态跟当前实际状态不一致就弹出提示
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_master_changed"),30)
            return -1
        end
        return equipArr[12]
    end
    return equipId
end


function superEquipVoApi:checkIsSameEquip(tmpEquipId,equipId)
    local isSameEquip = false
    if tmpEquipId == equipId then
        isSameEquip = true
    else
        local isMaster,equipArr = superEquipVoApi:checkIfIsMasterById(equipId)
        local isMasterTmp,tmpEquipArr = superEquipVoApi:checkIfIsMasterById(tmpEquipId)
        if isMaster == true and isMasterTmp == true then
            if equipArr and tmpEquipArr == nil then
                local masterStr = self:getMasterStrForBattle(tmpEquipId)
                if masterStr == equipId then
                    isSameEquip = true
                end
            elseif tmpEquipArr and equipArr == nil then
                local masterStr = self:getMasterStrForBattle(equipId)
                if masterStr == tmpEquipId then
                    isSameEquip = true
                end
            end
        end
    end
    return isSameEquip
end

-- 获取红色装备列表
function superEquipVoApi:getRedEquipList()
    return self.equipList[6] or {}
end

-- 获取装备的id（经过处理）
function superEquipVoApi:getEquipIconId(id)
    local formatId = id
    local equipCfg = self:getEquipCfgById(formatId)
    local firstChar = string.sub(formatId,1,1)
    local findRedSymbol = string.find(formatId,"|")
    if findRedSymbol and findRedSymbol>0 then
        formatId = string.sub(formatId,1,findRedSymbol-1)
    elseif firstChar=="e" then
        if equipCfg and equipCfg.lv>0 then
            local start = string.find(formatId,"_")
            if start and start>1 then
                formatId = string.sub(formatId,1,start-1)
            end
        end
    elseif firstChar=="r" then
        formatId = redEquipVoApi:getEquipKeyById(id)
    end
    return formatId
end

function superEquipVoApi:showUpgradeDialog(layerNum,parent,eId)
    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipUpgradeDialog"
    local td = superEquipUpgradeDialog:new()
    local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("superEquip_infoBtn1"),true,layerNum)
    td:initEquipInfoSp(eId, parent)
    sceneGame:addChild(dialog,layerNum)
end

function superEquipVoApi:showUpgradeDialogNew(layerNum,parent,eId)
    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipUpgradeDialogNew"
    local td = superEquipUpgradeDialogNew:new()
    local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("superEquip_infoBtn1"),true,layerNum)
    td:initEquipInfoSp(eId, parent)
    sceneGame:addChild(dialog,layerNum)
end

function superEquipVoApi:showGetEquipDialog(layerNum,parent,tabIdx)
    if redEquipVoApi:isOpen()==true then
        require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipGetDialogNew"
        local td=superEquipGetDialogNew:new(tabIdx)
        local tbArr={getlocal("superEquip_btn_get"),getlocal("redEquip_lotteryTab")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("redEquip_lotteryTitle"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    else
        require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipGetDialog"
        local td=superEquipGetDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("superEquip_btn_get"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
end

function superEquipVoApi:showMainDialog(layerNum,operatType,callBack,bType,masterId)
    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipDialog"
    local td=superEquipDialog:new(operatType,callBack,bType,masterId)
    local tbArr={getlocal("superEquip_tab_title_0"),getlocal("superEquip_tab_title_2"),getlocal("superEquip_tab_title_3"),getlocal("superEquip_tab_title_4"),getlocal("superEquip_tab_title_5")}
    if redEquipVoApi:isOpen()==true then
        table.insert(tbArr,getlocal("superEquip_tab_title_6"))
    end
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("superEquip_title"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 获取装备大师的数量
function superEquipVoApi:getMasterNum()
    if self.seMasterList then
        return SizeOfTable(self.seMasterList)
    else
        return 0
    end
end

-- 获取装备大师最高的训练度
function superEquipVoApi:getMaxStrongFromMaster()
    local maxStrong = 0
    if self.seMasterList then
        for k,v in pairs(self.seMasterList) do
            local strong = v:getWashStrong()
            if strong>maxStrong then
                maxStrong = strong
            end
        end
    end
    return maxStrong
end

function superEquipVoApi:showEquipMasterListDialog(layerNum)
    if superEquipVoApi:checkIfMasterIsOpen() == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{superEquipVoApi:getMasterUnlockLv()}),30)
        do return end
    end
    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipMasterListDialog"
    local td=superEquipMasterListDialog:new()
    local tbArr={}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("superEquip_master"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function superEquipVoApi:checkMasterUpIsOpen()
    return G_checkSwitchOpen("seMasterUp")
end

function superEquipVoApi:getMasterUpCfg(key)
    if key then
        return seMasterUpCfg[key]
    else
        return seMasterUpCfg
    end
end

-- 装备大师 进化升级
function superEquipVoApi:requestMasterUp(callBack,mid,idx)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:seMasterUp_level(requestCallBack,mid,idx)
end

-- 装备大师 进化科技学习
function superEquipVoApi:requestMasterTechStudy(callBack,mid,tid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:seMasterUp_techStudy(requestCallBack,mid,tid)
end

-- 装备大师 详情界面
function superEquipVoApi:showEquipMasterDialog(layerNum,parent,tag)
    local td
    if self:checkMasterUpIsOpen() == true then
        require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipMasterDialogNew"
        td = superEquipMasterDialogNew:new(parent,tag)
    else
        require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipMasterDialog"
        td = superEquipMasterDialog:new(parent,tag)
    end
    local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("superEquip_master"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 装备大师 训练界面
function superEquipVoApi:showEquipMasterWashDialog(layerNum,parent,masterId)
    local td
    if self:checkMasterUpIsOpen() == true then
        require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipMasterWashDialogNew"
        td = superEquipMasterWashDialogNew:new(parent,1,masterId)
    else
        require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipMasterWashDialog"
        td = superEquipMasterWashDialog:new(parent,1,masterId)
    end
    local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("superEquip_master_washTitle"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 装备大师 进化界面
function superEquipVoApi:showEquipMasterUpDialog(layerNum,parent,masterIdx)
    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipMasterUpDialog"
    local td = superEquipMasterUpDialog:new(parent,masterIdx)
    local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("seMasterUp_title"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 装备大师 进化科技学习小界面
function superEquipVoApi:showMasterUpTechSD(layerNum,parent,masterId)
    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipMasterUpTechSD"
    local td = superEquipMasterUpTechSD:new()
    local initData = {layerNum = layerNum, parent = parent, titleStr = getlocal("seMasterUp_tech"), width = 540, height = 550, masterId = masterId}
    td:init(initData)
end

function superEquipVoApi:getMasterWashTypeRange()
    return 1, 2
end

-- 获取进化科技提高训练类型等级的增加值  原始是1和2  解锁一等科技变成3和4  解锁二等科技变成5和6
function superEquipVoApi:getMasterUpTechAddForTrain(masterId)
    local bRet = 0
    if self:checkMasterUpIsOpen() == false then
        return bRet
    end
    local cfg = self:getMasterUpCfg("tech")
    for k, v in pairs(cfg) do
        if v.type == 1 and self:getMasterUpTechStatus(v.index, masterId) == 2 then
            if bRet < v.n4 then
                bRet = v.n4
            end
        end
    end
    return bRet
end

-- 转换训练类型，x1->x3->x5(需要解锁相关进化科技)
function superEquipVoApi:getMasterWashTypeForShow(washType,masterId)
    return washType + self:getMasterUpTechAddForTrain(masterId)
end

-- 装备大师进化某一方向的最高等级
function superEquipVoApi:getMasterUpMaxLv(upIdx)
    local cfg = self:getMasterUpCfg("lvup")
    return #(cfg[upIdx])
end

-- 装备大师进化某一方向等级
function superEquipVoApi:getMasterUpLv(upIdx,masterId)
    local bRet = 0
    local vo = self:getSEMasterData(masterId)
    if vo then
        bRet = vo:getUpLv(upIdx)
    end
    return bRet
end

-- 装备大师进化 维度状态 1=未满级 2=已满级
function superEquipVoApi:getMasterUpStatus(upIdx,masterId)
    local maxLv = self:getMasterUpMaxLv(upIdx)
    local curLv = self:getMasterUpLv(upIdx,masterId)
    if curLv >= maxLv then
        return 2
    else
        return 1
    end
end

-- 装备大师进化 某一方向激活的光点数量
function superEquipVoApi:getMasterUpPointNum(upIdx,masterId)
    local curLv = self:getMasterUpLv(upIdx,masterId)
    local maxLv = self:getMasterUpMaxLv(upIdx)
    local per = self:getMasterUpCfg("light")
    local curPoint = math.floor(curLv / per)
    local maxPoint = math.floor(maxLv / per)
    if curPoint > maxPoint then
        curPoint = maxPoint
    end
    return curPoint
end

-- 装备大师进化 某方向特殊科技学习进度
function superEquipVoApi:getMasterUpTechSchedule(masterId)
    local cur, max = 0, 0 -- 当前已学习的科技总数， 当前能学习的科技总数
    local vo = self:getSEMasterData(masterId)
    if vo then
        local info = vo:getUpTechInfo()
        if info then
            for k, v in pairs(info) do
                if v == 1 then
                    cur = cur + 1
                end
            end
        end
    end
    local techCfg = self:getMasterUpCfg("tech")
    local upCfg = self:getMasterUpCfg("lvup")
    for k, v in pairs(techCfg) do
        local flag = true
        for upIdx, vv in pairs(upCfg) do
            if self:getMasterUpLv(upIdx, masterId) < v.lv then
                flag = false
                do break end
            end
        end
        if flag == true then
            max = max + 1
        else
            do break end
        end
    end
    return cur, max
end

function superEquipVoApi:getMasterUpTechDesc(techIdx)
    local cfg = self:getMasterUpCfg("tech")[techIdx]
    if cfg then
        local params = {}
        local function addValue(value,vType)
            if value == nil then
                do return end
            end
            local str = ""
            if type(value) == "string" then
                if vType == 1 then
                    str = getlocal("superEquip_master_washType"..RemoveFirstChar(value))
                else
                    str = getlocal("property_"..value)
                end
            elseif type(value) == "number" then
                if value >= 1 then
                    str = value
                else
                    str = (value * 100) .. "%%"
                end
            end
            
            table.insert(params, str)
        end
        local n1 = cfg.n1
        local n2 = cfg.n2
        if cfg.type == 2 or cfg.type == 3 then
            n1 = n1 - 3
        elseif cfg.type == 4 then -- 先手值带兵量使用显示数值，不实用累积数值
            n2 = cfg.sval
        end
        addValue(n1,cfg.type)
        addValue(n2,cfg.type)
        addValue(cfg.n3,cfg.type)
        return getlocal("seMasterUp_techDesc_"..cfg.type, params)
    end
    return " "
end

-- 进化科技状态 0=未解锁 1=可学习 2=已学习
function superEquipVoApi:getMasterUpTechStatus(techIdx, masterId, masterData)
    local cfg = self:getMasterUpCfg("tech")[techIdx]
    local bRet = 0
    if cfg then
        if masterData and masterData[15] then
            local tb = Split(masterData[15], "|")
            if tb and tb[techIdx] and G_checkIsSameString(tb[techIdx], 1) then
                bRet = 2
            end
        elseif masterId then
            local upCfg = self:getMasterUpCfg("lvup")
            local flag = true
            for upIdx, v in pairs(upCfg) do
                if self:getMasterUpLv(upIdx, masterId) < cfg.lv then
                    flag = false
                    do break end
                end
            end
            if flag == true then
                bRet = 1
                local vo = self:getSEMasterData(masterId)
                if vo then
                    local info = vo:getUpTechInfo()
                    if info and info[techIdx] == 1 then
                        bRet = 2
                    end
                end
            end
        end
    end
    return bRet
end

-- 获取装备大师槽位上的装备继承属性比例(4、5号位需要学习进化科技)
function superEquipVoApi:getMasterPlacePercent(pos,masterId,masterData)
    local initValue = self:getMasterPlaceGetCfg()[pos]
    local bRet = initValue * 100
    if pos > 3 and self:checkMasterUpIsOpen() == true then
        -- 4、5号位需要检测进化技能
        local cfg = self:getMasterUpCfg("tech")
        for k, v in pairs(cfg) do
            if v.type == 2 and v.n1 == pos and self:getMasterUpTechStatus(v.index, masterId, masterData) == 2 then
                if v.n2 > bRet then
                    bRet = v.n2
                end
            end
        end
    end
    bRet = bRet / 100
    return bRet
end

-- 检测装备大师槽位上的装备技能是否生效(4、5号位需要学习进化科技)
function superEquipVoApi:checkMasterSkillActived(pos,masterId)
    if pos < 4 then
        return self:getMasterUpCfg("skillGet")[pos] == 1
    end
    if self:checkMasterUpIsOpen() == true then
        -- 4、5号位需要检测进化技能
        local cfg = self:getMasterUpCfg("tech")
        for k, v in pairs(cfg) do
            if v.type == 3 and v.n1 == pos and superEquipVoApi:getMasterUpTechStatus(v.index, masterId) == 2 then
                return true
            end
        end
    end
    return false
end

-- 获取装备大师进化方向升级增加的属性
function superEquipVoApi:getMasterUpDirectAddAtt(masterId)
    local bRet = nil
    if masterId and self:checkMasterUpIsOpen() == true then
        bRet = {}
        local lvCfg = self:getMasterUpCfg("lvup")
        for k, v in pairs(lvCfg) do
            local lv = self:getMasterUpLv(k,masterId)
            if lv > 0 then
                local cfg = v[lv]
                if cfg then
                    if bRet[cfg.type] == nil then
                        bRet[cfg.type] = cfg.num
                    else
                        bRet[cfg.type] = bRet[cfg.type] + cfg.num
                    end
                end
            end
        end
    end
    return bRet
end

-- 获取装备大师进化科技增加的属性
function superEquipVoApi:getMasterUpTechAddAtt(masterId,masterData)
    local bRet = nil
    if self:checkMasterUpIsOpen() == true then
        bRet = {}
        local cfg = self:getMasterUpCfg("tech")
        for k, v in pairs(cfg) do
            if v.type == 4 and self:getMasterUpTechStatus(v.index, masterId, masterData) == 2 then
                if bRet[v.n1] == nil then
                    bRet[v.n1] = v.n2
                else
                    if bRet[v.n1] < v.n2 then
                        bRet[v.n1] = v.n2
                    end
                end
            end
        end
    end
    return bRet
end

function superEquipVoApi:getMasterPosUnlockPromptStr(unlockIndex,masterId)
    local cfg = self:getMasterSUnlockCfgByIndex(unlockIndex)
    local descStr = ""
    if cfg then
        if cfg.unlock then
            local placeGetCfg = self:getMasterPlaceGetCfg()
            local gerPercent = placeGetCfg[cfg.unlock] or 0
            if unlockIndex > 4 then
                local percent = self:getMasterPlacePercent(unlockIndex-1,masterId)
                if percent > gerPercent then
                    gerPercent = percent
                end
                descStr = getlocal("superEquip_master_unlockDescNew2",{cfg.strNeed,unlockIndex-4,gerPercent * 100})
            else
                descStr = getlocal("superEquip_master_unlockDesc"..unlockIndex,{cfg.strNeed,gerPercent * 100})
            end
        elseif cfg.troopsAdd then
            descStr = getlocal("superEquip_master_unlockDesc"..unlockIndex,{cfg.strNeed,cfg.troopsAdd})
        elseif cfg.first then
            descStr = getlocal("superEquip_master_unlockDesc"..unlockIndex,{cfg.strNeed,cfg.first})
        end
    end
    return descStr
end

-- 获取装备大师进化科技生效数据（4号位和5号位技能生效，格式化字符串，传给后端，为了战报显示4、5号位技能生效标识）
function superEquipVoApi:getMasterUpTechActived(masterId)
    local bRet = ""
    local cfg = self:getMasterUpCfg("tech")
    for k, v in pairs(cfg) do
        if self:getMasterUpTechStatus(v.index, masterId) == 2 then
            bRet = bRet .. "1"
        else
            bRet = bRet .. "0"
        end
        if k < #cfg then
            bRet = bRet .. "|"
        end
    end
    return bRet
end

-- 解析战报数据，分析装备大师技能是否生效
function superEquipVoApi:checkMasterSkillActivedByReportStr(str,pos)
    if str and type(str) == "string" then
        local tb = Split(str, "|")
        if tb then
            -- 4、5号位需要检测进化技能
            local cfg = self:getMasterUpCfg("tech")
            for k, v in pairs(cfg) do
                if v.type == 3 and v.n1 == pos and G_checkIsSameString(tb[v.index], 1) then
                    return true
                end
            end
        end
    end
    return false
end

function superEquipVoApi:getMasterPosUnlockPromptStrNew(posIdx)
    local powerNeed = self:getMasterPosUnlockNeed(posIdx)
    local placeGetCfg = self:getMasterPlaceGetCfg()
    local gerPercent = placeGetCfg[posIdx] or 0
    local pos = posIdx < 4 and posIdx or posIdx - 3
    local descStr = getlocal("superEquip_master_unlockDescNew"..(posIdx < 4 and 1 or 2),{powerNeed,pos,gerPercent * 100})
    return descStr
end