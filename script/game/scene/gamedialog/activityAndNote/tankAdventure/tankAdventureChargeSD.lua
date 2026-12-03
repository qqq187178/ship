tankAdventureChargeSD=newSmallDialog:new()

function tankAdventureChargeSD:new(tabIdx)
    local nc={
        tabIdx = tabIdx,
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function tankAdventureChargeSD:initContent()
    base:addNeedRefresh(self)
    self.dialogWidth = self.bgLayer:getContentSize().width
    self.dialogHeight = self.bgLayer:getContentSize().height
    self.openTime = base.serverTime

    self.bgLayer:setOpacity(0)
    if self.titleLb then
        self.titleLb:setVisible(false)
    end

    local closeFunc = function()
        self.needRefresh = nil
        self:close()
    end

    local bg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 0), "tankAdventure_sdBg.png", CCRect(240, 25, 1, 1), CCSizeMake(self.dialogWidth, self.dialogHeight), {anchorCcp = ccp(0.5,0), childNum=0})
    local mw,mh = G_getW(bg), G_getH(bg)

    -- 标题、关闭按钮
    local titleBg = G_addScale9Sp(bg, ccp(mw/2+2,G_getH(bg) + 4), "ac_lhlj_detail_tbg.png", CCRect(110, 20, 2, 2), CCSizeMake(self.dialogWidth, 40), {anchorCcp=ccp(0.5, 1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg), self.titleStr,G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    self.itemCfg = {{},{},{}}
    for k, v in pairs(tankAdventureVoApi:getCfg().equiplist) do
        self.itemCfg[1][v.id] = v
    end
    for k, v in pairs(tankAdventureVoApi:getCfg().skillslist) do
        self.itemCfg[2][v.id] = v
    end
    for k, v in pairs(tankAdventureVoApi:getCfg().petslist) do
        self.itemCfg[3][v.id] = v
    end

    self:refresh()
end

function tankAdventureChargeSD:refresh() 
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end
    self.buyBtnTb = {}
    self.buyBtnLb = {}

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,3)

    self:showLottery(self.thisNode) 
end

function tankAdventureChargeSD:showLottery(parent)
    
    local gjwfCfg = tankAdventureVoApi:getCfg()
    local lbSize = G_getLS(18, 16)
    local titleTextTb = {getlocal("tankAdventure_playerTab1"),getlocal("tankAdventure_playerTab2"),getlocal("tankAdventure_menuBtnLb2")}
    for i = 2, 3, 1 do
        local cfg = gjwfCfg[i == 2 and "skillDrawCost" or "petDrawCost"] -- 抽奖次数
        local gemEachCost = gjwfCfg[i == 2 and "skillDrawGem" or "petDrawGem"] -- 钻石补足价格
        local bgY = i == 2 and self.dialogHeight-315 or self.dialogHeight-595

        local curLv,curPro,proV1,proV2 = tankAdventureVoApi:getLotteryLv(i)
        local contentBg = G_addSp_noPlist(parent, "public/tankAdventure/lotteryBanner"..i..".png", ccp(self.dialogWidth/2, bgY), {anchorCcp = ccp(0.5,0),layerNum = self.layerNum,touchNum = 1})
        local titleBg = G_addSp(contentBg, ccp(G_getW(contentBg),G_getH(contentBg)), "tankAdventure_draw"..i..".png", {anchorCcp=ccp(1,1)})
        G_addLb(titleBg, ccp(G_getW(titleBg)-25, G_getH(titleBg)/2), titleTextTb[i], G_getLS(20,18), {anchorCcp = ccp(1,0.5)})

        local function lottery(drawIndex,gemCost)
            if tankAdventureVoApi:getFuncIsUnlocked(4+i,1) == false then
                do
                    return
                end
            end
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    playerVoApi:setGems(playerVoApi:getGems()-gemCost)
                    tankAdventureVoApi:updateData(sData.data)
                    self:refresh()
                    eventDispatcher:dispatchEvent("tankAdv.refresh", {})
                    if sData.data.reward then
                        self:showLotteryReward(i,sData.data.reward) 
                        -- local rewardTb = {g={}}
                        -- for k, v in pairs(sData.data.reward) do
                        --     local temp = {}
                        --     temp["lot_"..i.."_"..k] = v --假道具 i代表装备/技能/宠物 k代表配置ID
                        --     table.insert(rewardTb.g,temp)
                        -- end
                        -- FormatItem2(rewardTb,false,true,nil)
                    end
                end
            end	
            socketHelper:tankAdv_lottery(i,drawIndex,gemCost,socketCallback)
        end

        for k, v in pairs(cfg) do
            local costItem = FormatItem(v.cost)[1] -- 消耗的道具
            local ownPNum = tankAdventureVoApi:getItemNum(costItem.key)
            local costGems = 0
            local ownGems = playerVoApi:getGems()
            if ownPNum < costItem.num then
                costGems = (costItem.num - ownPNum)*gemEachCost
            end
            -- 抽奖按钮
            local function btnFunc()
                if tankAdventureVoApi:getFuncIsUnlocked(4+i,1) == false then
                    do
                        return
                    end
                end
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                local function confirmHandler()
                    lottery(k, costGems)
                end

                if costGems > 0 and costGems > ownGems then
                    G_checkGem(costGems,getlocal("ac_ainlt_lb2",{costGems}),self.layerNum+1)
                    self:close()
                else
                    local keyName = "tankAdv_lottery"..i
                    local function secondTipFunc(sbFlag)
                        local sValue=base.serverTime .. "_" .. sbFlag
                        G_changePopFlag(keyName,sValue)
                    end
                    if costGems > 0 then
                        G_showNewDailyPrompt(costGems, self.layerNum+1, getlocal("tankAdventure_lotteryLb2", {costGems,v.num}), "tankAdventure_draw_"..i, confirmHandler)
                    else
                        confirmHandler()
                    end
                end
            end
            local btnPosX, btnPosY = k == 1 and G_getW(contentBg)-255 or G_getW(contentBg)-80 , 60
            local btnPic = k == 1 and "ac_lhlj_btn_yellow.png" or "ac_lhlj_btn_blue.png"
            local btnDraw = G_addBtn(contentBg, self.layerNum, ccp(btnPosX, btnPosY), "", btnPic, btnPic, btnFunc, {anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.7})
    
            -- 消耗展示
            local costNode = CCNode:create()
            costNode:setAnchorPoint(ccp(0.5,0.5))
            contentBg:addChild(costNode, 3)
            local iconSize = 30
            local nodeW = 0
    
            -- 道具消耗
            if ownPNum > 0 then
                local drawItemIcon = G_addItem(costNode, nil, ccp(nodeW, 0), iconSize, costItem, {isShowNum=false,isNoBg=true,anchorCcp=ccp(0,0.5),childNum=1})
                nodeW = nodeW + iconSize
    
                local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), math.min(ownPNum, costItem.num) , lbSize, {anchorCcp=ccp(0, 0.5), childNum=1})
                nodeW = nodeW + G_getW(ownNumLb)
            end

            if costGems > 0 then
                if ownPNum > 0 then
                    local lbAdd = G_addLb(costNode, ccp(nodeW, 0), " + ", lbSize, {anchorCcp=ccp(0, 0.5), childNum=1})
                    nodeW = nodeW + G_getW(lbAdd)
                end

                -- 钻石图标
                local icon_gem = G_addSp(costNode, ccp(nodeW, 0), "IconGold.png", {anchorCcp = ccp(0, 0.5)})
                local gemScale = iconSize/G_getW(icon_gem)
                icon_gem:setScale(gemScale)
                nodeW = nodeW + iconSize
    
                local lb_gem = G_addLb(costNode, ccp(nodeW, 0), costGems, lbSize, {anchorCcp = ccp(0,0.5),fColor = G_ColorBlack})
                lb_gem:setColor(ownGems < costGems and G_ColorRed or G_ColorWhite)
                nodeW = nodeW + G_getW(lb_gem)
            end
    
            costNode:setContentSize(CCSizeMake(nodeW, 1))
            costNode:setPosition(ccp(btnPosX, btnPosY-40))

            G_addLb(contentBg, ccp(btnPosX, btnPosY), getlocal("tankAdventure_lotteryLb1",{v.num}), lbSize, {anchorCcp = ccp(0.5,0.5),fColor = ccc3(51,51,51),bold = true,childNum=2})
        end

    end
end

function tankAdventureChargeSD:showLotteryReward(type,reward) 
    if self ~= nil and self.rewardNode ~= nil then
		self.rewardNode:removeFromParentAndCleanup(true)
		self.rewardNode = nil
	end

	self.rewardNode = CCNode:create()
	self.rewardNode:setPosition(0,0)
	self.bgLayer:addChild(self.rewardNode,20)

    local function closeSelf()
        if self ~= nil and self.rewardNode ~= nil then
            self.rewardNode:removeFromParentAndCleanup(true)
            self.rewardNode = nil
        end
    end
    local rewardBg = G_addScale9Sp(self.rewardNode, ccp(self.dialogWidth/2,self.dialogHeight/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {childNum = 999, anchorCcp = ccp(0.5,0.5), opacity = 255, touchNum=11, layerNum=self.layerNum, callFun = closeSelf})
    local totalNum = SizeOfTable(reward.g)
    local iconW,iconS = 80,10
    local rowNum = math.min(7,totalNum)
    local totalH = (iconW + iconS) * math.ceil(totalNum/rowNum) - iconS
    local usePosX = G_SW/2 - ((iconW + iconS) * rowNum - iconS)/2
    local startPosX = usePosX
    local usePosY = G_SH/2 + totalH/2

    local curRow = 0
    local curNum = 0
    for k, v in pairs(reward.g) do

        local rKey = tonumber(string.sub(k, 3))
        local function showDetail()
            if type == 1 then
                tankAdventureVoApi:showEquipDetail(rKey,self.layerNum + 2,nil)
            elseif type == 2 then
                tankAdventureVoApi:showSkillDetail(rKey,self.layerNum + 2,nil)
            elseif type == 3 then
                tankAdventureVoApi:showPetDetail(rKey,self.layerNum + 2,nil)
            end
        end

        local rewardIcon,rewardCfg,rewardRare
        if type == 1 then
            rewardCfg = self.itemCfg[1][rKey]
            rewardRare = rewardCfg.ra
            rewardIcon = tankAdventureVoApi:getEquipIcon(rewardBg,rKey,{touchFunc = showDetail,noPro = true,anchorCcp = ccp(0,1),posTb = ccp(usePosX,usePosY),layerNum = self.layerNum+1,touchNum = 12})
        elseif type == 2 then
            rewardCfg = self.itemCfg[2][rKey]
            rewardRare = rewardCfg.rare
            rewardIcon = tankAdventureVoApi:getSkillIcon(rewardBg,rKey,{touchFunc = showDetail,noPro = true,anchorCcp = ccp(0,1),posTb = ccp(usePosX,usePosY),layerNum = self.layerNum+1,touchNum = 12})
        elseif type == 3 then
            rewardCfg = self.itemCfg[3][tonumber(string.sub(k, 3))]
            rewardRare = rewardCfg.ra
            rewardIcon = tankAdventureVoApi:getPetIcon(rewardBg,rKey,{touchFunc = showDetail,noPro = true,anchorCcp = ccp(0,1),posTb = ccp(usePosX,usePosY),layerNum = self.layerNum+1,touchNum = 12})
        end
        rewardIcon:setScale(80/G_getW(rewardIcon))

        G_addLb(rewardIcon, ccp(G_getW(rewardIcon)-5, 5), "x"..v, 20, {anchorCcp = ccp(1,0),childNum = 20})
        local function showGlow1()
            rewardIcon:setVisible(true)
            if (rewardRare < 4) or (rewardRare > 7) then
                do return end
            end
            local glowPic = G_addSp(rewardIcon, getCenterPoint(rewardIcon), "tankAdventure_rewardGlow1_"..rewardRare..".png", {childNum = -1,anchorCcp = ccp(0.5,0.5),scale = 0.8,opacity = 180})
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            glowPic:setBlendFunc(blendFunc)
            local spwan1 = CCSpawn:createWithTwoActions(CCRotateBy:create(0.5, -45),CCScaleTo:create(3/30, 1.1))
            local ccFadeTo1 = CCFadeTo:create(0.2, 0)
            local acArr = CCArray:create()
            acArr:addObject(spwan1)
            acArr:addObject(ccFadeTo1)
            glowPic:runAction(CCSequence:create(acArr))
        end
        local function showGlow2()
            if (rewardRare < 4) or (rewardRare > 7) then
                do return end
            end
            local glowPic = G_addSp(rewardIcon, getCenterPoint(rewardIcon), "tankAdventure_rewardGlow2_"..rewardRare..".png", {childeNum = 1,anchorCcp = ccp(0.5,0.5),scale = 1.1,opacity = 0})
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            glowPic:setBlendFunc(blendFunc)
            local ccFadeTo1 = CCFadeTo:create(20/30, 255)
            local ccFadeTo2 = CCFadeTo:create(20/30, 0)
            local acArr = CCArray:create()
            acArr:addObject(ccFadeTo1)
            acArr:addObject(ccFadeTo2)
            local seq = CCSequence:create(acArr)
            local repeatForever = CCRepeatForever:create(seq)
            glowPic:runAction(repeatForever)
        end
        local delayTime = 0
        if totalNum > 35 then
            delayTime = curRow*0.02
        else
            delayTime = curNum*0.02
        end
        rewardIcon:setVisible(false)
        local delay1 = CCDelayTime:create(delayTime)
        local ccCallFunc1 = CCCallFunc:create(showGlow1)
        local ccMoveBy1 = CCMoveBy:create(2/30, ccp(0, 10))
        local ccMoveBy2 = CCMoveBy:create(2/30, ccp(-5, -10))
        local ccMoveBy3 = CCMoveBy:create(2/30, ccp(5, 10))
        local ccMoveBy4 = CCMoveBy:create(2/30, ccp(-5, -10))
        local ccMoveBy5 = CCMoveBy:create(2/30, ccp(5, 5))
        local ccMoveBy6 = CCMoveBy:create(2/30, ccp(-5, -10))
        local ccMoveBy7 = CCMoveBy:create(2/30, ccp(5, 5))
        local delay2 = CCDelayTime:create(5/30)
        local ccCallFunc2 = CCCallFunc:create(showGlow2)
        local acArrb = CCArray:create()
        acArrb:addObject(delay1)
        acArrb:addObject(ccCallFunc1)
        if rewardRare >=4 then
            acArrb:addObject(ccMoveBy1)
            acArrb:addObject(ccMoveBy2)
            acArrb:addObject(ccMoveBy3)
            acArrb:addObject(ccMoveBy4)
            acArrb:addObject(ccMoveBy5)
            acArrb:addObject(ccMoveBy6)
            acArrb:addObject(ccMoveBy7)
        end
        acArrb:addObject(delay2)
        acArrb:addObject(ccCallFunc2)
        rewardIcon:runAction(CCSequence:create(acArrb))

        usePosX = usePosX + iconW + iconS
        if (usePosX + iconW) > G_SW then
            usePosX = startPosX
            usePosY = usePosY - (iconW + iconS)
            curRow = curRow + 1
        end
        curNum = curNum + 1
    end
end

function tankAdventureChargeSD:disposeOther() 
    base:removeFromNeedRefresh(self)
    eventDispatcher:dispatchEvent("tankAdv.refresh", {})
end

function tankAdventureChargeSD:tick() 

end