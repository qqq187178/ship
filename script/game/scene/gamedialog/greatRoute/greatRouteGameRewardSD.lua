-- 伟大航线 小游戏结束奖励面板
greatRouteGameRewardSD=smallDialog:new()
function greatRouteGameRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function greatRouteGameRewardSD:init(layerNum,parent,params)

    self.layerNum = layerNum
    self.parent = parent
    self.dialogWidth = 530
    self.dialogHeight = 200

    local oneRowNum = 4
    local oneRowHeight = 150
    local addHeight = 100
    local rewardNum = 0
    if params.reward then
        rewardNum = #params.reward
    end
    if rewardNum>0 then
        if params.type==1 then
            addHeight = 20 + 50*rewardNum
        elseif params.type==2 then
            addHeight = 30 + oneRowHeight*math.ceil(rewardNum/oneRowNum)
        end
    end
    self.dialogHeight = self.dialogHeight + addHeight

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    -- local function close()
    --     PlayEffect(audioCfg.mouseClick)
    --     return self:close()
    -- end
    -- local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    -- closeBtnItem:setPosition(0,0)
    -- closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    -- self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    -- self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    -- dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("award"),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local gameDescLb=GetTTFLabelWrap(params.desc or "",G_t4,CCSizeMake(self.dialogWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    gameDescLb:setAnchorPoint(ccp(0.5,1))
    gameDescLb:setPosition(self.dialogWidth/2,self.dialogHeight-70)
    dialogBg:addChild(gameDescLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setContentSize(CCSize(self.dialogWidth-4,gameDescLb:getPositionY()-gameDescLb:getContentSize().height-20-90))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(ccp(self.dialogWidth/2,90))
    dialogBg:addChild(blackBg)

    local bgWidth = blackBg:getContentSize().width
    local bgHeight = blackBg:getContentSize().height

    if rewardNum>0 then
        if params.type==1 then -- 用文字显示奖励
            local posX = 25
            local posY = bgHeight - 15
            for k,v in pairs(params.reward) do

                local nameLb=GetTTFLabelWrap(v.name,G_t4,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0,1))
                nameLb:setPosition(posX,posY)
                blackBg:addChild(nameLb)

                local valueLb=GetTTFLabelWrap("+"..v.value,G_t5,CCSizeMake(bgWidth-40-130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                valueLb:setAnchorPoint(ccp(0,0.5))
                valueLb:setPosition(nameLb:getPositionX()+nameLb:getContentSize().width+5,nameLb:getPositionY()-nameLb:getContentSize().height/2)
                blackBg:addChild(valueLb)

                posY = nameLb:getPositionY()-nameLb:getContentSize().height - 20
            end
        elseif params.type==2 then -- 用道具图标显示奖励
            local posX = 25
            local posY = bgHeight - 20
            local iconHeight = 80
            local posXTb = G_getIconSequencePosx(1,(blackBg:getContentSize().width)/oneRowNum,posX,oneRowNum)
            for k,v in pairs(params.reward) do

                local iconSp = G_getItemIcon(v,iconHeight,true,self.layerNum+1,nil,nil,nil,nil,nil,true)
                iconSp:setAnchorPoint(ccp(0,1))
                iconSp:setPosition(posXTb[(k-1)%oneRowNum+1],posY)
                iconSp:setTouchPriority(-(layerNum-1)*20-5)
                blackBg:addChild(iconSp)

                if G_getCurChoseLanguage()=="cn" or G_getCurChoseLanguage()=="tw" then
                    local nameLb=GetTTFLabelWrap(v.name,G_getLS(20,18),CCSizeMake(iconHeight,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    nameLb:setAnchorPoint(ccp(0.5,1))
                    nameLb:setPosition(iconSp:getPositionX()+iconHeight/2,posY-iconHeight-5)
                    blackBg:addChild(nameLb)
                end

                if k%oneRowNum==0 then
                    posY = posY - oneRowHeight
                end
            end
        end
    else
        -- 很遗憾，没有收获
        local gameNoRewardLb=GetTTFLabelWrap(getlocal("greatRoute_game_noReward"),G_t5,CCSizeMake(bgWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        gameNoRewardLb:setAnchorPoint(ccp(0.5,0.5))
        gameNoRewardLb:setPosition(bgWidth/2,bgHeight/2)
        blackBg:addChild(gameNoRewardLb)
    end

    local function confirm()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        if params.handler then
            params.handler()
        end
    end
    local confirmItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",confirm,nil,getlocal("confirm"),27)
    confirmItem:setAnchorPoint(ccp(0.5,0.5))
    confirmItem:setScale(0.7)
    confirmItem:setPosition(self.dialogWidth/2,45)

    local btnMenu=CCMenu:createWithItem(confirmItem)
    btnMenu:setTouchPriority(-(layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu,1)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
        
    base:addNeedRefresh(self)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function greatRouteGameRewardSD:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end




