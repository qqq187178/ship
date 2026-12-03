-- 抵抗叛军第二个页签（军团战事）
defenceEnemyTab2=commonDialog:new()

function defenceEnemyTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.refreshFlag = false
    self.refreshTs = 0

    G_ap("public/daily_task_image_2016")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/aliencampsite2.plist")
    spriteController:addTexture("public/aliencampsite2.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end

function defenceEnemyTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    -- 底下的一张图
    G_addSp_noPlist(self.bgLayer, "public/defenceEnemy/acDE_tab2_botBg.jpg", ccp(G_SW*0.5, 0), {anchorCcp=ccp(0.5, 0), childNum=1})

    -- 按钮
    local topHeight = 160
    local botHeight = self:initBtn()

    local sy = G_SH - 160
    local function requestEnd()
        local tvHeight = G_SH - topHeight - botHeight
        self:initContent(tvHeight, botHeight)
    end
    requestEnd()

    -- 玩家等级不足的处理
    if defenceEnemyVoApi:getBattleResultFlag() == 0 then
        -- 挡板
        local function nilFunc()
        end
        local blackMask = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH-150), {layerNum=self.layerNum, anchorCcp=ccp(0,0), childNum=10, touchNum=6, opacity=180, callFun=nilFunc})
        G_addWrapLb(blackMask, getCenterPoint(blackMask), getlocal("rebelReactor_lb20",{defenceEnemyVoApi:getConfig("openLv")}), G_getLS(30, 28), G_getW(blackMask) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorRed})
    end

    return self.bgLayer
end

-- 主体内容（进度条）
function defenceEnemyTab2:initContent(tvHeight, tvY)
    -- 背景
    local sy = G_SH - 80
    local backSprite = G_addSp_noPlist(self.bgLayer, "public/defenceEnemy/acDE_tab2Banner.jpg", ccp(G_VisibleSizeWidth*0.5, sy), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=3, childNum=1})
    local topHeight = G_getH(backSprite)
    local fontSize = G_getLS(20, 16)
    local topWidth = G_SW - 20
    local descLbY = 10

    -- 军团排行数据文字及按钮
    local rankLb = G_addLb(backSprite, ccp(G_getW(backSprite) - 10, descLbY), getlocal("rebelReactor_lb50"), fontSize, {anchorCcp=ccp(1, 0), childNum=1})

    -- 描述
    local descLb = G_addWrapLb(backSprite, ccp(G_getW(backSprite)/2, descLbY), getlocal("rebelReactor_lb48", {defenceEnemyVoApi:getMaxGetNums()}), fontSize - 2, G_getW(backSprite) - (10 + G_getW(rankLb)) * 2, {anchorCcp=ccp(0.5, 0), lbType="center"})

    local function showRankSD()
        local function callback(rankData)
            if self:checkCanRefresh() == true then
                defenceEnemyVoApi:openAllianceRankSD(self.layerNum, rankData)
            end
        end
        defenceEnemyVoApi:getARankData(callback)
    end
    local rankBtn = G_addBtn(backSprite, self.layerNum, ccp(rankLb:getPositionX() - G_getW(rankLb)/2, 60), "", "adj_icon_record.png", "adj_icon_record.png", showRankSD, {touchNum=4, anchorCcp=ccp(0.5, 0.5), childNum=1})

    -- tableview
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,tvY), nil, CCSizeMake(G_SW, tvHeight), callFun, callFun2, tvHeight, 1, {childNum = 3})

    return topHeight, backSprite
end

-- 按钮
function defenceEnemyTab2:initBtn()
    local btnLbY = G_is5x(130, 10)
    local btnPosY = G_is5x(220, 100)
    local centerX = G_SW/2
    local fontSize = G_getLS(20, 16)
    local botHeight = 0

    -- 我团列表（团员数据）
    local allianceLb = G_addLb(self.bgLayer, ccp(centerX - 200, btnLbY), getlocal("rebelReactor_lb37"), fontSize, {anchorCcp=ccp(0.5, 0), childNum=2})
    local function showAllianceList()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        local function callBackFunc(sData)
            defenceEnemyVoApi:showAllianceListSD(self.layerNum, sData)
        end

        defenceEnemyVoApi:getAllianceData(callBackFunc)
    end
    local allianceBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(allianceLb:getPositionX(), btnPosY), "", "acDE_icon_aList.png", "acDE_icon_aList.png", showAllianceList, {touchNum=6, anchorCcp=ccp(0.5, 0.5), childNum=2})

    -- 军团任务
    local taskLb = G_addLb(self.bgLayer, ccp(centerX, btnLbY), getlocal("allianceDomain_task_alliance"), fontSize, {anchorCcp=ccp(0.5, 0), childNum=2})
    local function showAllianceTask()
        local function refreshFunc()
            self:updateUI()
            local hasReward = defenceEnemyVoApi:checkHasAllianceTaskAward()
            if self.redPoint then
                self.redPoint:setVisible(hasReward)
            end
        end
        defenceEnemyVoApi:showAllianceTaskSD(self.layerNum, refreshFunc)
    end
    local taskBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(taskLb:getPositionX(), btnPosY), "", "acDE_icon_aTask.png", "acDE_icon_aTask.png", showAllianceTask, {touchNum=6, anchorCcp=ccp(0.5, 0.5), childNum=2})
    
    local hasReward = defenceEnemyVoApi:checkHasAllianceTaskAward()
    local redPointIcon = G_addSp(taskBtn, ccp(G_getW(taskBtn) - 2, G_getH(taskBtn)-5), "NumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum = 1})
    redPointIcon:setScale(0.8)
    redPointIcon:setVisible(hasReward)
    self.redPoint = redPointIcon

    -- 我的协防
    local selfHelpLb = G_addLb(self.bgLayer, ccp(centerX + 200, btnLbY), getlocal("rebelReactor_lb46"), fontSize, {anchorCcp=ccp(0.5, 0), childNum=2})
    local function showSelfHelpSD()
        defenceEnemyVoApi:showHelpOtherSD(self.layerNum)
    end
    local showSelfHelpBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(selfHelpLb:getPositionX(), btnPosY), "", "acDE_icon_myHelpTroops.png", "acDE_icon_myHelpTroops.png", showSelfHelpSD, {touchNum=6, anchorCcp=ccp(0.5, 0.5), childNum=2})

    local isdeny = defenceEnemyVoApi:checkIsdeny() -- 被遣返的标识
    local helpOther = defenceEnemyVoApi:helpOtherTroopsCount()
    local redPointIcon_help = G_addSp(showSelfHelpBtn, ccp(G_getW(showSelfHelpBtn) - 2, G_getH(showSelfHelpBtn)-5), "NumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum = 1})
    redPointIcon_help:setScale(0.8)
    redPointIcon_help:setVisible(isdeny)
    self.redPoint_help = redPointIcon_help

    botHeight = btnPosY + G_getH(showSelfHelpBtn)/2
    return botHeight
end

function defenceEnemyTab2:tvHandler(cell,idx,cellH)
    local fontSize = G_getLS(20, 16)

    -- 当前军团总积分值
    local curTotalScore = defenceEnemyVoApi:getCurTatalScore() 
    local toataScoreLb = G_addWrapLb(cell, ccp(10, cellH), getlocal("rebelReactor_lb51", {curTotalScore}), fontSize, G_SW - 20, {anchorCcp=ccp(0, 1), lbType="left"})

    -- 进度条位置
    local proX=G_SW/2
    local proY=cellH - 130
    
    -- 军团积分奖励配置
    local scoreRewardListTb = defenceEnemyVoApi:getAllianceScoreRewardCfg()
    local boxNum = #scoreRewardListTb -- 宝箱数量
    local canGetBoxNum = defenceEnemyVoApi:getCanGetBoxNum() -- 可领取奖励的宝箱数量

    local function gerNexNum(i)
        if i<1 then
            return 0
        end
        return scoreRewardListTb[i].totalScore
    end

    local function getPer()
        local pW=100/boxNum
        local per=0
        for i=1,boxNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if curTotalScore>=curNum then
                per=per+pW
            else
                per=per+(curTotalScore-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end

    local per = getPer() -- 进度条进度
    local proW = 500
    
    -- 进度条
    local barBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("daily_active_bar_bg.png",CCRect(),function()end)
    barBgSp:setContentSize(CCSizeMake(proW+6,barBgSp:getContentSize().height))
    barBgSp:setPosition(ccp(proX,proY))
    cell:addChild(barBgSp, 1)

    local barH = G_getH(barBgSp)

    AddProgramTimer(cell,ccp(proX,proY),11,12,"","daily_active_bar_bg.png","daily_active_bar.png",13,1,1,nil,nil,2)
    local timerSpriteLv=cell:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    local timerSpriteBg=cell:getChildByTag(13)
    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")
    timerSpriteBg:setVisible(false)
    timerSpriteLv:setScaleX(proW/G_getW(timerSpriteLv))
    -- timerSpriteBg:setScaleX(proW/G_getW(timerSpriteBg))

    -- 箱子的开始位置
    local boxBeginX=proX - proW/2
    local boxScale = 80/100


    -- 宝箱中的奖励信息
    local function showRewardFun(tag)
        local canGetBoxReward = defenceEnemyVoApi:checkCanGetBoxReward(tag) -- 只通过积分看能不能领（两个积分值满足条件就是true）
        local btnStr = ""
        local btnEnabled = true
        
        if canGetBoxReward == false then -- 不能领的（个人积分不够或者军团积分不够）
            btnStr = getlocal("noReached")
            btnEnabled = false
        else
            if defenceEnemyVoApi:checkHasDrawnBoxReward(tag) == true then -- 领过的
                btnStr = getlocal("activity_hadReward")
                btnEnabled = false
            elseif defenceEnemyVoApi:checkBoxRewardGetLimit(tag) == true then -- 领取份数达到上限的
                btnStr = getlocal("backstage30005")
                btnEnabled = false
            else -- 可领取的
                btnStr = getlocal("daily_scene_get")
            end
        end

        local function callBackFunc()
            if canGetBoxReward == false or defenceEnemyVoApi:checkHasDrawnBoxReward(tag) == true or defenceEnemyVoApi:checkBoxRewardGetLimit(tag) == true then
                do return end
            else -- 领奖
                local function requestCallBack()
                    self:updateUI()
                end
                defenceEnemyVoApi:getBoxReward(tag, requestCallBack)
            end
        end
        defenceEnemyVoApi:openBoxRewardPreviewSD(tag, scoreRewardListTb[tag].r, self.layerNum, btnStr, btnEnabled, callBackFunc)
    end

    local boxY = proY - 60
    for i=1, boxNum do

        local need=scoreRewardListTb[i].totalScore -- 需要的总积分值
        local bx = boxBeginX+proW/boxNum*(i) -- 宝箱位置
        local fColor=G_ColorWhite
        -- 箱子图标
        local canGet = defenceEnemyVoApi:checkCanGetBoxReward(i)
        local boxPic = "acDE_box_icon.png" 
        if canGet == false then -- 积分没到条件的
            G_addBtn(cell, self.layerNum, ccp(bx, boxY), "", boxPic, boxPic, showRewardFun, {scale=boxScale, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
        else
            if defenceEnemyVoApi:checkHasDrawnBoxReward(i) == true then -- 领过的
                boxPic = "acDE_box_iconOpen.png"
                local btn=G_addBtn(cell, self.layerNum, ccp(bx, boxY), "", boxPic, boxPic, showRewardFun, {scale=boxScale, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
                btn:setEnabled(false)
            else -- 可领取的
                -- fColor=G_ColorEquipGreen

                -----------动画---------------
                local boxSp=LuaCCSprite:createWithSpriteFrameName(boxPic,function()end)
                boxSp:setTouchPriority(-(self.layerNum-1)*20-4)
                boxSp:setPosition(ccp(bx, boxY))
                boxSp:setScale(boxScale)
                cell:addChild(boxSp,6)
                
				local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
			    lightSp:setAnchorPoint(ccp(0.5,0.5))
			    lightSp:setPosition(ccp(bx+3,boxY))
			    cell:addChild(lightSp,2)
			    -- 缩放
			    local lightScale = boxSp:getContentSize().width/lightSp:getContentSize().width
			    lightSp:setScale(lightScale)

			    local acRotate = CCRotateBy:create(1,90)
			    local acForever = CCRepeatForever:create(acRotate)
			    lightSp:runAction(acForever)

			    local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
			    lightSp1:setAnchorPoint(ccp(0.5,0.5))
			    lightSp1:setPosition(ccp(bx+3,boxY))
			    cell:addChild(lightSp1,2)
			    lightSp1:setScale(boxSp:getContentSize().width/lightSp1:getContentSize().width)

			    local acRotate1 = CCRotateBy:create(1,-90)
			    local acForever1 = CCRepeatForever:create(acRotate1)
			    lightSp1:runAction(acForever1)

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

                -----------动画 end ---------------
                local boxBtn = G_addBtn(cell, self.layerNum, ccp(bx, boxY), "", boxPic, boxPic, showRewardFun, {scale=boxScale, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5, touchNum=5})
                boxBtn:setOpacity(0)
            end
        end

        -- 上下两个三角形
        local topTriangle = G_addSp(cell, ccp(bx, proY + barH/2), "acDE_icon_proTriangle.png", {childNum = 3, anchorCcp=ccp(0.5, 0)})
        local botTriangle = G_addSp(cell, ccp(bx, proY - barH/2 - G_getH(topTriangle)), "acDE_icon_proTriangle.png", {childNum = 3, anchorCcp=ccp(0.5, 1)})
        botTriangle:setRotationX(180)

        G_addWrapLb(cell, ccp(bx, proY+40), need, 22, 100, {fColor=fColor, anchorCcp=ccp(0.5, 0.5), lbType="center",childNum=6})
    end

    -- 一些军团的整体数据
    local bgSizeH = cellH - 360 - 50
    local bgSizeW = G_SW-40
    local bgY = G_is5x(cellH - 380, cellH - 380)
    local lbBg = G_addScale9Sp(cell, ccp(G_SW/2, bgY), "aliencampsite_titleBkg_v2.png", CCRect(181,31,1,1), CCSizeMake(bgSizeW, bgSizeH), {anchorCcp=ccp(0.5, 1), childNum=1})
    
    -- 标题
    local titleLb=G_addLb(lbBg, ccp(bgSizeW/2, bgSizeH - 10), getlocal("rebelReactor_lb34"), fontSize, {anchorCcp=ccp(0.5, 1), childNum=1})
    
    -- 交战状态
    local lbSx = 200
    local lbColor = ccc3(214, 181, 107)
    local lbInterval = G_is5x(30, 20)
    local lbY = titleLb:getPositionY() - G_getH(titleLb) - lbInterval
    local totalFlag = defenceEnemyVoApi:getFightFlagTotal()
    local descStr = ""
    if totalFlag == 0 then
        descStr = getlocal("unionDrill_status", {getlocal("rebelReactor_lb3")})
    elseif totalFlag == 1 then
        descStr = getlocal("unionDrill_status", {getlocal("allianceDomain_war_fighting")})
    elseif totalFlag == 2 then
        descStr = getlocal("unionDrill_status", {getlocal("allianceWar_battleEnd")})
    end
    local descLb=G_addLb(lbBg, ccp(lbSx, lbY), descStr, fontSize, {fColor=lbColor, anchorCcp=ccp(0, 1), childNum=1})
    lbY = descLb:getPositionY() - G_getH(descLb) - lbInterval

    -- 各种战斗状态的团员人数
    local totalNum = defenceEnemyVoApi:getTotalFightPersonNum() -- 参加战斗的总人数
    local fightingNum = math.max(0, defenceEnemyVoApi:getFightingPersonNum()) -- 战斗中的人数
    local loseNum = math.min(defenceEnemyVoApi:getLosePersonNum(), totalNum) -- 失守人数
    
    -- 交战中人数
    local descLb1=G_addLb(lbBg, ccp(lbSx, lbY), getlocal("rebelReactor_lb35", {fightingNum, totalNum}), fontSize, {fColor=lbColor, anchorCcp=ccp(0, 1), childNum=1})
    lbY = descLb1:getPositionY() - G_getH(descLb1) - lbInterval
    lbColor = ccc3(223, 94, 100)

    -- 战败人数
    local descLb2=G_addLb(lbBg, ccp(lbSx, lbY), getlocal("rebelReactor_lb36", {loseNum, totalNum}), fontSize, {fColor=lbColor, anchorCcp=ccp(0, 1), childNum=1})
    lbY = descLb2:getPositionY() - G_getH(descLb2) - lbInterval
    lbColor = G_ColorWhite
    
    -- 获得积分
    local curScore = defenceEnemyVoApi:getCurTatalScore() -- 积分值
    local descLb3=G_addLb(lbBg, ccp(lbSx, lbY), getlocal("serverwar_get_point")..curScore, fontSize, {fColor=lbColor, anchorCcp=ccp(0, 1), childNum=1})

end

function defenceEnemyTab2:tick()
    -- 红点刷新
    if self.redPoint_help then
        local isdeny = defenceEnemyVoApi:checkIsdeny() -- 被遣返的标识
        self.redPoint_help:setVisible(isdeny)
    end

    -- 活动结束后刷新一下数据
    if defenceEnemyVoApi:getAcOpenFlag() == 1 then
        local allFinishTime = defenceEnemyVoApi:getAllFinishTime()
        if allFinishTime and base.serverTime > allFinishTime and self.refreshFlag == false then
            if base.serverTime > self.refreshTs + 60 then
                self:refreshData()
            end
        end
    end
end

function defenceEnemyTab2:refreshData()
    self.refreshTs = base.serverTime
    local function requestEnd()
        self.refreshFlag = true
        if self:checkCanRefresh() == true then
            self:updateUI()
        end
    end
    defenceEnemyVoApi:requestAllianceData(requestEnd)
end

function defenceEnemyTab2:updateUI()

    -- 军团积分奖励领取状态刷新
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function defenceEnemyTab2:dispose()

    G_rp("public/daily_task_image_2016")

    spriteController:removePlist("public/aliencampsite2.plist")
    spriteController:removeTexture("public/aliencampsite2.png")

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/defenceEnemy/acDE_tab2_botBg.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/defenceEnemy/acDE_tab2Banner.jpg")

    self.layerNum = nil
    self.tv = nil
    self.redPoint = nil
    self.redPoint_help = nil
    self.refreshFlag = nil
    self.refreshTs = 0
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end