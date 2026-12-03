-- 鱼跃龙门
acYylmDialog=commonDialog:new()

function acYylmDialog:new()
    local nc={
    }

    nc.lastRefreshTime = 0 -- 上次刷新滚动数据的时间
    nc.refeshInterval = 90 -- 刷新时间间隔
    nc.refreshTicker = 0 -- 刷新的计时器

    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acYylm/acYylmImages")
    G_ap("boatImage/newUI2/newUI_iconFlicker")

    return nc
end

function acYylmDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.appear = 1

    local function refreshFunc()
        self:initContent()
        self:refreshRollData()
    end
    acYylmVoApi:requestInitData(refreshFunc)
end

function acYylmDialog:initContent()
    local vo = acYylmVoApi:getAcVo()
    if vo and vo.appear then
        self.appear = vo.appear
        self.acCfg = vo.acCfg
    end
    -- self.appear = 2
    self.costProp = acYylmVoApi:getCostProp()

    -- banner
    self.bannerSp = G_addSp_noPlist(self.bgLayer, "public/acYylm/ac_yylm_banner.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    -- 时间、i
    local time1 = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-80), " ",20,{anchorCcp=ccp(0.5,1), childNum=2})
    time1:setColor(G_ColorYellowPro)
    local timeLabel = G_addLb(self.bgLayer,ccp(time1:getPositionX(), time1:getPositionY()-G_getH(time1)-5),"",20,{anchorCcp=ccp(0.5,1), childNum=2})

    self.acTimeLb1 = time1
    self.acTimeLb2 = timeLabel
    local timeStr1 = getlocal("activity_timeLabel")
    local timeStr2 = activityVoApi:getActivityTimeStr(vo.st,vo.et-86400)
    if vo and acYylmVoApi:isRewardTime() == true then
        local acDays = vo.acCfg.drawDate
        timeStr1 = getlocal("kingBattle_status3")
        timeStr2 = activityVoApi:getActivityTimeStr(vo.st+acDays*86400, vo.et)
    end
    self.acTimeLb1:setString(timeStr1)
    self.acTimeLb2:setString(timeStr2)
    
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 35, timeLabel:getPositionY()), 4, "acYylm_info",{touchNum=4, childNum=2, paramTb={{self.costProp.name}, {self.costProp.name}, {self.costProp.name}, {self.costProp.name}}})

    -- 描述
    local bannerDescLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, timeLabel:getPositionY()-G_getH(timeLabel)-5), getlocal("acYylm_bannerDesc"..self.appear), G_getLS(20, 16), G_SW-10, {anchorCcp=ccp(0.5, 1),lbType="center",childNum=2})
    bannerDescLb:setColor(G_ColorYellowPro)

    -- 奖励展示
    self:addTopReward()

    -- 奖励预览按钮
    local function boxTouch(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- local rdTb = {}
        -- local rewardList = vo.acCfg["rewardList"]
        -- for k, v in pairs(rewardList) do
        --     table.insert(rdTb, v.r)
        -- end
        -- local rewardList2 = vo.acCfg["poolShow"]
        -- table.insert(rdTb, rewardList2)

        -- local btnStr=getlocal("confirm")
        -- local titleTb={getlocal("ac_bbw_rank1"), getlocal("ac_bbw_rank2"), getlocal("ac_bbw_rank3"), getlocal("ac_bbw_rank4"), getlocal("ac_ftyx_lottery_record_reward_num4"), getlocal("ac_ftyx_lottery_record_reward_num5"),getlocal("acYylm_commonReward")}
        -- G_showReward_new(self.layerNum+1, CCSizeMake(600, 660), btnStr, nil, titleTb, rdTb, getlocal("ac_jjhd_award"))

        local params = {
            layerNum = self.layerNum + 1,
        }
        acYylmVoApi:showRewardDialog(params)
    end
    local btnBox = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, G_SH-385), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", boxTouch, {anchorCcp=ccp(0.5,0.5), childNum=2, touchNum=4})

    -- 投放按钮
    self:addPutContent()

    -- 累计投放数量
    local inputNum = vo.costNum
    local descStr = getlocal("acYylm_putBotDesc"..self.appear)
    if inputNum > 0 then
        descStr = getlocal("acYylm_putDesc"..self.appear, {inputNum, self.costProp.name, vo.acCfg.addShow*inputNum})
    end
    local putDescLb = G_addWrapLb(self.bgLayer, ccp(G_SW-10, 185), descStr, G_getLS(20, 16), 340, {anchorCcp=ccp(1, 0),lbType="right",childNum=2,fColor=ccc3(243, 209, 92)})
    self.putDescLb = putDescLb
    -- 内容背景
    self.contentBg = G_addSp_noPlist(self.bgLayer, "public/acYylm/ac_yylm_mainBg"..self.appear..".jpg", ccp(G_SW*0.5, self.bannerSp:getPositionY()-G_getH(self.bannerSp)), {anchorCcp=ccp(0.5, 1), childNum=1})
    -- 火星底
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(G_SW/2, 0),{anchorCcp=ccp(0.5,0), childNum=0})

    -- 滚动数据下面的一个底
    G_addSp(self.bgLayer, ccp(0, 245), "acYylm_rollInfoBg.png", {anchorCcp=ccp(0, 0.5), noTouch=true, childNum=2})

    -- 一个展示动画
    self:addMainEff()

    -- 中奖信息展示
    self:refrshDrawContent()
end

function acYylmDialog:addMainEff()
    local effNode = CCNode:create()
    effNode:setPosition(0,0)
    self.bgLayer:addChild(effNode, 5)

    if self.appear == 1 then -- 鱼
        local fishOutPos = ccp(173.5, G_SH-822)
        local fishIntoPos = ccp(440.5, G_SH-822)
        local fishPos = ccp(315, G_SH-658)
        local fishSwimPos = ccp(315, G_SH-658)
        local totalTime = 2

        -- 鱼
        local fishSp = G_addSp(effNode, fishPos, "ac_yylm_eff1_fish0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        fishSp:setVisible(false)
        -- 鱼出水
        local fishOutSp = G_addSp(effNode, fishOutPos, "ac_yylm_eff1_outWater0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        fishOutSp:setVisible(false)
        G_setBlendFunc(fishOutSp, GL_SRC_ALPHA, GL_ONE)
        -- 鱼随水
        local fishSwimSp = G_addSp(effNode, fishSwimPos, "ac_yylm_eff1_withWater0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=2})
        fishSwimSp:setVisible(false)
        G_setBlendFunc(fishSwimSp, GL_SRC_ALPHA, GL_ONE)
        -- 鱼入水
        local fishIntoSp = G_addSp(effNode, fishIntoPos, "ac_yylm_eff1_outWater0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        fishIntoSp:setVisible(false)
        fishIntoSp:setFlipX(true)
        G_setBlendFunc(fishIntoSp, GL_SRC_ALPHA, GL_ONE)

        local function hideFish1()
            fishSp:setVisible(false)
        end
        local function hideFish2()
            fishOutSp:setVisible(false)
        end
        local function hideFish3()
            fishSwimSp:setVisible(false)
        end
        local function hideIntoSp()
            fishIntoSp:setVisible(false)
        end

        local function showIntoSp()
            fishIntoSp:setVisible(true)

            local fishSeq5 = G_getImageSequenceAnimate("ac_yylm_eff1_outWater", 0, 9, 0.1)
            fishIntoSp:runAction(G_getActionSequence({fishSeq5, CCCallFunc:create(hideIntoSp)}))
        end

        local function showSp()
            fishSp:setVisible(true)
            fishOutSp:setVisible(true)
            fishSwimSp:setVisible(true)

            -- 鱼的动画
            local fishSeq1 = G_getImageSequenceAnimate("ac_yylm_eff1_fish", 0, 9, 0.1)
            fishSp:runAction(G_getActionSequence({fishSeq1, CCCallFunc:create(hideFish1), CCDelayTime:create(totalTime-1)}))

            -- 鱼出水的动画
            local fishSeq2 = G_getImageSequenceAnimate("ac_yylm_eff1_outWater", 0, 9, 0.1)
            fishOutSp:runAction(G_getActionSequence({fishSeq2, CCCallFunc:create(hideFish2), CCDelayTime:create(totalTime-1)}))

            -- 鱼随水的动画
            local fishSeq3 = G_getImageSequenceAnimate("ac_yylm_eff1_withWater", 0, 8, 0.1)
            local fishSeq4 = G_getImageSequenceAnimate("ac_yylm_eff1_withWater", 9, 17, 0.1)
            fishSwimSp:runAction(G_getActionSequence({fishSeq3, CCCallFunc:create(showIntoSp), fishSeq4, CCCallFunc:create(hideFish3), CCDelayTime:create(totalTime-1.8)}))
        end

        effNode:runAction(CCRepeatForever:create(G_getActionSequence({
            CCCallFunc:create(showSp),

            CCDelayTime:create(math.random(3, 10))
        })))
    elseif self.appear == 2 then
        local ballSp = G_addOneEff(effNode, ccp(320, G_SH-568), 9, "ac_yylm_eff2_ball", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), startIdx = 0, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        ballSp:setOpacity(0)
        ballSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeIn:create(1), CCFadeOut:create(1)})))
    end
end

function acYylmDialog:addPutContent()
    local btnY = 95
    local vo = acYylmVoApi:getAcVo()
    local iconSize = 40
    -- 投放按钮
    local function putFunc()
        if G_checkClickEnable()==false then
		    do
		        return
		    end
	    else
            base.setWaitTime=G_getCurDeviceMillTime()
	    end
    	PlayEffect(audioCfg.mouseClick)

        -- 道具不足
        local ownPNum = acYylmVoApi:getCostPropOwnNum()
        if ownPNum <= 0 then
            G_showTipsDialog(getlocal("ac_gpsj_lb8", {self.costProp.name}))
            do return end
        end

        -- 领奖期
        if acYylmVoApi:isRewardTime() == true then
            G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
            do return end
        end

        local function realSwitchSubTab(fn, data)
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshUI()

                -- 刷新左边的滚动数据
                self:refreshRollData()
            end
        end

        local function realInput()
            acYylmVoApi:put(ownPNum, realSwitchSubTab)
        end

        -- 首次投送的一个提示
        if self:getShowWarnFlag() == "1" then -- 已经提示过了
            realInput()
        else
            local str = getlocal("acYylm_warnTips"..self.appear)
            local function onConfirm()
                acYylmDialog:setShowWarnFlag("1")
                realInput()
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
        end
    end
    self.btnPut = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2, btnY), getlocal("acYylm_btnPut"), "newUI_btn7.png", "newUI_btn7.png", putFunc, {anchorCcp=ccp(0.5,0.5),fsize=G_getLS(20, 18),childNum=2})

    local itemIcon = G_getItemIcon(self.costProp, iconSize,true,self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    itemIcon:setAnchorPoint(ccp(1, 0.5))
    itemIcon:setPosition(ccp(G_SW/2, btnY+55))
    self.bgLayer:addChild(itemIcon, 3)

    local ownPNum = acYylmVoApi:getCostPropOwnNum()
    local ownLb = G_addLb(self.bgLayer, ccp(itemIcon:getPositionX(), itemIcon:getPositionY()), "x"..ownPNum, 20, {anchorCcp=ccp(0, 0.5), childNum=3})
    if ownPNum <= 0 then
        ownLb:setColor(G_ColorRed)
    end
    self.ownLb = ownLb

    -- 获取途径
    local function showGetWay()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
        local wayTb = {vo.acCfg["getActive"]}
        local td = acFhjtbGetDiceSD:new()
        local function closeCallBack()
            
        end
        local params = {closeCallBack = closeCallBack,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 540, height = 730, dataTb={acType="yylm", wayTb=wayTb, noTouch=true}}
        td:init(params)
    end
    local btnWay = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, btnY), nil, "adj_icon_way.png", "adj_icon_way.png", showGetWay, {anchorCcp=ccp(0.5,0.5),childNum=2})
end

-- 免责声明是否提示过
function acYylmDialog:getShowWarnFlag()
    local vo = acYylmVoApi:getAcVo()

	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acYylm_warnFlag".."_"..vo.st
	
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function acYylmDialog:setShowWarnFlag(flagValue)
    local vo = acYylmVoApi:getAcVo()

	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."acYylm_warnFlag".."_"..vo.st

	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
	CCUserDefault:sharedUserDefault():flush()
end

function acYylmDialog:refreshUI()
    if G_checkCanRrefreshAfterRequest(self) == true then
        local vo = acYylmVoApi:getAcVo()
        local ownPNum = acYylmVoApi:getCostPropOwnNum()

        -- 消耗道具拥有数量
        if G_isNull(self.ownLb) == false then
            self.ownLb:setString("x"..ownPNum)
            if ownPNum <= 0 then
                self.ownLb:setColor(G_ColorRed)
            end
        end

        if (vo.et and vo.et - base.serverTime < 86400) then -- 领奖期
            self.btnPut:setEnabled(false)
        end

        -- 当前投入的数量
        if G_isNull(self.putDescLb) == false then
            local inputNum = vo.costNum
            if inputNum > 0 then
                self.putDescLb:setString(getlocal("acYylm_putDesc"..self.appear, {inputNum, self.costProp.name, vo.acCfg.addShow*inputNum}))
            else
                self.putDescLb:setString(getlocal("acYylm_putBotDesc"..self.appear))
            end
        end

        self:refrshDrawContent()
    end
end

-- 拉取后端的伤害数据
function acYylmDialog:pullRollData()
    self.lastRefreshTime = base.serverTime
    self.refreshTicker = 0
    local function getCallBack()
        if G_checkCanRrefreshAfterRequest(self) == true then
            self:refreshRollData()
        end
    end
    acYylmVoApi:requestInitData(getCallBack)
end

function acYylmDialog:getRollData()
    local vo = acYylmVoApi:getAcVo()
    local cfg = vo.acCfg
    local rollDataList = G_clone(vo.rollData)
    local function sortFunc(a, b)
		return tonumber(a[3]) > tonumber(b[3])
	end
	table.sort(rollDataList, sortFunc)

    return rollDataList
end

function acYylmDialog:refreshRollData()
    if self.rollDataContainer ~= nil then
		self.rollDataContainer:removeFromParentAndCleanup(true)
		self.rollDataContainer = nil
	end
    self.rollDataContainer = CCLayer:create()
    self.rollDataContainer:setPosition(0,0)
    self.bgLayer:addChild(self.rollDataContainer, 3)

    local vo = acYylmVoApi:getAcVo()
    local cfg = vo.acCfg

    if (vo.et and vo.et - base.serverTime < 86400) or (vo.drawInfo and #vo.drawInfo > 0) then
        do return end
    end

    local ad = self:getRollData()
    local len = #ad
    local lx = 10
    local lBeginY = 190
    local lbTb = {}
    local moveSpeed = 10 -- 单位时间内多少像素
    if len < 1 then
        do return end
    end

    for i = len, 1, -1 do
        local playerName,itemNum,lbColor = ad[#ad-i+1][4],ad[#ad-i+1][2],G_subTitleColor
        if tonumber(ad[#ad-i+1][1]) == tonumber(playerVoApi:getUid()) then
            playerName,itemNum,lbColor = getlocal("you"),ad[#ad-i+1][2],ccc3(243, 209, 92)
        end
        local lbShow = G_addLb(self.rollDataContainer, ccp(lx, lBeginY), getlocal("acYylm_putProp"..self.appear, {playerName, itemNum, self.costProp.name}) , G_getLS(20,18), {fColor=lbColor,anchorCcp=ccp(0, 0), childNum=2})
        lbShow:setVisible(false)
        lbShow:setOpacity(0)
        table.insert(lbTb, lbShow)
    end

    local function showEnd()
        self:refreshRollData()
    end

    local showTime = 0
    local aBgH = 295
    for k, v in pairs(lbTb) do
        local moveDistance = 30
        local moveTime = moveDistance/moveSpeed

        local arr = CCArray:create()
		arr:addObject(CCMoveTo:create(moveTime, ccp(v:getPositionX(), aBgH)))
		arr:addObject(CCFadeOut:create(moveTime))
		local spwanAnim = CCSpawn:create(arr)
        local function showLb()
            if v and tolua.cast(v, "CCLabelTTF") then
                v:setVisible(true)
                v:setOpacity(255)
            end
        end

        local function removeLb()
            if v and tolua.cast(v, "CCLabelTTF") then
                v:removeAllChildrenWithCleanup(true)
                v = nil
            end
        end

        local actionTb = {CCDelayTime:create(showTime), CCCallFuncN:create(showLb), spwanAnim, CCCallFuncN:create(removeLb)}
        if k == #lbTb then
            table.insert(actionTb, CCCallFuncN:create(showEnd))           
        end
		v:runAction(G_getActionSequence(actionTb))

        showTime = showTime + (G_getH(v)+100)/moveDistance
    end
end

-- banner上的两行道具图标
function acYylmDialog:addTopReward()
    local showReward = FormatItem(self.acCfg.bigRC, nil, true)
    local iconW = 70
    local iconInterval = 25
    local eachRowNum = 5
    local itemNum = SizeOfTable(showReward)
    local beginX = (G_getW(self.bannerSp) - (iconW*eachRowNum) - (iconInterval*(eachRowNum-1)))/2
    local beginY = G_getH(self.bannerSp)-100
    local rows = math.ceil(itemNum/eachRowNum)
    for i = 1, rows, 1 do
        for j = 1, eachRowNum, 1 do
            local itemIndex = (i-1)*eachRowNum + j
            if showReward[itemIndex] then
                local iconX = beginX + (j-1)*(iconW+iconInterval) + iconW/2
                local iconY = beginY - (i-1)*(iconW+8) - iconW/2
                G_addItem(self.bannerSp, self.layerNum, ccp(iconX, iconY), iconW, showReward[itemIndex], {anchorCcp = ccp(0.5, 0.5),isShowNum=true, touchNum=3, showFdj=true})

                if showReward[itemIndex].isflash then
                    G_addRectFlicker3(self.bannerSp,showReward[itemIndex].isflash,iconW,iconW,ccp(iconX, iconY),5)
                end
            end
        end
    end
end

-- 中奖展示部分
function acYylmDialog:refrshDrawContent()
	if self.nodeCenter ~= nil then
		self.nodeCenter:removeFromParentAndCleanup(true)
		self.nodeCenter = nil
	end
	self.nodeCenter = CCNode:create()
	self.nodeCenter:setPosition(0,0)
	self.bgLayer:addChild(self.nodeCenter, 5)

    local vo = acYylmVoApi:getAcVo()
    --大奖结果

    if vo.drawInfo and #vo.drawInfo > 0 then
        local bgPos = {ccp(195,G_SH-510),ccp(30,G_SH-660),ccp(360,G_SH-690)} -- 头像背景框位置(特、一、二)
        local nameLbX = 105
        local rankTitleTb={getlocal("ac_bbw_rank1"), getlocal("ac_bbw_rank2"), getlocal("ac_bbw_rank3"), getlocal("ac_bbw_rank4"), getlocal("ac_ftyx_lottery_record_reward_num4"), getlocal("ac_ftyx_lottery_record_reward_num5"),getlocal("acYylm_commonReward")}
        for i = 1, 3, 1 do
            if vo.drawInfo[i] and vo.drawInfo[i][1] then
                local playerName = vo.drawInfo[i][1].nickname
                if playerName then
                    -- 头像背景
                    local headBg = G_addSp(self.nodeCenter, bgPos[i],"acYylm_rankBg"..i..".png",{anchorCcp=ccp(0,0),childNum=1,noTouch=true})
                    -- 奖励标题
                    local titleBg = G_addSp(self.nodeCenter, ccp(bgPos[i].x+120, bgPos[i].y+G_getH(headBg)-10),"acYylm_rankTitle"..i..".png",{anchorCcp=ccp(0.5, 0),childNum=2,noTouch=true})
                    local titleStr = rankTitleTb[i]
                    G_addLb(titleBg, getCenterPoint(titleBg), titleStr, G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
                    -- 头像
                    local params = {}
                    params.posX = 60
                    params.posY = G_getH(headBg)/2
                    params.headWidth = 75
                    params.parent = headBg
                    params.pic = vo.drawInfo[i][1].series
                    params.border = vo.drawInfo[i][1].platid or ""
                    -- params.add = vo.drawInfo[i][1].platid or "" -- todo
                    G_addPhotoCommon(params, true)

                    -- 昵称
                    G_addLb(headBg, ccp(nameLbX, G_getH(headBg)/2+5), playerName, G_getLS(18,16), {anchorCcp=ccp(0, 0), childNum=2})

                    -- 区服
                    local serverName = GetServerNameByID(vo.drawInfo[i][1].zid) or ""
                    G_addLb(headBg, ccp(nameLbX, G_getH(headBg)/2-5), serverName, G_getLS(18,16), {anchorCcp=ccp(0, 1), childNum=2})
                end
            end
        end
        
    end
end

function acYylmDialog:updateUI()
    local acVo = acYylmVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then

    end
end

function acYylmDialog:tick()
    local vo = acYylmVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end

    -- 定时拉取伤害数据
    if self.lastRefreshTime == 0 then
        self:pullRollData()
    elseif self.refreshTicker >= self.refeshInterval then
        self:pullRollData()
    end
    self.refreshTicker = self.refreshTicker + 1

    -- 刷新时间展示
    if acYylmVoApi:isRewardTime() == true then
        local acDays = vo.acCfg.drawDate
        local timeStr1 = getlocal("kingBattle_status3")
        local timeStr2 = activityVoApi:getActivityTimeStr(vo.st+acDays*86400, vo.et)
        if G_isNull(self.acTimeLb1) == false then
            self.acTimeLb1:setString(timeStr1)
        end
        if G_isNull(self.acTimeLb2) == false then
            self.acTimeLb2:setString(timeStr2)
        end
    end
    
end

function acYylmDialog:dispose()
    G_rj("public/acYylm/ac_yylm_banner.jpg")
    G_rj("public/acYylm/ac_yylm_mainBg"..self.appear..".jpg")
    G_rj("public/ac_newBkg.jpg")
    G_rp("public/acYylm/acYylmImages")
    G_rp("boatImage/newUI2/newUI_iconFlicker")

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end

