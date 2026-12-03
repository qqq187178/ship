-- 超时空补给舰 补给品生产确认
tenderPropCreateSmallDialog = smallDialog:new()
function tenderPropCreateSmallDialog:new(propData)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 850

    nc.propData = propData

    G_ap("public/allianceDomain/allianceDomainImage2")
    return nc
end

function tenderPropCreateSmallDialog:init(layerNum,parent)
    self.layerNum = layerNum
    self.parent = parent

    local tenderPropCfg = tenderVoApi:getPropCfg(self.propData.key)
    if tenderPropCfg.cost1==nil then
        self.dialogHeight = 550
    end
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 5)
    closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)
    
    local titleFontSize, titleFontColor = 26, ccc3(183, 247, 255)
    
    local titleLb = GetTTFLabel(getlocal("startProduce"), titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    
    -- 资源是否足够
    local resOk = true
    if tenderPropCfg then

        local iconSp = CCSprite:createWithSpriteFrameName(tenderPropCfg.icon)
        iconSp:setAnchorPoint(ccp(0,1))
        iconSp:setPosition(25,self.dialogHeight-80)
        dialogBg:addChild(iconSp,2)

        local iconBgSp = CCSprite:createWithSpriteFrameName(tenderPropCfg.iconbg)
        iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2,iconSp:getPositionY()-iconSp:getContentSize().height/2)
        dialogBg:addChild(iconBgSp,1)

        local nameLb = GetTTFLabelWrap(getlocal(tenderPropCfg.name),G_t11,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,0.5))
        nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY())
        nameLb:setColor(G_tenderPropColor[tenderPropCfg.color] or G_ColorWhite)
        dialogBg:addChild(nameLb)

        local weightLb = GetTTFLabelWrap(getlocal("tender_prop_weight",{tenderPropCfg.supWeight}),G_t11,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        weightLb:setAnchorPoint(ccp(0,0.5))
        weightLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2)
        dialogBg:addChild(weightLb)

        --下部分
        local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png", CCRect(9, 9, 2, 2), function()end)
        contentBg:setAnchorPoint(ccp(0.5,0))
        contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight-80-iconSp:getContentSize().height-35-100))
        contentBg:setPosition(ccp(self.dialogWidth / 2, 100))
        self.bgLayer:addChild(contentBg)

        local bgWidth = contentBg:getContentSize().width
        local bgHeight = contentBg:getContentSize().height

        local posY = bgHeight-10

        if tenderPropCfg.cost1 then
            local requireBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
            requireBg:setAnchorPoint(ccp(0.5,1))
            requireBg:setPosition(ccp(bgWidth/2,posY))
            contentBg:addChild(requireBg)

            local requireTitle = GetTTFLabel(getlocal("tender_produce_res_need"),20)
            requireTitle:setAnchorPoint(ccp(0.5,0.5))
            requireTitle:setPosition(getCenterPoint(requireBg))
            requireBg:addChild(requireTitle)

            posY = posY - requireBg:getContentSize().height - 45
            
            -- 基础资源
            local resNeedTb = tenderPropCfg.cost1
            resNeedTb = FormatItem(resNeedTb)
            for k,v in pairs(resNeedTb) do

                local resSp = G_getItemIcon(v)
                local iconScale = 45/resSp:getContentSize().height
                resSp:setScale(iconScale)
                resSp:setPosition(50,posY)
                contentBg:addChild(resSp)

                posY = posY - 60

                local resNameLb = GetTTFLabelWrap(v.name,G_getLS(20,16),CCSizeMake(130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                resNameLb:setAnchorPoint(ccp(0,0.5))
                resNameLb:setPosition(resSp:getPositionX()+resSp:getContentSize().width/2*iconScale+10,resSp:getPositionY())
                contentBg:addChild(resNameLb)

                local resNum = tenderVoApi:getResNumNow(v.key)
                local numLb = GetTTFLabel(FormatNumber(resNum).."/"..FormatNumber(v.num),G_getLS(20,18))
                numLb:setAnchorPoint(ccp(0,0.5))
                numLb:setPosition(resNameLb:getPositionX()+resNameLb:getContentSize().width+10,resSp:getPositionY())
                contentBg:addChild(numLb)
                local checkSp = nil
                if resNum<v.num then
                    numLb:setColor(G_ColorRedFlower)
                    resOk = false
                    checkSp = CCSprite:createWithSpriteFrameName("aD_iconFault.png")
                else
                    numLb:setColor(G_ColorEquipGreen)
                    checkSp = CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
                end
                checkSp:setAnchorPoint(ccp(0,0.5))
                checkSp:setPosition(ccp(numLb:getPositionX()+numLb:getContentSize().width+75,resSp:getPositionY()))
                contentBg:addChild(checkSp)
            end
            posY = posY + 25
        end

        local requireBg1 = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
        requireBg1:setAnchorPoint(ccp(0.5,1))
        requireBg1:setPosition(ccp(bgWidth/2,posY))
        contentBg:addChild(requireBg1)

        local requireTitle1 = GetTTFLabel(getlocal("tender_produce_material_need"),20)
        requireTitle1:setAnchorPoint(ccp(0.5,0.5))
        requireTitle1:setPosition(getCenterPoint(requireBg1))
        requireBg1:addChild(requireTitle1)

        posY = posY - requireBg1:getContentSize().height-55

        local propNeedTb = tenderPropCfg.cost2
        propNeedTb = FormatItem(propNeedTb)
        local leftPosX = 25
        local propNeedNum = SizeOfTable(propNeedTb)
        local posXTb = G_getIconSequencePosx(1,100,leftPosX,propNeedNum)
        local iconHeight = 80
        for k,v in pairs(propNeedTb) do

            local iconSp = G_getItemIcon(v,nil,true,self.layerNum+1)
            local iconScale = iconHeight/iconSp:getContentSize().height
            iconSp:setScale(iconScale)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(posXTb[k],posY)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            contentBg:addChild(iconSp)

            local resNameLb = GetTTFLabelWrap(v.name,G_getLS(20,16),CCSizeMake(105,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            resNameLb:setAnchorPoint(ccp(0.5,1))
            resNameLb:setPosition(iconSp:getPositionX()+iconHeight/2,iconSp:getPositionY()-iconHeight/2-5)
            contentBg:addChild(resNameLb)

            local resNum = tenderVoApi:getResNumNow(v.key)
            local numLb = GetTTFLabel(FormatNumber(resNum).."/"..FormatNumber(v.num),G_getLS(20,18))
            numLb:setAnchorPoint(ccp(0.5,1))
            numLb:setPosition(resNameLb:getPositionX(),resNameLb:getPositionY()-resNameLb:getContentSize().height-2)
            contentBg:addChild(numLb)
            if resNum<v.num then
                numLb:setColor(G_ColorRedFlower)
                resOk = false
            else
                numLb:setColor(G_ColorEquipGreen)
            end
        end
    end
    
    local function upgradeFun()
        PlayEffect(audioCfg.mouseClick)
        if tenderVoApi:checkProduceQueueIsFull(tenderVoApi:checkPropIsExtend(self.propData.key))==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_produce_queue_full"),30)
            do return end
        end
        if resOk==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_produce_not_enough"),30)
            do return end
        end
        local function requestCallBack()
            self:close()
            if self.parent and self.parent.parent then
                eventDispatcher:dispatchEvent("tender.produce.refresh")
                eventDispatcher:dispatchEvent("tender.bag.refresh",{index=2})
                local tabIdx = 0
                if tenderVoApi:checkPropIsExtend(self.propData.key)==true then
                    tabIdx = 1
                else
                    tabIdx = 2
                end
                self.parent.parent:tabClick(tabIdx)
            end
        end
        tenderVoApi:requestProduce(requestCallBack,self.propData.key,self.propData.acName)
    end
    
    local createItem = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall_Down.png",upgradeFun,11,getlocal("startProduce"),25)
    createItem:setScale(0.8)
    createItem:setPosition(self.dialogWidth/2, 50)

    local createMenu = CCMenu:create()
    createMenu:addChild(createItem)
    createMenu:setPosition(0,0)
    createMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(createMenu)
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

function tenderPropCreateSmallDialog:tick()
    
end

function tenderPropCreateSmallDialog:dispose()
    
    self.bgLayer = nil
    self = nil

    G_rp("public/allianceDomain/allianceDomainImage2")

end
