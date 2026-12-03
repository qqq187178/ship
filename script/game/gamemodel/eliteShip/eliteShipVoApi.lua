require "luascript/script/config/gameconfig/eliteShipCfg"

-- 精英战舰
eliteShipVoApi=
{   
    maxStar = 0,
    maxBuildLv = 0,
    shipListCfg = nil, -- eliteShipCfg.shipList配置格式化，用于前端展示
    fleetStarTb = nil, -- 存储战舰的星级 {fleetKey=star}
    skillBaseLvTb = nil, -- 精锐技能的基础等级 {groupId=lv}
    resBag = nil, -- 资源道具仓库
    skillEquipTb = nil, -- 技能装备数据
    initFlag = nil, -- 初始化标识
}

-- 清理数据
function eliteShipVoApi:clear()
    self.maxStar = 0
    self.maxBuildLv = 0
    self.shipListCfg = nil
    self.fleetStarTb = nil
    self.resBag = nil
    self.skillEquipTb = nil
    self.initFlag = nil
end

function eliteShipVoApi:initData(data)
    if data then
        if data.sMax then -- 最大星级
            self.maxStar = data.sMax
        end
        if data.bMax then -- 最大建筑等级
            self.maxBuildLv = data.bMax
        end
        if data.ship then
            self:initFleetStarTb(data.ship)
        end
        if data.bag then
            self.resBag = data.bag
        end
        if data.skill then
            self.skillEquipTb = data.skill
            self.initFlag = true
        end
    end
    self:formatShipListCfg()
end

function eliteShipVoApi:checkInit()
    if self.initFlag==true then
        return true
    else
        return false
    end
end

function eliteShipVoApi:getEliteShipRequest()
    local cmd="eliteShip.eliteShip.refresh"
    local params={}
    local function onRequestEnd(fn,data)
        base:checkServerData(data)
    end
    local callback=onRequestEnd
    return cmd,params,callback
end

-- 刷新数据
function eliteShipVoApi:refreshData(callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:initData(sData.data.eliteShip)
            if callback then
                callback()
            end
        end
    end
    socketHelper:eliteShipRefresh(requestCallBack)
end

-- 装备精锐技能
function eliteShipVoApi:equipSkill(callback,fleetGroup,skillKey)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:eliteShipEquipSkill(requestCallBack,fleetGroup,skillKey)
end

-- 卸载精锐技能
function eliteShipVoApi:takeOffSkill(callback,fleetGroup)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:eliteShipTakeOffSkill(requestCallBack,fleetGroup)
end

-- 战舰升星
function eliteShipVoApi:riseStar(callback,fleetKey)
    -- 判断此战舰系列解锁的技能，如果技能未解锁，那升星之后需要提示新解锁的技能
    local fleetGroup = self:getFleetGroup(fleetKey)
    local groupCfg = self:getGroupCfg(fleetGroup)
    local skillKey = groupCfg.unlockSkill
    local isUnlock = self:checkSkillUnlock(skillKey)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback(isUnlock==false and skillKey or nil)
            end
        end
    end
    socketHelper:eliteShipStarRise(requestCallBack,fleetKey)
end

-- 建筑入口面板
function eliteShipVoApi:showCenterDialog(layerNum)
    if base.eliteShipSwitch~=1 then
        do return end
    end
    if playerVoApi:getPlayerLevel()<self:getOpenLevel() then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{self:getOpenLevel()}),30)
        do return end
    end
    local function requestCallBack()
        require "luascript/script/game/scene/gamedialog/eliteShip/eliteShipDialog"
        local td=eliteShipDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("eliteShip_buildName"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    eliteShipVoApi:refreshData(requestCallBack)
end

-- 舰船分类（升星分类）
function eliteShipVoApi:showMainDialog(layerNum,fleetType,fleetGroup)
    -- if self:isOpen()==false then
    --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{boatSkinCfg.main.unlocklevel}),28)
    --     do return end
    -- end
    require "luascript/script/game/scene/gamedialog/eliteShip/eliteShipStarDialog"
    local td=eliteShipStarDialog:new(fleetType,fleetGroup)
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("eliteShip_function1"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)

end

function eliteShipVoApi:showSkillDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/eliteShip/eliteShipSkillDialog"
    local td=eliteShipSkillDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("eliteShip_function2"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 建筑升级小面板
function eliteShipVoApi:showBuildUpgradeSmallDialog(layerNum,parent,callBack)
    require "luascript/script/game/scene/gamedialog/eliteShip/eliteShipBuildUpgradeSD"
    local td=eliteShipBuildUpgradeSD:new()
    td:init(layerNum,parent,callBack)
end

-- 选择精锐技能小面板
function eliteShipVoApi:showSelectSkillSmallDialog(layerNum,callBack,fleetGroup)
    require "luascript/script/game/scene/gamedialog/eliteShip/eliteShipSelectSkillSD"
    local td=eliteShipSelectSkillSD:new()
    td:init(layerNum,callBack,fleetGroup)
end

-- 精锐技能信息小面板
function eliteShipVoApi:showSkillInfoSmallDialog(layerNum,skillKey,targetGroup,parent)
    require "luascript/script/game/scene/gamedialog/eliteShip/eliteShipSkillInfoSD"
    local td=eliteShipSkillInfoSD:new()
    td:init(layerNum,skillKey,targetGroup,parent)
end

-- 战舰升星小面板
function eliteShipVoApi:showSkillRiseSmallDialog(layerNum,parent,fleetKey,callback)
    require "luascript/script/game/scene/gamedialog/eliteShip/eliteShipStarRiseSD"
    local td=eliteShipStarRiseSD:new()
    td:init(layerNum,parent,fleetKey,callback)
end

function eliteShipVoApi:showSkillUnlockSmallDialog(layerNum,skillKey)
    require "luascript/script/game/scene/gamedialog/eliteShip/eliteShipSkillUnlockSD"
    local td=eliteShipSkillUnlockSD:new()
    td:init(layerNum,skillKey)
end

function eliteShipVoApi:getOpenLevel()
    return eliteShipCfg.openLv
end

function eliteShipVoApi:isOpen()
    if base.eliteShipSwitch==1 and playerVoApi:getPlayerLevel()>=self:getOpenLevel() then
        return true
    else
        return false
    end
end

-- 获取建筑id
function eliteShipVoApi:getBuildBid()
    return 112
end

-- 获取建筑类型
function eliteShipVoApi:getBuildType()
    local buildType = 19
    local vo = buildingVoApi:getBuildiingVoByBId(self:getBuildBid())
    if vo and vo.type then
        buildType = vo.type
    end
    return buildType
end

-- 获取建筑等级
function eliteShipVoApi:getBuildLv()
    local vo = buildingVoApi:getBuildiingVoByBId(self:getBuildBid())
    local level = 0
    if vo and vo.level then
        level = vo.level
    end
    return level
end

-- 获取建筑最高等级
function eliteShipVoApi:getBuildMaxLv()
    return self.maxBuildLv
end

-- 建筑是否已满级
function eliteShipVoApi:checkBuildLvMax()
    if self:getBuildLv()>=self:getBuildMaxLv() then
        return true
    else
        return false
    end
end

-- 获取建筑增加属性配置
function eliteShipVoApi:getBuildPropertyCfg(targetLv)
    local lv = targetLv or self:getBuildLv()
    local cfg = eliteShipCfg.buildingUp[lv]
    if cfg then
        return cfg
    else
        return eliteShipCfg.buildingUp[1]
    end
end

-- 建筑增加的属性
function eliteShipVoApi:getBuildProperty(sortFlag,targetLv,shipKey)
    local cfg = G_clone(self:getBuildPropertyCfg(targetLv))
    if targetLv==nil and self:getBuildLv()==0 then -- 0级没有配置，需要克隆一份临时的，然后将数值都改成0
        for k,v in pairs(cfg.attUp) do
            cfg.attUp[k] = 0
        end
    end
    if shipKey and self:isShowFleetStar(shipKey)==true then
        for k,v in pairs(cfg.attUp) do
            local value = self:getFleetBuildAttUp(shipKey)
            if value>0 then
                cfg.attUp[k] = cfg.attUp[k] * (1 + value)
            end 
        end
    end
    if sortFlag==true then
        return superEquipVoApi:getEquipAttUpForShow(cfg.attUp)
    else
        return cfg.attUp
    end
end

-- 建筑升级是否有额外效果（解锁升星上限）
function eliteShipVoApi:getBuildUnlockStarLimit(targetLv)
    local cfg = self:getBuildPropertyCfg(targetLv)
    if cfg.starLimit then
        return getlocal("eliteShip_buildStarLimit",{cfg.starLimit})
    end
end

-- 建筑升级需要道具
function eliteShipVoApi:getBuildUpgradeNeedProp(targetLv)
    local cfg = self:getBuildPropertyCfg(targetLv)
    return FormatItem(cfg.need)
end

-- 配置格式整理，分离出4种类型战舰和多系列战舰
function eliteShipVoApi:formatShipListCfg()
    if self.shipListCfg==nil then
        self.shipListCfg = {}
        for k,v in pairs(eliteShipCfg.shipList) do
            if self.shipListCfg[v.type]==nil then
                self.shipListCfg[v.type] = {}
            end
            if self.shipListCfg[v.type][v.group]==nil then
                self.shipListCfg[v.type][v.group] = {}
            end
            v.key = k
            table.insert(self.shipListCfg[v.type][v.group],v)
        end
    end
end

-- 获取某系列战舰的数量
function eliteShipVoApi:getShipTypeGroupTb(fleetType)
    local tb = {}
    if self.shipListCfg[fleetType] then
        for k,v in pairs(self.shipListCfg[fleetType]) do
            local flag = 0
            for kk,vv in pairs(tb) do
                if vv==k then
                    flag = 1
                    do break end
                end
            end
            if flag==0 then
                table.insert(tb,k)
            end
        end
    end
    local function sortAsc(a, b)
        return a<b
    end
    table.sort(tb,sortAsc)
    return tb
end

-- 获取某系列战舰的list
function eliteShipVoApi:getShipListByGroup(fleetType,group)
    if self.shipListCfg[fleetType] and self.shipListCfg[fleetType][group] then
        return self.shipListCfg[fleetType][group]
    end
end

-- 某系是否可以装备技能
function eliteShipVoApi:checkGroupCanEquipSkill(fleetGroup)
    local cfg = eliteShipCfg.group[fleetGroup]
    local flag = false
    if cfg and cfg.ship then
        for k,v in pairs(cfg.ship) do
            if self:getFleetStar(v)>0 then
                flag = true
                do break end
            end
        end
    end
    return flag
end

-- 获取某系列装备的技能key
function eliteShipVoApi:getGroupEquipSkillKey(fleetGroup)
    if self.skillEquipTb then
        return self.skillEquipTb[tostring(fleetGroup)]
    end
end

-- 获取fleetGroup系列技能在tb中的索引
function eliteShipVoApi:getGroupEquipSkillKeyIndex(fleetGroup,tb)
    local skillKey = self:getGroupEquipSkillKey(fleetGroup)
    if skillKey then
        for k,v in pairs(tb) do
            if skillKey==v then
                return k
            end
        end
    end
end

-- 获取技能配置
function eliteShipVoApi:getSkillCfg(skillKey)
    return eliteShipCfg.skillList[skillKey]
end

-- 获取技能名称
function eliteShipVoApi:getSkillNameStr(skillKey)
    return getlocal(eliteShipVoApi:getSkillCfg(skillKey)["name"])
end

-- 获取技能描述
function eliteShipVoApi:getSkillDescStr(skillKey,skillLv)
    local cfg = self:getSkillCfg(skillKey)
    local lv = skillLv or self:getSkillBaseLevel(skillKey)
    if lv<=0 then
        return getlocal("eliteShip_skillDescZero")
    end
    local descId = cfg.descId[lv]
    local params = {}
    if cfg.p1 then
        params[1] = cfg.p1[lv]
    end
    if cfg.p2 then
        params[2] = cfg.p2[lv]
    end
    if cfg.p3 then
        params[3] = cfg.p3[lv]
    end
    local paramIdx = 5
    if cfg.attType then
        for k,v in pairs(cfg.attType) do
            params[paramIdx] = G_getBuffNameById(G_getFleetBuffIndexByKey(v))
            paramIdx = paramIdx + 1
            params[paramIdx] =  cfg.percent[lv][k]
            paramIdx = paramIdx + 1
        end
    end
    for k,v in pairs(params) do
        if type(v)=="number" then
            if math.floor(v)<v then -- 不是整数的，都乘以100
                params[k] = params[k]*100
            end
        end
    end
    return getlocal("elite_skillDesc_"..cfg.descId[lv],params)
end

-- 获取技能图标名
function eliteShipVoApi:getSkillIconPic(skillKey)
    return eliteShipVoApi:getSkillCfg(skillKey)["icon"]
end

-- 获取该技能装备在哪个位置
function eliteShipVoApi:getSkillEquipTypeAndGroup(skillKey)
    if self.skillEquipTb then
        for k,v in pairs(self.skillEquipTb) do
            if v==skillKey then
                return tonumber(k)
            end
        end
    end
end

-- 获取某系列装备的技能名字
function eliteShipVoApi:getGroupEquipSkillName(fleetGroup)
    local skillKey = eliteShipVoApi:getGroupEquipSkillKey(fleetGroup)
    if skillKey then
        return self:getSkillNameStr(skillKey)
    else
        return getlocal("eliteShip_skill_null")
    end
end

-- 初始化所有战舰的星级
function eliteShipVoApi:initFleetStarTb(data)
    self.fleetStarTb = {}
    for k,v in pairs(data) do
        self.fleetStarTb[k] = type(v)=="table" and v[2] or v
    end
    self:initSkillBaseLevel()
end

-- 获取该战舰当前星级
function eliteShipVoApi:getFleetStar(fleetKey)
    local starNum = 0
    if self.fleetStarTb and self.fleetStarTb[fleetKey] then
        starNum = self.fleetStarTb[fleetKey]
    end
    return starNum
end

-- 获取战舰最高星级(也是技能的最高基础等级，因为技能的基础等级=同系船的最低星级)
function eliteShipVoApi:getFleetStarMax()
    return self.maxStar
end

-- 获取战舰的系列映射（1=1 2=2，4=3，8=4）
function eliteShipVoApi:getFleetStrenType(fleetKey)
    local fleetCfg = self:getFleetCfg(fleetKey)
    return fleetCfg.strenType
end

-- 获取当前战舰星级上限
function eliteShipVoApi:getFleetStarLimit(fleetKey)
    local cfg = eliteShipCfg.strength[self:getFleetStrenType(fleetKey)]
    local buildLv = self:getBuildLv()
    local limit = 0
    local needLv = 0
    for k,v in pairs(cfg) do
        if buildLv>=v.bLevel then
            limit = k
        else
            needLv = v.bLevel
            do break end
        end
    end
    return limit,needLv
end

function eliteShipVoApi:checkFleetStarMax(fleetKey)
    if self:getFleetStar(fleetKey)>=self:getFleetStarMax() then
        return true
    else
        return false
    end
end

-- 该系列所有战舰的星级总数
function eliteShipVoApi:getGroupFleetStarNumTotal(fleetGroup)
    local groupCfg = self:getGroupCfg(fleetGroup)
    local starNum = 0 
    for k,v in pairs(groupCfg.ship) do
        starNum = starNum + self:getFleetStar(v)
    end
    return starNum
end

-- 初始化精锐技能的基础等级
function eliteShipVoApi:initSkillBaseLevel()
    self.skillBaseLvTb = {}
    for k,v in pairs(eliteShipCfg.group) do
        local starNum = self:getGroupFleetStarNumTotal(k)
        local skillLv = starNum>0 and 0 or nil
        for kk,vv in pairs(v.needStar) do
            if starNum>=vv then
                skillLv = kk
            else
                do break end
            end
        end
        self.skillBaseLvTb[v.unlockSkill] = skillLv
    end
end

-- 获取技能最高能达到的基础等级（跟系列战舰星数有关）
function eliteShipVoApi:getSkillBaseLvMax(skillKey)
    local skillCfg = self:getSkillCfg(skillKey)
    local groupCfg = self:getGroupCfg(skillCfg.group)
    local fleetStarNumMax = (#groupCfg.ship) * self:getFleetStarMax()
    local maxLv = 0
    for k,v in pairs(groupCfg.needStar) do
        if fleetStarNumMax>=v then
            maxLv = k
        else
            do break end
        end
    end
    return maxLv
end

-- 获取精锐技能的基础等级
function eliteShipVoApi:getSkillBaseLevel(key)
    return self.skillBaseLvTb[key] or 0
end

function eliteShipVoApi:getFleetEquipSkillLevel(fleetKey,skillKey)
    return self:getFleetStar(fleetKey) + self:getSkillBaseLevel(skillKey)
end

function eliteShipVoApi:sortSkill(tb)
    local function sortHandler(a,b)
        local aUnlock = self:checkSkillUnlock(a)
        local bUnlock = self:checkSkillUnlock(b)
        if aUnlock==bUnlock then
            local aLv = self:getSkillBaseLevel(a)
            local bLv = self:getSkillBaseLevel(b)
            if aLv~=bLv then
                return aLv>bLv
            else
                local aId = tonumber(RemoveFirstChar(a))
                local bId = tonumber(RemoveFirstChar(b))
                return aId<bId
            end
        else
            if aUnlock==true then
                return true
            else
                return false
            end
        end
    end
    table.sort(tb,sortHandler)
    return tb
end

-- 获取所有精锐技能的key
function eliteShipVoApi:getAllSkill()
    local tb = {}
    for k,v in pairs(eliteShipCfg.skillList) do
        table.insert(tb,k)
    end
    tb = self:sortSkill(tb)
    return tb
end

-- 获取当前已解锁的精锐技能列表
function eliteShipVoApi:getUnlockSkill()
    local tb = {}
    for k,v in pairs(self.skillBaseLvTb) do
        table.insert(tb,k)
    end
    tb = self:sortSkill(tb)
    return tb
end

-- 技能是否已经解锁
function eliteShipVoApi:checkSkillUnlock(skillKey)
    if self.skillBaseLvTb and self.skillBaseLvTb[skillKey] then
        return true
    else
        return false
    end
end

-- 获取某战舰的光环技能名字
function eliteShipVoApi:getFleetRingSkillName(fleetKey)
    local cfg = G_getFleetCfgByKey(fleetKey)
    return getlocal("tank_gh_name_"..cfg.buffShow[1]).." "..G_LV()..cfg.buffShow[2]
end

-- 获取某战舰的光环技能数值
function eliteShipVoApi:getFleetRingSkillValue(fleetKey,star)
    local cfg = G_getFleetCfgByKey(fleetKey)
    local value = tonumber(cfg.buffvalue)
    local starCfg = self:getFleetStarCfg(fleetKey,star)
    if starCfg then
        value = value * (1 + starCfg.effectUp)
    end
    local keyTmp = ""
    if tonumber(cfg.buffvalue)>=1 then -- 如果数值不是小数，则按击破的格式处理（恶心）
        keyTmp = "arp"
    end
    return redEquipVoApi:getEffectValueStr(keyTmp,value,true)
end

-- 战舰信息界面的光环数值获取精英战舰的加成
function eliteShipVoApi:getFleetRingSkillValueForInfo(fleetId,value)
    if self:isOpen()==false then
        do return value end
    end
    local fleetKey = "a"..fleetId
    local fleetStar = self:getFleetStar(fleetKey)
    if fleetStar<=0 then
        do return value end
    end
    local cfg = G_getFleetCfgByKey(fleetKey)
    local bRet = value or 0
    local starCfg = self:getFleetStarCfg(fleetKey,fleetStar)
    if starCfg then
        bRet = bRet * (1 + starCfg.effectUp)
    end
    return bRet
end

-- 获取group系列配置
function eliteShipVoApi:getGroupCfg(fleetGroup)
    return eliteShipCfg.group[tonumber(fleetGroup)]
end

-- 获取战舰配置
function eliteShipVoApi:getFleetCfg(fleetKey)
    return eliteShipCfg.shipList[fleetKey]
end

-- 获取战舰类型 战列 潜艇 护卫 航母
function eliteShipVoApi:getFleetType(fleetKey)
    return eliteShipVoApi:getFleetCfg(fleetKey)["type"]
end

-- 获取战舰系列  
function eliteShipVoApi:getFleetGroup(fleetKey)
    return eliteShipVoApi:getFleetCfg(fleetKey)["group"]
end

-- 获取战舰星级加成配置
function eliteShipVoApi:getFleetStarCfg(fleetKey,star)
    local fleetType = self:getFleetType(fleetKey)
    local map = {[1]=1,[2]=2,[4]=3,[8]=4}
    if star then
        return eliteShipCfg.strength[map[fleetType]][star]
    else
        return eliteShipCfg.strength[map[fleetType]]
    end
end

-- 获取当前战舰星级对建筑属性加成值
function eliteShipVoApi:getFleetBuildAttUp(fleetKey,star)
    local starLv = star or self:getFleetStar(fleetKey)
    local cfg = self:getFleetStarCfg(fleetKey,starLv)
    local value = cfg==nil and 0 or cfg.attUP
    return value
end

-- 获取战舰升星所需材料道具
function eliteShipVoApi:getFleetStarRiseNeed(fleetKey,star)
    local cfg = self:getFleetStarCfg(fleetKey,star)
    return FormatItem(cfg.need)
end

-- 获取材料道具配置
function eliteShipVoApi:getPropCfg(propKey)
    return eliteShipCfg.item[propKey]
end

-- 获取材料道具库存
function eliteShipVoApi:getPropNum(propKey)
    local num = 0
    if self.resBag then
        num = self.resBag[propKey] or 0
    end
    return num
end

-- 获取升星相关的材料
function eliteShipVoApi:getStarPropList()
    local tb = {elite={}}
    for k,v in pairs(eliteShipCfg.item) do
        if v.type==2 then
            local tmp = {}
            tmp[k] = self:getPropNum(k)
            tmp.index = v.index
            table.insert(tb.elite,tmp)
        end
    end
    tb = FormatItem(tb)
    local function sortAsc(a, b)
        return a.index<b.index
    end
    table.sort(tb,sortAsc)
    return tb
end

-- 获取技能的同系战舰
function eliteShipVoApi:getSkillGroupFleetKey(skillKey)
    local cfg = self:getSkillCfg(skillKey)
    local groupCfg = self:getGroupCfg(cfg.group)
    return groupCfg.ship
end

-- 是否显示战舰星级（有些船不支持）
function eliteShipVoApi:isShowFleetStar(fleetId)
    local shipKey = type(fleetId)=="number" and "a"..fleetId or fleetId
    if self:getFleetCfg(shipKey)==nil then
        return false
    else
        return true
    end
end

-- 获取精英战舰总强度
function eliteShipVoApi:getEliteShipFleetScore(fleetStar)
    local power = 0
    local buildLv = fleetStar[7] or 0 -- 战舰星级的第七位存放建筑等级
    if buildLv>0 then -- 建筑都没升级，还有啥强度了
        local buildPower = self:getBuildPropertyCfg(buildLv)["qiangdu"]
        for k=1,6 do
            local fleetPower = 0
            if fleetStar[k] then
                fleetPower = (eliteShipCfg.fleetPowerParam[fleetStar[k]] or 0)*buildPower
            end
            power = power + fleetPower
        end
    end
    return power
end

-- 获取精锐技能总强度
function eliteShipVoApi:getEliteShipSkillScore(skillTb)
    local power = 0
    for k=1,6 do
        if skillTb[k] then
            local skillPower = 0
            local skillKey,skillLv = skillTb[k][1],skillTb[k][2]
            if skillKey then
                local skillCfg = self:getSkillCfg(skillKey)
                skillPower = skillCfg.spSkillQd[skillLv] or 0
            end
            power = power + skillPower
        end
    end
    return power
end

-- 获取精英战舰和精锐技能的总强度
function eliteShipVoApi:getEliteShipScore(fleet,skill)
    return self:getEliteShipFleetScore(fleet) + self:getEliteShipSkillScore(skill)
end

-- 获取基础资源数量
function eliteShipVoApi:getResNumNow(key)
    if key=="r1" then
        return playerVoApi:getR1()
    elseif key=="r2" then
        return playerVoApi:getR2()
    elseif key=="r3" then
        return playerVoApi:getR3()
    elseif key=="r4" then
        return playerVoApi:getR4()
    elseif key=="gold" then
        return playerVoApi:getGold()
    else
        return self:getPropNum(key)
    end
end

function eliteShipVoApi:showSkillDetailSD(layerNum,skillKey)
    local cfg = self:getSkillCfg(skillKey)
    local strTb = {getlocal("eliteShip_skillInfoDesc1"),getlocal("eliteShip_skillInfoDesc2")}
    local colorTb = {}
    local lv = self:getSkillBaseLevel(skillKey) + #strTb
    local skillLvMax = self:getFleetStarMax() + eliteShipVoApi:getSkillBaseLvMax(skillKey)
    for k=1,skillLvMax do
        table.insert(strTb,getlocal("eliteShip_skillLvFont",{k})..self:getSkillDescStr(skillKey,k))
        if k==lv then
            colorTb[k] = G_ColorEquipGreen
        end
    end
    G_showInfoTvSmallDialog(layerNum,strTb,colorTb)
end

function eliteShipVoApi:getFleetSkillSmallIconInfo(fleetKey)
    local starNum = self:getFleetStar(fleetKey)
    local skillBgPic,skillIconPic,eliteSkillStr,skillStrColor,equipSkillFlag,skillKey = nil,nil,nil,nil,nil,nil
    if starNum>0 then
        local fleetGroup = self:getFleetGroup(fleetKey)
        skillKey = self:getGroupEquipSkillKey(fleetGroup)
        skillBgPic = "eliteShip_skillBg2.png"
        skillStrColor = G_PropertyColor23
        if skillKey then
            skillIconPic = self:getSkillIconPic(skillKey)
            eliteSkillStr = self:getSkillNameStr(skillKey).." "..G_LV()..eliteShipVoApi:getFleetEquipSkillLevel(fleetKey,skillKey)
            equipSkillFlag = 1
        else
            skillIconPic = "eliteShip_skillAdd.png"
            eliteSkillStr = getlocal("eliteShip_prompt8")
            equipSkillFlag = 2
        end
    else
        skillBgPic = "eliteShip_skillLock.png"
        eliteSkillStr = getlocal("eliteShip_prompt6")
        skillStrColor = G_ColorWhite
        equipSkillFlag = 3
    end
    return skillBgPic,skillIconPic,eliteSkillStr,skillStrColor,equipSkillFlag,skillKey
end

function eliteShipVoApi:getFleetGroupBySkillKey(skillKey)
    local cfg = self:getSkillCfg(skillKey)
    return cfg.group
end

-- 获取系列等级（就是该系列专属技能的等级）
function eliteShipVoApi:getGroupLevel(fleetGroup)
    local groupCfg = self:getGroupCfg(fleetGroup)
    local skillKey = groupCfg.unlockSkill
    return self:getSkillBaseLevel(skillKey)
end

function eliteShipVoApi:getFleetGroupLevelUpNeed(fleetGroup,level)
    local groupCfg = self:getGroupCfg(fleetGroup)
    local starNum = self:getGroupFleetStarNumTotal(fleetGroup)
    return starNum,groupCfg.needStar[level]
end

-- 标记一个新解锁的技能，在技能界面显示红点
function eliteShipVoApi:addNewUnlcokSkill(skillKey,flag)
    local skillList = self:getNewUnlockSkill() or {}
    skillList[skillKey] = flag
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local key = zoneId.."@"..uid.."@esNewSkill"
    local valueStr = G_Json.encode(skillList)
    CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
    CCUserDefault:sharedUserDefault():flush()
end

-- 移除新解锁的技能标记
function eliteShipVoApi:removeNewUnlcokSkill(skillKey)
    self:addNewUnlcokSkill(skillKey,nil)
end

-- 获取新解锁的技能
-- skillKey非空，则判断此技能是否为新解锁的
function eliteShipVoApi:getNewUnlockSkill(skillKey)
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local key = zoneId.."@"..uid.."@esNewSkill"
    local valueStr = CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr and valueStr~="" then
        local skillList = G_Json.decode(valueStr)
        if skillList and type(skillList)=="table" then
            if skillKey then
                if skillList[skillKey]==1 then
                    return true
                end
            else
                return skillList
            end
        end
    end
end



