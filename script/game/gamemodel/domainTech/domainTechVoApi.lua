require "luascript/script/config/gameconfig/domainTechCfg"
-- 海域科技
domainTechVoApi=
{
    aTechList = {}, -- 军团海域科技
    aTechQueue = {}, -- 军团海域科技队列
    aTechInitFlag = nil, -- 军团海域科技初始化标识
    
    pTechList = {}, -- 个人联动科技
    pTechActive = {}, -- 个人科技（主动使用时间戳）
    pTechInitFlag = nil, -- 军团海域科技初始化标识

    equipList = {}, -- 核心装备
    equipUsedList = {} -- 核心装备的6个装备位
}

-- 清理数据
function domainTechVoApi:clear()
    self.aTechList = {}
    self.aTechQueue = {}
    self.aTechInitFlag = nil

    self.pTechList = {}
    self.pTechActive = {}
    self.pTechInitFlag = nil

    self.equipList = {}
    self.equipUsedList = {}
end

-- 军团模块同步数据
function domainTechVoApi:initData(data)
    if data then
        if data.techlist then
            self.aTechList = data.techlist
            self.aTechInitFlag = true
        end
        if data.tectqueues then
            self.aTechQueue = data.tectqueues
        end
    end
end

-- 个人联动同步数据
function domainTechVoApi:initData2(data)
    if data then
        if data.clist then
            self.pTechList = data.clist
            self.pTechInitFlag = true
        end
        if data.techCD then
            self.pTechActive = data.techCD
        end
        if data.equip then
            self.equipList = data.equip
        end
        if data.equipused then
            self.equipUsedList = data.equipused
        end
        eventDispatcher:dispatchEvent("player.sys.tipRefresh",{})
        eventDispatcher:dispatchEvent("player.dialogtab1.refresh",{})
    end
end

function domainTechVoApi:requestInitByOther(rType,callBack)
    if self:checkOpen()==false then
        if callBack then
            callBack()
        end
        do return end
    end
    if rType==1 then -- 军团科技初始化
        if self.aTechInitFlag==nil then
            self:requestInit(callBack,true)
        else
            if callBack then
                callBack()
            end
        end
    else
        -- 个人联动科技初始化
        if self.pTechInitFlag==nil then
            self:requestPersonInit(callBack,true)
        else
            if callBack then
                callBack()
            end
        end
    end
end

-- 海域科技 军团科技初始化
function domainTechVoApi:requestInit(callBack,flag)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        elseif flag==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:domainTechInit(requestCallBack)
end

-- 海域核心科技 个人联动初始化
function domainTechVoApi:requestPersonInit(callBack,flag)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        elseif flag==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:domainTechPersonInit(requestCallBack)
end

-- 海域科技 军团科技界面
function domainTechVoApi:showDomainTechMainDialog(layerNum)
    if self:checkOpen(true)==false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/domainTech/domainTechMainDialog"
        local td=domainTechMainDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("domainTech_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInit(showDialog)
end

-- 海域科技 个人联动科技
function domainTechVoApi:showDomainTechPersonDialog(layerNum,noRequest)
    if self:checkOpen(true)==false then
        do return end
    end
    if allianceVoApi:checkIsHasAlliance(layerNum)==false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/domainTech/domainTechPersonDialog"
        local td=domainTechPersonDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("domainTech_person"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end

    local function refreshBagData()
        local omegaFightDayCfg = omegaTeamVoApi:getOmegaTeamCfg("openWeek")
        local weekDay = G_getFormatWeekDay(base.serverTime)
        if omegaTeamVoApi:isCanEnter() == true and weekDay >= omegaFightDayCfg[1] and weekDay <= omegaFightDayCfg[2] then -- 欧米伽小队进攻时会掉落相关道具（只会在战报里通知），需要同步数据
            G_SyncData(showDialog)
        else
            showDialog()
        end
    end

    if noRequest==true then
        refreshBagData()
    else
        self:requestPersonInit(refreshBagData)
    end
end

-- 海域科技 个人联动 
-- coreType：1内产 2战术 3核心装备
function domainTechVoApi:showPersonFunctionDialog(layerNum,coreType,closeCallBack)
    if self:checkOpen(true)==false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/domainTech/domainTechPersonFuncDialog"
        local td=domainTechPersonFuncDialog:new(coreType,closeCallBack)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("domainTech_person_btn"..coreType),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
        return td
    end
    self:requestInit(showDialog)
end

-- 海域科技 个人科技 升级
-- layerNum需要比快捷面板高
function domainTechVoApi:showTechUpgradeSmallDialog(layerNum,parent,techKey)
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/domainTech/domainTechUpgradeSD"
    local td=domainTechUpgradeSD:new()
    td:init(layerNum+1,parent,techKey)
end

-- 海域科技 核心装备 升级
-- layerNum需要比快捷面板高
function domainTechVoApi:showEquipUpgradeSmallDialog(layerNum,parent,equipKey)
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/domainTech/domainTechEquipUpgradeSD"
    local td=domainTechEquipUpgradeSD:new()
    td:init(layerNum+1,parent,equipKey)
end

-- 海域科技 快捷操作小面板
function domainTechVoApi:showQuickSmallDialog(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/domainTech/domainTechQuickSD"
    local td=domainTechQuickSD:new()
    td:init(layerNum,parent)
    return td
end

-- 海域科技 选择装备
function domainTechVoApi:showSelectEquipSmallDialog(layerNum,parent,slotIdx)
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/domainTech/domainTechSelectEquipSD"
    local td=domainTechSelectEquipSD:new()
    td:init(layerNum,parent,slotIdx)
end

-- 海域科技 激活主动技能
function domainTechVoApi:showTeckActiveSmallDialog(layerNum,parent,techKey)
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/domainTech/domainTechActiveSD"
    local td=domainTechActiveSD:new()
    td:init(layerNum,parent,techKey)
end

-- 是否开启
function domainTechVoApi:checkOpen(showTips)
    if allianceVoApi:isHasAlliance() == false then
        if showTips==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab1_lb5"),30,nil,true)
        end
        return false
    end
    if base.domainTechSwitch~=1 then
        if showTips==true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("not_open"), 28)
        end
        return false
    end
    local openLv = self:getConfig("openLv")
    if playerVoApi:getPlayerLevel()<openLv then
        if showTips==true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tactical_lvNotEnought",{openLv}), 28)
        end
        return false
    end
    return true
end

-- 只读，禁止修改
function domainTechVoApi:getConfig(param)
    if param then
        return domainTechCfg[param]
    else
        return domainTechCfg
    end
end

-- 科技配置
function domainTechVoApi:getTechCfg(key)
    local cfg = self:getConfig("allianceTechList")
    if cfg[key] then
        return cfg[key]
    end
    cfg = self:getConfig("personCoreList")
    if cfg[key] then
        return cfg[key]
    end
end

-- 军团科技
function domainTechVoApi:getAllianceTech()
    return self.aTechList
end

-- 个人科技
function domainTechVoApi:getPersonTech()
    return self.pTechList
end

-- 核心装备
function domainTechVoApi:getEquipList(key)
    if key then
        return self.equipList[key]
    else
        return self.equipList
    end
end

-- 军团科技升级队列
function domainTechVoApi:getAllianceTechQueue(tid)
    if tid then
        return self.aTechQueue[tid]
    else
        return self.aTechQueue
    end
end

-- 军团科技升级队列 同步
function domainTechVoApi:syncAllianceTechQueue(key,data)
    -- 先判断是否延时推送，如果当前数据中此key的开始时间早于data，则data数据已过期，不需要再同步
    if self.aTechQueue[key] then
        if self.aTechQueue[key][1]<data[1] then
            do return end
        end
    end
    self.aTechQueue[key] = data
end

-- 科技等级
function domainTechVoApi:getTechLevel(key)
    local list = self:getAllianceTech()
    if list[key] then
        return list[key]
    end
    list = self:getPersonTech()
    if list[key] then
        return list[key]
    end
    return 0
end

-- 获取核心装备等级
function domainTechVoApi:getEquipLv(key)
    local equipVo = self:getEquipList(key)
    if equipVo then
        return equipVo
    else
        return 0
    end
end

-- 科技名字
function domainTechVoApi:getTechNameStr(key,lv)
    local str = getlocal("domainTech_name_"..key)
    if lv then
        str = str.." "..G_LV()..lv
    end
    return str
end

function domainTechVoApi:getType(key)
    local cType = string.sub(key,1,1)
    return cType
end

-- 科技描述
function domainTechVoApi:getTechDescStr(key,lv)
    local cType = self:getType(key)
    if cType=="t" or cType=="c" then -- 军团科技 个人科技
        return getlocal("domainTech_desc_"..key,{self:getTechEffectStr(key,lv,nil,true)})
    elseif cType=="e" or cType=="s" then -- 核心装备 装备技能
        local cfg
        if cType=="e" then
            local equipCfg = self:getEquipCfg(key,lv)
            cfg =self:getEquipSkillCfg(equipCfg.unlockSkill[1],equipCfg.unlockSkill[2])
        else
            cfg =self:getEquipSkillCfg(key,lv)
        end
        local params = {}
        if cfg.param1 then
            params[1] = cfg.param1
        end
        if cfg.param1 then
            params[2] = cfg.param2
        end
        if cfg.param1 then
            params[3] = cfg.param3
        end
        local paramIdx = 5
        if cfg.attType then
            for k,v in pairs(cfg.attType) do
                params[paramIdx] = G_getBuffNameById(G_getFleetBuffIndexByKey(v))
                paramIdx = paramIdx + 1
                params[paramIdx] =  cfg.param[k]
                paramIdx = paramIdx + 1
            end
        end
        if cfg.paramType then
            for k,v in pairs(params) do
                if cfg.paramType[k]==1 and type(params[k])=="number" then
                    params[k] = params[k] * 100
                end
            end
        end
        return getlocal("domainTech_desc_e"..RemoveFirstChar(key),params)
    end
end

function domainTechVoApi:getIconSp(key,handler,iconbg,pos)
    local cType = self:getType(key)
    local sp = LuaCCSprite:createWithSpriteFrameName("domainTech_icon_"..key..".png",handler or (function()end))
    local iconBg = nil
    if iconbg==true then
        local bgPic = "domainTech_techBg.png"
        if cType=="e" then
            bgPic = "domainTech_equipBg.png"
        end
        iconBg = CCSprite:createWithSpriteFrameName(bgPic)
        iconBg:setPosition(sp:getContentSize().width/2,sp:getContentSize().height/2)
        sp:addChild(iconBg,-1)
    end

    if cType=="e" then -- 装备icon右上角显示装备位
        local equipPos = pos or self:getSlotIdxOfEquipKey(key)
        if equipPos then
            local partIcon = CCSprite:createWithSpriteFrameName("accessoryPos_"..equipPos..".png")
            if partIcon then
                partIcon:setAnchorPoint(ccp(1,1))
                partIcon:setPosition(sp:getContentSize().width,sp:getContentSize().height)
                partIcon:setScale(sp:getContentSize().width/partIcon:getContentSize().width * 0.32)
                sp:addChild(partIcon)
                partIcon:setTag(66)
            end
        end
    end

    return sp,iconBg
end

-- 取科技等级配置
function domainTechVoApi:getTechLevelCfg(key,lv)
    local techCfg = self:getTechCfg(key)
    local level = lv or self:getTechLevel(key)
    local cfg
    if techCfg.tid then
        cfg = self:getConfig("allianceTechLevelList")
    elseif techCfg.cid then
        cfg = self:getConfig("personCoreLevelList")
    end
    return cfg[techCfg.group][level]
end

-- 科技升级需要时间配置
function domainTechVoApi:getTechUpgradeNeedTime(key,lv)
    local cfg = self:getTechLevelCfg(key,lv)
    if cfg then
        return cfg.time
    else
        return 0
    end
end

-- 科技升级的剩余时间
function domainTechVoApi:getTechUpgradeLeftTime(key)
    local list = self:getAllianceTechQueue()
    if list and list[key] then
        return list[key][2]-base.serverTime,list[key][2]-list[key][1]
    end
    return -1,-1
end

-- 某科技是否满级
function domainTechVoApi:checkAllianceTechMaxLv(key)
    if self:getTechLevel(key)>=self:getTechCfg(key)["maxLv"] then
        return true
    else
        return false
    end
end

-- 兑换公海币解锁需要其他所有海域科技满级
function domainTechVoApi:checkExchangeUnlock()
    local list = self:getAllianceTech()
    local allMax = true
    for k,v in pairs(list) do
        if k=="t1" then
        else
            if self:checkAllianceTechMaxLv(k)==false then
                allMax = false
                do break end
            end
        end
    end
    return allMax
end

-- 获得科技效果值
function domainTechVoApi:getTechEffect(key,lv)
    local techCfg = self:getTechCfg(key)
    if techCfg.initParam then
        if techCfg.group then
            local level = lv or self:getTechLevel(key)
            local techLvCfg = self:getTechLevelCfg(key,level)
            return techCfg.initParam * (techLvCfg==nil and 0 or techLvCfg.param), techCfg.paramType
        else
            return techCfg.initParam
        end
    else
        return 0
    end
end

-- 获得科技效果文字
function domainTechVoApi:getTechEffectStr(key,lv,wuNai,noFlag)
    local value,formatType = self:getTechEffect(key,lv)
    if key=="c5" then
        value = value/60
    end
    local str = ""
    if formatType==2 then
        str = str .. value
    else
        str = str .. (string.format("%.3f",value) * 100)
        if noFlag~=true then
            if wuNai==true then
                str=str.."%%"
            else
                str=str.."%"
            end
        end
    end
    return str
end

-- 获取装备配置
function domainTechVoApi:getEquipCfg(key,lv)
    local cfg = self:getConfig("personCoreEquipList")[key]
    local level = lv or self:getEquipLv(key)
    return cfg[level+1]
end

-- 获取装备技能配置
function domainTechVoApi:getEquipSkillCfg(key,lv)
    local cfg = self:getConfig("personCoreEquipSkillList")[key]
    local level = lv or 0
    return cfg[level+1]
end

-- 个人科技列表 按type区分
function domainTechVoApi:getPersonTechList(showType)
    local tmp = self:getConfig("personCoreList")
    local bRet = {}
    for k,v in pairs(tmp) do
        if v.coreType==showType then
            table.insert(bRet,v)
        end
    end
    return bRet
end

-- 载重buff
function domainTechVoApi:getSkillBuff(cid)
    local buffNum = 0
    if self:checkOpen(false) == true then
        local group = self:getConfig("personCoreList")[cid].group

        local lv = self:getTechLevel(cid)
        if lv > 0 then
            buffNum = self:getConfig("personCoreList")[cid].initParam*self:getConfig("personCoreLevelList")[group][lv].param
        end
    end

    return buffNum
end

-- 获取个人联动科技总等级 
-- coreType:有此参数，计算此类型的总等级
function domainTechVoApi:getPersonTechTotalLv(coreType)
    local totalLv = 0
    local tmp = domainTechVoApi:getPersonTech()
    if coreType then
        for k,v in pairs(tmp) do
            local cfg = self:getTechCfg(k)
            if cfg and cfg.coreType==coreType then
                totalLv = totalLv + v
            end
        end
    else
        for k,v in pairs(tmp) do
            totalLv = totalLv + v
        end
    end
    return totalLv
end

-- 获取个人科技升级所需
function domainTechVoApi:getPersonTechUpgradeNeed(key)
    local cfg = self:getTechCfg(key)
    local bRet = {}
    local unlockFlag = true
    local canUpgrade = true
    if cfg.needTotalLv then
        local totalLv = self:getPersonTechTotalLv(cfg.coreType)
        local isOk = totalLv>=cfg.needTotalLv and true or false
        table.insert(bRet,{"total", cfg.coreType, cfg.needTotalLv, isOk, totalLv})
        if isOk==false then
            unlockFlag = false
        end
    end
    if cfg.needTech then
        local isOk = self:getTechLevel(cfg.needTech[1])>=cfg.needTech[2] and true or false
        table.insert(bRet,{"tech", cfg.needTech[1], cfg.needTech[2], isOk})
        if isOk==false then
            unlockFlag = false
        end
    end
    if cfg.preCore then
        for k,v in pairs(cfg.preCore) do
            local isOk = self:getTechLevel(v[1])>=v[2] and true or false
            table.insert(bRet,{"tech", v[1], v[2], isOk})
            if isOk==false then
                unlockFlag = false
            end
        end
    end
    canUpgrade = unlockFlag
    local lvCfg = self:getTechLevelCfg(key,self:getTechLevel(key)+1)
    if lvCfg and lvCfg.needNums then
        local tmp = FormatItem(lvCfg.needNums)
        for k,v in pairs(tmp) do
            local resNum = bagVoApi:getItemNumId(v.id)
            local isOk = resNum>=v.num and true or false
            table.insert(bRet,{"prop", v, resNum, isOk})
            if isOk==false then
                canUpgrade = false
            end
        end 
    end
    if canUpgrade==true then
        if self:checkAllianceTechMaxLv(key)==true then
            canUpgrade = false
        end
    end
    return bRet,unlockFlag,canUpgrade
end

-- 获取个人科技冷却时间
function domainTechVoApi:getPersonTechCdTime(key)
    local cfg = self:getTechCfg(key)
    if cfg.relatedCid1 then -- 有附属减Cd的技能
        local cdLv = self:getTechLevel(cfg.relatedCid1)
        if cdLv>0 then
            local value = self:getTechEffect(cfg.relatedCid1)
            return math.floor(cfg.initUesCd/(1+value))
        end
    end
    return cfg.initUesCd
end

-- 装备位个数
function domainTechVoApi:getEquipSlotNum()
    return 6
end

-- 当前可以使用的装备列表
function domainTechVoApi:getCanUseEquipList()
    local bRet = {}
    local equipNum = SizeOfTable(self:getConfig("personCoreEquipList"))
    for k=1, equipNum do
        local key = "e"..k
        if self:getEquipLv(key)>0 then
            table.insert(bRet,key)
        end
    end
    return bRet
end

-- 当前可以使用的技能列表
function domainTechVoApi:getCanUseSkillList()
    local bRet = {}
    local techNum = SizeOfTable(self:getConfig("personCoreList"))
    for k=1, techNum do
        local key = "c"..k
        local cfg = self:getTechCfg(key)
        if cfg and cfg.useType==1 and self:getTechLevel(key)>0 then
            table.insert(bRet,key)
        end
    end
    return bRet
end

-- 获取装备位上的装备key
function domainTechVoApi:getEquipSlotKey(slotIdx)
    return self.equipUsedList[slotIdx] or 0
end

-- 获取装备的装备位置
function domainTechVoApi:getSlotIdxOfEquipKey(key)
    for k,v in pairs(self.equipUsedList) do
        if G_checkIsSameString(key,v) then
            return k
        end 
    end
end

-- 获取当前已经装备的装备数
function domainTechVoApi:getEquipedNum()
    local num = 0
    for k,v in pairs(self.equipUsedList) do
        if v~=0 then
            num = num + 1
        end
    end
    return num
end

-- 获取装备的技能等级
function domainTechVoApi:getEquipSkillLv(key)
    local cfg = self:getEquipCfg(key,self:getEquipLv(key))
    return cfg.unlockSkill[2]
end

-- 获取主动科技使用的时间戳
function domainTechVoApi:getTechActiveTime(key)
    return self.pTechActive[key] or 0
end

-- 主动科技cd剩余时间和状态
function domainTechVoApi:getTechCdTime(key)
    local activeTime = self:getTechActiveTime(key)
    if activeTime>0 then
        local techCfg = self:getTechCfg(key)
        if techCfg.duration and ((activeTime + techCfg.duration) > base.serverTime) then
            return (activeTime + techCfg.duration) - base.serverTime, 1, techCfg.duration
        else
            local cdTime = self:getPersonTechCdTime(key)
            return (activeTime + cdTime) - base.serverTime, 2, cdTime
        end
    end
    return 0, 0, 0
end

-- 个人科技树icon
function domainTechVoApi:getTreeTechIconBg(techKey,clickIcon)
    local techCfg = self:getTechCfg(techKey)
    local sp = LuaCCSprite:createWithSpriteFrameName("domainTech_btnStatu"..techCfg.useType..".png",clickIcon)

    local iconSp = self:getIconSp(techKey)
    iconSp:setPosition(getCenterPoint(sp))
    sp:addChild(iconSp)

    local tmp,unlockFlag = self:getPersonTechUpgradeNeed(techKey)
    if unlockFlag==false then
        sp:setColor(ccc3(120,120,120))
        iconSp:setColor(ccc3(120,120,120))
    end

    return sp
end

-- 获取个人科技强度
function domainTechVoApi:getPersonTechPower()
    local bRet = 0
    local techCfg = self:getConfig("personCoreList")
    for k,v in pairs(techCfg) do
        local lv = self:getTechLevel(k)
        if lv > 0 then
            local lvCfg = self:getTechLevelCfg(k,lv)
            bRet = bRet + v.initQdParam * lvCfg.param
        end
    end
    for k,v in pairs(self.equipUsedList) do
        if v~=0 then
            local cfg = self:getEquipCfg(v)
            bRet = bRet + cfg.qdParam
        end
    end
    return bRet
end

-- 获取个人科技完成度
function domainTechVoApi:getPersonTechPercent(needStr)
    local nowLv, totalLv = 0, 0
    local cfg = self:getConfig("personCoreList")
    for k,v in pairs(cfg) do
        nowLv = nowLv + self:getTechLevel(k)
        totalLv = totalLv + v.maxLv
    end
    local percent = math.floor((nowLv / totalLv) * 10000) / 10000
    if needStr==true then
        percent = (percent * 100).."%%"
    end
    return percent
end

-- 获取装备技能解锁需要的装备等级
function domainTechVoApi:getEquipSkillUnlockLv(equipKey)
    local cfg = self:getConfig("personCoreEquipList")[equipKey]
    if cfg then
        for k,v in pairs(cfg) do
            if v.unlockSkill[2] > 0 then
                return v.lv,v.unlockSkill[2]
            end
        end
    end
end

-- 获取装备技能最低属性的等级
function domainTechVoApi:getSkillShowLv(equipKey)
    local tmp,lv = self:getEquipSkillUnlockLv(equipKey)
    return lv
end

-- 获取装备能量点上限
function domainTechVoApi:getEquipPointMax()
    return 8
end

-- 战斗界面解析装备能量数据格式
function domainTechVoApi:battleSceneFormatEquipPoint(dtEquipData, area, tIdx)
    if dtEquipData then
        local equipPoint = dtEquipData[3 - area]
        if equipPoint and equipPoint[tIdx] then
            return equipPoint[tIdx]
        end
    end
end

-- 战斗界面初始化装备能量点
function domainTechVoApi:battleSceneInitEquipPoint(parent, pos, dtEquipPoint)
    if dtEquipPoint and dtEquipPoint>=0 then
        local posX = G_getIconSequencePosx(2,12,pos.x,self:getEquipPointMax())
        for k=1,self:getEquipPointMax() do
            local picFlag = 1
            if k <= dtEquipPoint then
                picFlag = 2
            end
            local sp = CCSprite:createWithSpriteFrameName("domainTech_equipPoint"..picFlag..".png")
            sp:setAnchorPoint(ccp(0.5, 1))
            sp:setPosition(posX[k], pos.y)
            sp:setTag(3370 + k)
            parent:addChild(sp, 8)
        end
    end
end

function domainTechVoApi:battleSceneSetEquipPoint(skillKey,value)
    if value==nil then
        return nil
    end
    if G_checkIsSameString(skillKey,"DA")==true then
        return (value + 2)
    elseif G_checkIsSameString(skillKey,"DB")==true then
        return (value + 1)
    else
        return 0
    end
end

function domainTechVoApi:battleSceneRefreshEquipPoint(parent, dtEquipPoint)
    for k=1,self:getEquipPointMax() do
        local sp = tolua.cast(parent:getChildByTag(3370 + k),"CCSprite")
        if sp then
            local picFlag = 1
            if k <= dtEquipPoint then
                picFlag = 2
            end
            local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("domainTech_equipPoint"..picFlag..".png")
            if frame then
                sp:setDisplayFrame(frame)
            end
        end
    end
end

function domainTechVoApi:getEquipPower(key,lv)
    local cfg = self:getEquipCfg(key,lv)
    return cfg.qdParam
end

-- 检查装备是否可升级
function domainTechVoApi:checkEquipCanUpgrade(equipKey)
    local cfg = self:getEquipCfg(equipKey,self:getEquipLv(equipKey)+1)
    if cfg then
        local items = FormatItem(cfg.needNums)
        local isOk = true
        for kk,vv in pairs(items) do
            if bagVoApi:getItemNumId(vv.id)<vv.num then
                isOk = false
                do break end
            end
        end
        do return isOk end
    end
    return false
end

-- 是否有可升级的科技
function domainTechVoApi:checkTechHasCanUpgrade(coreType)
    local list = self:getConfig("personCoreList")
    local flag = false
    for k,v in pairs(list) do
        local tmp1,tmp2,flag1 = self:getPersonTechUpgradeNeed(k)
        if coreType==nil then
            flag = flag1
        else
            if v.coreType==coreType then
                flag = flag1
            end
        end
        if flag==true then
            do break end
        end
    end
    return flag
end

-- 是否有可升级的装备
function domainTechVoApi:checkEquipHasCanUpgrade()
    local list = self:getConfig("personCoreEquipList")
    local flag = false
    for k,v in pairs(list) do
        flag = self:checkEquipCanUpgrade(k)
        if flag==true then
            do break end
        end
    end
    return flag
end

-- 是否有可升级的科技和装备
function domainTechVoApi:checkHasCanUpgrade()
    local flag = self:checkTechHasCanUpgrade()
    if flag==true then
        return flag
    end
    flag = self:checkEquipHasCanUpgrade()
    if flag==true then
        return flag
    end
    return false
end

-- 获取海域科技的list
function domainTechVoApi:getDomainTechList()
    local list = self:getConfig("allianceTechList")
    local listLen = SizeOfTable(list)
    local bRet = {}
    for k = 1, listLen do
        local v = list["t" .. k]
        if v.tid == "t1" then
            if self:checkExchangeUnlock() == true then
                table.insert(bRet,v)
            end
        else
            table.insert(bRet,v)
        end
    end
    if SizeOfTable(bRet) ~= listLen then
        table.insert(bRet,list["t1"])
    end
    return bRet
end

-- 获取海域科技加速道具
function domainTechVoApi:getSpeedUpProp()
    return FormatItem(self:getConfig("speedprop"))[1]
end

-- 获取海域科技加速道具
function domainTechVoApi:getSpeedUpPropLeftNum()
    local prop = self:getSpeedUpProp()
    return bagVoApi:getItemNumId(prop.id)
end

-- 获取可加速的最大次数
function domainTechVoApi:getSpeedUpMaxTimes(time)
    -- 升级剩余时间的最大加速次数
    local timeMax = math.ceil(time / self:getConfig("speedUpTime"))
    -- 加速卡数量的最大次数
    local propNum = self:getSpeedUpPropLeftNum()
    if propNum > 0 then
        -- 有道具，则取二者之中小的
        return math.min(propNum,timeMax)
    else
        -- 没道具，可加速次数就为剩余时间除以单位加速时间
        return timeMax
    end
end

-- 扣除海域基地资源数量
function domainTechVoApi:costAllianceDomainRes(items)
    for k,v in pairs(items) do
        if v.key=="r6" then
            allianceDomainVoApi:addUranium(-1 * v.num)
        elseif v.key=="r7" then
            allianceDomainVoApi:addNaturalGas(-1 * v.num)
        elseif v.key=="r8" then
            allianceDomainVoApi:addNewResR8(-1 * v.num)
        end
    end
end

-- 获取军团集结提升带兵数
-- type: 1=集结队伍单个位置部队数量 2=队长增加带兵量 3=队员增加带兵量 4=队伍数量上限
function domainTechVoApi:getGatherAddTroopNum(type)
    if type == 1 then
        return self:getTechEffect("t17")
    elseif type == 2 then
        return self:getTechEffect("t18")
    elseif type == 3 then
        return self:getTechEffect("c31")
    elseif type == 4 then
        return self:getTechEffect("t19")
    end
    return 0
end

