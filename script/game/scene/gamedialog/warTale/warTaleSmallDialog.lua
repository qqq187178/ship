-- buff显示窗口
warTaleSmallDialog=smallDialog:new()

function warTaleSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.message={}
	self.tv=nil
	return nc
end

--训练营结算
function warTaleSmallDialog:showBattleResultDialog(layerNum,isVictory, callback )
    self.message={}
    local size = CCSizeMake(550, 400)
    local fontSize = G_getLS(22,20)
    self.isTouch = true
    self.isUseAmi =true
    local dialogBg = G_getNewDialogBg2(size,layerNum, function() end)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setOpacity(0)
    -- 背景图
    local bgStr = "public/warTale/warTale_levelBg2.png"
    local ruleBgPic = "warTale_level_passRuleBg.png"
    if not isVictory then
        bgStr = "public/warTale/warTale_levelBg3.png"
        ruleBgPic = "warTale_level_passRuleBg1.png"
    end
    local bgSp = G_addSp_noPlist(self.bgLayer, bgStr, ccp(self.bgSize.width/2,self.bgSize.height/2+82), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=1})

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    local function touchLuaSpr()
        if self.isTouch==true then
            if self.bgLayer~=nil then
                PlayEffect(audioCfg.mouseClick)
                if callback then
                    callback()
                end
                --关闭挑战界面
                eventDispatcher:dispatchEvent("warTale.XlyChallengeClose", {})  
                --刷新训练营关卡界面
                eventDispatcher:dispatchEvent("warTale.refreshLevelDialog", {})            
                self:close()
            end
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-10)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))  

    --创建标题
    --左侧
    -- G_addSp(self.bgLayer, 
    --     ccp(size.width * 0.5, size.height),
    --     "newUI_taskTitleBg.png",
    --     { anchorCcp = ccp(1, 0)})

    --右侧
    -- G_addSp(self.bgLayer, 
    --     ccp(size.width * 0.5, size.height),
    --     "newUI_taskTitleBg.png",
    --     { anchorCcp = ccp(0, 0), flipX = true})

    local ruleNum = 0 --统计满足的条件
    local vo = warTaleVoApi:getVo()
    local perfect = vo.perfect
    local needArray = warTaleVoApi:getTmpStageInfo()
    local passLevelPosY = size.height - 30
    local scaleX = 0.8
    -- print("needArray======> ")
    -- G_dayin(needArray)

    --1-战斗回合不超过N回合胜利,2-损兵比例不超过X%,3-阵亡部队组数不超过N组，4-伤害不低于X，5-击杀坦克数不低于N
    for key, info in ipairs(needArray) do
        --背景
        local posY = G_getH(bgSp)-240-(key - 1)*42
        local ruleSp = G_addSp(bgSp, ccp(G_getW(bgSp)/2, posY),ruleBgPic, { anchorCcp = ccp(0.5, 1)})
        local picName = "warTale_stuTaskS0.png"
        local str = nil  
        local levelCol = {G_ColorWhite,G_ColorGreen,nil}
        if info.firstId == 2 then --损兵比例不超过X%
            local value = (info.value * 100)
            local curValue = perfect.n2 * 100
            str = getlocal("warTale_level_winRule" .. info.firstId, { curValue, value})
            if perfect.n2 <= info.value then --通过
                ruleNum = ruleNum + 1
                 picName = "warTale_stuTaskS1.png"
            end 
        elseif info.firstId == 3 then --阵亡部队组数不超过N组
            local curValue = perfect.n3
            str = getlocal("warTale_level_winRule" .. info.firstId, { curValue, info.value})
            if curValue <= info.value then --通过
                ruleNum = ruleNum + 1
                 picName = "warTale_stuTaskS1.png"
            end
        elseif info.firstId == 1 then --战斗回合不超过N回合胜利
            local curValue = perfect.n1
            str = getlocal("warTale_level_winRule" .. info.firstId, { curValue, info.value})
            if curValue <= info.value then --通过
                ruleNum = ruleNum + 1
                 picName = "warTale_stuTaskS1.png"
            end  
        elseif info.firstId == 4 then --伤害不低于X
            local curValue = perfect.n4
            str = getlocal("warTale_level_winRule" .. info.firstId, { math.ceil(curValue), info.value})
            if curValue >= info.value then --通过
                ruleNum = ruleNum + 1
                 picName = "warTale_stuTaskS1.png"
            end             
        elseif info.firstId == 5 then --击杀坦克数不低于N
            local curValue = perfect.n5
            str = getlocal("warTale_level_winRule" .. info.firstId, { curValue, info.value})
            if curValue >= info.value then --通过
                ruleNum = ruleNum + 1
                picName = "warTale_stuTaskS1.png"
            end
        end
        local lbX = 25
        local desLb = G_addWrapLb(ruleSp, ccp(lbX, G_getH(ruleSp)*0.5), str, G_getLS(20, 18), G_getW(ruleSp)-lbX-40, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=1})
        
        --标志
        G_addSp(ruleSp, ccp(G_getW(ruleSp) - 20 , G_getH(ruleSp)*0.5), picName,{anchorCcp = ccp(0.5, 0.5), childNum=2})   
    end

    local titleStr = nil
    if isVictory then
        local totalStarNum = #needArray
        if ruleNum == totalStarNum then --完美
            titleStr = getlocal("warTale_level_passTitle2")
        else --通关
            titleStr = getlocal("warTale_level_passTitle1")
        end
        -- 星星
        local starBeginX = (G_getW(bgSp)-53*(totalStarNum-1)-59)/2
        local starY = {G_getH(bgSp)-205, G_getH(bgSp)-210, G_getH(bgSp)-205}
        for i=1, totalStarNum, 1 do
            local starX = starBeginX+30+(i-1)*53
            local starPic = "warTale_level_passStar.png"
            if i <= ruleNum then
                starPic = "warTale_level_passStar1.png"
            end
            G_addSp(bgSp, ccp(starX, starY[i]), starPic, { anchorCcp = ccp(0.5, 0.5)})
        end
    else--失败
        titleStr = getlocal("warTale_level_passTitle3")
    end

    --标题 完美通关 通关
    local titleLb = G_addWrapLb(bgSp, ccp(G_getW(bgSp) * 0.5, G_getH(bgSp)-160),titleStr, G_getLS(48,36), 300,{lbType = "center", anchorCcp = ccp(0.5, 0.5), bold = true, fColor = G_ColorWhite} )
    if not isVictory then
        G_addSp(titleLb, getCenterPoint(titleLb), "warTale_level_passTitleShadow.png", {anchorCcp = ccp(0.5, 0.5), childNum=-1})
    end
    local sureHandler = function()
        -- body
    end
    --确认按钮
    G_createBotton(bgSp,ccp(G_getW(bgSp) * 0.5, 60),{getlocal("ok"),G_getLS(22,18)},"newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",sureHandler, 1,-(layerNum-1)*20-4)   

    --当前损兵率
    local levelCol = {G_ColorWhite,G_ColorRed3,nil}
    local curValue = (perfect.n2 * 100)
    local str = getlocal("warTale_level_losePro", {curValue})
    local desLb = G_addLb(bgSp, ccp(G_getW(bgSp) * 0.5, 102), str, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})

    --关闭的提示
    G_addWrapLb(bgSp, ccp(G_getW(bgSp) * 0.5, - 50), getlocal("ac_kxdllj_lb1"), G_getLS(20,18), G_getW(bgSp)-10,{lbType = "center", bold = true, anchorCcp = ccp(0.5, 0.5)})
end

--奖励预览与领取
function warTaleSmallDialog:showXlyReward(layerNum , stageIdx )

    self.curStage = warTaleVoApi:getStageInfo(stageIdx)
    local rewardTb = {}
    local titleTb = {}
    local reward = warTaleVoApi:getRewardInfoByStageIdx(stageIdx)
    for k,v in pairs(reward) do
        local item = FormatItem(v,nil,true)
        local str = getlocal("warTale_rewardTitle"..k)
        table.insert(rewardTb,item)
        table.insert(titleTb,str)
    end

    local titleStr = getlocal("super_weapon_challenge_reward_preview")
    self.layerNum = layerNum
    self.isUseAmi = true
    self.isTouch = true

    self.dialogLayer = CCLayer:create()    
    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setAnchorPoint(ccp(0.5, 0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(touchDialogBg)
    
    local function closeDialog()
        self:close()
    end
    self.bgSize = CCSizeMake(560, 750)
    local function onClickClose()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        closeDialog()
    end
    local dialogBg, titleBg, titleLb, closeBtnItem, closeBtn = G_getNewDialogBg(self.bgSize, titleStr, G_getLS(32, 28), nil, self.layerNum, true, onClickClose, nil)
    self.bgLayer = dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    self:show()
    sceneGame:addChild(self.dialogLayer, self.layerNum)

    local tvBgPosY = self.bgSize.height - 80
    if tipLb then
        local tipsLb = GetTTFLabelWrap(tipLb, 22, CCSizeMake(self.bgSize.width - 40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        tipsLb:setAnchorPoint(ccp(0.5, 1))
        tipsLb:setPosition(ccp(self.bgSize.width / 2, self.bgSize.height - 80))
        tipsLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(tipsLb)
        tvBgPosY = tipsLb:getPositionY() - tipsLb:getContentSize().height - 15
    end
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png", CCRect(14, 14, 1, 1), function()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width - 40, tvBgPosY - 25))
    tvBg:setAnchorPoint(ccp(0.5, 1))
    tvBg:setPosition(ccp(self.bgSize.width / 2, tvBgPosY))
    self.bgLayer:addChild(tvBg)
    local rewardTv
    local iconSize = 80
    local row, iconSpaceX = 5, 20
    local cellNum = 0
    local tb={} --每个奖励列表的cell行数 和 是第几种奖励
    for k, v in pairs(rewardTb) do
        local rewardCol = math.ceil(#v / row)
        cellNum = cellNum+rewardCol+1
        table.insert(tb,{cellNum,k})
    end

    local rewardTvSize = CCSizeMake(tvBg:getContentSize().width - 6, tvBg:getContentSize().height - 6)
    rewardTv = G_createTableView(rewardTvSize, cellNum, CCSizeMake(rewardTvSize.width, iconSize + iconSpaceX), function(cell, cellSize, idx, cellNum)
        local function initRewardTitle(rewardTitleStr, tableID)
            local rewardTitleLb = GetTTFLabel(rewardTitleStr, 25, true)
            local rewardTitleBg = CCSprite:createWithSpriteFrameName("newUI_titleBkg.png")
            rewardTitleBg:setPosition(ccp(cellSize.width / 2, cellSize.height / 2))
            cell:addChild(rewardTitleBg)
            local titleBgWidth = G_getW(rewardTitleBg)
            local titleBgHeight = G_getH(rewardTitleBg)
            rewardTitleLb:setPosition(ccp(titleBgWidth * 0.5, titleBgHeight * 0.5))
            rewardTitleBg:addChild(rewardTitleLb)

            -- print("tableID  ====> " .. tableID )
            -- G_dayin(self.curStage)
            -- --看看能领奖励不 
            local btnStr = nil
            local canClick = true
            if self.curStage and self.curStage[1] and self.curStage[1] > 0 then --这个时候代表通关了
                local rewardStatus = self.curStage[3] 
                if self.curStage[1] == 2 then --完美通关
                    if rewardStatus[tableID] == 0 then --通关奖励没有领取
                        btnStr = getlocal("daily_scene_get")
                    elseif rewardStatus[tableID] == 1 then --通关奖励已经领取
                        btnStr = getlocal("activity_hadReward")
                        canClick = false
                    end
                else --普通通关
                    if tableID == 1 then
                        if rewardStatus[tableID] == 0 then --通关奖励没有领取
                            btnStr = getlocal("daily_scene_get")
                        elseif rewardStatus[tableID] == 1 then --通关奖励已经领取
                            btnStr = getlocal("activity_hadReward")
                            canClick = false
                        end
                    elseif tableID == 2 then
                        btnStr = getlocal("noReached")
                        canClick = false
                    end
                end
            else
                btnStr = getlocal("noReached")
                canClick = false
            end

            if btnStr then
                if canClick then --按钮
                    local sureHandler = function()
                        --去领取
                        warTaleVoApi:receiveAward(stageIdx, tableID, function()
                            --刷新下当前页面
                            self.curStage = warTaleVoApi:getStageInfo(stageIdx)
                            self.rewardTv:reloadData()

                            --刷新训练营关卡界面
                            eventDispatcher:dispatchEvent("warTale.refreshLevelDialog", {})
                        end )
                    end
                    --创建领取按钮
                     G_createBotton(rewardTitleBg,ccp(titleBgWidth/2 + 170, titleBgHeight - 125),
                        {btnStr,G_getLS(22,18)},
                        "newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",
                        sureHandler, 0.6,-(layerNum-1)*20-4)  
                else --仅仅是文字

                    G_addWrapLb(rewardTitleBg, ccp(titleBgWidth/2 + 170, titleBgHeight - 125), btnStr, 
                        G_getLS(22,18), 150, {lbType = "center",anchorCcp = ccp(0.5, 0.5) } )
                end
            end    
        end
        
        local cellIndex = idx
        local data
        local tableID = 1 --1普通，2完美 第几种奖励
        local preCol = 0  --之前的奖励总共行数
        for k,v in pairs(tb) do
            if idx<v[1] then
                tableID = v[2]
                data = rewardTb[tableID]
                if k~=1 then
                    preCol = tb[k-1][1]
                end
                break  
            end
        end

        if idx == 0 or ((idx - preCol) == 0) then
            initRewardTitle(titleTb[tableID], tableID)
            cellIndex = nil
        elseif idx > 0 and tableID==1 then
            cellIndex = idx- 1
        else
            cellIndex = idx - preCol-1
        end
       
        if cellIndex then
            local firstPosX = (cellSize.width - (row * iconSize + (row - 1) * iconSpaceX)) / 2
            local startIndex = cellIndex * row + 1
            local endIndex = startIndex + row - 1
            local index = 0
            for i = startIndex, endIndex do
                local item = data[i]
                if item then
                    index = index + 1
                    local function showNewPropDialog()
                        if rewardTv:getIsScrolled() == false then
                            G_showNewPropInfo(self.layerNum + 1, true, true, nil, item, nil, nil, nil, nil, true)
                        end
                    end
                    local icon, scale = G_getItemIcon(item, 100, false, self.layerNum, showNewPropDialog)
                    icon:setScale(iconSize / icon:getContentSize().height)
                    scale = icon:getScale()
                    icon:setAnchorPoint(ccp(0, 0.5))
                    icon:setPosition(ccp(firstPosX + (index - 1) * (iconSize + iconSpaceX), cellSize.height / 2))
                    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                    cell:addChild(icon)

                    local numLb = GetTTFLabel("x" .. FormatNumber(item.num), 18)
                    local numBg = CCSprite:createWithSpriteFrameName("newUI_numBkg.png")
                    numBg:setAnchorPoint(ccp(0, 1))
                    numBg:setRotation(180)
                    numBg:setScaleX((numLb:getContentSize().width + 15) / numBg:getContentSize().width)
                    numBg:setScaleY(numLb:getContentSize().height / numBg:getContentSize().height)
                    numBg:setPosition(icon:getPositionX() + iconSize - 5, icon:getPositionY() - iconSize / 2 + 5)
                    cell:addChild(numBg, 1)
                    numLb:setAnchorPoint(ccp(1, 0))
                    numLb:setPosition(numBg:getPosition())
                    cell:addChild(numLb, 1)
                end
            end
        end
    end)
    rewardTv:setPosition(ccp((tvBg:getContentSize().width - rewardTvSize.width) / 2, (tvBg:getContentSize().height - rewardTvSize.height) / 2))
    rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    tvBg:addChild(rewardTv)
    self.rewardTv = rewardTv

    --添加上下屏蔽层
    local upShiedldBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    upShiedldBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    upShiedldBg:setAnchorPoint(ccp(0.5, 0))
    upShiedldBg:setPosition(self.bgSize.width / 2, tvBg:getPositionY())
    upShiedldBg:setTouchPriority( - (self.layerNum - 1) * 20 - 3)
    upShiedldBg:setOpacity(0)
    self.bgLayer:addChild(upShiedldBg)
    local downShiedldBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    downShiedldBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    downShiedldBg:setAnchorPoint(ccp(0.5, 1))
    downShiedldBg:setPosition(self.bgSize.width / 2, tvBg:getPositionY() - tvBg:getContentSize().height)
    downShiedldBg:setTouchPriority( - (self.layerNum - 1) * 20 - 3)
    downShiedldBg:setOpacity(0)
    self.bgLayer:addChild(downShiedldBg)

end

--显示排行最高的人
function warTaleSmallDialog:showRankTop(layerNum)
    self.message={}
    local size = CCSizeMake(550, 360)
    local fontSize = G_getLS(22,20)
    self.isTouch = true
    self.isUseAmi =true
    local dialogBg = G_getNewDialogBg2(size,layerNum, function() end)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    local function touchLuaSpr()
        if self.isTouch==true then
            if self.bgLayer~=nil then
                PlayEffect(audioCfg.mouseClick)         
                self:close()
            end
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-10)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))  

    --创建标题
    --左侧
    G_addSp(self.bgLayer, 
        ccp(size.width * 0.5, size.height),
        "acXlyTitleBg.png",
        { anchorCcp = ccp(1, 0)})

    --右侧
    G_addSp(self.bgLayer, 
        ccp(size.width * 0.5, size.height),
        "acXlyTitleBg.png",
        { anchorCcp = ccp(0, 0), flipX = true})

    --标题
    G_addWrapLb(self.bgLayer, ccp(size.width * 0.5, size.height + 2),getlocal("ac_xly_rankTitle"), G_getLS(40,36), 300,
        {lbType = "center", anchorCcp = ccp(0.5, 0), bold = true, fColor = G_ColorYellowPro2 } )

    local passLevelPosY = size.height - 30
    local scaleX = 0.8

    --头像背景 
    local headBg = G_addSp(self.bgLayer, 
                ccp(size.width * 0.5 - 100, size.height * 0.5), 
                "acXlyHeadBg.png", { anchorCcp = ccp(0.5, 0.5)} )

    local headId = nil
    -- 没人就显示虚位以待
    local fontSize =  G_getLS(22,18)
    -- local playerInfo = warTaleVoApi:getRankInfo()

    if playerInfo then --有玩家
        headId = playerInfo.headId

        --玩家名字
        G_addWrapLb(self.bgLayer, 
            ccp(size.width * 0.5, size.height - 120), playerInfo.nikeName,fontSize, size.width* 0.5,
            {lbType = "left", bold = true, anchorCcp = ccp(0, 1)})
        --战斗力
        G_addWrapLb(self.bgLayer, 
            ccp(size.width * 0.5, size.height - 155), getlocal("world_war_power", {playerInfo.fightNum}) ,fontSize, size.width* 0.5,
            {lbType = "left", bold = true, anchorCcp = ccp(0, 1)})
        --通关数
        G_addWrapLb(self.bgLayer, 
            ccp(size.width * 0.5, size.height - 190), getlocal("ac_xly_passLevelCount", {playerInfo.passNum}) ,fontSize, size.width* 0.5,
            {lbType = "left", bold = true, anchorCcp = ccp(0, 1)})
        --损兵比例
        local levelCol = {G_ColorWhite,G_ColorRed3,nil}
        local curValue =(playerInfo.averageLose * 100)
        local str = getlocal("ac_xly_losePro", {curValue})
        local desLb = G_getRichTextLabel(str, levelCol, fontSize,size.width* 0.5,
            kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        desLb:setAnchorPoint(ccp(0, 1))
        desLb:setPosition(ccp(size.width * 0.5, size.height - 225))
        self.bgLayer:addChild(desLb)   

        --创建头像
        local headWidth =  G_getW(headBg) * 0.35
        local posX = G_getW(headBg) * 0.5
        local posY = G_getH(headBg) * 0.5

        local headSp =  playerVoApi:getPersonPhotoSp(playerInfo.headId, headWidth )
        headBg:addChild(headSp)
        headSp:setAnchorPoint(ccp(0.5, 0.5))
        headSp:setPosition(posX, posY)
        local scale = headWidth / G_getW(headSp)
        headSp:setScale(scale)

        local head1Bg = playerVoApi:getPlayerHeadFrameSp(playerInfo.headBgId)
        if head1Bg then
            headBg:addChild(head1Bg)
            local scale = headWidth / G_getW(head1Bg)
            head1Bg:setScale(scale)
            head1Bg:setAnchorPoint(ccp(0.5, 0.5))
            head1Bg:setPosition(posX, posY)
        end
    end

    --当前冠军
    G_addWrapLb(headBg, ccp(G_getW(headBg) * 0.5, G_getH(headBg) - 25),getlocal("ac_xly_rankTopTip"), fontSize, 300,
        {lbType = "center", anchorCcp = ccp(0.5, 1), bold = true, fColor = G_ColorYellowPro2 } ) 
    --关闭的提示
    G_addWrapLb(self.bgLayer, 
        ccp(size.width * 0.5, - 15), getlocal("ac_kxdllj_lb1"), G_getLS(22,18), size.width,
        {lbType = "center", bold = true, anchorCcp = ccp(0.5, 1)})
end

--全服奖励预览
function warTaleSmallDialog:showXlyTotalServerReward(layerNum , info )

    local commonReward = FormatItem(info.reward ,nil,true)
    local titleStr = getlocal("super_weapon_challenge_reward_preview")
    self.layerNum = layerNum
    self.isUseAmi = true
    self.isTouch = true

    self.dialogLayer = CCLayer:create()    
    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setAnchorPoint(ccp(0.5, 0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(touchDialogBg)
    
    local function closeDialog()
        self:close()
    end
    self.bgSize = CCSizeMake(560, 300)
    local function onClickClose()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        closeDialog()
    end
    local dialogBg, titleBg, titleLb, closeBtnItem, closeBtn = G_getNewDialogBg(self.bgSize, titleStr, G_getLS(32, 28), nil, self.layerNum, true, onClickClose, nil)
    self.bgLayer = dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    self:show()
    sceneGame:addChild(self.dialogLayer, self.layerNum)

    local tvBgPosY = self.bgSize.height - 80
    if tipLb then
        local tipsLb = GetTTFLabelWrap(tipLb, 22, CCSizeMake(self.bgSize.width - 40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        tipsLb:setAnchorPoint(ccp(0.5, 1))
        tipsLb:setPosition(ccp(self.bgSize.width / 2, self.bgSize.height - 80))
        tipsLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(tipsLb)
        tvBgPosY = tipsLb:getPositionY() - tipsLb:getContentSize().height - 15
    end
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("rankKuang.png", CCRect(15, 15, 2, 2), function()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width - 40, tvBgPosY - 25))
    tvBg:setAnchorPoint(ccp(0.5, 1))
    tvBg:setPosition(ccp(self.bgSize.width / 2, tvBgPosY))
    self.bgLayer:addChild(tvBg)

    local iconSize = 80
    local startX = self.bgSize.width * 0.5 - 180
    if #commonReward == 1 then
        startX = self.bgSize.width * 0.5
    elseif #commonReward == 2 then
        startX = self.bgSize.width * 0.5 - 40
    elseif #commonReward == 3 then
        startX = self.bgSize.width * 0.5 - 90
    elseif #commonReward == 4 then
         startX = self.bgSize.width * 0.5 - 140
    end

    for k1,v1 in pairs(commonReward) do
        --奖励
        local function clickItemIcon()
            G_showNewPropInfo(self.layerNum+1,true,nil,nil,v1,nil,nil,nil)
        end
        local icon,iconScale
        icon,iconScale=G_getItemIcon(v1, iconSize, false,self.layerNum,clickItemIcon)
        icon:setTouchPriority(-(self.layerNum-1)*20-4)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition( startX + (k1-1)*90,  self.bgSize.height * 0.4)

        self.bgLayer:addChild(icon, 1)
        G_addSp(icon, ccp(icon:getContentSize().width-5,5), "newBlackFadeBar.png" , {anchorCcp = ccp(0, 1), rotate = 180 })
        local numLb=GetTTFLabel("x"..FormatNumber(v1.num),25, true)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb, 1)
    end


    --添加上下屏蔽层
    local upShiedldBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    upShiedldBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    upShiedldBg:setAnchorPoint(ccp(0.5, 0))
    upShiedldBg:setPosition(self.bgSize.width / 2, tvBg:getPositionY())
    upShiedldBg:setTouchPriority( - (self.layerNum - 1) * 20 - 3)
    upShiedldBg:setOpacity(0)
    self.bgLayer:addChild(upShiedldBg)
    local downShiedldBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    downShiedldBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    downShiedldBg:setAnchorPoint(ccp(0.5, 1))
    downShiedldBg:setPosition(self.bgSize.width / 2, tvBg:getPositionY() - tvBg:getContentSize().height)
    downShiedldBg:setTouchPriority( - (self.layerNum - 1) * 20 - 3)
    downShiedldBg:setOpacity(0)
    self.bgLayer:addChild(downShiedldBg)

    --已经领取的标记
    if info.status == 2 then
        G_addWrapLb(self.bgLayer, 
            ccp(G_getW(self.bgLayer) * 0.5, 50),
            getlocal("activity_hadReward"),  G_getLS(25,21), 400,
            {lbType = "center", anchorCcp = ccp(0.5, 0.5), bold = true, fColor = G_ColorGreen2} )
    end
end

function warTaleSmallDialog:dispose()
	self.message={}
	self.tv=nil
    self.curStage = nil
    self.rewardTv = nil
    self.isTouch = nil
    self.isUseAmi =nil
    self.bgSize = nil
    self.layerNum = nil
end
