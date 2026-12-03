require "luascript/script/config/gameconfig/boatSkinCfg"

boatSkinVoApi=
{   
    usedInfo = nil, -- 当前使用的皮肤
    skinSystemList = {}, -- 四个涂装系统的等级
    skinList = nil, -- 拥有的涂装列表
    propList = nil, -- 涂装模块道具列表
    hideSkinList = {}, -- 是否隐藏涂装 1=隐藏 else显示
    lastSyncDataTime = nil, -- 最近一次同步皮肤数据的时间戳
}

-- 清理数据
function boatSkinVoApi:clear()
    self.usedInfo = nil
    self.skinSystemList = {}
    self.skinList = nil
    self.propList = nil
    self.hideSkinList = {}
    self.lastSyncDataTime = nil
end

function boatSkinVoApi:initData(data)
    if data then
        if data.usedinfo then
            self.usedInfo = data.usedinfo
        end
        if data.sysskin then
            self.skinSystemList = data.sysskin
        end
        if data.slist then
            self.skinList = data.slist
        end
        if data.prop then
            self.propList = data.prop
        end
        if data.hide then
            self.hideSkinList = data.hide
        end

        self.lastSyncDataTime = base.serverTime
    end
end

function boatSkinVoApi:getBoatSkinRequest()
    local cmd="boatskin.boatskin.init"
    local params={}
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if portScene then
                portScene:initTanks(true)
            end
        end
    end
    local callback=onRequestEnd
    return cmd,params,callback
end

-- 请求初始化数据
function boatSkinVoApi:requestInitData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:boatSkinInit(requestCallBack)
end

-- 离开比赛
function boatSkinVoApi:requestLeaveRace(callBack)
    local status = self:getStatus()
    if status==3 then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:boatRaceLeave(requestCallBack,self:getRaceId())
    end
end

function boatSkinVoApi:showCenterDialog(layerNum)
    if playerVoApi:getPlayerLevel()<self:getOpenLevel() then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{self:getOpenLevel()}),30)
        do return end
    end
    require "luascript/script/game/scene/gamedialog/boatRace/boatRaceCenterDialog"
    local td=boatRaceCenterDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("boatRace_centerTitle"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function boatSkinVoApi:showMainDialog(layerNum)
    if self:isOpen()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{boatSkinCfg.main.unlocklevel}),28)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/boatRace/boatSkinDialog"
        local td=boatSkinDialog:new()
        local tabStr = {getlocal("boatSkin_tab1"),getlocal("boatSkin_tab2")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("boatSkin_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    boatSkinVoApi:requestInitData(showDialog)
end

-- 激活涂装
function boatSkinVoApi:showActiveSmallDialog(layerNum,parent,callBack,skinId)
    require "luascript/script/game/scene/gamedialog/boatRace/boatSkinActiveSD"
    local td = boatSkinActiveSD:new()
    local titleStr = getlocal("activation")
    local params = {
        layerNum = layerNum,
        titleStr = titleStr,
        width = 536,
        height = 457,
        closeCallBack = callBack,
        skinId = skinId
    }
    td:init(params)
end

-- 涂装图鉴
function boatSkinVoApi:showBookSmallDialog(layerNum,parent,callBack)
    require "luascript/script/game/scene/gamedialog/boatRace/boatSkinBookSD"
    local td = boatSkinBookSD:new()
    local titleStr = getlocal("boatSkin_bookTitle")
    local params = {
        layerNum = layerNum,
        titleStr = titleStr,
        width = 536,
        height = 505,
        closeCallBack = callBack
    }
    td:init(params)
end

-- 涂装道具详情（展示涂装的样式与属性）
function boatSkinVoApi:showPropDisplaySmallDialog(layerNum,item)
    require "luascript/script/game/scene/gamedialog/boatRace/boatSkinPropInfoSD"
    local td=boatSkinPropInfoSD:new(item)
    td:init(layerNum)
end

-- 涂装解锁
function boatSkinVoApi:showSkinUnlockSmallDialog(layerNum,parent,skinTb)
    -- skinTb = {"s1","s2","s3"} 
    require "luascript/script/game/scene/gamedialog/boatRace/boatSkinUnlockSD"
    local td = boatSkinUnlockSD:new()
    local params = {
        layerNum = layerNum,
        width = G_SW,
        height = G_SH,
        titleStr = "",
        parent = parent,
        skinTb = skinTb
    }
    td:init(params)
end

-- 涂装改造的最大等级上限
function boatSkinVoApi:getUpgradeMaxLevel()
    local maxLevel = 40
    if base.boatSkinMaxLvSwitch == 1 then
        maxLevel = boatSkinCfg.main.maxLevel
    end
    return maxLevel
end

function boatSkinVoApi:getOpenLevel()
    return boatSkinCfg.main.unlocklevel
end

function boatSkinVoApi:isOpen()
    if base.boatSkinSwitch==1 and playerVoApi:getPlayerLevel()>=boatSkinCfg.main.unlocklevel then
        return true
    else
        return false
    end
end

function boatSkinVoApi:getShipList()
    return boatSkinCfg.shipShow
end

function boatSkinVoApi:getTypeShowPic(typeId)
    local fleetKey = boatSkinCfg.typeList[typeId].pic
    local id = GetTankOrderByTankId(tonumber(RemoveFirstChar(fleetKey)))
    return "t"..id.."_3.png"
end

function boatSkinVoApi:getSkinName(skinId)
    local cfg = self:getSkinCfg(skinId)
    return getlocal("boatSkin_name_"..(cfg.name or 0))
end

-- 获取某船的所有皮肤
function boatSkinVoApi:getFleetAllSkin(fleetKey)
    return boatSkinCfg.relation[fleetKey] or {}
end

-- 判断某船是否有皮肤存在，没有不加载plist(如果加载会导致崩溃)
function boatSkinVoApi:checkFleetHasSkin(fleetKey)
    if fleetKey == nil then
        return false
    end
    local skinList = self:getFleetAllSkin(fleetKey)
    if skinList == nil or SizeOfTable(skinList) <= 0 then
        return false
    else
        return true
    end
end

-- 获取某船当前使用中的皮肤
function boatSkinVoApi:getInUseSkinOfFleet(fleetKey)
    if self.usedInfo then
        local skinId = self.usedInfo[fleetKey]
        if skinId then
            local status = self:getSkinStatus(skinId)
            if status==2 or status==4 then
                return skinId
            end
        end
    end
end

-- 获取涂装配置
function boatSkinVoApi:getSkinCfg(skinId)
    return boatSkinCfg.archive[skinId]
end

function boatSkinVoApi:formatAtt(cfg)
    local retTb = {}
    for k,v in pairs(cfg.attType) do
        local buffKey = G_getBuffKeyById(v)
        if buffKey then
            retTb[buffKey] = cfg.att[k]
        end
    end
    return retTb
end

-- 获得涂装属性加成
function boatSkinVoApi:getSkinAddAtt(skinId,noSort)
    local attUp = {}
    if skinId then
        local skinCfg = self:getSkinCfg(skinId)
        local attId = skinCfg.attUp
        if attId then
            local cfg = boatSkinCfg.attUp[attId]
            attUp = self:formatAtt(cfg)

            --战舰涂装使用属性提升x%：公式=基础属性*（1+加成1+加成2……）
            local buffNum=G_addBuff("b52")
            if buffNum then
                for k,v in pairs(attUp) do
                    attUp[k]=v*(1+buffNum)
                end
            end

            if noSort~=true then
                attUp = superEquipVoApi:getEquipAttUpForShow(attUp)
            end
        end
    end
    return attUp
end

function boatSkinVoApi:getSkinSysLv(sysId)
    return self.skinSystemList[sysId] or 1
end

-- 获取涂装系统的基础加成
function boatSkinVoApi:getSkinSysAtt(sysId,level,noSort)
    local lv = level or self:getSkinSysLv(sysId)
    local sysCfg = self:getSysLevelCfg(sysId,lv)
    local attTb = self:formatAtt(sysCfg)
    if noSort~=true then
        attTb = superEquipVoApi:getEquipAttUpForShow(attTb)
    end
    return attTb
end

-- 获取下一次解锁提示
function boatSkinVoApi:getNextUnlockPrompt(sysId)
    local lv = self:getSkinSysLv(sysId)
    local sysCfgTb = boatSkinCfg.level[sysId]
    local len = #sysCfgTb
    local needLv = 0
    local skinStr = ""
    for k=lv+1,len do
        local cfg = sysCfgTb[k]
        if cfg then
            needLv = needLv + 1
            if cfg.showUnlock then
                local skinNum = #cfg.showUnlock
                for kk,vv in pairs(cfg.showUnlock) do
                    skinStr = skinStr..self:getSkinName(vv)
                    if kk~=skinNum then
                        skinStr = skinStr..","
                    end
                end
                do break end
            end
        end
    end
    if needLv>0 and skinStr~="" then
        return getlocal("boatSkin_sysNextUnlock",{needLv,skinStr})
    end
end

function boatSkinVoApi:getSysLevelCfg(sysId,lv)
    return boatSkinCfg.level[sysId][lv]
end

function boatSkinVoApi:addPropNumByKey(key,num)
    if self.propList then
        if self.propList[key] then
            self.propList[key] = self.propList[key] + num
        else
            self.propList[key] = num
        end
    end
end

function boatSkinVoApi:getPropNumByKey(key)
    return self.propList[key] or 0
end

-- 获取涂装剩余时间
function boatSkinVoApi:getSkinLeftTime(skinId)
    local leftTime = -1
    if self.skinList and self.skinList[skinId] then
        leftTime = self.skinList[skinId]
    end
    return leftTime
end

-- 获取涂装状态
-- 0=永久 大于当前时间戳=已激活还有剩余时间
function boatSkinVoApi:getSkinStatus(skinId)
    local time = self:getSkinLeftTime(skinId)
    if time==0 then
        return 2
    else
        local cfg = self:getSkinCfg(skinId)
        if cfg.condition==3 then -- 限时涂装
            if time==nil or time<base.serverTime then -- 已过期
                return 3
            else -- 已激活，还有剩余时间
                return 4,(time-base.serverTime)
            end
        else -- 永久涂装不为0则未解锁
            return 1
        end
    end
end

function boatSkinVoApi:getSkinStatuStr(skinId,showActive)
    local status,leftTime = self:getSkinStatus(skinId)
    local str
    if status==4 then
        str = GetTimeStr(leftTime)
        if showActive==true then
            str = getlocal("boatSkin_status4").." "..str
        end
    else
        str = getlocal("boatSkin_status"..status)
    end
    return str,status
end

function boatSkinVoApi:getSkinDurationTime(propKey)
    local cfg = propCfg[propKey]
    local time = 0
    if cfg and cfg.useGetBoatSkin and cfg.useGetBoatSkin.durationTime then
        time = cfg.useGetBoatSkin.durationTime
    end
    return time
end

function boatSkinVoApi:getSkinDayStr(propKey)
    local time = self:getSkinDurationTime(propKey)
    local str = ""
    if time==0 then
        str = getlocal("foreverTime")
    else
        str = getlocal("day_num",{math.floor(time/86400)}) 
    end
    return str
end

function boatSkinVoApi:getAchievementLv()
    local level = 0
    local nowScore = 0
    local nextScore = 0
    if self.skinList then
        for k,v in pairs(self.skinList) do
            if v==0 then
                local cfg = self:getSkinCfg(k)
                nowScore = nowScore + (cfg.score or 0)
            end
        end
    end
    for k,v in pairs(boatSkinCfg.scoreReward) do
        if nowScore>=v.scoreNeed then -- 达到需求，记录等级，继续
            level = v.level
            nextScore = v.scoreNeed
        else -- 未达到需求，记录需求，停止循环
            nextScore = v.scoreNeed
            do break end
        end
    end
    return level,nowScore,nextScore
end

function boatSkinVoApi:getAchievementAtt(lv,noSort)
    local attUp = {}
    local level = 0
    if lv==nil then
        level = self:getAchievementLv()
    else
        level = lv
    end
    local cfg = boatSkinCfg.scoreReward[level+1]
    if cfg then
        local tmp = boatSkinCfg.attUp[cfg.attUp]
        if tmp then
            attUp = self:formatAtt(tmp)

            --战舰涂装图鉴属性提升x%（增加类）公式=图鉴属性值*（1+加成1+加成2……）
            local buffNum=G_addBuff("b45")
            if buffNum then
                for k,v in pairs(attUp) do
                    attUp[k]=v*(1+buffNum)
                end
            end

            if noSort~=true then
                attUp = superEquipVoApi:getEquipAttUpForShow(attUp)
            end
        end
    end
    return attUp
end

function boatSkinVoApi:getAchieveMaxLv()
    return #boatSkinCfg.scoreReward
end

-- 判断皮肤是否可以激活（系统的永久皮肤不需要激活）
function boatSkinVoApi:checkNeedActive(skinId)
    local skinCfg = self:getSkinCfg(skinId)
    if skinCfg and skinCfg.condition==3 then
        return true
    else
        return false
    end
end

-- 判断皮肤是否可以使用
function boatSkinVoApi:checkSkinCanUse(skinId)
    local skinLeftTime = self:getSkinLeftTime(skinId)
    if skinLeftTime==0 then
        return true -- 永久皮肤可以使用
    elseif skinLeftTime>0 then
        if skinLeftTime>base.serverTime then
            return true -- 限时皮肤，还有剩余时间
        end
    end
    return false
end

function boatSkinVoApi:checkHideSkin(fleetKey)
    return self.hideSkinList[fleetKey]
end

-- 战舰icon显示皮肤标识
function boatSkinVoApi:showSkinFlagInFleetIcon(fleetId,parentIcon,skinId,noCheckHide)
    if self:isOpen()==true then
        local skin
        if skinId then
            skin = skinId
        elseif noCheckHide~=true then
            local fleetKey = fleetId
            if type(fleetId)~="string" then
                fleetKey = "a"..fleetId
            end
            skin = self:getInUseSkinOfFleet(fleetKey)
        end
        if skin then
            local flagSp = CCSprite:createWithSpriteFrameName("boatSkin_miniSymbol.png")
            flagSp:setAnchorPoint(ccp(1,1))
            flagSp:setPosition(parentIcon:getContentSize().width-7,parentIcon:getContentSize().height-7)
            parentIcon:addChild(flagSp)
            return flagSp
        end
    end
end

--给涂装添加特效
function boatSkinVoApi:addSkinEffect(fleetId,skinType,baseSp,posX,posY,skinId)
    if self:isOpen() == true then
        local skin
        local effectFleetKey
        if skinId then
            skin = skinId
            local skinCfg = self:getSkinCfg(skinId)
            if skinCfg and skinCfg.shipId then
                effectFleetKey = skinCfg.shipId
            end
        elseif fleetId then
            local fleetKey = fleetId
            if type(fleetId)~="string" then
                fleetKey = "a"..fleetId
            end
            effectFleetKey = fleetKey
            local hideFlag = self:checkHideSkin(fleetKey)
            if hideFlag == nil or hideFlag~=1 then
                skin = self:getInUseSkinOfFleet(fleetKey)
            end
        end
        local effectShipType
        if effectFleetKey then
            local fleetIdNum = tonumber(RemoveFirstChar(effectFleetKey))
            local fleetCfg = tankCfg[fleetIdNum]
            if fleetCfg and fleetCfg.type then
                effectShipType = tonumber(fleetCfg.type)
            end
        end
        if skin then
            if skin == "s150" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_"..skin..".plist"
                local png = "public/boatRace/boatSkin/battle/boatSkinEffect_"..skin..".png"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                if skinType == 1 then--战斗中我方船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5+12
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5+25
                    end
                    G_addOneEff(baseSp, ccp(posX, posY), 15, "boatSkin_s150_wo_",{delay=0.08,isblend=false})
                elseif skinType == 2 then--战斗中敌方船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5-3
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5+12
                    end
                    G_addOneEff(baseSp, ccp(posX, posY), 15, "boatSkin_s150_di_",{delay=0.08,isblend=false})
                else--主ui展示船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5-27
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5+20
                    end
                    G_addOneEff(baseSp, ccp(posX, posY), 15, "boatSkin_s150_pu_",{delay=0.08,isblend=false})
                end
                return { plist=plist,png=png}
            elseif skin == "s193" or skin == "s226" then
                -- local plist = "boatImage/pressedPkg/worldCupLiHua.plist"
                -- local png = "boatImage/pressedPkg/worldCupLiHua.pvr.ccz"
                -- spriteController:addPlist(plist)
                -- spriteController:addTexture(png)
                local posCfg,scaleCfg,timeCfg,lihuaCfg
                if skinType == 1 then--战斗中我方船只
                    posCfg = {ccp(47,-7),ccp(-64,-53),ccp(-1,-53),ccp(24,-20),ccp(-49,-30),ccp(-11,-29),ccp(47,-7),ccp(-64,-53),ccp(-1,-53),ccp(24,-20),ccp(-49,-30),ccp(11,-29)}
                    scaleCfg = {0.4,0.4,0.45,0.35,0.4,0.35,0.4,0.4,0.4,0.45,0.35,0.4}
                    timeCfg = {0,11,18,25,33,44,150,160,167,174,182,193}
                    lihuaCfg = {"hong","huang","hong","huang","hong","huang","huang","hong","huang","hong","huang","hong"}
                elseif skinType == 2 then--战斗中敌方船只
                    posCfg = {ccp(81,-23),ccp(-30,-69),ccp(33,-69),ccp(58,-36),ccp(-15,-46),ccp(23,-45),ccp(81,-23),ccp(-30,-69),ccp(33,-69),ccp(58,-36),ccp(-15,-46),ccp(23,-45)}
                    scaleCfg = {0.4,0.4,0.45,0.35,0.4,0.35,0.4,0.4,0.4,0.45,0.35,0.4}
                    timeCfg = {50,61,68,75,83,93,200,210,217,224,232,242}
                    lihuaCfg = {"hong","huang","hong","huang","hong","huang","huang","hong","huang","hong","huang","hong"}
                else--主ui展示船只
                    posCfg = {ccp(96,-119),ccp(-91,-55),ccp(12,-60),ccp(48,-139),ccp(-36,-111),ccp(-126,-24),ccp(96,-119),ccp(-91,-55),ccp(12,-60),ccp(48,-139),ccp(-36,-111),ccp(-126,-24)}
                    scaleCfg = {0.75,0.75,0.8,0.7,0.75,0.7,0.75,0.75,0.75,0.8,0.7,0.75}
                    timeCfg = {0,11,18,25,33,43,150,160,167,174,182,193}
                    lihuaCfg = {"hong","huang","hong","huang","hong","huang","huang","hong","huang","hong","huang","hong"}
                end
                if posX == nil then
                    posX = baseSp:getContentSize().width*0.5
                end
                if posY == nil then
                    posY = baseSp:getContentSize().height*0.5
                end
                G_addEffectForBoatSkinS193(baseSp,posX,posY,posCfg,scaleCfg,timeCfg,lihuaCfg)
                -- return { plist=plist,png=png}
                return nil
            elseif skin == "s210" or skin == "s206" or skin == "s208" or skin == "s203" or skin == "s202" or skin == "s204" or skin == "s207" or skin == "s205" or skin == "s209" or skin == "s194" or skin == "s245" or skin == "s246" or skin == "s247" or skin == "s248" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s210.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s210.png"
                CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                if skinType == 1 or skinType == 2 then--战斗中我方船只 和 战斗中敌方船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5+20
                    end
                    G_addOneEff(baseSp, ccp(posX, posY), 15, "boatSkin_s210_att_",{delay=0.07,isblend=false})
                elseif skinType == 3 then--主ui展示船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5+20
                    end
                    G_addOneEffRotation(baseSp, ccp(posX, posY), 15, "boatSkin_s210_Ui_",{delay=0.05,isblend=false},nil,1.25)
                end
                return { plist=plist,png=png}
            elseif skin == "s227" or skin == "s228" or skin == "s229" or skin == "s230" or skin == "s231" or skin == "s232" or skin == "s233" or skin == "s234" or skin == "s235" or skin == "s236" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s227.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s227.png"
                CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                if skinType == 1 or skinType == 2 then--战斗中我方船只 和 战斗中敌方船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5+20
                    end
                    G_addOneEff(baseSp, ccp(posX, posY), 15, "boatSkin_s227_att_",{delay=0.07,scale = 2,isblend=false})
                elseif skinType == 3 then--主ui展示船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5+20
                    end
                    G_addOneEffRotation(baseSp, ccp(posX, posY), 15, "boatSkin_s227_att_",{delay=0.05,scale = 2,isblend=false},nil,1.25)
                end
                return { plist=plist,png=png}
            elseif skin == "s201" then
                if skinType == 1 then--战斗中我方船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5+20
                    end
                    local compArr=CCArray:create()
                    for kk=1,4 do
                        local nameStr="t77_1_"..kk.."_s201.png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        compArr:addObject(frame)
                    end
                    local animation=CCAnimation:createWithSpriteFrames(compArr)
                    animation:setDelayPerUnit(0.3)
                    local animate=CCAnimate:create(animation)
                    baseSp:runAction(CCRepeatForever:create(animate))
                elseif skinType == 2 then--战斗中敌方船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5+20
                    end
                    local compArr=CCArray:create()
                    for kk=1,4 do
                        local nameStr="t77_2_"..kk.."_s201.png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        compArr:addObject(frame)
                    end
                    local animation=CCAnimation:createWithSpriteFrames(compArr)
                    animation:setDelayPerUnit(0.3)
                    local animate=CCAnimate:create(animation)
                    baseSp:runAction(CCRepeatForever:create(animate))
                elseif skinType == 3 then--主ui展示船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5+20
                    end
                    local compArr=CCArray:create()
                    for kk=1,4 do
                        local nameStr="info_IconTank_20155_"..kk.."_s201.png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        compArr:addObject(frame)
                    end
                    local animation=CCAnimation:createWithSpriteFrames(compArr)
                    animation:setDelayPerUnit(0.3)
                    local animate=CCAnimate:create(animation)
                    baseSp:runAction(CCRepeatForever:create(animate))
                end
                return nil
            elseif skin == "s211" or skin == "s212" or skin == "s213" then
                CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_"..skin..".plist")
                spriteController:addTexture("public/boatRace/boatSkin/battle/boatSkinEffect_"..skin..".pvr.ccz")
                CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

                local actionSp = CCSprite:createWithSpriteFrameName("boatSkin_"..skin.."_"..skinType.."1.png")
                actionSp:setPosition(getCenterPoint(baseSp))
                actionSp:setScale(2)
                baseSp:addChild(actionSp)
                G_setBlendFunc(actionSp,GL_SRC_ALPHA,GL_ONE)
                
                local compArr=CCArray:create()
                for kk=1,8 do
                    local nameStr="boatSkin_"..skin.."_"..skinType..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    compArr:addObject(frame)
                end
                local animation=CCAnimation:createWithSpriteFrames(compArr)
                animation:setDelayPerUnit(0.2)
                local animate=CCAnimate:create(animation)
                actionSp:runAction(CCRepeatForever:create(animate))
            elseif skin == "s237" or skin == "s238" or skin == "s239" or skin == "s240" then
                CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s237.plist")
                spriteController:addTexture("public/boatRace/boatSkin/battle/boatSkinEffect_s237.pvr.ccz")
                CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

                if skinType == 1 then--战斗中我方船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5
                    end
                    local function funcaddFish()
                        local sp1 = G_addOneEff(baseSp, ccp(12, 208), 50, "boatSkin_s238_jy_",{startIdx= 20, scale = 0.5, delay=0.03,isOne = true, isblend=false})
                        local sp2 = G_addOneEff(baseSp, ccp(8, 215), 50, "boatSkin_s238_ly_",{startIdx= 10, scale = 0.4,delay=0.03,isOne = true,isblend=false})
                        local sp3 = G_addOneEff(baseSp, ccp(2, 210), 50, "boatSkin_s238_jy_",{startIdx= 1, scale = 0.45, delay=0.03,isOne = true,isblend=false})
                        sp1:setOpacity(191)
                        sp1:runAction(CCMoveTo:create(1.5, ccp(78, 165)))
                        sp1:runAction(CCScaleTo:create(1.5, 0.8, 0.8))
                        sp2:runAction(CCMoveTo:create(1.5, ccp(75, 180)))
                        sp2:runAction(CCScaleTo:create(1.5, 0.5, 0.9))
                        sp3:runAction(CCMoveTo:create(1.5, ccp(68, 170)))
                        sp3:runAction(CCScaleTo:create(1.5, 0.45, 0.85))
                    end
                    local function addDoor()
                        local sp4 = G_addOneEff(baseSp, ccp(130, 70), 16, "boatSkin_s239_lm_",{startIdx= 1, scale = 1, delay=0.1,isOne = true,isblend=false})
                    end

                    local function addFish()
                        local sp5 = G_addOneEff(baseSp, ccp(78, 165), 10, "boatSkin_s238_tlm_",{startIdx= 1, scale = 1, delay=0.03,isOne = true,isblend=false})
                        local sp6 = G_addOneEff(baseSp, ccp(75, 178), 10, "boatSkin_s238_tlm_",{startIdx= 1, scale = 1, delay=0.03,isOne = true,isblend=false})
                        local sp7 = G_addOneEff(baseSp, ccp(68, 170), 10, "boatSkin_s238_tlm_",{startIdx= 1, scale = 1, delay=0.03,isOne = true,isblend=false})
                    end

                    local function addRemoveDoor()
                        local sp4 = G_addOneEff(baseSp, ccp(150, 100), 5, "boatSkin_s238_lmxs_",{startIdx= 1, scale = 1, delay=0.1,isOne = true,isblend=false})
                    end

                    local delaytime = CCDelayTime:create(1.5)
                    local delaytime1 = CCDelayTime:create(0.2)
                    local delaytime2 = CCDelayTime:create(1.3)
                    local delaytime3 = CCDelayTime:create(1.5)
                    local func = CCCallFuncN:create(funcaddFish)
                    local func1 = CCCallFuncN:create(addDoor)
                    local func2 = CCCallFuncN:create(addFish)
                    local func3 = CCCallFuncN:create(addRemoveDoor)
                    local acArr1 = CCArray:create()
                    acArr1:addObject(func)
                    acArr1:addObject(delaytime)
                    acArr1:addObject(func1)
                    acArr1:addObject(delaytime1)
                    acArr1:addObject(func2)
                    acArr1:addObject(delaytime2)
                    acArr1:addObject(func3)
                    acArr1:addObject(delaytime3)
                    baseSp:runAction(CCRepeatForever:create(CCSequence:create(acArr1)))
                elseif skinType == 2 then--战斗中敌方船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5
                    end
                    local function funcaddFish()
                        local sp1 = G_addOneEff(baseSp, ccp(147, 126), 50, "boatSkin_s239_jy_",{startIdx= 20, scale = 0.5, delay=0.03,isOne = true, isblend=false})
                        local sp2 = G_addOneEff(baseSp, ccp(167, 127), 50, "boatSkin_s239_ly_",{startIdx= 10, scale = 0.4,delay=0.03,isOne = true,isblend=false})
                        local sp3 = G_addOneEff(baseSp, ccp(151, 114), 50, "boatSkin_s239_jy_",{startIdx= 1, scale = 0.45, delay=0.03,isOne = true,isblend=false})
                        sp1:setOpacity(191)
                        sp1:runAction(CCMoveTo:create(1.5, ccp(69, 177)))
                        sp1:runAction(CCScaleTo:create(1.5, 0.8, 0.8))
                        sp2:runAction(CCMoveTo:create(1.5, ccp(79, 178)))
                        sp2:runAction(CCScaleTo:create(1.5, 0.5, 0.9))
                        sp3:runAction(CCMoveTo:create(1.5, ccp(68, 166)))
                        sp3:runAction(CCScaleTo:create(1.5, 0.45, 0.85))
                    end
                    local function addDoor()
                        local sp4 = G_addOneEff(baseSp, ccp(70, 121), 16, "boatSkin_s238_lm_",{startIdx= 1, scale = 1, delay=0.1,isOne = true,isblend=false})
                    end

                    local function addFish()
                        local sp5 = G_addOneEff(baseSp, ccp(69, 177), 10, "boatSkin_s239_tlm_",{startIdx= 1, scale = 1, delay=0.03,isOne = true,isblend=false})
                        local sp6 = G_addOneEff(baseSp, ccp(79, 178), 10, "boatSkin_s239_tlm_",{startIdx= 1, scale = 1, delay=0.03,isOne = true,isblend=false})
                        local sp7 = G_addOneEff(baseSp, ccp(68, 166), 10, "boatSkin_s239_tlm_",{startIdx= 1, scale = 1, delay=0.03,isOne = true,isblend=false})
                    end

                    local function addRemoveDoor()
                        local sp4 = G_addOneEff(baseSp, ccp(80, 141), 5, "boatSkin_s239_lmxs_",{startIdx= 1, scale = 1, delay=0.1,isOne = true,isblend=false})
                    end

                    local delaytime = CCDelayTime:create(1.5)
                    local delaytime1 = CCDelayTime:create(0.2)
                    local delaytime2 = CCDelayTime:create(1.3)
                    local delaytime3 = CCDelayTime:create(1.5)
                    local func = CCCallFuncN:create(funcaddFish)
                    local func1 = CCCallFuncN:create(addDoor)
                    local func2 = CCCallFuncN:create(addFish)
                    local func3 = CCCallFuncN:create(addRemoveDoor)
                    local acArr1 = CCArray:create()
                    acArr1:addObject(func)
                    acArr1:addObject(delaytime)
                    acArr1:addObject(func1)
                    acArr1:addObject(delaytime1)
                    acArr1:addObject(func2)
                    acArr1:addObject(delaytime2)
                    acArr1:addObject(func3)
                    acArr1:addObject(delaytime3)
                    baseSp:runAction(CCRepeatForever:create(CCSequence:create(acArr1)))
                else--主ui展示船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5
                    end
                    local function funcaddFish()
                        local sp1 = G_addOneEff(baseSp, ccp(453, 140), 50, "boatSkin_s237_jy_",{startIdx= 20, scale = 0.5, delay=0.03,isOne = true, isblend=false})
                        local sp2 = G_addOneEff(baseSp, ccp(448, 140), 50, "boatSkin_s237_ly_",{startIdx= 10, scale = 0.4,delay=0.03,isOne = true,isblend=false})
                        local sp3 = G_addOneEff(baseSp, ccp(460, 137), 50, "boatSkin_s237_jy_",{startIdx= 1, scale = 0.45, delay=0.03,isOne = true,isblend=false})
                        sp1:setOpacity(191)
                        sp1:runAction(CCMoveTo:create(1.5, ccp(371, 100)))
                        sp1:runAction(CCScaleTo:create(1.5, 0.8, 0.8))
                        sp2:runAction(CCMoveTo:create(1.5, ccp(360, 87)))
                        sp2:runAction(CCScaleTo:create(1.5, 0.5, 0.9))
                        sp3:runAction(CCMoveTo:create(1.5, ccp(387, 90)))
                        sp3:runAction(CCScaleTo:create(1.5, 0.45, 0.85))
                    end
                    local function addDoor()
                        local sp4 = G_addOneEff(baseSp, ccp(268, 198), 16, "boatSkin_s237_lm_",{startIdx= 1, scale = 1, delay=0.1,isOne = true,isblend=false})
                    end

                    local function addFish()
                        local sp5 = G_addOneEff(baseSp, ccp(311, 170), 10, "boatSkin_s237_tlm_",{startIdx= 1, scale = 1, delay=0.03,isOne = true,isblend=false})
                        local sp6 = G_addOneEff(baseSp, ccp(300, 177), 10, "boatSkin_s237_tlm_",{startIdx= 1, scale = 1, delay=0.03,isOne = true,isblend=false})
                        local sp7 = G_addOneEff(baseSp, ccp(327, 170), 10, "boatSkin_s237_tlm_",{startIdx= 1, scale = 1, delay=0.03,isOne = true,isblend=false})
                    end

                    local function addRemoveDoor()
                        local sp4 = G_addOneEff(baseSp, ccp(288, 218), 5, "boatSkin_s237_lmxs_",{startIdx= 1, scale = 1, delay=0.1,isOne = true,isblend=false})
                    end

                    local delaytime = CCDelayTime:create(1.5)
                    local delaytime1 = CCDelayTime:create(0.2)
                    local delaytime2 = CCDelayTime:create(1.3)
                    local delaytime3 = CCDelayTime:create(1.5)
                    local func = CCCallFuncN:create(funcaddFish)
                    local func1 = CCCallFuncN:create(addDoor)
                    local func2 = CCCallFuncN:create(addFish)
                    local func3 = CCCallFuncN:create(addRemoveDoor)
                    local acArr1 = CCArray:create()
                    acArr1:addObject(func)
                    acArr1:addObject(delaytime)
                    acArr1:addObject(func1)
                    acArr1:addObject(delaytime1)
                    acArr1:addObject(func2)
                    acArr1:addObject(delaytime2)
                    acArr1:addObject(func3)
                    acArr1:addObject(delaytime3)
                    baseSp:runAction(CCRepeatForever:create(CCSequence:create(acArr1)))
                end
            elseif skin == "s223" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s223.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s223.png"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                if skinType == 1 then   --战斗中我方船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5
                    end
                    local sp = G_addOneEff(baseSp, ccp(posX, posY), 15, "boatSkin_s223_wo_",{delay=0.08,isblend=false})
                elseif skinType == 2 then  --战斗中敌方船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5
                    end
                    local sp = G_addOneEff(baseSp, ccp(posX, posY), 15, "boatSkin_s223_di_",{delay=0.08,isblend=false})
                else     --主ui展示船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5
                    end
                    local sp = G_addOneEff(baseSp, ccp(posX, posY), 15, "boatSkin_s223_pu_",{delay=0.08,isblend=false})
                end
                return { plist=plist,png=png}
            elseif skin == "s241" or skin == "s199" or skin == "s196" or skin == "s195" then
                if posX == nil then
                    posX = baseSp:getContentSize().width*0.5
                end
                if posY == nil then
                    posY = baseSp:getContentSize().height*0.5
                end
                spriteController:addPlist("boatImage/pressedPkg/buildingAnimForSkin3.plist")
                local sp = G_addOneEff(baseSp, ccp(posX  - 50 , posY + 30), 12, "world_island_6_119_img",{scale = 1.7 , isblend=false, delay=0.083})

            elseif skin == "s198" or skin == "s251" or skin == "s252" or skin == "s253" or skin == "s254" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s198.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s198.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)

                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5
                local posCfg = {ccp(sx - 100,  sy + 70), ccp(sx + 42, sy + 120), ccp(sx - 30, sy + 120)}

                if skinType == 1 then--战斗中我方船只
                    posCfg = {ccp(sx + 27,  sy + 25), ccp(sx - 43, sy + 60), ccp(sx + 6, sy + 50)}

                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5
                    end
                    if skin == "s198" then
                        local sp = G_addOneEff(baseSp, ccp(posX, posY), 15, "boatSkin_s198_wo_",{delay=0.1,isblend=false})
                        G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
                    end
                elseif skinType == 2 then--战斗中敌方船只
                    posCfg = {ccp(sx - 44,  sy + 60), ccp(sx + 28, sy + 60), ccp(sx - 10, sy + 60)}

                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5 + 6
                    end
                    if skin == "s198" then
                        local sp = G_addOneEff(baseSp, ccp(posX, posY), 15, "boatSkin_s198_di_",{delay=0.1,isblend=false})
                        G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
                    end
                else--主ui展示船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5 + 20
                    end
                    if skin == "s198" then
                        local sp = G_addOneEff(baseSp, ccp(posX, posY), 15, "boatSkin_s198_pu_",{delay=0.1,isblend=false})
                        sp:setScale(2)
                        G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
                    end
                end

                -- 烟花
                local timeCfg = {0, 0.3, 0.4}
                local lihuaCfg = {"red","purple","yellow"}
                local lihuaIndex = 1
                local scaleValue = 2
                if skinType == 1 or skinType == 2 then
                    scaleValue = 1
                end
                local function playLiHua()
                    local lihuaType = lihuaCfg[lihuaIndex]
                    local str = "boatSkin_s198_fire_battle_"..lihuaType.."_1.png"
                    local lihuaSp = CCSprite:createWithSpriteFrameName(str)
                    if lihuaSp then
                        lihuaSp:setAnchorPoint(ccp(0.5,0.5))
                        lihuaSp:setPosition(posCfg[lihuaIndex])
                        lihuaSp:setScale(scaleValue)
                        G_setBlendFunc(lihuaSp, GL_SRC_ALPHA, GL_ONE)
            
                        local animArr=CCArray:create()
                        local spNum = 10
                        if lihuaType == "red" then
                            spNum = 12
                        elseif lihuaType == "purple" then
                            spNum = 10
                        elseif lihuaType == "yellow" then
                            spNum = 12
                        end
                        for kk=1, spNum do
                            local spStr = "boatSkin_s198_fire_battle_"..lihuaType.."_"..kk..".png"
                            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(spStr)
                            if frame then
                                animArr:addObject(frame)
                            end
                        end
                        local animation=CCAnimation:createWithSpriteFrames(animArr)
                        animation:setDelayPerUnit(0.1)
                        local function removeFun( ... )
                            if lihuaSp and lihuaSp:getParent() then
                                lihuaSp:stopAllActions()
                                lihuaSp:removeFromParentAndCleanup(true)
                                lihuaSp = nil
                            end
                        end
                        lihuaSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCCallFuncN:create(removeFun)))
                        baseSp:addChild(lihuaSp)
            
                        if lihuaIndex == SizeOfTable(lihuaCfg) then
                            lihuaIndex = 1
                        else
                            lihuaIndex = lihuaIndex + 1
                        end
                    end
                end
                local lihuaArr = CCArray:create()
                for i=1,SizeOfTable(lihuaCfg) do
                    if i > 1 then
                        lihuaArr:addObject(CCDelayTime:create(timeCfg[i]))
                    end
                    lihuaArr:addObject(CCCallFuncN:create(playLiHua))
                end
                lihuaArr:addObject(CCDelayTime:create(2)) --每一波礼花间隔时间
                baseSp:runAction(CCRepeatForever:create(CCSequence:create(lihuaArr)))
                return { plist=plist,png=png}
            elseif skin == "s242" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s242.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s242.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)

                self:showSkinEff_s242(baseSp, skinType)

                return {plist=plist,png=png}
            elseif skin == "s243" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s243.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s243.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5
                local posCfg = {ccp(sx - 100,  sy + 70), ccp(sx + 42, sy + 120), ccp(sx - 30, sy + 120)}

                if skinType == 1 then--战斗中我方船只
                    posCfg = {ccp(sx + 27,  sy + 25), ccp(sx - 43, sy + 60), ccp(sx + 6, sy + 50)}

                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5
                    end
                    local sp = G_addOneEff(baseSp, ccp(posX, posY), 10, "tz2_0",{delay=0.1,isblend=false})
                    -- sp:setScale(2)
                    G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
                elseif skinType == 2 then--战斗中敌方船只
                    posCfg = {ccp(sx - 44,  sy + 60), ccp(sx + 28, sy + 60), ccp(sx - 10, sy + 60)}

                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5 + 6
                    end
                    local sp = G_addOneEff(baseSp, ccp(posX, posY), 10, "tz3_0",{delay=0.1,isblend=false})
                    -- sp:setScale(2)
                    G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
                else--主ui展示船只
                    if posX == nil then
                        posX = baseSp:getContentSize().width*0.5
                    end
                    if posY == nil then
                        posY = baseSp:getContentSize().height*0.5
                    end
                    local sp = G_addOneEff(baseSp, ccp(posX, posY), 10, "1_0",{delay=0.1,isblend=false})
                    sp:setScale(2)
                    G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
                end
                -- 烟花
                local timeCfg = {0, 0.3, 0.4}
                local lihuaCfg = {"red","purple","yellow"}
                local lihuaIndex = 1
                local scaleValue = 2
                if skinType == 1 or skinType == 2 then
                    scaleValue = 1
                end
                local function playLiHua()
                    local lihuaType = lihuaCfg[lihuaIndex]
                    local str = "yh"..lihuaIndex.."_0.png"
                    local lihuaSp = CCSprite:createWithSpriteFrameName(str)
                    if lihuaSp then
                        lihuaSp:setAnchorPoint(ccp(0.5,0.5))
                        lihuaSp:setPosition(posCfg[lihuaIndex])
                        lihuaSp:setScale(scaleValue)
                        G_setBlendFunc(lihuaSp, GL_SRC_ALPHA, GL_ONE)

                        local animArr=CCArray:create()
                        local spNum = 10
                        if lihuaType == "red" then
                            spNum = 11
                        elseif lihuaType == "purple" then
                            spNum = 13
                        elseif lihuaType == "yellow" then
                            spNum = 12
                        end
                        for kk=0, spNum do
                            local spStr = "yh"..lihuaIndex.."_"..kk..".png"
                            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(spStr)
                            if frame then
                                animArr:addObject(frame)
                            end
                        end
                        local animation=CCAnimation:createWithSpriteFrames(animArr)
                        animation:setDelayPerUnit(0.1)
                        local function removeFun( ... )
                            if lihuaSp and lihuaSp:getParent() then
                                lihuaSp:stopAllActions()
                                lihuaSp:removeFromParentAndCleanup(true)
                                lihuaSp = nil
                            end
                        end
                        lihuaSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCCallFuncN:create(removeFun)))
                        baseSp:addChild(lihuaSp)

                        if lihuaIndex == SizeOfTable(lihuaCfg) then
                            lihuaIndex = 1
                        else
                            lihuaIndex = lihuaIndex + 1
                        end
                    end
                end
                local lihuaArr = CCArray:create()
                for i=1,SizeOfTable(lihuaCfg) do
                    if i > 1 then
                        lihuaArr:addObject(CCDelayTime:create(timeCfg[i]))
                    end
                    lihuaArr:addObject(CCCallFuncN:create(playLiHua))
                end
                lihuaArr:addObject(CCDelayTime:create(2)) --每一波礼花间隔时间
                baseSp:runAction(CCRepeatForever:create(CCSequence:create(lihuaArr)))
                return {plist=plist,png=png}
            elseif skin == "s244" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s244.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s244.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5

                if skinType == 1 then--战斗中我方船只
                    local sp = G_addSp(baseSp,ccp(baseSp:getContentSize().width*0.9,baseSp:getContentSize().height*0.3),"eyeLight.png",{anchorCcp=ccp(0.5,0.5)})
                    -- G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
                    local arr = CCArray:create()
                    arr:addObject(CCFadeTo:create(0.75,255))
                    arr:addObject(CCFadeTo:create(0.75,0))
                    arr:addObject(CCFadeTo:create(0.75,255))
                    arr:addObject(CCFadeTo:create(0.75,0))
                    local arr2 = CCArray:create()
                    arr2:addObject(CCScaleTo:create(0.75,1.2))
                    arr2:addObject(CCScaleTo:create(0.75,0.8))
                    arr2:addObject(CCScaleTo:create(0.75,1.2))
                    arr2:addObject(CCScaleTo:create(0.75,0.8))
                    local seq1 = CCSequence:create(arr)
                    local seq2 = CCSequence:create(arr2)
                    local arr3 = CCArray:create()
                    arr3:addObject(seq1)
                    arr3:addObject(seq2)
                    local anim = CCSpawn:create(arr3)
                    local rep = CCRepeatForever:create(anim)
                    sp:runAction(rep)
                elseif skinType == 2 then--战斗中敌方船只
                else--主ui展示船只
                    local sp = G_addSp(baseSp,ccp(baseSp:getContentSize().width*0.1,baseSp:getContentSize().height*0.3),"eyeLight.png",{anchorCcp=ccp(0.5,0.5)})
                    sp:setScale(2)

                    local arr = CCArray:create()
                    arr:addObject(CCFadeTo:create(0.75,255))
                    arr:addObject(CCFadeTo:create(0.75,0))
                    arr:addObject(CCFadeTo:create(0.75,255))
                    arr:addObject(CCFadeTo:create(0.75,0))
                    local arr2 = CCArray:create()
                    arr2:addObject(CCScaleTo:create(0.75,1.2))
                    arr2:addObject(CCScaleTo:create(0.75,0.8))
                    arr2:addObject(CCScaleTo:create(0.75,1.2))
                    arr2:addObject(CCScaleTo:create(0.75,0.8))
                    local seq1 = CCSequence:create(arr)
                    local seq2 = CCSequence:create(arr2)
                    local arr3 = CCArray:create()
                    arr3:addObject(seq1)
                    arr3:addObject(seq2)
                    local anim = CCSpawn:create(arr3)
                    local rep = CCRepeatForever:create(anim)
                    sp:runAction(rep)
                    -- G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
                end
                --花瓣
                local posX = baseSp:getContentSize().width*0.5
                local posY = baseSp:getContentSize().width*0.5
                local hb = G_addOneEff(baseSp,ccp(posX,posY),15,"s244_hb",{anchorCcp=ccp(0.5,0.5),delay=0.1,childNum=3})
                G_setBlendFunc(hb, GL_SRC_ALPHA, GL_ONE)
                return {plist=plist,png=png}
            elseif skin == "s249" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s249.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s249.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5

                if skinType == 1 then--战斗中我方船只
                    local foamSp = G_addSp(baseSp,ccp(99.5,sy*2-7.5),"s244_foam_1.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
                    local anim1 = G_getImageSequenceAnimate("s244_foam_",1,14,0.1,true)
                    foamSp:runAction(anim1)
                    local bubbleSp = G_addSp(baseSp,ccp(101.5,sy*2-37),"s244_bubble_1.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
                    local anim2 = G_getImageSequenceAnimate("s244_bubble_",1,14,0.1,true)
                    bubbleSp:runAction(anim2)
                    local fogSp1 = G_addSp(baseSp,ccp(130.5,sy*2-12),"s244_fog_1.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
                    fogSp1:setScaleX(-0.6)
                    local fogSp2 = G_addSp(baseSp,ccp(67.5,sy*2+17),"s244_fog_1.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
                    local anim3 = G_getImageSequenceAnimate("s244_fog_",1,14,0.1,true)
                    local anim4 = G_getImageSequenceAnimate("s244_fog_",1,14,0.1,true)
                    fogSp1:runAction(anim3)
                    fogSp2:runAction(anim4)
                elseif skinType == 2 then--战斗中敌方船只
                    local foamSp = G_addSp(baseSp,ccp(121.5,sy*2-11),"s244_foam_1.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
                    local anim1 = G_getImageSequenceAnimate("s244_foam_",1,14,0.1,true)
                    foamSp:runAction(anim1)
                    local bubbleSp = G_addSp(baseSp,ccp(125.5,sy*2-40),"s244_bubble_1.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
                    local anim2 = G_getImageSequenceAnimate("s244_bubble_",1,14,0.1,true)
                    bubbleSp:runAction(anim2)
                    local fogSp1 = G_addSp(baseSp,ccp(156,sy*2-16),"s244_fog_1.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
                    fogSp1:setScaleX(-0.6)
                    local fogSp2 = G_addSp(baseSp,ccp(91,sy*2+13),"s244_fog_1.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
                    local anim3 = G_getImageSequenceAnimate("s244_fog_",1,14,0.1,true)
                    local anim4 = G_getImageSequenceAnimate("s244_fog_",1,14,0.1,true)
                    fogSp1:runAction(anim3)
                    fogSp2:runAction(anim4)
                else--主ui展示船只
                    local foamSp = G_addSp(baseSp,ccp(186.5,sy*2-11.5),"s244_foam_1.png",{anchorCcp=ccp(0.5,0.5)})
                    local anim1 = G_getImageSequenceAnimate("s244_foam_",1,14,0.1,true)
                    foamSp:runAction(anim1)
                    local bubbleSp = G_addSp(baseSp,ccp(191.5,sy*2-59.5),"s244_bubble_1.png",{anchorCcp=ccp(0.5,0.5)})
                    local anim2 = G_getImageSequenceAnimate("s244_bubble_",1,14,0.1,true)
                    bubbleSp:runAction(anim2)
                    local fogSp1 = G_addSp(baseSp,ccp(236.5,sy*2+25),"s244_fog_1.png",{anchorCcp=ccp(0.5,0.5),scale=0.9})
                    fogSp1:setScaleX(-0.6)
                    local fogSp2 = G_addSp(baseSp,ccp(137,sy*2-18.5),"s244_fog_1.png",{anchorCcp=ccp(0.5,0.5)})
                    local anim3 = G_getImageSequenceAnimate("s244_fog_",1,14,0.1,true)
                    local anim4 = G_getImageSequenceAnimate("s244_fog_",1,14,0.1,true)
                    fogSp1:runAction(anim3)
                    fogSp2:runAction(anim4)
                end
                --花瓣
                return {plist=plist,png=png}
            elseif skin == "s250" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s250.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s250.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5

                if skinType == 1 then--战斗中我方船只
                    G_addOneEff(baseSp,ccp(sx,sy),10,"boatskin_s250_eff2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
                elseif skinType == 2 then--战斗中敌方船只
                    G_addOneEff(baseSp,ccp(sx,sy),10,"boatskin_s250_eff3_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
                else--主ui展示船只
                    G_addOneEff(baseSp,ccp(sx,sy),10,"boatskin_s250_eff1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
                end
                return {plist=plist,png=png}
            elseif skin == "s255" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s255.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s255.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5

                if skinType == 1 then--战斗中我方船只
                    G_addOneEff(baseSp,ccp(100,138),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.6})
                    G_addOneEff(baseSp,ccp(57,120),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.55})
                elseif skinType == 2 then--战斗中敌方船只
                    G_addOneEff(baseSp,ccp(140,116),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.5})
                    G_addOneEff(baseSp,ccp(114,107),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.4})
                else--主ui展示船只
                    G_addOneEff(baseSp,ccp(148,217),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.9})
                    G_addOneEff(baseSp,ccp(101,159),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.9})
                end
            elseif skin == "s256" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s255.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s255.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5

                if skinType == 1 then--战斗中我方船只
                    G_addOneEff(baseSp,ccp(95,136),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.5})
                    G_addOneEff(baseSp,ccp(60,129),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.45})
                elseif skinType == 2 then--战斗中敌方船只
                    G_addOneEff(baseSp,ccp(147,121),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.6})
                    G_addOneEff(baseSp,ccp(110,104),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.5})
                else--主ui展示船只
                    G_addOneEff(baseSp,ccp(156,204),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.85})
                    G_addOneEff(baseSp,ccp(118,157),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.7})
                end
            elseif skin == "s257" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s255.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s255.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5

                if skinType == 1 then--战斗中我方船只
                    G_addOneEff(baseSp,ccp(107,124),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.55})
                    G_addOneEff(baseSp,ccp(77,111),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.45})
                elseif skinType == 2 then--战斗中敌方船只
                    G_addOneEff(baseSp,ccp(114,114),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.55})
                    G_addOneEff(baseSp,ccp(72,118),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.4})
                else--主ui展示船只
                    G_addOneEff(baseSp,ccp(236,226),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.7})
                    G_addOneEff(baseSp,ccp(145,172),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.8})
                end
            elseif skin == "s258" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s255.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s255.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5

                if skinType == 1 then--战斗中我方船只
                    G_addOneEff(baseSp,ccp(182,128),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.7})
                    G_addOneEff(baseSp,ccp(142,115),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.5})
                elseif skinType == 2 then--战斗中敌方船只
                    G_addOneEff(baseSp,ccp(95,125),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.7})
                    G_addOneEff(baseSp,ccp(42,93),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.6})
                else--主ui展示船只
                    G_addOneEff(baseSp,ccp(199,223),10,"boatskin_s255_hd1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.85})
                    G_addOneEff(baseSp,ccp(150,175),10,"boatskin_s255_hd2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.8})
                end
            elseif skin == "s259" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s259.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s259.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)

                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5
                local spH = G_getH(baseSp)

                -- 烟花
                local fireworkPos
                local fireworkScale
                local delayTb = {0, 0.5, 1}
                local continueT = 2 -- 持续时间
                -- 船身上的特效
                if skinType == 1 then--战斗中右上角船只
                    fireworkPos = {
                        ccp(92, spH+26),
                        ccp(171, spH-24),
                        ccp(43, spH+35)
                    }
                    fireworkScale = {0.8, 1, 0.5}
                    G_addOneEff(baseSp,ccp(sx,sy),9,"boatSkin_s259_att1_",{anchorCcp=ccp(0.5,0.5),isblend=false,scale=1,startIdx=0})
                elseif skinType == 2 then--战斗中左下角船只
                    fireworkPos = {
                        ccp(136, spH+12),
                        ccp(58, spH+20),
                        ccp(184, spH-35)
                    }
                    fireworkScale = {0.8, 0.9, 0.7}
                    G_addOneEff(baseSp,ccp(sx,sy),9,"boatSkin_s259_att2_",{anchorCcp=ccp(0.5,0.5),isblend=false,scale=1,startIdx=0})
                else--主ui展示船只
                    fireworkPos = {
                        ccp(229, spH-5),
                        ccp(343, spH+12),
                        ccp(126, spH-78)
                    }
                    fireworkScale = {1, 1, 1}
                    G_addOneEff(baseSp,ccp(sx,sy),9,"boatSkin_s259_show_",{anchorCcp=ccp(0.5,0.5),isblend=false,scale=1,startIdx=0})
                end

                for i = 1, 3, 1 do
                    local fireworkSp = CCSprite:createWithSpriteFrameName("boatSkin_s259_fire"..i.."_0.png")
                    fireworkSp:setAnchorPoint(ccp(0.5, 0.5))
                    fireworkSp:setPosition(fireworkPos[i])
                    baseSp:addChild(fireworkSp, 3)
                    fireworkSp:setVisible(false)
    
                    local fireworkArr = CCArray:create()
                    for kk = 0, 9 do
                        local nameStr = "boatSkin_s259_fire"..i.."_"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        fireworkArr:addObject(frame)
                    end
                    local animation = CCAnimation:createWithSpriteFrames(fireworkArr)
                    animation:setDelayPerUnit(0.1)
                    local animate = CCAnimate:create(animation)
    
                    local function showFireSp()
                        fireworkSp:setVisible(true)
                    end
    
                    local function hideFunc(...)
                        fireworkSp:setVisible(false)
                    end
            
                    local hideFireFun = CCCallFunc:create(hideFunc)
                    local arr = CCArray:create()
                    arr:addObject(CCDelayTime:create(delayTb[i]))
                    arr:addObject(CCCallFunc:create(showFireSp))
                    arr:addObject(animate)
                    arr:addObject(hideFireFun)
                    arr:addObject(CCDelayTime:create(continueT-1-delayTb[i]))
                    local seq = CCSequence:create(arr)
                    fireworkSp:runAction(CCRepeatForever:create(seq))
                end
            elseif skin == "s260" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s260.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s260.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)

                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5
                local spH = G_getH(baseSp)

                local function anifunc(node)
                    local m = 1 / 30
                    node:setScale(0.7)
                    node:setRotation(0)
                    node:setOpacity(0)

                    local scale1 = CCScaleTo:create(m * 30,1)
                    local fade1 = CCFadeTo:create(m * 30,255 * 0.75)
                    local carray1=CCArray:create()
                    carray1:addObject(scale1)
                    carray1:addObject(fade1)
                    local spawn1=CCSpawn:create(carray1)
                    
                    local scale2 = CCScaleTo:create(m * 30,0.7)
                    local rota2 = CCRotateTo:create(m * 60,45)
                    local fade2 = CCFadeTo:create(m * 30,0)
                    local carray2=CCArray:create()
                    carray2:addObject(scale2)
                    carray2:addObject(rota2)
                    carray2:addObject(fade2)
                    local spawn2=CCSpawn:create(carray2)
                    local seq=CCSequence:createWithTwoActions(spawn1,spawn2)
                    node:runAction(CCRepeatForever:create(seq))
                end
                
                -- 船身上的特效
                if skinType == 1 then--战斗中右上角船只
                    G_addOneEff(baseSp,ccp(82,spH - 44),9,"boatSkin_s260_lizi_",{blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5),scale=0.7,startIdx=0})
                    G_addOneEff(baseSp,ccp(163,spH - 80),9,"boatSkin_s260_lizi_",{rotation = 180,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5),scale=0.7,startIdx=0})
                elseif skinType == 2 then--战斗中左下角船只
                    local star = G_addSp(baseSp,ccp(208,spH - 100),"boatSkin_s260_star.png",{anchorCcp = ccp(0.5,0.5)})
                    anifunc(star)
                    G_addOneEff(baseSp,ccp(63,spH- 33),9,"boatSkin_s260_lizi_",{blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5),scale=0.7,startIdx=0})
                    G_addOneEff(baseSp,ccp(140,spH - 64),9,"boatSkin_s260_lizi_",{rotation = 180,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5),scale=0.7,startIdx=0})
                else--主ui展示船只
                    local star = G_addSp(baseSp,ccp(92,spH - 175),"boatSkin_s260_star.png",{anchorCcp = ccp(0.5,0.5)})
                    anifunc(star)
                    G_addOneEff(baseSp,ccp(204,spH - 112),9,"boatSkin_s260_lizi_",{blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5),scale=1,startIdx=0})
                    G_addOneEff(baseSp,ccp(336,spH- 50),9,"boatSkin_s260_lizi_",{blendInfo={GL_SRC_ALPHA,GL_ONE},rotation = 180,anchorCcp=ccp(0.5,0.5),scale=1,startIdx=0})
                end
            elseif skin == "s261" or skin == "s262" or skin == "s263" or skin == "s264" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s261.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s261.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)

                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5
                local spH = G_getH(baseSp)
                local delayTb = {0, 0.2, 0.4, 0.6, 0.8}


                local showCfg = {
                    s264={
                        {{ccp(105, spH-60), 0.9}, {ccp(120, spH-180), 0.7}, {ccp(75, spH-70), 0.9}, {ccp(55, spH-35), 0.65}, {ccp(150, spH-100), 1}}, -- 战斗右上
                        {{ccp(120, spH-65), 0.7}, {ccp(75, spH-55), 0.65}, {ccp(50, spH-50), 0.85}, {ccp(100, spH-55), 1.0}, {ccp(145, spH-85), 0.85}}, -- 战斗左下
                        {{ccp(320, spH-105), 1.0}, {ccp(360, spH-105), 0.8}, {ccp(220, spH-155), 1.0}, {ccp(275, spH-80), 0.9}, {ccp(245, spH-100), 0.75}} -- 展示
                    },
                    s263={
                        {{ccp(90, spH-60), 0.65}, {ccp(70, spH-45), 0.5}, {ccp(135, spH-75), 0.75}, {ccp(115, spH-55), 0.8}, {ccp(150, spH-85), 0.65}}, -- 战斗右上
                        {{ccp(75, spH-35), 0.65}, {ccp(150, spH-90), 1.0}, {ccp(55, spH-35), 0.5}, {ccp(100, spH-55), 0.75}, {ccp(120, spH-60), 0.6}}, -- 战斗左下
                        {{ccp(290, spH-80), 1.0}, {ccp(370, spH-50), 0.85}, {ccp(335, spH-100), 0.85}, {ccp(230, spH-135), 1}, {ccp(265, spH-125), 0.85}} -- 展示
                    },
                    s261={
                        {{ccp(95, spH-68), 0.8}, {ccp(155, spH-95), 1.0}, {ccp(115, spH-60), 0.9}, {ccp(65, spH-50), 0.7}, {ccp(130, spH-75), 0.8}}, -- 战斗右上
                        {{ccp(75, spH-55), 0.6}, {ccp(140, spH-80), 0.9}, {ccp(115, spH-65), 0.7}, {ccp(50, spH-35), 0.6}, {ccp(95, spH-65), 1.0}}, -- 战斗左下
                        {{ccp(285, spH-85), 0.9}, {ccp(240, spH-120), 0.85}, {ccp(330, spH-135), 0.9}, {ccp(220, spH-165), 1}, {ccp(260, spH-110), 0.7}} -- 展示
                    },
                    s262={
                        {{ccp(100, spH-75), 0.7}, {ccp(45, spH-40), 0.7}, {ccp(95, spH-65), 1.0}, {ccp(135, spH-85), 0.9}, {ccp(65, spH-55), 0.7}}, -- 战斗右上
                        {{ccp(90, spH-70), 0.75}, {ccp(65, spH-40), 0.6}, {ccp(165, spH-75), 0.9}, {ccp(130, spH-70), 0.75}, {ccp(115, spH-55), 0.9}}, -- 战斗左下
                        {{ccp(330, spH-90), 0.75}, {ccp(240, spH-130), 0.85}, {ccp(200, spH-120), 1}, {ccp(280, spH-120), 0.9}, {ccp(300, spH-95), 0.9}} -- 展示
                    },
                }

                local typeIndex
                if skinType == 1 or skinType== 2 then
                    typeIndex = skinType
                else
                    typeIndex = 3
                end
                local showInfo = showCfg[skin][typeIndex]
                local effLen = #showInfo
                for i = 1, effLen, 1 do
                    local boom = CCSprite:createWithSpriteFrameName("boatSkin_s261_boom_0.png")
                    boom:setAnchorPoint(ccp(0.5, 0))
                    boom:setPosition(showInfo[i][1])
                    boom:setScale(showInfo[i][2])
                    baseSp:addChild(boom, 3)
                    boom:setVisible(false)
    
                    local boomEffArr = CCArray:create()
                    for kk = 0, 19, 1 do
                        local nameStr = "boatSkin_s261_boom_"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        boomEffArr:addObject(frame)
                    end
                    local animation = CCAnimation:createWithSpriteFrames(boomEffArr)
                    animation:setDelayPerUnit(0.1)
                    local animate = CCAnimate:create(animation)
    
                    local function showBoomSp()
                        boom:setVisible(true)
                    end
    
                    local function hideFunc(...)
                        boom:setVisible(false)
                    end
            
                    local hideFireFun = CCCallFunc:create(hideFunc)
                    local arr = CCArray:create()
                    arr:addObject(CCDelayTime:create(delayTb[i]))
                    arr:addObject(CCCallFunc:create(showBoomSp))
                    arr:addObject(animate)
                    arr:addObject(hideFireFun)
                    arr:addObject(CCDelayTime:create(1-delayTb[i]))
                    local seq = CCSequence:create(arr)
                    boom:runAction(CCRepeatForever:create(seq))
                end

                return {plist=plist,png=png}
            elseif skin == "s265" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s265.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s265.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)

                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5
                local spH = G_getH(baseSp)

                local showCfg = {
                        {{ccp(135, spH-50), 0.5, "boatSkin_s265_light"}, {ccp(152, spH-56), 0.6}, {ccp(152, spH-52), 0.6, "boatSkin_s265_cloud"}}, -- 战斗右上 2
                        {{ccp(95, spH-62), 0.5, "boatSkin_s265_light"}, {ccp(78, spH-20), 0.6}, {ccp(80, spH-15), 0.6, "boatSkin_s265_cloud"}}, -- 战斗左下 3
                        {{ccp(220, spH-26), 1.0, "boatSkin_s265_light"}, {ccp(242, spH), 1.0}, {ccp(240, spH), 1.0, "boatSkin_s265_cloud"}} -- 展示 1
                }

                local typeIndex
                if skinType == 1 or skinType== 2 then
                    typeIndex = skinType
                else
                    typeIndex = 3
                end

                -- 孔明灯
                for i = 1, 3, 1 do -- 1 孔明灯 3 云
                    if i ~= 2 then
                        local effSp = CCSprite:createWithSpriteFrameName(showCfg[typeIndex][i][3].."0.png")
                        effSp:setAnchorPoint(ccp(0.5, 0.5))
                        effSp:setPosition(showCfg[typeIndex][i][1])
                        effSp:setScale(showCfg[typeIndex][i][2])
                        baseSp:addChild(effSp, 4-i)
        
                        G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
        
                        local effArr = CCArray:create()
                        for kk = 0, 9, 1 do
                            local nameStr = showCfg[typeIndex][i][3]..kk..".png"
                            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                            effArr:addObject(frame)
                        end
                        local animation = CCAnimation:createWithSpriteFrames(effArr)
                        animation:setDelayPerUnit(0.2)
                        local animate = CCAnimate:create(animation)

                        local function showEffSp()
                            effSp:setOpacity(255)
                        end
        
                        local function hideEffSp()
                            effSp:setOpacity(0)
                        end
                
                        local arr = CCArray:create()
                        arr:addObject(CCCallFunc:create(showEffSp))
                        -- arr:addObject(CCFadeIn:create(0.5))
                        arr:addObject(animate)
                        -- arr:addObject(CCCallFunc:create(hideEffSp))
                        arr:addObject(CCFadeOut:create(0.1))
                        -- arr:addObject(CCDelayTime:create(1))
                        local seq = CCSequence:create(arr)
                        effSp:runAction(CCRepeatForever:create(seq))

                        if (typeIndex == 1 or typeIndex == 2) and i == 1 then
                            effSp:setFlipX(true)
                        end
                    end
                end

                -- 月亮
                local moonScale1, moonScale2 = 0.97, 1
                if typeIndex == 1 or typeIndex == 2 then
                    moonScale1, moonScale2 = 0.58, 0.6
                end
                local moonSp = G_addSp(baseSp, showCfg[typeIndex][2][1], "boatSkin_s265_moon.png", {anchorCcp=ccp(0.5,0.5), childNum=-1})
                moonSp:setScale(moonScale1)
                moonSp:setOpacity(255*0.5)
                G_setBlendFunc(moonSp, GL_SRC_ALPHA, GL_ONE)

                local acArr1 = CCArray:create()
                acArr1:addObject(CCFadeTo:create(2, 255*0.95))
                acArr1:addObject(CCScaleTo:create(2, moonScale2))
                local spawn1 = CCSpawn:create(acArr1)

                local acArr2 = CCArray:create()
                acArr2:addObject(CCFadeTo:create(2, 255*0.5))
                acArr2:addObject(CCScaleTo:create(2, moonScale1))
                local spawn2 = CCSpawn:create(acArr2)

                moonSp:runAction(CCRepeatForever:create(G_getActionSequence({spawn1, spawn2})))

                -- moonSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeTo:create(1, 255*0.95), CCFadeTo:create(1, 255), CCFadeTo:create(1, 255*0.95), CCFadeTo:create(1, 255*0.5)})))

                return {plist=plist,png=png}
            elseif skin == "s266" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s266.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s266.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)

                local effectIdx = 0
                local sx, sy =  G_getW(baseSp), G_getH(baseSp)
                if skinType == 1 or skinType== 2 then
                    effectIdx = skinType
                end

                G_addOneEff(baseSp, ccp(sx / 2, sy / 2), 10, "glowboatSkin_s266_eff_"..effectIdx.. "_",{delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                return {plist=plist,png=png}
            elseif skin == "s267" or skin == "s268" or skin == "s269" then
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_"..skin..".plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_"..skin..".pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)

                local effectIdx = 1
                local sx, sy = 276, 91
                local height = G_getH(baseSp)
                if skinType == 1 or skinType== 2 then
                    effectIdx = 2
                    sx, sy = 104, 40
                end

                G_addOneEff(baseSp, ccp(sx, height-sy), 10, "boatSkin_"..skin.."_light"..effectIdx.."_",{delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                return {plist=plist,png=png}
            elseif skin == "s270" or skin == "s271" or skin == "s272" or skin == "s273" then
                --skinType 1 战斗中我方 2战斗中敌方 3主UI里
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s270.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s270.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)

                local mW, mH = G_getW(baseSp),G_getH(baseSp)
                local effcfg = {
                    {
                        s2024 = {pos = ccp(120,30), scale = 0.6},
                        yh1 = {pos1 = ccp(45,30),pos2 = ccp(85,80)},
                        yh2 = {pos1 = ccp(115,30),pos2 = ccp(165,90)},
                        yh3 = {pos1 = ccp(85,80),pos2 = ccp(115,30)},
                        yh4 = {pos1 = ccp(165,90),pos2 = ccp(45,30)},
                    },
                    {
                        s2024 = {pos = ccp(120,20), scale = 0.6},
                        yh1 = {pos1 = ccp(50,20),pos2 = ccp(85,60)},
                        yh2 = {pos1 = ccp(115,20),pos2 = ccp(160,75)},
                        yh3 = {pos1 = ccp(85,60),pos2 = ccp(115,20)},
                        yh4 = {pos1 = ccp(160,75),pos2 = ccp(50,20)},
                    },
                    {
                        s2024 = {pos = ccp(268,60), scale = 1},
                        yh1 = {pos1 = ccp(410,50),pos2 = ccp(225,65)},
                        yh2 = {pos1 = ccp(150,145),pos2 = ccp(325,125)},
                        yh3 = {pos1 = ccp(225,65),pos2 = ccp(410,50)},
                        yh4 = {pos1 = ccp(325,125),pos2 = ccp(150,145)},
                    },
                }
                local cfg = effcfg[skinType]
                local e_2024 = cfg.s2024
                local sp_2024 = G_addSp(baseSp,ccp(e_2024.pos.x, mH-e_2024.pos.y),"boatSkin_s270123_2024_chux_1.png",{scale = e_2024.scale, anchorCcp=ccp(0.5,0.5),noTouch=true})
                --2024 出现 持续 消失
                local ac1 = G_getImageSequenceAnimate("boatSkin_s270123_2024_chux_",1,10,0.1)
                local ac2 = G_getImageSequenceAnimate("boatSkin_s270123_2024_cx_",1,10,0.1)
                local ac3 = G_getImageSequenceAnimate("boatSkin_s270123_2024_cx_",1,10,0.1)
                local ac4 = G_getImageSequenceAnimate("boatSkin_s270123_2024_xs_",1,10,0.1)
                local seq = G_getActionSequence({ac1,ac2,ac3,ac4})
                sp_2024:runAction(CCRepeatForever:create(seq))

                --烟花1 - 4
                local scale = skinType == 3 and 1 or 0.6
                local delayTimeCfg = {{0.8,2.4},{1,1.7},{1.5,2.2},{1.3,2}}
                for i=1,4 do
                    local cfg_yh = cfg["yh"..i]
                    local delayCfg = delayTimeCfg[i]
                    local yh1 = G_addSp(baseSp,ccp(cfg_yh.pos1.x, mH - cfg_yh.pos1.y),"boatSkin_s270123_yh1_0.png",{scale = scale, anchorCcp=ccp(0.5,0.5),noTouch=true})
                    local yh2 = G_addSp(baseSp,ccp(cfg_yh.pos2.x, mH - cfg_yh.pos2.y),"boatSkin_s270123_yh1_0.png",{scale = scale, anchorCcp=ccp(0.5,0.5),noTouch=true})
                    G_setBlendFunc(yh1, GL_SRC_ALPHA, GL_ONE)
                    G_setBlendFunc(yh2, GL_SRC_ALPHA, GL_ONE)
                    local ac1 = G_getImageSequenceAnimate("boatSkin_s270123_yh1_",0,0,delayCfg[1])
                    local ac2 = G_getImageSequenceAnimate("boatSkin_s270123_yh"..i .."_",0,10,0.1)
                    local delay1 = G_getImageSequenceAnimate("boatSkin_s270123_yh1_",0,0,4 - 1 -delayCfg[1])
                    
                    local ac3 = G_getImageSequenceAnimate("boatSkin_s270123_yh1_",0,0,delayCfg[2])
                    local delay2 = G_getImageSequenceAnimate("boatSkin_s270123_yh1_",0,0,4 - 1 -delayCfg[2])
                    local seq1 = G_getActionSequence({ac1,ac2,delay1})
                    local seq2 = G_getActionSequence({ac3,ac2,delay2})
                    yh1:runAction(CCRepeatForever:create(seq1))
                    yh2:runAction(CCRepeatForever:create(seq2))
                end
              
                return {plist=plist,png=png}
            elseif skin == "s274" then
                --skinType 1 战斗中我方 2战斗中敌方 3主UI里
                local plist = "public/boatRace/boatSkin/effect/boatSkinEffect_s274.plist"
                local png = "public/boatRace/boatSkin/effect/boatSkinEffect_s274.pvr.ccz"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)

                local effcfg = {"we","enemy","main"}
                local type = effcfg[skinType]
                local mW, mH = G_getW(baseSp),G_getH(baseSp)
                --龙动画
                G_addOneEff(baseSp, ccp(mW / 2, mH / 2), 21, "boatSkin_s274_ln_" .. type .. "_ldh_",{delay=3 / 21,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                --龙粒子
                G_addOneEff(baseSp, ccp(mW / 2, mH / 2), 10, "boatSkin_s274_ln_" .. type .. "_llz_",{delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                
                local showGlowAni = function(sp) 
                    sp:setOpacity(0)
                    local fadeIn=CCFadeIn:create(1.5)
                    local fadeOut=CCFadeOut:create(1.5)
                    local seq = G_getActionSequence({fadeIn,fadeOut})
                    sp:runAction(CCRepeatForever:create(seq))
                end

                for i = 1,3 do
                    local str = "boatSkin_s274_ln_" ..type .. "_g" .. i .. ".png"
                    if i == 3 and skinType == 3 then --主界面船没有 glow3
                    else
                        local glow = G_addSp(baseSp,ccp(mW / 2, mH / 2),str,{anchorCcp = ccp(0.5,0.5)})
                        showGlowAni(glow)
                    end
                end
                return {plist=plist,png=png}
            elseif skin == "s275" then
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s275_1.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s275_1.pvr.ccz")
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s275_2.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s275_2.pvr.ccz")
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s275_3.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s275_3.pvr.ccz")
                local sx = G_getW(baseSp) * 0.5
                local sy = G_getH(baseSp) * 0.5

                local playTb = {14,14,14,14,14,14,14,14,14,1,2,3,4,5,6,7,8,9,10,11,12,13,14,14,14,14,14,14,14,14,14}
                if skinType == 2 then--战斗中我方船只
                    local eff1 = G_addOneEff(baseSp,ccp(228,176),30,"boatskin_s275_hd1_",{playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.56,rotation=180})
                    eff1:setFlipY(true)
                    local eff2 = G_addOneEff(baseSp,ccp(230,170),10,"boatskin_s275_hd2_",{delay=0.1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.6,rotation=180})
                    eff2:setFlipY(true)
                elseif skinType == 1 then--战斗中敌方船只
                    G_addOneEff(baseSp,ccp(236,164),30,"boatskin_s275_hd1_",{playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.56,rotation=55})
                    G_addOneEff(baseSp,ccp(240,158),10,"boatskin_s275_hd2_",{delay=0.1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.6,rotation=45})
                else--主ui展示船只 ccp(199,223) ccp(150,175)
                    G_addOneEff(baseSp,ccp(G_getW(baseSp)/2,G_getH(baseSp)/2),30,"boatskin_s275_hd1_",{playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                    G_addOneEff(baseSp,ccp(G_getW(baseSp)/2,G_getH(baseSp)/2),10,"boatskin_s275_hd2_",{delay=0.1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                end
            elseif skin == "s276" or skin == "s277" or skin == "s278" or skin == "s279" then
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s276t9_1.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s276t9_1.pvr.ccz")
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s276t9_2.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s276t9_2.pvr.ccz")
                -- local playTb = {14,14,14,14,14,14,14,14,14,1,2,3,4,5,6,7,8,9,10,11,12,13,14,14,14,14,14,14,14,14,14}
                if skinType == 2 then--战斗中我方船只
                    local eff1 = G_addOneEff(baseSp,ccp(209,147),19,"boatskin_s276_hd1_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.50,rotation=nil})
                    -- eff1:setFlipY(true)
                elseif skinType == 1 then--战斗中敌方船只
                    G_addOneEff(baseSp,ccp(209,147),19,"boatskin_s276_hd1_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.50,rotation=nil})
                else--主ui展示船只 ccp(199,223) ccp(150,175)
                    G_addOneEff(baseSp,ccp(G_getW(baseSp)/2,G_getH(baseSp)/2),19,"boatskin_s276_hd1_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                end
            elseif skin == "s280" then
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s280.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s280.pvr.ccz")
                local playTb1 = {0,1,2,3,4,5,6,7,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8}
                local playTb2 = {10,10,10,10,10,10,10,0,1,2,3,4,5,6,7,8,9,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10}
                if skinType == 1 then
                    local fixY1,fixY2,fixY3 = 65,30,150
                    local eff1 = G_addOneEff(baseSp,ccp(204,224 + fixY1),9,"boatskin_s280_hd1_",{startIdx=0,playTb=nil,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.60,rotation=nil})
                    local eff1 = G_addOneEff(baseSp,ccp(167,207 + fixY2),9,"boatskin_s280_hd1_",{startIdx=0,playTb=nil,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.60,rotation=nil})
                    local eff2 = G_addOneEff(baseSp,ccp(195,248),30,"boatskin_s280_hd2_",{startIdx=1,playTb=playTb1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.52,rotation=nil})
                    local eff3 = G_addOneEff(baseSp,ccp(187,168 + fixY3),30,"boatskin_s280_hd3_",{startIdx=1,playTb=playTb2,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.53,rotation=nil})
                    local fadeIn=CCFadeIn:create(0)
                    local ccDelay1=CCDelayTime:create(0.8)
                    local fadeOut=CCFadeOut:create(0.7)
                    local ccDelay2=CCDelayTime:create(1.5)
                    local seq = G_getActionSequence({fadeIn,ccDelay1,fadeOut,ccDelay2})
                    eff2:runAction(CCRepeatForever:create(seq))
                    -- eff1:setFlipY(true)
                elseif skinType == 2 then
                    local fixY1,fixY2,fixY3 = 65,30,150
                    G_addOneEff(baseSp,ccp(196,219 + fixY1),9,"boatskin_s280_hd1_",{startIdx=0,playTb=nil,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.60,rotation=nil})
                    G_addOneEff(baseSp,ccp(232,237 + fixY2),9,"boatskin_s280_hd1_",{startIdx=0,playTb=nil,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.60,rotation=nil})
                    local eff2 = G_addOneEff(baseSp,ccp(224,251),30,"boatskin_s280_hd2_",{startIdx=1,playTb=playTb1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.52,rotation=nil})
                    G_addOneEff(baseSp,ccp(218,170 + fixY3),30,"boatskin_s280_hd3_",{startIdx=1,playTb=playTb2,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.53,rotation=nil})
                    local fadeIn=CCFadeIn:create(0)
                    local ccDelay1=CCDelayTime:create(0.8)
                    local fadeOut=CCFadeOut:create(0.7)
                    local ccDelay2=CCDelayTime:create(1.5)
                    local seq = G_getActionSequence({fadeIn,ccDelay1,fadeOut,ccDelay2})
                    eff2:runAction(CCRepeatForever:create(seq))
                else--主ui展示船只 ccp(199,223) ccp(150,175)
                    local fixY1,fixY2,fixY3 = 65,130,300
                    G_addOneEff(baseSp,ccp(147,217 + fixY1),9,"boatskin_s280_hd1_",{startIdx=0,playTb=nil,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                    G_addOneEff(baseSp,ccp(214,183 + fixY2),9,"boatskin_s280_hd1_",{startIdx=0,playTb=nil,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                    local eff2 = G_addOneEff(baseSp,ccp(200,250),30,"boatskin_s280_hd2_",{startIdx=1,playTb=playTb1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                    G_addOneEff(baseSp,ccp(187,92 + fixY3),30,"boatskin_s280_hd3_",{startIdx=1,playTb=playTb2,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                    local fadeIn=CCFadeIn:create(0)
                    local ccDelay1=CCDelayTime:create(0.8)
                    local fadeOut=CCFadeOut:create(0.7)
                    local ccDelay2=CCDelayTime:create(1.5)
                    local seq = G_getActionSequence({fadeIn,ccDelay1,fadeOut,ccDelay2})
                    eff2:runAction(CCRepeatForever:create(seq))
                end
            elseif skin == "s281" or skin == "s282" or skin == "s283" or skin == "s284" then
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s281_1.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s281_1.pvr.ccz")
                -- local playTb = {14,14,14,14,14,14,14,14,14,1,2,3,4,5,6,7,8,9,10,11,12,13,14,14,14,14,14,14,14,14,14}
                if skinType == 2 then--战斗中我方船只
                    local eff1 = G_addOneEff(baseSp,ccp(209,147),29,"boatskin_s281_hd1_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.50,rotation=nil})
                    local eff1 = G_addOneEff(baseSp,ccp(209,147),29,"boatskin_s281_hd2_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.50,rotation=nil})
                    -- eff1:setFlipY(true)
                elseif skinType == 1 then--战斗中敌方船只
                    G_addOneEff(baseSp,ccp(209,147),29,"boatskin_s281_hd1_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.50,rotation=nil})
                    G_addOneEff(baseSp,ccp(209,147),29,"boatskin_s281_hd2_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.50,rotation=nil})
                else--主ui展示船只 ccp(199,223) ccp(150,175)
                    G_addOneEff(baseSp,ccp(G_getW(baseSp)/2,G_getH(baseSp)/2),29,"boatskin_s281_hd1_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                    G_addOneEff(baseSp,ccp(G_getW(baseSp)/2,G_getH(baseSp)/2),29,"boatskin_s281_hd2_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                end
            elseif skin == "s285" then
                local fixPosY = 60
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s285_1.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s285_1.pvr.ccz")
                -- local playTb = {14,14,14,14,14,14,14,14,14,1,2,3,4,5,6,7,8,9,10,11,12,13,14,14,14,14,14,14,14,14,14}
                if skinType == 2 then--战斗中我方船只
                    local eff1 = G_addOneEff(baseSp,ccp(150,150),9,"boatskin_s285_hd1_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.50,rotation=nil})
                    local eff1 = G_addOneEff(baseSp,ccp(216,110),9,"boatskin_s285_hd2_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.50,rotation=nil})
                    -- eff1:setFlipY(true)
                elseif skinType == 1 then--战斗中敌方船只
                    G_addOneEff(baseSp,ccp(150,150),9,"boatskin_s285_hd1_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.50,rotation=nil})
                    G_addOneEff(baseSp,ccp(80,190),9,"boatskin_s285_hd2_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.50,rotation=nil})
                else--主ui展示船只 ccp(199,223) ccp(150,175) 船1
                    G_addOneEff(baseSp,ccp(200,200),9,"boatskin_s285_hd1_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                    G_addOneEff(baseSp,ccp(80,178),9,"boatskin_s285_hd2_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                end
            elseif skin == "s286" then
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s286.plist")
 
                if skinType == 2 then--战斗中我方船只
                    local qz1 = G_addOneEff(baseSp,getCenterPoint(baseSp),12,"boatskin_s286_battle_type2_qz",{delay = 1.5/12,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                    local wy1 = G_addOneEff(baseSp,getCenterPoint(baseSp),12,"boatskin_s286_battle_type2_wy1_",{delay = 1.5/12,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                    local wy2 = G_addOneEff(baseSp,getCenterPoint(baseSp),12,"boatskin_s286_battle_type2_wy2_",{delay = 1.5/12,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                    local gl = G_addOneEff(baseSp,getCenterPoint(baseSp),10,"boatskin_s286_battle_type2_gl",{delay = 0.1,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})

                elseif skinType == 1 then--战斗中敌方船只
                    local qz = G_addOneEff(baseSp,getCenterPoint(baseSp),12,"boatskin_s286_battle_type1_qz",{delay = 1.5/12,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                    local wy = G_addOneEff(baseSp,getCenterPoint(baseSp),12,"boatskin_s286_battle_type1_wy",{delay = 1.5/12,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                    local gl = G_addOneEff(baseSp,getCenterPoint(baseSp),10,"boatskin_s286_battle_type1_gl",{delay = 0.1,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                else
                    baseSp:setScale(0.6)
                    local qz1 = G_addOneEff(baseSp,getCenterPoint(baseSp),12,"boatskin_s286_qz1_",{delay = 2/12,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                    local qz2 = G_addOneEff(baseSp,getCenterPoint(baseSp),12,"boatskin_s286_qz2_",{delay = 2/12,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                    local qz3 = G_addOneEff(baseSp,getCenterPoint(baseSp),12,"boatskin_s286_qz3_",{delay = 2/12,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                    local wy = G_addOneEff(baseSp,getCenterPoint(baseSp),12,"boatskin_s286_wy_",{delay = 2/12,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                    
                    local cp = ccp(G_getCx(baseSp,true) - 40,G_getCy(baseSp,true) + 5)
                    local playTb = {1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10}
    
                    local sb = G_addOneEff(baseSp,cp,20,"boatskin_s286_sb_",{playTb=playTb,delay = 0.1,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                    local ctg = G_addOneEff(baseSp,cp,20,"boatskin_s286_ctg_",{playTb=playTb,delay = 0.1,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                    local cwg = G_addOneEff(baseSp,cp,20,"boatskin_s286_cwg_",{playTb=playTb,delay = 0.1,startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=nil})
                end
            elseif skin == "s287" or skin == "s288" or skin == "s289" or skin == "s290" then
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s287.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s287.pvr.ccz")
                if skinType == 2 then--战斗中我方船只
                    -- 位置信息以300，200为基准，glow水平翻转180°
                    -- 守卫级3位置：150，100；大小：45% S289
                    -- 小鹰级2位置：150，105；大小：50% S290
                    -- 兴登堡级3位置：150，105；大小：45% S287
                    -- 重牙鲷级3位置：155，100；大小：50% S288
                    local arr = {
                        ["s287"] = {pos = ccp(150,105),scale = 0.45},
                        ["s288"] = {pos = ccp(155,100),scale = 0.50},
                        ["s289"] = {pos = ccp(150,100),scale = 0.45},
                        ["s290"] = {pos = ccp(150,105),scale = 0.50},
                    }
                    local cfg = arr[skin]
                    local eff = G_addOneEff(baseSp,ccp(cfg.pos.x,G_getH(baseSp) - cfg.pos.y),20,"boatskin_s287_glow_",{startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=cfg.scale})
                    eff:setFlipX(true)
                elseif skinType == 1 then--战斗中敌方船只
                    -- 位置信息以300，200为基准，glow水平翻转180°
                    -- 守卫级2位置：155，95；大小：50% S289
                    -- 小鹰级2位置：155，100；大小：50%  S290
                    -- 兴登堡级2位置：145，105；大小：45% S287
                    -- 重牙鲷级2位置：150，100；大小：50% S288
                    local arr = {
                       ["s287"] = {pos = ccp(145,105),scale = 0.45},
                       ["s288"] = {pos = ccp(150,100),scale = 0.50},
                       ["s289"] = {pos = ccp(155,95),scale = 0.50},
                       ["s290"] = {pos = ccp(155,100),scale = 0.50},
                    }
                    local cfg = arr[skin]
                    local eff = G_addOneEff(baseSp,ccp(cfg.pos.x,G_getH(baseSp) - cfg.pos.y),20,"boatskin_s287_glow_",{startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=cfg.scale})
                    --glow水平翻转180°
                    eff:setFlipX(true)
                else--主ui展示船只 
                    -- 位置信息以540，360为基准
                    -- 守卫级1位置：290，185；大小：90%   S289
                    -- 小鹰级1位置：270，180；大小：100%  S290
                    -- 兴登堡级1位置：275，185；大小：85% S287
                    -- 重牙鲷级1位置：270，180；大小：90% S288 
                    local arr = {
                        ["s287"] = {pos = ccp(275,185),scale = 0.85},
                        ["s288"] = {pos = ccp(270,180),scale = 0.90},
                        ["s289"] = {pos = ccp(290,185),scale = 0.90},
                        ["s290"] = {pos = ccp(270,180),scale = 1.00},
                    }
                    local cfg = arr[skin]
                    G_addOneEff(baseSp,ccp(cfg.pos.x,G_getH(baseSp) - cfg.pos.y),20,"boatskin_s287_glow_",{startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=cfg.scale})
                end
            elseif skin == "s291" or skin == "s292" or skin == "s293" or skin == "s294" then
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_"..skin.."_1.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_"..skin.."_1.pvr.ccz")
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_"..skin.."_2.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_"..skin.."_2.pvr.ccz")
                if skinType == 2 then--战斗中我方船只
                    G_addOneEff(baseSp,ccp(G_getW(baseSp)/2,G_getH(baseSp)/2),9,"boatskin_"..skin.."_t2_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1,rotation=nil})
                elseif skinType == 1 then--战斗中敌方船只
                    G_addOneEff(baseSp,ccp(G_getW(baseSp)/2,G_getH(baseSp)/2),9,"boatskin_"..skin.."_t1_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1,rotation=nil})
                else--主ui展示船只
                    G_addOneEff(baseSp,ccp(G_getW(baseSp)/2,G_getH(baseSp)/2),9,"boatskin_"..skin.."_main_",{startIdx=0,playTb=playTb,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})
                end
            elseif skin == "s295" or skin == "s296" or  skin == "s297" or skin == "s298" then
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s298.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s298.pvr.ccz")

                if skinType == 2 then--战斗中我方船只
                    local lightSp = G_addOneEff(baseSp,ccp(150,240-122),10,"boatskin_s298_iceLight_",{startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.55*2,childNum=10})
                    lightSp:setFlipX(true)

                    local paramTb = {{ccp(140,240-100), 0.6, 0.5}, {ccp(80,240-80), 0.45, 1}, {ccp(200,240-125), 0.5, 1.5}, {ccp(105,240-105), 0.5, 2}, {ccp(235,240-160), 0.6, 2.5}}

                    for k, v in pairs(paramTb) do

                        local iceSp = G_addSp(baseSp, v[1], "boatskin_s298_ice_1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=12, scale=v[2], opacity=0})
                        iceSp:setRotation(-25)
                        G_setBlendFunc(iceSp, GL_SRC_ALPHA, GL_ONE)

                        local acDelay1 = CCDelayTime:create(v[3])
                        local acFade1 = CCFadeTo:create(0.01, 255)
                        local acAction = G_getImageSequenceAnimate("boatskin_s298_ice_",1,4,0.1,false)
                        local acFade2 = CCFadeTo:create(0.01, 0)
                        local acDelay2 = CCDelayTime:create(4)
                        local function acCallBack()
                            --冰块碎裂
                            G_addOneEff(baseSp,v[1],7,"boatskin_s298_iceBomb_",{startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=v[2], isOne=true,childNum=11})
                        end
                        local acFunc = CCCallFunc:create(acCallBack)
                        local seq = G_getActionSequence({acDelay1, acFade1, acAction, acFade2, acFunc, acDelay2})
                        iceSp:runAction(CCRepeatForever:create(seq))
                    end
                elseif skinType == 1 then--战斗中敌方船只
                    -- 冰雾
                    G_addOneEff(baseSp,ccp(150,120),10,"boatskin_s298_iceLight_",{startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.6*2,rotation=50})

                    local paramTb = {{ccp(145,240-125), 0.6, 0.5}, {ccp(70,240-70), 0.45, 1}, {ccp(200,240-125), 0.5, 1.5}, {ccp(105,240-105), 0.5, 2}, {ccp(220,240-150), 0.6, 2.5}}

                    for k, v in pairs(paramTb) do

                        local iceSp = G_addSp(baseSp, v[1], "boatskin_s298_ice_1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=11, scale=v[2], opacity=0})
                        iceSp:setRotation(25)
                        G_setBlendFunc(iceSp, GL_SRC_ALPHA, GL_ONE)

                        local acDelay1 = CCDelayTime:create(v[3])
                        local acFade1 = CCFadeTo:create(0.01, 255)
                        local acAction = G_getImageSequenceAnimate("boatskin_s298_ice_",1,4,0.1,false)
                        local acFade2 = CCFadeTo:create(0.01, 0)
                        local acDelay2 = CCDelayTime:create(4)
                        local function acCallBack()
                            --冰块碎裂
                            G_addOneEff(baseSp,v[1],7,"boatskin_s298_iceBomb_",{startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=v[2], isOne=true,childNum=10})
                        end
                        local acFunc = CCCallFunc:create(acCallBack)
                        local seq = G_getActionSequence({acDelay1, acFade1, acAction, acFade2, acFunc, acDelay2})
                        iceSp:runAction(CCRepeatForever:create(seq))
                    end

                else--主ui展示船只
                    -- 冰雾
                    G_addOneEff(baseSp,ccp(250,200),10,"boatskin_s298_iceLight_",{startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2})

                    local paramTb = {{ccp(290,400-200), 0.8, 0.5}, {ccp(210,400-240), 1, 1}, {ccp(420,400-125), 0.6, 1.5}, {ccp(100,400-265), 0.9, 2}, {ccp(310,400-150), 0.8, 2.5}}

                    for k, v in pairs(paramTb) do

                        local iceSp = G_addSp(baseSp, v[1], "boatskin_s298_ice_1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=11, scale=v[2], opacity=0})
                        G_setBlendFunc(iceSp, GL_SRC_ALPHA, GL_ONE)

                        local acDelay1 = CCDelayTime:create(v[3])
                        local acFade1 = CCFadeTo:create(0.01, 255)
                        local acAction = G_getImageSequenceAnimate("boatskin_s298_ice_",1,4,0.1,false)
                        local acFade2 = CCFadeTo:create(0.01, 0)
                        local acDelay2 = CCDelayTime:create(4)
                        local function acCallBack()
                            --冰块碎裂
                            G_addOneEff(baseSp,v[1],7,"boatskin_s298_iceBomb_",{startIdx=1,anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=v[2], isOne=true,childNum=10})
                        end
                        local acFunc = CCCallFunc:create(acCallBack)
                        local seq = G_getActionSequence({acDelay1, acFade1, acAction, acFade2, acFunc, acDelay2})
                        iceSp:runAction(CCRepeatForever:create(seq))
                    end
                end
            elseif skin == "s299" or skin == "s300" or  skin == "s301" or skin == "s302" then
                spriteController:addPlist("public/boatRace/boatSkin/effect/boatSkinEffect_s299.plist")
                spriteController:addTexture("public/boatRace/boatSkin/effect/boatSkinEffect_s299.pvr.ccz")
                local typeMapBySkin = {s299=1,s300=2,s301=4,s302=8}
                local shipType = effectShipType or typeMapBySkin[skin] or 1
                local mW,mH = G_getW(baseSp),G_getH(baseSp)
                local function getRealPos(pos,baseW,baseH)
                    return ccp(pos.x * mW / baseW,mH - pos.y * mH / baseH)
                end
                local function getRealScale(scale,baseW,baseH)
                    return scale * math.min(mW / baseW,mH / baseH)
                end
                local baseW,baseH = 460,320
                local cfg = nil
                if skinType == 2 then--战斗中我方船只（03）
                    baseW,baseH = 300,240
                    cfg = {
                        glow = {
                            [1]={pos=ccp(150,130),scale=0.4},
                            [2]={pos=ccp(150,125),scale=0.4},
                            [4]={pos=ccp(150,125),scale=0.4},
                            [8]={pos=ccp(150,120),scale=0.4},
                        },
                        fire = {
                            [1]={pos=ccp(145,115),scale=0.4},
                            [2]={pos=ccp(140,115),scale=0.4},
                            [4]={pos=ccp(140,115),scale=0.4},
                            [8]={pos=ccp(145,115),scale=0.4},
                        },
                        skull = {
                            [1]={pos=ccp(140,120),scale=0.45,prefix="boatskin_s299_kl1_"},
                            [2]={pos=ccp(140,115),scale=0.45,prefix="boatskin_s299_kl1_"},
                            [4]={pos=ccp(150,115),scale=0.45,prefix="boatskin_s299_kl1_"},
                            [8]={pos=ccp(150,120),scale=0.45,prefix="boatskin_s299_kl1_"},
                        },
                        flipX = true,
                        skullFlipX = true,
                    }
                elseif skinType == 1 then--战斗中敌方船只（02）
                    baseW,baseH = 300,240
                    cfg = {
                        glow = {
                            [1]={pos=ccp(150,130),scale=0.4},
                            [2]={pos=ccp(150,130),scale=0.4},
                            [4]={pos=ccp(145,135),scale=0.4},
                            [8]={pos=ccp(150,125),scale=0.4},
                        },
                        fire = {
                            [1]={pos=ccp(145,125),scale=0.4},
                            [2]={pos=ccp(140,120),scale=0.4},
                            [4]={pos=ccp(140,125),scale=0.4},
                            [8]={pos=ccp(145,125),scale=0.4},
                        },
                        skull = {
                            [1]={pos=ccp(150,120),scale=1,prefix="boatskin_s299_kl2_"},
                            [2]={pos=ccp(155,125),scale=1,prefix="boatskin_s299_kl2_"},
                            [4]={pos=ccp(155,125),scale=1,prefix="boatskin_s299_kl2_"},
                            [8]={pos=ccp(155,125),scale=1,prefix="boatskin_s299_kl2_"},
                        },
                        flipX = true,
                        skullFlipX = false,
                    }
                else--主ui展示船只
                    cfg = {
                        glow = {
                            [1]={pos=ccp(230,160),scale=1},
                            [2]={pos=ccp(230,160),scale=1},
                            [4]={pos=ccp(230,160),scale=1},
                            [8]={pos=ccp(230,160),scale=1},
                        },
                        fire = {
                            [1]={pos=ccp(230,160),scale=1},
                            [2]={pos=ccp(250,145),scale=1},
                            [4]={pos=ccp(245,145),scale=1},
                            [8]={pos=ccp(245,150),scale=1},
                        },
                        skull = {
                            [1]={pos=ccp(230,160),scale=1,prefix="boatskin_s299_kl1_"},
                            [2]={pos=ccp(240,155),scale=1,prefix="boatskin_s299_kl1_"},
                            [4]={pos=ccp(230,155),scale=1,prefix="boatskin_s299_kl1_"},
                            [8]={pos=ccp(230,165),scale=1,prefix="boatskin_s299_kl1_"},
                        },
                        flipX = false,
                        skullFlipX = false,
                    }
                end
                local glowCfg = cfg.glow[shipType] or cfg.glow[1]
                local fireCfg = cfg.fire[shipType] or cfg.fire[1]
                local skullCfg = cfg.skull[shipType] or cfg.skull[1]
                -- 与策划描述一致：整套效果按6秒一轮循环，避免火焰和骷髅节奏越播越错位
                local loopDuration = 6
                local fadeDuration = 0.01
                local function getTailDelay(startDelay,frameCount,frameDelay)
                    local delay = loopDuration - startDelay - frameCount * frameDelay - fadeDuration * 2
                    return delay > 0 and delay or 0
                end
                local function setBlend(sp)
                    if sp then
                        G_setBlendFunc(sp,GL_SRC_ALPHA,GL_ONE)
                    end
                end
                local glowSp = G_addSp(baseSp,getRealPos(glowCfg.pos,baseW,baseH),"boatskin_s299_glow.png",{scale=getRealScale(glowCfg.scale,baseW,baseH),anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=10,opacity=math.floor(255*0.45)})
                if cfg.flipX then
                    glowSp:setFlipX(true)
                end
                setBlend(glowSp)
                local glowSeq = G_getActionSequence({
                    CCFadeTo:create(0.5,255),
                    CCFadeTo:create(0.5,math.floor(255*0.45)),
                })
                glowSp:runAction(CCRepeatForever:create(glowSeq))
                local fireSp = G_addSp(baseSp,getRealPos(fireCfg.pos,baseW,baseH),"boatskin_s299_hy_1.png",{scale=getRealScale(fireCfg.scale,baseW,baseH),anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=11,opacity=0})
                if cfg.flipX then
                    fireSp:setFlipX(true)
                end
                -- setBlend(fireSp)
                local fireFrameDelay = 0.1
                local fireSeq = G_getActionSequence({
                    CCDelayTime:create(1),
                    CCFadeTo:create(fadeDuration,255),
                    G_getImageSequenceAnimate("boatskin_s299_hy_",1,20,fireFrameDelay,false),
                    CCFadeTo:create(fadeDuration,0),
                    CCDelayTime:create(getTailDelay(1,20,fireFrameDelay)),
                })
                fireSp:runAction(CCRepeatForever:create(fireSeq))
                local skullSp = G_addSp(baseSp,getRealPos(skullCfg.pos,baseW,baseH),skullCfg.prefix.."1.png",{scale=getRealScale(skullCfg.scale,baseW,baseH),anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=12,opacity=0})
                if cfg.skullFlipX == true then
                    skullSp:setFlipX(true)
                end
                -- setBlend(skullSp)
                local skullFrameDelay = 0.1
                local skullSeq = G_getActionSequence({
                    CCDelayTime:create(1.2),
                    CCFadeTo:create(fadeDuration,255),
                    G_getImageSequenceAnimate(skullCfg.prefix,1,26,skullFrameDelay,false),
                    CCFadeTo:create(fadeDuration,0),
                    CCDelayTime:create(getTailDelay(1.2,26,skullFrameDelay)),
                })
                skullSp:runAction(CCRepeatForever:create(skullSeq))
            elseif skin == "s303" or skin == "s304" or  skin == "s305" or skin == "s306" then
                if skin == "s303" or skin == "s304" or  skin == "s305" then
                    G_ap("public/boatRace/boatSkin/effect/boatSkinEffect_s303")
                elseif skin == "s306" then
                    G_ap("public/boatRace/boatSkin/effect/boatSkinEffect_s306")
                end
                local picType = skinType
                if skinType ~= 1 and skinType ~= 2 then
                    picType = 3
                end
                G_addOneEff(baseSp,getCenterPoint(baseSp),10,"boatskin_"..skin.."_"..picType.."_",{startIdx=1, anchorCcp=ccp(0.5,0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}, delay=0.1, childNum=1})
            end
        end
    end
    return nil
end

function boatSkinVoApi:showSkinEff_s242(baseSp, skinType)
    -- 每波烟花的时间间隔
    local roundInterval = 2
    -- 扇子上的光晕
    local function showFanEff(parent, picStr, pos)
        local eSpeed = 1/30
        local fanSp = CCSprite:createWithSpriteFrameName(picStr)
        fanSp:setAnchorPoint(ccp(0.5, 0.5))
        fanSp:setPosition(pos)
        fanSp:setOpacity(0)
        parent:addChild(fanSp)
        local fade0 = CCFadeTo:create(eSpeed*5, 255*0.35)
        local fade1 = CCFadeTo:create(eSpeed*4, 255*0)
        local fade2 = CCFadeTo:create(eSpeed*5, 255*0.35)
        local fade3 = CCFadeTo:create(eSpeed*16, 255*0)
        local fade4 = CCFadeTo:create(eSpeed*7, 255*0.35)
        local fade5 = CCFadeTo:create(eSpeed*7, 255*0)
        local fade6 = CCFadeTo:create(eSpeed*4, 255*0.35)
        local fade7 = CCFadeTo:create(eSpeed*4, 255*0)
        local fade8 = CCFadeTo:create(eSpeed*3, 255*0.35)
        local fade9 = CCFadeTo:create(eSpeed*2, 255*0)
        local fade10 = CCFadeTo:create(eSpeed*5, 255*0.35)
        local fade11 = CCFadeTo:create(eSpeed*18, 255*0)
        local delay = CCDelayTime:create(eSpeed*10 + roundInterval)
        local acArr1 = CCArray:create()
        acArr1:addObject(fade0)
        acArr1:addObject(fade1)
        acArr1:addObject(fade2)
        acArr1:addObject(fade3)
        acArr1:addObject(fade4)
        acArr1:addObject(fade5)
        acArr1:addObject(fade6)
        acArr1:addObject(fade7)
        acArr1:addObject(fade8)
        acArr1:addObject(fade9)
        acArr1:addObject(fade10)
        acArr1:addObject(fade11)
        acArr1:addObject(delay)
        fanSp:runAction(CCRepeatForever:create(CCSequence:create(acArr1)))
        G_setBlendFunc(fanSp, GL_SRC_ALPHA, GL_ONE)

    end

    if skinType == 2 then--战斗中我方船只
        local effContainer = G_addScale9Sp(baseSp, getCenterPoint(baseSp), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(271, 170), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})
        local containerH = G_getH(effContainer)
        -- 30帧每秒
        local eSpeed = 1/30
        -- 没动画效果的光点装饰
        local lightSp = G_addSp(effContainer, ccp(118.5, containerH-57.5), "boatSkin_s242_wo_changliang_glow.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
        -- 扇子
        showFanEff(effContainer, "boatSkin_s242_wo_shanzi_glow.png", ccp(109, containerH-43.5))
        -- 烟花、孔明灯
        local timeCfg = {
            eSpeed*0, eSpeed*0, eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, 
            eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, 
            eSpeed*5, eSpeed*4, eSpeed*1, eSpeed*5, eSpeed*5, eSpeed*0, eSpeed*5
        }
        local yhCfg = {"boatSkin_s242_yh_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_1_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_1_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_1_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_1_", "boatSkin_s242_yh_1_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_2_", "boatSkin_s242_yh_1_", "boatSkin_s242_yh_2_", "boatSkin_s242_yh_2_"}

        local scaleCfg = {1, 0.5, 1, 0.5, 0.85, 0.45, 0.7, 0.6, 0.7, 0.55, 0.85, 0.35, 0.85, 0.65, 0.7, 0.7, 1, 1, 0.4, 0.5, 1, 1, 0.5}
        local posCfg = {ccp(129.5, containerH-29.5), ccp(79, containerH-25), ccp(206.5, containerH-84), ccp(130, containerH-36.5), ccp(86, containerH-23.5), ccp(65, containerH-40), ccp(59, containerH-22.5), ccp(79, containerH-50), ccp(180, containerH-84), ccp(134, containerH-40), ccp(194, containerH-67.5), ccp(141.5, containerH-32.5), ccp(111, containerH-14), ccp(103, containerH-43.5), ccp(129, containerH-21), ccp(70.5, containerH-31), ccp(218, containerH-110), ccp(81, containerH-36.5), ccp(111.5, containerH-20), ccp(60, containerH-16.5), ccp(115.5, containerH-33), ccp(123, containerH-53), ccp(92, containerH-17)}

        local yhIndex = 1

        local function playYh()
            local str = yhCfg[yhIndex].."1.png"
            local yhSp = CCSprite:createWithSpriteFrameName(str)
            if yhSp then
                yhSp:setAnchorPoint(ccp(0.5,0.5))
                yhSp:setPosition(posCfg[yhIndex])
                yhSp:setScale(scaleCfg[yhIndex])
                G_setBlendFunc(yhSp, GL_SRC_ALPHA, GL_ONE)
    
                local animArr=CCArray:create()
                local spNum
                if yhCfg[yhIndex] == "boatSkin_s242_kmdEff_" then
                    spNum = 14
                    for kk=1, spNum do
                        local spStr = yhCfg[yhIndex]..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(spStr)
                        if frame then
                            animArr:addObject(frame)
                        end
                    end
                else
                    spNum = 30
                    for kk=1, spNum do
                        local spStr = yhCfg[yhIndex]..math.ceil(kk/2)..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(spStr)
                        if frame then
                            animArr:addObject(frame)
                        end
                    end
                end

                local animation=CCAnimation:createWithSpriteFrames(animArr)
                animation:setDelayPerUnit(eSpeed)
                local function removeFun( ... )
                    if yhSp and yhSp:getParent() then
                        yhSp:stopAllActions()
                        yhSp:removeFromParentAndCleanup(true)
                        yhSp = nil
                    end
                end
                yhSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCCallFuncN:create(removeFun)))
                effContainer:addChild(yhSp)
    
                if yhIndex == SizeOfTable(timeCfg) then
                    yhIndex = 1
                else
                    yhIndex = yhIndex + 1
                end
            end
        end
        local yhArr = CCArray:create()
        for i=1,SizeOfTable(timeCfg) do
            yhArr:addObject(CCDelayTime:create(timeCfg[i]))
            yhArr:addObject(CCCallFuncN:create(playYh))
        end
        yhArr:addObject(CCDelayTime:create(roundInterval))
        effContainer:runAction(CCRepeatForever:create(CCSequence:create(yhArr)))
    elseif skinType == 1 then--战斗中敌方船只
        local effContainer = G_addScale9Sp(baseSp, getCenterPoint(baseSp), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(271, 170), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})
        local containerH = G_getH(effContainer)

        -- 30帧每秒
        local eSpeed = 1/30

        -- 没动画效果的光点装饰
        local lightSp = G_addSp(effContainer, ccp(154.5,containerH-66.5), "boatSkin_s242_di_changliang_glow.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
        -- 扇子
        showFanEff(effContainer, "boatSkin_s242_di_shanzi_glow.png", ccp(159, containerH-62.5))
        -- 烟花、孔明灯
        local timeCfg = {
            eSpeed*0, eSpeed*0, eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, 
            eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, 
            eSpeed*5, eSpeed*4, eSpeed*1, eSpeed*5, eSpeed*5, eSpeed*0, eSpeed*5
        }
        local yhCfg = {"boatSkin_s242_yh_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_1_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_1_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_1_", "boatSkin_s242_yh_1_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yh_2_", "boatSkin_s242_yh_1_", "boatSkin_s242_yh_2_", "boatSkin_s242_yh_2_"}

        local scaleCfg = {1, 0.5, 0.8, 0.5, 0.85, 0.45, 0.7, 0.6, 0.7, 0.55, 0.35, 0.85, 0.65, 0.7, 0.7, 0.7, 1, 0.4, 0.5, 1, 1, 0.5}
        local posCfg = {ccp(189, containerH-52), ccp(179, containerH-60), ccp(97, containerH-36.5), ccp(194, containerH-61.5), ccp(145, containerH-46.5), ccp(185, containerH-80), ccp(168, containerH-38), ccp(144, containerH-60), ccp(66, containerH-31), ccp(149, containerH-35), ccp(136.5, containerH-37.5), ccp(170, containerH-36.5), ccp(158, containerH-43.5), ccp(188.5, containerH-43.5), ccp(165.5, containerH-61), ccp(90.5, containerH-28.5), ccp(140.5, containerH-59), ccp(171.5, containerH-55), ccp(142, containerH-26), ccp(172.5, containerH-46), ccp(182.5, containerH-76), ccp(149, containerH-35.5)}

        local yhIndex = 1

        local function playYh()
            local str = yhCfg[yhIndex].."1.png"
            local yhSp = CCSprite:createWithSpriteFrameName(str)
            if yhSp then
                yhSp:setAnchorPoint(ccp(0.5,0.5))
                yhSp:setPosition(posCfg[yhIndex])
                yhSp:setScale(scaleCfg[yhIndex])
                G_setBlendFunc(yhSp, GL_SRC_ALPHA, GL_ONE)
    
                local animArr=CCArray:create()
                local spNum
                if yhCfg[yhIndex] == "boatSkin_s242_kmdEff_" then
                    spNum = 14
                    for kk=1, spNum do
                        local spStr = yhCfg[yhIndex]..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(spStr)
                        if frame then
                            animArr:addObject(frame)
                        end
                    end
                else
                    spNum = 30
                    for kk=1, spNum do
                        local spStr = yhCfg[yhIndex]..math.ceil(kk/2)..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(spStr)
                        if frame then
                            animArr:addObject(frame)
                        end
                    end
                end

                local animation=CCAnimation:createWithSpriteFrames(animArr)
                animation:setDelayPerUnit(eSpeed)
                local function removeFun( ... )
                    if yhSp and yhSp:getParent() then
                        yhSp:stopAllActions()
                        yhSp:removeFromParentAndCleanup(true)
                        yhSp = nil
                    end
                end
                yhSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCCallFuncN:create(removeFun)))
                effContainer:addChild(yhSp)
    
                if yhIndex == SizeOfTable(timeCfg) then
                    yhIndex = 1
                else
                    yhIndex = yhIndex + 1
                end
            end
        end
        local yhArr = CCArray:create()
        for i=1,SizeOfTable(timeCfg) do
            yhArr:addObject(CCDelayTime:create(timeCfg[i]))
            yhArr:addObject(CCCallFuncN:create(playYh))
        end
        yhArr:addObject(CCDelayTime:create(roundInterval))
        effContainer:runAction(CCRepeatForever:create(CCSequence:create(yhArr)))
    else--主ui展示船只
        -- 30帧每秒
        local eSpeed = 1/30
        local timeCfg = {
            eSpeed*0, eSpeed*0, eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, 
            eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, eSpeed*5, eSpeed*0, 
            eSpeed*5, eSpeed*4, eSpeed*1, eSpeed*5, eSpeed*5, eSpeed*0, eSpeed*5
        }
        local yhCfg = {"boatSkin_s242_yhShow_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yhShow_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yhShow_1_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yhShow_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yhShow_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yhShow_1_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yhShow_1_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yhShow_2_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yhShow_2_", "boatSkin_s242_yhShow_1_", "boatSkin_s242_kmdEff_", "boatSkin_s242_yhShow_2_", "boatSkin_s242_yhShow_1_", "boatSkin_s242_yhShow_2_", "boatSkin_s242_yhShow_2_"}
        
        local effContainer = G_addScale9Sp(baseSp, getCenterPoint(baseSp), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(400, 290), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0})
        local containerH = G_getH(effContainer)



        -- 没动画效果的光点装饰
        local lightSp = G_addSp(effContainer, ccp(201.5, containerH-103), "boatSkin_s242_show_changliang_glow.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
        -- 扇子
        showFanEff(effContainer, "boatSkin_s242_show_shanzi_glow.png", ccp(238, containerH-62.5))
        -- 烟花、孔明灯
        local scaleCfg = {0.8, 1, 1, 0.5, 0.75, 0.55, 0.67, 1, 0.67, 0.55, 0.85, 0.55, 0.65, 0.75, 0.5, 0.8, 0.5, 1, 0.5, 0.6, 0.9, 0.67, 0.35}
        local posCfg = {ccp(214, containerH-45), ccp(269.5, containerH-37.5), ccp(110.5, containerH-125), ccp(197.5, containerH-51), ccp(243, containerH-18.5), ccp(285, containerH-31), ccp(292.5, containerH-31.5), ccp(194.5, containerH-72.5), ccp(109, containerH-158.5), ccp(149, containerH-35), ccp(76.5, containerH-181.5), ccp(225, containerH-31), ccp(182.5, containerH-58.5), ccp(250, containerH-62), ccp(275, containerH-45.5), ccp(210, containerH-52), ccp(80, containerH-154.5), ccp(209, containerH-44), ccp(275, containerH-22.5), ccp(218.5, containerH-13), ccp(249, containerH-33), ccp(259, containerH-63), ccp(188, containerH-46.5)}

        local yhIndex = 1

        local function playYh()
            local str = yhCfg[yhIndex].."1.png"
            local yhSp = CCSprite:createWithSpriteFrameName(str)
            if yhSp then
                yhSp:setAnchorPoint(ccp(0.5,0.5))
                yhSp:setPosition(posCfg[yhIndex])
                yhSp:setScale(scaleCfg[yhIndex])
                G_setBlendFunc(yhSp, GL_SRC_ALPHA, GL_ONE)
    
                local animArr=CCArray:create()
                local spNum
                if yhCfg[yhIndex] == "boatSkin_s242_kmdEff_" then
                    spNum = 14
                    for kk=1, spNum do
                        local spStr = yhCfg[yhIndex]..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(spStr)
                        if frame then
                            animArr:addObject(frame)
                        end
                    end
                else
                    spNum = 30
                    for kk=1, spNum do
                        local spStr = yhCfg[yhIndex]..math.ceil(kk/2)..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(spStr)
                        if frame then
                            animArr:addObject(frame)
                        end
                    end
                end

                local animation=CCAnimation:createWithSpriteFrames(animArr)
                animation:setDelayPerUnit(eSpeed)
                local function removeFun( ... )
                    if yhSp and yhSp:getParent() then
                        yhSp:stopAllActions()
                        yhSp:removeFromParentAndCleanup(true)
                        yhSp = nil
                    end
                end
                yhSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCCallFuncN:create(removeFun)))
                effContainer:addChild(yhSp)
    
                if yhIndex == SizeOfTable(timeCfg) then
                    yhIndex = 1
                else
                    yhIndex = yhIndex + 1
                end
            end
        end
        local yhArr = CCArray:create()
        for i=1,SizeOfTable(timeCfg) do
            yhArr:addObject(CCDelayTime:create(timeCfg[i]))
            yhArr:addObject(CCCallFuncN:create(playYh))
        end
        yhArr:addObject(CCDelayTime:create(roundInterval))
        effContainer:runAction(CCRepeatForever:create(CCSequence:create(yhArr)))
    end
end

function boatSkinVoApi:getAttUpByFleetKey(fleetId)
    local fleetKey = fleetId
    if type(fleetId)~="string" then
        fleetKey = "a"..fleetId
    end
    local fleetCfg = tankCfg[fleetId]
    local sysId = boatSkinCfg.typeList[tonumber(fleetCfg.type)].sysId
    local sysAtt = {}
    if fleetCfg.level>=boatSkinCfg.main.minShipLevel then
        sysAtt = self:getSkinSysAtt(sysId,nil,true)
    end
    local achieveAtt = self:getAchievementAtt(nil,true)
    local skin = self:getInUseSkinOfFleet(fleetKey)
    local skinAtt = self:getSkinAddAtt(skin,true)
    local attTb = {}
    local function attHandler(tb)
        for k,v in pairs(tb) do
            if attTb[k]==nil then
                attTb[k] = v
            else
                attTb[k] = attTb[k] + v
            end
        end
    end
    attHandler(sysAtt)
    attHandler(achieveAtt)
    attHandler(skinAtt)
    return attTb
end

-- 获取战舰涂装图片的名称
-- picType:获取哪类 1=战斗左侧 2=战斗右侧 3=详情大图 4=icon图标
function boatSkinVoApi:getFleetPicWithSkin(picType,fleetKey,skinId,noCheckHide,forDisplay)
    local pic = nil
    local showSkin = false
    local tmpSkinId = skinId
    if tmpSkinId==nil and noCheckHide~=true then
        tmpSkinId = self:getInUseSkinOfFleet(fleetKey)
    end

    if forDisplay ~= true and (tmpSkinId==nil or self:isOpen()==false or (noCheckHide~=true and self:checkHideSkin(fleetKey)==1)) then
        local fleetId = tonumber(RemoveFirstChar(fleetKey))
        if picType==1 or picType==2 then
            local fid = GetTankOrderByTankId(fleetId)
            pic = "t"..fid.."_"..picType..".png"
        else
            local fleetCfg = tankCfg[fleetId]
            pic = picType==3 and fleetCfg.iconBig or fleetCfg.icon
        end
    else
        local skinCfg = self:getSkinCfg(tmpSkinId)
        local fleetKey = skinCfg.shipId
        local fleetId = tonumber(RemoveFirstChar(fleetKey))
        local fleetCfg = tankCfg[fleetId]

        if picType==1 or picType==2 then
            local fid = GetTankOrderByTankId(fleetId)
            pic = "t"..fid.."_"..picType.."_"..tmpSkinId..".png"
            if tmpSkinId == "s201" then
                pic = "t"..fid.."_"..picType.."_1_"..tmpSkinId..".png"
            end
        else
            pic = picType==3 and fleetCfg.iconBig or fleetCfg.icon
            local len = string.len(pic)
            local aheadStr = string.sub(pic,1,len-4)
            if aheadStr == "info_IconTank_20155" and tmpSkinId == "s201" then
                aheadStr = aheadStr.."_1_"..tmpSkinId..".png"
            else
                aheadStr = aheadStr.."_"..tmpSkinId..".png"
            end
            pic = aheadStr
        end
        showSkin = true
    end
    if self:checkFleetHasSkin(fleetKey) == false then
        showSkin = false
    end
    return pic,showSkin
end

function boatSkinVoApi:getTypeIdByIdx(idx)
    local typeMap = {1,2,4,8}
    return typeMap[idx]
end

-- 获取皮肤解锁条件
function boatSkinVoApi:getConditionStr(skin)
    local cfg = self:getSkinCfg(skin)
    local str = nil
    if cfg and (cfg.condition==1 or cfg.condition==2) then
        local params = {}
        if cfg.condition==1 then
            table.insert(params,getlocal("alienArms_ship_name"..self:getTypeIdByIdx(cfg.para1)))
            table.insert(params,cfg.para2)
        else
            table.insert(params,cfg.para1)
        end
        str = getlocal("boatSkin_condition"..cfg.condition,params)
    end
    return str
end

function boatSkinVoApi:loadInfoSkinPlist(fleetKey)
    local plist = "public/boatRace/boatSkin/iconBig/boatSkinInfo_"..fleetKey..".plist"
    local png = "public/boatRace/boatSkin/iconBig/boatSkinInfo_"..fleetKey..".png"
    spriteController:addPlist(plist)
    spriteController:addTexture(png)
    return { plist=plist,png=png }
end

function boatSkinVoApi:loadBattleSkinPlist(fleetKey)
    local plist = "public/boatRace/boatSkin/battle/boatSkinBattle_"..fleetKey..".plist"
    local png = "public/boatRace/boatSkin/battle/boatSkinBattle_"..fleetKey..".png"
    spriteController:addPlist(plist)
    spriteController:addTexture(png)
    return { plist=plist,png=png }
end

-- 使用涂装，刷新显示
function boatSkinVoApi:refreshFleetSkinShow(fleetKey)
    local fleetId = tonumber(RemoveFirstChar(fleetKey))
    local fleetCfg = tankCfg[fleetId]
    if fleetCfg then
        if fleetCfg.isSpecial==1 then
            if tankWarehouseScene then
                tankWarehouseScene:needRefreshFleet(fleetId)
            end
        else
            if portScene then
                portScene:needRefreshFleet(fleetId)
                portScene:initTanks()
            end
        end
    end
end

function boatSkinVoApi:getLastSyncTime()
    return self.lastSyncDataTime
end

-- 展示
function boatSkinVoApi:getSkinForShipNameStr(skinId)
    local skinCfg = boatSkinVoApi:getSkinCfg(skinId)
    local bRet = ""
    if skinCfg and skinCfg.ships then
        for k, v in pairs(skinCfg.ships) do
            if bRet == "" then
                bRet = G_getFleetName(v)
            else
                bRet = bRet .. "," .. G_getFleetName(v)
            end
        end
    end
    return bRet
end
