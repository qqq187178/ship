--公海领地
allianceDomainVoApi={
    --共有属性
    areaPos = nil,--领地坐标
    areaStatus=nil,--0,--领地状态（0锁定(挂起) 1 正常  2 已被摧毁）
    allBuildings={},--所有建筑集合

    steel=0,--基础资源 钢铁
    al=0,--基础资源 铝
    ti=0,--基础资源 钛
    oil=0,--基础资源 石油

    uranium=0,--特殊资源 铀
    naturalGas=0,--特殊资源 天然气
    newResR8=0,--特殊资源

    point=0,--积分（领地共有）
    enery=0,--能量（控制台）
    daypower=0,--今天得到的能量
    developValue =0,--发展值（领地共有）
    allotTs = 0, --上一次资源分配时间
    enery_costToday = 0,--当天需要的维护能量值
    

    --军团长操作
    resourseRefreshNum=0,--资源点当前的刷新次数
    resourseRefreshTs=0,--资源点上一次的刷新时间
    resourseRefreshFlag = 0,

    --任务
    taskRefreshNum = 0,--任务当前的刷新次数
    taskRefreshTs = 0,--任务的上一次刷新时间
    allianceTask = nil,--军团任务
    taskTb={},--个人任务
    taskReward={},--军团任何和个人任务的领奖状态
    taskReleaseList=nil,--军团长可选发布列表
    
    --个人属性
    buildValue = 0, --军团建设值（玩家独有，可以被其他团员看到）
    money= 0, --公海币
    collectNum= 0, --特殊矿的采集次数
    collectTs= 0, --上一次特殊矿的采集时间
    crackNum = nil,--破译次数
    crackTime = nil,--上一次破译时间


    dataNeedRefresh = true,
    lastRefreshTs = 0,--上一次刷新的时间
   
    --面板
    detailSDialog = nil,--详情面板
    upgradeTd = nil, --当前开着的升级界面
    bagSmallDialog = nil,--仓库面板
    controlSD=nil,--控制台面板
    collectSmallDialog=nil,--资源采集面板
    taskDialog = nil,

    --其他
    needRefreshMiniMap = true, -- 小地图需要刷新数据
    miniMapData = nil, -- 小地图数据
    miniMapStart = 1, -- 小地图当前的起始idx
    miniMapEnd = 30, -- 小地图当前的结束idx

    selectAllianceBaseFlag = false, -- 当前正在进行领地选址

    domainRecoveryCost = nil, -- 领地恢复的付费方式 type=付费方式  value=付费多少

    selectAreaBottomBg = nil, -- 选址状态底部背景

    lastBaseMoveTime = 0, -- 最近一次搬家的时间戳

    lastRequestDurableTime = {}, -- 上一次请求建筑耐久的时间
    lastRequestDefenderTime = {}, -- 上一次请求驻防列表的时间
    lastRequestEnemyTime = {}, -- 上一次请求敌军来袭列表的时间
    lastRequestRankTime = {}, -- 上一次请求排行榜的时间
    lastRequestSlotInfoTime = {}, -- 上一次请求队列状态的时间
    showEnemyBtnFlag = false, -- 是否显示敌军来袭的按钮
    buildStatusOfWar = {}, -- 战斗期间地图上的建筑状态

    requestCdTime = 5, -- 请求冷却时间

    speedUpSmallDialog = nil, -- 加速小面板

    notJoinDomainWarAid = {}, -- 不可参加海域战争的军团id集合
    domainWarSignUpFlag = false, -- 海域战争是否已经报名

    domainWarSignUpList = {}, -- 海域战争报名列表
    domainWarSignUpListOld = {}, -- 海域战争报名列表(未经处理)
    --公海领地配置
    require "luascript/script/config/gameconfig/allianceBuid",
    require "luascript/script/config/gameconfig/allianceCity",
    require "luascript/script/config/gameconfig/allianceDomainWar",
    --建筑升级队列管理
    require "luascript/script/game/gamemodel/alliance/allianceDomain/allianceDomainSlotVoApi",
}

function allianceDomainVoApi:clear()
    self.areaPos = nil--领地坐标
    self.areaStatus=nil--0,--领地状态（0锁定(挂起) 1 正常  2 已被摧毁）

    self.steel=0--基础资源 钢铁
    self.al=0--基础资源 铝
    self.ti=0--基础资源 钛
    self.oil=0--基础资源 石油

    self.uranium=0--特殊资源 铀
    self.naturalGas=0--特殊资源 天然气
    self.newResR8=0--海域科技新加资源r8
    self.point=0--积分
    self.enery=0--能量（控制台）
    self.daypower = 0
    self.developValue =0--发展值
    self.allotTs = 0 --上一次资源分配时间
    self.enery_costToday = 0

    self.resourseRefreshNum=0--资源点当前的刷新次数
    self.resourseRefreshTs=0--资源点上一次的刷新时间
    self.resourseRefreshFlag = 0

    --任务
    self.taskRefreshNum = 0--任务当前的刷新次数
    self.taskRefreshTs = 0--任务的上一次刷新时间
    self.allianceTask = nil--军团任务
    self.taskTb={}--个人任务
    self.taskReleaseList=nil--军团长可选发布列表
    
    --个人属性
    self.buildValue = 0 --军团建设值（玩家独有，可以被其他团员看到）
    
    self.money= 0 --公海币
    self.collectNum= 0 --特殊矿的采集次数
    self.collectTs= 0 --上一次特殊矿的采集时间

    self.crackNum = nil--破译次数
    self.crackTime = nil--上一次破译时间

    --所有建筑集合
    for k,v in pairs(self.allBuildings) do
         v=nil
    end
    self.allBuildings={}

    self.dataNeedRefresh = true
    self.lastRefreshTs = 0

    if self.detailSDialog then
        self.detailSDialog:close()
        self.detailSDialog = nil
    end

    if self.upgradeTd then
        self.upgradeTd:close()
        self.upgradeTd = nil
    end

    if self.bagSmallDialog then
        self.bagSmallDialog:close()
        self.bagSmallDialog = nil
    end

    if self.controlSD then--控制台面板
        self.controlSD:close()
        self.controlSD= nil
    end

    if self.collectSmallDialog then--资源采集面板
        self.collectSmallDialog:close()
        self.collectSmallDialog= nil
    end

    if self.taskDialog then--任务面板
        self.taskDialog:close()
        self.taskDialog= nil
    end
    
    self.needRefreshMiniMap = true
    self.miniMapData = nil
    self.miniMapStart = 1
    self.miniMapEnd = 30

    self.selectAllianceBaseFlag = false

    self.domainRecoveryCost = nil

    self.selectAreaBottomBg = nil

    self.lastBaseMoveTime = 0
    allianceDomainSlotVoApi:clear()

    self.lastRequestDurableTime = {}
    self.lastRequestDefenderTime = {}
    self.lastRequestEnemyTime = {}
    self.lastRequestRankTime = {}
    self.lastRequestSlotInfoTime = {}

    self.showEnemyBtnFlag = false
    self.buildStatusOfWar = {}

    self.requestCdTime = 5

    self.speedUpSmallDialog = nil

    self.notJoinDomainWarAid = {}

    self.domainWarSignUpFlag = false

    self.domainWarSignUpList = {}
    self.domainWarSignUpListOld = {}
end


--初始化数据
function allianceDomainVoApi:initData(memberNeed,callback)
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance and selfAlliance.aid and selfAlliance.aid>0 then
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.lastRefreshTs = base.serverTime
                if sData and sData.data then
                    local isGet = true
                    if sData.data.territory then
                        local data = sData.data.territory
                        self:formatData(data)
                    else
                        isGet = false     
                    end

                    if sData.data.member then
                        self:formatMemberData(sData.data.member)
                    else
                        isGet = false
                    end

                    if isGet == true then
                        self.dataNeedRefresh = false
                    end

                    if callback then
                        callback()
                    end
                    print("~~~~~~~~~~初始化成功！！！~~~~~~~~~~")
                end                
            end
        end
        socketHelper:allianceDomainInit(selfAlliance.aid,memberNeed,onRequestEnd)
    end
end


function allianceDomainVoApi:formatData(data)
    if data then
        if data.mapx and data.mapy and data.mapx > 0 and data.mapy > 0 then
            self.areaPos = {data.mapx,data.mapy}-- data.pos --领地坐标
        else
            self.areaPos = nil
        end
        self.areaStatus = data.status

        self.steel=data.r1--基础资源 钢铁
        self.al=data.r2--基础资源 铝
        self.ti=data.r3--基础资源 钛
        self.oil=data.r4--基础资源 石油

        self.uranium = data.r6--特殊资源 铀
        self.naturalGas = data.r7--特殊资源 天然气
        self.newResR8 = data.r8
        self.developValue = data.dev_point--发展值
        self.daypower = data.daypower
        self.enery = data.power--能量（控制台）
        self.enery_costToday = data.main_power

        self:initBuildings(data.buildings)

        if data.bqueue then
            allianceDomainSlotVoApi:clear()
            for k,v in pairs(data.bqueue) do
                allianceDomainSlotVoApi:add(v.id,v.st,v.et,v.slotid)
            end
        end

        self.buildValue = data.buidval--tonumber(data.buildValue) or 0 --军团建设值（玩家独有，可以被其他团员看到）
        self.allotTs = 0--tonumber(data.allotTs) or 0 --上一次资源分配时间
        self.money=data.seacoin--tonumber(data.money) or 0 --公海币

        if data.task then--任务刷新
            self:formatTaskData(data.task)
        end

        if data.minerefresh then--军团长刷新特殊矿
            self.resourseRefreshTs = data.minerefresh.t or 0
            self.resourseRefreshNum = data.minerefresh.n
            self.resourseRefreshFlag = data.minerefresh.qr--确认矿的品质标识  1确认 0未确认
            if self.resourseRefreshTs ~= G_getWeeTs(base.serverTime) then
                self.resourseRefreshNum = 0
                self.resourseRefreshFlag = 0
            end
        end

        if data.mt then
            self.lastBaseMoveTime = tonumber(data.mt)
        end
    end
end

function allianceDomainVoApi:formatTaskData(task)
    self.taskRefreshNum=task.rn --当前任务的已刷新次数
    self.taskRefreshTs=task.upt --上一次刷新任务的时间

    --任务发布列表
    self.taskReleaseList = {}
    if task.l then
        for k,v in pairs(task.l) do
            local idArr = Split(k,"_")
            local tid = idArr[1]
            local tIndex = idArr[2]
            local value = tonumber(v)--self:getTaskCfgNum(2,tid,tIndex)
            require "luascript/script/game/gamemodel/alliance/allianceDomain/allianceDomainTaskVo"
            local vo = allianceDomainTaskVo:new()
            vo:initWithData(2,tid,tIndex,value,0,0)
            table.insert(self.taskReleaseList,vo)
        end
    end
    local auto = 0
    if task.auto then
        auto = task.auto
    end
    if task.tk then
        self:resetAllianceTask(task.tk,auto)
    end
end

function allianceDomainVoApi:initMemberData(callback)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.member then
                self:formatMemberData(sData.data.member)
            end
            if callback then
                callback()
            end
            print("~~~~~~~~~~获取玩家信息成功！！！~~~~~~~~~~")
        end
    end
    socketHelper:allianceDomainInitMember(onRequestEnd)
end

function allianceDomainVoApi:formatMemberData(data)
    if data then
        if data.seacoin then
            self.money = tonumber(data.seacoin)
        end

        if data.crack then
            self.crackNum = tonumber(data.crack.n)
            self.crackTime = tonumber(data.crack.t)
        end

        if data.task then
            self:formatPersonTask(data.task)
        end
        if data.buildval then
            self.buildValue = tonumber(data.buildval)
        end

        if data.collect then
            self.collectNum = tonumber(data.collect)
        end

        if data.daytime then
            self.collectTs = tonumber(data.daytime)
            if self.collectTs ~= G_getWeeTs(base.serverTime) then
                self.collectNum = 0
            end
        end
    end
end


--判断是否是军团长
function allianceDomainVoApi:checkIsLeader()
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance and tonumber(selfAlliance.role) == 2 then
        return true
    end
    return false
end

--获取捕获海盗列表
function allianceDomainVoApi:getRebelList(callback)
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance then
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.list then
                    local data = sData.data.list
                    local hadReward = false
                    if sData.data.received == 1 then--received  0未领取 1已领取
                        hadReward = true
                    end
                    if data then
                        if callback then
                            callback(data,hadReward)
                        end
                    end
                end
                print("~~~~~~~~~~获取捕获海盗数据成功！！！~~~~~~~~~~")
            end
        end
        socketHelper:allianceDomainRebelGet(selfAlliance.aid,onRequestEnd)
    end
end

function allianceDomainVoApi:getRebelPersonList(callback)
   local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.list then
                -- 1,--排名
                -- "1000363",---uid
                -- "skjs",-----------玩家昵称
                -- "2",--军团编号
                -- "hdah",----军团名称
                -- "0"----击杀数量
                local data = sData.data.list--{{"军团a","成员1",111},{"军团b","成员2",222},{"军团c","成员3",333}}--
                if data then
                    if callback then
                        callback(data)
                    end
                end
            end
            print("~~~~~~~~~~获取捕获海盗数据成功！！！~~~~~~~~~~")
        end
    end
    socketHelper:allianceDomainRebelPersonGet(onRequestEnd)
end



-------------------------------属性相关操作---------------------------------

function allianceDomainVoApi:getBuildValue()
    return self.buildValue
end

function allianceDomainVoApi:getAreaPos()
    if self.areaPos then
        return self.areaPos[1],self.areaPos[2]
    end
    return nil
end

function allianceDomainVoApi:getAreaStatus()
    return self.areaStatus
end

function allianceDomainVoApi:getDevelopValue()
    return self.developValue
end

--主基地提升攻击和血量
function allianceDomainVoApi:getAddHpAndDmg()
    local addHp = 0
    local addDmg = 0
    local buildVoTb = self:getBuildingVoByBtype(1)
    local buffCfg = allianceBuid.buildValue[1].buff1
    local prosperousPer = self.developValue/self:getMaxDevelop()
    for k,v in pairs(buildVoTb) do
        if v and v.level > 0 and v.level <= SizeOfTable(buffCfg) then
            addHp = addHp + buffCfg[v.level][1] * prosperousPer
            addDmg = addDmg + buffCfg[v.level][2] * prosperousPer
        end
    end
    return addHp,addDmg
end

--仓库提升载重
function allianceDomainVoApi:getAddLoad()
    local addLoad = 0
    local buildVoTb = self:getBuildingVoByBtype(2)
    local buffCfg = allianceBuid.buildValue[2].buff2
    local prosperousPer = self.developValue/self:getMaxDevelop()
    for k,v in pairs(buildVoTb) do
        if v and v.level > 0 and v.level <= SizeOfTable(buffCfg) then
            addLoad = addLoad + buffCfg[v.level] * prosperousPer
        end
    end
    return addLoad
end

--控制台提升命中和机动
function allianceDomainVoApi:getAddAccuracyAndEvade()
    local addAccuracy = 0
    local addEvade = 0
    local buildVoTb = self:getBuildingVoByBtype(3)
    local buffCfg = allianceBuid.buildValue[3].buff3
    local prosperousPer = self.developValue/self:getMaxDevelop()
    for k,v in pairs(buildVoTb) do
        if v and v.level > 0 and v.level <= SizeOfTable(buffCfg) then
            addAccuracy = addAccuracy + buffCfg[v.level][1] * prosperousPer
            addEvade = addEvade + buffCfg[v.level][2] * prosperousPer
        end
    end
    return addAccuracy,addEvade
end

function allianceDomainVoApi:getMoney()
    if self.money then
        return self.money
    end
    return 0
end

function allianceDomainVoApi:setMoney(money)
    self.money = money
end

function allianceDomainVoApi:addMoney(money)
    self.money = self.money + money
end

function allianceDomainVoApi:getEnery()
    if self.enery then
        return self.enery
    end
    return 0
end

function allianceDomainVoApi:getMaxEnery(bLevel)
    if bLevel == nil then
        local buildVo = self:getMaxLvBuildingVoByType(3)
        bLevel = buildVo.level
    end

    local buildCfg = self:getBuildingCfgByType(3)
    if bLevel and buildCfg and buildCfg.energyLimit and bLevel > 0 and bLevel <= SizeOfTable(buildCfg.energyLimit) then
        return buildCfg.energyLimit[bLevel]
    end
    return 0
end

 -- 当前繁荣度比例
function allianceDomainVoApi:getDevelopmentRatio()
    local per = (self.developValue)/allianceCity.Prosperous
    if per > 1 then 
        per = 1
    elseif per < 0 then
        per = 0
    end
    return per
end

-- 载重buff
function allianceDomainVoApi:getCapacityBuff()
    local buffValue = 0
    local per = self:getDevelopmentRatio()-- 当前繁荣度比例
    if per > 0 then
        local buffKey= "buff2"
        for k,v in pairs(allianceBuid.btype) do
            if allianceBuid.buildValue[v] and allianceBuid.buildValue[v][buffKey] then
                local buildVo = self:getBuildiingVoByBId(k)
                local lv = 0
                if buildVo then
                    lv = buildVo.level
                end
                if lv and lv > 0 then
                    if allianceBuid.buildValue[v][buffKey][lv] then
                        buffValue = allianceBuid.buildValue[v][buffKey][lv] * per
                    end
                end
            end
        end
    end

    return buffValue
end

-- 判断给定坐标是否位于领地的buff区域
function allianceDomainVoApi:inTerritoryBuffArea(pos)
    if pos then
        local buildType = allianceBuid.btype.b1
        local mainLevel = 0
        local buildVoTb = self:getBuildingVoByBtype(1)
        for k,v in pairs(buildVoTb) do
            if v and v.level > 0 then
                mainLevel = v.level
            end
        end
        local areax,areay = self:getAreaPos()

        local rangeVal = allianceBuid.buildValue[buildType].range[mainLevel]
        if rangeVal and areaPos then
            rangeVal = rangeVal / 2
            return (math.abs(pos.x-areax) < rangeVal) and (math.abs(pos.y-areay) < rangeVal)
        end

    end
end

-- 采集速度buff
function allianceDomainVoApi:getCollectBuff(pos)
    local buffV = 0
    if self.areaStatus == 1 and self:inTerritoryBuffArea(pos) then
        local per = self:getDevelopmentRatio()-- 当前繁荣度比例
        if per > 0 then
            return allianceCity.areaBuff[2]*per
        end
    end
    return buffV
end

-- 获取维护消耗
function allianceDomainVoApi:getMaintenanceCost()    
    local areax,areay = self:getAreaPos()
    if areax and areay then
        -- 今天需要消耗的能量(最高)
        local energyCost = 0
        for bid,btype in pairs(allianceBuid.btype) do
            if allianceBuid.buildValue[btype] and allianceBuid.buildValue[btype].energyCost then
                local buildVo = self:getBuildiingVoByBId(bid)
                local lv = 0
                if buildVo then
                    lv = buildVo.level
                end
                if lv > 0 and lv <= SizeOfTable(allianceBuid.buildValue[btype].energyCost) then
                    energyCost = energyCost + allianceBuid.buildValue[btype].energyCost[lv]
                end
            end
        end

        -- 昨天的繁荣度百分比
        local prosperousPer = self.developValue/self:getMaxDevelop() --self.getDevelopmentRatio()
        local intervalValue = 0
        for k,v in pairs(allianceCity.Interval) do
            if prosperousPer <= v[1] and prosperousPer >= v[2] then
                intervalValue = allianceCity.IntervalValue[k]
                break
            end 
        end

        -- 今天需要消耗的能量(可获取的最大能量)受繁荣度百分比影响
        energyCost = math.floor(energyCost * intervalValue)
        -- 今天损失的能量百分比=1-今天得到的能量/今天需要消耗的能量
        local energyPer = 1 - self.daypower/energyCost
        if energyPer < 0 then 
            energyPer = 0 
        end

        local proIntervalValue = 0
        for k,v in pairs(allianceCity.proInterval) do
            if prosperousPer <= v[1] and prosperousPer >= v[2] then
                proIntervalValue = allianceCity.proIntervalValue[k]
                break
            end 
        end

        -- 今天损失的能量百分比=1-今天得到的能量/今天需要消耗的能量///////////////今天的繁荣度=昨天的繁荣度百分比-今天损失的能量百分比*昨天区间的系数
        local cost = self.developValue - ( prosperousPer - energyPer * proIntervalValue ) * allianceCity.Prosperous
        cost = math.floor(cost)

        return cost
    end
    return 0
end

--获得加成属性值
function allianceDomainVoApi:getAllAddValue()
    local valueTb = {}
    local addHp,addDmg = self:getAddHpAndDmg()
    valueTb[1] = {"hp",addHp}
    valueTb[2] = {"dmg",addDmg}
    local addLoad = self:getAddLoad()
    valueTb[3] = {"load",addLoad}
    local addAccuracy,addEvade = self:getAddAccuracyAndEvade()
    valueTb[4] = {"accuracy",addAccuracy}
    valueTb[5] = {"evade",addEvade}
    return valueTb
end


function allianceDomainVoApi:getAddValueInfo(valueType)
    local name,pic
    if valueType == "load" then--载重
        pic = "pro_ship_life.png"
        name = "sample_tech_name_24"
    elseif valueType == "hp" then--血量
        pic = "pro_ship_life.png"
        name = "tankBlood"
    elseif valueType == "dmg" then--攻击
        pic = "pro_ship_attack.png"
        name = "tankAtk"
    elseif valueType == "accuracy" then--命中
        pic = "skill_01.png"
        name = "sample_skill_name_101"
    elseif valueType == "evade" then--机动
        pic = "skill_02.png"
        name = "sample_skill_name_102"
    -- elseif valueType == "crit" then--暴击
    --     pic = "skill_03.png"
    --     name = "sample_skill_name_103"
    -- elseif valueType == "armor" then--防护
    --     pic = "attributeArmor.png"
    --     name = "accessory_prop_name_2"
    -- elseif valueType == "anticrit" then--装甲
    --     pic = "skill_04.png"
    --     name = "sample_skill_name_104"
    -- elseif valueType == "arp" then--击破
    --     pic = "attributeARP.png"
    --     name = "accessory_prop_name_1"
    end
    return name,pic   
end


function allianceDomainVoApi:getCostEveryDay()
    local costTb = {}
    costTb[1] = {"enery",self.enery_costToday,self:getEnery()}--能量
    return costTb
end

--判断是否是捕获海盗领奖时间
function allianceDomainVoApi:checkIfRebelRewardTime()
    local wday=G_getFormatWeekDay(base.serverTime)
    local refreshTime
    local zeroTime=G_getWeeTs(base.serverTime)
    if(wday==allianceCity.settlementTime[1])then
        --0点到10点之间是领奖时间
        if (base.serverTime - zeroTime >=allianceCity.settlementTime[2] * 3600 + allianceCity.settlementTime[3] * 60) and (base.serverTime - zeroTime < 22 * 3600) then
            refreshTime = zeroTime + 22 * 3600 + 0 * 60
            return true,refreshTime
        elseif base.serverTime - zeroTime < allianceCity.settlementTime[2] * 3600 + allianceCity.settlementTime[3] * 60 then
            refreshTime = zeroTime + allianceCity.settlementTime[2] * 3600 + allianceCity.settlementTime[3] * 60
            return false,refreshTime
        else
            refreshTime = zeroTime + 86400
            return false,refreshTime
        end
    else
        refreshTime = zeroTime + (7 - wday)*86400
    end
    return false,refreshTime
end

--补满发展值 costType 1钻石 2军团资金
function allianceDomainVoApi:buyDevelopByType(callback,costType,costValue)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if costType==1 then
                playerVoApi:setGems(playerVoApi:getGems()-costValue)
            else
                allianceVoApi:changeAlliancePoint(-costValue)
            end
            -- 发展值补满
            self.developValue = allianceCity.Prosperous
            if callback then
                callback()
            end
        end
    end
    socketHelper:allianceDomainBuyDevelop(onRequestEnd,playerVoApi:getPlayerAid(),costType,costValue)
end

--得到当前的破译次数
function allianceDomainVoApi:getCrackNum()
    if self.crackTime and self.crackTime > 0 and G_getWeeTs(self.crackTime) ~= G_getWeeTs(base.serverTime) then
        self.crackNum = 0
        self.crackTime = 0
    end

    return self.crackNum
end

--得到当前破译的花费
function allianceDomainVoApi:getCrackCost()
    local crackNum = self:getCrackNum()
    if crackNum < allianceCity.worshipFreeNum then
        return 0
    end
    return (crackNum - allianceCity.worshipFreeNum + 1) * allianceCity.worshipCost
end

function allianceDomainVoApi:getCrackState()
    local crackCD = -1 ---1 不可破译 >=0 为破译CD  0 当前可破译
    local isFree = 0--0非免费 1免费
    local crackNum = self:getCrackNum()

    if crackNum <= allianceCity.worshipFreeNum then
        if crackNum == allianceCity.worshipFreeNum then
            isFree = 0
        else
            isFree = 1
        end

        crackCD = (self.crackTime + allianceCity.worshipIntervalTime - base.serverTime)
        if crackCD < 0 then
            crackCD = 0   
        end
    elseif crackNum > allianceCity.worshipFreeNum and crackNum < allianceCity.worshipFreeNum + allianceCity.worshipCostLimit then
        isFree = 0
        crackCD = 0
    end
    return crackCD,isFree
end

--控制台密码破译
function allianceDomainVoApi:controlCrack(callback)
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance then
        local crackCD,isFree = self:getCrackState()
        if crackCD ~= 0 then--破译次数已用完 或 CD时间进行中
           do return end
        end 

        local costGem = 0
        if isFree == 0 then--不免费时要判断钻石是否足够
            costGem=self:getCrackCost()
            if playerVoApi:getGems() < costGem then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noEnoughGold"),30)
                do return end
            end
        end

        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data then
                    if sData.data.curpower then
                        self.enery = sData.data.curpower
                    end
                    local atmember = sData.data.atmember
                    if atmember then
                        self:formatMemberData(atmember)
                    end
                    playerVoApi:setGems(playerVoApi:getGems() - costGem)
                    local getRewardTip
                    if sData.data.addpower then
                        getRewardTip = getlocal("allianceDomain_enery").."x"..sData.data.addpower
                    end
                    if sData.data.addseacoin then
                        if getRewardTip == nil then
                            getRewardTip = ""
                        else
                            getRewardTip = getRewardTip..","
                        end
                        getRewardTip = getRewardTip..getlocal("allianceDomain_money").."x"..sData.data.addseacoin
                    end
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("you_get_title")..":"..getRewardTip,30)
                end
                if callback then
                    callback()
                end
                print("~~~~~~~~~~破译成功！！！~~~~~~~~~~")
            end
        end
        socketHelper:allianceDomainCrack(selfAlliance.aid,isFree,onRequestEnd)
    end
end
-------------------------------资源相关操作-------------------------------------
--获得基础资源（钢铁）
function allianceDomainVoApi:getSteel()
    if self.steel then
        return self.steel
    end
    return 0
end

--获得基础资源（铝）
function allianceDomainVoApi:getAl()
    if self.al then
        return self.al
    end
    return 0
end

--获得基础资源（钛）
function allianceDomainVoApi:getTi()
    if self.ti then
        return self.ti
    end
    return 0
end

--获得基础资源（石油）
function allianceDomainVoApi:getOil()
    if self.oil then
        return self.oil
    end
    return 0
end

function allianceDomainVoApi:getUranium()
    if self.uranium then
        return self.uranium
    end
    return 0
end

function allianceDomainVoApi:getNaturalGas()
    if self.naturalGas then
        return self.naturalGas
    end
    return 0
end

function allianceDomainVoApi:getNewResR8()
    if self.newResR8 then
        return self.newResR8
    end
    return 0
end

function allianceDomainVoApi:addUranium(r6)
    if r6 then
        if self.uranium then
            self.uranium = self.uranium + r6
        else
            self.uranium = r6
        end
    end
end

function allianceDomainVoApi:addNaturalGas(r7)
    if r7 then
        if self.naturalGas then
            self.naturalGas = self.naturalGas + r7
        else
            self.naturalGas = r7
        end
    end
    return 0
end

function allianceDomainVoApi:addNewResR8(r8)
    if r8 then
        if self.newResR8 then
            self.newResR8 = self.newResR8 + r8
        else
            self.newResR8 = r8
        end
    end
    return 0
end

function allianceDomainVoApi:updateBaseResources(steel,al,ti,oil)
    self.steel=steel--基础资源 钢铁
    self.al=al--基础资源 铝
    self.ti=ti--基础资源 钛
    self.oil=oil--基础资源 石油
end

--得到某种资源的名字和图标，rType资源类型
function allianceDomainVoApi:getResourceNameByType(rType)
    local rName,rPic,aType
    if rType == "aPoint" then--军团资金
        rName = getlocal("alliance_funds")
        rPic = "aD_alliancePoint.png"--todo
    elseif rType == "enery" then -- 能量
        rName =getlocal("allianceDomain_enery")
        rPic = nil
    elseif rType == "ur" then -- 铀
        rName = getlocal("allianceDomain_Res_uranium")
        rPic = "aD_r6.png"----todo
    elseif rType == "gas" then --天然气
        rName = getlocal("allianceDomain_Res_naturalGas")
        rPic =  "aD_r7.png"--todo
    elseif rType == "steel" then--钢铁
        rName = getlocal("metal")
        rPic = "resource_r1.png"--"resourse_normal_metal.png"
        aType = "r1"
    elseif rType == "al" then--铝矿
        rName = getlocal("oil")
        rPic = "resource_r2.png"--"resourse_normal_oil.png"
        aType = "r2"
    elseif rType == "ti" then--钛矿
        rName = getlocal("silicon")
        rPic = "resource_r3.png"--"resourse_normal_silicon.png"
        aType = "r3"
    elseif rType == "oil" then--石油
        rName = getlocal("uranium")
        rPic = "resource_r4.png"----"resourse_normal_uranium.png"
        aType = "r4"
    end
    return rName,rPic,aType
end
--获得所有的资源信息
function allianceDomainVoApi:getAllResources(bid)
    local bagBuildVo = self:getBuildiingVoByBId(bid)--仓库
    local buildLevel = 0
    if bagBuildVo then
        buildLevel = bagBuildVo.level
    end
    local buildCfg = self:getBuildingCfgByType(2)
    local resTab = {
        {"steel",self.steel and self.steel or 0,buildLevel > 0 and buildCfg.storageSteel[buildLevel] or 0},
        {"al",self.al and self.al or 0,buildLevel > 0 and buildCfg.storageAl[buildLevel] or 0},
        {"ti",self.ti and self.ti or 0,buildLevel > 0 and buildCfg.storageTi[buildLevel] or 0},
        {"oil",self.oil and self.oil or 0,buildLevel > 0 and buildCfg.storageOil[buildLevel] or 0},
        {"ur",self.uranium and self.uranium or 0,buildLevel > 0 and buildCfg.storageUr[buildLevel] or 0},
        {"gas",self.naturalGas and self.naturalGas or 0,buildLevel > 0 and buildCfg.storageGas[buildLevel] or 0}
    }
    return resTab
end
--获得基础的资源信息
function allianceDomainVoApi:getBaseResources()
    local resTab = {
        {"steel",self.steel and self.steel or 0},
        {"al",self.al and self.al or 0},
        {"ti",self.ti and self.ti or 0},
        {"oil",self.oil and self.oil or 0},
    }
    return resTab
end

function allianceDomainVoApi:getAllotMemberList(callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                if sData.data and sData.data.list then
                    callback(sData.data.list)
                end
            end
        end
    end
    socketHelper:allianceDomainAllotList(requestCallBack,playerVoApi:getPlayerAid())
end

--获得某军团成员可以分配的最大资源量
function allianceDomainVoApi:getCanGetResources(buildValue)
    return 1000 + 100 * buildValue
end


--资源分配(memberId 成员ID steel,al,ti,oil分配的资源)
function allianceDomainVoApi:allotResource(memberId,resTb,callback)
    local resource = {}
    for k,v in pairs(resTb) do
        resource[v[4]] = v[2]
    end
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            -- 当前资源
            local nowResTb = self:getBaseResources()
            -- 减去分配的
            for k,v in pairs(resource) do
                local resIdx = tonumber(RemoveFirstChar(k))
                if resIdx then
                    nowResTb[resIdx][2] = nowResTb[resIdx][2]-v
                end
            end
            -- 更新资源数
            self:updateBaseResources(nowResTb[1][2],nowResTb[2][2],nowResTb[3][2],nowResTb[4][2])
            if callback then
                callback()
            end
        end
    end
    socketHelper:allianceDomainAllotResource(playerVoApi:getPlayerAid(),tonumber(memberId),resource,onRequestEnd)  
end

--得到矿点的最大资源产出
function allianceDomainVoApi:getResMaxProduce(bid)
    local buildVo = self:getBuildiingVoByBId(bid)
    if buildVo then
        local level = buildVo.level
        local color = buildVo.color
        local buildCfg = self:getBuildingCfgByType(buildVo.type)
        if buildCfg[color] and level > 0 and level <= SizeOfTable(buildCfg[color]) then
            return buildCfg[color][level]
        end
    end
    return 0
end

--得到矿点的采集时间
-- function allianceDomainVoApi:getProduceTime()
--     return 2
-- end

--得到矿点每天的自动刷新时间
function allianceDomainVoApi:getRefreshTimeEveryDay()
    local time = G_getWeeTs(base.serverTime) + allianceCity.pubCollectTime[1] * 3600 + allianceCity.pubCollectTime[2] * 60
    if base.serverTime <= time then
        return time   
    end
    return time + 86400
end

--得到当前特殊矿采集时间状态（0可采集，1 不可采集，不可刷新  2 可刷新）
function allianceDomainVoApi:getCollectState()
    local zeroTime = G_getWeeTs(base.serverTime)
    local timeState = 0
    --锁矿时间
    -- lockCollect={{4,0},{8,00}},
    local lockStart = allianceCity.lockCollect[1][1] * 3600 + allianceCity.lockCollect[1][2] * 60
    local lockEnd = allianceCity.lockCollect[2][1] * 3600 + allianceCity.lockCollect[2][2] * 60
    
    --维护时间
    -- lockToCollect={{6,0},{8,00},},
    local refreshStart = allianceCity.lockToCollect[1][1] * 3600 + allianceCity.lockToCollect[1][2] * 60
    local refreshEnd = allianceCity.lockToCollect[2][1] * 3600 + allianceCity.lockToCollect[2][2] * 60
    
    -- mainTime={{6,0},{6,20},},
    local mainStart = allianceCity.mainTime[1][1] * 3600 + allianceCity.mainTime[1][2] * 60
    local mainEnd = allianceCity.mainTime[2][1] * 3600 + allianceCity.mainTime[2][2] * 60

    local currentTs = base.serverTime - zeroTime

    if currentTs > mainStart and currentTs <= mainEnd then
        timeState = 1
    elseif currentTs > refreshStart and currentTs <= refreshEnd then
        local flag = self:getResRefreshFlag()
        if flag == 1 then
            timeState = 0
        else
            timeState = 2
        end
    elseif currentTs >= lockStart and currentTs <= lockEnd then
        timeState = 1
    end

    return timeState
end

function allianceDomainVoApi:getTodayCollectNum()
    --print("~~~~~~~~~~~~~%%%%%%: ",self.collectNum,self.collectTs)
    if self.collectNum == nil then
        self.collectNum = 0
        self.collectTs = 0
    end

    if self.collectTs and self.collectTs ~= G_getWeeTs(base.serverTime) then
        self.collectNum = 0
        self.collectTs = 0
    end

    return self.collectNum
end

--今日剩余采集次数
function allianceDomainVoApi:getTodayLastCollectNum()
    local num = self:getTodayCollectNum()
    if num >= allianceCity.collectNum then
        return 0
    end
    return allianceCity.collectNum - num
end

--获得矿点的剩余免费刷新次数
function allianceDomainVoApi:getFreeRefreshTime()
    if self.resourseRefreshTs and self.resourseRefreshTs > 0 and self.resourseRefreshTs ~= G_getWeeTs(base.serverTime) then
        self.resourseRefreshNum = 0
        self.resourseRefreshFlag = 0
    end
    if self.resourseRefreshNum < allianceCity.freeNum then
        return allianceCity.freeNum - self.resourseRefreshNum
    end
    return 0
end

function allianceDomainVoApi:getResRefreshFlag()
    if self.resourseRefreshTs and self.resourseRefreshTs > 0 and self.resourseRefreshTs ~= G_getWeeTs(base.serverTime) then
        self.resourseRefreshNum = 0
        self.resourseRefreshFlag = 0
    end
    return self.resourseRefreshFlag
end


function allianceDomainVoApi:getRefreshCost()
    local freeNum = self:getFreeRefreshTime()
    local costGem = 0
    if freeNum == 0 then
        costGem = allianceCity.refreshCost+(self.resourseRefreshNum-allianceCity.freeNum)*allianceCity.refreshValue --此次刷新需要消耗的军团资金
    end
    return costGem
end

--刷新特殊矿（铀、天然气）
function allianceDomainVoApi:refreshResource(callback,layerNum)
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance then
        local role = tonumber(selfAlliance.role)
        if role == 2 then--只有军团长才可以刷新矿
            local timeState = self:getCollectState() --矿点操作状态
            if timeState == 2 then
                if self.resourseRefreshFlag == 0 then
                    local canRefresh = false
                    local freeNum = self:getFreeRefreshTime()
                    local costGem = self:getRefreshCost()
                    if playerVoApi:getGems() >= costGem then
                        canRefresh = true
                    end

                    if canRefresh == true then
                        local function sureToRefresh()
                            local function onRequestEnd(fn,data)
                                local ret,sData=base:checkServerData(data)
                                if ret==true then
                                    print("~~~~~~~~~~刷新成功！！！~~~~~~~~~~")
                                    if sData and sData.data and sData.data.territory then
                                        local data = sData.data.territory
                                        self:formatData(data)
                                    end
                                    if costGem > 0 then
                                        playerVoApi:setGems(playerVoApi:getGems() - costGem)
                                    end
                                    if callback then
                                        callback()
                                    end
                                elseif sData.ret==-1975 then
                                    print("刷新失败~~~")--资金不足
                                end
                            end
                            socketHelper:allianceDomainRefreshResource(selfAlliance.aid,onRequestEnd)
                        end
                        if costGem > 0 then
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToRefresh,getlocal("dialog_title_prompt"),getlocal("allianceDomain_resourceRefresh",{costGem}),nil,layerNum+1)
                        else
                            sureToRefresh()
                        end
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem"),30)
                    end
                else
                    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_refreshNoTip2"),30)
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_refreshNoTip"),30)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_refreshRoleTip"),30)
        end
    end
end

--确定特殊矿的刷新
function allianceDomainVoApi:refreshResourceSure(layerNum,callback)
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance then
        local role = tonumber(selfAlliance.role)
        if role == 2 then--只有军团长才可以刷新矿
            local timeState = self:getCollectState() --矿点操作状态
            if timeState == 2 then
                if self.resourseRefreshFlag == 0 then
                    local function onRequestEnd(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            print("~~~~~~~~~~刷新成功！！！~~~~~~~~~~")
                            self.resourseRefreshFlag = 1
                            if callback then
                                callback()
                            end
                        elseif sData.ret==-1975 then
                            print("刷新失败~~~")--资金不足
                        end
                    end
                    socketHelper:allianceDomainRefreshResourceSure(onRequestEnd)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_refreshNoTip2"),30)
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_refreshNoTip"),30)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_refreshRoleTip"),30)
        end
    end
end

-------------------------------配置相关操作-------------------------------------
function allianceDomainVoApi:getBuildingMaxLvByType(btype)
    local cfg = allianceBuid.buildType[btype]
    if cfg.maxLevel then
        return cfg.maxLevel
    end
    return 0
end

function allianceDomainVoApi:getBuildingNameByType(btype,bLv)
    local cfg = allianceBuid.buildType[btype]
    if bLv and bLv > 0 then
        local leftParth = "("
        if G_getCurChoseLanguage() =="tu" then --土耳其要求
            leftParth =" ("
        end
        return getlocal(cfg.allianceBuildName)..leftParth..G_LV()..bLv..")"
    end
    return getlocal(cfg.allianceBuildName)
end

function allianceDomainVoApi:getBuildingDescByType(btype)
    local cfg = allianceBuid.buildType[btype]
    if cfg.allianceBuildDes then
        return getlocal(cfg.allianceBuildDes)
    end
    return getlocal("alliance_build_des_"..btype)
end

function allianceDomainVoApi:getBuildingCfgByType(btype)
    return allianceBuid.buildValue[btype]
end

function allianceDomainVoApi:getBuildingIconByTypeAndLv(btype,level)
    return "ad_build_"..btype..".png"
end

--获取领地范围
function allianceDomainVoApi:getAreaRange(level)
    if level == nil then
        local buildVo = self:getMaxLvBuildingVoByType(1)
        if buildVo then
            level = buildVo.level
        end
    end
    local buildCfg = self:getBuildingCfgByType(1)
    if buildCfg and level and buildCfg.range and level > 0 and level <= SizeOfTable(buildCfg.range) then
        return buildCfg.range[level]
    end
    return 0
end

--获取特殊矿等级
function allianceDomainVoApi:getResLevel(level)
    local buildCfg = self:getBuildingCfgByType(3)
    if buildCfg and level and buildCfg.mineLevel and level > 0 and level <= SizeOfTable(buildCfg.mineLevel) then
        return buildCfg.mineLevel[level]
    end
    return 0
end

--获取特殊矿等级
function allianceDomainVoApi:getResColor(level)
    local buildCfg = self:getBuildingCfgByType(3)
    if buildCfg and level and buildCfg.mineQuality and level > 0 and level <= SizeOfTable(buildCfg.mineQuality) then
        return buildCfg.mineQuality[level]
    end
    return {}
end

--获取建造时间
function allianceDomainVoApi:getBuildingTime(btype,level)
    local buildCfg = self:getBuildingCfgByType(btype)
    if buildCfg and buildCfg.time and level <= SizeOfTable(buildCfg.time) then
        return buildCfg.time[level]
    end
    return 0
end


--得到最大耐久度
function allianceDomainVoApi:getBuildMaxDurable(btype,level)
    local buildCfg = self:getBuildingCfgByType(btype)
    if buildCfg and buildCfg.Durable and level > 0 and level <= SizeOfTable(buildCfg.Durable) then
        return buildCfg.Durable[level]
    end
    return 0
end

--得到仓库增加的载重量
function allianceDomainVoApi:getBuildLoad(level)
    local buildCfg = self:getBuildingCfgByType(2)
    if buildCfg and buildCfg.buff2 and level > 0 and level <= SizeOfTable(buildCfg.buff2) then
        return buildCfg.buff2[level]
    end
    return 0
end

--根据排名获得捕获海盗的军团奖励
function allianceDomainVoApi:getRebelRewardByRank(rank)
    rank = tonumber(rank)
    local rewardCfg = allianceCity.allianceRank.rankReward
    for i=1,SizeOfTable(rewardCfg) do
        local rankArea = rewardCfg[i][1]
        if rank >= tonumber(rankArea[1]) and rank <= tonumber(rankArea[2]) then
            return FormatItem(rewardCfg[i][2])
        end
    end
    return nil
end

--根据排名获得捕获海盗的个人奖励
function allianceDomainVoApi:getRebelRewardPersonByRank(rank)
    rank = tonumber(rank)
    local rewardCfg = allianceCity.personRank.rankReward
    for i=1,SizeOfTable(rewardCfg) do
        local rankArea = rewardCfg[i][1]
        if rank >= tonumber(rankArea[1]) and rank <= tonumber(rankArea[2]) then
            return FormatItem(rewardCfg[i][2])
        end
    end
    return nil
end

--获得最大发展值
function allianceDomainVoApi:getMaxDevelop()
    return allianceCity.Prosperous
end

function allianceDomainVoApi:getBuyDevelopCost()
    local max = allianceDomainVoApi:getMaxDevelop()
    local buyNum = 0
    if self.developValue < max then
        buyNum = max - self.developValue
    end
    local costGem,costPoint = self:computeRecoveryCost()
    return buyNum,costGem,costPoint
end

function allianceDomainVoApi:getCollectTime()
    return allianceCity.collectTime
end

--根据index返回颜色值
function allianceDomainVoApi:getColorByIndex(index)
    if index == 2 then
        return G_ColorEquipGreen
    elseif index == 3 then
        return G_ColorEquipBlue
    elseif index == 4 then
        return G_ColorEquipPurple
    elseif index == 5 then
        return G_ColorEquipOrange
    end
    return G_ColorWhite
end


function allianceDomainVoApi:getBuffValue()
    local att,speed = allianceCity.areaBuff[1],allianceCity.areaBuff[2]
    return att,speed
end


function allianceDomainVoApi:getTimeStr(h,m)
    if h < 10 then
        h = "0"..h
    end

    if m < 10 then
        m = "0"..m
    end
    return h..":"..m
end

-------------------------------建筑相关操作-------------------------------------
function allianceDomainVoApi:initBuildings(data)
	require "luascript/script/game/gamemodel/alliance/allianceDomain/allianceDomainVo"
    for k,v in pairs(data) do
        local tmpVo = allianceDomainVo:new(k)
        tmpVo:initWithData(v.type,v.lv)
        if v.type == 4 or v.type == 5 then
            tmpVo:setColor(v.q)
        end
        self.allBuildings[k] = tmpVo
    end
end

function allianceDomainVoApi:updateBuild(id,t,l,s)
     local tmpVo=self.allBuildings[id]
     tmpVo:initWithData(t,l,s)
end

function allianceDomainVoApi:getBuildiingVoByBId(id)
    if id then
         return self.allBuildings[id]
    end
    return nil
end


function allianceDomainVoApi:getBuildingVoHaveByBtype(btype)
     local resultTb={}
     for k,v in pairs(self.allBuildings) do
        
         if v.type==btype and v.level>0 then
             table.insert(resultTb,v)
         end
     end
     return resultTb
end

function allianceDomainVoApi:getBuildingVoByBtype(btype)
     local resultTb={}
     for k,v in pairs(self.allBuildings) do
         if v.type==btype then
             table.insert(resultTb,v)
         end
     end
     return resultTb
end
--判断是否有某种建筑
function allianceDomainVoApi:getBuildingVoIsBuildByBtype(btype)
    local resultTb=self:getBuildingVoByBtype(btype)
    local result=false
    for k,v in pairs(resultTb) do
        if v.level>0 then
            result=true
        end
    end
     
    return result
end

function allianceDomainVoApi:getMaxLvBuildingVoByType(bType)
    local result
    for k,v in pairs(self.allBuildings) do
        if v.type==bType then
            if result and result.level < v.level then
                result = v
            elseif result == nil then
                result = v
            end
        end
    end
    return result
end

function allianceDomainVoApi:checkIfBuildCanUpgrade(id,btype)
    if self.areaStatus == 1 then--当前领地状态正常才可以升级
        local buildVo = self:getBuildiingVoByBId(id)
        local maxLevel = self:getBuildingMaxLvByType(btype)
        --判断建筑状态是否可以升级+等级未达到最大
        local slot = allianceDomainSlotVoApi:getSlotByBid(id)
        if slot and base.serverTime > slot.st and base.serverTime < slot.et then
            return false
        end

        if buildVo and buildVo.level < maxLevel then
            return true
        elseif buildVo == nil then
            return true
        end
    end
    return false
end

--btype建筑类型,bLv 建筑等级
function allianceDomainVoApi:getUpgradeBuildRequire(btype,bLv)
    local buildCfg =  self:getBuildingCfgByType(btype)
    local costTb = {}
    if buildCfg.upLimit and bLv <= SizeOfTable(buildCfg.upLimit) and buildCfg.upLimit[bLv] ~= 0 then
        table.insert(costTb,{"upLimit",buildCfg.upLimit[bLv][2],buildCfg.upLimit[bLv][1]})
    end

    local needType = {"steel","al","ti","oil","ur","gas"}
    for i=1,SizeOfTable(needType) do
        local typeName = needType[i]
        if buildCfg[typeName] and bLv <= SizeOfTable(buildCfg[typeName]) and buildCfg[typeName][bLv] ~= 0 then
            table.insert(costTb,{typeName,buildCfg[typeName][bLv]})
        end
    end
    return costTb
end

function allianceDomainVoApi:getUpgradeBuildRequireById(id)
    local buildVo = self:getBuildiingVoByBId(id)
    if buildVo then
        return self:getUpgradeBuildRequire(buildVo.type,buildVo.level + 1)
    end
    return nil
end

function allianceDomainVoApi:checkUpgradeRequire(btype,bLv)
    --升级需要的
    local needTb=self:getUpgradeBuildRequire(btype,bLv)
    --升级所需每项是否满足条件
    local results={}
    --升级最终结果，是否所有条件都满足
    local result=true
    --升级所需每项的当前值
    local have={}
    if needTb then
        for i=1,SizeOfTable(needTb) do
            local costTb = needTb[i]
            local costType = costTb[1]
            if costType == "upLimit" then --建筑等级
                local limitBuild = self:getMaxLvBuildingVoByType(costTb[3])
                if limitBuild then
                    have[i] = limitBuild.level
                else
                    have[i] = 0
                end
            elseif costType == "ur" then -- 铀
                have[i] = self.uranium
            elseif costType == "gas" then --天然气
                have[i] = self.naturalGas
            -- elseif costType == "alPoint" then --军团资金
            --     local selfAlliance=allianceVoApi:getSelfAlliance()
            --     if(selfAlliance~=nil)then
            --         have[i] = selfAlliance.point
            --     else
            --         have[i] = 0
            --     end
            elseif costType == "steel" then--钢铁
                have[i] = self.steel
            elseif costType == "al" then--铝矿
                have[i] = self.al
            elseif costType == "ti" then--钛矿
                have[i] = self.ti
            elseif costType == "oil" then--石油
                have[i] = self.oil
            end

            if costTb[2] > have[i] then
                results[i]=false
                result=false
            else
                results[i]=true
            end  
        end
    end

    return needTb,result,results,have
end


function allianceDomainVoApi:checkUpgradeRequireById(id,btype)
    local buildVo = self:getBuildiingVoByBId(id)
    if buildVo then--已建造
        return self:checkUpgradeRequire(buildVo.type,buildVo.level + 1)
    else--未建造
        return self:checkUpgradeRequire(btype,1)
    end
    return nil
end


--建筑建造/升级
function allianceDomainVoApi:buildUpgrade(id,btype,callback)
    print("~~~~~~~~~buildUpgrade~~~~~~~~~~~~")
    local buildVo = self:getBuildiingVoByBId(id)
    local currentLv = 0
    if buildVo then
        currentLv = buildVo.level
    end
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance then
        if self:checkIfBuildCanUpgrade(id,btype) == true then --判断外部条件限制
            -- print("~~~~~~~~可以升级~~~~~~")
            local needTb,result,results,have = self:checkUpgradeRequire(btype,currentLv+1)
            if result == true then --判断资源是否足够
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        -- print("~~~~~~~~~~升级成功！！！~~~~~~~~~~")
                        if sData and sData.data and sData.data.territory then
                            local data = sData.data.territory
                            self:formatData(data)
                        end
                        if callback then
                            callback()
                        end
                    end
                end
                socketHelper:allianceDomainBuildUpgrade(selfAlliance.aid,id,onRequestEnd)
            end
        end
    end
end

--取消建筑建造/升级
function allianceDomainVoApi:cancelUpgrade(id,callback)
    print("~~~~~~~~~cancelUpgrade~~~~~~~~~~~~")
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance then
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                print("~~~~~~~~~~取消升级成功！！！~~~~~~~~~~")
                if sData and sData.data and sData.data.territory then
                    local data = sData.data.territory
                    self:formatData(data)
                end
                --todo 换图
                if callback then
                    callback()
                end
            end
        end
        socketHelper:allianceDomainCancelUpgrade(selfAlliance.aid,id,onRequestEnd)
    end
end


function allianceDomainVoApi:afterBuildUpgrade(bid)
    local buildVo = self:getBuildiingVoByBId(bid)
    if buildVo then
        if self.detailSDialog then
            self.detailSDialog:update(bid,buildVo.level)
        end

        if buildVo.type == 1 then--主基地升级完成
            if self.taskDialog then
                self.taskDialog:update()
            end
        elseif buildVo.type == 2 then--仓库
            if self.bagSmallDialog then
                self.bagSmallDialog:update()
            end
        elseif buildVo.type == 3 then--控制台
            if self.controlSD then
                self.controlSD:update()
            end
            if self.collectSmallDialog then
                self.collectSmallDialog:update()
            end
        elseif buildVo.type == 4 or buildVo.type == 5 then--铀矿/天然气
            if self.collectSmallDialog then
                self.collectSmallDialog:update()
            end
        end
    end
end

--主基地升级之后提升解锁建筑
function allianceDomainVoApi:unlockBuildingTip()
    -- local buildVo=self:getBuildiingVoByBId(1)
    -- local jsAreas= homeCfg.pIndexArrayByLevel
    -- for k,v in pairs(jsAreas) do
    --     local infoTb=v
    --     if k==buildVo.level then 
    --         for i=1,#infoTb do
    --             local tmpBuild=self.allBuildings[tonumber(infoTb[i])]
    --             if tmpBuild.id<16 then
    --                 smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("command_finish_tip_"..buildVo.level),28)
    --             end
    --         end
    --     end
    -- end
end


--获取正在升级的建筑剩余时间
function allianceDomainVoApi:getUpgradeLeftTime(bid)
    return allianceDomainSlotVoApi:getSlotLeftTimeByBid(bid)
end



-------------------------------任务相关-------------------------------------
--获取任务配置：tType 军团 或个人  tId 任务id
function allianceDomainVoApi:getTaskCfg(tType,tId,tIndex)
    local taskList = allianceCity.task.taskList[tType]
    return taskList[tId].list[tIndex]
end

--获取任务配置的完成量
-- function allianceDomainVoApi:getTaskCfgNum(tType,tId,tIndex)
--     tType = tonumber(tType)
--     tId = tonumber(tId)
--     tIndex = tonumber(tIndex)
--     local taskList = allianceCity.task.taskList[tType]
--     local list = taskList[tId].list
--     local baseValue = list[tIndex][1]
--     local value = baseValue
--     if tId == 1 then--为军团仓库提供天然气
--         local buildVo = self:getMaxLvBuildingVoByType(5)
--         local buildCfg = self:getBuildingCfgByType(5)
--         local level = 1
--         if buildVo and buildVo.level > 1 then
--             level = buildVo.level
--         end
--         value =  math.floor(buildCfg[3][level] * baseValue)
--     elseif tId == 2 then--为军团仓库提供铀
--         local buildVo = self:getMaxLvBuildingVoByType(4)
--         local buildCfg = self:getBuildingCfgByType(4)
--         local level = 1
--         if buildVo and buildVo.level > 1 then
--             level = buildVo.level
--         end
--         value = math.floor(buildCfg[3][level] * baseValue)
--     elseif tType == 1 and (tId == 3 or tId == 4) then--3 累计采集四项基础资源一定数量/4 获得一定量的军功
--         local buildVo = self:getMaxLvBuildingVoByType(1)
--         local level = 1
--         if buildVo and buildVo.level > 1 then
--             level = buildVo.level
--         end
--         value = math.floor(level * baseValue)
--     elseif tType == 2 and tId == 3 then
--         local buildVo = self:getMaxLvBuildingVoByType(1)
--         local level = 1
--         if buildVo and buildVo.level > 1 then
--             level = buildVo.level
--         end
--         value = math.floor((baseValue + level)*(7.2+(level-1)*0.384))
--     elseif tType == 2 and (tId == 4 or tId == 6) then
--         local buildVo = self:getMaxLvBuildingVoByType(1)
--         local level = 1
--         if buildVo and buildVo.level > 1 then
--             level = buildVo.level
--         end
--         value = math.floor(baseValue*(7.2+(level-1)*0.384))
--     end
--     return value
-- end

--tType 军团 或个人  tId 任务id  
function allianceDomainVoApi:getTaskDescAndIcon(taskData)
    local tType = taskData.type
    local tId = taskData.sid
    local tIndex = taskData.sIndex
    
    local value = taskData.num--self:getTaskCfgNum(tType,tId,tIndex)
    if tId == 1 or tId == 2 or (tId == 3 and tType == 1) or (tId == 5 and tType == 2) then
        value = FormatNumber(value)
    end
    local tDesc = getlocal("allianceDomain_task_"..tType.."_"..tId,{value})

    local addPic,addScale
    if tId == 4 and tType == 1 then
        addPic = "rpCoin.png"
        addScale = 0.6
    elseif tId == 1 then
        addPic = "aD_r7.png"
        addScale = 2
    elseif tId == 2 then
        addPic = "aD_r6.png"
        addScale = 2
    elseif (tId == 3 and tType == 1) or (tId == 5 and tType == 2) then
        addPic = "giftBox.png"
        addScale = 0.5
    elseif tId == 5 and tType == 1 then
        addPic = "tank2accessory_2.png"
        addScale = 0.8
    elseif tId == 3 and tType == 2 then
        addPic = "aD_enery2.png"
        addScale = 0.3
    elseif tId == 4 and tType == 2 then
        addPic = "aD_allianceDonate.png"
        addScale = 1.5
    end
    local bgIcon = "equipBg_gray.png"--"greenBg.png"
    if tIndex == 2 then
        bgIcon = "equipBg_green.png"--"blueBg.png"
    elseif tIndex == 3 then
        bgIcon = "equipBg_blue.png"--"purpleBg.png"
    elseif tIndex == 4 then
        bgIcon = "equipBg_purple.png"--"orangeBg.png"
    end
    local tIcon = CCSprite:createWithSpriteFrameName(bgIcon)
    if addPic then
        local addIcon = CCSprite:createWithSpriteFrameName(addPic)
        addIcon:setPosition(getCenterPoint(tIcon))
        addIcon:setScale(addScale)
        tIcon:addChild(addIcon)
    end
    return tDesc,tIcon
end

function allianceDomainVoApi:getTaskRewardTb(tType,tId,tIndex)
    local aTaskReward = {ad={}}
    local pTaskReward = {ad={}}
    local taskCfg = allianceDomainVoApi:getTaskCfg(tType,tId,tIndex)
    if taskCfg then
        local index = 1
        if taskCfg[2] and type(taskCfg[2]) == "table" then
            local g1Cfg = taskCfg[2]
            local g1 = {}
            g1[g1Cfg[1]] = g1Cfg[2]
            g1.index = index
            table.insert(pTaskReward.ad,g1)
        end

        if taskCfg[3] and type(taskCfg[3]) == "table" then
            local len = SizeOfTable(taskCfg[3])
            for i=1,len do
                local rCfg = taskCfg[3][i]
                local r = {}
                r[rCfg[1]] = rCfg[2]
                r.index = index
                table.insert(aTaskReward.ad,r)
            end
        end
    end
    return aTaskReward,pTaskReward
end

function allianceDomainVoApi:getTaskRewardTbAll(tType,tId,tIndex)
    local taskReward = {ad={}}
    local taskCfg = allianceDomainVoApi:getTaskCfg(tType,tId,tIndex)
    if taskCfg then
        local index = 1
        if taskCfg[2] and type(taskCfg[2]) == "table" then
            local g1Cfg = taskCfg[2]
            local g1 = {}
            g1[g1Cfg[1]] = g1Cfg[2]
            g1.index = index
            table.insert(taskReward.ad,g1)
        end

        if taskCfg[3] and type(taskCfg[3]) == "table" then
            local len = SizeOfTable(taskCfg[3])
            for i=1,len do
                local rCfg = taskCfg[3][i]
                local r = {}
                r[rCfg[1]] = rCfg[2]
                r.index = index
                table.insert(taskReward.ad,r)
            end
        end
    end
    return taskReward
end

function allianceDomainVoApi:getTaskResetTs()
    return G_getWeeTs(base.serverTime) + allianceCity.pubTaskTime[1]*3600 + allianceCity.pubTaskTime[2]*60
end


function allianceDomainVoApi:getTaskPublicTs()
    return G_getWeeTs(base.serverTime) + allianceCity.realPubTaskTime[1]*3600 + allianceCity.realPubTaskTime[2]*60
end

--返回任务的剩余可刷新次数以及再次刷新时的花费
function allianceDomainVoApi:getTaskRefreshNum()
    local num,cost = 0,0
    local zeroTime = G_getWeeTs(base.serverTime)
    if self.taskRefreshTs and self.taskRefreshTs > 0 and self.taskRefreshTs < zeroTime then
        self.taskRefreshNum = 0
    end
    if self.taskRefreshNum == nil then
        self.taskRefreshNum = 0
    end
    print("~~~~~~~~~~self.taskRefreshNum: ",self.taskRefreshNum)
    if self.taskRefreshNum < allianceCity.pubTaskNum then
        num = allianceCity.pubTaskNum - self.taskRefreshNum
        cost = 0
    else
        local maxNum = allianceCity.pubTaskNum + allianceCity.pubTaskLimit
        if self.taskRefreshNum < maxNum then
            num = maxNum - self.taskRefreshNum
            cost = allianceCity.pubTaskCost
        end
    end
    return num,cost
end



function allianceDomainVoApi:getAllianceTask()
    return self.allianceTask
end

function allianceDomainVoApi:checkIfReleased()
    local publicTs = allianceDomainVoApi:getTaskPublicTs()
    if base.serverTime > publicTs then
        return true
    else
        
    end
end

function allianceDomainVoApi:getTaskTb()
    return self.taskTb
end


function allianceDomainVoApi:getTaskNextRefreshTime()
    local resetTs = self:getTaskResetTs()
    local taskAutoRefreshTime
    if base.serverTime < resetTs then
        taskAutoRefreshTime = resetTs
    else
        local publicTs = self:getTaskPublicTs()
        if base.serverTime < publicTs then
            taskAutoRefreshTime = publicTs
        else
            taskAutoRefreshTime = resetTs + 86400
        end
    end
    return taskAutoRefreshTime
end 

--初始化任务
function allianceDomainVoApi:getTask(callback)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            print("~~~~~~~~~~任务初始化成功！！！~~~~~~~~~~")
            local taskData = sData.data.personaltask
            self:formatPersonTask(taskData)

            local aTaskData = sData.data.task
            self:formatTaskData(aTaskData)

            if callback then
                callback()
            end
        end
    end
    socketHelper:allianceDomainTaskGet(onRequestEnd)
end

function allianceDomainVoApi:clearTasks()
    if self.taskTb then
        for k,v in pairs(self.taskTb) do
            self.taskTb[k]=nil
        end
    end
    self.taskTb=nil
end

function allianceDomainVoApi:formatPersonTask(data)
    if data then
        self:clearTasks()
        self.taskTb={}
        self.taskReward = {0,0,0}
        if data.rflag then
            self.taskReward = data.rflag
        end
        if data.tk then
            for k,v in pairs(data.tk) do
                require "luascript/script/game/gamemodel/alliance/allianceDomain/allianceDomainTaskVo"
                local vo = allianceDomainTaskVo:new()
                local idArr = Split(v.tid,"_")
                local tid = idArr[1]
                local tIndex = idArr[2]
                vo:initWithData(1,tid,tIndex,v.con,v.cur,self.taskReward[k+1] or 0)
                table.insert(self.taskTb,vo)
            end
        end     
    end
end


function allianceDomainVoApi:resetAllianceTask(taskData,auto)
    if taskData and taskData.tid then
        require "luascript/script/game/gamemodel/alliance/allianceDomain/allianceDomainTaskVo"
        local vo = allianceDomainTaskVo:new()
        local idArr = Split(taskData.tid,"_")
        local tid = idArr[1]
        local tIndex = idArr[2]
        vo:initWithData(2,tid,tIndex,taskData.con,taskData.cur,self.taskReward[1])
        vo:setIsRelease(auto)
        self.allianceTask = vo
    end
end

function allianceDomainVoApi:checkIfCanPublieTask()
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance and tonumber(selfAlliance.role) == 2 then
        return true
    end
    return false
end


--查看任务
function allianceDomainVoApi:viewTask(callback)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            print("~~~~~~~~~~公海领地查看军团任务每个成员的完成量~~~~~~~~~~")
            local percentData = sData.data.contrilist--{{"member1",1},{"member2",2},{"member3",3}}--
            if callback then
                callback(percentData)
            end
        end
    end
    socketHelper:allianceDomainTaskView(onRequestEnd)
end


--获取可发布任务列表
function allianceDomainVoApi:getReleaseTask(callback)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local tData = sData.data.task
            self.taskReleaseList = {}
            if tData then
                for k,v in pairs(tData) do
                    local idArr = Split(k,"_")
                    local tid = idArr[1]
                    local tIndex = idArr[2]
                    local value = tonumber(v)--self:getTaskCfgNum(2,tid,tIndex)
                    require "luascript/script/game/gamemodel/alliance/allianceDomain/allianceDomainTaskVo"
                    local vo = allianceDomainTaskVo:new()
                    vo:initWithData(2,tid,tIndex,value,0,0)
                    table.insert(self.taskReleaseList,vo)
                end
            end
            if callback then
                callback(self.taskReleaseList)
            end
        end
    end
    socketHelper:allianceDomainReleaseTaskGet(onRequestEnd)
end

--军团长发布军团任务
function allianceDomainVoApi:releaseAllianceTask(tId,tTotal,callback)
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance then
        local role = tonumber(selfAlliance.role)
        if role == 2 then--只有军团长才可以刷新
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    print("~~~~~~~~~~军团任务发布成功！！！~~~~~~~~~~")
                    local idArr = Split(tId,"_")
                    local id = idArr[1]
                    local index = idArr[2]
                    local num = tTotal--self:getTaskCfgNum(2,id,index)
                    local taskData = {tid=tId,cur=0,con=num}
                    self:resetAllianceTask(taskData,1)
                    if self.taskDialog then
                        self.taskDialog:refresh()
                    end
                    if callback then
                        callback()
                    end
                end
            end
            socketHelper:allianceDomainReleaseTask(tId,selfAlliance.aid,onRequestEnd)
        end
    end
end

--军团长刷新可发布军团任务列表
function allianceDomainVoApi:refreshTaskList(callback,layerNum)
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance then
        local role = tonumber(selfAlliance.role)
        if role == 2 then--只有军团长才可以刷新
            local num,cost = self:getTaskRefreshNum()
            local function sureToRefresh()
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        -- print("~~~~~~~~~~军团任务刷新成功！！！~~~~~~~~~~")
                        if cost > 0 and playerVoApi:getGems() >= cost then
                            playerVoApi:setGems(playerVoApi:getGems() - cost)
                        end
                        local tData = sData.data.task
                        self:formatTaskData(tData)
                        if callback then
                            -- print("~~~~~~~~~taskList",SizeOfTable(self.taskReleaseList))
                            callback(self.taskReleaseList)
                        end
                    end
                end
                socketHelper:allianceDomainRefreshTask(selfAlliance.aid,onRequestEnd)
            end
            if cost > 0 then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToRefresh,getlocal("dialog_title_prompt"),getlocal("allianceDomain_task_refresh",{cost}),nil,layerNum+1)
            else
                sureToRefresh()
            end
        end
    end
end


--公海领地领取任务奖励
function allianceDomainVoApi:getTaskReward(tType,taskId,taskIndex,callback)
    local selfAlliance = allianceVoApi:getSelfAlliance()
    if selfAlliance then
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local personaltask = sData.data.personaltask
                self:formatPersonTask(personaltask)
                local tData = sData.data.task
                self:formatTaskData(tData)
                local commander = sData.data.commander
                local taskReward
                if tType == 2 and commander == true then
                    taskReward = self:getTaskRewardTbAll(tType,taskId,taskIndex)
                else
                    local aReward,pReward = self:getTaskRewardTb(tType,taskId,taskIndex)
                    taskReward = pReward
                end
                if taskReward then
                    taskReward = FormatItem(taskReward,true)
                    for k,v in pairs(taskReward) do
                        if type=="ad" then
                            if key=="r6" then
                                self:addUranium(v.num)
                            elseif key=="r7" then
                                self:addNaturalGas(v.num)
                            elseif key=="g1" then
                                self:addMoney(v.num)
                            end
                        else
                            G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                        end
                    end
                    G_showRewardTip(taskReward)
                end
                if callback then
                    callback()
                end
            end
        end
        socketHelper:allianceDomainGetTaskReward(taskId.."_"..taskIndex,tType,selfAlliance.aid,onRequestEnd)
    end
end
-------------------------------面板跳转-------------------------------------
--弹出主面板
--id 建筑id
--param parent: 面板的parent
--param layerNum: 面板的层
function allianceDomainVoApi:showMainDialog(layerNum)
    local function callback()
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDMainDialog"
        local td=aDMainDialog:new(id)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("allianceDomain_main"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    G_showLoginLoading()
    --主界面没有什么操作，所以不用及时刷新
    self:refreshData(callback,false)
end

function allianceDomainVoApi:showBuyDevelopSDialog(layerNum,buyCallback)
    if layerNum == nil then
        layerNum = 3
    end
    local function callback()
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDBuyDevelopSDialog"
        self.buyDevelopSDialog=aDBuyDevelopSDialog:new(buyCallback)
        self.buyDevelopSDialog:init(layerNum)
    end
    G_showLoginLoading()
    self:refreshData(callback)
end

--捕获系统（军团排行）
function allianceDomainVoApi:showRebelDialog(layerNum)
    local function callback(rebelList,hadReward)
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDRebelDialog"
        local td=aDRebelDialog:new(rebelList,hadReward)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("allianceDomain_main_rebel"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    G_showLoginLoading()
    self:getRebelList(callback)
end


--捕获系统（所在军团内个人排行）
function allianceDomainVoApi:showRebelPersonDialog(layerNum)
    local function callback(memberList)
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDRebelSmallDialog"
        local rebelSmallDialog=aDRebelSmallDialog:new(memberList)
        rebelSmallDialog:init(layerNum)
    end
    G_showLoginLoading()
    self:getRebelPersonList(callback)
end

--弹出详情面板
--id 建筑id
--param parent: 面板的parent
--param layerNum: 面板的层
function allianceDomainVoApi:showBuildingDetailDialog(id,layerNum,level)
    if layerNum == nil then
        layerNum = 3
    end
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDDetailDialog"
    self.detailSDialog=aDDetailDialog:new(id,level)
    self.detailSDialog:init(layerNum)
    --详情界面所有的信息显示都跟level相关，不用刷新
end



--弹出升级面板
--id 建筑id
--param parent: 面板的parent
--param layerNum: 面板的层
function allianceDomainVoApi:showBuildingUpgradeDialog(id,btype,layerNum)
    if layerNum == nil then
        layerNum = 3
    end
    local function callback()
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDUpgradeDialog"
        self.upgradeTd=aDUpgradeDialog:new(id,btype)
        self.upgradeTd:init(layerNum)
    end
    G_showLoginLoading()
    self:refreshData(callback)
end

--点击主基地详情，弹出任务面板
function allianceDomainVoApi:showTaskDialog(bid,layerNum,data)
    if layerNum == nil then
        layerNum = 3
    end
    local function callback()
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDTaskDialog"
        self.taskDialog=aDTaskDialog:new(bid,data)
        local buildVo = self:getBuildiingVoByBId(bid)
        local titleStr = allianceDomainVoApi:getBuildingNameByType(buildVo.type,buildVo.level)
        local dialog=self.taskDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,titleStr,true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end

    G_showLoginLoading()
    if self.dataNeedRefresh == true then
        self:initData(true,callback)--刷新全部数据
    else
        --每次都需要重新请求，因为军团任务有可能发生了变化
        self:getTask(callback)
    end
end

--弹出查看军团任务面板（展示每个军团成员完成多少）
function allianceDomainVoApi:showViewTaskSmallDialog(layerNum)
    if layerNum == nil then
        layerNum = 3
    end
    local function callback(memberList)
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDTaskViewSDialog"
        local taskSmallDialog=aDTaskViewSDialog:new(memberList)
        taskSmallDialog:init(layerNum)
    end
    G_showLoginLoading()
    --每次都需要重新请求，因为军团成员的完成量有可能发生了变化
    self:viewTask(callback)
end

--弹出发布军团任务面板（展示可发布任务列表）
function allianceDomainVoApi:showReleaseTaskSmallDialog(layerNum)
    if layerNum == nil then
        layerNum = 3
    end
    local function callback(taskList)
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDTaskSelectSDialog"
        local taskSelectSmallDialog=aDTaskSelectSDialog:new(taskList)
        taskSelectSmallDialog:init(layerNum)
    end
    G_showLoginLoading()
    if self.taskReleaseList == nil then
        self:getReleaseTask(callback)
    else
        callback(self.taskReleaseList)
    end
end

--弹出仓库面板
function allianceDomainVoApi:showBagDialog(bid,layerNum,data)
    if layerNum == nil then
        layerNum = 3
    end
    local function callback()
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDBagSDialog"
        self.bagSmallDialog=aDBagSDialog:new(bid,data)
        self.bagSmallDialog:init(layerNum)
    end
    G_showLoginLoading()
    self:refreshData(callback)
end

--弹出控制面板
function allianceDomainVoApi:showControlDialog(bid,layerNum,data)
    if layerNum == nil then
        layerNum = 3
    end
    local function callback()
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDControlDialog"
        self.controlSD=aDControlDialog:new(bid,data)
        self.controlSD:init(layerNum)
    end
    G_showLoginLoading()
    self:refreshData(callback)
end

--弹出资源采集
function allianceDomainVoApi:showCollectDialog(buildId,layerNum,baseVo)
    if layerNum == nil then
        layerNum = 3
    end
    local function callback()
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDCollectSDialog"
        self.collectSmallDialog=aDCollectSDialog:new(buildId,baseVo)
        self.collectSmallDialog:init(layerNum)
    end
    G_showLoginLoading()
    --军团长有可能刷新了矿的品质
    if self.dataNeedRefresh == true then
        self:initData(true,callback)--刷新全部数据
    else
        --每次都需要重新请求，因为采集次数有可能发生了变化
        self:initMemberData(callback)
    end
end
---------------- 世界地图处理逻辑 ------------------

-- 获取军团领地的中心基地坐标
function allianceDomainVoApi:getAllianceDomainCenterPos()
    return self:getAreaPos()
end

-- 获取军团领地的9个的地块坐标
function allianceDomainVoApi:getAllianceDomainPosTb(posX,posY)
    local result = {}
    for y=posY-1,posY+1 do
        for x=posX-1,posX+1 do
            table.insert(result,{x=x,y=y})
        end
    end
    return result
end

-- 检测x,y是否为本军团领地坐标
function allianceDomainVoApi:checkIsAllianceDomainPos(x,y)
    local centerPosX,centerPosY = allianceDomainVoApi:getAllianceDomainCenterPos()
    if centerPosX==nil then
        return false
    end
    for posY=centerPosY-1,centerPosY+1 do
        for posX=centerPosX-1,centerPosX+1 do
            if posX==x and posY==y then
                return true
            end
        end
    end
    return false
end

-- 创建军团建筑
-- bType: 建筑类型
-- operate: 1=创建 2=取消创建
function allianceDomainVoApi:createAllianceDomainBuilding(bType,operate)

    local centerX,centerY = self:getAllianceDomainCenterPos()
    if centerX==nil or centerX==nil then
        do return end
    end
    local posTb = self:getAllianceDomainPosTb(centerX,centerY)
    local baseVo = nil
    for k,v in pairs(posTb) do
        -- 找到建筑
        if bType==k then
            baseVo = worldBaseVoApi:getBaseVo(v.x,v.y)
        end
    end
    -- 封装新的建筑数据
    local params = { baseVo.type,bType,baseVo.allianceName,baseVo.level,baseVo.x,baseVo.y,baseVo.oid }
    if operate==2 then
        params[2] = 0
    end
    -- 刷新建筑
    local posTb = { {baseVo.x,baseVo.y} }
    worldScene:refreshAllianceDomainBuilding(params)
    -- 发通知给全服
    chatVoApi:sendUpdateMessage(151,data)
end

function allianceDomainVoApi:setNeedRefreshMiniMap(flag)
    self.needRefreshMiniMap = flag
end

function allianceDomainVoApi:getNeedRefreshMiniMap()
    return self.needRefreshMiniMap
end

function allianceDomainVoApi:getMiniMapData()
    return self.miniMapData
end

-- 设置当前小地图的起始和结束idx
function allianceDomainVoApi:setMiniMapIndex(starIdx,endIdx)
    self.miniMapStart = starIdx
    self.miniMapEnd = endIdx
end

-- 获取当前小地图的起始和结束idx
function allianceDomainVoApi:getMiniMapIndex()
    return self.miniMapStart,self.miniMapEnd
end

function allianceDomainVoApi:requestMiniMap(callback,starIdx,endIdx)
    local function getMapDataHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:setNeedRefreshMiniMap(false)
            if sData.data.minimap then
                self:setMiniMapIndex(starIdx,endIdx)
                self.miniMapData = sData.data.minimap
            end
            if callback then
                callback()
            end
        end
    end
    local seaFlag=nil
    if self:checkIsDomainWarStart()==true then
        seaFlag = 1
    end
    socketHelper:allianceDomainMiniMap(getMapDataHandler,starIdx,endIdx,seaFlag)
end

-- 显示小地图
function allianceDomainVoApi:showMiniMapDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/allianceDomainMiniMapDialog"
    local td=allianceDomainMiniMapDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 获取世界上的军团领地建筑名称
function allianceDomainVoApi:getBuildNameForWorld(bid)
    local id = RemoveFirstChar(bid)
    id = tonumber(id)
    return getlocal("alliance_build_name_"..id)
end

-- 设置是否选址
function allianceDomainVoApi:setSelectAllianceBaseFlag(flag)
    self.selectAllianceBaseFlag = flag
end

-- 获取选址状态
function allianceDomainVoApi:getSelectAllianceBaseFlag()
    return self.selectAllianceBaseFlag
end

-- 创建领地 
function allianceDomainVoApi:createHandler(x,y)
    if playerVoApi:getPlayerLevel()<3 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("worldSceneWillOpenDesc"),30)
        do return end
    end
    if mainUI then
        mainUI:changeToWorld()
    end
    if x and y then -- 已有领地坐标，则前往
        if worldScene then
            worldScene:focus(x,y,true)
        end
    else
        -- 隐藏主UI
        mainUI:hideWorldSomeUI()
        local function cancleHandler()
            self:selectAreaCallBack()
        end
        self.selectAreaBottomBg = G_addBottomBackBtn(sceneGame,cancleHandler,2,-21,G_VisibleSizeWidth-40,getlocal("cancel"))
        -- 标记选址状态
        self:setSelectAllianceBaseFlag(true)
    end
end

-- 选址完成或取消选址，之后的处理
function allianceDomainVoApi:selectAreaCallBack()
    self:setSelectAllianceBaseFlag(false)
    if self.selectAreaBottomBg then
        self.selectAreaBottomBg:removeFromParentAndCleanup(true)
        self.selectAreaBottomBg = nil
    end
    -- 显示主UI
    mainUI:showWorldSomeUI()
end

-- 领地地块状态
-- status: -1=未开放  0=未解锁  1=可建造  2=已经建造，可升级
function allianceDomainVoApi:getBuildingStatus(bid)
    local targetVo = self:getBuildiingVoByBId(bid)
    if targetVo==nil then
        return -1
    end
    local targetCfg = self:getBuildingCfgByType(targetVo.type)

    local needBuildName = ""
    local needBuildLv = ""

    local status = 0
    if targetVo.level>0 then
        status = 2
    -- 有解锁需求的建筑
    elseif targetCfg.upLimit and targetCfg.upLimit[1] then
        if (bid=="b6" or bid=="b7" or bid=="b8" or bid=="b9") and base.allianceDomainWar~=1 then
            status = -1
        -- 不需要解锁
        elseif targetCfg.upLimit[1]==0 then
            status = 1
        else 
            local needBuildVo = self:getMaxLvBuildingVoByType(targetCfg.upLimit[1][1])
            if needBuildVo.level>=targetCfg.upLimit[1][2] then
                status = 1
            else
                needBuildName = self:getBuildingNameByType(needBuildVo.type)
                needBuildLv = targetCfg.upLimit[1][2]
            end
        end
    end

    -- 提示文字
    local promptStr = ""
    if status<1 then
        if status==0 then
            if bid=="b4" or bid=="b5" then
                promptStr = getlocal("allianceDomain_unlock_prompt_1",{self:getBuildingNameByType(3)})
            else
                promptStr = getlocal("allianceDomain_unlock_prompt",{needBuildName,needBuildLv})
            end
        else
            promptStr = getlocal("building_not_open")
        end
    end
    return status,promptStr
end

-- 刷新数据，判断是否需要重新请求(refreshInTime  是否需要及时刷新)
function allianceDomainVoApi:refreshData(callback,refreshInTime)
    if self.dataNeedRefresh == true then
        self:initData(true,callback)--刷新全部数据
    elseif refreshInTime ~= false and base.serverTime - self.lastRefreshTs > 30 then
        self:initData(false,callback)--只刷新公共数据
    elseif callback then
        callback()
    end
end

-- 需要刷新数据
function allianceDomainVoApi:setRefreshFlag(flag)
    self.dataNeedRefresh = flag
end

-- 军团领地选址处理(首次创建或搬家)
function allianceDomainVoApi:selectAreaHandler(callback,px,py,aid,destroyCost)
    
    local costTb = {} -- [1]value=需要消耗军团资金数 [2]value=需要消耗钻石数
    -- 向后台发送请求
    local function allianceBaseChangeCallback(fn,data)
        local cresult,retTb=base:checkServerData(data)
        if cresult==true then
            -- 选址成功
            if retTb.data and retTb.data.status==0 then
                    
                for k,v in pairs(costTb) do
                    if v.value>0 then
                        if v.type==1 then
                            playerVoApi:setGems(playerVoApi:getGems()-v.value)
                        else
                            allianceVoApi:changeAlliancePoint(0-v.value)
                        end
                    end
                end
                
                if retTb.data.territory and retTb.data.territory then
                    self:formatData(retTb.data.territory)
                end

                if callback then
                    callback(retTb.data)
                end

                retTb.data.sender = playerVoApi:getUid()
                -- 发通知给全服
                chatVoApi:sendUpdateMessage(150,retTb.data)
            else
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("allianceDomain_select_area_error_"..retTb.data.status),nil,4)
            end
        end
    end

    local operateType=2 -- 对领地的操作类型 1=申请 2=搬家 3=恢复
    if self.areaStatus==0 then
        operateType = 3
        -- 获取恢复需要消耗的类型和值
        local costType,costValue = self:getRecoveryCost()
        if costType==1 then -- 所需消耗钻石
            table.insert(costTb,{type=1,value=costValue or 0})
        else
            table.insert(costTb,{type=2,value=costValue or 0})
        end
    elseif self:getAllianceDomainCenterPos()==nil then
        operateType = 1
        table.insert(costTb,{type=2,value=allianceCity.buildCost})
    else
        operateType = 2
        local cost1 = allianceCity.moveCost
        local mainBuildVo = self:getBuildiingVoByBId("b1")
        if mainBuildVo and mainBuildVo.level and mainBuildVo.level>0 then
            cost1 = cost1*mainBuildVo.level
        end
        table.insert(costTb,{type=2,value=cost1})
    end

    local function promptCallBack()
        -- 取消选址状态
        self:selectAreaCallBack()
        if operateType==1 then -- 首次军团领地选址
            socketHelper:allianceDomainBaseCreate(allianceBaseChangeCallback,px,py,aid,costTb[1].value+destroyCost)
        elseif operateType==2 then -- 搬迁
            socketHelper:allianceDomainBaseChange(allianceBaseChangeCallback,px,py,aid,costTb[1].value+destroyCost)
        else -- 军团领地恢复
            local costType,costValue = self:getRecoveryCost()
            socketHelper:allianceDomainBaseRecovery(allianceBaseChangeCallback,px,py,aid,destroyCost,costType,costValue)
        end
    end
    if operateType~=3 and destroyCost<=0 then
        promptCallBack()
    else
        table.insert(costTb,{type=2,value=destroyCost or 0})
        self:showCreateDomainDialog(3,costTb,promptCallBack)
    end
end

-- 计算恢复花费
function allianceDomainVoApi:computeRecoveryCost()
    local developPer = (allianceCity.Prosperous-self.developValue)/allianceCity.Prosperous
    local mainBuildVo = self:getBuildiingVoByBId("b1")
    local buildLevel = mainBuildVo.level or 1
    local cost = developPer*allianceCity.mainValue*(math.pow(buildLevel,allianceCity.Value))
    cost = math.ceil(cost)
    return cost,cost*allianceCity.recoveryCost
end

function allianceDomainVoApi:checkHadCollectSlotVo()
    local slotTb = attackTankSoltVoApi:getAllAttackTankSlots()
    if slotTb and SizeOfTable(slotTb)>0 then
        for k,v in pairs(slotTb) do
            if v.type==9 and v.seaWarFlag==nil and v.bs == nil then
                return true
            end
        end
    end
    return false
end

-- 获取当前正在采集的Vo
function allianceDomainVoApi:getCollectSlotVo(bType)
    local slotTb = attackTankSoltVoApi:getAllAttackTankSlots()
    local slot
    if slotTb and SizeOfTable(slotTb)>0 then
        for k,v in pairs(slotTb) do
            if v.type==9 and v.seaWarFlag==nil and v.bs == nil then--.bs ~= nil 已返回可继续采集
                local sType = tonumber(RemoveFirstChar(v.mType))
                if sType == bType then
                    return v
                end
            end
        end
    end
    return slot
end

function allianceDomainVoApi:getCollectSlotState(bType)
    local collectSlot = self:getCollectSlotVo(bType)
    local state = 0--1 正在采集中 2 采集完，未遣回  0 未采集
    if collectSlot then
        if base.serverTime < self.myCollect.et  then
            state = 1
        else
            state = 2 
        end
    end
    return state
end

-- 领地申请、搬家、恢复的消耗面板
function allianceDomainVoApi:showCreateDomainDialog(layerNum,costTb,callback)
    if layerNum == nil then
        layerNum = 4
    end
    -- local function callback()
    --     G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDCreateDomainDialog"
        local td=aDCreateDomainDialog:new()
        td:init(layerNum,costTb,callback)
    -- end
    -- G_showLoginLoading()

    -- self:refreshData(callback)
end

function allianceDomainVoApi:getAllianceBuildPosDiff(bid,status)
    local pos = {

        b1 = { x1=16,y1=50,x2=0,y2=0 },
        b2 = { x1=1,y1=53,x2=0,y2=0 },
        b3 = { x1=-2,y1=62,x2=-3,y2=35 },
        b4 = { x1=-3,y1=25,x2=-3,y2=5 },
        b5 = { x1=8,y1=25,x2=3,y2=5 },
        b6 = { x1=0,y1=30,x2=0,y2=15 },
        b7 = { x1=-45,y1=35,x2=-20,y2=15 },
        b8 = { x1=45,y1=35,x2=20,y2=15 },
        b9 = { x1=0,y1=30,x2=0,y2=10 },

    }
    if pos[bid] then
        if status and status<1 then
            return pos[bid].x2,pos[bid].y2
        else
            return pos[bid].x1,pos[bid].y1
        end
    else
        return 0,0
    end
end

-- 检测繁荣度是否够
function allianceDomainVoApi:checkDevelopEnough()
    if self.developValue and self.developValue>=allianceCity.cityStopValue then
        return true
    else
        return false
    end
end

-- 标记领地恢复的付费方式
function allianceDomainVoApi:setRecoveryCost(pType,value)
    if self.domainRecoveryCost==nil then
        self.domainRecoveryCost = {}
    end
    if pType==nil or value==nil then
        self.domainRecoveryCost = nil
        do return end
    end
    self.domainRecoveryCost.type = pType
    self.domainRecoveryCost.value = value
end

-- 获取领地恢复的付费方式
function allianceDomainVoApi:getRecoveryCost()
    if self.domainRecoveryCost==nil then
        return self.domainRecoveryCost
    else
        return self.domainRecoveryCost.type,self.domainRecoveryCost.value
    end
end

function allianceDomainVoApi:showRecoveyCostDialog(layerNum)
    if layerNum == nil then
        layerNum = 3
    end
    local function callback()
        G_cancleLoginLoading()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDRecoveryCostDialog"
        local recoveryCostDialog=aDRecoveryCostDialog:new()
        recoveryCostDialog:init(layerNum)
    end
    G_showLoginLoading()
    self:refreshData(callback)
end

function allianceDomainVoApi:getBaseMoveCdTime()
    return (allianceCity.moveTime-(base.serverTime-self.lastBaseMoveTime))
end

-------------------------------------------------



function allianceDomainVoApi:tick()
    allianceDomainSlotVoApi:tick()
    if self.upgradeTd then
        self.upgradeTd:tick()
    end
    if self.controlSD then
        self.controlSD:tick()
    end

    if self.collectSmallDialog then
        self.collectSmallDialog:tick()
    end

    if self.taskDialog then
        self.taskDialog:tick()
    end   
end

-- 通过建筑id获取建筑类型
function allianceDomainVoApi:getTypeByBid(bid)
    return allianceBuid.btype[bid]
end

-- 获取海域争夺战排行榜数据
function allianceDomainVoApi:getDomainWarRank()
    return {self.lastRequestRankTime.alliance,self.lastRequestRankTime.person}
end

-- 显示建筑详情（海域争夺战）
function allianceDomainVoApi:ShowBuildDetailSmallDialog(layerNum,bid,data,flag)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDBuildDetailSmallDialog"
        local td=aDBuildDetailSmallDialog:new(bid,data,flag)
        td:init(layerNum)
    end
    local id = tonumber(bid)==nil and tonumber(RemoveFirstChar(bid)) or tonumber(bid)
    if id>=6 and id<=9 then -- 如果是炮塔需请求海域科技数据来增加炮塔伤害
        domainTechVoApi:requestInitByOther(1,showDialog)
    else
        showDialog()
    end
end

-- 显示部队信息
function allianceDomainVoApi:ShowTroopListSmallDialog(layerNum,parent,landData)
    local function showDialog(troopData)
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDTroopListSmallDialog"
        local td=aDTroopListSmallDialog:new()
        td:init(layerNum,parent,landData,troopData)
    end
    local function requestCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData.data then
                showDialog(sData.data)
                self.lastRequestDefenderTime[landData.name] = {}
                self.lastRequestDefenderTime[landData.name].time = base.serverTime
                self.lastRequestDefenderTime[landData.name].troop = sData.data
            end
        end
    end
    if self.lastRequestDefenderTime[landData.name]~=nil and (base.serverTime-self.lastRequestDefenderTime[landData.name].time)<=self.requestCdTime then
        showDialog(self.lastRequestDefenderTime[landData.name].troop)
    else
        socketHelper:defenderListForDomain(requestCallBack,landData.name)
    end
end

function allianceDomainVoApi:getDomainWarAllianceRankList()
    return self.lastRequestRankTime.alliance
end

function allianceDomainVoApi:getDomainWarPersonRankList()
    return self.lastRequestRankTime.person
end

function allianceDomainVoApi:setDomainWarMyAllianceRank(rank)
    self.lastRequestRankTime.myAllianceRank = rank
end

function allianceDomainVoApi:getDomainWarMyAllianceRank()
    return self.lastRequestRankTime.myAllianceRank
end

function allianceDomainVoApi:setDomainWarMySelfRank(rank)
    self.lastRequestRankTime.mySelfRank = rank
end

function allianceDomainVoApi:getDomainWarMySelfRank()
    return self.lastRequestRankTime.mySelfRank
end

function allianceDomainVoApi:setMyAllianceReward(flag)
    self.lastRequestRankTime.myAllianceReward = flag
end

function allianceDomainVoApi:setMySelfReward(flag)
    self.lastRequestRankTime.mySelfReward = flag
end

-- 军团奖励是否可以领奖
function allianceDomainVoApi:checkDomainWarAllianceReward()
    return self.lastRequestRankTime.myAllianceReward
end

-- 个人奖励是否可以领奖
function allianceDomainVoApi:checkDomainWarPersonReward()
    return self.lastRequestRankTime.mySelfReward
end

-- 显示海域争夺战主界面
function allianceDomainVoApi:showAllianceDomainActivityDialog(layerNum,callback)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDActivityDialog"
        local td=aDActivityDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("allianceDomain_war"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    local function requestCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            allianceDomainVoApi:setDomainWarMyAllianceRank(sData.data.myAranking)
            allianceDomainVoApi:setDomainWarMySelfRank(sData.data.myUranking)

            allianceDomainVoApi:setMyAllianceReward(sData.data.areward)
            allianceDomainVoApi:setMySelfReward(sData.data.ureward)

            -- 积分
            if sData.data.warscore then
                allianceDomainVoApi:setDomainWarAlliancePoint(sData.data.warscore[2])
                allianceDomainVoApi:setDomainWarPersonPoint(sData.data.warscore[1])
            end
            
            -- 自己军团是否已经报名
            if sData.data.applyFlag==1 then
                allianceDomainVoApi:setDomainWarSignUpFlag(true)
            else
                allianceDomainVoApi:setDomainWarSignUpFlag(false)
            end

            if callback then
                callback()
            else
                showDialog()
            end
        end
    end
    socketHelper:initDataForDomain(requestCallBack,playerVoApi:getPlayerAid())
end

-- 显示海域争夺战战报界面
function allianceDomainVoApi:showAllianceDomainReportDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDReportDialog"
    local td=aDReportDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("allianceWar_battleReport"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 显示海域争夺战排行榜界面
function allianceDomainVoApi:showAllianceDomainRankDialog(layerNum)
    
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDRankDialog"
        local td=aDRankDialog:new()
        local tabTb = {getlocal("serverWarLocal_against_rank_tab2"),getlocal("serverWarLocal_against_rank_tab3")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("mainRank"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end

    local function requestCallBack2(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            self.lastRequestRankTime.time = base.serverTime
            self.lastRequestRankTime.person = sData.data.list
            showDialog()
        end
    end
    local function requestCallBack1(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            self.lastRequestRankTime.time = base.serverTime
            self.lastRequestRankTime.alliance = sData.data.list
            socketHelper:userRankListForDomain(requestCallBack2)
        end
    end
    if self.lastRequestRankTime.time and (base.serverTime-self.lastRequestRankTime.time)<=self.requestCdTime then
        showDialog()
    else
        socketHelper:allianceRankListForDomain(requestCallBack1,playerVoApi:getPlayerAid())
    end
end

-- 显示海域争夺战侦查报告界面
function allianceDomainVoApi:showAllianceDomainScoutReportDialog(layerNum,reportData,loadPlist,landData,isShare)
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDScoutReportDialog"
    local td=aDScoutReportDialog:new(reportData,loadPlist,landData,isShare)
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("scout_btn"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 显示部队详情
function allianceDomainVoApi:ShowTroopDetailSmallDialog(layerNum,troop)
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDTroopDetailSmallDialog"
    local td=aDTroopDetailSmallDialog:new()
    td:init(layerNum,troop)
end

-- 海域争夺战配兵界面
function allianceDomainVoApi:showAttackDialog(layerNum,landData,seaFlag)
    require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
    local td=tankAttackDialog:new(10,landData,layerNum,nil,seaFlag)
    local tbArr={getlocal("AEFFighting"),getlocal("dispatchCard"),getlocal("repair")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("AEFFighting"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 判断是否为海域争夺战队列
function allianceDomainVoApi:checkIsisDomainWarSlot(slot)
    if slot and slot.type==9 and slot.seaWarFlag~=nil and slot.seaWarFlag>0 then
    else
        return false
    end
    if base.allianceDomainSwitch==1 then
        return true
    end
    return false
end

-- 判断邮件是否为海域争夺战战报
function allianceDomainVoApi:checkIsDomainWarReport(data)
    if data.title and string.sub(data.title,1,4)=="2-9-" then
        return true
    else
        return false
    end
end

function allianceDomainVoApi:setLastRequestEnemyTime(list)
    self.lastRequestEnemyTime.time = base.serverTime
    self.lastRequestEnemyTime.list = list
    if SizeOfTable(list)>0 then
        self.showEnemyBtnFlag = true
    end
    self:updateBuildHasEnemy()
end

function allianceDomainVoApi:getAllianceDomainEnemyData(layerNum,showDialog,loadPlist)
    local function requestCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            self:setLastRequestEnemyTime(sData.data.list)
            if showDialog==true then
                self:ShowEnemyListSmallDialog(layerNum,loadPlist)
            end
        end
    end
    if self.lastRequestEnemyTime.time and (base.serverTime-self.lastRequestEnemyTime.time)<=self.requestCdTime then
        if showDialog==true then
            self:ShowEnemyListSmallDialog(layerNum,loadPlist)
        end
    else
        socketHelper:enemyListForDomain(requestCallBack,playerVoApi:getPlayerAid())
    end
end

-- 敌军来袭  警报列表
function allianceDomainVoApi:ShowEnemyListSmallDialog(layerNum,loadPlist)
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDEnemyListSmallDialog"
    local td=aDEnemyListSmallDialog:new(loadPlist)
    td:init(layerNum,self.lastRequestEnemyTime.list or {})
end

function allianceDomainVoApi:setEnemyShowFlag(flag)
    self.showEnemyBtnFlag = flag
    if flag==false then -- 没有敌军来袭了
        self:setLastRequestEnemyTime({})
    end
end

function allianceDomainVoApi:getEnemyShowFlag()
    return self.showEnemyBtnFlag
end

function allianceDomainVoApi:getOpenTimeStr()
    -- 周六
    local timeStr = getlocal("week_day_"..allianceDomainWar.beginTime[1]).." "
    -- 开始时间
    timeStr = timeStr..GetTimeStrForFleetSlot(3600*allianceDomainWar.beginTime[2] + 60*allianceDomainWar.beginTime[3])
    timeStr = timeStr.."~"
    -- 结束时间
    timeStr = timeStr..GetTimeStrForFleetSlot(3600*allianceDomainWar.endTime[2] + 60*allianceDomainWar.endTime[3])
    return timeStr
end

-- 是否可以参加战斗
function allianceDomainVoApi:checkCanJoinDomainWar()
    local buildVo = self:getBuildiingVoByBId("b1")
    if buildVo then
        if buildVo.level>=allianceDomainWar.leveliLimit then
            return true
        else
            return false
        end 
    else
        return false
    end
end

function allianceDomainVoApi:checkBuildCanBattle(bid)
    if bid=="b4" or bid=="b5" then
        return false
    else
        return true
    end
end

-- 是否为海域战争期间(1备战期+2战斗期)
function allianceDomainVoApi:checkIsDomainWarStart()
    if self:getDomainWarStatus()==1 or self:getDomainWarStatus()==2 then
        return true
    else
        return false
    end
end

-- 获取海域争夺战的状态
-- 返回值： -1=未开放 0=准备期 1=备战期 2=战斗期 3=结算期 4=领奖期
function allianceDomainVoApi:getDomainWarStatus()
    if base.allianceDomainWar~=1 then
        return -1
    end
    local date=G_getDate(base.serverTime)
    if date==nil then
        return -1
    end
    if tonumber(date.wday)==1 then -- 领奖期
        local zeroTime = G_getWeeTs(base.serverTime) + 24*3600
        return 4,(zeroTime-base.serverTime)
    elseif(date.wday==(allianceDomainWar.beginTime[1]+1))then -- 周六
        local zeroTime = G_getWeeTs(base.serverTime)
        -- 零点开始是准备期,time1为备战期=17:30
        local time1 = zeroTime + 3600*allianceDomainWar.beginTime[2] + 60*allianceDomainWar.beginTime[3] - 60*allianceDomainWar.enterTime
        -- time2为战斗期=18:00
        local time2 = zeroTime + 3600*allianceDomainWar.beginTime[2] + 60*allianceDomainWar.beginTime[3]
        -- time3为结算期=22:00
        local time3 = zeroTime + 3600*allianceDomainWar.endTime[2] + 60*allianceDomainWar.endTime[3]
        -- time4为领奖期=22:30
        local time4 = zeroTime + 3600*allianceDomainWar.endTime[2] + 60*allianceDomainWar.endTime[3] + 60*allianceDomainWar.downTime
        if base.serverTime<time1 then
            return 0,(time1-base.serverTime) -- 报名期
        elseif base.serverTime<time2 then
            return 1,(time2-base.serverTime) -- 备战期
        elseif base.serverTime<time3 then
            return 2,(time3-base.serverTime) -- 战斗器
        elseif base.serverTime<time4 then
            return 3,(time4-base.serverTime) -- 结算期
        else
            return 4,(zeroTime+24*3600*2-base.serverTime) -- 领奖期
        end
    else
        local dayNum = (allianceDomainWar.beginTime[1]+1)-date.wday
        local leftTime = (G_getWeeTs(base.serverTime)+(dayNum*24*3600)+3600*allianceDomainWar.beginTime[2] + 60*allianceDomainWar.beginTime[3] - 60*allianceDomainWar.enterTime - base.serverTime)
        return 0,leftTime -- 周一至周五
    end
end

function allianceDomainVoApi:requestGetAllianceReward(callback,ranking,ismaster)
    local function requestCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if callback then
                callback(sData.data.ismaster)
            end
        end
    end
    socketHelper:getAllianceRewardForDomain(requestCallBack,ranking,ismaster)
end

function allianceDomainVoApi:requestGetPersonReward(callback,ranking)
    local function requestCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:getPersonRewardForDomain(requestCallBack,ranking)
end

function allianceDomainVoApi:initBuildStatusOfWar(data)
    if data then
        for k,v in pairs(data) do
            self:updateBuildStatusOfWar(k,v)
        end
    end
end

function allianceDomainVoApi:updateBuildStatusOfWar(mid,status)
    if self.buildStatusOfWar and tonumber(mid) and tonumber(status)>0 and tonumber(status)<3 then
        self.buildStatusOfWar[tonumber(mid)] = tonumber(status)
    end
end

function allianceDomainVoApi:getBuildStatusOfWar(mid)
    if self:getDomainWarStatus()~=2 then
        return 0
    end
    return self.buildStatusOfWar[tonumber(mid)] or 0
end

function allianceDomainVoApi:getFireSpPos(bid)
    local posTb = {
        b1={ccp(-32,-28),ccp(15,2)},
        b2={ccp(9,-26)},
        b3={ccp(13,-12)},
        b4={ccp(0,0)},
        b5={ccp(0,0)},
        b6={ccp(10,10)},
        b7={ccp(10,10)},
        b8={ccp(10,10)},
        b9={ccp(10,10)},
    }
    return posTb[bid]
end

-- 海域争夺战 设置军团积分
function allianceDomainVoApi:setDomainWarAlliancePoint(point)
    self.lastRequestRankTime.myAlliancePoint = point
end

-- 海域争夺战 获取军团积分
function allianceDomainVoApi:getDomainWarAlliancePoint()
    return self.lastRequestRankTime.myAlliancePoint or 0
end

-- 海域争夺战 设置个人积分
function allianceDomainVoApi:setDomainWarPersonPoint(point)
    self.lastRequestRankTime.myPersonPoint = point
end

-- 海域争夺战 获取个人积分
function allianceDomainVoApi:getDomainWarPersonPoint()
    return self.lastRequestRankTime.myPersonPoint or 0
end

-- 获取海域建筑的层级
function allianceDomainVoApi:getDomainBuildShowPriority(bid)
    local priorityTb = {
        b1=9,
        b2=10,
        b3=10,
        b4=1,
        b5=1,
        b6=1,
        b7=5,
        b8=5,
        b9=10,
    }
    return priorityTb[bid]
end

-- 获取海域建筑保护罩的偏移坐标与缩放比例
function allianceDomainVoApi:getDomainBuildProtectInfo(bid)
    local infoTb = {
        b1={ccp(-15,-4),1.15},
        b2={ccp(0,-10),0.8},
        b3={ccp(0,-10),0.8},
        b4={ccp(0,-10),0.8},
        b5={ccp(0,-10),0.8},
        b6={ccp(0,-10),0.8},
        b7={ccp(0,-10),0.8},
        b8={ccp(0,-10),0.8},
        b9={ccp(0,-10),0.8},
    }
    if infoTb[bid] then
        return infoTb[bid][1],infoTb[bid][2]
    else
        return ccp(0,0),1
    end
end

-- 请求建筑耐久
function allianceDomainVoApi:requestBuildDurable(callback,bid)
    if self:checkCanRequestBuildDurable(bid)==true then
        local function requestCallBack(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if self.lastRequestDurableTime[bid]==nil then
                    self.lastRequestDurableTime[bid] = {}
                end
                self.lastRequestDurableTime[bid].time=base.serverTime
                self.lastRequestDurableTime[bid].dura = sData.data.seawar.dura or 0
                if callback then
                    callback(self.lastRequestDurableTime[bid].dura)
                end
            end
        end
        socketHelper:getBuildDurableForDomain(requestCallBack,playerVoApi:getPlayerAid(),bid)
    else
        if callback then
            callback(self.lastRequestDurableTime[bid].dura)
        end
    end
end

-- 是否重新请求建筑耐久
function allianceDomainVoApi:checkCanRequestBuildDurable(bid)
    if self.lastRequestDurableTime[bid] and self.lastRequestDurableTime[bid].time then
        if (base.serverTime-self.lastRequestDurableTime[bid].time)<=self.requestCdTime then
            return false
        else
            return true
        end
    else
        return true
    end
end

function allianceDomainVoApi:showSpeedUpSmallDialog(layerNum,speedType,id,callback)
    if self.speedUpSmallDialog~=nil then
        self.speedUpSmallDialog:close()
        self.speedUpSmallDialog = nil
    end
    local function disposeCallBack()
        self.speedUpSmallDialog = nil
    end
    require "luascript/script/componet/speedUpPropSmallDialog"
    self.speedUpSmallDialog=speedUpPropSmallDialog:new(speedType,id,callback,disposeCallBack)
    self.speedUpSmallDialog:init(layerNum+1)
end

-- 获取炮塔攻击伤害
function allianceDomainVoApi:getPaoTaDamge(bid)
    local buildVo = self:getBuildiingVoByBId(bid)
    if buildVo and allianceBuid.buildValue[tonumber(RemoveFirstChar(bid))] and allianceBuid.buildValue[tonumber(RemoveFirstChar(bid))].dam then
        local dmg = allianceBuid.buildValue[tonumber(RemoveFirstChar(bid))].dam[buildVo.level]
        return dmg * (1 + (G_addBuff("b77") or 0))
    else
        return 0
    end
end

-- 获取海域战争剩余出征队列数
function allianceDomainVoApi:getDomainWarTroopLeftNum()
    local maxTroopNum = allianceDomainWar.queueLimit
    return (maxTroopNum-attackTankSoltVoApi:getAllianceDomainWarSlotNum())
end

-- 帮助文字
function allianceDomainVoApi:getHelpContentList()
    local list = {}
    local colorList = {}
    local temNum = 20
    local headStr = "allianceDomain_war_help1"
    if base.baseAttackFly==1 then
        headStr = "allianceDomain_war_help"
    end
    for titleIndex=1,temNum do
        local title=getlocal(headStr.."_title_"..titleIndex)
        if string.find(title,headStr)==nil then
            local tb = {}
            tb.title=title
            for subtitleIndex=1,temNum do
                local function addContent()
                    local subtitle = getlocal(headStr.."_subtitle_"..titleIndex.."_"..subtitleIndex)
                    if string.find(subtitle,headStr)==nil then
                        tb["subtitle"..subtitleIndex]=subtitle
                        for contentIndex=1,temNum do
                            local content = getlocal(headStr.."_content_"..titleIndex.."_"..subtitleIndex.."_"..contentIndex)
                            if string.find(content,headStr)==nil then
                                tb["content"..subtitleIndex.."_"..contentIndex]=content
                            end
                        end
                    end
                end
                addContent()
            end
            table.insert(list,tb)
        end
    end
    -- colorList["content_color_2_2_2"]=G_ColorRed
    -- colorList["content_color_2_4_2"]=G_ColorRed
    return list,colorList
end

function allianceDomainVoApi:addNotJoinAid(aid)
    self.notJoinDomainWarAid[aid] = true
end

function allianceDomainVoApi:removeNotJoinAid(aid)
    self.notJoinDomainWarAid[aid] = nil
end

function allianceDomainVoApi:getNotJoinAid(aid)
    return self.notJoinDomainWarAid[aid]
end

-- 根据海域建筑bid与xy，计算出海域主基地的mid
function allianceDomainVoApi:getDomainMainBaseMid(bid,mid)
    local id = tonumber(RemoveFirstChar(bid))
    local targetPos = G_getPosByMid(mid)
    if targetPos then
        local mainPos = allianceBuid.buildPos[id]
        local baseX = targetPos.x-mainPos[1]
        local baseY = targetPos.y-mainPos[2]
        return G_getMidByPos(baseX,baseY)
    end
end

-- 根据主基地mid，获取四个炮塔是否已经损毁
function allianceDomainVoApi:checkPaoTaAllDestroyByMainMid(mainMid)
    -- 主基地坐标
    local mainPos = G_getPosByMid(mainMid)
    -- 已经损毁的炮塔数量
    local leftPaoTaNum = 0
    for k=6,9 do
        if allianceBuid.buildPos[k] then
            local paoTaPosX = mainPos.x+allianceBuid.buildPos[k][1]
            local paoTaPosY = mainPos.y+allianceBuid.buildPos[k][2]
            local paoTaVo = worldBaseVoApi:getBaseVo(paoTaPosX,paoTaPosY)
            if paoTaVo and paoTaVo.name==("b"..k) and paoTaVo.level>0 then
                -- 炮塔建筑存在 数量+1
                leftPaoTaNum = leftPaoTaNum + 1
                local paoTaMid = G_getMidByPos(paoTaPosX,paoTaPosY)
                if paoTaMid and self:getBuildStatusOfWar(paoTaMid)==2 then
                    -- 炮塔已损毁 数量-1
                    leftPaoTaNum = leftPaoTaNum - 1
                end
            end
        end
    end
    if leftPaoTaNum>0 then
        return false
    else
        return true
    end
end

function allianceDomainVoApi:requestDomainWarSlotInfo(callback,slotId)
    if self.lastRequestSlotInfoTime[slotId] and (base.serverTime-self.lastRequestSlotInfoTime[slotId].time)<=self.requestCdTime then
        if callback then
            callback(self.lastRequestSlotInfoTime[slotId].info)
        end
    else
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.status then
                    -- 移除掉已经超时的
                    local needDeleteTb = {}
                    for k,v in pairs(self.lastRequestSlotInfoTime) do
                        if (base.serverTime-v.time)>self.requestCdTime then
                            table.insert(needDeleteTb,k)
                        end
                    end
                    for k,v in pairs(needDeleteTb) do
                        self.lastRequestSlotInfoTime[v] = nil
                    end
                    self.lastRequestSlotInfoTime[slotId] = {}
                    self.lastRequestSlotInfoTime[slotId].time = base.serverTime
                    self.lastRequestSlotInfoTime[slotId].info = sData.data.status
                end
                if callback then
                    callback(self.lastRequestSlotInfoTime[slotId].info)
                end
            end
        end
        socketHelper:getSlotInfoForDomain(requestCallBack,slotId)
    end
end

-- 检查自己军团海域的建筑是否有敌军来袭
function allianceDomainVoApi:checkBuildHasEnemy(bid)
    if self.lastRequestEnemyTime.list then
        for k,v in pairs(self.lastRequestEnemyTime.list) do
            if string.sub(v,1,2)==bid then
                return true
            end
        end
    end
    return false
end

-- 更新军团海域的建筑上敌军来袭图标
function allianceDomainVoApi:updateBuildHasEnemy()
    local mainCenterPosX,mainCenterPosY = self:getAreaPos()
    if mainCenterPosX and mainCenterPosY then
        for k,v in pairs(allianceBuid.buildPos) do
            local buidPosX = mainCenterPosX+v[1]
            local buidPosY = mainCenterPosY+v[2]
            if self:checkBuildHasEnemy("b"..k)==true then
                if worldScene then
                    worldScene:showAllianceDomainWarBuildEnemyIcon(buidPosX,buidPosY)
                end
            else
                if worldScene then
                    worldScene:removeAllianceDomainWarBuildEnemyIcon(buidPosX,buidPosY)
                end
            end
        end
    end
end

function allianceDomainVoApi:getDefenseIconPos(bid)
    if bid=="b1" then
        return 0,-15
    elseif bid=="b2" then
        return -5,-5
    elseif bid=="b3" then
        return 0,-15
    elseif bid=="b4" then
        return 0,0
    elseif bid=="b5" then
        return 0,0
    elseif bid=="b6" then
        return 10,-3
    elseif bid=="b7" then
        return 10,-2
    elseif bid=="b8" then
        return 10,-2
    elseif bid=="b9" then
        return 10,-2
    end
end

-- 更新军团海域的建筑上自己驻守的小绿旗子
function allianceDomainVoApi:updateBuildHasDefense()
    local attackSlotTb = attackTankSoltVoApi:getAllAttackTankSlots()
    if attackSlotTb then
        for k,v in pairs(attackSlotTb) do
            if v.seaWarFlag~=nil and v.isGather==5 and v.bs==nil and v.targetid[1]~=nil and v.targetid[2]~=nil then
                if worldScene then
                    worldScene:showAllianceDomainWarBuildDefenseIcon(v.targetid[1],v.targetid[2],v.mType)
                end
            end
        end
    end
    local mainCenterPosX,mainCenterPosY = self:getAreaPos()
    if mainCenterPosX and mainCenterPosY then
        for k,v in pairs(allianceBuid.buildPos) do
            local buidPosX = mainCenterPosX+v[1]
            local buidPosY = mainCenterPosY+v[2]
            if self:checkBuildOccupyBySelf(buidPosX,buidPosY)==true then
                if worldScene then
                    worldScene:showAllianceDomainWarBuildDefenseIcon(buidPosX,buidPosY,"b"..k)
                end
            else
                if worldScene then
                    worldScene:removeAllianceDomainWarBuildDefenseIcon(buidPosX,buidPosY)
                end
            end
        end
    end
end

-- 海域战争期间，每次同步数据之后，判断是否有海域战争的队列leftTime<=0
function allianceDomainVoApi:checkDomainWarSlotLeftTimeAfterSync()
    local needCheck = false
    local slotTb = attackTankSoltVoApi:getAllAttackTankSlots()
    if slotTb then
        for k,v in pairs(slotTb) do
            if allianceDomainVoApi:checkIsisDomainWarSlot(v)==true and v.isGather==0 then
                local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(v.slotId)
                if leftTime and leftTime<=0 then
                    needCheck = true
                    do break end
                end
            end
        end
    end
    if needCheck==true then
        local function requestCallBack(fn,data)
            base:checkServerData(data)
        end
        socketHelper:checkFleetSlotForDomain(requestCallBack)
    end
end

function allianceDomainVoApi:checkFleetSlotWhenDomainWarEnd()
    -- 报名期和领奖期检测
    if self:getDomainWarStatus()==0 or self:getDomainWarStatus()==4 then
        if attackTankSoltVoApi:getAllianceDomainWarSlotNum()>0 then
            local needCheck = false
            local slotTb = attackTankSoltVoApi:getAllAttackTankSlots()
            if slotTb then
                for k,v in pairs(slotTb) do
                    -- 已经返航的，不算
                    if allianceDomainVoApi:checkIsisDomainWarSlot(v)==true and v.bs==nil then
                        needCheck = true
                    end
                end
            end
            if needCheck==true then
                local function requestCallBack(fn,data)
                    base:checkServerData(data)
                end
                socketHelper:checkFleetSlotForDomain(requestCallBack)
            end
        end
    end
end

-- 报名
function allianceDomainVoApi:domainWarSignUp(callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:setDomainWarSignUpFlag(true)
            if callback then
                callback()
            end
        end
    end
    socketHelper:signUpForDomain(requestCallBack)
end

function allianceDomainVoApi:setDomainWarSignUpFlag(flag)
    self.domainWarSignUpFlag = flag
end

-- 检测自己军团是否报名海域战争
function allianceDomainVoApi:checkSelfAllianceSignUp()
    return self.domainWarSignUpFlag
end

-- 根据军团名称判断否报名参加海域战争
function allianceDomainVoApi:checkOtherAllianceSignUp(aName)
    if self.domainWarSignUpList[aName]~=nil then
        return true
    else
        return false
    end
end

function allianceDomainVoApi:getSignUpAllianceDataByName(aName)
    return self.domainWarSignUpList[aName]
end

-- 通过军团名检车是否已经战败
function allianceDomainVoApi:checkSignUpAllianceIsLoseByName(aName)
    local allianceData = self:getSignUpAllianceDataByName(aName)
    if allianceData then
        local mapId = G_getMidByPos(allianceData.x,allianceData.y)
        if mapId and self:getBuildStatusOfWar(mapId)==2 then
            return true
        else
            return false
        end
    else
        return false
    end
end

function allianceDomainVoApi:checkOtherBaseInDomain(posX,posY)
    if self:checkIsDomainWarStart()==false then
        return false
    end
    local minX,maxX,minY,maxY = 9999,9999,9999,9999
    local range = 0
    for k,v in pairs(self.domainWarSignUpList) do
        local mainMid = G_getMidByPos(v.x,v.y)
        if mainMid and self:getBuildStatusOfWar(mainMid)~=2 then
            range = allianceBuid.buildValue[1].range[v.level]
            if range then
                range = math.floor((range-1)/2)
                if v.x>0 then
                    minX  = v.x-range
                    maxX  = v.x+range
                end
                if v.y>0 then
                    minY  = v.y-range
                    maxY  = v.y+range
                end
                if posX>=minX and posX<=maxX and posY>=minY and posY<=maxY then
                    return true
                end
            end
        end
    end
    return false
end

-- 同步海域战争所有军团报名的列表
function allianceDomainVoApi:initDomainWarSignUpList(list)
    if list==nil then
        do return end
    end
    self.domainWarSignUpListOld = list
    self.domainWarSignUpList = {}
    for k,v in pairs(list) do
        self.domainWarSignUpList[v[4]] = {x=v[1],y=v[2],level=v[3]}
    end
end

-- 海域战争我方参战的基础条件，不满足，任何功能都不许使用
-- 是否战斗期
-- 自己军团是否报名
-- 自己海域主基地是否被摧毁（战败）
function allianceDomainVoApi:checkBaseNeedForSelf(noShowTip)
    -- 海域战争是否开启
    if self:checkIsDomainWarStart()==false then
        if noShowTip==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_need_time"),28)
        end
        return false
    end
    -- 检查自己报名
    if self:checkSelfAllianceSignUp()==false then
        if noShowTip==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_need_sign"),28)
        end
        return false
    end
    local myMainBasePosX,myMainBasePosY = self:getAreaPos()
    if myMainBasePosX and myMainBasePosY then
        local myMainBaseMapId = G_getMidByPos(myMainBasePosX,myMainBasePosY)
        if myMainBaseMapId then
            if self:getBuildStatusOfWar(myMainBaseMapId)==2 then
                if noShowTip==nil then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_self_lose"),28)
                end
                return false
            end 
        end
    else -- 找不到军团海域主基地坐标
        return false
    end
    return true
end

-- 海域战争对方参战的基础条件，不满足，任何功能都不许使用
-- 是否战斗期
-- 对方军团是否报名
-- 对方海域主基地是否被摧毁（战败）
function allianceDomainVoApi:checkBaseNeedForOther(landData,noShowTip)
    local buildId = landData.name
    local buildType = allianceBuid.btype[buildId]
    -- 海域战争是否开启
    if self:checkIsDomainWarStart()==false then
        if noShowTip==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_need_time"),28)
        end
        return false
    end
    -- 资源建筑不参加战争
    if self:checkBuildCanBattle(buildId)==false then
        if noShowTip==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_build_not_join"),28)
        end
        return false
    end
    -- 对方是否报名
    if self:checkOtherAllianceSignUp(landData.allianceName)==false then
        if noShowTip==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_need_sign_1"),28)
        end
        return false
    end
    -- 目标建筑是否已毁
    if self:getBuildStatusOfWar(landData.id)==2 then
        if noShowTip==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_build_destroy"),28)
        end
        return false
    end
    -- 检查对方是否战败
    local mainMid = self:getDomainMainBaseMid(buildId,landData.id)
    if mainMid and self:getBuildStatusOfWar(mainMid)==2 then
        if noShowTip==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_main_build_destroy"),28)
        end
        return false
    end
    return true
end

function allianceDomainVoApi:checkBeforeAttack(landData)
    local buildId = landData.name
    local buildType = allianceBuid.btype[buildId]
    if self:getDomainWarStatus()~=2 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_status_1_no_attack"),28)
        return false
    end
    -- 判断我方参战条件
    if self:checkBaseNeedForSelf()==false then
        return false
    end
    -- 判断对方参战条件
    if self:checkBaseNeedForOther(landData)==false then
        return false
    end
    -- 检查剩余队列数
    if self:getDomainWarTroopLeftNum()<=0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_slot_no_num"),28)
        return false
    end
    -- 攻击目标不是炮塔需要判断
    if buildType~=6 then
        local mainMid = self:getDomainMainBaseMid(buildId,landData.id)
        -- 检查对方炮塔是否均被摧毁
        if mainMid and self:checkPaoTaAllDestroyByMainMid(mainMid)==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_paota_has_left"),28)
            return false
        end
    end
    return true
end

function allianceDomainVoApi:checkBuildOccupyBySelf(posX,posY)
    local attackSlotTb = attackTankSoltVoApi:getAllAttackTankSlots()
    if attackSlotTb then
        for k,v in pairs(attackSlotTb) do
            if v.seaWarFlag~=nil and v.isGather==5 and v.bs==nil and v.targetid~=nil and v.targetid[1]==posX and v.targetid[2]==posY then
                return true
            end
        end
    end
    return false
end

function allianceDomainVoApi:checkStatusCanGetReward()
    if self:getDomainWarStatus()==4 then
        return true
    else
        return false
    end
end

function allianceDomainVoApi:getSignUpListOld()
    return self.domainWarSignUpListOld
end

function allianceDomainVoApi:showSignUpListSmallDialog(layerNum,parent,loadPlist)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDSignUpListSmallDialog"
        local td=aDSignUpListSmallDialog:new(loadPlist)
        td:init(layerNum,parent)
    end
    self:checkInitSignUpList(showDialog)
end

function allianceDomainVoApi:getAllianceDataByMapId(mapId)
    local mainPos = G_getPosByMid(mapId)
    if mainPos then
        for k,v in pairs(self.domainWarSignUpList) do
            if v.x==mainPos.x and v.y==mainPos.y then
                return k,v.level
            end
        end
    end
end

-- 检测是否同步海域战争数据
function allianceDomainVoApi:checkNeedSyncData()
    if allianceVoApi:isHasAlliance()==false then
        return false
    end
    if allianceDomainVoApi:checkIsDomainWarStart()==false then
        return false
    end
    if allianceDomainVoApi:checkSelfAllianceSignUp()==false then
        return false
    end
    return true
end

function allianceDomainVoApi:checkOtherAllianceSignUpByXY(posX,posY)
    if self.domainWarSignUpList then
        for k,v in pairs(self.domainWarSignUpList) do
            if posX==v.x and posY==v.y then
                return true
            end
        end
    end
    return false
end

function allianceDomainVoApi:requestThreeList(callback)
    local function requestCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            -- 敌军来袭列表
            if sData.data.alertList then
                self:setLastRequestEnemyTime(sData.data.alertList)
            end

            -- 地图状态列表
            if sData.data.statusList then
                self:initBuildStatusOfWar(sData.data.statusList)
            end

            -- 海域战争报名列表
            if sData.data.applyList then
                self:initDomainWarSignUpList(sData.data.applyList)
            end

            -- 自己军团是否已经报名
            if sData.data.applyFlag==1 then
                self:setDomainWarSignUpFlag(true)
            else
                self:setDomainWarSignUpFlag(false)
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:getThreeListForDomain(requestCallBack,playerVoApi:getPlayerAid())
end

-- 检测是否初始化报名列表,没初始化则需要初始化
function allianceDomainVoApi:checkInitSignUpList(callback)
    if SizeOfTable(self.domainWarSignUpListOld)<=0 then
        self:requestThreeList(callback)
    else
        if callback then
            callback()
        end
    end
end

-- 战争期间，如果自己军团战败，检测是否有未返航的部队
function allianceDomainVoApi:checkFleetSlotIfSelfLose()
    local myMainBasePosX,myMainBasePosY = self:getAreaPos()
    local myMainBaseMapId = G_getMidByPos(myMainBasePosX,myMainBasePosY)
    -- 如果我方报名并且已经战败
    if self:checkSelfAllianceSignUp()==true and myMainBaseMapId and self:getBuildStatusOfWar(myMainBaseMapId)==2 then
        if attackTankSoltVoApi:getAllianceDomainWarSlotNum()>0 then
            local needCheck = false
            local slotTb = attackTankSoltVoApi:getAllAttackTankSlots()
            if slotTb then
                for k,v in pairs(slotTb) do
                    -- 已经返航的，不算
                    if allianceDomainVoApi:checkIsisDomainWarSlot(v)==true and v.bs==nil then
                        needCheck = true
                    end
                end
            end
            if needCheck==true then
                local function requestCallBack(fn,data)
                    base:checkServerData(data)
                end
                socketHelper:checkFleetSlotForDomain(requestCallBack)
            end
        end
    end
end

-- 同步数据之后，需要检查的数据
function allianceDomainVoApi:checkDataAfterSync()
    -- 海域战争期间开战期间
    if self:checkIsDomainWarStart()==true then
        -- 检测是否有leftTime小于0的行军队列
        self:checkDomainWarSlotLeftTimeAfterSync()
        -- 检测是否请求报名列表
        self:checkInitSignUpList() 
        -- 战争期间，如果自己军团战败，检测是否有未返航的部队
        self:checkFleetSlotIfSelfLose()
        -- 战争期间，占领的建筑已经损毁，检测是否有未返航的部队
        self:checkFleetSlotIfBuildDestroy()
    else
        -- 准备期和领奖期检测是否有未返航的海域战争出征队列
        self:checkFleetSlotWhenDomainWarEnd()
    end
end

-- 检测一名玩家是否可以被击飞
function allianceDomainVoApi:checkUserCanAttackFly(userLv,userAName,userPosX,userPosY)
    -- 非战斗期不可击飞
    if self:getDomainWarStatus()~=2 then
        return false
    end
    local inDomainRange = self:checkOtherBaseInDomain(userPosX,userPosY)
    -- 小号玩家在海域内可被击飞
    if userLv<=allianceDomainVoApi:getBaseLevelForAttackFly() and inDomainRange==true then
        return true
    end
    -- 大号玩家军团报名，并且在海域内
    if self:checkOtherAllianceSignUp(userAName)==true and inDomainRange==true then
        return true
    end
    return false
end

-- 战争期间，占领的建筑已经损毁，检测是否有未返航的部队
function allianceDomainVoApi:checkFleetSlotIfBuildDestroy()
    local attackSlotTb = attackTankSoltVoApi:getAllAttackTankSlots()
    if attackSlotTb then
        local needCheck = false
        for k,v in pairs(attackSlotTb) do
            if v.seaWarFlag~=nil then
                local mapId = G_getMidByPos(v.targetid[1],v.targetid[2])
                -- 目标建筑已经损毁
                if mapId and self:getBuildStatusOfWar(mapId)==2 then
                    if v.bs==nil then -- 还未返航,需要通知后端
                        needCheck = true
                        do break end
                    end
                end
            end
        end
        if needCheck==true then
            local function requestCallBack(fn,data)
                base:checkServerData(data)
            end
            socketHelper:checkFleetSlotForDomain(requestCallBack)
        end
    end
end

function allianceDomainVoApi:getBaseLevelForAttackFly()
    return (playerVoApi:getMaxLvByKey("roleMaxLevel")-allianceDomainWar.flyLevel)
end

function allianceDomainVoApi:setDomainBuildDestroy(mapId)
    if mapId then
        self:updateBuildStatusOfWar(mapId,2)
    end
end

-- 海域战争开启，并且已报名
function allianceDomainVoApi:checkDomainWarStartAndSignUp()
    if self:checkIsDomainWarStart()==true and self:checkSelfAllianceSignUp()==true then
        return true 
    else
        return false

    end
end

-- 海域战争报名最后一天
function allianceDomainVoApi:checkIsLastDay()
    local date=G_getDate(base.serverTime)
    if date==nil then
        return false
    end
    if tonumber(date.wday)==(allianceDomainWar.beginTime[1]+1) then -- 周六
        return true
    else
        return false
    end
end

-- 是否需要提示报名
function allianceDomainVoApi:checkPromptForSign()
    local bRet = false
    if self:getDomainWarStatus()==0 and self:checkIsLastDay()==true then
        -- 需要海域主基地正常
        if self:getAreaStatus()==1 and self:checkCanJoinDomainWar()==true and self:checkSelfAllianceSignUp()==false then
            bRet = true
        end
    end
    return bRet
end

function allianceDomainVoApi:goToMyAllianceDomain()
    local x,y = self:getAllianceDomainCenterPos()
    if x and y then
        allianceDomainVoApi:createHandler(x,y)
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_no_domain"),28)
    end
end

function allianceDomainVoApi:getResNum(key)
    if key=="r6" then
        return self:getUranium()
    elseif key=="r7" then
        return self:getNaturalGas()
    elseif key=="r8" then
        return self:getNewResR8()
    end
end

-- 公海资源采集进入海域仓库比例
function allianceDomainVoApi:getCollectResValue()
    return allianceCity.collectResValue * (1 + (G_addBuff("b76") or 0))
end
