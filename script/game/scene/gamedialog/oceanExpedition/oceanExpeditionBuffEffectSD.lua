-- 远洋出征 buff属性加成小面板
oceanExpeditionBuffEffectSD=smallDialog:new()
function oceanExpeditionBuffEffectSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 350    
    return nc
end

function oceanExpeditionBuffEffectSD:init(layerNum,parent,masterType,teamId)

    self.layerNum=layerNum

    if oceanExpeditionVoApi:getBuffEffect(masterType,teamId)~=nil then 
        self.dialogHeight = 500
    end
    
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

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("oceanExpedition_buff_title"..masterType),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-60-20))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-65))
    dialogBg:addChild(blackBg)

    local showTb = {}
    local buffTb = oceanExpeditionVoApi:getBuffEffect(masterType,teamId)
    if buffTb then
        for k,v in pairs(buffTb) do
            local vo = {}
            vo.key = k
            vo.value = v
            vo.index = G_getFleetBuffIndexByKey(k)
            table.insert(showTb,vo)
        end
        local function sortAsc(a,b)
            return a.index < b.index
        end
        table.sort(showTb,sortAsc)
    end

    local bgWidth = blackBg:getContentSize().width
    local bgHeight = blackBg:getContentSize().height

    local posY = blackBg:getContentSize().height-15

    for buffIdx=1,2 do
        local headerLb = GetTTFLabelWrap(getlocal("oceanExpedition_buff_content"..masterType..buffIdx),fontSize,CCSizeMake(bgWidth-25,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        headerLb:setAnchorPoint(ccp(0,1))
        headerLb:setPosition(15,posY)
        headerLb:setColor(ccc3(140,221,255))
        blackBg:addChild(headerLb,2)

        posY = posY - headerLb:getContentSize().height - 15

        -- 放大倍数
        local numScale = 1
        if buffIdx==1 then
            numScale = masterType==1 and oceanExpeditionCfg.marAdd or oceanExpeditionCfg.tlAdd
        else
            numScale = masterType==1 and oceanExpeditionCfg.marAtt or oceanExpeditionCfg.tlAtt
        end
        if SizeOfTable(showTb)>0 then
            for k,v in pairs(showTb) do
                local buffNameLb = GetTTFLabelWrap(tenderVoApi:getBuffNameByAttKey(v.key)..":",fontSize,CCSizeMake(90,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                buffNameLb:setAnchorPoint(ccp(0,1))
                if k%2~=0 then
                    buffNameLb:setPosition(25,posY)
                else
                    buffNameLb:setPosition(25+200+25+45,posY)
                end
                blackBg:addChild(buffNameLb,2)

                local buffValueLb = GetTTFLabel("+"..(v.value*100*numScale).."%",fontSize)
                buffValueLb:setAnchorPoint(ccp(0,0.5))
                buffValueLb:setPosition(buffNameLb:getPositionX()+buffNameLb:getContentSize().width+5,buffNameLb:getPositionY()-buffNameLb:getContentSize().height/2)
                buffValueLb:setColor(G_ColorEquipGreen)
                blackBg:addChild(buffValueLb,2)

                if k%2==0 then
                    posY = posY - buffNameLb:getContentSize().height - 20
                end
            end
        else

            posY = posY - 20

            local noBuffLb = GetTTFLabelWrap(getlocal("alliance_info_content"),fontSize,CCSizeMake((bgWidth-150),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            noBuffLb:setAnchorPoint(ccp(0.5,1))
            noBuffLb:setPosition(bgWidth/2,posY)
            blackBg:addChild(noBuffLb,2)

            posY = posY - noBuffLb:getContentSize().height - 20
        end
        posY = posY - 20
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function oceanExpeditionBuffEffectSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end




