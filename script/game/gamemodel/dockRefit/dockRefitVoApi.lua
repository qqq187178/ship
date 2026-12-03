require "luascript/script/config/gameconfig/dockRefitCfg"
require "luascript/script/game/gamemodel/dockRefit/blueCaveVoApi"

-- 船坞改造厂 api
dockRefitVoApi=
{   
    initTime = nil, -- 是否初始化
    weaponList = nil, -- 武器列表
    weaponListSort = nil, -- 武器列表排序
    fragmentList = nil, -- 碎片列表
    propList = nil, -- 道具列表
    equipList = nil, -- 装备列表
    dockInfo = nil, -- 其他信息
}

-- 清理数据
function dockRefitVoApi:clear()
    self.initTime = nil
    self.weaponList = nil
    self.weaponListSort = nil
    self.fragmentList = nil
    self.propList = nil
    self.equipList = nil
    self.dockInfo = nil
end

function dockRefitVoApi:initData(data)
    -- print("初始化船坞改造厂数据1111111111111...")
    -- G_dayin(data)
    if data then

        if data.used then
            self.equipList = data.used
        end
        
        if data.fragment then
            self.fragmentList = data.fragment
        end

        if data.winfo then -- 此数据必须在fragment之后同步
            self.weaponList = {}
            self.weaponListSort = {}
            self:initWeaponList(data.winfo)
        end
        
        if data.props then
            self.propList = data.props
        end

        if data.info then
            self.dockInfo = data.info
        end
        
    end
end

-- 请求初始化数据
function dockRefitVoApi:requestInitData(callBack,flag)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.initTime = base.serverTime
        end
        if callBack then
            callBack()
        end
    end
    if flag == true or self.initTime == nil then
        socketHelper:dockRefitInit(requestCallBack)
    else
        if callBack then
            callBack()
        end
    end
end

-- 请求商店购买
function dockRefitVoApi:requestShopBuy(callBack,shop,id,num,useprop)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack(true)
            end
        else
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:dockRefitShopBuy(requestCallBack,shop,id,num,useprop)
end

-- 请求装备武器
function dockRefitVoApi:requestWeaponEquip(callBack,equipPos,wKey)
    local wlist = self:getWeaponEquipParams(equipPos,wKey)
    if wlist == nil then
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("alliance_successfulOperation"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:dockRefitWeaponEquip(requestCallBack,wlist)
end

-- 请求合成武器
function dockRefitVoApi:requestWeaponCompose(callBack,id)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:dockRefitCompose(requestCallBack,id)
end

-- 请求图鉴领奖
function dockRefitVoApi:requestBookReward(callBack,wid,method)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:dockRefitBookReward(requestCallBack,wid,method)
end

-- 请求武器升级
function dockRefitVoApi:requestWeaponUpgrade(callBack,wid,pid,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local useNum,expNum = 0, 0
            if sData.data.usenum then
                useNum = sData.data.usenum
            end
            if sData.data.addexp then
                expNum = sData.data.addexp
            end
            if callBack then
                callBack(useNum,expNum)
            end
        end
    end
    socketHelper:dockRefitAddExp(requestCallBack,wid,pid,num)
end

-- 请求武器进阶
function dockRefitVoApi:requestWeaponAdvance(callBack,wid,sid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:dockRefitAdvanced(requestCallBack,wid,sid)
end

-- 请求武器炮口洗练
function dockRefitVoApi:requestWeaponPurify(callBack,wid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:dockRefitWeaponPurify(requestCallBack,wid)
end

-- 请求武器炮口洗练保存
function dockRefitVoApi:requestWeaponPurifySave(callBack,wid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:dockRefitWeaponPurifySave(requestCallBack,wid)
end

-- 请求武器炮口洗练提升上限（威力）
function dockRefitVoApi:requestWeaponPurifyLimitUp(callBack,wid,sid,uplvl)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:dockRefitUpSkills(requestCallBack,wid,sid,uplvl)
end

-- 请求武器炮口更换炮弹
function dockRefitVoApi:requestWeaponChangeBullet(callBack,wid,sid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:dockRefitWeaponChangeBullet(requestCallBack,wid,sid)
end

-- 请求武器碎片分解
function dockRefitVoApi:requestFragmentDecompose(callBack,fid,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:dockRefitDecompose(requestCallBack,fid,num)
end

-- 请求抽奖
function dockRefitVoApi:requestLottery(callBack,usegem,free,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack(sData.data.reward)
            end
        end
    end
    socketHelper:dockRefitLottery(requestCallBack,usegem,free,num)
end

-- 请求 领取抽奖宝箱
function dockRefitVoApi:requestLotteryBox(callBack,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack(sData.data.reward)
            end
        end
    end
    socketHelper:dockRefitLotteryBox(requestCallBack,num)
end

-- 主界面
function dockRefitVoApi:showMainDialog(layerNum)
    if self:checkOpenLv()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("dockRefit_title"),self:getOpenLv()}),28)
        do return end
    end
    local function showDialog()
        G_setCache("dockRefit_buildFirstUnlock","1")
        require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitMainDialog"
        local td=dockRefitMainDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("dockRefit_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInitData(showDialog,true)
end

-- 武器商人
function dockRefitVoApi:showShopDialog(layerNum, tabIndex)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitShopDialog"
        local td=dockRefitShopDialog:new()
        local tabStr = {getlocal("dockRefit_shopTab1"),getlocal("dockRefit_shopTab2")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("dockRefit_funcBtn2"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
        td:tabClick(tabIndex or 0)
    end
    showDialog()
end

-- 武器图鉴
function dockRefitVoApi:showBookDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitBookDialog"
        local td=dockRefitBookDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("dockRefit_bookTitle"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 仓库
function dockRefitVoApi:showStoreSD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitStoreSD"
    local td = dockRefitStoreSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("mecha_store_title"), width = 530, height = 600}
    td:init(initData)
end

-- 图鉴星星解锁预览
function dockRefitVoApi:showBookStarAttSD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitBookStarAttSD"
    local td = dockRefitBookStarAttSD:new()
    local initData = {layerNum = layerNum, parent=parent, width = 480, height = 550, bkg="TankInforPanel.png", bkgRect=CCRect(130, 50, 1, 1)}
    td:init(initData)
end

-- 武器详情小界面
-- showType: 1=图鉴 2=仓库 3=他人的
function dockRefitVoApi:showWeaponInfoSD(layerNum,parent,wData,showType,equipPos)
    require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitWeaponInfoSD"
    local td = dockRefitWeaponInfoSD:new()
    local titleStr = getlocal("alienWeapon_detail") 
    if showType == 1 then
        titleStr = getlocal("dockRefit_bookMaxLv")
    end
    local initData = {layerNum = layerNum, parent=parent, titleStr=titleStr, width = 530, height = 680, wData=wData, showType=showType, equipPos=equipPos, jpgBg=true}
    td:init(initData)
end

-- 武器强化、进阶小界面
function dockRefitVoApi:showWeaponUpgradeSD(layerNum,parent,wKey)
    if dockRefitVoApi:checkWeaponUpgradeMax(wKey) == true then
        G_showTipsDialog(getlocal("dockRefit_upgradePrompt2"))
        do return end
    end
    require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitWeaponUpgradeSD"
    local td = dockRefitWeaponUpgradeSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr=getlocal("upgrade"), width = 530, height = 680, wKey=wKey, jpgBg=true}
    td:init(initData)
end

-- 武器洗练小界面
function dockRefitVoApi:showWeaponPurifySD(layerNum,parent,wKey)
    local wData = self:getWeaponList(wKey)
    if wData then
        local bulletList = self:getGunSkillList(wData)
        if #bulletList <= 0 then
            G_showTipsDialog(getlocal("dockRefit_purifyPrompt1"))
            do return end
        end
        require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitWeaponPurifySD"
        local td = dockRefitWeaponPurifySD:new()
        local height = 250 + 3 * 110
        local initData = {layerNum = layerNum, parent=parent, titleStr=getlocal("dockRefit_purify"), width = 530, height = height, wKey=wKey}
        td:init(initData)
    end
end

-- 武器炮口提升威力（洗练上限）小界面
function dockRefitVoApi:showWeaponPurifyLimitUpSD(layerNum,parent,wKey,bSkillKey)
    require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitWeaponPurifyLimitUpSD"
    local td = dockRefitWeaponPurifyLimitUpSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr=getlocal("dockRefit_purifyLimitUp"), width = 530, height = G_getLS(510,540), wKey=wKey, bSkillKey=bSkillKey, jpgBg=true}
    td:init(initData)
end

-- 技能展示小界面(武器技能+所有可能得组合技能)
function dockRefitVoApi:showWeaponGroupSkillDisplaySD(layerNum,parent,wKey,showType,wData)
    require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitGroupSkillDisplaySD"
    local td = dockRefitGroupSkillDisplaySD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr=getlocal("dockRefit_groupSkillTitle"), width = 460, height = 570, wKey=wKey, wData=wData, showType=showType, bkg="TankInforPanel.png", bkgRect=CCRect(130, 50, 1, 1)}
    td:init(initData)
end

-- 单个组合技能详情小界面
function dockRefitVoApi:showWeaponGroupSkillDetailSD(layerNum,parent,wKey)
    require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitGroupSkillDetailSD"
    local td = dockRefitGroupSkillDetailSD:new()
    local initData = {layerNum = layerNum, parent=parent, width = 460, height = 200, wKey=wKey, bkg="TankInforPanel.png", bkgRect=CCRect(130, 50, 1, 1)}
    td:init(initData)
end

-- 更换炮弹小界面
function dockRefitVoApi:showBulletChangeSD(layerNum,parent,wKey,bulletIdx,showType)
    require "luascript/script/game/scene/gamedialog/dockRefit/dockRefitBulletChangeSD"
    local td = dockRefitBulletChangeSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr=getlocal("dockRefit_changeBullet"), width = 530, height = 380, wKey=wKey, bulletIdx=bulletIdx, showType=showType}
    td:init(initData)
end

function dockRefitVoApi:getCfg(key)
    if key then
        return dockRefitCfg[key]
    else
        return dockRefitCfg
    end
end

-- 建筑显示等级
function dockRefitVoApi:getBuildShowLv()
    return dockRefitVoApi:getCfg("showBuildingLv")
end

function dockRefitVoApi:checkBuildShowLv()
    return playerVoApi:getPlayerLevel() >= self:getBuildShowLv()
end

-- 系统开启等级
function dockRefitVoApi:getOpenLv()
    return dockRefitVoApi:getCfg("funcOpenLv")
end

function dockRefitVoApi:checkOpenLv()
    return playerVoApi:getPlayerLevel() >= self:getOpenLv()
end

-- 检查开关
function dockRefitVoApi:checkSwitch()
    return G_checkSwitchOpen("dockRefitSwitch")
end

function dockRefitVoApi:checkOpen()
    if self:checkSwitch() == true and self:checkOpenLv() == true then
        return true
    else
        return false
    end
end

function dockRefitVoApi:checkControlOpen()
    return G_checkSwitchOpen("mechaControlSwitch")
end

function dockRefitVoApi:getWeaponList(wKey)
    if self.weaponList then
        if wKey then
            return self.weaponList[wKey]
        else
            return self.weaponList
        end
    end
end

function dockRefitVoApi:getWeaponVo(key, data)
    local vo = {}
    vo.key = key -- 武器key
    vo.lv = data[3] -- 武器等级
    vo.exp = data[2] -- 武器经验
    vo.grade = data[1] -- 武器品阶
    vo.gunLv = data[4] -- 炮弹洗练等级上限
    vo.gunBullet = data[5] -- 炮弹属性
    vo.bookFlag = data[6] -- 图鉴领奖标识
    vo.purifyValue = data[8] -- 炮口洗练属性(未保存)
    return vo
end

function dockRefitVoApi:initWeaponList(list)
    -- print("初始化船坞武器列表...")
    for k, v in pairs(list) do
        local vo = self:getWeaponVo(k, v)
        self.weaponList[k] = vo
        table.insert(self.weaponListSort, vo)
    end
    local function sortFunc(a,b)
        if a and b then
            local aCfg = self:getWeaponCfg(a.key)
            local bCfg = self:getWeaponCfg(b.key)
            if aCfg.quality ~= bCfg.quality then
                return aCfg.quality > bCfg.quality
            else
                if a.lv ~= b.lv then
                    return a.lv > b.lv
                else
                    local aId = tonumber(RemoveFirstChar(a.key))
                    local bId = tonumber(RemoveFirstChar(b.key))
                    if aId and bId then
                        return aId < bId
                    end
                end
            end
        end
        return false
    end
    table.sort(self.weaponListSort,sortFunc)
    local canComposeList = self:getCanComposeWeaponList()
    for k, v in pairs(canComposeList) do
        table.insert(self.weaponListSort, 1, v)
    end
end

function dockRefitVoApi:getSortWeaponList()
    return self.weaponListSort or {}
end

-- 获取武器配置
function dockRefitVoApi:getWeaponCfg(wKey)
    return self:getCfg("weaponList")[wKey]
end

-- 获取武器上的炮口配置
function dockRefitVoApi:getBulletCfg(gunKey)
    return self:getCfg("bSkillList")[gunKey]
end

-- showType：1=图鉴 2=仓库 3=他人的
function dockRefitVoApi:getWeaponIcon(wKey,paramTmp)

    local cfg = self:getWeaponCfg(wKey)
    local params = paramTmp or {}
    local wData = params.wData or self:getWeaponList(wKey) or {key=wKey}
    local layerNum = params.layerNum or 20
    local touchNum = params.touchNum or 3
    local noBullet = params.noBullet or false
    local noLevel = params.noLevel or false
    -- print("wKey == ",wKey)
    -- G_dayin(cfg)

    local function clickIconHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- print("wKey == ",wKey)
        local wDataTmp = params.wData or self:getWeaponList(wKey) or {key=wKey}
        self:showWeaponInfoSD(layerNum+1, params.parent, wDataTmp, params.showType, params.equipPos)
    end
    
    local iconBgSp = CCSprite:createWithSpriteFrameName("dockRefit_weaponIconBg"..cfg.quality..".png")
    local touchSp = G_addSp(iconBgSp, getCenterPoint(iconBgSp), "dockRefit_weaponIconBg"..cfg.quality..".png", {layerNum=layerNum, anchorCcp=ccp(0.5, 0.5), childNum=10, touchNum=touchNum, callFun=params.callFun or clickIconHandler})
    touchSp:setVisible(false)

    G_addSp(iconBgSp, getCenterPoint(iconBgSp), "dockRefit_weaponIcon_"..wKey..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    if wData.waitCompose ~= true and noLevel ~= true then
        G_addWrapLb(iconBgSp, ccp(G_getW(iconBgSp)-12, 4), G_LV()..(wData.lv or cfg.maxLv), 19, G_getW(iconBgSp), {anchorCcp=ccp(1,0), childNum=1, lbType="right", lbTypeV="top"})
    end

    if noBullet ~= true then
        local gunSkillMaxNum = #cfg.advancedSkill
        local gunPosTb = G_getIconSequencePosx(1,12,17,gunSkillMaxNum)
        for gunPos = 1, gunSkillMaxNum, 1 do
            local bulletColor = 0
            if wData.bulletKeyList then -- 特殊格式处理 {"s1432","s1421","s1411"}
                if wData.bulletKeyList[gunPos] then
                    local cfg = self:getBulletCfg(wData.bulletKeyList[gunPos])
                    bulletColor = cfg.bullet
                end
            else
                bulletColor = self:getWeaponBulletId(wData,gunPos)
            end
            G_addSp(iconBgSp, ccp(gunPosTb[gunPos],G_getH(iconBgSp)-7), "dockRefit_weaponGunColor_"..bulletColor..".png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=10})
        end
    end
    
    return iconBgSp
end

function dockRefitVoApi:getWeaponBulletId(wData,pos)
    local gunSkillList = self:getGunSkillList(wData)
    local bSkillKey = gunSkillList[pos]
    local bRet = 0
    if bSkillKey then
        local bSkillCfg = self:getBulletCfg(bSkillKey)
        bRet = bSkillCfg.bullet
    end
    return bRet
end

function dockRefitVoApi:getGunSkillList(wData)
    local bRet = {}
    if wData and wData.key then
        local cfg = self:getWeaponCfg(wData.key)
        for k, v in pairs(cfg.advancedSkill) do
            for kk, vv in pairs(v) do
                if wData.gunBullet and wData.gunBullet[vv] ~= nil then  
                    bRet[k] = vv
                end
            end
        end
    end
    return bRet
end

function dockRefitVoApi:getGunSkillListForBook(wKey)
    local bRet = {}
    local cfg = self:getWeaponCfg(wKey)
    for k, v in pairs(cfg.advancedSkill) do
        table.insert(bRet,v[1])
    end
    return bRet
end

function dockRefitVoApi:getPropNum(key)
    local bRet = 0
    local eType = string.sub(key,1,1)
    if eType == "f" then
        bRet = self:getFragmentNum(key)
    else
        if self.propList and self.propList[key] then
            bRet = self.propList[key]
        end
    end
    return bRet
end

function dockRefitVoApi:getPropQuality(key)
    local eType = string.sub(key,1,1)
    if eType == "f" then
        local cfg = self:getCfg("fragList")[key]
        return cfg.quality
    elseif eType == "p" then
        local cfg = self:getCfg("propList")[key]
        return cfg.quality
    elseif eType == "w" then
        local cfg = self:getCfg("weaponList")[key]
        return cfg.quality
    end
end

-- 更新道具数量
function dockRefitVoApi:updatePropNum(key, num)
    local oldNum = self:getPropNum(key)
    local eType = string.sub(key,1,1)
    if eType == "f" then
        if self.fragmentList then
            if self.fragmentList[key] then
                self.fragmentList[key] = oldNum + num
            else
                self.fragmentList[key] = num
            end
        end
    else
        if self.propList then
            if self.propList[key] then
                self.propList[key] = oldNum + num
            else
                self.propList[key] = num
            end
        end
    end
end

function dockRefitVoApi:getShopRefreshLeftTime()
    local time = 0
    if self.dockInfo and self.dockInfo.shop then
        time = self.dockInfo.shop[1] or 0
        time = time + 3600 * self:getCfg("refreshTime")
    end
    return time - base.serverTime
end

function dockRefitVoApi:getShopItemBuyTimes(key)
    local bRet = 0
    if self.dockInfo and self.dockInfo.shop and self.dockInfo.shop[3] then
        bRet = self.dockInfo.shop[3][key] or 0
    end
    return bRet
end

function dockRefitVoApi:getShopItemPrice(cfg)
    local bRet = 0
    if cfg then
        local propCfg = FormatItem(cfg.prop, nil, true)[1]
        local priceCfg = FormatItem(cfg.price, nil, true)[1]
        if priceCfg then
            bRet = priceCfg.num
        end
        local key = propCfg.eType == "f" and propCfg.key or "i"..cfg.index
        local buyNum = self:getShopItemBuyTimes(key)
        bRet = math.floor(bRet * math.pow(cfg.upRate, buyNum))
    end
    return bRet
end

function dockRefitVoApi:getShopList()
    local list = G_clone(self:getCfg("shopList"))
    if self.dockInfo and self.dockInfo.shop and self.dockInfo.shop[2] then
        for k, v in pairs(self.dockInfo.shop[2]) do
            local tmp = G_clone(self:getCfg("fragList")[v])
            tmp.prop = {drt={{[v]=tmp.propNum or 0, index=1}}}
            tmp.shop = 2
            tmp.index = k
            table.insert(list, tmp)
        end
    end
    return list
end

function dockRefitVoApi:getStorePropList()
    local bRet = {}
    local tmp = {drt={}}
    if self.propList then
        for k, v in pairs(self.propList) do
            if v > 0 then
                local index = 0
                index = index + tonumber(RemoveFirstChar(k))
                local vo = {[k]=v,index=index}
                table.insert(tmp.drt,vo)
            end
        end
    end
    if self.fragmentList then
        for k, v in pairs(self.fragmentList) do
            if v > 0 then
                local index = 10
                index = index + tonumber(RemoveFirstChar(k))
                local vo = {[k]=v,index=index}
                table.insert(tmp.drt,vo)
            end
        end
    end
    bRet = FormatItem(tmp,nil,true)
    return bRet
end

function dockRefitVoApi:getBookStarNum()
    local bRet = 0
    if self.dockInfo and self.dockInfo.star then
        bRet = self.dockInfo.star
    end
    return bRet
end

function dockRefitVoApi:getBookAddAtt()
    local score = self:getBookStarNum()
    local bRet = {}
    local cfg = self:getCfg("bookList")
    for k, v in pairs(cfg) do
        if score >= v.score then
            for attKey, attValue in pairs(v.attr) do
                if bRet[attKey] == nil then
                    bRet[attKey] = 0
                end
                bRet[attKey] = bRet[attKey] + attValue
            end
        end
    end
    return bRet
end

function dockRefitVoApi:getBookUnlockRwdGems(wKey)
    local wData = self:getWeaponList(wKey)
    if wData ~= nil then
        local flag1, flag2 = 0, 0
        if wData.bookFlag then
            flag1 = wData.bookFlag[1] or 0
            flag2 = wData.bookFlag[2] or 0
        end
        -- print("getBookUnlockRwdGems ",wKey, flag1, flag2)
        local cfg = self:getWeaponCfg(wKey)
        if flag1 ~= 1 then -- 解锁奖励还未领取
            return cfg.unlockGems, 0
        else
            for k, v in pairs(cfg.advancedGems) do
                if wData.grade >= k and flag2 < k then
                    return v, wData.grade
                end
            end
        end
    end
    return 0
end

function dockRefitVoApi:checkBookCanReward()
    local cfg = self:getCfg("weaponList")
    for k, v in pairs(cfg) do
        if v.isShow == 1 and self:getBookUnlockRwdGems(k) > 0 then
            return true
        end
    end
    return false
end

function dockRefitVoApi:getWeaponBaseAtt(wKey,lv)
    local bRet = {}
    local cfg = self:getWeaponCfg(wKey)
    local valueCfg = cfg.attrValue[lv]
    for k, v in pairs(cfg.attrType) do
        bRet[v] = valueCfg[k]
    end
    return bRet
end

-- 获取炮弹的属性格式字符串
-- valuesType=技能参数类型（1=百分比型，2=数值型，3=属性类型，4=战舰类型（1=战列舰，2=潜艇，4=护卫舰，8=航母，0=全体），5=战舰等级（1=常规型战舰，2=特战型战舰，0=全体战舰），6=主技能id）
function dockRefitVoApi:getBulletValueStr(value,valueType)
    if valueType == 1 then
        local num = G_keepNumber(value,5)
        return (num * 100).."%%"
    elseif valueType == 2 then
        return value
    elseif valueType == 3 then
        return getlocal("property_"..value)
    elseif valueType == 4 then
        if value == 0 then
            return getlocal("shipType_all")
        else
            return getlocal("alienArms_ship_name"..value)
        end
    elseif valueType == 5 then
        return getlocal("dockRefit_shipLvType"..value)
    elseif valueType == 6 then
        return value
    end
end

-- 获取炮弹属性的洗练进度
-- withPurifyMax：获取当前上线为分母的进度
function dockRefitVoApi:getBulletValuePurifyPercent(bSkillKey,wData,isBook,withPurifyMax)
    local bRet = 1
    if wData and wData.gunBullet then
        local cfg = self:getBulletCfg(bSkillKey)
        local valueIdx = cfg.purifyIndex[1]
        local maxValue = cfg.values[valueIdx]
        if withPurifyMax == true then
            maxValue = maxValue * self:getBulletValuePurifyMax(bSkillKey,wData)
        end
        local curValue = 0
        if isBook == true then
            curValue = maxValue
        else
            if wData.gunBullet and wData.gunBullet[bSkillKey] and wData.gunBullet[bSkillKey][valueIdx] then
                curValue = wData.gunBullet[bSkillKey][valueIdx]
            end
        end
        -- print("bSkillKey == ",bSkillKey,curValue,maxValue)
        bRet = curValue / maxValue
        bRet = G_keepNumber(bRet,5)
    end
    return bRet
end

-- 获取炮弹的洗练上限
function dockRefitVoApi:getBulletValuePurifyMax(bSkillKey,wData)
    local cfg = self:getBulletCfg(bSkillKey)
    local bRet = cfg.purifyMax[1]
    if wData and wData.gunLv and wData.gunLv[bSkillKey] then
        bRet = cfg.purifyMax[wData.gunLv[bSkillKey]]
    end
    return bRet
end

function dockRefitVoApi:getWeaponEquipList(idx)
    if self.equipList then
        if idx then
            return self.equipList[idx]
        else
            return self.equipList
        end
    end
end

function dockRefitVoApi:checkWeaponPosEquiped(idx)
    if self:getWeaponEquipList(idx) ~= nil and self:getWeaponEquipList(idx) ~= 0 then
        return true
    else
        return false
    end
end

function dockRefitVoApi:checkWeaponIsEquiped(wKey)
    local list = self:getWeaponEquipList()
    if list then
        for k, v in pairs(list) do
            if G_checkIsSameString(v,wKey) == true then
                return true, k
            end
        end
    end
    return false
end

function dockRefitVoApi:getFragmentNum(fKey)
    local bRet = 0
    if self.fragmentList and self.fragmentList[fKey] then
        bRet = self.fragmentList[fKey]
    end
    return bRet
end

-- 是否已经拥有该武器
function dockRefitVoApi:checkWeaponOwned(wKey)
    return self:getWeaponList(wKey) ~= nil
end

function dockRefitVoApi:getFragmentKey(wKey)
    local cfg = self:getWeaponCfg(wKey)
    return FormatItem(cfg.decompose, nil, true)[1].key
end

-- 武器碎片是否够合成
function dockRefitVoApi:checkWeaponCanCompose(wKey)
    local bRet = false
    if self:checkWeaponOwned(wKey) == true then
        return bRet
    end
    local fKey = self:getFragmentKey(wKey)
    local fCfg = self:getCfg("fragList")[fKey]
    if fCfg and self:getFragmentNum(fKey) >= fCfg.composeNums then
        bRet = true
    end
    return bRet
end

function dockRefitVoApi:getCanComposeWeaponList()
    local bRet = {}
    if self.fragmentList then
        for k, v in pairs(self.fragmentList) do
            local cfg = self:getCfg("fragList")[k]
            if cfg then
                local wKey = cfg.wid
                if self:checkWeaponCanCompose(wKey) == true then
                    local vo = self:getWeaponVo(wKey, {})
                    vo.waitCompose = true -- 待合成
                    table.insert(bRet, vo)
                end
            end
        end
        local function sortHandler(a,b)
            local aCfg = self:getWeaponCfg(a.key)
            local bCfg = self:getWeaponCfg(b.key)
            if aCfg.quality ~= bCfg.quality then
                return aCfg.quality < bCfg.quality
            else
                local aId = tonumber(RemoveFirstChar(a.key))
                local bId = tonumber(RemoveFirstChar(b.key))
                if aId and bId then
                    return aId < bId
                end
            end
            return false
        end
        table.sort(bRet,sortHandler)
    end
    return bRet
end

function dockRefitVoApi:getWeaponEquipParams(equipPos,wKey)
    local wlist = G_clone(self:getWeaponEquipList())
    local isEquiped, pos = self:checkWeaponIsEquiped(wKey)
    if isEquiped == false then -- 当前武器未装备
        if equipPos == nil then -- 未指定位置，按顺序找空位
            if #wlist == 0 then
                equipPos = 1
            else
                for k, v in pairs(wlist) do
                    if G_checkIsSameString(v,0) == true then
                        equipPos = k
                        break
                    end
                end
            end
            if equipPos == nil then
                G_showTipsDialog(getlocal("dockRefit_equipPrompt1"))
                do return end
            end
        end
        if wlist[equipPos] == nil or wlist[equipPos] == 0 then
            wlist[equipPos] = wKey
        end
    else
        wlist[pos] = 0
    end
    local posNum = self:getCfg("equipNums")
    for i = 1, posNum, 1 do
        if wlist[i] == nil then
            wlist[i] = 0
        end
    end
    return wlist
end

-- 升一级总共需要多少经验+
function dockRefitVoApi:getWeaponUpgradeNeedExp(wKey,lv)
    local cfg = self:getWeaponCfg(wKey)
    if lv > 1 then
        return cfg.lvExp[lv] - cfg.lvExp[lv-1]
    end
    return 0
end

function dockRefitVoApi:getWeaponCurExp(wKey)
    local wData = self:getWeaponList(wKey)
    local cfg = self:getWeaponCfg(wKey)
    local bRet = 0
    if wData and wData.lv and wData.exp and cfg then
        bRet = wData.exp - cfg.lvExp[wData.lv]
    end
    return bRet
end

-- 还差多少经验升级
function dockRefitVoApi:getWeaponUpgradeLeftExp(wKey)
    local wData = self:getWeaponList(wKey)
    local totalExp = self:getWeaponUpgradeNeedExp(wKey,wData.lv + 1)
    local leftExp = totalExp - self:getWeaponCurExp(wKey)
    return leftExp
end

function dockRefitVoApi:checkWeaponNeedAdvance(wKey)
    local wData = self:getWeaponList(wKey)
    local cfg = self:getWeaponCfg(wKey)
    for k, v in pairs(cfg.advancedLv) do
        if wData.lv == v and wData.grade < k then
            return true
        end
    end
    return false
end

-- 获取当前升级需要消耗的经验道具最大数量
function dockRefitVoApi:getWeaponUpgradeUseExpPropNum(propKey,wKey)
    local cfg = self:getCfg("propList")[propKey]
    local bRet = 0
    local propNum = self:getPropNum(propKey)
    local needExp = self:getWeaponUpgradeLeftExp(wKey)
    local needPropNum = math.ceil(needExp / cfg.exp[1])
    return math.min(propNum, needPropNum)
end

function dockRefitVoApi:checkWeaponUpgradeMax(wKey)
    local wData = self:getWeaponList(wKey)
    local cfg = self:getWeaponCfg(wKey)
    if wData.lv >= cfg.maxLv and wData.grade >= #cfg.advancedLv then
        return true
    end
    return false
end

function dockRefitVoApi:getWeaponSkillKey(wKey)
    return self:getWeaponCfg(wKey).skill
end

function dockRefitVoApi:getWeaponSkillCfg(wSkillKey)
    return self:getCfg("wSkillList")[wSkillKey]
end

function dockRefitVoApi:getWeaponSkillPic(wSkillKey)
    return "dockRefit_skillIcon_"..wSkillKey..".png"
end

-- 武器技能描述
function dockRefitVoApi:getWeaponSkillDesc(wSkillKey,wSkillLv)
    local cfg = self:getWeaponSkillCfg(wSkillKey)
    local values = cfg.values[wSkillLv or 1]
    local params = {}
    for k, v in pairs(values) do
        local vType = cfg.valuesType[k]
        local valueStr = self:getBulletValueStr(v,vType)
        table.insert(params, valueStr) 
    end
    return getlocal("dockRefit_skillDesc_"..cfg.skillType,params)
end

-- 武器炮弹描述
function dockRefitVoApi:getBulletDesc(bSkillKey,percent)
    local cfg = self:getBulletCfg(bSkillKey)
    local per = percent or cfg.purifyInit
    local params = {}

    local function checkValueNeedPercent(idx)
        for k, v in pairs(cfg.purifyIndex) do
            if idx == v then
                return true
            end
        end
        return false
    end
    -- print("bSkillKey == ",bSkillKey,percent,type(percent))
    for k, v in pairs(cfg.values) do
        local vType = cfg.valuesType[k]
        -- print("k === ",k)
        local value = checkValueNeedPercent(k) == true and v * per or v
        local valueStr = self:getBulletValueStr(value,vType)
        table.insert(params, valueStr) 
    end

    return getlocal("dockRefit_skillDesc_"..cfg.skillType,params)
end

-- 武器组合技能描述
function dockRefitVoApi:getGroupSkillDesc(wKey,gSkillKey)
    local cfg = self:getGroupSkillCfg(wKey,gSkillKey)
    local params = {}
    for k, v in pairs(cfg.values) do
        local vType = cfg.valuesType[k]
        local valueStr = self:getBulletValueStr(v,vType)
        table.insert(params, valueStr)
    end
    return getlocal("dockRefit_skillDesc_"..cfg.skillDes,params)
end

-- 武器主技能的真实等级
function dockRefitVoApi:getWeaponSkillLv(wData)
    local cfg = self:getWeaponCfg(wData.key)
    return cfg.skillLv[wData.lv or 1]
end

-- 武器主技能的最大等级
function dockRefitVoApi:getWeaponSkillMaxLv(wData)
    local cfg = self:getWeaponCfg(wData.key)
    return cfg.skillLv[#cfg.skillLv]
end

-- 武器主技能的生效等级（组合技能有加成）
function dockRefitVoApi:getWeaponSkillActiveLv(wData)
    local realLv = self:getWeaponSkillLv(wData)
    local gSkillKey = self:getWeaponActiveGroupSkillKey(wData.key,wData)
    if gSkillKey then
        local gSkillCfg = self:getGroupSkillCfg(wData.key,gSkillKey)
        if gSkillCfg.skillType == 204 and self:getWeaponSkillKey(wData.key) == gSkillCfg.values[1] then
            return realLv + gSkillCfg.values[2]
        end 
    end
    return realLv
end

function dockRefitVoApi:getGroupSkillCfg(wKey,gSkillKey)
    if gSkillKey then
        return self:getCfg("gSkillList")[wKey][gSkillKey]
    else
        return self:getCfg("gSkillList")[wKey]
    end
end

function dockRefitVoApi:getWeaponGroupSkillPic(gSkillKey)
    return "dockRefit_skillIcon_"..gSkillKey..".png"
end

-- 获取此武器当前生效的组合技能
function dockRefitVoApi:getWeaponActiveGroupSkillKey(wKey,wData)
    local data = wData or self:getWeaponList(wKey)
    if data then
        local bulletNum = {0, 0}
        if data.gunBullet then
            for k, v in pairs(data.gunBullet) do
                local cfg = self:getBulletCfg(k)
                bulletNum[cfg.bullet] = bulletNum[cfg.bullet] + 1
            end
        end
        local cfg = self:getGroupSkillCfg(wKey)
        if cfg then
            for k, v in pairs(cfg) do
                if v.group[1] == bulletNum[1] and v.group[2] == bulletNum[2] then
                    return k
                end
            end
        end
    end
end

function dockRefitVoApi:getEquipWeaponGroupSkill()
    local bRet = {}
    local equipList = self:getWeaponEquipList()
    if equipList then -- 当前装备的武器
        for k, v in pairs(equipList) do
            if v ~= 0 then
                local wData = self:getWeaponList(v)
                if wData then
                    local gSkillKey = dockRefitVoApi:getWeaponActiveGroupSkillKey(wData.key,wData)
                    table.insert(bRet, gSkillKey)
                end
            end
        end
    end
    return bRet
end

function dockRefitVoApi:getGroupSkillIcon(wData)
    local gSkillKey = self:getWeaponActiveGroupSkillKey(wData.key,wData)
    if gSkillKey == nil then
        do return end
    end
    local pic = self:getWeaponGroupSkillPic(gSkillKey)
    local iconSp = CCSprite:createWithSpriteFrameName(pic)

    local cfg = self:getWeaponCfg(wData.key)
    local gunSkillMaxNum = #cfg.advancedSkill
    local gunPosTb = G_getIconSequencePosx(2,13,G_getW(iconSp)/2,gunSkillMaxNum)
    for gunPos = 1, gunSkillMaxNum, 1 do
        G_addSp(iconSp, ccp(gunPosTb[gunPos],12), "dockRefit_weaponGunColor_"..self:getWeaponBulletId(wData,gunPos)..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    end
    return iconSp
end

-- 获取单个武器的总强度
function dockRefitVoApi:getWeaponPower(wData)
    local cfg = self:getWeaponCfg(wData.key)
    local bRet = cfg.strengthUnit * (wData.lv or 1) -- 武器本身强度
    local wSkillLv = self:getWeaponSkillLv(wData)
    local wSkillCfg = self:getWeaponSkillCfg(cfg.skill)
    bRet = bRet + wSkillCfg.strength[wSkillLv] -- 武器技能等级强度
    local bulletList = self:getGunSkillList(wData)
    for k, v in pairs(bulletList) do -- 炮弹强度
        local bSkillCfg = self:getBulletCfg(v)
        bRet = bRet + bSkillCfg.strength * self:getBulletValuePurifyPercent(v,wData)
    end
    local gSkillKey = self:getWeaponActiveGroupSkillKey(wData.key,wData)
    if gSkillKey then
        local gSkillCfg = self:getGroupSkillCfg(wData.key,gSkillKey)
        bRet = bRet + gSkillCfg.strength -- 组合技能强度
    end
    return math.floor(bRet)
end

-- 获取此系统总强度
function dockRefitVoApi:getTotalPower()
    local bRet = 0
    local equipList = self:getWeaponEquipList()
    if equipList then -- 当前装备的武器
        for k, v in pairs(equipList) do
            if v ~= 0 then
                local wData = self:getWeaponList(v)
                if wData then
                    bRet = bRet + self:getWeaponPower(wData)
                end
            end
        end
    end
    -- 图鉴属性强度
    local score = self:getBookStarNum()
    local cfg = self:getCfg("bookList")
    for k, v in pairs(cfg) do
        if score >= v.score then
            bRet = bRet + v.strength
        end
    end
    return bRet
end

-- 获取此系统总属性加成
function dockRefitVoApi:getAllAtt(exceptGroupSkill)
    local bRet = {}
    local equipList = self:getWeaponEquipList()
    if equipList then -- 当前装备的武器
        for k, v in pairs(equipList) do
            if v ~= 0 then
                local wData = self:getWeaponList(v)
                if wData then
                    local att = self:getWeaponBaseAtt(wData.key,wData.lv)
                    for kk, vv in pairs(att) do
                        if bRet[kk] == nil then
                            bRet[kk] = 0
                        end
                        bRet[kk] = bRet[kk] + vv
                    end
                    if exceptGroupSkill ~= true and wData.key == "w20" then
                        local sg201AddAtt = self:getWeaponGroupSkillAddAttForSg201(wData)
                        for kk, vv in pairs(sg201AddAtt) do
                            if bRet[kk] == nil then
                                bRet[kk] = 0
                            end
                            bRet[kk] = bRet[kk] + vv
                        end
                    end
                end
            end
        end
    end
    local bookAtt = self:getBookAddAtt()
    for k, v in pairs(bookAtt) do
        if bRet[k] == nil then
            bRet[k] = 0
        end
        bRet[k] = bRet[k] + v
    end
    return bRet
end

-- 该碎片是否可分解
function dockRefitVoApi:checkCanDecompose(fKey)
    local cfg = self:getCfg("fragList")[fKey]
    local wKey = cfg.wid
    local wData = self:getWeaponList(wKey)
    if wData == nil then -- 没有该武器
        return false
    end
    if self:checkWeaponUpgradeMax(wKey) == false then -- 等级没满
        return false
    end
    local bSkillList = self:getGunSkillList(wData)
    for k, v in pairs(bSkillList) do
        if self:getBulletValuePurifyMax(v,wData) < 1 then
            return false
        end
    end
    return true
end

function dockRefitVoApi:getEquipWeaponData(idx)
    local wKey = self:getWeaponEquipList(idx)
    if wKey and wKey ~= 0 then
        return self:getWeaponList(wKey)
    end
end

function dockRefitVoApi:getPowerClassPercent(idx)
    local percent, num = 0, 0
    if idx == 1 then -- 武器品质
        local equipNum = self:getCfg("equipNums")
        local maxQ = self:getCfg("wMaxQuality")
        local total = equipNum * maxQ
        local score = 0
        for i = 1, equipNum, 1 do
            local wKey = self:getWeaponEquipList(i)
            if wKey and wKey ~= 0 then
                local cfg = self:getWeaponCfg(wKey)
                score = score + cfg.quality
                if cfg.quality < maxQ then
                    num = num + 1
                end
            end
        end
        if total > 0 then
            percent = score / total
        end
    elseif idx == 2 then -- 武器等级
        local equipNum = self:getCfg("equipNums")
        local maxL = self:getCfg("wMaxLevel")
        local total = equipNum * maxL
        local score = 0
        for i = 1, equipNum, 1 do
            local wData = self:getEquipWeaponData(i)
            if wData then
                score = score + wData.lv
            end
        end
        if total > 0 then
            percent = score / total
            num = total - score
        end
    elseif idx == 3 then -- 洗练进度
        local equipNum = self:getCfg("equipNums")
        local total = self:getCfg("wMaxPurify") * 100
        local score = 0
        for i = 1, equipNum, 1 do
            local wData = self:getEquipWeaponData(i)
            if wData then
                local bSkillList = self:getGunSkillList(wData)
                for k, v in pairs(bSkillList) do
                    score = score + dockRefitVoApi:getBulletValuePurifyPercent(v,wData) * 100
                end
            end
        end
        if total > 0 then
            percent = score / total
            num = total - score
        end
    end
    return percent, num
end

function dockRefitVoApi:checkHasWeaponCanCompose()
    if self.fragmentList then
        for k, v in pairs(self.fragmentList) do
            local fCfg = self:getCfg("fragList")[k]
            if fCfg then
                 -- 碎片数量满足合成条件
                if v >= fCfg.composeNums then
                    if self:getWeaponList(k) ~= nil then -- 武器详细数据非空，判断是否已经拥有该武器
                        return true
                    end
                end
            end
        end
    end
    return false
end

function dockRefitVoApi:checkBuildFirstUnlock()
    if G_getCache("dockRefit_buildFirstUnlock") == "1" then
        return false
    end
    return true
end

-- 获取
function dockRefitVoApi:getWeaponBuffAdd(wKey,wSkillKey,bSkillKey)
    local bRet = 0
    if self:checkOpen() == false or self:checkWeaponIsEquiped(wKey) == false then
        return bRet
    end
    local wData = self:getWeaponList(wKey)
    if wData then
        if wSkillKey then
            local skillCfg = self:getWeaponSkillCfg(wSkillKey)
            local skillLv = self:getWeaponSkillActiveLv(wData)
            bRet = skillCfg.values[skillLv][1]
        elseif bSkillKey and wData.gunBullet and wData.gunBullet[bSkillKey] then
            local bSkillCfg = self:getBulletCfg(bSkillKey)
            bRet = wData.gunBullet[bSkillKey][bSkillCfg.purifyIndex[1]]
        end
    end
    return bRet
end

-- 内矿资源仓库容量加成
function dockRefitVoApi:getResCapacityAddBuff()
    return self:getWeaponBuffAdd("w4",nil,"s411")
end

-- 世界地图行军速度加成
function dockRefitVoApi:getTroopSpeedAddBuff()
    return self:getWeaponBuffAdd("w4","s4")
end

-- 内矿资源生产速度加成
function dockRefitVoApi:getResProduceSpeedAddBuff()
    return self:getWeaponBuffAdd("w4",nil,"s412")
end

-- 出征载重加成
function dockRefitVoApi:getTroopCarryAddBuff()
    local skillAdd = self:getWeaponBuffAdd("w8","s8")
    local fleetTypeAdd = {["1"]=skillAdd, ["2"]=skillAdd, ["4"]=skillAdd, ["8"]=skillAdd}
    local bSkillTb = {"s811","s812","s821","s822"}
    for k, v in pairs(bSkillTb) do
        local bSkillCfg = self:getBulletCfg(v)
        local value = self:getWeaponBuffAdd("w8",nil,v)
        for i = 2, 3, 1 do
            local key = tostring(bSkillCfg.values[i])
            fleetTypeAdd[key] = fleetTypeAdd[key] + value
        end
    end
    return fleetTypeAdd
end

-- 武器的组合技能增加属性(gs201)
function dockRefitVoApi:getWeaponGroupSkillAddAttForSg201(wData)
    local bRet = {}
    local gsKey = self:getWeaponActiveGroupSkillKey(wData.key,wData)
    if gsKey == "sg201" then
        local cfg = self:getGroupSkillCfg(wData.key, gsKey)
        bRet[cfg.values[1]] = cfg.values[2]
    end
    return bRet
end

function dockRefitVoApi:getLotterData(idx)
    if self.dockInfo and self.dockInfo.draw then
        return self.dockInfo.draw[idx] or 0
    end
    return 0
end

-- 当天累积的抽奖次数(不算免费的)
function dockRefitVoApi:getLotteryNum()
    return self:getLotterData(1)
end

-- 当天剩余的抽奖次数
function dockRefitVoApi:getTodayLeftLotterNum()
    local num = self:getCfg("drawNums") - self:getLotteryNum()
    if num < 0 then
        num = 0
    end
    return num
end

-- 当天剩余的免费抽奖次数
function dockRefitVoApi:getLotteryFreeLeftNum()
    local num = self:getCfg("freeDraw")
    return num - self:getLotterData(2)
end

-- 累积的抽奖次数（算免费的,跨天不重置）
function dockRefitVoApi:getLotteryNumTotal()
    return self:getLotterData(3)
end

-- 可以领取的宝箱数量
function dockRefitVoApi:getLotteryBoxNum()
    local lNum = self:getLotteryNumTotal()
    local per = self:getCfg("bdLimit")
    return math.floor(lNum / per)
end

-- 上一次重置抽奖数据的时间戳
function dockRefitVoApi:getLotteryLastTime()
    return self:getLotterData(4)
end

function dockRefitVoApi:resetLotteryData()
    if self.dockInfo and self.dockInfo.draw then
        self.dockInfo.draw[1] = 0
        self.dockInfo.draw[2] = 0
        self.dockInfo.draw[4] = G_getWeeTs(base.serverTime + 3600*3)
    end
end

function dockRefitVoApi:checkLotteryCanFreeAndReward()
    if self:getLotteryFreeLeftNum() > 0 then
        return true
    end
    if self:getLotteryBoxNum() > 0 then
        return true
    end
    return false
end