require "luascript/script/config/gameconfig/armyUniformCfg"
require "luascript/script/game/gamemodel/armyUniform/armyUniformVo"
-- 军装
armyUniformVoApi =
{
    planUnlock = nil, -- 方案解锁标识
    planList = nil, -- 当前各个方案的数据
    planId = 1, -- 当前装备的方案id
    planPowerList = nil, -- 每套方案的总强度
    planMaxPowerId = nil, -- 最强方案id
    
    uniformList = nil, -- 目前拥有的军装列表
    propList = nil, -- 材料道具列表
    lotteryInfo = nil, -- 抽奖信息
    attMarkList = nil, -- 存储8个套装对应十个属性的最高值,方便前端比较数值
    imageId = nil, -- 当前选择的形象
    imageUnlock = nil, -- 形象解锁列表
    suitEffectInfo = nil, -- 当前生效的套装信息
    maxQuality = nil, -- 军装最高品质
    userArmyData = nil, -- 存储所有玩家的军装和形象数据
    upWarAddAttTb = nil, -- 仿生科技，所有战场属性加成，每次刷新模块数据后重新统计，数据不刷新，不会重新统计

    initTime = nil, -- 初始化时间戳
}

-- 清理数据
function armyUniformVoApi:clear()
    self.planUnlock = nil
    self.planList = nil
    self.planId = 1
    self.planPowerList = nil
    self.planMaxPowerId = nil
    
    self.uniformList = nil
    self.propList = nil
    self.lotteryInfo = nil
    self.attMarkList = nil
    self.imageId = nil
    self.imageUnlock = nil
    self.suitEffectInfo = nil
    self.maxQuality = nil
    self.userArmyData = nil
    self.upWarAddAttTb = nil

    self.initTime = nil
end

function armyUniformVoApi:setImageId(imgId)
    self.imageId = imgId
end

function armyUniformVoApi:initData(data)

    self.upWarAddAttTb = nil
    
    if data.sid then
        self.planId = data.sid
    end
    
    if data.suit then
        self.planList = data.suit
    end
    
    if data.store then
        self:initUniformList(data.store)
    end
    
    if data.lockstatus then
        self.planUnlock = data.lockstatus
    end
    
    if data.material then
        self.propList = data.material
    end
    
    if data.lottery then
        self.lotteryInfo = data.lottery
    end
    
    if data.imid then
        self.imageId = data.imid
    end
    
    if data.image then
        self.imageUnlock = data.image
    end

    self.initTime = base.serverTime
end

function armyUniformVoApi:checkIsToday()
    if self.initTime == nil or G_isToday(self.initTime) == false then
        return false
    else
        return true
    end
end

-- 模块初始化
function armyUniformVoApi:requestInit(callBack, checkFlag)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack()
            end
        end
    end
    if checkFlag == true then
        if self:getUniformList() == nil or self:checkIsToday() == false then
            socketHelper:armyUniformInit(requestCallBack)
        else
            if callBack then
                callBack()
            end
        end
    else
        socketHelper:armyUniformInit(requestCallBack)
    end
end

-- 军装穿戴(更换）或卸下
-- act: 1=装备 2=卸下
function armyUniformVoApi:requestUniformEquip(callBack, act, id)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:armyUniformEquip(requestCallBack, self:getPlanId(), act, id)
end

-- 军装 锁定或解锁
function armyUniformVoApi:requestUniformLock(callBack, vo)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack()
            end
        end
    end
    if self:checkUniformLock(vo) == true then
        socketHelper:armyUniformUnLock(requestCallBack, vo.id)
    else
        socketHelper:armyUniformLock(requestCallBack, vo.id)
    end
end

-- 军装扩展 仿生聚能 升级or进阶（不是军装升级）
function armyUniformVoApi:requestUniformUp(callBack, aid, oType)
    if oType == 1 then
        local vo = self:getUniformVo(aid)
        if vo and vo.upLv then
            local upCfg = self:getUpCfg("lvList")[armyUniformVoApi:getUniformPartId(vo)][vo.upLv + 2] -- 下一级
            if upCfg and vo.lv < upCfg.ulv then -- 军装等级不满足需求，无法聚能升级
                G_showTipsDialog(getlocal("armyUniformUp_unlockLv",{upCfg.ulv}))
                do return end
            end
        end
    end
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack(sData.data.reward)
            end
        end
    end
    if oType == 1 then -- 升级
        socketHelper:armyUniformUp_lv(requestCallBack, aid)
    elseif oType == 2 then -- 进阶
        socketHelper:armyUniformUp_adv(requestCallBack, aid)
    elseif oType == 3 then -- 领取围墙奖励
        socketHelper:armyUniformUp_rwd(requestCallBack, aid)
    end
end

-- 军装信息小面板
function armyUniformVoApi:showUniformInfoSD(layerNum, parent, vo, paramsTb)
    require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformInfoSD"
    local td = armyUniformInfoSD:new()
    td:init(layerNum, parent, vo, paramsTb)
end

-- 军装养成 升级+继承
function armyUniformVoApi:showDevelopDialog(layerNum, uKey, tabIdx)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformDevelopDialog"
        local td = armyUniformDevelopDialog:new(uKey, tabIdx)
        local tabStr = {getlocal("armyUniform_developTab1"), getlocal("armyUniform_developTab2")}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabStr, nil, nil, getlocal("armyUniform_develop"), nil, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end
    showDialog()
end

-- 军装选择小面板
function armyUniformVoApi:showUniformSelectSD(layerNum, parent, data)
    require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformSelectSD"
    local td = armyUniformSelectSD:new()
    td:init(layerNum, parent, data)
end

-- 军装库
function armyUniformVoApi:showBagDialog(layerNum, tabIdx)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformBagDialog"
        local td = armyUniformBagDialog:new(tabIdx)
        td.titleSize = G_getLS(20, 16)
        local tabStr = {getlocal("armyUniform_bagTab1"), getlocal("armyUniform_bagTab2"), getlocal("armyUniform_bagTab3"), getlocal("armyUniform_bagTab4")}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabStr, nil, nil, getlocal("armyUniform_title"), nil, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end
    
    -- 刷新军装数据
    local function refreshCallBack()
        showDialog()
    end
    armyUniformVoApi:requestInit(refreshCallBack)
end

-- 军装 抽奖记录
function armyUniformVoApi:showUniformLotteryRecordSD(layerNum, parent)
    local function showDialog(data)
        require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformLotteryRecordSD"
        local td = armyUniformLotteryRecordSD:new()
        td:init(layerNum, parent, data)
    end
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            showDialog(sData.data.log)
        end
    end
    socketHelper:armyUniformGetLog(requestCallBack)
end

-- 军装 图鉴
function armyUniformVoApi:showUniformLotteryDisplaySD(layerNum, parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformLotteryDisplaySD"
        local td = armyUniformLotteryDisplaySD:new()
        td:init(layerNum, parent)
    end
    showDialog()
end

-- 军装 选择形象
function armyUniformVoApi:showUniformSelectImageSD(layerNum, parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformSelectImageSD"
        local td = armyUniformSelectImageSD:new()
        td:init(layerNum, parent)
    end
    showDialog()
end

-- 军装 属性总览
function armyUniformVoApi:showUniformAttributeSD(layerNum, parent)
    require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformAttributeSD"
    local td = armyUniformAttributeSD:new()
    td:init(layerNum, parent)
end

-- 聊天界面 任务信息小面板（显示军装和形象）
function armyUniformVoApi:showUniformChatInfoSD(layerNum, parent, uid, params)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformChatInfoSD"
        local td = armyUniformChatInfoSD:new()
        td:init(layerNum, parent, uid, params)
        return td
    end
    self:requestUserArmyUniformData(showDialog, uid)
end

-- 仿生聚能小界面
function armyUniformVoApi:showUniformUpSD(layerNum, parent, vo)
    if armyUniformVoApi:checkUpOpen() == false then
        do return end
    end
    if vo and vo.lv < self:getUpCfg("armyopen") then
        G_showTipsDialog(getlocal("armyUniformUp_unlockLv",{self:getUpCfg("armyopen")}))
        do return end
    end
    require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformUpSD"
    local td = armyUniformUpSD:new()
    local initData = {layerNum = layerNum, parent = parent, titleStr = getlocal("armyUniformUp_title"), width = 550, height = 650, aumVo = vo, jpgBg = true}
    td:init(initData)
end

-- 仿生聚能领奖（基地围墙）小界面
function armyUniformVoApi:showUniformUpRewardSD(layerNum, parent, wallId)
    if armyUniformVoApi:checkUpOpen() == false then
        do return end
    end
    require "luascript/script/game/scene/gamedialog/armyUniform/armyUniformUpRewardSD"
    local td = armyUniformUpRewardSD:new()
    local initData = {layerNum = layerNum, parent = parent, width = 640, height = 616, wallId = wallId, bkg = "newUI_bkg9.png", bkgRect = CCRect(9, 9, 2, 2)}
    td:init(initData)
end

-- 活动是否开启
function armyUniformVoApi:checkOpen(showTips)
    if base.armyUniformSwitch ~= 1 then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("not_open"), 28)
        end
        return false
    end
    if playerVoApi:getPlayerLevel() < armyUniformVoApi:getConfig()["openLv"] then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tactical_lvNotEnought", {armyUniformVoApi:getConfig()["openLv"]}), 28)
        end
        return false
    end
    return true
end

function armyUniformVoApi:getConfig(key)
    if key then
        return armyUniformCfg[key]
    else
        return armyUniformCfg
    end
end

-- 军装配置
function armyUniformVoApi:getUniformCfg(key)
    if key then
        return self:getConfig("uniformList")[key]
    else
        return self:getConfig("uniformList")
    end
end

-- 军装等级配置
function armyUniformVoApi:getUniformLvCfg(lv)
    if lv then
        return self:getConfig("lvUpList")[lv]
    else
        return self:getConfig("lvUpList")
    end
end

function armyUniformVoApi:setPlanUnlock(id)
    self.planUnlock[id] = 1
end

function armyUniformVoApi:checkPlanUnlock(id)
    if self.planUnlock and self.planUnlock[id] == 1 then
        return self.planUnlock[id]
    else
        return 99 -- 防止重复
    end
end

-- 预设方案名字和解锁状态列表
function armyUniformVoApi:getPlanNameUnlockList()
    local nameList, unlockList = {}, {}
    local num = self:getConfig("suitNums")
    for k = 1, num do
        local unlock = self:checkPlanUnlock(k)
        local nameStr = ""
        if unlock == 1 then
            nameStr = getlocal("armyUniform_planName", {k})
            if G_checkIsSameNumber(self:getPlanMaxPowerId(), k) == true then
                nameStr = nameStr .. getlocal("armyUniform_powerMax")
            end
        else
            nameStr = getlocal("armyUniform_unlock", {getlocal("armyUniform_planName", {k})})
        end
        table.insert(nameList, nameStr)
        table.insert(unlockList, unlock)
    end
    return nameList, unlockList
end

function armyUniformVoApi:setPlanId(id)
    self.planId = id
end

-- 获取当前选择的预选方案（每个人可以设置几套预选方案，方便快速更换）
function armyUniformVoApi:getPlanId()
    return self.planId
end

-- 获取品质对应的背景颜色
function armyUniformVoApi:getIconBgByColor(cfg, showType)
    if showType == 3 and cfg.position < 7 then
        return "aum_equipBg" .. (cfg.position < 7 and 1 or 2)..cfg.quality..".png"
    else
        return "aum_iconBg_"..cfg.quality..".png"
    end
end

-- 预设方案列表
function armyUniformVoApi:getPlanList()
    return self.planList
end

-- 根据预设方案id和装备位找到军装key
function armyUniformVoApi:getUniformKeyByPlanAndIndex(plan, idx)
    local list = self:getPlanList()
    local retData
    if list and list[plan] and list[plan][idx] then
        retData = list[plan][idx]
    end
    return retData
end

-- 当前拥有的所有军装
function armyUniformVoApi:getUniformList()
    return self.uniformList
end

-- 获取军装的数据结构
function armyUniformVoApi:getUniformVo(id)
    if self:getUniformList() then
        return self:getUniformList()[id]
    end
end

-- 获取军装名称字符串
function armyUniformVoApi:getUniformNameStr(vo, showMaxLv)
    local cfg = self:getUniformCfg(vo.key)
    if cfg.name then
        local str = getlocal("armyUniform_name_"..cfg.name)
        if vo.lv then
            str = str .. " " .. G_LV() .. vo.lv
            if showMaxLv == true then
                str = str .. "/" .. G_LV() .. armyUniformVoApi:getUniformMaxLv(vo)  
            end
        end
        return str
    else
        return getlocal("alliance_info_content")
    end
end

-- 此军装是否已锁
function armyUniformVoApi:checkUniformLock(vo)
    if vo.isLock == 1 then
        return true
    else
        return false
    end
end

function armyUniformVoApi:getIconSp(vo, paramTb)
    
    if vo == nil then
        do return end
    end
    
    local cfg = self:getUniformCfg(vo.key)
    
    local params = paramTb or {}
    
    local function clickIcon()
        local showFlag = true
        if params.checkTvScroll then
            showFlag = params.checkTvScroll()
        end
        if showFlag == true then
            self:showUniformInfoSD(params.layerNum, params.parent, vo, {showType = params.showType})
        end
    end
    
    local iconSp
    if params.touch or params.layerNum then
        iconSp = LuaCCSprite:createWithSpriteFrameName("aum_icon_"..cfg.suitType.."_"..cfg.position..".png", params.touch or clickIcon)
    else
        iconSp = CCSprite:createWithSpriteFrameName("aum_icon_"..cfg.suitType.."_"..cfg.position..".png")
    end
    
    local iconWidth = iconSp:getContentSize().width
    local iconHeight = iconSp:getContentSize().height
    
    local iconBg
    if params.bg then
        iconBg = LuaCCSprite:createWithSpriteFrameName(self:getIconBgByColor(cfg, params.showType), params.touch or clickIcon)
        iconBg:setPosition(iconWidth / 2, iconHeight / 2)
        if params.layerNum then
            iconSp:setTouchPriority(-(params.layerNum - 2) * 20 - 3)
        end
        iconSp:addChild(iconBg, -1)
        
        -- 套装
        local suitIconSp = self:getSuitIcon(cfg.suitType)
        suitIconSp:setAnchorPoint(ccp(1, 0))
        suitIconSp:setPosition(iconBg:getContentSize().width, 0)
        suitIconSp:setScale(40 / suitIconSp:getContentSize().height)
        iconBg:addChild(suitIconSp)
        
        if cfg.quality == 4 then -- 橙色军装显示边框特效
            local effectSp = CCSprite:createWithSpriteFrameName("aum_iconLight_"..cfg.quality.."_1.png")
            effectSp:setAnchorPoint(ccp(0.5, 0.5))
            effectSp:setPosition(iconWidth / 2, iconHeight / 2)
            if params.showType == 3 and cfg.position ~= 7 then
                local effectWidth = iconBg:getContentSize().width + 50
                local effectHeight = iconBg:getContentSize().height + 60
                effectSp:setScaleX(effectWidth / effectSp:getContentSize().width)
                effectSp:setScaleY(effectHeight / effectSp:getContentSize().height)
            end
            iconSp:addChild(effectSp, 1)
            G_setBlendFunc(effectSp, GL_SRC_ALPHA, GL_ONE)
            
            local effectAction = G_getImageSequenceAnimate("aum_iconLight_"..cfg.quality.."_", 1, 10, 0.07, true)
            effectSp:runAction(effectAction)
        end
        
        -- 0是纯展示，不显示个人数据相关的信息
        if params.showType ~= 0 then
            
            -- 是否已上锁
            if params.noLock == nil then
                local lockSp = CCSprite:createWithSpriteFrameName("seMaster_lock.png")
                lockSp:setAnchorPoint(ccp(1, 1))
                lockSp:setScale(0.5)
                lockSp:setTag(33)
                lockSp:setVisible(self:checkUniformLock(vo))
                if params.showType == 3 then
                    if cfg.position == 7 then
                        lockSp:setPosition(iconSp:getContentSize().width - 5, iconSp:getContentSize().height - 7)
                    else
                        lockSp:setPosition(iconSp:getContentSize().width - 39, iconSp:getContentSize().height + 2)
                    end
                    iconSp:addChild(lockSp)
                else
                    lockSp:setPosition(iconBg:getContentSize().width - 13, iconBg:getContentSize().height - 12)
                    iconBg:addChild(lockSp)
                end
            end
            
            -- 是否已穿戴
            local equipPos = self:getEquipPlanList(vo.id)
            if equipPos and params.showType ~= 3 then
                local equipPosLb = GetTTFLabelWrap(getlocal("armyUniform_equipStatus"), G_getLS(19, 15), CCSizeMake(iconBg:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
                equipPosLb:setAnchorPoint(ccp(0, 1))
                equipPosLb:setPosition(5, iconBg:getContentSize().height - 5)
                iconBg:addChild(equipPosLb)
            else
                if params.lv then
                    local lvLb = GetTTFLabel(G_LV() .. vo.lv, 18)
                    lvLb:setAnchorPoint(ccp(0, 1))
                    lvLb:setPosition(5, iconBg:getContentSize().height - 5)
                    iconBg:addChild(lvLb)
                end
            end
            
            -- 属性标识
            if vo.randAtt and type(vo.randAtt) == "table" and params.showType ~= 3 then
                local maxMarkId = nil
                local maxMarkAttIdx = nil
                for k, v in pairs(vo.randAtt) do
                    local markId = self:getRandAttMarkId(cfg.position, v[1], v[2])
                    if markId > 0 then
                        if maxMarkId == nil then
                            maxMarkId = markId
                            maxMarkAttIdx = k
                        elseif markId > maxMarkId then
                            maxMarkId = markId
                            maxMarkAttIdx = k
                        end
                    end
                end
                if maxMarkAttIdx then
                    local markSp = self:getRandAttMarkSp(cfg.position, vo.randAtt[maxMarkAttIdx][1], vo.randAtt[maxMarkAttIdx][2])
                    if markSp then
                        markSp:setAnchorPoint(ccp(0, 0))
                        markSp:setPosition(5, 5)
                        iconBg:addChild(markSp, 2)
                    end
                end
            end
        end

        if vo and vo.upAdv and vo.upAdv > 0 then -- 仿生聚能 进阶
            local xTb = G_getIconSequencePosx(2,15,G_getW(iconBg)/2,vo.upAdv)
            for i = 1, vo.upAdv, 1 do
                G_addSp(iconBg, ccp(xTb[i],2), "aum_up_bluePoint.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})
            end
        end
    end
    
    return iconSp, iconBg
end

-- 获取套装强度
function armyUniformVoApi:getUniformPower(vo, noFormat)
    local power = 0
    if vo then
        local cfg = self:getUniformCfg(vo.key)
        local lvParam = 1
        if vo.lv then
            lvParam = self:getUniformLvCfg(vo.lv).lvParam
        end
        power = cfg.initQdParam * lvParam
        if vo.randAtt then
            for k, v in pairs(vo.randAtt) do
                local attCfg = self:getRandAttCfg(v[1])
                power = power + attCfg.initQdParam * v[2]
            end
        end
        if self:checkUpOpen() then
            if vo.upLv and vo.upLv > 0 then
                local upCfg = self:getUpCfg("lvList")[cfg.position][vo.upLv + 1]
                if upCfg then
                    power = power + upCfg.str or 0
                end
            end
            if vo.upAdv and vo.upAdv > 0 then
                local upCfg = self:getUpCfg("ranklist")[cfg.position][vo.upAdv]
                if upCfg then
                    power = power + upCfg.str or 0
                end
            end
        end
        power = math.ceil(power)
    end
    if noFormat == nil then
        return FormatNumber(power)
    else
        return power
    end
end

-- 获取部位名字(套装的哪个部位)
function armyUniformVoApi:getPartName(id)
    return getlocal("armyUniform_part_"..id)
end

-- 获取部位icon
function armyUniformVoApi:getPartIcon(id)
    local iconSp = CCSprite:createWithSpriteFrameName("elite_skill_s14.png")
    return iconSp
end

-- 获取套装名字
function armyUniformVoApi:getSuitName(id)
    return getlocal("armyUniform_suit_"..id)
end

-- 获取套装icon
function armyUniformVoApi:getSuitIcon(id)
    local iconSp = CCSprite:createWithSpriteFrameName("aum_suitIcon_"..id..".png")
    return iconSp
end

-- 获取套装iconBg
function armyUniformVoApi:getSuitIconBg(id)
    local iconSp = CCSprite:createWithSpriteFrameName("aum_suitBg_"..id..".png")
    return iconSp
end

-- 获取军装的随机属性条数
function armyUniformVoApi:getUniformRandAttNum(vo)
    return self:getUniformCfg(vo.key)["radomAttrNums"]
end

-- 获取军装的随机属性条数（加上军装制造技术的buff）
function armyUniformVoApi:getRandAttNumWithBuff(key)
    local uniformCfg = self:getUniformCfg(key)
    local attNum = uniformCfg.radomAttrNums

    -- 军装制造技术的buff
    local b1Cfg = armyUniformTechVoApi:getConfig("skillList")["b1"]
    -- local activeFlag, bData = armyUniformTechVoApi:checkBuffActive("b1")
    if armyUniformTechVoApi:checkSwitchOpen() == true and uniformCfg.quality >= b1Cfg.quality then
        attNum = attNum + b1Cfg.addAttrNums
    end

    return attNum
end

-- 该涂装是否有随机属性
function armyUniformVoApi:checkHasRandomAtt(vo)
    if vo.randAtt == 0 then
        return 0
    else
        if vo.randAtt == nil then
            return self:getRandAttNumWithBuff(vo.key)
        else
            return #vo.randAtt
        end
    end
end

-- 格式化数值
function armyUniformVoApi:formatValue(value, attCfg)
    if attCfg.paramType == 1 then
        return (value * 100) .. "%"
    else
        return value
    end
end

function armyUniformVoApi:formatAttUp(shipType, attType, attValue, cfg, noValue)
    -- print("formatAttUp", shipType, attType, attValue, cfg.key)
    if attType and attValue then
        local str = ""
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            str = " "
        end
        return getlocal("armyUniform_shipType"..shipType)..str..getlocal("property_"..attType), "+"..self:formatValue(attValue, cfg)
    else
        if cfg.skillType then
            local value1 = cfg.skillParam
            local value2 = cfg.param
            if cfg.skillParamType[1] == 1 then
                value1 = value1 * 100
                value1 = value1 .. "%"
            end
            if value2 and cfg.skillParamType[2] == 1 then
                value2 = value2 * 100
            end
            if noValue == true then
                return getlocal("armyUniform_skillDesc_"..cfg.skillType, {"", value2}), value1
            else
                if cfg.skillParamType[1] == 1 then
                    value1 = value1 .. "%"
                end
                return getlocal("armyUniform_skillDesc_"..cfg.skillType, {value1, value2})
            end
        end
    end
end

-- 获取固定属性
function armyUniformVoApi:getFixAttUp(vo, formatFlag)
    local cfg = self:getUniformCfg(vo.key)
    local maxLv = armyUniformVoApi:getUniformMaxLv(vo) -- 等级上限
    local showLv = 1
    if vo.lv then
        showLv = math.min(maxLv, vo.lv) 
    end
    local lvCfg = self:getUniformLvCfg(showLv or 1)
    local attValue = cfg.initAttrParam * lvCfg.lvParam
    if self:checkUpOpen() == true then
        local upAddValue = armyUniformVoApi:getUpFixAttValue(vo)
        if upAddValue then
            attValue = attValue + upAddValue
        end
    end
    if cfg then
        if formatFlag == true then
            return self:formatAttUp(cfg.shipType, cfg.attrType, attValue, cfg)
        else
            return cfg.shipType, cfg.attrType, attValue
        end
    end
end

-- 获取随机属性配置
function armyUniformVoApi:getRandAttCfg(key)
    return self:getConfig("randomAttrList")[key]
end

-- 获取随机属性
-- vo:军装vo
function armyUniformVoApi:getRandAttUp(key, value, formatFlag, vo)
    local cfg = armyUniformVoApi:getRandAttCfg(key)
    local showValue = 0
    local addValue = 0
    if vo and vo.key then -- 有军装vo数据，计算军装制作技术buff加成
        local cfg = self:getUniformCfg(vo.key)
        if cfg.quality == 4 then -- 橙色军装的所有属性都享受制作技术buff-b4的加成，之前是只有橙色词条才可以享受，由于后端写的是根据军装品质来判断的，所以这里改成根据军装品质判断
            local activeFlag, bData = armyUniformTechVoApi:checkBuffActive("b4")
            if activeFlag == true then
                addValue = value * bData.cfg.value1
            end
        end
    end
    showValue = value + addValue

    if cfg then
        if formatFlag == true then
            return self:formatAttUp(cfg.shipType, cfg.attrType, showValue, cfg)
        else
            return cfg.shipType, cfg.attrType, showValue
        end
    end
end

-- 套装配置
function armyUniformVoApi:getSuitCfg(suitId)
    if suitId then
        return self:getConfig("suitList")[suitId]
    else
        return self:getConfig("suitList")
    end
end

-- 获取套装需要件数  第一个buff需要2件  第二个buff需要4件  第三个buff需要6件
function armyUniformVoApi:getSuitNeedStr(idx)
    local suitNum = idx * 2
    if idx == 4 then
        suitNum = 7
    end
    return getlocal("armyUniform_suitNeed", {suitNum})
end

-- 根据品质获取对应套装属性
function armyUniformVoApi:getSuitCfgByQuality(suitId, num, color)
    local suitCfg
    local suitCfgTb = self:getSuitCfg(suitId)[num]
    for k, v in pairs(suitCfgTb) do
        if color == v.needQuality then
            suitCfg = v
            do break end
        end
    end

    return suitCfg
end

-- 获取套装属性
-- num=1,2,3,4对应2，4，6，7件
function armyUniformVoApi:getSuitAtt(suitId, num, color, formatFlag, noValue)
    local suitCfg = self:getSuitCfgByQuality(suitId, num, color)
    if suitCfg then
        if formatFlag == true then
            if suitCfg.skillType then
                return self:formatAttUp(suitCfg.shipType, nil, nil, suitCfg, noValue)
            else
                return self:formatAttUp(suitCfg.shipType, suitCfg.attrType, suitCfg.attrParam, suitCfg)
            end
        else
            return suitCfg.shipType, suitCfg.attrType, suitCfg.attrParam
        end
    end
end

function armyUniformVoApi:getUniformMaxLv(vo)
    local cfg = self:getUniformCfg(vo.key)
    return self:getLvLimitByQuality(cfg.quality, vo)
end

-- 获取某种品质军装的等级上限
function armyUniformVoApi:getLvLimitByQuality(quality, vo)
    local colorCfg = self:getConfig("qualityUpList")[quality]
    local lvLimit = colorCfg.maxLvLimit
    -- 军装制作技术
    if armyUniformTechVoApi:checkOpen(false) == true then
        local skillData = armyUniformTechVoApi:getSkillData("b3")
        local addLv = 0
        local bCfg = skillData.cfg
        if skillData.unlock == true and quality >= bCfg.quality then
            addLv = bCfg.value1
        end
        lvLimit = lvLimit + addLv
    end
    -- 仿生聚能
    if self:checkUpOpen() == true then
        local addMaxLv = self:getUpLvLimit(vo)
        if addMaxLv and addMaxLv > 0 then
            lvLimit = lvLimit + addMaxLv
        end
    end
    return lvLimit
end

-- 军装当前等级状态
function armyUniformVoApi:getUniformLvStatus(vo)
    local uCfg = self:getUniformCfg(vo.key)
    local cCfg = self:getConfig("qualityUpList")
    local maxLv = cCfg[#cCfg].maxLvLimit
    
    -- 橙色军装才生效
    if uCfg.quality >= 4 then
        -- 军装制造技术的效果
        if armyUniformTechVoApi:checkOpen(false) == true then
            local skillData = armyUniformTechVoApi:getSkillData("b3")
            local bCfg = skillData.cfg
            if skillData.unlock == true and skillData.skillValue and skillData.skillValue > 0 then
                maxLv = maxLv + skillData.skillValue
            end
        end

        -- 仿生聚能
        if self:checkUpOpen() == true then
            local addMaxLv = self:getUpLvLimit(vo)
            if addMaxLv and addMaxLv > 0 then
                maxLv = maxLv + addMaxLv
            end
        end
    end

    if vo.lv >= maxLv then
        return 2 -- 满级了
    end
    if vo.lv >= armyUniformVoApi:getUniformMaxLv(vo) then
        return 1 -- 需要升阶
    end
    return 0
end

-- 获取军装的部位id
function armyUniformVoApi:getUniformPartId(vo)
    local cfg = self:getUniformCfg(vo.key)
    return cfg.position
end

-- 获取可选择装备的军装列表
-- exceptKey:排除哪一件军装
function armyUniformVoApi:getCanSelectUniformList(partId, exceptId)
    local list = {}
    for k, v in pairs(self:getUniformList()) do
        local cfg = self:getUniformCfg(v.key)
        if cfg and G_checkIsSameNumber(cfg.position, partId) == true and G_checkIsSameString(v.id, exceptId) == false then
            list[v.id] = v
        end
    end
    return self:sortUniformList(list)
end

-- 获取模块材料道具配置
function armyUniformVoApi:getPropCfg(key)
    return self:getConfig("propList")[key]
end

-- 获取品质名字
function armyUniformVoApi:getColorStr(color)
    return getlocal("serverCompetition_ship_color_"..color)
end

-- 军装筛选列表
function armyUniformVoApi:getUniformByClass(classTb, exceptId)
    local bRet = G_clone(self:getUniformList())
    -- 筛选顺序 5=属性 4=套装 3=品质 2=部位 1=穿戴
    local ts1 = G_getCurDeviceMillTime()
    for idx = 5, 1, -1 do
        local class = classTb[idx] -- class大于0代表此分类已选择
        if class and class > 0 then
            local list = {}
            for k, v in pairs(bRet) do
                local cfg = self:getUniformCfg(v.key)
                if idx == 4 and cfg.suitType == class then
                    list[k] = v
                elseif idx == 3 and cfg.quality == class then
                    list[k] = v
                elseif idx == 2 and cfg.position == class then
                    list[k] = v
                elseif idx == 1 then
                    if class == 1 and self:getEquipPlanList(k) ~= nil then
                        list[k] = v
                    elseif class == 2 and self:getEquipPlanList(k) == nil then
                        list[k] = v
                    end
                elseif idx == 5 and v.randAtt then
                    for kk, vv in pairs(v.randAtt) do
                        local attCfg = self:getRandAttCfg(vv[1])
                        if self:getConfig("attrIdxMap")[attCfg.attrType] == class then
                            list[k] = v
                            do break end
                        end
                    end
                end
            end
            bRet = list
        end
    end
    if exceptId then
        bRet[exceptId] = nil
    end
    local ts2 = G_getCurDeviceMillTime()
    if (ts2 - ts1) > 1 then
        print("军装显示 筛选算法耗费时间(毫秒)", ts2 - ts1, ts1, ts2)
    end
    return self:sortUniformList(bRet)
end

-- 军装列表排序
function armyUniformVoApi:sortUniformList(list)
    local bRet = {}
    for k, v in pairs(list) do
        table.insert(bRet, v)
    end
    local function sortFunc(a, b)
        if not a or not b then
            return false
        end
        local aEquip = self:getEquipPlanList(a.id)
        local bEquip = self:getEquipPlanList(b.id)
        if (aEquip == nil and bEquip == nil) or (aEquip ~= nil and bEquip ~= nil) then -- 穿戴
            local aCfg = self:getUniformCfg(a.key)
            local bCfg = self:getUniformCfg(b.key)
            if aCfg.quality == bCfg.quality then -- 品质
                if a.lv == b.lv then
                    if aCfg.suitType == bCfg.suitType then
                        return aCfg.position < bCfg.position
                    else
                        return aCfg.suitType < bCfg.suitType
                    end
                else
                    return a.lv > b.lv
                end
            else
                return aCfg.quality > bCfg.quality
            end
        else
            if aEquip ~= nil then
                return true
            else
                return false
            end
        end
    end
    local ts1 = G_getCurDeviceMillTime()
    table.sort(bRet, sortFunc)
    local ts2 = G_getCurDeviceMillTime()
    -- print("军装显示 排序算法耗费时间(毫秒)", ts2 - ts1, ts1, ts2)
    return bRet
end

-- 初始化所有军装
function armyUniformVoApi:initUniformList(list)
    self.uniformList = {}
    self.attMarkList = {}
    for k, v in pairs(list) do
        local vo = armyUniformVo:new()
        vo:initWithData(k, v)
        self.uniformList[k] = vo
        self:refreshAttMarkList(vo)
    end
    -- 初始化每件军装的装备位置
    self:initEquipPlanList()
    -- 初始化套装生效的数据
    self.suitEffectInfo = nil
    self:getSuitEffectInfo()
    -- 计算每套方案的总强度，找出最强套装
    self:initAllPlanPower()
end

-- 存储军装对应的装备位
function armyUniformVoApi:addEquipPlanList(id, planId, pos)
    local vo = self:getUniformVo(id)
    vo:setEquipPos(planId, pos)
end

-- 取出军装对应的装备位
function armyUniformVoApi:getEquipPlanList(id, planId)
    local vo = self:getUniformVo(id)
    if vo and vo.equipPos then
        if planId then
            return vo.equipPos[planId]
        else
            return vo.equipPos
        end
    end
end

-- 前端整理出军装的装备位，方便以后查数据
function armyUniformVoApi:initEquipPlanList()
    for pid, plan in pairs(self:getPlanList()) do
        for idx, id in pairs(plan) do
            if id ~= 0 then
                self:addEquipPlanList(id, pid, idx)
            end
        end
    end
end

-- 获取拥有的材料道具列表
function armyUniformVoApi:getPropList(key)
    if self.propList == nil then
        return 0
    end
    if key then
        return self.propList[key] or 0
    else
        return self.propList
    end
end

-- 更新道具数量
function armyUniformVoApi:addPropByKey(key, addValue)
    if self.propList == nil then
        do return end
    end
    if key and addValue then
        local subKey = string.sub(key,1,1)
        if subKey == "p" then
            local oldNum = self.propList[key] or 0
            self.propList[key] = oldNum + addValue
        end
    end
end

-- 材料道具列表格式化
function armyUniformVoApi:formatPropList()
    local list = self:getPropList()
    local bRet = {}
    bRet.aum = {}
    for k, v in pairs(list) do
        if v > 0 then
            local cfg = self:getPropCfg(k)
            local vo = {}
            vo[k] = v
            vo["index"] = cfg.index
            table.insert(bRet.aum, vo)
        end
    end

    -- 军装制造技术相关道具
    if armyUniformTechVoApi:checkSwitchOpen() == true then
        bRet.uniformTech={}
        local auTechProp = armyUniformTechVoApi:getConfig("propList")
        for i = 1, #auTechProp, 1 do
            local pcfg = auTechProp[i]
            local pid = "p"..pcfg.pid
            local ownNum = armyUniformTechVoApi:getItemNum(pid)
            if ownNum > 0 then
                local pData = {}
                pData[pid]=ownNum-- 拥有数量
                pData["index"] = pcfg.index
                table.insert(bRet.uniformTech, pData)
            end
        end
    end

    bRet = FormatItem(bRet, nil, true)
    return bRet
end

-- 套装属性加前缀 "几件：""
function armyUniformVoApi:formatSuitStr(num, nameStr, valueStr)
    local str = self:getSuitNeedStr(num) .. getlocal("armyUniform_maohao") .. nameStr
    if valueStr then
        str = str .. valueStr
    end
    return str
end

-- 获取套装信息文字的高度
function armyUniformVoApi:getSuitInfoStrHeight(suitId, lbWidth)
    local height = 10
    local suitCfg = self:getSuitCfg(suitId)
    for k, v in pairs(suitCfg) do
        local showQuality = 1
        if k == 4 then
            showQuality = 3
        end
        local nameStr = self:getSuitAtt(suitId, k, showQuality, true)
        local label = GetTTFLabelWrap(nameStr, G_getLS(20, 16), CCSizeMake(lbWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        height = height + label:getContentSize().height + 5
        height = height + 24 + 10
    end
    return height
end

function armyUniformVoApi:getDecomposeGet(idList)
    local bRet = {}
    for k, v in pairs(idList) do
        local vo = self:getUniformVo(v)
        if vo then
            local cfg = self:getUniformCfg(vo.key)
            -- 分解必得的经验
            local exp = FormatItem(cfg.composeGet)
            exp = exp[1]
            exp.num = exp.num + armyUniformVoApi:getUniformLvCfg(vo.lv)["composeExp"]
            if bRet[exp.key] == nil then
                bRet[exp.key] = exp.num
            else
                bRet[exp.key] = bRet[exp.key] + exp.num
            end
            local poolCfg = self:getConfig(cfg.composePool)
            local poolRwd = FormatItem(poolCfg)
            for kk, vv in pairs(poolRwd) do
                bRet[vv.key] = 0
            end
            if self:checkUpOpen() then
                if vo.upLv and vo.upLv > 0 then -- 仿生聚能 等级
                    local cfg = self:getUpCfg("lvList")[cfg.position][vo.upLv + 1]
                    if cfg and cfg.sale then
                        local tmp = FormatItem(cfg.sale, nil, true)
                        for kk, vv in pairs(tmp) do
                            if bRet[vv.key] == nil then
                                bRet[vv.key] = vv.num
                            else
                                bRet[vv.key] = bRet[vv.key] + vv.num
                            end
                        end
                    end
                end
                if vo.upAdv and vo.upAdv > 0 then -- 仿生聚能 阶级
                    local cfg = self:getUpCfg("ranklist")[cfg.position][vo.upAdv]
                    if cfg and cfg.sale then
                        local tmp = FormatItem(cfg.sale, nil, true)
                        for kk, vv in pairs(tmp) do
                            if bRet[vv.key] == nil then
                                bRet[vv.key] = vv.num
                            else
                                bRet[vv.key] = bRet[vv.key] + vv.num
                            end
                        end
                    end
                end
            end
        end
    end
    bRet = {aum = bRet}
    bRet = FormatItem(bRet)
    return bRet
end

-- 获取某些品质的军装
-- colorTb 下标即为color 0=未选择 1=选择
function armyUniformVoApi:getUniformByColor(colorTb)
    local bRet = {}
    for k, v in pairs(self:getUniformList()) do
        local cfg = self:getUniformCfg(v.key)
        if colorTb[cfg.quality] == 1 and v.isLock ~= 1 and v.equipPos == nil then
            table.insert(bRet, v.id)
        end
    end
    return bRet
end

-- 分解 id为空则为批量分解
function armyUniformVoApi:decomposeHandler(layerNum, id, parent)
    local function showRewardDialog(rewardTb, colorTb)
        local function decomposeFunc()
            local function requestCallBack(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    if sData.data.reward then
                        G_showRewardTip(FormatItem(sData.data.reward), true)
                    end
                    eventDispatcher:dispatchEvent("armyUniform.bag.refresh")
                    eventDispatcher:dispatchEvent("armyUniform.prop.refresh")
                end
            end
            socketHelper:armyUniformDecompose(requestCallBack, id, colorTb)
        end
        local btnTb = {}
        btnTb.handler = decomposeFunc
        btnTb.name = getlocal("decompose")
        G_showRewardSmallDialog2(layerNum, rewardTb, {btnTb}, getlocal("armyUniform_decompose"), nil, getlocal("armyUniform_decomposePrompt"), 420, {armyUniformFlag = 1})
    end
    if id then
        local getTb = self:getDecomposeGet({id})
        showRewardDialog(getTb)
    else
        local function confirmCallBack(selectTb)
            local tb = self:getUniformByColor(selectTb)
            if SizeOfTable(tb) <= 0 then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyUniform_decomposePrompt3"), 28)
                do return end
            end
            local getTb = self:getDecomposeGet(tb)
            local color = {}
            for k, v in pairs(selectTb) do
                if v == 1 then
                    table.insert(color, k)
                end
            end
            showRewardDialog(getTb, color)
        end
        G_decomposeSelectColorSD(layerNum, parent, confirmCallBack, #self:getConfig("qualityUpList"), "armyUniform_colorName", G_AccessoryColorTb)
    end
end

-- 跨天重置抽奖参数
function armyUniformVoApi:resetLotteryNum()
    self.lotteryInfo = nil
end

-- 当前累积的抽奖次数
function armyUniformVoApi:getLotteryTimes()
    local num = 0
    if self.lotteryInfo then
        num = self.lotteryInfo.n or 0
    end
    return num
end

-- 当前可开宝箱的次数
function armyUniformVoApi:getCanBoxTimes()
    local num = 0
    if self.lotteryInfo then
        num = self.lotteryInfo.bp or 0
    end
    return num
end

-- 免费抽奖已经抽完的次数
function armyUniformVoApi:getFreeLotteryNum()
    local num = 0
    if self.lotteryInfo then
        num = self.lotteryInfo.f or 0
    end
    return num
end

-- 上一次免费抽奖的时间戳
function armyUniformVoApi:getLastFreeLotteryTime()
    local time = 0
    if self.lotteryInfo then
        time = self.lotteryInfo.lt or 0
    end
    return time
end

-- 免费的cd倒计时
function armyUniformVoApi:getLotteryFreeStr()
    local times = self:getConfig("dailyFree") - self:getFreeLotteryNum()
    local leftTime = self:getLastFreeLotteryTime() + self:getConfig("drawFreeTime") - base.serverTime
    local str = ""
    local btnStr = getlocal("armyUniform_lotteryBtn", {1})
    local isFree = 0
    if times > 0 and leftTime > 0 then
        str = getlocal("adjutant_get_cd", {GetTimeStrForFleetSlot(leftTime)})
    else
        str = getlocal("adjutant_get_free", {times, self:getConfig("dailyFree")})
        if times > 0 then
            btnStr = getlocal("daily_lotto_tip_2")
        end
    end
    if times > 0 and leftTime <= 0 then
        isFree = 1
    end
    return str, btnStr, isFree
end

-- 获取抽奖宝箱的参数
function armyUniformVoApi:getLotteryBoxTimes()
    local boxNeedNum = self:getConfig("boxNeedNums")
    local lotteryNum = self:getLotteryTimes()
    local canBoxNum = self:getCanBoxTimes() * boxNeedNum
    return lotteryNum + canBoxNum, boxNeedNum
end

-- 获取抽奖道具数量
function armyUniformVoApi:getLotteryPropNum()
    local item = FormatItem(self:getConfig("needProp"))
    item = item[1]
    return self:getPropList(item.key)
end

-- 道具不足，钻石补足数量
function armyUniformVoApi:getLotteryCost(num)
    return self:getConfig("cost") * num
end

-- 当前拥有的军装数量
function armyUniformVoApi:getUniformNum()
    return SizeOfTable(self:getUniformList()), armyUniformVoApi:getConfig("limit")
end

-- 军装图鉴列表,按颜色取
function armyUniformVoApi:getUniformForBook(color)
    local bRet = self:getUniformCfg()
    local list = {}
    for k, v in pairs(bRet) do
        if v.quality == color then
            list[k] = {key = v.uid}
        end
    end
    return self:sortUniformList(list)
end

-- 获取军装继承所需道具
function armyUniformVoApi:getInheritCostProp()
    local cfg = self:getConfig("replaceNeedList")
    local bRet = {}
    for k, v in pairs(cfg) do
        local item = FormatItem(v.needProp)[1]
        table.insert(bRet, item)
    end
    return bRet
end

-- 获取锁定展示图片名
function armyUniformVoApi:getLockPic(flag)
    if flag == true then
        return "aum_lockBtn_1.png"
    else
        return "aum_lockBtn_2.png"
    end
end

-- 获取随机属性的标识id 1=完美 2=最高
function armyUniformVoApi:getRandAttMarkId(posId, rid, value)
    local attCfg = self:getRandAttCfg(rid)
    if value >= attCfg.randomParam[#attCfg.randomParam] then
        return 2 -- 完美
    end
    if posId then
        local pos = tostring(posId)
        local sType = tostring(attCfg.shipType)
        if self.attMarkList[pos] and self.attMarkList[pos][sType] then
            if self.attMarkList[pos][sType][attCfg.attrType] == value then
                return 1 -- 最高
            end
        end
    end
    return 0
end

-- 初始化7(部位)*12(船类型)*10(属性)种属性的当前拥有的最高值
function armyUniformVoApi:refreshAttMarkList(vo)
    local uniformCfg = self:getUniformCfg(vo.key)
    local pos = tostring(uniformCfg.position)
    -- 分部位
    if self.attMarkList[pos] == nil then
        self.attMarkList[pos] = {}
    end
    if vo.randAtt and vo.randAtt ~= 0 then
        for k, v in pairs(vo.randAtt) do
            local attCfg = self:getRandAttCfg(v[1])
            local sType = tostring(attCfg.shipType)
            -- 分船
            if self.attMarkList[pos][sType] == nil then
                self.attMarkList[pos][sType] = {}
            end
            if self.attMarkList[pos][sType][attCfg.attrType] == nil then
                self.attMarkList[pos][sType][attCfg.attrType] = v[2]
            else
                if self.attMarkList[pos][sType][attCfg.attrType] < v[2] then
                    self.attMarkList[pos][sType][attCfg.attrType] = v[2]
                end
            end
        end
    end
end

-- 获取随机属性的标识
function armyUniformVoApi:getRandAttMarkSp(posId, rid, value)
    local markId = self:getRandAttMarkId(posId, rid, value)
    local attColorBg
    if markId > 0 then
        attColorBg = CCSprite:createWithSpriteFrameName("aum_attColorBg"..markId..".png")
        
        local attColorLb = GetTTFLabelWrap(getlocal("armyUniform_attMark"..markId), G_getLS(17, 14), CCSizeMake(attColorBg:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        attColorLb:setAnchorPoint(ccp(0, 0.5))
        attColorLb:setPosition(5, attColorBg:getContentSize().height / 2)
        attColorBg:addChild(attColorLb)
    end
    return attColorBg
end

-- 获取随机属性的颜色
function armyUniformVoApi:getRandAttColor(rid)
    local cfg = self:getRandAttCfg(rid)
    return G_AccessoryColorTb[cfg.quality]
end

-- 获取形象Id
function armyUniformVoApi:getImageId()
    local bRet = "i1"
    if self.imageId and self.imageId ~= 0 then
        bRet = self.imageId
    end
    return bRet
end

-- 获取形象列表
function armyUniformVoApi:getImageList()
    local list = self:getConfig("imageList")
    local bRet = {}
    for k, v in pairs(list) do
        table.insert(bRet, v)
    end
    local function sortHandler(a, b)
        if not a or not b then
            return false
        end
        return a.index < b.index
    end
    table.sort(bRet, sortHandler)
    return bRet
end

-- 形象是否解锁
function armyUniformVoApi:checkImageUnlock(id)
    local bRet = false
    local cfg = self:getConfig("imageList")[id]
    if cfg and cfg.param and cfg.param <= 0 then
        return true
    end
    if self.imageUnlock then
        for k, v in pairs(self.imageUnlock) do
            if G_checkIsSameString(id, v) == true then
                bRet = true
                do break end
            end
        end
    end
    return bRet
end

-- 形象是否解锁
function armyUniformVoApi:checkImageUnlock2(id)
    local cfg = self:getConfig("imageList")[id]
    if cfg and cfg.unlockType==1 and cfg.param <= 0 then
        return true
    end
    if self.imageUnlock then
        for k, v in pairs(self.imageUnlock) do
            if G_checkIsSameString(id, v) == true then
                return true
            end
        end
    end
    return false
end

-- 获取解锁某个表情需要解锁的形象id
function armyUniformVoApi:getLookUnlockNeedIid(emojiIdx)
    if emojiIdx == nil then
        do return nil end
    end
    local cfg = self:getConfig("imageList")
    local needIid = nil
    for k, v in pairs(cfg) do
        if v.chatLook and emojiIdx >= v.chatLook[1] and emojiIdx <= v.chatLook[2] then
            needIid = k
            do break end
        end
    end
    return needIid
end

-- 军装品质上限
function armyUniformVoApi:getQuiMax()
    if self.maxQuality == nil then
        local cfg = self:getConfig("qualityUpList")
        self.maxQuality = cfg[#cfg].quality
    end
    return self.maxQuality
end

-- 获取属于某一套装的军装数量 以及达到各品质对应的数量
function armyUniformVoApi:getSuitParams(planId)
    local pid = planId or self:getPlanId()
    local qnum = {} --按类型分组 并统计每个类型下各品质的数量
    local pList = self:getPlanList()
    local qualityMax = armyUniformVoApi:getQuiMax()
    if pid > 0 and pList and pList[pid] then
        for k, v in pairs(pList[pid]) do
            if v ~= 0 and self:getUniformVo(v) then
                local vo = self:getUniformVo(v)
                local ucfg = self:getUniformCfg(vo.key)
                if type(qnum[ucfg.suitType]) ~= "table" then
                    qnum[ucfg.suitType] = {0, {}}
                end
                qnum[ucfg.suitType][1] = qnum[ucfg.suitType][1] + 1
                for i = 1, qualityMax do
                    if ucfg.quality >= i then
                        qnum[ucfg.suitType][2][i] = (qnum[ucfg.suitType][2][i] or 0) + 1
                    end
                end
                
            end
        end
    end
    return qnum
end

-- 初始化指定方案的套装激活属性
function armyUniformVoApi:initSuitEffectInfo(planId)
    local bRet = {}
    local qnum = self:getSuitParams(planId)
    local neednums = {2, 4, 6, 7}
    if next(qnum) then
        for k, v in pairs(qnum) do
            for rk, rv in pairs(self:getSuitCfg(k)) do
                local idx = 0
                if v[1] >= neednums[rk] and next(v[2]) then
                    for id, info in pairs(rv) do
                        for qk, qv in pairs(v[2]) do
                            if qk >= info.needQuality and qv >= info.needEquipNum then
                                if id > idx then
                                    idx = id
                                end
                            end
                        end
                    end
                end
                if idx > 0 then
                    if not bRet[k] then
                        bRet[k] = {}
                    end
                    bRet[k][rk] = idx
                end
            end
        end
    end
    return bRet
end

-- 获得激活的套装属性
function armyUniformVoApi:getSuitEffectInfo()
    if self.suitEffectInfo == nil then
        self.suitEffectInfo = self:initSuitEffectInfo()
    end
    return self.suitEffectInfo
end

-- 检测套装激活几件
-- suitIdx:1，2，3, 4 对应 2件，4件，6件，7件
function armyUniformVoApi:checkSuitIdxActive(vo, suitIdx)
    local suitQuality, suitColor = 0, ccc3(133, 133, 133)
    local activeFlag = false
    local uCfg = self:getUniformCfg(vo.key)
    local suitCfg = self:getSuitCfg(uCfg.suitType)
    local suitInfo = self:getSuitEffectInfo()[uCfg.suitType]
    local qualityIndex = 0

    if self:getUniformVo(vo.id) and self:checkIsNowPlan(vo) then -- 判断是否为自己的军装，并且装备在当前选择的方案上
        if suitInfo and suitInfo[suitIdx] then
            suitQuality = suitInfo[suitIdx]
            activeFlag = true
        end
    end
    if suitQuality > 0 then
        suitColor = G_AccessoryColorTb[suitQuality]
        qualityIndex = suitQuality
        if suitIdx == 4 then
            local colorIndex = suitCfg[suitIdx][suitQuality].needQuality
            qualityIndex = colorIndex
            suitColor = G_AccessoryColorTb[colorIndex]
        end
    end
    return suitQuality, suitColor, activeFlag, qualityIndex
end

-- 是否装备在当前选择的方案上
function armyUniformVoApi:checkIsNowPlan(vo)
    local pid = self:getEquipPlanList(vo.id, self:getPlanId())
    if pid and pid > 0 then
        return true
    else
        return false
    end
end

-- 今日抽奖次数
function armyUniformVoApi:getLotteryDayTimes()
    local num = 0
    if self.lotteryInfo then
        num = self.lotteryInfo.dn or 0
    end
    return num
end

-- 抽奖次数上限
function armyUniformVoApi:getLotteryDayMaxTimes()
    return self:getConfig("drawLimit")
end

-- 初始化所有方案的总强度
function armyUniformVoApi:initAllPlanPower()
    if self.planList then
        self.planPowerList = {}
        local maxPower = 0
        for k, v in pairs(self.planList) do
            local power = 0
            -- 军装
            for pos, id in pairs(v) do
                local vo = self:getUniformVo(id)
                power = power + self:getUniformPower(vo, true)
            end
            -- 套装
            local suitInfo = self:initSuitEffectInfo(k)
            for suitId, data in pairs(suitInfo) do
                for idx, color in pairs(data) do
                    local cfg = self:getSuitCfg(suitId)[idx][color]
                    power = power + cfg.qdParam
                end
            end
            self.planPowerList[k] = math.ceil(power)
            if maxPower < power then
                maxPower = power
                self.planMaxPowerId = k
            end
        end
    end
end

-- 获取方案总强度
function armyUniformVoApi:getPlanPower(pid)
    local power = 0
    if self.planPowerList then
        power = self.planPowerList[pid] or 0
    end
    return power
end

-- 获取最强方案id
function armyUniformVoApi:getPlanMaxPowerId()
    return self.planMaxPowerId
end

-- 获取橙色套装强度最小值（2+4+6件的）
function armyUniformVoApi:getPlanSuitMinPower()
    local bRet = nil
    for k,v in pairs(self:getConfig("suitQd")) do
        if bRet == nil  then
            bRet = v
        elseif v < bRet then
            bRet = v
        end
    end
    return bRet
end

-- 获取军装战力引导的系数
function armyUniformVoApi:getArmyUniformClassPercent(idx)
    local percent, num = 0, 0
    if self:getPlanList() then
        local equipList = self:getPlanList()[self:getPlanMaxPowerId()]
        if equipList then
            local equipLen = #equipList
            if idx == 1 then
                local score = 0
                for k, v in pairs(equipList) do
                    local vo = self:getUniformVo(v)
                    if vo then
                        local cfg = self:getUniformCfg(vo.key)
                        if cfg.quality < self:getQuiMax() then
                            num = num + 1
                        end
                        score = score + cfg.quality
                    else
                        num = num + 1
                    end
                end
                percent = score / (self:getQuiMax() * equipLen)
            elseif idx == 2 then
                local maxLv = #(armyUniformVoApi:getUniformLvCfg())
                local totalLv = 0
                for k, v in pairs(equipList) do
                    local vo = self:getUniformVo(v)
                    if vo then
                        if vo.lv < maxLv then
                            num = num + 1
                        end
                        totalLv = totalLv + vo.lv
                    else
                        num = num + 1
                    end
                end
                percent = totalLv / (maxLv * equipLen)
            elseif idx == 3 then
                local totalValue, totalMaxValue = 0, 0
                for k, v in pairs(equipList) do
                    local vo = self:getUniformVo(v)
                    if vo and vo.randAtt then
                        local attNum = self:getRandAttNumWithBuff(vo.key)
                        for kk = 1, attNum do
                            local vv = vo.randAtt[kk]
                            if vv then
                                -- 找出此属性最高品质的配置
                                local newKey = string.sub(vv[1], 1, string.len(vv[1]) - 1) .. self:getQuiMax()
                                local cfg = self:getRandAttCfg(newKey)
                                local maxValue = cfg.randomParam[#cfg.randomParam]
                                if vv[2] < maxValue then
                                    num = num + 1
                                end
                                totalValue = totalValue + vv[2]
                                totalMaxValue = totalMaxValue + maxValue
                            else
                                num = num + 1
                            end
                        end
                    end
                end
                percent = totalValue / totalMaxValue
            elseif idx == 4 then
                local suitEffectPower = {} -- 每个套装的效果总强度
                local suitInfo = self:initSuitEffectInfo(self:getPlanMaxPowerId())
                -- 生效的套装效果 
                for suitId, data in pairs(suitInfo) do
                    for idx, color in pairs(data) do
                        local cfg = self:getSuitCfg(suitId)[idx][color]
                        if suitEffectPower[suitId] == nil then
                            suitEffectPower[suitId] = cfg.qdParam
                        else
                            suitEffectPower[suitId] = suitEffectPower[suitId] + cfg.qdParam
                        end
                    end
                end
                -- 找到套装效果最强的套装id
                local suitPowerMaxId = nil
                for k, v in pairs(suitEffectPower) do
                    if suitPowerMaxId == nil then
                        suitPowerMaxId = k
                    elseif suitEffectPower[suitPowerMaxId] and suitEffectPower[suitPowerMaxId] < v then
                        suitPowerMaxId = k
                    end
                end
                num = 7
                local minSuitPower = self:getPlanSuitMinPower()
                if suitPowerMaxId then
                    for k, v in pairs(equipList) do
                        local vo = self:getUniformVo(v)
                        if vo then
                            local uCfg = self:getUniformCfg(vo.key)
                            if uCfg.suitType == suitPowerMaxId and uCfg.quality >= self:getQuiMax() then
                                num = num - 1
                            end
                        end
                    end
                    minSuitPower = self:getConfig("suitQd")[suitPowerMaxId]
                end
                local nowValue = suitEffectPower[suitPowerMaxId] or 0
                percent = nowValue / minSuitPower
            end
        end
    end

    if idx == 5 and armyUniformTechVoApi:checkOpen(false) == true then
        local curNum, allNodeNum = armyUniformTechVoApi:getUnlockTotalNum()
        percent = curNum/allNodeNum
        num = allNodeNum - curNum
    end

    return percent, num
end

-- 获取军装升级需要的道具
function armyUniformVoApi:getLvUpProp(nextLv)
    local item = FormatItem(self:getConfig("lvUpProp"))[1]
    local cfg = self:getUniformLvCfg(nextLv)
    item.num = cfg.exp
    return item
end

-- 存储某个玩家的军装和形象数据
function armyUniformVoApi:addUserArmyUniformData(uid, data)
    if self.userArmyData == nil then
        self.userArmyData = {}
    end
    self.userArmyData[tostring(uid)] = data
end

-- 获取某个玩家的军装和形象数据
function armyUniformVoApi:getUserArmyUniformData(uid)
    if self.userArmyData == nil then
        self.userArmyData = {}
    end
    local userData = self.userArmyData[tostring(uid)]
    if userData and (base.serverTime - userData.time) < 30 then
        return userData
    end
end

-- 获取某个玩家的形象id
function armyUniformVoApi:getUserImageId(uid)
    local userData = self:getUserArmyUniformData(uid)
    local imageId = "i1"
    if userData and userData.imageId and userData.imageId ~= 0 then
        imageId = userData.imageId
    end
    return imageId
end

-- 获取某个玩家的方案位置装备了啥
function armyUniformVoApi:getUserPlanEquipId(uid, pos)
    local userData = self:getUserArmyUniformData(uid)
    local id = nil
    if userData and userData.plan and userData.plan[pos] ~= 0 then
        id = userData.plan[pos]
    end
    return id
end

-- 获取某个玩家的军装vo
function armyUniformVoApi:getUserArmyUniformVo(uid, id)
    local userData = self:getUserArmyUniformData(uid)
    local vo = nil
    if userData and userData.list and userData.list[id] then
        vo = userData.list[id]
    end
    return vo
end

-- 初始化其它人的军转数据
function armyUniformVoApi:initOtherArmyData(uid, data)
    local userData = {}
    local uniformListTmp = {}
    if data.arinfo then
        for k, v in pairs(data.arinfo) do
            local vo = armyUniformVo:new()
            vo:initWithData(k, v)
            uniformListTmp[k] = vo
        end
    end
    userData.list = uniformListTmp
    userData.plan = data.suit
    userData.imageId = data.imid
    userData.time = base.serverTime
    userData.medal = data.medal
    if roleTitleVoApi:checkOpen() and data.roleTitle and data.roleTitle > 0 then
        userData.roleTitleId = data.roleTitle
    end
    self:addUserArmyUniformData(uid, userData)
end

-- 请求一个玩家的军装数据
function armyUniformVoApi:requestUserArmyUniformData(callBack, uid)
    if self:getUserArmyUniformData(uid) == nil then
        local function requestCallBack(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                self:initOtherArmyData(uid, sData.data)
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:armyUniformUserData(requestCallBack, uid)
    else
        callBack()
    end
end

-- 军装道具展示处理（使用军装信息小界面）
function armyUniformVoApi:showUniformPropInfoDialog(layerNum, propItem)
    local item = { isLock=0, key=propItem.key, id=propItem.id, lv=1, randAtt=nil }
    self:showUniformInfoSD(layerNum, nil, item, {showType = 0, hidePower = true})
end

-- 获取某种军装的全部数量
function armyUniformVoApi:getUniformHasNum(key)
    local list = self:getUniformList()
    local bRet = 0
    for k, v in pairs(list) do
        if v.key == key then
            bRet = bRet + 1
        end
    end
    return bRet
end

-- 获取角色形象的属性加成
function armyUniformVoApi:getPlayerPhotoAttr(shipType)
    local cfg=self:getConfig("imageList")[self:getImageId()]
    local tb={}
    if cfg and cfg.attr then
        for k,v in pairs(cfg.attr) do
            local cfg=self:getConfig("imageAttrList")[v]
            if cfg.shipType == 0 then -- 全体船生效的
                tb[cfg.attr]=cfg.value
            elseif G_checkIsSameNumber(shipType, cfg.shipType) then
                tb[cfg.attr]=cfg.value
            end
        end
    end
    return tb
end

-- 是否开启仿生聚能
function armyUniformVoApi:checkUpOpen()
    return self:checkOpen() and G_checkSwitchOpen("armyUniformUpSwitch")
end

-- 仿生聚能 获取配置
function armyUniformVoApi:getUpCfg(key)
    if armyUniformUpCfg == nil then
        require "luascript/script/config/gameconfig/armyUniformUpCfg"
    end
    if key then
        return armyUniformUpCfg[key]
    else
        return armyUniformUpCfg
    end
end

-- 仿生聚能 该军装是否需要进阶
function armyUniformVoApi:checkUpNeedAdvance(vo)
    if vo and vo.upLv then
        local lvCfg = self:getUpCfg("lvList")
        local cfg = lvCfg[self:getUniformPartId(vo)][vo.upLv + 1]
        if cfg and cfg.torank and vo.upAdv < cfg.torank then
            return true
        end
    end
    return false
end

-- 仿生聚能 获取最大阶数
function armyUniformVoApi:getUpMaxAdv(vo)
    local cfg = self:getUpCfg("ranklist")
    return #cfg[self:getUniformPartId(vo)]
end

-- 仿生聚能 该装备是否满级满阶
function armyUniformVoApi:checkUpMax(vo)
    if vo then
        if vo.upAdv >= self:getUpMaxAdv(vo) then
            return true
        end
    end
    return false
end

-- 仿生聚能 获取到达进阶需求的进度
function armyUniformVoApi:getUpAdvPercent(vo)
    if self:checkUpMax(vo) == true then
        do return end
    end
    local advCfg = self:getUpCfg("ranklist")[self:getUniformPartId(vo)]
    local curLv = vo.upLv
    local curAdv = vo.upAdv
    local nextAdv = curAdv + 1
    local needLv = 0
    if curAdv == 0 then
        needLv = advCfg[nextAdv].needlv
        return curLv / needLv
    else
        needLv = advCfg[nextAdv].needlv - advCfg[curAdv].needlv
        return (curLv-advCfg[curAdv].needlv) / needLv
    end
end

function armyUniformVoApi:getUpLvLimit(vo)
    local advCfg = self:getUpCfg("ranklist")[self:getUniformPartId(vo)]
    if advCfg and advCfg[vo.upAdv] then
        return advCfg[vo.upAdv].lvmin
    end
    return 0
end

function armyUniformVoApi:getUpFixAttValue(vo)
    local addValue = 0
    if self:checkUpOpen() == false then
        do return addValue end
    end
    if vo and vo.upLv then
        local lvCfg = self:getUpCfg("lvList")
        local lCfg = lvCfg[self:getUniformPartId(vo)][vo.upLv + 1]
        if lCfg then
            addValue = addValue + lCfg.ini or 0 -- 等级增加数值
        end
    end
    if vo and vo.upAdv then
        local advCfg = self:getUpCfg("ranklist")
        local aCfg = advCfg[self:getUniformPartId(vo)][vo.upAdv]
        if aCfg then
            addValue = addValue + aCfg.ini or 0 -- 进阶增加数值
        end
    end
    return addValue
end

function armyUniformVoApi:getUpWarLvAttTb(vo)
    local bRet = {}
    if self:checkUpOpen() == false then
        do return bRet end
    end
    if vo and vo.upLv then
        local lvCfg = self:getUpCfg("lvList")
        local lCfg = lvCfg[self:getUniformPartId(vo)][vo.upLv + 1]
        if lCfg and lCfg.att then
            for k, v in pairs(lCfg.att) do
                local vo = {}
                vo.key = v
                vo.name = getlocal("armyUniformUp_warType_"..lCfg.active) .. (G_isGermony() and " " or "") .. getlocal("property_"..v)
                vo.value = lCfg.ini1[k]
                vo.valueStr = vo.value
                vo.active = lCfg.active
                if lCfg.par1[k] == 1 then
                    vo.valueStr = vo.value * 100 .. "%"
                end
                table.insert(bRet, vo)
            end
        end
    end
    if vo and vo.upAdv then
        local advCfg = self:getUpCfg("ranklist")
        local aCfg = advCfg[self:getUniformPartId(vo)][vo.upAdv]
        if aCfg and aCfg.att then
            for k, v in pairs(aCfg.att) do
                local findFlag = false
                for kk, vv in pairs(bRet) do
                    if vv.key == v then
                        vv.value = vv.value + aCfg.ini1[k]
                        vv.valueStr = vv.value
                        if aCfg.par1[k] == 1 then
                            vv.valueStr = vv.value * 100 .. "%"
                        end
                        findFlag = true
                    end
                end
                if findFlag == false then
                    local vo = {}
                    vo.key = v
                    vo.name = getlocal("armyUniformUp_warType_"..aCfg.active) .. (G_isGermony() and " " or "") .. getlocal("property_"..v)
                    vo.value = aCfg.ini1[k]
                    vo.valueStr = vo.value
                    vo.active = aCfg.active
                    if aCfg.par1[k] == 1 then
                        vo.valueStr = vo.value * 100 .. "%"
                    end
                    table.insert(bRet, vo)
                end
            end
        end
    end
    return bRet
end

-- 仿生聚能 是否可以领取围墙奖励
-- 0 不能领取 1 可以领取 2 已领取
function armyUniformVoApi:checkUpCanRewardWall(idx)
    if self.lotteryInfo and self.lotteryInfo.r then
        for k, v in pairs(self.lotteryInfo.r) do
            if v == idx then
                return 2
            end
        end
    end
    local cfg = armyUniformVoApi:getUpCfg("show")[idx]
    local list = self:getUniformList()
    local numTb = {}
    for k, v in pairs(list) do
        local uCfg = self:getUniformCfg(v.key)
        if v.upAdv >= cfg.armylv then -- 满足仿生水晶阶数
            if numTb[uCfg.shipType] == nil then
                numTb[uCfg.shipType] = 1
            else
                numTb[uCfg.shipType] = numTb[uCfg.shipType] + 1
            end
            if numTb[uCfg.shipType] >= cfg.lvopen then
                return 1
            end
        end
    end
    return 0
end

function armyUniformVoApi:getUpRewardWallId()
    local rwdIdx = 1
    local cfg = armyUniformVoApi:getUpCfg("show")[rwdIdx]
    return cfg.id
end

-- 仿生聚能 获取所有战场加成
function armyUniformVoApi:getUpWarAttAll()
    if self.upWarAddAttTb ~= nil then
        return self.upWarAddAttTb
    end
    local bRet = {}
    for k = 1, armyUniformVoApi:getConfig("equipNums") do
        local id = armyUniformVoApi:getUniformKeyByPlanAndIndex(self:getPlanId(), k)
        local vo = armyUniformVoApi:getUniformVo(id)
        local tb = self:getUpWarLvAttTb(vo)
        for k, v in pairs(tb) do
            if bRet[v.active] == nil then
                bRet[v.active] = {}
            end
            if bRet[v.active][v.key] == nil then
                bRet[v.active][v.key] = v.value
            else
                bRet[v.active][v.key] = bRet[v.active][v.key] + v.value
            end
        end
    end
    self.upWarAddAttTb = bRet
    return bRet
end

-- 仿生聚能 获取某个战场的加成
function armyUniformVoApi:getUpWarAtt(warType)
    if self:checkUpOpen() == true then
        local tb = self:getUpWarAttAll()
        print("getUpWarAtt11111111")
        G_dayin(tb)
        if tb and tb[warType] then
            return tb[warType]
        end
    end
end

function armyUniformVoApi:getLldjAddUpAtt()
    return self:getUpWarAtt(8)
end