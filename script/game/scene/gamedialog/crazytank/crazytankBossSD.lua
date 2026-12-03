crazytankBossSD=newSmallDialog:new()

function crazytankBossSD:new()
    local nc={
        tabIdx = 1,
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function crazytankBossSD:initContent()
    crazytankVoApi:addShowedDialog(self)
    -- G_ap("public/crazytank/crazytank_boss")
    -- G_ap("public/crazytank/CTB_Tk99_Area2_Imgs")

    self.overDayEventListener = function()
        crazytankVoApi:sockRequest("get", {}, function ()
            self:refresh()
        end)
    end
    if eventDispatcher:hasEventHandler("overADay", self.overDayEventListener) == false then
        eventDispatcher:addEventListener("overADay", self.overDayEventListener)
    end

    local bgWidth = self.bgLayer:getContentSize().width
    local bgHeight = self.bgLayer:getContentSize().height
    self.bgWidth = bgWidth
    self.bgHeight = bgHeight + 5

    local cellH = self.bgHeight-70
    local len=1
    local function getCellHFun(idx)
        return cellH
    end
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(10,10), nil, CCSizeMake(self.bgWidth-20,cellH), callFun, callFun2, cellH, len, {anchorPoint=ccp(0,0),childNum=0})
    G_addScale9Sp2(self.bgLayer, ccp(self.bgWidth/2,self.bgHeight - 73), "crazyBoss_bg0.png", CCRect(5, 5, 1, 1), CCSizeMake(516, 116), {anchorCcp = ccp(0.5,1),opacity = 255 * 0.3})
    G_addScale9Sp2(self.bgLayer, ccp(10,10), "crazyBoss_bg1.png", CCRect(50, 70, 1, 1), CCSizeMake(self.bgWidth-20,cellH), {anchorCcp = ccp(0,0),childNum=1})

    self:refresh()
end

function crazytankBossSD:tvHandler(cell,idx,cellH)
    local cellW = self.bgWidth-20
    local startPos = ccp(cellW + 160, cellH)
    local moveByPos = ccp(1434, 715)
    self.mBg = G_addSp_noPlist(cell, "public/crazytank/crazytank_bossmBg.jpg", startPos, {anchorCcp = ccp(1,1),scale=1.4})
    local speedNum = 14

    local function resetPos()
        self.mBg:setPosition(startPos)    
    end
    local rightFunc=CCCallFuncN:create(resetPos);
    local rightMoveBy=CCMoveBy:create(speedNum, moveByPos)
    local acArr = CCArray:create()
    acArr:addObject(rightFunc)
    acArr:addObject(rightMoveBy)
    local seq = CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    self.mBg:runAction(repeatForever)
end

function crazytankBossSD:refresh()
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

    self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,-15)
	self.bgLayer:addChild(self.thisNode,5)

    local needData = crazytankVoApi:getActiveVo().bossData
    local curMaxDamage = needData[1] or 0
    local dataTime = needData[2] or 0
    local rewardNum = needData[3] or 0
    local countNum = needData[4] or 0
    if G_isToday(dataTime) == false then
        curMaxDamage = 0
        rewardNum = 0
        countNum = 0
    end
    local bossCfg = crazytankVoApi:getBossCfg()
    local maxDamage = bossCfg.dmgreward[#bossCfg.dmgreward].value
    local lastIdx,curMax,lastMax = 0,maxDamage,0
    for k, v in pairs(bossCfg.dmgreward) do
        if v.value > curMaxDamage then
            curMax = v.value
            break
        else
            lastMax = v.value
            lastIdx = k
        end
    end
    local proPer
    if curMaxDamage >= maxDamage then
        proPer = 1
    else
        proPer = (1/#bossCfg.dmgreward)*(lastIdx + (curMaxDamage - lastMax)/(curMax - lastMax))
    end

    local rewardBg = G_addScale9Sp2(self.thisNode, ccp(self.bgWidth/2, self.bgHeight-76+15), "crazyBoss_rewardTBg.png", CCRect(21, 14, 2, 2), CCSizeMake(510, 110), {anchorCcp = ccp(0.5,1)})
    local rewardTextBg = G_addSp3(rewardBg, ccp(60,72), "crazyBoss_rewardTextBg.png", {anchorCcp = ccp(0.5,0.5)})
    G_addLb(rewardTextBg, ccp(G_getW(rewardTextBg)/2,G_getH(rewardTextBg)/2+10), getlocal("award"), G_getLS(22, 16), {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorYellowPro})
    G_addLb(rewardBg, ccp(60,20), getlocal("BossBattle_damagePoint"), G_getLS(20, 16), {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorWhite})
    G_addScale9Sp2(rewardBg, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(100, 100), {anchorCcp = ccp(0,0),opacity=0,layerNum=self.layerNum,touchNum=9})

    local cellWidth,cellHeight = #bossCfg.dmgreward*120-70,100
    local listTv
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local proScale = (cellWidth-80)/383
            AddProgramTimer(cell, ccp(cellWidth/2, 32), 11, 22, "", "crazyBoss_rewardProBg.png", "crazyBoss_rewardPro.png", 33, proScale)
            taskPro = tolua.cast(cell:getChildByTag(11), "CCProgressTimer")
            taskPro:setPercentage(proPer*100)
            local rewardCfg = bossCfg.dmgreward
            local itemPosX = 20--cellWidth-70
            for k, v in pairs(rewardCfg) do
                G_addSp3(cell, ccp(itemPosX+(cellWidth-80)/(#bossCfg.dmgreward)*k,60), "crazyboss_mark1.png", {anchorCcp = ccp(0.5,1), scale = 1})
                G_addLb(cell, ccp(itemPosX+(cellWidth-80)/(#bossCfg.dmgreward)*k,5), FormatNumber(v.value), 18, {anchorCcp = ccp(0.5,0), fColor = ccc3(255, 255, 255)})
                
                local item = G_addItem(cell, self.layerNum, ccp(itemPosX+(cellWidth-80)/(#bossCfg.dmgreward)*k,50), 50, crazytankVoApi:FormatItem(v.re)[1], {anchorCcp = ccp(0.5,0),isShowNum=true,touchNum=3,fontSize=18,formatNum=true})
                if k <= rewardNum then
                    G_addScale9Sp2(item, getCenterPoint(item), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(80, 80), {anchorCcp = ccp(0.5,0.5), opacity = 255, priority = -(self.layerNum-1)*20-1, callFun = function ()end})
                    G_addSp3(item, getCenterPoint(item), "crazyboss_gou.png", {anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2})
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(400,cellHeight),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(100,0)
    listTv:setMaxDisToBottomOrTop(80)
    rewardBg:addChild(listTv)
    if rewardNum and rewardNum > 2 then
        listTv:recoverToRecordPoint(ccp(math.max(-(20+(cellWidth-80)/(#bossCfg.dmgreward)*(rewardNum-1)),(400-cellWidth)),0))
    else
        listTv:recoverToRecordPoint(ccp(-80,0))
    end

    --明日预告
    local noticeBg = G_addSp3(self.thisNode, ccp(25,self.bgHeight-210+15), "crazyBoss_noticeBg.png", {anchorCcp = ccp(0,1)})
    local noticeTextBg = G_addSp3(noticeBg, ccp(-5,G_getH(noticeBg)), "crazyBoss_noticeTitleBg.png", {anchorCcp = ccp(0,0.5),childNum = 9,})
    G_addLb(noticeTextBg, ccp(15,G_getH(noticeTextBg)/2), getlocal("crazyboss_lb1"), G_getLS(20, 16), {anchorCcp = ccp(0,0.5), fColor = ccc3(245,245,245)})
    G_addSp3(noticeBg, ccp(G_getW(noticeBg)/2,-20), "CTB_Tk99_A2_body_6.png", {anchorCcp = ccp(0.5,0),childNum = 1,scale=0.4})
    G_addOneEff(noticeBg, G_getC(noticeBg), 9, "crazyBoss_noticeAni_", {startIdx = 0,delay = 0.1, isOne = false,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    local noticeLb = G_addLb(noticeBg, ccp(G_getW(noticeBg)/2,10), getlocal("crazyboss_bossName_"..G_getFormatWeekDay(base.serverTime+86400)), G_getLS(20, 16), {childNum = 9,anchorCcp = ccp(0.5,0), fColor = ccc3(245,245,245)})
    if not G_isZhCNorZhTW() then
        noticeLb:setAnchorPoint(ccp(0, 0))
        noticeLb:setPosition(ccp(0, G_getPy(noticeLb)))
    end

    --中间的大怪 
    local bossPic = G_addOneEff(self.thisNode, ccp(self.bgWidth/2,self.bgHeight-450-15), 13, "CTB_Tk99_A2_body_", {scale = 1,startIdx = 1,delay = 0.1, isOne = false,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum = 3})
    local temp1 = G_addOneEff(self.thisNode, ccp(self.bgWidth/2,self.bgHeight-460-15), 9, "crazyBoss_bossSmoke_", {childNum = 1,scale = 1,startIdx = 0,delay = 0.1, isOne = false,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    local temp2 = G_addOneEff(self.thisNode, ccp(self.bgWidth/2,self.bgHeight-460-15), 9, "crazyBoss_bossSmoke_", {childNum = 4,scale = 1,startIdx = 0,delay = 0.1, isOne = false,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addSp3(self.thisNode, ccp(self.bgWidth/2,self.bgHeight-460-15), "CTB_Tk99_A2_shadow.png", {anchorCcp = ccp(0.5,0.5),childNum = 0,})
    local bossNameBg = G_addSp3(self.thisNode, ccp(self.bgWidth/2+35,self.bgHeight-300-15), "crazyBoss_bossName.png", {anchorCcp = ccp(0.5,1),childNum = 9,})
    G_addLb(bossNameBg, ccp(45,G_getH(bossNameBg)/2), getlocal("crazyboss_bossName_"..G_getFormatWeekDay(base.serverTime)), G_getLS(20, 16), {anchorCcp = ccp(0,0.5), fColor = nil})
    temp1:setOpacity(255*0.5)
    temp2:setOpacity(255*0.5)

    local tempBg = G_addSp3(self.thisNode, ccp(5,5), "crazyBoss_bg2.png", {anchorCcp = ccp(0,0)})
    tempBg:setScaleX((self.bgWidth-10)/G_getW(tempBg))
    tempBg:setScaleY(1.5)
    --今日最高伤害
    local damageBg = G_addSp3(self.thisNode, ccp(self.bgWidth/2,self.bgHeight-600), "crazyBoss_damageBg.png", {anchorCcp = ccp(0.5,0.5)})
    G_addRichLabel(damageBg, ccp(G_getW(damageBg)/2,G_getH(damageBg)/2+12), getlocal("crazyboss_lb2",{FormatNumber(curMaxDamage)}), {anchorCcp=ccp(0.5,1), color = { nil, G_ColorYellowPro, nil }, fw = 450, ft = G_getLS(20, 16), kAlignment = kCCTextAlignmentCenter})

    local function enterBattle()--boss的tankId暂时固定为99
        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 272 then
            crazyTankGuideMgr:endNewGuid()
        end
        crazytankVoApi:sockRequest("battle.boss", {}, function (data)
            data.btype = 4
            if data.num then
                crazytankVoApi:setNewBoxNum(data.num)
            end
            local battleScene = G_requireLua("game/scene/crazytank/CrazytankBattleScene")
            battleScene:getInstance():init(data, self.layerNum + 2)
            self:refresh()
        end)
    end
    local challengeBtn = G_addBtn(self.thisNode, self.layerNum, ccp(self.bgWidth/2,100), "", "crazyBoss_btn1.png", "crazyBoss_btn1.png", enterBattle, {anchorCcp=ccp(0.5,0),scale=1,clickWait=true, fsize=G_getLS(22,16)/1,lbTag=74751})
    --
    G_addRichLabel(self.thisNode,ccp(self.bgWidth/2,139), getlocal("crazyboss_lb5",{bossCfg.challenge - countNum,bossCfg.challenge}), {anchorCcp=ccp(0.5,1), color = {ccc3(0,0,0),ccc3(255,255,255),ccc3(0,0,0),}, fw = 200, ft = G_getLS(22, 16), kAlignment = kCCTextAlignmentCenter,zorder = 9})

    if countNum >= bossCfg.challenge then
        challengeBtn:setEnabled(false)
    end


    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 282 then
        crazyTankGuideMgr:setGuideStepField(271)
        crazyTankGuideMgr:setGuideStepField(272, challengeBtn)
        crazyTankGuideMgr:toNextStep()
    end
end

function crazytankBossSD:disposeOther() 
    crazytankVoApi:removeShowedDialog(self)
    if self.overDayEventListener then
        eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    end
    self.overDayEventListener = nil
    G_rp("public/crazytank/crazytank_boss")
    G_rp("public/crazytank/CTB_Tk99_Area2_Imgs")
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
end