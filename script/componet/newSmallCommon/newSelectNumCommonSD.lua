-- 通用选择数量小面板 
-- 上部分会显示道具的图标,点击图标可显示详情,下方可显示预计获得,底下可显示操作按钮,按钮上方可显示图标和数量
newSelectNumCommonSD=newSmallDialog:new()

function newSelectNumCommonSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- G_ap("boatImage/newUI2/newUI_tankFactory")
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function newSelectNumCommonSD:initContent()

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local itemNameLb = nil
    if self.dataTb.item then
        local showFangDaJing, touchPriority = G_checkItemIsShowFdj(self.dataTb.item)
        -- 上部居中显示道具图标 图标下方显示道具名称
        local isNoBg = false
        if self.dataTb.itemIsNoBg == true then
            isNoBg = true
        end
        local isShowNum = true
        if self.dataTb.itemIsShowNum == false then
            isShowNum = false
        end
        local itemIconSp,itemIconScale = G_addItem(self.contentBg, self.layerNum, ccp(bgWidth/2,bgHeight-30), 80, self.dataTb.item, {anchorCcp=ccp(0.5,1),touchNum=touchPriority, isNoBg=isNoBg, isShowNum=isShowNum,showFdj=showFangDaJing})
        itemNameLb = G_addLb(self.contentBg, ccp(itemIconSp:getPositionX(),itemIconSp:getPositionY()-itemIconSp:getContentSize().height*itemIconScale-10), self.dataTb.item.name, G_getLS(20,16), {anchorCcp=ccp(0.5,1),fColor=G_ColorYellowPro})
    end

    local costItemLb = nil -- 消耗道具1的数量
    local costItemLb2 = nil -- 消耗道具2的数量
    local getItemLbTb = {}
    local selectNum = 0
    local deductNumLb = nil -- 抵扣道具的数量
    local sliderPosY = itemNameLb == nil and bgHeight-40 or itemNameLb:getPositionY()-itemNameLb:getContentSize().height-10
    if self.dataTb.sliderPosY then
        sliderPosY = self.dataTb.sliderPosY
    end

    if self.dataTb.bmHelpPropParams then
        sliderPosY = self:addBestMixerHelpContent(sliderPosY)
    end

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if costItemLb and self.dataTb.costItem then
                costItemLb:setString(FormatNumber(math.floor(self.slider:getValue())*self.dataTb.costItem.num))
                -- 抵扣道具的处理
                if self.dataTb.deductCoinNum and self.dataTb.deductCoinNum > 0 then
                    local costNum = math.floor(self.slider:getValue())*self.dataTb.costItem.num
                    local coinNum = self.dataTb.deductCoinNum
                    deductNumLb:setPositionX(costItemLb:getPositionX()+G_getW(costItemLb)+10)
                    deductNumLb:setString("( - "..math.min(costNum, coinNum).." )")
                end
            end
            if costItemLb2 and self.dataTb.costItem2 then
                costItemLb2:setString(FormatNumber(math.floor(self.slider:getValue())*self.dataTb.costItem2.num))
            end
            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..self.dataTb.selectMax)
            end
            if getItemLbTb then
                for k, v in pairs(getItemLbTb) do
                    v:setString(selectNum*v.num)
                end
            end
            if self.dataTb.acHdsgAdd and next(self.dataTb.acHdsgAdd) ~= nil then
                self:addHdsgSpecialContent()
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(self.dataTb.selectMin)
    self.slider=slider

    slider:setMaximumValue(self.dataTb.selectMax)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(bgWidth/2, sliderPosY-90)
    slider:setTag(99)
    self.contentBg:addChild(slider,2)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= self.dataTb.selectMax then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= self.dataTb.selectMin then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(1,0.5))
    addSp:setPosition(bgWidth-35,slider:getPositionY())
    self.contentBg:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0,0.5))
    minusSp:setPosition(35,addSp:getPositionY())
    self.contentBg:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local initSelectNum = tonumber(self.dataTb.defaultNum or self.dataTb.selectMin) or self.dataTb.selectMin
    if initSelectNum < self.dataTb.selectMin then
        initSelectNum = self.dataTb.selectMin
    elseif initSelectNum > self.dataTb.selectMax then
        initSelectNum = self.dataTb.selectMax
    end
    slider:setValue(initSelectNum)
    selectNum = math.floor(self.slider:getValue())

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= self.dataTb.selectMin and valueNum <= self.dataTb.selectMax then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        local numLen = string.len(self.dataTb.selectMax)
        smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_bkg14.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(bgWidth/2,slider:getPositionY()+50)
    self.contentBg:addChild(numBg,3)

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..self.dataTb.selectMax,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    -- 底下的描述文本
    local botBtnY = 15
    if self.dataTb.botStr then
        local botDescLb = G_addWrapLb(self.contentBg, ccp(self.dialogWidth/2, 5), self.dataTb.botStr, G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0), childNum=1, lbType="center", fColor=ccc3(227, 139, 105)})
        botBtnY = botDescLb:getPositionY() + G_getH(botDescLb) + 5
    end

    local btnItem
    if self.dataTb.btn then
        local function confirm()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if selectNum <= 0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),28)
                do return end
            end
            if self.dataTb.selectCallBack then
                self.dataTb.selectCallBack(selectNum)
            end
            self:close()
            -- G_rp("boatImage/newUI2/newUI_tankFactory")
        end
        btnItem = GetButtonItem6(self.dataTb.btn.pic,confirm,self.dataTb.btn.str,G_getLS(20,16))
        btnItem:setAnchorPoint(ccp(0.5,0))
        btnItem:setPosition(bgWidth/2,botBtnY)
        local btnMenu = CCMenu:createWithItem(btnItem)
        btnMenu:setPosition(0,0)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
        self.contentBg:addChild(btnMenu)
    end

    if self.dataTb.costItem and btnItem then
        local costItem
        if self.dataTb.costItem.pic then
            costItem = G_addSp(self.contentBg, ccp(btnItem:getPositionX()-7,btnItem:getPositionY()+btnItem:getContentSize().height+20), self.dataTb.costItem.pic, {anchorCcp=ccp(1,0.5),scale=self.dataTb.costItem.scale})
        elseif self.dataTb.costItem.name then
            costItem = G_addLb(self.contentBg, ccp(btnItem:getPositionX()-7,btnItem:getPositionY()+btnItem:getContentSize().height+20), self.dataTb.costItem.name, 20, {anchorCcp=ccp(1,0.5)})
        end
        costItemLb = G_addLb(self.contentBg, ccp(costItem:getPositionX(),costItem:getPositionY()), FormatNumber(self.dataTb.costItem.num), 20, {anchorCcp=ccp(0,0.5)})

        -- 抵扣道具的处理
        if self.dataTb.deductCoinNum and self.dataTb.deductCoinNum > 0 then
            local costNum = self.dataTb.costItem.num
            local coinNum = self.dataTb.deductCoinNum
            deductNumLb = G_addLb(self.contentBg, ccp(costItemLb:getPositionX()+G_getW(costItemLb)+10, costItemLb:getPositionY()), "( -"..math.min(costNum, coinNum).." )", 20, {anchorCcp=ccp(0,0.5), fColor=G_ColorGreenNew})
        else
            costItemLb:setString(FormatNumber(self.dataTb.costItem.num))
        end

        if self.dataTb.costItem2 then
            costItem:setPositionX(btnItem:getPositionX()-55-7)
            costItemLb:setPositionX(costItem:getPositionX())

            local costItem2 = G_addSp(self.contentBg, ccp(btnItem:getPositionX()+55+7,G_getPy(costItem)), self.dataTb.costItem2.pic, {anchorCcp=ccp(1,0.5),scale=self.dataTb.costItem2.scale})
            costItemLb2 = G_addLb(self.contentBg, ccp(G_getPx(costItem2),G_getPy(costItem2)), self.dataTb.costItem2.num, 20, {anchorCcp=ccp(0,0.5)})
        end

        -- 初始化默认数量时，同步刷新价格显示，避免默认值不为最小值时显示单价
        local initSelectNum = math.floor(self.slider and self.slider:getValue() or self.dataTb.selectMin or 0)
        if costItemLb and self.dataTb.costItem then
            local initCostNum = initSelectNum * (tonumber(self.dataTb.costItem.num) or 0)
            costItemLb:setString(FormatNumber(initCostNum))
            if deductNumLb and self.dataTb.deductCoinNum and self.dataTb.deductCoinNum > 0 then
                deductNumLb:setPositionX(costItemLb:getPositionX()+G_getW(costItemLb)+10)
                deductNumLb:setString("( - "..math.min(initCostNum, self.dataTb.deductCoinNum).." )")
            end
        end
        if costItemLb2 and self.dataTb.costItem2 then
            local initCostNum2 = initSelectNum * (tonumber(self.dataTb.costItem2.num) or 0)
            costItemLb2:setString(FormatNumber(initCostNum2))
        end
    end

    if self.dataTb.reward then
        local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(9,9,2,2),function()end)
        rewardBg:setContentSize(CCSizeMake(self.dialogWidth-20,120))
        rewardBg:setAnchorPoint(ccp(0.5,1))
        rewardBg:setPosition(bgWidth/2,slider:getPositionY()-35)
        self.contentBg:addChild(rewardBg,1)

        local titleBgSp = CCSprite:createWithSpriteFrameName("newUI_titleBkg3.png")
        titleBgSp:setAnchorPoint(ccp(0.5,1))
        titleBgSp:setPosition(rewardBg:getContentSize().width/2,rewardBg:getContentSize().height)
        rewardBg:addChild(titleBgSp)

        local rewardTitleLb = GetTTFLabelWrap(self.dataTb.reward.title,G_getLS(20,16),CCSizeMake(titleBgSp:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        rewardTitleLb:setPosition(getCenterPoint(titleBgSp))
        titleBgSp:addChild(rewardTitleLb)

        local itemTb = self.dataTb.reward.itemList 
        local itemNum = SizeOfTable(itemTb)
        local posXTb = G_getIconSequencePosx(2,(rewardBg:getContentSize().width-40)/itemNum,rewardBg:getContentSize().width/2,itemNum)
        local posY = (rewardBg:getContentSize().height-titleBgSp:getContentSize().height)/2
        for k, v in pairs(itemTb) do
            if self.dataTb.reward.format == true then-- FormatItem之后的table
                local iconSp,iconScale = G_getItemIcon(v,self.dataTb.reward.iconHeight,true,self.layerNum,nil,nil,nil,nil,nil,true,self.dataTb.reward.iconHeight)
                iconSp:setPosition(posXTb[k],posY)
                iconSp:setTouchPriority(-(self.layerNum-1)*20-6)
                rewardBg:addChild(iconSp)
            else
                -- 只需要显示图片和数量的item
                local iconSp = CCSprite:createWithSpriteFrameName(v.pic)
                iconSp:setPosition(posXTb[k]+(itemNum<2 and -20 or 0),posY)
                iconSp:setScale(self.dataTb.reward.iconHeight/iconSp:getContentSize().height)
                rewardBg:addChild(iconSp)

                local numLb = GetTTFLabel(v.num,20)
                numLb:setAnchorPoint(ccp(0,0.5))
                numLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSp:getScale()/2,iconSp:getPositionY())
                rewardBg:addChild(numLb)
                numLb.num = v.num
                table.insert(getItemLbTb,numLb)
            end
        end
    end

    if self.dataTb.acHdsgAdd and next(self.dataTb.acHdsgAdd) ~= nil then
        self:addHdsgSpecialContent()
    end
end

-- 增加新版军团融合器独立内容: 求助信息展示
function newSelectNumCommonSD:addBestMixerHelpContent(posY)
    
    local tmp,helpList = bestMixerNewVoApi:checkShowBestMixerHelp(self.dataTb.bmHelpPropParams) 

    if helpList then

        local bgWidth = self.contentBg:getContentSize().width
        local bgHeight = self.contentBg:getContentSize().height

        local tvHeight,cellHeight = bestMixerNewVoApi:getHelpInfoHeight(helpList)

        local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(9,9,2,2),function()end)
        rewardBg:setContentSize(CCSizeMake(self.dialogWidth-20,tvHeight-10))
        rewardBg:setAnchorPoint(ccp(0.5,1))
        rewardBg:setPosition(bgWidth/2,posY)
        rewardBg:setOpacity(0)
        self.contentBg:addChild(rewardBg,1)

        posY = posY - tvHeight
        
        local cellStartPosY = rewardBg:getContentSize().height
        for k, v in pairs(helpList) do
            
            local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
            cellBg:setContentSize(CCSizeMake(rewardBg:getContentSize().width,cellHeight))
            cellBg:setAnchorPoint(ccp(0.5,1))
            cellBg:setPosition(rewardBg:getContentSize().width/2,cellStartPosY)
            rewardBg:addChild(cellBg)

            local params = {}
            params.posX = 20
            params.posY = cellHeight-5
            params.headWidth = cellHeight-10
            params.parent = cellBg
            params.pic = v[4]
            params.border = ""
            params.add = ""
            G_addPhotoCommon(params)

            local nameLb = GetTTFLabel(v[2],20)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(params.posX+params.headWidth+20,params.posY-params.headWidth/2)
            cellBg:addChild(nameLb)

            local helpLb = GetTTFLabelWrap(getlocal("newBestMixer_help"),G_getLS(20,16),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            helpLb:setAnchorPoint(ccp(1,0.5))
            helpLb:setPosition(cellBg:getContentSize().width-20,cellHeight/2)
            cellBg:addChild(helpLb)

            cellStartPosY = cellStartPosY - cellHeight - 3
        end
    end

    return posY
end

-- 活动海钓时光 增幅神券 特殊信息展示
function newSelectNumCommonSD:addHdsgSpecialContent()

    if self.dataTb.acHdsgAdd == nil then
        do return end
    end

    local coinNum, scoreNum = self.dataTb.acHdsgAdd.coinNum, self.dataTb.acHdsgAdd.scoreNum
    local coinDiff, scoreDiff = math.ceil(coinNum * acHdsgVoApi:getCfg("mpValue")), math.ceil(scoreNum * acHdsgVoApi:getCfg("mpValue"))
    local addCoinNum, addScoreNum = math.ceil(coinNum * acHdsgVoApi:getCfg("mpValue") * math.floor(self.slider:getValue())), math.ceil(scoreNum * acHdsgVoApi:getCfg("mpValue") * math.floor(self.slider:getValue()))
    
    if G_isNull(self.hdsgNode) == true then
        
        self.hdsgNode = CCNode:create()
        self.hdsgNode:setPosition(0,0)
        self.contentBg:addChild(self.hdsgNode)

        local bgSp = G_addScale9Sp(self.hdsgNode, ccp(self.conW/2, 445), "newUI_bkg6.png", CCRect(11, 11, 2, 2), CCSizeMake(self.conW, 110), {anchorCcp=ccp(0.5, 1), childNum=1})
        
        local descStr = "ac_hdsg_resultAddSelectDesc"
        local acVo = acHdsgVoApi:getAcVo()
        if acVo and acVo.version > 1 then
            descStr = "ac_hdsg_resultAddSelectDesc_v"..acVo.version
        end
        G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)/2), getlocal(descStr,{coinNum, scoreNum, coinDiff, scoreDiff}), G_getLS(20,16), G_getW(bgSp)-30, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

        local resBgSp1 = G_addSp(self.hdsgNode, ccp(self.conW/2-120, 155), "acHdsg_game_resultResBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        local propItem1 = acHdsgVoApi:getPropItemByCfgKey("dcp")

        G_addItem(resBgSp1, self.layerNum, ccp(25, G_getH(resBgSp1)/2), 40, propItem1, {anchorCcp=ccp(0.5,0.5),touchNum=5,childNum=1,isShowNum=false,isNoBg=true})

        local numLb1 = G_addLb(resBgSp1, ccp(55, G_getH(resBgSp1)/2), coinNum, 22, {anchorCcp=ccp(0,0.5),childNum=1})

        G_addLb(self.hdsgNode, ccp(G_getPx(resBgSp1)-G_getW(resBgSp1)/2+G_getPx(numLb1)+G_getW(numLb1), G_getPy(resBgSp1)), "+"..addCoinNum, 22, {anchorCcp=ccp(0,0.5),childNum=1,fColor=G_ColorEquipGreen,tag=11})

        local resBgSp2 = G_addSp(self.hdsgNode, ccp(self.conW/2+130, G_getPy(resBgSp1)), "acHdsg_game_resultResBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        local propItem2 = acHdsgVoApi:getPropItemByCfgKey("sProp")

        G_addItem(resBgSp2, self.layerNum, ccp(25, G_getH(resBgSp2)/2), 40, propItem2, {anchorCcp=ccp(0.5,0.5),touchNum=5,childNum=1,isShowNum=false,isNoBg=true})

        local numLb2 = G_addLb(resBgSp2, ccp(55, G_getH(resBgSp2)/2), scoreNum, 22, {anchorCcp=ccp(0,0.5),childNum=1})

        G_addLb(self.hdsgNode, ccp(G_getPx(resBgSp2)-G_getW(resBgSp2)/2+G_getPx(numLb2)+G_getW(numLb2), G_getPy(resBgSp2)), "+"..addScoreNum, 22, {anchorCcp=ccp(0,0.5),childNum=1,fColor=G_ColorEquipGreen,tag=22})
    end

    local addCoinNumLb = tolua.cast(self.hdsgNode:getChildByTag(11), "CCLabelTTF")
    if addCoinNumLb then
        addCoinNumLb:setString("+"..addCoinNum)
    end

    local addScoreNumLb = tolua.cast(self.hdsgNode:getChildByTag(22), "CCLabelTTF")
    if addScoreNumLb then
        addScoreNumLb:setString("+"..addScoreNum)
    end
end


