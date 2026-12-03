-- 配件精炼 活动api
acZbjldsVoApi={}

function acZbjldsVoApi:getAcVo()
    return activityVoApi:getActivityVo("zbjlds")
end

--清理
function acZbjldsVoApi:clear()
    local vo = self:getVo()
    vo:clear() --清理数据
end

--获取Vo
function acZbjldsVoApi:getVo()
    return self:getAcVo()
end

function acZbjldsVoApi:getCfg()
    require "luascript/script/config/gameconfig/zbjldsCfg"
    if self:getAcVo() == nil then
        return zbjldsCfg.cfg1
    else
        return self:getAcVo().acCfg
    end
end

--是否开启
--只有3是开启
function acZbjldsVoApi:isOpen()
    local vo = self:getVo()
    if vo and vo._activeCfg then
        local startTime = vo.st
        local endTime = vo.et        
        if startTime and endTime and 
            base.serverTime >= startTime and 
            base.serverTime < endTime then

            local limitLv = vo._activeCfg.levelLimit
            local level = playerVoApi:getPlayerLevel()
            if level >= limitLv then 
                return true --活动开启
            else 
                return false, limitLv --活动关闭 因为等级不够
            end
        else 
            return false --活动关闭 因为时间结束
        end
    end
	return false --活动不够 配置等信息不全
end

function acZbjldsVoApi:canReward()
    return self:getAcVo():showFlicker()
end

--打开记录
function acZbjldsVoApi:openRecord(layerNum,parent,callBack)
    local openFunc = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acZbjldsRecordSD"
        local td = acZbjldsRecordSD:new()
        local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("ac_zbjlds_record"), width = 530, height = 620}
        td:init(initData)
    end
    self:report(function()
            openFunc()
        end)
end

--打开排行榜奖励
function acZbjldsVoApi:openRewardShow(layerNum,parent,callBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acZbjldsRankRewardSD"
    local td = acZbjldsRankRewardSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("ac_zbjlds_rewardDisplay"), width = 530, height = 650}
    td:init(initData)
end

--精炼活动排行榜
function acZbjldsVoApi:ranklist(callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:updateSpecialData(sData.data)
            if callback then
                callback()
            end
        end
    end
    socketHelper:zbjlds_rankList(requestCallback)
end

--精炼活动日志
function acZbjldsVoApi:report(callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:updateSpecialData(sData.data)
            if callback then
                callback()
            end
        end
    end
    socketHelper:zbjlds_report(requestCallback)
end

--精炼活动排名奖励
function acZbjldsVoApi:rankreward(callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:updateSpecialData(sData.data.zbjlds)
            activityVoApi:updateShowState(vo)
            if callback then
                callback()
            end
            --加上奖励
            if sData.data and sData.data.reward and sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
        end
    end
    socketHelper:zbjlds_rankReward(requestCallback,self:getMyRank())
end

--精炼活动领取次数奖励
function acZbjldsVoApi:numreward( id, callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:updateSpecialData(sData.data.zbjlds)
            activityVoApi:updateShowState(vo)
            if callback then
                callback()
            end
            --加上奖励
            if sData.data and sData.data.reward and sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
            
            G_dadian2(string.format("acZbjlds_nr%d", tonumber(id)), 1)
        end
    end
    socketHelper:zbjlds_numReward(requestCallback,id)
end

--配件-精炼页签的提示
function acZbjldsVoApi:createOrRemoveRefineTipBanner( parent, layerNum, pos, isCreate )
    if not self:isOpen() then return end --活动没开启

    --背景
    local bannerTag = 1113
    local popTag = 1112
    local acBgScaleX = 0.95

    local acTipBg = parent:getChildByTag(bannerTag)
    if acTipBg and not tolua.isnull(acTipBg) then
        acTipBg:removeFromParentAndCleanup(true)
        acTipBg = nil
    end
    --领奖期不显示
    local _, acStage = self:getVo():getLeftTime()
    if acStage == 2 then return end

    if not isCreate then return end
    local status = 1 --下一次不能必定加强
    local ret = self:getVo():getUpData()
    local acTipStr = nil
    local banPic = nil
    if (ret.showNum + 1) == ret.num then --必定提高
        acTipStr = getlocal("ac_jlds_ac_refine_tab_tip2")
        banPic = "jlds_tip_yellow_bg.png"
        status = 2 --必定提高
    else
        acTipStr = getlocal("ac_jlds_ac_refine_tab_tip", { FormatNumber(ret.num), FormatNumber(ret.showNum), FormatNumber(ret.num)})
        banPic = "jlds_tip_gray_bg.png"
    end

    local acTipBg = G_addSp(parent, pos ,banPic, { scaleX = acBgScaleX, childNum = 10, anchorCcp = ccp(0.5, 1)}) 
    acTipBg:setTag(bannerTag)
    local iPos = ccp( G_getW(acTipBg) - 40, G_getH(acTipBg) * 0.5 )
    --提示按钮  
    local popBgWidth = 350
    local lbPosX = 20

    local removePopFunc = function()
        local popSp = acTipBg:getChildByTag(popTag)
        if popSp and not tolua.isnull(popSp) then
            popSp:removeFromParentAndCleanup(true)
            popSp = nil
        end
    end

    local function showRuleInfo()
        removePopFunc()

        local popSp = G_addSp(acTipBg, ccp( iPos.x - 25, iPos.y + 20), "ui8_orangeArrow.png", { flipY = true, anchorCcp=ccp(0.5, 0)} )
        popSp:setTag(popTag)
        local infoSp = G_addScale9Sp(popSp, ccp( 70 , 15) , "ui8_orangepopkuang.png",
                CCRect(15, 15, 2, 2), CCSizeMake(popBgWidth, 300), {anchorCcp=ccp(1, 0)} )
        local desY = 20
        --描述文字
        for i = 4, 1, -1 do
            local str = getlocal("ac_jlds_ac_refine_tab_i_" .. i)
            local lb = G_addWrapLb(infoSp, ccp( lbPosX, desY ), str, G_getLS(22, 17),
                        popBgWidth - lbPosX * 2 , { lbType = "left", anchorCcp = ccp(0, 0)})
            desY = desY + G_getH(lb)
        end

        desY = desY + 10
        infoSp:setContentSize(CCSizeMake(popBgWidth, desY))
        local centerPos = ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight * 0.5)
        local realPos = popSp:convertToNodeSpace(centerPos)
        --删除弹窗
        G_addScale9Sp(popSp, realPos, "comBlackMask.png", CCRect(3, 3, 1, 1), CCSizeMake( G_VisibleSizeWidth , G_VisibleSizeHeight),
                    {anchorCcp=ccp(0.5, 0.5), opacity = 0, layerNum = layerNum + 1,callFun = function()
                        if not G_checkClickEnable() then
                            do return end
                        else
                            base.setWaitTime = G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        removePopFunc()
                    end } )
    end
    local acIBtn = G_createBotton(acTipBg, iPos,nil,"menuinfoicon.png","menuinfoicon.png","menuinfoicon.png",showRuleInfo, 1, -(layerNum - 1) * 20 - 5, 10, nil, ccp(1, 0.5))
    acIBtn:setScaleX(1/acBgScaleX)
    --提示文字
    local acTipLb = G_addRichLabel(acTipBg, ccp(G_getW(acTipBg) * 0.5, G_getH(acTipBg) - 12 ) , acTipStr, 
            {anchorCcp = ccp(0.5, 1), color = {G_ColorYellowPro, G_ColorRed,G_ColorYellowPro, nil }, 
            fw =  G_getW(acTipBg) * 0.9 , ft =  G_getLS(23, 18), kAlignment = kCCTextAlignmentCenter})
    acTipLb:setScaleX(1/acBgScaleX)

    G_addWrapLb(acTipBg, ccp(G_getW(acTipBg) * 0.5, -10 ), getlocal("ac_jlds_hintLb"), 
                    G_getLS(20, 18), G_getW(acTipBg)-170 , {lbType = "left",fColor=G_ColorRed, anchorCcp = ccp(0.5, 1)})  

    return status
end

--再过几次必然升级？
function acZbjldsVoApi:getUpLeftNum()
    local num = self:getUpTotalNum()
    if self:isOpen() then --活动开启
        local data = self:getVo():getUpData()
        if data.leftNum then
            num = data.leftNum
        end
    end
    return num
end

-- 必然升级需求的精炼总次数
function acZbjldsVoApi:getUpTotalNum()
    local num = 80
    if self:isOpen() then --活动开启
        local data = self:getVo():getUpData()
        if data.num then
            num = data.num
        end
    end
    return num
end

function acZbjldsVoApi:getMyRank()
    local vo = self:getAcVo()
    if vo == nil then
        return 0
    end
    return self:getAcVo():getMyRank()
end

-- 活动是否还在生效,如果领奖期或结束了返回false
function acZbjldsVoApi:checkIsActiveStatus()
    if self:isOpen() == false then
        return false
    end
    local _, status = self:getAcVo():getLeftTime()
    if status == 1 then
        return true
    end
    return false
end

-- 获取活动期时间
function acZbjldsVoApi:getActiveTime()
    if self:getAcVo() == nil then
        return 0,222222222
    end
    local st, et = self:getAcVo().st, self:getAcVo().et
    return st, et - 86400 -- 领奖期一天
end

-- 获取领奖期时间
function acZbjldsVoApi:getRewardTime()
    if self:getAcVo() == nil then
        return 0,222222222
    end
    local et = self:getAcVo().et
    return et - 86400, et -- 领奖期一天
end

function acZbjldsVoApi:showMainDialog(layerNum)
	local acTitle="activity_zbjlds_title"
	local vo=self:getAcVo()
    require("luascript/script/game/scene/gamedialog/activityAndNote/acZbjldsDialog")
    require("luascript/script/game/scene/gamedialog/activityAndNote/acZbjldsTab1")
    require("luascript/script/game/scene/gamedialog/activityAndNote/acZbjldsTab2")
	local openDialog=acZbjldsDialog:new(closeCallFunc)
	self.opendl = openDialog
	local tabTb = {getlocal("ac_zbjlds_tab1"),getlocal("ac_zbjlds_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

function acZbjldsVoApi:getRewardData()
    local haveReward = false --是否有奖励可以领取？

    local vo = self:getAcVo()

    local curNum = vo and vo.v or 0 -- 精炼次数
    local n = vo and vo.n or {} --领取状态
    local sMap = {}
    if next(n) then
        for _, value in pairs(n) do
            sMap[value] = true
        end
    end

    local arr1 = {} --可以领取
    local arr2 = {} --前往
    local arr3 = {} --已经领取
    local scher = G_clone(self:getCfg().scher)
    for id, info in ipairs(scher) do
        info.rewardList = FormatItem(info.r, nil, true)
        local status = 2 --领取状态 领取:1 前往: 2 已领取: 3
        if curNum < info.num then --不满足条件，不可领取
            status = 2
            table.insert(arr2, info)
        else --满足条件
            if sMap[id] then --已经领取
                status = 3
                table.insert(arr3, info)
            else --可以领取
                status = 1
                haveReward = true
                table.insert(arr1, info)
            end
        end
        info.status = status
        info.id = id
        info.curNum = curNum
    end

    local retArr = {}
    for _, info in ipairs(arr1) do
         table.insert(retArr, info)
    end
    for _, info in ipairs(arr2) do
         table.insert(retArr, info)
    end
    for _, info in ipairs(arr3) do
         table.insert(retArr, info)
    end

    return retArr, haveReward
end

function acZbjldsVoApi:getRankData()
    local vo = self:getAcVo()
    local ranklist = vo and vo.ranklist or {} --服务器数据
    local myRank = -1 --我自己的排名
    local myRewardList = nil --我自己的排名奖励
    local curNum = vo and vo.v or 0 ---精炼次数
    local r1 = vo and vo.r1 or -1 ---领取表示 是具体的排名1-10
    --处理排行榜
    if next(ranklist) then 
        ranklist = G_clone(ranklist)
        local rankr = G_clone(self:getCfg().rankr)
        local rankMap = {} --排名id - 奖励
        for _, info in ipairs(rankr) do
            for __, rankId in pairs(info.rank) do
                rankMap[rankId] = info.r
            end
        end
        --自己的uid
        local uid = playerVoApi:getUid()
        --排名和奖励对应上 顺带找到自己的排名
        for rankId, info in ipairs(ranklist) do
            local reInfo = rankMap[rankId]
            info.rewardList = FormatItem(reInfo, nil, true)
            local sUid= info[1]
            if uid == sUid then
                myRank = rankId
            end
        end
        if myRank ~= -1 then --我自己上榜了
            myRewardList = FormatItem(rankMap[myRank], nil, true)
        end
    end

    local time = self:getCfg().time --排行榜上榜需求
    --按钮的状态
    local status = nil
    if r1 > -1 then --已经领取过
        status = 5 --已经领取了
    else --没有领取过
        if curNum < time then --没有达到上榜次数
            status = 2 --没有达到上榜要求
        else --达到上榜条件
            if myRank == -1 then
                status = 3 --达成上榜条件但是没有上榜
            else
                status = 4 --上榜了 可以领取
            end
        end
    end

    --自己的信息计算
    local ret = {}
    ret.myRank = myRank --排名
    ret.v = curNum ---精炼次数
    ret.rewardList = myRewardList --奖励
    ret.name = playerVoApi:getPlayerName()
    ret.needNum = time
    local _, acStage = self:getLeftTime()
    return ranklist, ret, status, acStage
end

function acZbjldsVoApi:getLeftTime()
    local vo = self:getAcVo()
    local starTime = vo and vo.st or 0
    local endTime = vo and vo.et or 222222222
    --1天领奖期
    local oneDay = 86400
    local eT = endTime - oneDay --活动期结束时间
    local timeStr = nil
    local status = 1 -- 1活动中， 2领奖中
    local leftTime = 0
    if base.serverTime < eT then --活动中
        leftTime = eT - base.serverTime
    else --领奖期
        leftTime = vo and vo.et - base.serverTime or 0
        status = 2
    end
    local str = getlocal("ac_zbjlds_status_time"..status,{GetTimeStrForFleetSlot(leftTime)})
    if leftTime < 0 then
        str = ""
    end
    return str, status  
end

function acZbjldsVoApi:setJLTimes(v)
    local vo = self:getAcVo()
    vo.v = v
end