require "luascript/script/config/gameconfig/roletitleCfg"

-- 称号
roleTitleVoApi=
{   
    initTime = 0, -- 是否初始化
    curTitleId = 0, -- 当前称号id
    titleList = {}, -- 称号列表
}

-- 清理数据
function roleTitleVoApi:clear()
    self.initTime = 0
    self.curTitleId = 0
    self.titleList = {}
end

function roleTitleVoApi:initData(sData)

    if sData and sData.data and sData.data.roletitle then

        local data = sData.data.roletitle

        self.initTime = base.serverTime

        if data.title then
            self.curTitleId = data.title
        end
        
        if data.titles then
            self.titleList = data.titles
        end
    end
end

-- 请求初始化数据
function roleTitleVoApi:requestInitData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:initData(sData)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:roleTitle_init(requestCallBack)
end

-- 装备称号 0为卸下
function roleTitleVoApi:requestSet(callBack,titleId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:initData(sData)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:roleTitle_set(requestCallBack,titleId)
end

-- 显示拥有的属性总览信息
function roleTitleVoApi:showAllBuff(layerNum)
    require "luascript/script/game/scene/gamedialog/playerDialog/roleTitleAttDisplaySD"
    local td = roleTitleAttDisplaySD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("player_roleTitle_allAtt"), width = 530, height = 550,}
    td:init(params)
end

function roleTitleVoApi:getCfg(key)
    local cfg = roletitleCfg
    if key then
        return cfg[key]
    else
        return cfg
    end
end

function roleTitleVoApi:checkOpen()
    return G_checkSwitchOpen("roleTitleSwitch")
end

function roleTitleVoApi:getCurTitleId()
    if self.curTitleId and self.curTitleId > 0 then
        return self.curTitleId
    end
end

function roleTitleVoApi:getTitleCfg(tid)
    if tid then
        local id = tonumber(tid)
        if id then
            return self:getCfg("main")[id]
        end
    end
end

function roleTitleVoApi:getTitleList()
    return self.titleList
end

-- 获取称号的状态 0=永久 1=有效期内 2=已过期
function roleTitleVoApi:getTitleStatus(tid)
    if tid then
        local list = self:getTitleList()
        local key = tostring(tid)
        if list and list[key] then
            if list[key] == 0 then
                return 0 
            elseif list[key] > 0 then
                if base.serverTime >= list[key] then
                    return 2
                else
                    return 1, list[key]-base.serverTime
                end
            end
        end
    end
    return -1
end

function roleTitleVoApi:checkIfCanSet(tid)
    if tid == self:getCurTitleId() then
        return false -- 已经装备
    end
    return true
end

function roleTitleVoApi:getAddAttList()
    local bRet = {}
    local list = self:getTitleList()
    for k, v in pairs(list) do
        local tid = tonumber(k)
        if self:getTitleStatus(tid) == 0 then
            local attTb = self:getOwnAttTb(tid)
            for att, value in pairs(attTb) do
                if bRet[att] == nil then
                    bRet[att] = 0
                end
                bRet[att] = bRet[att] + value
            end
        end
    end
    return bRet
end

function roleTitleVoApi:getRoleTitleNameStr(tid)
    local cfg = self:getTitleCfg(tid)
    return getlocal(cfg.name)
end

-- 当前没装备称号，显示哪个称号
function roleTitleVoApi:getDeafaulShowTid()
    local cfg = self:getCfg("main")
    for key, value in pairs(cfg) do
        if value.isShow == 1 then
            return value.id
        end
    end
    return 1
end

-- 添加当前称号的nb展示，有描边
function roleTitleVoApi:addTitleForPlayerInfo(parent,tid)
    local curTitleFlagSp = G_addSp(parent, ccp(G_getW(parent)/2, G_getH(parent)/2), "roleTitle_flag1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    local roleTitleNameLb = G_addWrapLb(curTitleFlagSp, ccp(G_getW(curTitleFlagSp)/2, 55), self:getRoleTitleNameStr(tid), G_getLS(26,22), 170, {anchorCcp=ccp(0.5,0.5),fColor=ccc3(255,244,168),lbType="center",lbTypeV="center", childNum=2})
    for i=1,4 do
        local x, y = G_getPx(roleTitleNameLb), G_getPy(roleTitleNameLb)
        if i == 1 then
            x = x - 1
            y = y - 1 
        elseif i == 2 then
            x = x + 1
            y = y - 1
        elseif i == 3 then
            x = x - 1
            y = y + 1
        else
            x = x + 1
            y = y + 1
        end
        G_addWrapLb(curTitleFlagSp, ccp(x, y), self:getRoleTitleNameStr(tid), G_getLS(26,22), 170, {anchorCcp=ccp(0.5,0.5),fColor=ccc3(76,58,29),lbType="center",lbTypeV="center",childNum=1})
    end    
end

-- 使用属性
function roleTitleVoApi:getUseAttTb(tid)
    local cfg = self:getTitleCfg(tid)
    local bRet = {}
    if cfg and cfg.attUp1 then
        for att, value in pairs(cfg.attUp1) do
            if bRet[att] == nil then
                bRet[att] = 0
            end
            bRet[att] = bRet[att] + value
        end
    end
    if cfg and cfg.spAttUp1 then
        for att, value in pairs(cfg.spAttUp1) do
            if bRet[att] == nil then
                bRet[att] = 0
            end
            bRet[att] = bRet[att] + value
        end
    end
    return bRet
end

-- 拥有属性
function roleTitleVoApi:getOwnAttTb(tid)
    local cfg = self:getTitleCfg(tid)
    local bRet = {}
    if cfg and cfg.attUp2 then
        for att, value in pairs(cfg.attUp2) do
            if bRet[att] == nil then
                bRet[att] = 0
            end
            bRet[att] = bRet[att] + value
        end
    end
    if cfg and cfg.spAttUp2 then
        for att, value in pairs(cfg.spAttUp2) do
            if bRet[att] == nil then
                bRet[att] = 0
            end
            bRet[att] = bRet[att] + value
        end
    end
    return bRet
end

function roleTitleVoApi:getRoleTitleList()
    local temp = {}
    local cfg = self:getCfg("main")
    for key, value in pairs(cfg) do
        if value.isShow == 1 then
            table.insert(temp,value)
        end
    end
    return temp
end

-- 获取称号系统属性加成
function roleTitleVoApi:getTotalAtt()
    local attUpAll = {} -- 普通属性 (血量、攻击等)
    local spAttUpAll = {} -- 特殊加成（行军速度、载重等）
    -- 拥有属性
    local list = self:getTitleList()
    if list then
        for k, v in pairs(list) do
            if v == 0 then
                local cfg = self:getTitleCfg(k)
                if cfg then
                    if cfg.attUp2 then
                        for kk, vv in pairs(cfg.attUp2) do
                            if attUpAll[kk] == nil then
                                attUpAll[kk] = vv
                            else
                                attUpAll[kk] = attUpAll[kk] + vv
                            end
                        end
                    end

                    if cfg.spAttUp2 then
                        for kk, vv in pairs(cfg.spAttUp2) do
                            if spAttUpAll[kk] == nil then
                                spAttUpAll[kk] = vv
                            else
                                spAttUpAll[kk] = spAttUpAll[kk] + vv
                            end
                        end
                    end
                end
            end
        end
    end
    
    -- 使用属性
    local useCfg = self:getTitleCfg(self:getCurTitleId())
    if useCfg then
        if useCfg.attUp1 then
            for kk, vv in pairs(useCfg.attUp1) do
                if attUpAll[kk] == nil then
                    attUpAll[kk] = vv
                else
                    attUpAll[kk] = attUpAll[kk] + vv
                end
            end
        end

        if useCfg.spAttUp1 then
            for kk, vv in pairs(useCfg.spAttUp1) do
                if spAttUpAll[kk] == nil then
                    spAttUpAll[kk] = vv
                else
                    spAttUpAll[kk] = spAttUpAll[kk] + vv
                end
            end
        end
    end
    return attUpAll, spAttUpAll
end

-- 称号系统增加带兵量
function roleTitleVoApi:getBuffTroopSpeed()
    local bRet = 0
    local attUpAll, spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll.moveSpeed then
        bRet = bRet + spAttUpAll.moveSpeed
    end
    return bRet
end

-- 称号系统增加采集速度
function roleTitleVoApi:getBuffColletSpeed()
    local bRet = 0
    local attUpAll, spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll.colloctSpeed then
        bRet = bRet + spAttUpAll.colloctSpeed
    end
    return bRet
end

-- 称号系统增加载重量
function roleTitleVoApi:getBuffCapacityBonus()
    local bRet = 0
    local attUpAll, spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll.capacityBonus then
        bRet = bRet + spAttUpAll.capacityBonus
    end
    return bRet
end

-- 称号系统增加建筑速度
function roleTitleVoApi:getBuffBuildSpeed()
    local bRet = 0
    local attUpAll, spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll.buildSpeed then
        bRet = bRet + spAttUpAll.buildSpeed
    end
    return bRet
end

-- 称号系统增加科研速度
function roleTitleVoApi:getBuffTechSpeed()
    local bRet = 0
    local attUpAll, spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll.studySpeed then
        bRet = bRet + spAttUpAll.studySpeed
    end
    return bRet
end

-- 称号系统增加内矿生产速度
function roleTitleVoApi:getBuffMadeSpeed()
    local bRet = 0
    local attUpAll, spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll.madeSpeed then
        bRet = bRet + spAttUpAll.madeSpeed
    end
    return bRet
end