-- 海怪危机活动面板
acHgwjDialog=commonDialog:new()

function acHgwjDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acHgwjDialog:initTableView()
    local function realSwitchSubTab()
        self:initTitle()
    end
    acHgwjVoApi:requestInitData(realSwitchSubTab) -- 活动数据刷新
end

function acHgwjDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 0))
    bottomBg:setPosition(ccp(G_VisibleSizeWidth/ 2, 12))
    if G_isIphoneX()==true then
        bottomBg:setScaleY(2)
    elseif G_isIphone5()==true then
        bottomBg:setScaleY(1.5)
    end
    self.bgLayer:addChild(bottomBg, 1)

    local vo=acHgwjVoApi:getAcVo()
    local cfg=vo.acCfg

    local sy=G_VisibleSizeHeight-80
    -- 顶上的banner
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acHgwj/ac_hgwj_bkg.jpg", ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5,1), layerNum=self.layerNum, touchNum=4, childNum=1})
    local bkgW=bkg:getContentSize().width
    self.cellWidth=bkgW
    local bkgH=bkg:getContentSize().height
    -- i
    G_addInfoBtn(bkg, self.layerNum, ccp(bkgW-30, bkgH-30), 7, "ac_hgwj_info", {childNum=1,paramTb={{},{},{},{},{vo.acCfg.rank1Score, vo.acCfg.rank2Score},{vo.acCfg.killScoreList[1].score - vo.acCfg.killScoreList[1].lv[1]}}})
    -- 活动时间
    local timeLbPosX = 290
    local timeLbPosY = bkgH - 40
    local fontSize = G_getLS(20,18)
    local timeTime=GetTTFLabelWrap(getlocal("activity_timeLabel"),fontSize,CCSizeMake(bkgW - 320,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    timeTime:setAnchorPoint(ccp(0, 0.5))
    timeTime:setPosition(ccp(timeLbPosX, timeLbPosY))
    bkg:addChild(timeTime)

    local acTimeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt-24*3600)
    local timeLb=GetTTFLabelWrap(acTimeStr,fontSize,CCSizeMake(bkgW - 320,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    timeLb:setAnchorPoint(ccp(0, 0.5))
    timeLb:setPosition(ccp(timeLbPosX, timeLbPosY - 30))
    bkg:addChild(timeLb)

    --领奖时间
    local rewardTimeTitle = GetTTFLabelWrap(getlocal("recRewardTime"),fontSize,CCSizeMake(bkgW - 320,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardTimeTitle:setAnchorPoint(ccp(0, 0.5))
    rewardTimeTitle:setPosition(ccp(timeLbPosX, timeLb:getPositionY() - timeLb:getContentSize().height - 5))
    bkg:addChild(rewardTimeTitle)

    local awardTimeStr=activityVoApi:getActivityTimeStr(vo.acEt-24*3600+60,vo.acEt)
    local rechargeTimeLabel = GetTTFLabelWrap(awardTimeStr,fontSize,CCSizeMake(bkgW - 320,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rechargeTimeLabel:setAnchorPoint(ccp(0, 0.5))
    rechargeTimeLabel:setPosition(ccp(timeLbPosX, rewardTimeTitle:getPositionY() - rewardTimeTitle:getContentSize().height - 5))
    bkg:addChild(rechargeTimeLabel)

    -- 活动描述
    G_addLabelView(bkg, self.layerNum, ccp(timeLbPosX, 165), CCSizeMake(bkgW - 320, 90), getlocal("ac_hgwj_desc"), {fontsize=18, fColor=G_ColorBlue})

    self.tvH2 = sy - bkgH - 25

    local cellH=sy - (bkgH * 0.5) - 25
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp((G_VisibleSizeWidth - bkgW)/2, 25), nil, CCSizeMake(bkgW, cellH), callFun, callFun2, cellH, len, {childNum=2})

end

function acHgwjDialog:tvHandler(cell,idx,cellH)
    local proX=20
    local vo = acHgwjVoApi:getAcVo()
    -- 今日积分
    local todayScoreLb = G_addWrapLb(cell, ccp(proX, cellH - 65), getlocal("ac_hgwj_lb1", {vo.s}), G_getLS(20,16), 200, {fColor=G_ColorWhite, anchorCcp=ccp(0, 0.5), lbType="left", childNum=1})
    -- 宝箱进度条
    local proY=todayScoreLb:getPositionY() - 35

    -- 宝箱配置
    local scoreRewardListTb = acHgwjVoApi:getScoreRewardList()

    -- 宝箱
    local boxNum = #scoreRewardListTb
    local canGetBoxNum = acHgwjVoApi:getDailyBoxPro() -- 可领取奖励的宝箱

    local acPoint=vo.s
    local maxPoint=scoreRewardListTb[boxNum].score
    local function gerNexNum(i)
        if i<1 then
            return 0
        end
        return scoreRewardListTb[i].score
    end

    local function getPer()
        local pW=100/boxNum
        local per=0
        for i=1,boxNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if acPoint>=curNum then
                per=per+pW
            else
                per=per+(acPoint-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local per = getPer() 
    -- 进度条
    local loadingBg = CCSprite:createWithSpriteFrameName("ac_hgwj_proBkg.png");
    loadingBg:setAnchorPoint(ccp(0,0.5));
    loadingBg:setPosition(proX, proY);
    cell:addChild(loadingBg,1);

    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_hgwj_pro.png"));
    loadingProgress:setType(kCCProgressTimerTypeBar);
    loadingProgress:setMidpoint(ccp(0,0));
    loadingProgress:setBarChangeRate(ccp(1,0));
    loadingProgress:setAnchorPoint(ccp(0,0.5));
    loadingProgress:setPercentage(per);
    loadingProgress:setPosition(proX, proY);
    cell:addChild(loadingProgress,2)

    -- 显示宝箱中的奖励信息
    local function showRewardFun(tag)
        local canGetBoxReward = acHgwjVoApi:checkCanGetBoxReward(tag)
        local btnStr = ""
        if tag > canGetBoxNum then -- 不能领的（积分不够）
            btnStr = getlocal("fight_close")
            -- G_showReward(scoreRewardListTb[tag].r, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("ac_hgwj_lb5"), getlocal("ac_hgwj_lb6"), btnStr, function()end)
            acHgwjVoApi:openBoxRewardPreviewDialog(tag, scoreRewardListTb[tag].r, self.layerNum + 1, btnStr, function()end)
            do return end
        else
            -- 领取宝箱奖励i
            local function drawFun()
                local function requestCallBack()
                    self:updateUI()
                end
                acHgwjVoApi:getBoxReward(tag, requestCallBack)
            end
            
            if canGetBoxReward then -- 没领的
                btnStr = getlocal("daily_scene_get")
                -- G_showReward(scoreRewardListTb[tag].r, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("ac_hgwj_lb5"), getlocal("ac_hgwj_lb6"), btnStr, drawFun)
                acHgwjVoApi:openBoxRewardPreviewDialog(tag, scoreRewardListTb[tag].r, self.layerNum + 1, btnStr, drawFun)
                do return end
            else --领过的
                btnStr = getlocal("activity_hadReward")
                -- G_showReward(scoreRewardListTb[tag].r, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("ac_hgwj_lb5"), getlocal("ac_hgwj_lb6"), btnStr, function()end)
                acHgwjVoApi:openBoxRewardPreviewDialog(tag, scoreRewardListTb[tag].r, self.layerNum + 1, btnStr, function()end)
                do return end
            end
        end
    end

    local proW=loadingBg:getContentSize().width
    for i=1, boxNum do
        local need=scoreRewardListTb[i].score
        local bx=proX+proW/boxNum*(i)
        local fColor=G_ColorBlue
        -- 判断领没领过
        local canGet = acHgwjVoApi:checkCanGetBoxReward(i)

        local boxPic="ac_fgtx_box"..i..".png"
        if i > canGetBoxNum then -- 不能领的
            G_addBtn(cell, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
        else
            if canGet then -- 没领的
                fColor=G_ColorEquipGreen

                local boxSp=LuaCCSprite:createWithSpriteFrameName(boxPic,function()end)
                boxSp:setTouchPriority(-(self.layerNum-1)*20-4)
                boxSp:setPosition(ccp(bx, proY))
                boxSp:setScale(100/150)
                cell:addChild(boxSp,6)
                
                -- 箱子晃来晃去的动画
                local time = 0.1
		        local rotate1=CCRotateTo:create(time, 30)
		        local rotate2=CCRotateTo:create(time, -30)
		        local rotate3=CCRotateTo:create(time, 20)
		        local rotate4=CCRotateTo:create(time, -20)
		        local rotate5=CCRotateTo:create(time, 0)
		        local delay=CCDelayTime:create(1)
		        local acArr=CCArray:create()
		        acArr:addObject(rotate1)
		        acArr:addObject(rotate2)
		        acArr:addObject(rotate3)
		        acArr:addObject(rotate4)
		        acArr:addObject(rotate5)
		        acArr:addObject(delay)
		        local seq=CCSequence:create(acArr)
		        local repeatForever=CCRepeatForever:create(seq)
                boxSp:runAction(repeatForever)
                
                local boxBtn = G_addBtn(cell, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
                boxBtn:setOpacity(0)
            else --领过的
                local btn=G_addBtn(cell, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
                btn:setEnabled(false)
            end
        end
        G_addWrapLb(cell, ccp(bx, proY-50), need, 22, 100, {fColor=fColor, anchorCcp=ccp(0.5, 0.5), lbType="center",childNum=6})
    end

    local lbPosY = loadingBg:getPositionY() - 90    
    -- 总积分
    local totalScoreLb = GetTTFLabelWrap(getlocal("ac_hgwj_lb2", {vo.ts}),G_getLS(20,16),CCSizeMake((self.cellWidth - 20)*0.3,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    totalScoreLb:setAnchorPoint(ccp(0, 0.5))
    totalScoreLb:setPosition(ccp(10, lbPosY))
    cell:addChild(totalScoreLb, 6)

    -- 描述
    local descLb = GetTTFLabelWrap(getlocal("ac_hgwj_lb3"),G_getLS(20,16),CCSizeMake((self.cellWidth - 20)*0.7,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
    descLb:setAnchorPoint(ccp(1, 0.5))
    descLb:setPosition(ccp(self.cellWidth - 10, lbPosY))
    descLb:setColor(G_ColorBlue)
    cell:addChild(descLb, 6)
    -- 排行榜
    local len2=2
    local cellH2=235
    local function callFun(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(cell, ccp(0,0), self.layerNum, CCSizeMake(self.cellWidth, self.tvH2), callFun, callFun2, cellH2, len2)
end

function acHgwjDialog:tvHandler2(cell,idx,cellH)
    -- cell背景
    local backSprie =CCSprite:createWithSpriteFrameName("cellBkg_"..(idx + 1)..".jpg")
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(0, 4))
    cell:addChild(backSprie,1)
    if idx == 0 then -- 跳转击杀海怪
        -- 跳转按钮
        local function gotoHandler(tag,object)
            PlayEffect(audioCfg.mouseClick)
            activityAndNoteDialog:closeAllDialog()
            if mainUI:changeToWorld()==true then
                require "luascript/script/game/scene/gamedialog/nearSearch/nearSearchDialog"
                local td=nearSearchDialog:new()
                local dialog=td:init(self.layerNum)
                -- td:tabClick(3)
                sceneGame:addChild(dialog,self.layerNum)
            end
        end   
        local gotoBtn=GetButtonItem("btnSearch_light.png","btnSearch_dark.png","btnSearch_dark.png",gotoHandler,1000,"",25)
        gotoBtn:setAnchorPoint(ccp(0.5, 0.5))
        local gotoMenu=CCMenu:createWithItem(gotoBtn)
        gotoMenu:setPosition(ccp(170, cellH/2))
        gotoMenu:setTouchPriority(-(self.layerNum-1)*20-2)

        -- 按钮上的文字
		local btnLb = GetTTFLabelWrap(getlocal("alliance_list_scene_search"), G_getLS(24,20), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom, "Helvetica-Bold")
		btnLb:setPosition(ccp(gotoBtn:getContentSize().width/2, 0))
		btnLb:setAnchorPoint(ccp(0.5, 0))
		gotoBtn:addChild(btnLb)

        backSprie:addChild(gotoMenu)
    elseif idx == 1 then -- 排行榜
        local function requestCallBack_rank(type, rankData) -- 打开排行榜界面
            acHgwjVoApi:openRankInfoDialog(self.layerNum, type, rankData)
        end
        local function getRankData(tag)
            acHgwjVoApi:getRankData(tag, requestCallBack_rank, true)
        end
        -- 查看军团排行按钮
        local allianceRankBtn = G_addBtn(cell, self.layerNum, ccp(self.cellWidth - 10, 20), "", "btnAllianceRank_light.png", "btnAllianceRank_dark.png", getRankData, {anchorCcp=ccp(1, 0), tag=2, childNum=2, touchNum=5})
        local btnLb1 = GetTTFLabelWrap(getlocal("invader_alliance_rank"), G_getLS(24,20), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        btnLb1:setAnchorPoint(ccp(0.5, 1))
        btnLb1:setPosition(ccp(allianceRankBtn:getContentSize().width/2, 30))
		allianceRankBtn:addChild(btnLb1)
        -- 查看个人排行按钮
        local personRankBtn = G_addBtn(cell, self.layerNum, ccp(self.cellWidth - 150, cellH - 10), "", "btnPersonRank_light.png", "btnPersonRank_dark.png", getRankData, {anchorCcp=ccp(1, 1), tag=1, childNum=2, touchNum=5})
        local btnLb2 = GetTTFLabelWrap(getlocal("allianceDomain_main_rebel_personRank"), G_getLS(24,20), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        btnLb2:setAnchorPoint(ccp(0.5, 1))
        btnLb2:setPosition(ccp(personRankBtn:getContentSize().width/2, 30))
		personRankBtn:addChild(btnLb2)
    end
end

function acHgwjDialog:updateUI()
    local vo = acHgwjVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acHgwjDialog:dispose()
    
end
