acQdzlDialog = commonDialog:new()

function acQdzlDialog:new(refreshCallFunc)
    local nc={
        isAuto = false,
        isLandPosTb = { --16个岛的坐标
            [1] = ccp(440,G_SH - 195),
            [2] = ccp(590,G_SH - 245),
            [3] = ccp(430,G_SH - 270),
            [4] = ccp(310,G_SH - 250),
            [5] = ccp(130,G_SH - 225),
            [6] = ccp(45,G_SH - 315),
            [7] = ccp(230,G_SH - 345),
            [8] = ccp(550,G_SH - 345),
            [9] = ccp(540,G_SH - 420),
            [10] = ccp(350,G_SH - 430),
            [11] = ccp(115,G_SH - 460),
            [12] = ccp(470,G_SH - 520),
            [13] = ccp(150,G_SH - 565),
            [14] = ccp(100,G_SH - 665),
            [15] = ccp(490,G_SH - 615),
            [16] = ccp(290,G_SH - 675),
        },
        nameBgPosTb = { --岛的名字标签的修正坐标
            [1] = ccp(0,-30),
            [2] = ccp(0,-30),
            [3] = ccp(0,-40),
            [4] = ccp(0,-30),
            [5] = ccp(0,-50),
            [6] = ccp(0,-40),
            [7] = ccp(0,-50),
            [8] = ccp(0,-20),
            [9] = ccp(0,-55),
            [10] = ccp(0,-25),
            [11] = ccp(-20,-70),
            [12] = ccp(0,-20),
            [13] = ccp(0,-30),
            [14] = ccp(0,-50),
            [15] = ccp(0,-80),
            [16] = ccp(0,-60),
        },
        boxPos = ccp(G_SW-75,G_is5x(360,210)),--宝箱的位置，奖励飞向的目标坐标
        boxAniTb = {},
    }
    setmetatable(nc, self)

    nc.refreshCallFunc=refreshCallFunc

    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    G_ap("public/acQdzl/acQdzlImg1")
    G_ap("public/acQdzl/acQdzlAni1")

    return nc
end

function acQdzlDialog:dispose()
    eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    self.overDayEventListener = nil
    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    if self.cloudNode1 then
        self.cloudNode1:stopAllActions()
        self.cloudNode1:removeFromParentAndCleanup(true)
        self.cloudNode1=nil
    end
    if self.cloudNode2 then
        self.cloudNode2:stopAllActions()
        self.cloudNode2:removeFromParentAndCleanup(true)
        self.cloudNode2=nil
    end
    self = nil
    G_rp("public/acQdzl/acQdzlAni1")
    G_rp("public/acQdzl/acQdzlImg1")
    G_rj("public/acQdzl/acQdzl_bg1.jpg")
    G_rj("public/acQdzl/acQdzl_bg3.jpg")
end

function acQdzlDialog:initTableView()
    self.panelLineBg:setVisible(false)

    local function callBack()
        self:initTitle()
    end
    acQdzlVoApi:get(callBack)
end

function acQdzlDialog:showLotteryAni(isLandIdx,data)
    local isGp = 0
    if data and data.qdzl and data.qdzl.big == 1 then
        self.isAuto = false
        isGp = 1
    end
    if self ~= nil and self.aniNode ~= nil then
        self.aniNode:stopAllActions()
		self.aniNode:removeFromParentAndCleanup(true)
		self.aniNode = nil
	end

	self.aniNode = CCNode:create()
	self.aniNode:setPosition(0,0)
	self.bgLayer:addChild(self.aniNode,9)

    local acArr=CCArray:create()
    local delayTime = 2

    local function touchSp()
        self.isAuto = false
        if self ~= nil and self.aniNode ~= nil then
            self.aniNode:stopAllActions()
            self.aniNode:removeFromParentAndCleanup(true)
            self.aniNode = nil
        end
        self:refresh()
        -- if data and data.qdzl and data.qdzl.pp then
        --     for k, v in pairs(data.qdzl.pp) do
        --         table.insert(self.boxAniTb,v)
        --     end
        --     self:checkBoxAni()
        -- end
        if self ~= nil and self.boxAniNode ~= nil then
            self.boxAniNode:stopAllActions()
            self.boxAniNode:removeFromParentAndCleanup(true)
            self.boxAniNode = nil
        end
        self.boxAniTb = {}
        self.boxAniFlag = false
        self:showBox()
    end
    local forbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchSp)
    forbidSp:setContentSize(CCSizeMake(G_SW,G_SH))
    forbidSp:setAnchorPoint(ccp(0, 0))
    forbidSp:setPosition(ccp(0,0))
    forbidSp:setOpacity(0)
    forbidSp:setTouchPriority(-8888)
    self.aniNode:addChild(forbidSp,3)

    local function endAni()
        if isGp == 0 then
            if self ~= nil and forbidSp ~= nil then
                forbidSp:removeFromParentAndCleanup(true)
                forbidSp = nil
            end
            if self ~= nil and self.aniNode ~= nil then
                self.aniNode:stopAllActions()
                self.aniNode:removeFromParentAndCleanup(true)
                self.aniNode = nil
            end
            self:refresh()
            self:checkIsAuto()
        else
            local function touchSp()
                self.isAuto = false
                if self ~= nil and self.aniNode ~= nil then
                    self.aniNode:stopAllActions()
                    self.aniNode:removeFromParentAndCleanup(true)
                    self.aniNode = nil
                end
                self:refresh()
            end
            local forbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchSp)
            forbidSp:setContentSize(CCSizeMake(G_SW,G_SH))
            forbidSp:setAnchorPoint(ccp(0, 0))
            forbidSp:setPosition(ccp(0,0))
            forbidSp:setOpacity(255)
            forbidSp:setTouchPriority(-9999)
            self.aniNode:addChild(forbidSp,3)
            local rwdBg = G_addSp(self.aniNode, ccp(G_SW/2, G_SH/2), "acQdzl_rBg.png", {anchorCcp=ccp(0.5,0.5),childNum=8})
            G_addLb(rwdBg, ccp(G_getW(rwdBg)/2,G_getH(rwdBg)-50), getlocal("acQdzl_lb8",{}), G_getLS(22,16), {fColor=ccc3(255,255,228),anchorCcp=ccp(0.5,0.5), childNum=1})
            G_addLb(rwdBg, ccp(G_getW(rwdBg)/2,G_getH(rwdBg)-85), getlocal("acQdzl_lb9",{}), G_getLS(18,16), {fColor=ccc3(227,191,108),anchorCcp=ccp(0.5,0.5), childNum=1})
            if data.reward then
                local rwdTb = data.reward
                local itemW = 80
                local itemS = 10
                -- 展开所有奖励物品到新表
                local allItemsTb = {}
                for k, v in pairs(rwdTb) do
                    local items = FormatItem(v)
                    for _, item in pairs(items) do
                        table.insert(allItemsTb, item)
                    end
                end
                
                local totalW,startY
                if #allItemsTb > 5 then
                    totalW = 5*(itemW+itemS)-itemS
                    startY = 175
                else
                    totalW = #allItemsTb*(itemW+itemS)-itemS
                    startY = 140
                end
                local startX = (G_getW(rwdBg) - totalW)/2 + itemW/2
                for k, item in pairs(allItemsTb) do
                    local tItem = G_addItem(rwdBg, self.layerNum, ccp(startX,startY), itemW, item, {anchorCcp=ccp(0.5,0.5),touchNum=7, isShowNum=true, numSize=20})
                    startX = startX + itemW + itemS
                    if k % 5 == 0 then
                        startX = (G_getW(rwdBg) - totalW)/2 + itemW/2
                        startY = startY - itemW - itemS
                    end
                    if k == 1 then
                        G_addRectFlicker(tItem,1.4,1.4)
                    end
                end
			end
        end
    end
    local function showAni()
        --isGP是0播放普通动画，是1播放大奖动画 self.boxPos
        if isGp == 0 then
            local function ani1() --导弹
                local lTb = {4,5,6,7,11,13,14,16}
                local mSp = G_addOneEff(self.aniNode, self.isLandPosTb[isLandIdx], 9, "acQdzl_Ani1_", {startIdx = 0,isOne = true,delay = 0.08, scale = 1, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(1,0.5),isblend=true})
                if table.contains(lTb, isLandIdx) == true then
                    mSp:setRotation(65)
                else
                    mSp:setRotation(115)
                end
            end
            local function ani2()
                G_addOneEff(self.aniNode, self.isLandPosTb[isLandIdx], 9, "acQdzl_Ani2_", {startIdx = 0,isOne = true,delay = 0.08, scale = 1, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5),isblend=true})
            end
            local function ani3()
                self:refresh()
                if data and data.qdzl and data.qdzl.pp then
                    for k, v in pairs(data.qdzl.pp) do
                        table.insert(self.boxAniTb,v)
                    end
                    self:checkBoxAni()
                end
            end
            local acArr1=CCArray:create()
            local callFunc11=CCCallFuncN:create(ani1)
            local callFunc12=CCCallFuncN:create(ani2)
            local callFunc13=CCCallFuncN:create(ani3)
            local delay1=CCDelayTime:create(0.5)
            local delay2=CCDelayTime:create(0.5)
    
            acArr1:addObject(callFunc11)
            acArr1:addObject(delay1)
            acArr1:addObject(callFunc12)
            acArr1:addObject(delay2)
            acArr1:addObject(callFunc13)
            local seq1=CCSequence:create(acArr1)
            self.aniNode:runAction(seq1)
        else
            local function ani1() --导弹1
                local lTb = {4,5,6,7,11,13,14,16}
                local mSp = G_addOneEff(self.aniNode, ccpAdd(self.isLandPosTb[isLandIdx],ccp(25,25)), 9, "acQdzl_Ani1_", {startIdx = 0,isOne = true,delay = 0.08, scale = 1, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(1,0.5),isblend=true})
                if table.contains(lTb, isLandIdx) == true then
                    mSp:setRotation(65)
                else
                    mSp:setRotation(115)
                end
            end
            local function ani2() --导弹2
                local lTb = {4,5,6,7,11,13,14,16}
                local mSp = G_addOneEff(self.aniNode, ccpAdd(self.isLandPosTb[isLandIdx],ccp(-25,-25)), 9, "acQdzl_Ani1_", {startIdx = 0,isOne = true,delay = 0.08, scale = 1, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(1,0.5),isblend=true})
                if table.contains(lTb, isLandIdx) == true then
                    mSp:setRotation(65)
                else
                    mSp:setRotation(115)
                end
            end
            local function ani3() --爆炸1
                G_addOneEff(self.aniNode, ccpAdd(self.isLandPosTb[isLandIdx],ccp(25,25)), 9, "acQdzl_Ani2_", {startIdx = 0,isOne = true,delay = 0.08, scale = 1, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5),isblend=true})
                local gSp = G_addSp(self.aniNode, ccp(G_SW/2,G_SH/2), "acQdzl_Ani5.png", {anchorCcp=ccp(0.5,0.5),childNum=4})
                gSp:setScaleX(G_SW/G_getW(gSp))
                gSp:setScaleY(G_SH/G_getH(gSp))
                local blendFunc = ccBlendFunc:new()
                blendFunc.src = GL_SRC_ALPHA
                blendFunc.dst = GL_ONE
                gSp:setBlendFunc(blendFunc)
                gSp:runAction(CCFadeTo:create(0.5, 0))
            end
            local function ani4() --爆炸2
                G_addOneEff(self.aniNode, ccpAdd(self.isLandPosTb[isLandIdx],ccp(-25,-25)), 9, "acQdzl_Ani2_", {startIdx = 0,isOne = true,delay = 0.08, scale = 1, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5),isblend=true})
            end
            local function ani5()
                if data and data.qdzl and data.qdzl.pp then
                    for k, v in pairs(data.qdzl.pp) do
                        table.insert(self.boxAniTb,v)
                    end
                    self:checkBoxAni()
                end
            end
            local acArr1=CCArray:create()
            local callFunc11=CCCallFuncN:create(ani1)
            local callFunc12=CCCallFuncN:create(ani2)
            local callFunc13=CCCallFuncN:create(ani3)
            local callFunc14=CCCallFuncN:create(ani4)
            local callFunc15=CCCallFuncN:create(ani5)
            local delay1=CCDelayTime:create(0.2)
            local delay2=CCDelayTime:create(0.3)
            local delay3=CCDelayTime:create(0.2)
            local delay4=CCDelayTime:create(0.3)
    
            acArr1:addObject(callFunc11)
            acArr1:addObject(delay1)
            acArr1:addObject(callFunc12)
            acArr1:addObject(delay2)
            acArr1:addObject(callFunc13)
            acArr1:addObject(delay3)
            acArr1:addObject(callFunc14)
            acArr1:addObject(delay4)
            acArr1:addObject(callFunc15)

            local seq1=CCSequence:create(acArr1)
            self.aniNode:runAction(seq1)
        end
    end
    local callFunc1=CCCallFuncN:create(showAni)
    local callFunc2=CCCallFuncN:create(endAni)
    local delay=CCDelayTime:create(delayTime)

    acArr:addObject(callFunc1)
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    self.aniNode:runAction(seq)
end

function acQdzlDialog:checkIsAuto()
    if self.isAuto == false then
        do return end
    end
    self.isAuto = false
    local vo = acQdzlVoApi:getAcVo()
    local cfg = acQdzlVoApi:getCfg()

    local lIdx = 0

    for i = 1, 16, 1 do
        if vo.isLandDataTb[i] and vo.isLandDataTb[i][1] ~= 0 then --已经抽过这个岛
        else
            lIdx = i
            break
        end
    end

    if lIdx == 0 then
        do return end
    end

    if vo.rType == 0 then
        do return end
    end

    local buyCost = cfg.cost
    if playerVoApi:getGems() < buyCost then
        self.isAuto = false
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem"),30)
        do return end
    end
    local function confirmFunc(isFree)
        local function callBack(data)
            self.isAuto = true
            self:showLotteryAni(lIdx,data)
        end
        acQdzlVoApi:lottery(lIdx,isFree,callBack)
    end

    if vo.fFlag == 0 then
        confirmFunc(true)
    else
        confirmFunc()
    end
end

function acQdzlDialog:initTitle()
    self.overDayEventListener = function ( ... )

        local vo = acQdzlVoApi:getAcVo()
        vo:overDayFunc()
   
    end
    eventDispatcher:addEventListener("overADay", self.overDayEventListener)

    local vo = acQdzlVoApi:getAcVo()
    local cfg = acQdzlVoApi:getCfg()

    local bg = G_addSp_noPlist(self.bgLayer, "public/acQdzl/acQdzl_bg1.jpg", ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1),childNum=0})
    local dbg = G_addSp_noPlist(self.bgLayer, "public/acQdzl/acQdzl_bg3.jpg", ccp(G_SW*0.5,G_is5x(0,-150)), {anchorCcp=ccp(0.5,0),childNum=1})

    local paramTb = {{},{},{},{},{}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-140), 6, "acQdzl_info", {touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})

    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    backSprite:setContentSize(CCSizeMake(G_SW,40))
    backSprite:setAnchorPoint(ccp(0.5, 0.5))
    backSprite:setPosition(ccp(G_SW / 2,G_SH - 100))
    self.bgLayer:addChild(backSprite,3)

    local timeLabel=GetTTFLabel(getlocal("activity_timeLabel") .. " :"..activityVoApi:getActivityTimeStr(vo.st,vo.et),G_getLS(20,16))
    -- timeLabel:setColor(ccc3(101,227,254))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_SH - 100))
    self.bgLayer:addChild(timeLabel,4)

    local function showRdFunc()
        local function callBack()
            
        end
        acQdzlVoApi:showRwdSD(self.layerNum+1,self,callBack)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(45,G_SH-165), nil, "acQdzl_rewardBtn.png", "acQdzl_rewardBtn.png", showRdFunc, {anchorCcp=ccp(0.5,0.5), touchNum=6})

    self.isLandPicTb = {}
    for i = 1, 16, 1 do
        local function touchIsland()
            local vo = acQdzlVoApi:getAcVo()
            local cfg = acQdzlVoApi:getCfg()

            if vo.rType == 0 then
                do return end
            end

            if vo.isLandDataTb[i] and vo.isLandDataTb[i][1] ~= 0 then --已经抽过这个岛
                do return end
            end

            local buyCost = cfg.cost
            local function confirmFunc(isFree)
                local function callBack(data)
                    self:showLotteryAni(i,data)
                end
                acQdzlVoApi:lottery(i,isFree,callBack)
            end

            if vo.fFlag == 0 then
                confirmFunc(true)
            else
                G_checkGem(buyCost,getlocal("acQdzl_lb6",{buyCost}),self.layerNum+1,confirmFunc)
            end
        end
        self.isLandPicTb[i] = G_addSp(self.bgLayer, self.isLandPosTb[i], "acQdzl_dIsLand_"..i..".png", {opacity=0,touchNum=4,callFun=touchIsland,layerNum=self.layerNum,anchorCcp=ccp(0.5,0.5),childNum=2})

        local nameBg = G_addSp(self.bgLayer, ccpAdd(self.isLandPosTb[i],self.nameBgPosTb[i]), "acQdzl_islandNBg.png", {anchorCcp=ccp(0.5,0.5),childNum=4})
        G_addLb(nameBg, getCenterPoint(nameBg), getlocal("acQdzl_islandName_"..i), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})
    end

    local function autoAttack()
        local buyCost = cfg.cost
        local function sureFunc()
            self.isAuto = true
            self:checkIsAuto()
        end
        G_checkGem(buyCost,getlocal("acQdzl_lb7",{buyCost}),self.layerNum+1,sureFunc)
    end
    local autoAttackSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),autoAttack)
    autoAttackSp:setContentSize(CCSizeMake(170,150))
    autoAttackSp:setAnchorPoint(ccp(0.5, 0.5))
    autoAttackSp:setPosition(ccp(320,245))
    autoAttackSp:setOpacity(0)
    autoAttackSp:setTouchPriority(-(self.layerNum-1)*20-4)
    dbg:addChild(autoAttackSp,3)
    G_addLb(dbg, ccp(G_getW(dbg)/2,175), getlocal("acQdzl_lb3",{}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})

    self:refresh()
    self:showBox()
end

function acQdzlDialog:refresh()
	if self ~= nil and self.rNode ~= nil then
		self.rNode:removeFromParentAndCleanup(true)
		self.rNode = nil
	end

	self.rNode = CCNode:create()
	self.rNode:setPosition(0,0)
	self.bgLayer:addChild(self.rNode,7)

    local vo = acQdzlVoApi:getAcVo()
    local cfg = acQdzlVoApi:getCfg()

    local titleBg = G_addSp(self.rNode, ccp(G_SW/2, G_SH-150), "acQdzl_titleBg1.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
    G_addLb(titleBg, getCenterPoint(titleBg), getlocal("acQdzl_lb1",{vo.islandIdx}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})

    for i = 1, 16, 1 do
        if vo.isLandDataTb[i] and vo.isLandDataTb[i][1] and vo.isLandDataTb[i][1] ~= 0 then
            self.isLandPicTb[i]:setOpacity(255)
            local itemBg = G_addSp(self.rNode, ccpAdd(self.isLandPosTb[i],self.nameBgPosTb[i]), "acQdzl_itemBg.png", {anchorCcp=ccp(0.5,-0.1),childNum=5})
            if vo.isLandDataTb[i] and vo.isLandDataTb[i][1] ~= vo.rType then
                G_addSp(itemBg, ccp(G_getW(itemBg)/2,26), "acQdzl_QM.png", {scale=0.6,anchorCcp=ccp(0.5,0),childNum=1})
            else
                G_addItem(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,26), 56, FormatItem(vo.isLandDataTb[i][2])[1], {anchorCcp=ccp(0.5,0),touchNum=7, isShowNum=true, numSize=20})
            end
        else
            self.isLandPicTb[i]:setOpacity(0)
        end
        
    end

    if vo.fFlag == 0 then
        G_addLb(self.rNode, ccp(G_SW/2,self.boxPos.y-30), getlocal("acQdzl_lb2",{}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=ccc3(227,191,108)})
    end

    if vo.rType == 0 then
        local function callBack()
            
        end
        acQdzlVoApi:showSelRTypeSD(self.layerNum+5,self,callBack)
    end

    if vo.proNum >= 1 then
        self.isAuto = false
        local function showAni()
            if acQdzlVoApi:getReceiveDialogFlag() ~= true then
                self:showCloudAni()
            end
        end

        local function showDialog()
            local function callBack()
                self:refresh()
            end
            local function func()
                self:showBox()
                local function callBack1()
                    self:refresh()
                end
                acQdzlVoApi:showSelRTypeSD(self.layerNum+1,self,callBack1)
            end
            acQdzlVoApi:showReceiveDialog(self.layerNum+2,callBack,func,self)
        end
        
        local acArr=CCArray:create()
        local delayTime = 0.3
        local callFunc1=CCCallFuncN:create(showAni)
        local callFunc2=CCCallFuncN:create(showDialog)
        local delay=CCDelayTime:create(delayTime)

        acArr:addObject(callFunc1)
        acArr:addObject(delay)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    end

end

function acQdzlDialog:showBox()
    if self ~= nil and self.boxNode ~= nil then
		self.boxNode:removeFromParentAndCleanup(true)
		self.boxNode = nil
	end

	self.boxNode = CCNode:create()
	self.boxNode:setPosition(0,0)
	self.bgLayer:addChild(self.boxNode,7)

    local vo = acQdzlVoApi:getAcVo()
    local cfg = acQdzlVoApi:getCfg()

    local boxSp = G_addSp(self.boxNode, self.boxPos, "acQdzl_box1.png", {anchorCcp=ccp(0.5,0.5),childNum=1,scale=0.65})
    self.boxAni = G_addOneEff(self.boxNode, ccpAdd(self.boxPos, ccp(-20,-8.5)), 9, "acQdzl_Ani3_", {startIdx = 0,isOne = false,delay = 0.1, scale = 0.65, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5),isblend=true})
    self.boxAni:setVisible(false)

    local curNum, maxNum = math.min(vo.proNum,1),1
    self.proBg = G_addPro(self.boxNode, ccpAdd(self.boxPos, ccp(-95,-60)), "acQdzl_pro.png", "acQdzl_proBg.png", curNum, maxNum,{proStr = " ",proStrSize = 15})
    self.proBg:setScale(1.2)
    self.proLb1 = G_addLb(self.boxNode, ccpAdd(self.boxPos, ccp(-15,-60)), (curNum*100).."%", 18, {fColor=ccc3(255,255,255),anchorCcp=ccp(0.5,0.5), childNum=5})
    self.proLb2 = G_addLb(self.boxNode, ccpAdd(self.boxPos, ccp(-14,-61)), (curNum*100).."%", 19, {fColor=ccc3(0,0,0),anchorCcp=ccp(0.5,0.5), childNum=4})
    self.curNum = curNum
end

function acQdzlDialog:checkBoxAni()
    if self.boxAniFlag == true then
        return
    end
    if self ~= nil and self.boxAniNode ~= nil then
        self.boxAniNode:stopAllActions()
		self.boxAniNode:removeFromParentAndCleanup(true)
		self.boxAniNode = nil
	end

	self.boxAniNode = CCNode:create()
	self.boxAniNode:setPosition(0,0)
	self.bgLayer:addChild(self.boxAniNode,7)

    local vo = acQdzlVoApi:getAcVo()
    local cfg = acQdzlVoApi:getCfg()
    if self.boxAniTb and self.boxAniTb[1] then
        self.boxAniFlag = true
        self.boxAni:setVisible(true)
        local showNum = self.boxAniTb[1] * cfg.baseRate
        local curRate = self.boxAniTb[1]
        table.remove(self.boxAniTb,1)
        local lastNum = self.curNum
        self.numTb = {}
        local numpsr,numWidth,numTb = self:setNumPicture("+"..(showNum*100).."%",0.8)
        numpsr:setAnchorPoint(ccp(0.5,0))
        numpsr:setContentSize(CCSizeMake(numWidth, 35))
        self.boxAniNode:addChild(numpsr)
        numpsr:setPosition(ccpAdd(self.boxPos,ccp(40,-60)))
        numpsr:setScale(0)
        self.numTb = numTb

        local totalTime = 0.6
        if #self.boxAniTb > 2 then
            totalTime = 0.4
        end

        local proAniPic = G_addSp(self.boxAniNode, ccpAdd(self.boxPos, ccp(-110,-60)), "acQdzl_Ani9.png", {anchorCcp=ccp(0,0.5),childNum=9,scale=1})
        proAniPic:setOpacity(0)
        G_setBlendFunc(proAniPic, GL_SRC_ALPHA, GL_ONE)
        local acArrp=CCArray:create()
        acArrp:addObject(CCFadeTo:create(totalTime/2, 255))
        acArrp:addObject(CCFadeTo:create(totalTime/2, 0))
        local seqp=CCSequence:create(acArrp)
        proAniPic:runAction(seqp)

        local acArr=CCArray:create()
        local acSpawn1 = CCSpawn:createWithTwoActions(CCScaleTo:create(totalTime/2, 0.25),CCMoveBy:create(totalTime/2,CCPointMake(0,0)))
        local function doFade()
            for k, v in pairs(self.numTb) do
                v:runAction(CCFadeTo:create(totalTime/2, 0))
            end
        end
        local function endAni()
            if self ~= nil and self.boxAniNode ~= nil then
                self.boxAniNode:stopAllActions()
                self.boxAniNode:removeFromParentAndCleanup(true)
                self.boxAniNode = nil
            end
            self:showBox()
            self.boxAniFlag = false
            self.boxAni:setVisible(false)
            self:checkBoxAni()
        end
        local callFunc1=CCCallFunc:create(doFade)
        local delay1= CCDelayTime:create(totalTime/2)
        local callFunc2=CCCallFunc:create(endAni)
        acArr:addObject(acSpawn1)
        acArr:addObject(callFunc1)
        acArr:addObject(delay1)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        numpsr:runAction(seq)

        if curRate > 1 then
            local showNum = curRate
            self.numTb1 = {}
            local numpsr,numWidth,numTb = self:setNumPicture("x"..(showNum),0.8,"acQdzl_AniNum_")
            numpsr:setAnchorPoint(ccp(0.5,0))
            numpsr:setContentSize(CCSizeMake(numWidth, 35))
            self.boxAniNode:addChild(numpsr)
            numpsr:setPosition(ccpAdd(self.boxPos,ccp(-15,45)))
            numpsr:setScale(0)
            self.numTb1 = numTb

            local totalTime = 0.6
            if #self.boxAniTb > 2 then
                totalTime = 0.4
            end
            local acArr=CCArray:create()
            local acSpawn1 = CCSpawn:createWithTwoActions(CCScaleTo:create(totalTime/2, 1),CCMoveBy:create(totalTime/2,CCPointMake(0,-10)))
            local function doFade()
                for k, v in pairs(self.numTb1) do
                    v:runAction(CCFadeTo:create(totalTime/2, 0))
                end
            end
            local function endAni()
                
            end
            local callFunc1=CCCallFunc:create(doFade)
            -- local delay1= CCDelayTime:create(totalTime/2)
            -- local callFunc2=CCCallFunc:create(endAni)
            acArr:addObject(acSpawn1)
            acArr:addObject(callFunc1)
            -- acArr:addObject(delay1)
            -- acArr:addObject(callFunc2)
            local seq=CCSequence:create(acArr)
            numpsr:runAction(seq)
        end
    end
end

function acQdzlDialog:setNumPicture(num,size,pName)
	local scale = size
	local pictureName = "acQdzl_AniNum1_"
    if pName then
        pictureName = pName
    end
    local numNode = CCNode:create()
    local len = string.len(tostring(num))
    local total = tonumber(num)
    local px = 0
    local numTb = {}
    for i = 1, len do
        local lastNum = string.sub(num,i,i)
        if lastNum == "." then
            lastNum = "dot"
        elseif lastNum == "%" then
            lastNum = "per"
        elseif lastNum == "+" then
            lastNum = "plus"
        end
        local numspr  = CCSprite:createWithSpriteFrameName(pictureName..lastNum..".png")
        numspr:setAnchorPoint(ccp(0, 0.5))
        numNode:addChild(numspr)
        numTb[i] = numspr
        if lastNum == "1" then
        	px = px - 2
        end
        if lastNum == "per" then
        	px = px + 4
        end
        numspr:setPositionX(px)
        if lastNum == "1" then
        	px = px + 2
        end        
        px = px + G_getW(numspr) * 0.67
    end
    numNode:setScale(scale)
    return numNode,px,numTb
end

function acQdzlDialog:showCloudAni()
    if self ~= nil and self.cloudNode1 ~= nil then
		self.cloudNode1:removeFromParentAndCleanup(true)
		self.cloudNode1 = nil
	end

	self.cloudNode1 = CCNode:create()
	self.cloudNode1:setPosition(G_SW/2,G_SH/2)
	sceneGame:addChild(self.cloudNode1,99)

    if self ~= nil and self.cloudNode2 ~= nil then
		self.cloudNode2:removeFromParentAndCleanup(true)
		self.cloudNode2 = nil
	end

	self.cloudNode2 = CCNode:create()
	self.cloudNode2:setPosition(G_SW/2,G_SH/2)
	sceneGame:addChild(self.cloudNode2,99)

    local tempN = 900
    local cloudPosTb = {
        [1] = {ccp(105,60),ccp(545,-380+tempN)},
        [2] = {ccp(135,345),ccp(575,-95+tempN)},
        [3] = {ccp(320,568),ccp(760,128+tempN)},
        [4] = {ccp(595,560),ccp(1035,120+tempN)},
        [5] = {ccp(490,940),ccp(930,500+tempN)},
        [6] = {ccp(645,1000),ccp(1085,560+tempN)},
        [7] = {ccp(460,215),ccp(900,-225+tempN)},
        [8] = {ccp(295,80),ccp(735,-360+tempN)},
    }

    local cloudTimeTb = {
        [1] = {0.3,1.3}, --透明度变为1的时间，总动画时间
        [2] = {0.3,1},
        [3] = {0.3,1.3},
        [4] = {0.3,1},
        [5] = {0.3,1.3},
        [6] = {0.3,1},
        [7] = {0.3,1.3},
        [8] = {0.3,1},
    }

    for i = 1, 8, 1 do
        local cloudSp = G_addSp(self.cloudNode1, cloudPosTb[i][1], "acQdzl_Ani6.png", {anchorCcp=ccp(0.5,0.5),childNum=8})
        cloudSp:setOpacity(0)
        local moveto1 = CCMoveTo:create(cloudTimeTb[i][2],cloudPosTb[i][2])
        local fade1 = CCFadeTo:create(cloudTimeTb[i][1], 255)
        local fade2 = CCFadeTo:create(cloudTimeTb[i][2]-cloudTimeTb[i][1], 0)
        local acArr1 = CCArray:create()
        acArr1:addObject(fade1)
        acArr1:addObject(fade2)
        local acSeq1 = CCSequence:create(acArr1)
        local acSpawn1 = CCSpawn:createWithTwoActions(moveto1,acSeq1)
        cloudSp:runAction(acSpawn1)
        cloudSp:setRotation(-45)
    end

    self.cloudNode2:setRotation(180)

    for i = 1, 8, 1 do
        local cloudSp = G_addSp(self.cloudNode2, cloudPosTb[i][1], "acQdzl_Ani6.png", {anchorCcp=ccp(0.5,0.5),childNum=8})
        cloudSp:setOpacity(0)
        local moveto1 = CCMoveTo:create(cloudTimeTb[i][2],cloudPosTb[i][2])
        local fade1 = CCFadeTo:create(cloudTimeTb[i][1], 255)
        local fade2 = CCFadeTo:create(cloudTimeTb[i][2]-cloudTimeTb[i][1], 0)
        local acArr1 = CCArray:create()
        acArr1:addObject(fade1)
        acArr1:addObject(fade2)
        local acSeq1 = CCSequence:create(acArr1)
        local acSpawn1 = CCSpawn:createWithTwoActions(moveto1,acSeq1)
        cloudSp:runAction(acSpawn1)
        cloudSp:setRotation(-45)
    end
end

function acQdzlDialog:tick()
    
end