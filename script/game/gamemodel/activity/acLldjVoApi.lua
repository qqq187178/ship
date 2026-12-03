acLldjVoApi={
}

function acLldjVoApi:getVo()
	return activityVoApi:getActivityVo("lldj")
end
--清理
function acLldjVoApi:clear()
    self.reportVoList = nil
    self.flag = nil
    local vo = self:getVo()
    vo:clear() --清理数据
end

--是否开启
function acLldjVoApi:isOpen()
    --在活动时间内，并且等级满足限制
    local vo = self:getVo()
    if vo then
        local startTime = vo.st
        local endTime = vo.et
        if vo._activeCfg and startTime and endTime and base.serverTime >= startTime and base.serverTime < endTime then
            local limitLv = vo._activeCfg.lv
            local level = playerVoApi:getPlayerLevel()
            if level >= limitLv then 
                return true
            end
        end
    end
end

function acLldjVoApi:main(layerNum, ver)
    self:openMainDialog(layerNum)
end
--打开主界面
function acLldjVoApi:openMainDialog(layerNum)
    self:getInfo(function()
        
        local acTitle="lldj_title"
        local openDialog=acLldjMainDialog:new()
        local tabTb = {}
        local vd = openDialog:init("panelBg.png", true, CCSizeMake(640, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
        sceneGame:addChild(vd,layerNum)


        --进入活动人数
        local vo = self:getVo()
        if vo and vo.st then
            local saveKey = string.format("zid%s.uid%s.acLldj.join.num", tostring(base.curZoneID), tostring(playerVoApi:getUid()))
            local str = CCUserDefault:sharedUserDefault():getStringForKey(saveKey)
            local flag = 0
            if str and str ~= "" then
                local tb = G_Json.decode(str)
                if tonumber(tb.st) == tonumber(vo.st) then
                    flag = tonumber(tb.flag)
                end
            end
            if flag == 0 then 
                G_dadian2("ac_lldj_player_num", 1)

                local tb = {st = vo.st, flag = 1}
                CCUserDefault:sharedUserDefault():setStringForKey(saveKey, G_Json.encode(tb))
                CCUserDefault:sharedUserDefault():flush()
            end
        end
    end)
end

--打开选择界面
function acLldjVoApi:openSelectDialog(layerNum, lun)
    require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjSelectDialog"
    local acTitle="lldj_select_title"
    local openDialog=acLldjSelectDialog:new(lun)
    local tabTb = {}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(640, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
    sceneGame:addChild(vd,layerNum)
end
--打开兑换商店
function acLldjVoApi:openMainShop(layerNum)
    self:getInfo(function(ranklist)
        require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjShopDialog"
        local acTitle="activity_hljb_tabTwoTitle"
        local openDialog=acLldjShopDialog:new()
        local tabTb = {}
        local vd = openDialog:init("panelBg.png", true, CCSizeMake(640, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
        sceneGame:addChild(vd,layerNum)
    end)
end

--打开任务界面
function acLldjVoApi:openTaskDialog(layerNum, data)
    require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjTaskDialog"
    local acTitle="task"
    local openDialog=acLldjTaskDialog:new(data)
    local tabTb = {}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(640, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
    sceneGame:addChild(vd,layerNum)
end

--打开竞技场排行
function acLldjVoApi:openJjcRankDialog(layerNum)
    local themeInfo = acLldjVoApi:getCurrentTheme()
    self:getRank(themeInfo.selectThemeIdx, function(ranklist)
        require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjJjcRankDialog"
        local acTitle="mainRank"
        local openDialog=acLldjJjcRankDialog:new(ranklist)
        local tabTb = {}
        local vd = openDialog:init("panelBg.png", true, CCSizeMake(640, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
        sceneGame:addChild(vd,layerNum)
    end)
end

--打开挑战界面
function acLldjVoApi:openJjcChallengeDialog(layerNum)
     self:matching(function(ranklist)
        require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjJjcChallengeDialog"
        local acTitle="lldj_jjc"
        local openDialog=acLldjJjcChallengeDialog:new()
        local tabTb = {}
        local vd = openDialog:init("panelBg.png", true, CCSizeMake(640, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
        sceneGame:addChild(vd,layerNum)
    end)
end

--打开布阵界面
function acLldjVoApi:openSetTroopsDialog(layerNum, fromType)
    require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjSetTroopsDialog"
    local td = acLldjSetTroopsDialog:new(fromType)
    local titleStr = getlocal("lldj_jjc_chall_layout")
    local tabTitleTb = {}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), 
            CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTitleTb, nil, nil, titleStr, true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

--打开战报列表
function acLldjVoApi:openReportListDialog(layerNum)
    self:getReportList(function()
        local vo = self:getVo()
        local reportList = vo:getReportList()
        if #reportList == 0 then
            G_showTipsDialog(getlocal("lldj_battlereport_null"))
            do return end
        end

        for k, v in pairs(reportList) do
            self:setReportVo(v)
        end

        require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjReportListDialog"
        local td = acLldjReportListDialog:new()
        local titleStr = getlocal("allianceWar_battleReport")
        local tabTitleTb = {}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), 
                CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTitleTb, nil, nil, titleStr, true, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end)
end

--打开战报详情界面
function acLldjVoApi:openReportDialog(id, layerNum)
    self:readreport(id, function(rData)
        
        if self.reportVoList and self.reportVoList[id] then
            self.reportVoList[id]:setReportVo(rData)

            require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjReportDetailDialog"
            -- local layerNum=self.layerNum+1
            local td=acLldjReportDetailDialog:new(layerNum,self.reportVoList[id], nil, G_FIGHT_TYPE_LLDJ)
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("arena_report_title"),false,layerNum)
            sceneGame:addChild(dialog,layerNum)

            self.flag=0
        end
    end)
end

--打开特惠礼包
function acLldjVoApi:openSuperGiftDialog(layerNum)
    -- local acLldjSuperGiftDialog = require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjSuperGiftDialog"
    -- local td = acLldjSuperGiftDialog:create(layerNum)
    -- local titleStr = getlocal("activity_pjgx_special_bag")
    -- local tabTitleTb = {}
    -- local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), 
    --         CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTitleTb, nil, nil, titleStr, true, layerNum)
    -- sceneGame:addChild(dialog, layerNum)

    require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjSuperGiftDialog"
    local acTitle="activity_pjgx_special_bag"
    local openDialog=acLldjSuperGiftDialog:new()
    local tabTb = {}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(640, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
    sceneGame:addChild(vd,layerNum)
end

--打开选择界面的奖励预览
function acLldjVoApi:openSelectPreview(layerNum, titleStr, titleSize, rewardList, desTb, showType )
    local previewReward = require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/previewReward"
    previewReward:ctor(layerNum, titleStr, titleSize, rewardList, desTb, showType )
end
--选择主题后给奖励的界面
function acLldjVoApi:openShowSelectReward(layerNum, reward)
    require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/selectGetReward"

    local td = selectGetReward:new(reward)
    td:init({layerNum=layerNum})
end

--打开部队详细信息
function acLldjVoApi:openTroopShow(layerNum, data, parent)
    require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/troopShowDialog"
    local td=troopShowDialog:new()
    td:init(layerNum,parent,data[7])
end

--打开积分排行榜的奖励预览
function acLldjVoApi:openRankPreview(layerNum, rankList, openType, tabIdx)
    require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/rankPreview"
    local td = rankPreview:new()
    local dataTb={rankList=rankList, openType=openType, tabIdx=tabIdx}
    local params = {width = 600, height = 680, layerNum = layerNum, parent = self, titleStr = getlocal("activity_fightRank_rankReward"), dataTb=dataTb, noTouch=true}
    td:init(params)
end

--打开宝箱的奖励预览
function acLldjVoApi:openBoxPreview(layerNum, titleStr,titleSize, rewardList )
    local boxPreview = require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/boxPreview"
    boxPreview:create(layerNum, titleStr,titleSize, rewardList )
end

--打开超级特惠选择礼品界面
function acLldjVoApi:openSelectGift(layerNum,data, shopCfg)
    require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/selectPoolDialog"
    local td = selectPoolDialog:new()
    td:init(layerNum, CCSizeMake(530, 750), data, shopCfg)
end

--打开兑换商店数量选择界面
function acLldjVoApi:openShopSelect(layerNum, data, buyCallBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/shopSelectNumDialog"
    local td = shopSelectNumDialog:new()
    td:init(layerNum, data, buyCallBack)
end

--初始化
function acLldjVoApi:getInfo(callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo.tinfo=nil
            vo:refreshData(sData.data.experi)
            vo:getTaskInfo() --这里算下红点
            if callback then
                callback()
            end
        end
    end
    socketHelper:sendReq("experi.experi.get",{},requestCallback)
end

--获取战报列表
function acLldjVoApi:getReportList(callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:refreshReportData(sData.data)
            if callback then
                callback()
            end
        end
    end
    socketHelper:sendReq("experi.experi.getreport",{},requestCallback)
end

--战报详细信息
function acLldjVoApi:readreport(id, callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            -- local vo = self:getVo()
            -- vo:refreshReportData(sData.data)
            if callback then
                callback(sData.data)
            end
        end
    end
    socketHelper:sendReq("experi.experi.readreport",{id = id},requestCallback)
end

--领取奖励
function acLldjVoApi:taskreward(id, callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:refreshData(sData.data.experi)
            if callback then
                callback()
            end
            FormatItem2(sData.data.reward, true, true)
        end
    end
    socketHelper:sendReq("experi.experi.taskreward",{id = id},requestCallback)
end

--代币商店购买
--"id":1,
--"num":2  配置里的key 数量
function acLldjVoApi:shopbuy(costTb, id, num,  callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:refreshData(sData.data.experi)
            if costTb[1]==1 then
                bagVoApi:useItemNumId(6663,costTb[2])
            elseif costTb[1]==2 then
                playerVoApi:setGems(playerVoApi:getGems()-costTb[2])
            end

            if callback then
                callback()
            end
            FormatItem2(sData.data.reward, true, true)

            G_dadian2(string.format("acLldj.item%d.buyNum", id), num) --购买次数打点

            if vo and vo.st then
                local saveKey = string.format("zid%s.uid%s.acLldj.item%s.shopbuyplayernum", tostring(base.curZoneID), tostring(playerVoApi:getUid()), tostring(id))
                local str = CCUserDefault:sharedUserDefault():getStringForKey(saveKey)
                local flag = 0
                if str and str ~= "" then
                    local tb = G_Json.decode(str)
                    if tonumber(tb.st) == tonumber(vo.st) then
                        flag = tonumber(tb.flag)
                    end
                end
                if flag == 0 then 
                    G_dadian2(string.format("acLldj.item%s.playerNum", tostring(id)), 1) --购买人数打点

                    local tb = {st = vo.st, flag = 1}
                    CCUserDefault:sharedUserDefault():setStringForKey(saveKey, G_Json.encode(tb))
                    CCUserDefault:sharedUserDefault():flush()
                end
            end
        end
    end
    socketHelper:sendReq("experi.experi.shopbuy",{id = id, num = num},requestCallback)
end

--获取排行榜
-- 1-3是三个主题的
-- 4是任务排行榜
-- old :1全都返回
function acLldjVoApi:getRank(rank,callback, old)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo.tinfo=nil
            vo:refreshData(sData.data.experi)
            vo:getTaskInfo() --这里算下红点
            if callback then
                callback(sData.data.ranklist)
            end
        end
    end
    socketHelper:sendReq("experi.experi.rank",{rank = rank, old = old },requestCallback)
end

--设置主题
--theme 主题的Id: 1, 2
function acLldjVoApi:setTheme(theme, callback)
    local vo = self:getVo()
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            vo:refreshData(sData.data.experi)
            if callback then
                callback(sData.data.reward)
            end
            --加上奖励
            if sData.data and sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
        end
    end
    socketHelper:sendReq("experi.experi.theme",{theme = theme},requestCallback)

    --打点 主题
    local sendKey = "ac_lldj_" .. tostring(theme)
    G_dadian2(sendKey, 1)
end

--匹配对手
function acLldjVoApi:matching(callback)
    local vo = self:getVo()
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            vo:refreshData(sData.data.experi)
            if callback then
                callback()
            end
        end
    end
    socketHelper:sendReq("experi.experi.matching",{},requestCallback)
end

--购买挑战次数
function acLldjVoApi:buyenergy(gems, callback)
    local vo = self:getVo()
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            vo:refreshData(sData.data.experi)
            if callback then
                callback()
            end
            G_dadian2("lldj_buyenergy", 1) --购买体力人数/次数
        end
    end
    socketHelper:sendReq("experi.experi.buyenergy",{gems = gems},requestCallback)
end

--战斗
--attack: 战斗列表中的key
function acLldjVoApi:battle(attack, callback)
    local vo = self:getVo()
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            vo:refreshData(sData.data.experi)
            if callback then
                callback(sData.data)
            end
            
            eventDispatcher:dispatchEvent("lldj.JjcChallenge.refresh", nil) --匹配页面      
        end
    end
    socketHelper:sendReq("experi.experi.battle",{attack = attack},requestCallback)
end

function acLldjVoApi:canReward()

end

--获取主题
function acLldjVoApi:getTheme()
    local vo = self:getVo()
    return vo:getTheme()
end

--获取主题的配置
function acLldjVoApi:getThemeCfg()
    local vo = self:getVo()
    return vo:getThemeCfg()
end

--获取活动结束时间
function acLldjVoApi:getStEt()
    local vo = self:getVo()
    return vo:getStEt()
end

--获取部队信息
function acLldjVoApi:getTinfo()
    local vo = self:getVo()
    return vo:getTinfo()
end


--获取互动倒计时
function acLldjVoApi:getLeftTime()
    local leftTime = self:getStEt().et - base.serverTime + 60
    local timeStr = getlocal("lldj_main_leftTime") ..  G_formatActiveDate(leftTime)
    return timeStr
end

--获取系统剩余生效时间
function acLldjVoApi:getSysLeftTime()
    local vo = self:getVo()
    local timeTb = vo:getStEt()
    local st = G_getWeeTs(timeTb.st) 
    local passTime = base.serverTime - st
    local endTime = 0 --结束的时间
    local isEnd = false
    if passTime >= 2 * 24 * 60 * 60 and passTime < 4 * 24 * 60 * 60  then --3-4天
        endTime = st + 4 * 24 * 60 * 60 
    elseif passTime < 2 * 24 * 60 * 60 then -- 1-2天
        endTime = st + 2 * 24 * 60 * 60 
    elseif passTime >= 4 * 24 * 60 * 60 and passTime < 6 * 24 * 60 * 60  then --5-6天
        endTime = st + 6 * 24 * 60 * 60 
    else
        isEnd = true
    end

    local leftTime = endTime - base.serverTime
    if leftTime < 0 then 
        leftTime = 0
    end
    local timeStr = getlocal("lldj_jjc_leftTime", {G_formatActiveDate(leftTime)})    
    return timeStr, isEnd
end


--特惠礼包购买后待领取
function acLldjVoApi:getZgr()
    local zgr=self:getVo().zgr or {{},{},{}}
    return zgr[self:getCurrentTheme().lun] or {}
end

--获取当前的主题
function acLldjVoApi:getCurrentTheme()
    local vo = self:getVo()
    local themeCfg = vo:getThemeCfg() --配置表
    local theme = vo:getTheme() --1-4天的顺序
    local timeTb = vo:getStEt()
    local passTime = base.serverTime - G_getWeeTs(timeTb.st)
    local selectThemeIdx = -1 --选择的主题: -1代表没选主题
    local lun = 1
    if passTime >= 4 * 24 * 60 * 60 then --当前是第五天不要进入选择界面
        selectThemeIdx = 3
        if passTime >= 6 * 24 * 60 * 60 then 
            lun = -1
        else
            lun = 3
        end
    else
        --1-2天
        if passTime < 2 * 24 * 60 * 60 then 
            selectThemeIdx = theme[1] or -1
            lun = 1
        else --3-4天 
            selectThemeIdx = theme[2] or -1
            lun = 2
        end
    end
    
    --寻找生效系统
    local currentCfg = themeCfg[selectThemeIdx]
    local sysIdTb = {} --生效的系统的id
    if currentCfg and currentCfg.id and next(currentCfg.id) then 
        for kk, id in ipairs(currentCfg.id) do
            table.insert(sysIdTb, id)
        end
    end

    local info = {}
        info.selectThemeIdx = selectThemeIdx
        info.pic = vo:getThemeById(selectThemeIdx).pic     --寻找主题图
        info.sysIdTb = sysIdTb
        info.lun = lun
    return info
end

--获取现在开放的系统
--本期生效系统（1=海兵方阵，2=异星科技）
function acLldjVoApi:getCurrentSysOpened()
    local theme = self:getCurrentTheme()

    -- 主题顺序1，2，3代表的意思要跟这里一致，这里是用来禁用设置部队界面的部队的，可以改顺序，不要删除，不然就禁用不了了
    local sysKeyTb = {"armor", "alien", "alienWeapon", "alienArms", "tactical", "WarDirector", "superEquip", "medal", "plane", "tender", "accessory", "minister", "aitroops", "hero", "armyUnifor", "airship", "armyFormation", "dormitory", "warTale", "dockRefit", "warTech", "strategyCenter"}

    local openedTb = {}

    for k, v in pairs(sysKeyTb) do
        openedTb[v] = false
        for k2,v2 in pairs(theme.sysIdTb) do
            if v2==k then
                openedTb[v] = true
            end
        end
    end
    return openedTb
end

-- 获取当前版本配置各主题的标题文本
function acLldjVoApi:getThemeTitleTb()
    local themeTitleTb = {}
    local tiCfg = self:getCfg().ti
    for k, v in pairs(tiCfg) do
        local tid = v.id
        if #tid == 1 then
            themeTitleTb[k] = getlocal("lldj_theme_name_"..tid[1])
        else
            themeTitleTb[k] = getlocal("lldj_theme_name_1_2")
        end
    end
    return themeTitleTb
end

function acLldjVoApi:getFightResultFailTb()
    local showTb={}
    local openTb=self:getCurrentTheme().sysIdTb
    G_dayin(openTb)
    for k,v in pairs(openTb) do
        print("jsdljfdslfjdslfj", v, v==1, v=="1")
        if v==1 then
            table.insert(showTb, 2)
        elseif v==2 then
            table.insert(showTb, 6)
        end
    end
    return showTb
end

function acLldjVoApi:getCfg()
    local vo = self:getVo()
    return vo._activeCfg
end

--基础带兵量
function acLldjVoApi:getTroopsNum()
    local cfg = self:getCfg()
    return cfg.dbl
end

function acLldjVoApi:getExchangem()
    local cfg = self:getCfg()
    return cfg.exchange
end

function acLldjVoApi:getTroopsLevel()
    local cfg = self:getCfg()
    return cfg.troopLevel
end

--生效系统增加的带兵量
function acLldjVoApi:getAddTroopsNum()
    local bType = G_FIGHT_TYPE_LLDJ

    local addTroopsNum = 0

    local openedTb = self:getCurrentSysOpened()

    -- 海兵方阵套装加带兵量
    local armorTroopsAdd = 0
    if armorMatrixVoApi:checkArmorShopOpen()==true and openedTb['armor'] then
        armorTroopsAdd = armorMatrixVoApi:getSuitAddTroopNum()
    end
    
    -- 异星战略加带兵量
    local alienArmsTroopNum = 0
    if alienArmsVoApi:isOpen()==true  and openedTb['alien'] then
        alienArmsTroopNum = alienArmsVoApi:getAddTroopsNum()
    end

    local troopsAdd = 0
    local equipColor = 0
    if openedTb['superEquip'] then
        local equipId = superEquipVoApi:getTmpEquip(bType)
        troopsAdd,equipColor = superEquipVoApi:getTroopsAddById(equipId)
    end

    -- 内政官 海兵方阵建筑加带兵量
    local ministerTroopNum = 0
    if heroMinisterVoApi:isOpen()==true and openedTb['minister'] then
        ministerTroopNum = heroMinisterVoApi:getTroopNumAdd()
    end

    -- 天梯科技增加的带兵量
    local warTechAdd = 0
    if warTechVoApi:checkOpen(false) == true then
        if openedTb["warTech"] then
            local a, b = warTechVoApi:getAttTb(bType)
            warTechAdd = b
        else
            warTechAdd = warTechVoApi:getTroopsAddNum_battle(bType)
        end
    end

    -- 阵型大厅增加的带兵量
    local armyFormationAdd = 0
    if armyFormationVoApi:checkSysOpen() == true and openedTb['armyFormation'] then
        armyFormationAdd = armyFormationVoApi:getAddTroopsNum()
    end

    addTroopsNum = armorTroopsAdd + alienArmsTroopNum + troopsAdd + warTechAdd + ministerTroopNum + armyFormationAdd

    return addTroopsNum
end

function acLldjVoApi:getTotalTroops()
    return self:getTroopsNum() + self:getAddTroopsNum()
end

--设置部队
function acLldjVoApi:setTroops(troops, callback)
    local vo = self:getVo()
    local function requestCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret then
            vo:refreshData(sData.data.experi)
            if callback then
                callback()
            end
        end
    end

    socketHelper:sendReq("experi.experi.setinfo", troops, requestCallback)
end

--获取部队信息
function acLldjVoApi:formatTroops()
    local vo = self:getVo()
    vo:formatTroops(vo.tinfo)
end

function acLldjVoApi:getFightNumStr( ... )
    local openedTb = self:getCurrentSysOpened()

    local troopNumStr = playerVoApi:getTotalTroops(self.type).."=(".."0"
    troopNumStr = troopNumStr.."+<raycolor><coloryellow>".."0".."<raycolor>"
    troopNumStr = troopNumStr.."+<raycolor><colorblue>".."0".."<raycolor>"
    if base.boomTroops==1 then
        troopNumStr = troopNumStr.."+<raycolor><colorgreen>".."0".."<raycolor>"
    end
    if base.warStatueSwitch == 1 then
        troopNumStr = troopNumStr.."+<raycolor><colorgold>".."0".."<raycolor>"
    end
    if armorMatrixVoApi:checkArmorShopOpen()==true then
        troopNumStr = troopNumStr.."+<raycolor><colorpurple>"..(openedTb['armor'] and armorMatrixVoApi:getSuitAddTroopNum() or 0).."<raycolor>"
    end
    -- 异星战略加带兵量
    if alienArmsVoApi:isOpen()==true then
        troopNumStr = troopNumStr.."+<raycolor><colorred>"..(openedTb['alien'] and alienArmsVoApi:getAddTroopsNum() or 0).."<raycolor>"
    end
    if tacticalVoApi:isShow() == 1 then
        troopNumStr = troopNumStr.."+<raycolor><colorpink>".."0".."<raycolor>"
        troopNumStr = troopNumStr..")"
    end
    if base.superEquipSwitch==1 then
        troopNumStr = troopNumStr.."+<raycolor><colorpurple>".."0".."<raycolor>"
    end

    -- 战机革新临时增加的带兵量
    if planeZjgxVoApi:isSkillTreeSystemOpen() == true then
        troopNumStr = troopNumStr.."+<raycolor><coloryellow>".."0".."<raycolor>"
    end

    -- 飞艇临时增加的带兵量
    if warAirShipVoApi:checkSysOpen() == true then
        troopNumStr = troopNumStr.."+<raycolor><colorgold>".."0".."<raycolor>"
    end

    -- 军阵增加的带兵量
    if armyFormationVoApi:checkSysOpen() == true then
        troopNumStr = troopNumStr.."+<raycolor><colorpink>".."0".."<raycolor>"
    end

    return troopNumStr
end

--正在生效的buff
function acLldjVoApi:getEffectiveBuff()
    local buff = {}
    local vo = self:getVo()
    if vo then
        local cfg = self:getCfg()
        local tkr = vo.tkr or {} --任务奖励id  两个主题的

        local addRate = warTechVoApi:getAddNumByDes(18, vo.st) 
        local themeId = self:getCurrentTheme().selectThemeIdx 
        if themeId == 1 and tkr[1] and tonumber(tkr[1]) > 0 then
            local buffCfg = cfg.jd[themeId][tkr[1]]
            if buffCfg then
                table.insert(buff, {id = buffCfg.id, value = buffCfg.value*(1+addRate)})
            end
        end
        if themeId == 2 and tkr[2] and tonumber(tkr[2]) > 0 then
            local buffCfg = cfg.jd[themeId][tkr[2]]
            if buffCfg then
                table.insert(buff, {id = buffCfg.id, value = buffCfg.value*(1+addRate)})
            end
        end
        if themeId == 3 then
            return {}
        end

        -- if themeId == 3 then --themeId为3是两个主题buff同时生效
        --     if tkr[1] and tonumber(tkr[1]) > 0 then 
        --         local buffCfg = cfg.jd[1][tkr[1]]
        --         if buffCfg then 
        --             table.insert(buff, {id = buffCfg.id, value = buffCfg.value})
        --         end
        --     end
        --     if tkr[2] and tonumber(tkr[2]) > 0 then 
        --         local buffCfg2 = cfg.jd[2][tkr[2]]
        --         if buffCfg2 then 
        --             table.insert(buff, {id = buffCfg2.id, value = buffCfg2.value})
        --         end 
        --     end
        -- end
    end

    return buff
end

function acLldjVoApi:getFlag()
    return self.flag
end
function acLldjVoApi:setFlag(flag)
    self.flag = flag
end

function acLldjVoApi:deleteReport(rid)
    local vo = self:getVo()
    if vo and vo.reportList and next(vo.reportList) then
        for k, v in pairs(vo.reportList) do
            if v.id == rid then
                table.remove(vo.reportList, k)
                if self.reportVoList and self.reportVoList[rid] then
                    self.reportVoList[rid] = nil
                end
            end
        end
    end
end

function acLldjVoApi:setReportVo(info)
    if not self.reportVoList then
        self.reportVoList = {}
    end
    if not self.reportVoList[info.id] then
        require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/acLldjBattleReportVo"
        local reportVo = acLldjBattleReportVo:new()
        reportVo:initWithData(info.id, G_FIGHT_TYPE_LLDJ, {score=info.score, isVictory = info.isvictory, time = info.updated_at, type = 1, enemyName = self:getPlayerNameStr(info.dfname), isRead = true})
        self.reportVoList[info.id] = reportVo
    end
end

function acLldjVoApi:getReportVo(id)
    if self.reportVoList and self.reportVoList[id] then
        return self.reportVoList[id]
    end
    return nil
end

--删除战报
function acLldjVoApi:socketDeleteReport(id, callback)
    socketHelper:sendReq("experi.experi.deletereport",{id = id}, function (fn, data)
        if callback then
            callback(fn, data)
        end
    end)
end

function acLldjVoApi:getPlayerNameStr(name)
    if tonumber(RemoveFirstChar(name)) and string.sub(name, 1, 1) == "m" then --npc
        return G_getNPCName(tonumber(RemoveFirstChar(name)))
    end
    return name
end

function acLldjVoApi:loginCall() 
    if self:isOpen() then 
        self:getInfo()
    end
end

--打开任务进度宝箱奖励预览
function acLldjVoApi:openAcRewardPreview(layerNum, rewardList)
    G_showReward_new(layerNum+1, CCSizeMake(600, 600), nil, nil, {}, {rewardList}, getlocal("ac_jjhd_award"),nil,nil,true)
end

--打开主界面奖励预览
function acLldjVoApi:openMainRewardPreview(layerNum)
    local cfg=self:getCfg().yl
    local tiCfg = self:getCfg().ti
    local titleTb = self:getThemeTitleTb()
    local titleStr1=getlocal("lldj_main_reward_tips", {titleTb[1]})
    local titleStr2=getlocal("lldj_main_reward_tips", {titleTb[2]})
    local titleStr3=getlocal("lldj_main_reward_tips", {titleTb[3]})
    local rdTb={FormatItem(cfg[1].r, true, true), FormatItem(cfg[2].r, true, true), FormatItem(cfg[3].r, true, true)}
    G_showReward_new(layerNum+1, CCSizeMake(600, 600), nil, nil, {titleStr1, titleStr2, titleStr3}, rdTb, getlocal("ac_jjhd_award"),nil,nil,true)
end

--选择主题界面宝箱的奖励预览
function acLldjVoApi:openSelectBoxPreview(layerNum, data)
    require "luascript/script/game/scene/gamedialog/activityAndNote/lldj/selectBoxPreviewDialog"

    local td = selectBoxPreviewDialog:new(data)
    td:init({layerNum=layerNum})
end

-- 添加主题图标上的特效
function acLldjVoApi:addThemeSpEff(parent, pos, themeKey)
    if parent and tolua.cast(parent, "LuaCCSprite") then
        parent:setOpacity(0)
        -- 图标底
        local bgPic = G_addSp(parent, pos, "acLldj_main_iconBg"..themeKey..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
        -- 图标
        local themeIcon = G_addSp(parent, pos, "acLldj_main_icon2_"..themeKey..".png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
        -- 特效
        G_addOneEff(parent, pos, 9, "acLldj_main_icon"..themeKey.."Eff", {delay = 0.15, anchorCcp=ccp(0.5, 0.5), startIdx = 0, childNum=3, isblend=false})
    end
end

function acLldjVoApi:getBtnPrice(info) 
    local payIdx=0
    if G_isGermony() then 
        if info.isActive == true then --2可以折扣价买
            payIdx = info.chargeGEM[2]
        else 
            payIdx = info.chargeGEM[1]
        end
        if info.chargeTypeGEM==1 then
            return G_getMoneyName2(payIdx),true,payIdx
        else
            return payIdx,false,payIdx
        end
    elseif kingBattleVoApi:getPlatId() == "ship_us" and info.chargeTypeNA then
        if info.isActive == true then --2可以折扣价买
            payIdx = info.chargeNA[2]
        else 
            payIdx = info.chargeNA[1]
        end
        if info.chargeTypeNA==1 then
            return G_getMoneyName2(payIdx),true,payIdx
        else
            return payIdx,false,payIdx
        end
    else 
        if info.isActive == true then --2可以折扣价买
            payIdx = info.chargeCN[2]
        else 
            payIdx = info.chargeCN[1]
        end
        if info.chargeTypeCN==1 then
            return G_getMoneyName2(payIdx),true,payIdx
        else
            return payIdx,false,payIdx
        end
    end
end

return acLldjVoApi