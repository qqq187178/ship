-- 配件精炼 活动api
acPjjlVoApi={}

function acPjjlVoApi:getAcVo()
    return activityVoApi:getActivityVo("pjjl")
end

--清理
function acPjjlVoApi:clear()
    local vo = self:getVo()
    vo:clear() --清理数据
end

--获取Vo
function acPjjlVoApi:getVo()
    return self:getAcVo()
end

--是否开启
--只有3是开启
function acPjjlVoApi:isOpen()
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

function acPjjlVoApi:canReward()
    return self:getAcVo():showFlicker()
end

--打开记录
function acPjjlVoApi:openRecord(layerNum,parent,callBack)
    local openFunc = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acPjjlRecordSD"
        local td = acPjjlRecordSD:new()
        local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("ac_pjjl_record"), width = 530, height = 620}
        td:init(initData)
    end
    self:report(function()
            openFunc()
        end)
end

--打开排行榜奖励
function acPjjlVoApi:openRewardShow(layerNum,parent,callBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acPjjlRankRewardSD"
    local td = acPjjlRankRewardSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("ac_pjjl_rewardDisplay"), width = 530, height = 650}
    td:init(initData)
end

--精炼活动排行榜
function acPjjlVoApi:ranklist(callback)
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
    socketHelper:pjjl_rankList(requestCallback)
end

--精炼活动日志
function acPjjlVoApi:report(callback)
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
    socketHelper:pjjl_report(requestCallback)
end

--精炼活动排名奖励
function acPjjlVoApi:rankreward(callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:updateSpecialData(sData.data.pjjl)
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
    socketHelper:pjjl_rankReward(requestCallback,self:getMyRank())
end

--精炼活动领取次数奖励
function acPjjlVoApi:numreward( id, callback)
    local function requestCallback( fn, data )
        local ret, sData = base:checkServerData(data)
        if ret then
            local vo = self:getVo()
            vo:updateSpecialData(sData.data.pjjl)
            activityVoApi:updateShowState(vo)
            if callback then
                callback()
            end
            --加上奖励
            if sData.data and sData.data.reward and sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
            
            G_dadian2(string.format("acPjjl_nr%d", tonumber(id)), 1)
        end
    end
    socketHelper:pjjl_numReward(requestCallback,id)
end

--配件-精炼页签的提示
function acPjjlVoApi:createOrRemoveRefineTipBanner( parent, layerNum, pos, isCreate )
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
    local acIBtn = G_createBotton(acTipBg, iPos,nil,"menuinfoicon.png","menuinfoicon.png","menuinfoicon.png",showRuleInfo, 
                        1, -(layerNum - 1) * 20 - 5, 10, nil, ccp(1, 0.5))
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
function acPjjlVoApi:getUpLeftNum()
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
function acPjjlVoApi:getUpTotalNum()
    local num = 80
    if self:isOpen() then --活动开启
        local data = self:getVo():getUpData()
        if data.num then
            num = data.num
        end
    end
    return num
end

function acPjjlVoApi:getMyRank()
    return self:getAcVo():getMyRank()
end

-- 活动是否还在生效,如果领奖期或结束了返回false
function acPjjlVoApi:checkIsActiveStatus()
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
function acPjjlVoApi:getActiveTime()
    local st, et = self:getAcVo().st, self:getAcVo().et
    return st, et - 86400 -- 领奖期一天
end

-- 获取领奖期时间
function acPjjlVoApi:getRewardTime()
    local et = self:getAcVo().et
    return et - 86400, et -- 领奖期一天
end


