crazytankDailyRewardSD=newSmallDialog:new()

function crazytankDailyRewardSD:new()
    local nc={
        tabIdx = 1,
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function crazytankDailyRewardSD:initContent()
    crazytankVoApi:addShowedDialog(self)
    G_ap("public/crazytank/crazytank_dailyReward")
    G_ap("public/yellowFlicker", 1)

    self.bgLayer:setOpacity(0)
    self.titleBg:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    local bgWidth = self.bgLayer:getContentSize().width
    local bgHeight = self.bgLayer:getContentSize().height
    self.bgWidth = bgWidth
    self.bgHeight = bgHeight
    G_addScale9Sp2(self.bgLayer, ccp(bgWidth/2, bgHeight/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp = ccp(0.5,0.5), opacity = 255*0.05,zorder=0,layerNum=self.layerNum,touchNum=0,callFun=function ()end})
    local bgSprie = G_addSp3(self.bgLayer, ccp(bgWidth/2, bgHeight/2), "ctdr_bg.png", {anchorCcp = ccp(0.5, 0.5),childNum = 1})
    local titleSp = G_addSp3(bgSprie, ccp(15, G_getH(bgSprie)-146), "ctdr_7.png", {anchorCcp = ccp(0, 0.5)})
    local titleLb = LabelTTFWithOutline:create(getlocal("crazytank_weeksign_title1"), G_getLS(30,20), false, ccc3(223,196,138), G_ColorBlack)
    titleLb:setAnchorPoint(ccp(0, 0.5))
    titleLb:setPosition(ccp(63,G_getH(titleSp)/2-10))
    titleSp:addChild(titleLb)

    local closeLb = LabelTTFWrapWithOutline:create(getlocal("ac_xly_clickCloseTip"), G_getLS(20, 16), true, G_ColorWhite, G_ColorBlack, CCSizeMake(G_SW-40, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
    closeLb:setAnchorPoint(ccp(0.5, 0.5))
    closeLb:setPosition(ccp(G_getW(bgSprie)/2,-10))
    bgSprie:addChild(closeLb)
    self:refresh()

    self.overDayEventListener = function ( ... )
        crazytankVoApi:sockRequest("get", {}, function (...)
            self:refresh()
        end)
    end
    eventDispatcher:addEventListener("ctdr_overDay", self.overDayEventListener)

end

function crazytankDailyRewardSD:refresh()
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

    self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,5)

    local activeCfg = crazytankVoApi:getActivityCfg().weeksign
    local DRData = crazytankVoApi:getActiveVo().DRData
    local rewardPosY = 150
    local rewardBgPosTb = {ccp(40,rewardPosY+170),ccp(180,rewardPosY+170),ccp(320,rewardPosY+170),ccp(460,rewardPosY+170),ccp(40,rewardPosY),ccp(180,rewardPosY),ccp(320,rewardPosY)}
    for k, v in pairs(activeCfg) do
        local rewardTb = crazytankVoApi:FormatItem(v.re, nil, true)
        local rewardBgPic,aniPic
        if v.num == 7 then
            aniPic = "ctdr_rewardBgAni1_"
            if crazytankVoApi:dailyRewardState(v.num) == 1 then
                rewardBgPic = "ctdr_rewardBg_1_1.png"
            else
                rewardBgPic = "ctdr_rewardBg_1_0.png"
            end
        else
            aniPic = "ctdr_rewardBgAni0_"
            if crazytankVoApi:dailyRewardState(v.num) == 1 then
                rewardBgPic = "ctdr_rewardBg_0_1.png"
            else
                rewardBgPic = "ctdr_rewardBg_0_0.png"
            end
        end
        local rewardBg = G_addSp3(self.thisNode, rewardBgPosTb[v.num], rewardBgPic, {anchorCcp = ccp(0, 0),childNum = 1})
        local dayTitleLb = LabelTTFWithOutline:create(getlocal("crazytank_weeksign_lb1",{v.num}), G_getLS(18,16), false, ccc3(255,255,255), G_ColorBlack)
        dayTitleLb:setAnchorPoint(ccp(0.5, 0.5))
        dayTitleLb:setPosition(ccp(G_getW(rewardBg)/2,151))
        rewardBg:addChild(dayTitleLb)

        for kk, vv in pairs(rewardTb) do
            local iconW = 60
            local itemPos
            if v.num == 7 then
                itemPos = ccp(50 + (kk-1)*(iconW+2),72)
            else
                itemPos = ccp(G_getW(rewardBg)/2,G_getH(rewardBg)-70-(kk-1)*(iconW+2))
            end
            local isShowNum = true
            if vv.num == 1 then
                isShowNum = false
            end
            local item = G_addItem(rewardBg, self.layerNum, itemPos, iconW, vv, {anchorCcp = ccp(0.5,0.5),isShowNum=isShowNum,touchNum=5,fontSize=17,isShowTip=true,formatNum=true,needOutLine=true})
            if crazytankVoApi:dailyRewardState(v.num) ~= 2 and v.fl and v.fl[kk] and v.fl[kk] == 1 then
                G_addRectFlicker2(item, 1, 1, 1, "y", nil, 10)
            end
        end
        if crazytankVoApi:dailyRewardState(v.num) == 1 then
            G_addScale9Sp2(rewardBg, ccp(G_getW(rewardBg)/2, G_getH(rewardBg)/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(rewardBg), G_getH(rewardBg)), {anchorCcp = ccp(0.5,0.5), opacity = 0,zorder=0,layerNum=self.layerNum,touchNum=7,callFun=function ()
                local function socketCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        if sData and sData.data then
                            crazytankVoApi:formatData(sData.data.crazytank)
                            crazytankVoApi:updateActiveData(sData.data)
                            if sData.data.reward then
                                FormatItem2(sData.data.reward, false, true)
                            end
                            if sData.data.reward and sData.data.reward.u and sData.data.reward.u.b1 then
                                -- playerVoApi:setB1(crazytankVoApi:getB1() + tonumber(sData.data.reward.u.b1))
                            end
                            self:refresh()
                        end
                    end
                end
                socketHelper:getDRReward(v.num,socketCallback)
            end})
            G_addOneEff(rewardBg, ccp(G_getW(rewardBg)/2, G_getH(rewardBg)/2), 9, aniPic, {startIdx = 0, delay = 0.1, isOne = false, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15, scale = 1})
        elseif crazytankVoApi:dailyRewardState(v.num) == 2 then
            local markBg = G_addScale9Sp2(rewardBg, ccp(G_getW(rewardBg)/2, G_getH(rewardBg)/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(rewardBg), G_getH(rewardBg)), {anchorCcp = ccp(0.5,0.5), opacity = 255,zorder=5})
            local markSp = G_addSp3(markBg, ccp(G_getW(markBg)/2, G_getH(markBg)/2), "ctdr_getMark.png", {anchorCcp = ccp(0.5, 0.5),childNum = 1})
            local hasReadLbWidth, hasReadLbStr, hasReadLbFontSize = 105, getlocal("activity_hadReward"), G_getLS(18, 16)
            local hasReadLb = LabelTTFWrapWithOutline:create(hasReadLbStr, hasReadLbFontSize, true, G_ColorWhite, G_ColorBlack, CCSizeMake(hasReadLbWidth, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
            hasReadLb:setAnchorPoint(ccp(0.5, 0.5))
            hasReadLb:setPosition(getCenterPoint(markSp))
            hasReadLb:setRotation(-20)
            markSp:addChild(hasReadLb)
        end
    end
end

function crazytankDailyRewardSD:disposeOther() 
    crazytankVoApi:removeShowedDialog(self)

    G_rp("public/yellowFlicker", 1)
    G_rp("public/crazytank/crazytank_dailyReward")
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

    eventDispatcher:removeEventListener("ctdr_overDay", self.overDayEventListener)
    self.overDayEventListener = nil
end